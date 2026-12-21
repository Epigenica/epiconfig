library(shiny)
library(dplyr)
library(tidyr)
library(yaml)
library(DT)
library(bslib)
library(markdown)
library(tibble)

makeSamplesTable <- function(bc_df, layout = NULL, placeholder = "MySample") {
  if (is.null(layout)) {
    layout <- read.csv("./data/layout_duplicates.csv")
  }
  layout |>
    left_join(bc_df, by = "coords") |>
    relocate(coords, id, sequence) |>
    select(!id_no) |>
    mutate(correct = 1, selection = 1)
}

make_refs_list <- function(df) {
  refs_list <- list()
  for (i in 1:nrow(df)) {
    refs_list[[i]] <- list(fasta = df[i, 2], exclude = df[i, 3])
  }
  names(refs_list) <- df$name
  refs_list
}

make_minute_yaml <- function(references, umi_length, product_type, file_out) {
    if (product_type == "EpiFinder™ GenomePro") {
        max_barcode_errors <- 1L
    } else if (product_type == "EpiFinder™ cNUC") {
        max_barcode_errors <- 2L
    } else {
      stop("Unknown product type")
    }
  minute_list <- list(
    references = make_refs_list(references),
    umi_length = as.integer(umi_length),
    fragment_size = 150L,
    max_barcode_errors = max_barcode_errors
  )
  write_yaml(minute_list, file_out)
}

check_edit <- function(sampledf, edit) {
  newdf <- sampledf
  newdf[edit$row, edit$col + 1] <- edit$value
  # Need to reset the correct because the checking is table-wide
  newdf <- newdf |> tibble::rowid_to_column("row") |> mutate(correct = 1)
  
  counts <- newdf |> group_by(name, replicate) |> summarise(n = n())
  offending_samples <- counts |> filter(n > 1) |> mutate(offending = 1)
  if (nrow(offending_samples) > 0) {
    msg <- paste0(
      "It appears sample ",
      paste(unique(offending_samples$name), collapse = ","),
      " appear more than once for replicates ",
      paste(unique(offending_samples$replicate), collapse = ","),
      ". Please make sure that each sample name - replicate pair appears only once."
    )
    
    showNotification(msg, type = "error", duration = 5)
  }
  annotated_df <- newdf |> left_join(offending_samples, by = c("name", "replicate")) |> filter(offending == 1)
  newdf[annotated_df$row, "correct"] <- 0
  return(newdf |> select(!row))
}


update_layout <- function(samples_df, layout) {
  # Reset correct values
  samples_df$correct <- 1
  layout |> left_join(samples_df |> select(coords, id, sequence, correct),
                      by = c("coords")) |>
    relocate("coords", "id", "sequence", "name", "replicate", "correct")
}

available_references <- function(samples_df, keep_barcodes) {
  unique(samples_df |> filter(coords %in% keep_barcodes) |> select(name))
}

exclude_samples <- function(samples_df, excluded_rows) {
  included_rows <- setdiff(seq(nrow(samples_df)), excluded_rows)
  samples_df[included_rows, ]
}

# Replace barcode id/sequence per plate position, keeping sample names and replicates
swap_barcodes <- function(samples_df, bc_df) {
  samples_df |>
    select(!c(id, sequence)) |>
    left_join(bc_df |> select(coords, id, sequence), by = "coords") |>
    relocate(coords, id, sequence)
}

# Kit lots: every data/<lot>_bcs.csv, e.g. GNB0201_bcs.csv. The first two letters
# of the lot give the product; settings are the same for all lots of a product.
kit_products <- c(GN = "EpiFinder™ GenomePro", CN = "EpiFinder™ cNUC")
lot_files <- list.files("./data", pattern = "^[A-Z]{3}[0-9]{4}_bcs\\.csv$", full.names = TRUE)
lots <- sub("_bcs\\.csv$", "", basename(lot_files))
lot_prefix <- substr(lots, 1, 2)
if (!all(lot_prefix %in% names(kit_products))) {
  stop("Unknown product prefix in kit-lot files: ",
       paste(lots[!lot_prefix %in% names(kit_products)], collapse = ", "))
}
lot_order <- order(match(lot_prefix, names(kit_products)), lots)
lot_files <- setNames(lot_files[lot_order], lots[lot_order])
# Dropdown choices: label "EpiFinder™ GenomePro GNB0201", value "GNB0201"
lot_choices <- setNames(names(lot_files),
                        paste(kit_products[substr(names(lot_files), 1, 2)], names(lot_files)))
product_of_lot <- function(lot) unname(kit_products[substr(lot, 1, 2)])

coords_list <- expand_grid(row = c("B", "C", "D", "E", "F", "G"), col = seq(2,5)) |> mutate(coords = paste0(row, col)) |> select(coords)

ui <- navbarPage(
  "EpiConfig",
  header = tags$style(
    HTML(
      ' .tooltip > .tooltip-inner {
          pointer-events: none;
          background-color: #18B5F0;
          color: #FFFFFF;
          border: 1px #18B5F0;
        }
      
        table.dataTable tbody tr.selected td,
        table.dataTable tbody td.selected {
            border-top-color: white !important;
            box-shadow: inset 0 0 0 9999px #DDDDDD !important;
            color: #AAAAAA !important;
        }

        table.dataTable tbody tr:active td {
            background-color: #DDDDDD !important;
            color: #AAAAAA !important;
        }

        :root {
            --dt-row-selected: transparent !important;
        }

        table.dataTable tbody tr:hover, table.dataTable tbody tr:hover td {
            background-color: #a8e3f9 !important;
        }'
    )
  ),
  footer = column(12, div("2023-Present - Epigenica", style = "text-align:right")),
  # This is a MIT licensed theme
  theme = bslib::bs_theme(bootswatch = "cerulean"),
  #
  tabPanel(
    "About",
    includeMarkdown("about.md"),
    img(src = "logo.png", width = "20%")
  ),
  tabPanel("Barcodes", fluidPage(
    fluidRow(
      column(12, h2("Barcodes"),
        p("Here, you can fill in your experiment design and give samples names ",
          "so they will be identified in the primary analysis. If you need more ",
          "detailed information about how to fill this table, you can check the ",
          "Help section or the EpiFinder™ GenomePro user guide."),
        p("By default, all barcodes are selected. If you are running a subset ", 
          "of the barcodes, you can select which ones to exclude. They will be ",
          "grayed out when you select them.")
      ),
      fluidRow(class = "col-sm-12 col-md-8 col-lg-6",
        column(6, selectInput("productInput", "Product (Kit-lot)", choices = lot_choices)),
        column(6,
          uiOutput("layoutSelector")
        )
      ),
      fluidRow(class = "col-sm-12 col-md-8 col-lg-6",
        column(6, uiOutput("refSelector")),
        column(6,
          tooltip(
            textInput("genomeInput", tags$span(
              "Reference genome ", icon("circle-question")
            ), value = "hg38"),
          "Genome to align the sequenced reads to. The config YAML file ",
          "provided needs to have an entry with the same name."
        )
        )
      ),
      fluidRow(# class = "col-sm-12 col-md-10 col-lg-8",
        column(10, DT::DTOutput("samplesTable")),
        column(2,
               selectizeInput("inputKeep", "Keep barcodes", choices = coords_list, selected = coords_list$coords, multiple = TRUE),
               downloadButton("downloadBarcodes", "Download barcodes.tsv", class = "btn-info"))
      ),
    )
  )),
  tabPanel("Genomes", fluidPage(
    includeMarkdown("genomes.md"),
    fluidRow(
      column(2, verbatimTextOutput("refName")),
      column(2, textInput("refPathInput", NULL, placeholder = "Past here reference path")),
      column(2, textInput("excludePathInput", NULL, placeholder = "Past here BED path"))
    ),
    textOutput("selectedProduct"),
    column(4, downloadButton("downloadYaml", "Download minute.yaml", class = "btn-info")),
  )),
  tabPanel("Run pipeline", includeMarkdown("run.md")),
  tabPanel("Help",
    h2("How to fill out the Barcodes table"),
    includeMarkdown("samples.md"),
    img(src = "layout.png"),
    h2("Frequently asqued questions"),
    includeMarkdown("faq.md")
  )
)


server <- function(input, output, session) {
    session$onSessionEnded(function() {
        stopApp()
    })

    bcs <- read.csv(lot_files[[1]])
    product <- reactive(product_of_lot(input$productInput))
    layouts <- list(
        "Singlicate" = read.csv("./data/layout_singlicates.csv"),
        "Duplicates" = read.csv("./data/layout_duplicates.csv"),
        "Triplicates" = read.csv("./data/layout_triplicates.csv")
    )

    react <- reactiveValues(
        samples = makeSamplesTable(bcs),
        genome = data.frame(name = "hg38", path = "", excludePath = "")
    )

    observe({
        react$genome$name <- input$genomeInput
        react$genome$path <- input$refPathInput
        react$genome$excludePath <- input$excludePathInput
    })

    output$refName <- renderText({
        react$genome$name
    })

    # Dynamic UI for layout selection
    output$layoutSelector <- renderUI({
      product <- if (is.null(input$productInput)) NULL else product()
      if (is.null(product) || product == "EpiFinder™ GenomePro") {
        selectInput(
          "layoutInput",
          tags$span("Experiment layout ", icon("circle-question")),
          choices = c("Duplicates", "Triplicates", "Singlicate"),
          selected = if (!is.null(input$layoutInput)) input$layoutInput else "Duplicates"
        )
      } else if (product == "EpiFinder™ cNUC") {
        selectInput(
          "layoutInput",
          tags$span("Experiment layout ", icon("circle-question")),
          choices = c("Singlicate"),
          selected = "Singlicate"
        )
      }
    })

    observe(
        if (!is.null(input$samplesTable)) {
            updateSelectInput(session, "refDropdown", choices = react$samples$name)
        }
    )

    observeEvent({input$layoutInput; input$productInput}, {
        layout_choice <- input$layoutInput
        product_choice <- input$productInput
        if (!is.null(layout_choice) && !is.null(product_choice)) {
            react$samples <- update_layout(react$samples, layouts[[layout_choice]])
        }
    })

    observeEvent(input$productInput, {
        react$samples <- swap_barcodes(react$samples, read.csv(lot_files[[input$productInput]]))
    }, ignoreInit = TRUE)

    output$samplesTable <- DT::renderDT({
      # Filter to only show selected barcodes
      filtered <- react$samples[react$samples$coords %in% input$inputKeep, , drop = FALSE]
      DT::datatable(
        filtered,
        selection = "none",
        rownames = FALSE,
        editable = list(target = "cell", disable = list(columns = 0)),
        options = list(
          paging = FALSE,
          searching = FALSE,
          ordering = FALSE,
          columnDefs = list (
            list(targets = c("correct", "id"),
               visible = FALSE
            )
          )
        )
      ) |>
        formatStyle(
          'coords',
          target = 'row',
          backgroundColor = DT::styleEqual(input$inputKeep, rep('#a8e3f9', length(input$inputKeep)))
        ) |>
        formatStyle(
          "correct",
          target = "row",
          backgroundColor = styleEqual(c(0, 1), c('#FFDEDE', 'white')),
          default = NULL
        )
    })

    observeEvent(input[["samplesTable_cell_edit"]], {
        cell <- input[["samplesTable_cell_edit"]]
        react$samples <- check_edit(react$samples, cell)
    })

    output$refSelector <- renderUI({
      selectInput(
        "refDropdown",
        tooltip(
          tags$span("Reference sample  ", icon("circle-question")),
          "Sample that will be scaled to 1x genome. Generally, good samples to ",
          "set as reference are WildType or Control conditions."
        ),
        choices = available_references(react$samples, input$inputKeep),
        selected = react$samples$name[1],
        multiple = FALSE
      )
    })

    output$downloadBarcodes <- downloadHandler(
      filename = function() {
        "barcodes.tsv"
      },
      content = function(file) {
        big_table <- react$samples |> filter(coords %in% input$inputKeep) |>
          mutate(
            reference = react$genome$name,
            order = ifelse(.data$name == input$refDropdown, 1, 2)
          ) |>
          dplyr::arrange(order, name, replicate)
        big_table <- big_table |> select(name, replicate, sequence, reference)
        write.table(
          big_table,
          file,
          sep = "\t",
          col.names = FALSE,
          row.names = FALSE,
          quote = FALSE
        )
      }
    )
    
    output$selectedProduct <- renderText({
        paste("Product: ", product(), input$productInput, " and maximum barcode errors: ", ifelse(product() == "EpiFinder™ GenomePro", 1, 2))
    })

    output$downloadYaml <- downloadHandler(
      filename = function() {
        "minute.yaml"
      },
      content = function(file) {
        make_minute_yaml(react$genome, 8, product(), file)
      }
    )
}

# Run the application 
shinyApp(ui = ui, server = server)
