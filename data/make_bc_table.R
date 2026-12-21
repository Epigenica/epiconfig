# Build a kit-lot barcode table for the app.
#
# Usage (from the repo root):
#   Rscript data/make_bc_table.R <kit_lot> <plate_csv> <id_csv>
# e.g.
#   Rscript data/make_bc_table.R GNB0401 data/plate_bcs.csv data/id_bcs.csv
#
# <plate_csv>: plate map, columns row,2,3,4,5 with barcode ids in the cells
# <id_csv>:    barcode ids and sequences, columns id,sequence
# Writes data/<kit_lot>_bcs.csv, which app.R lists in the "Product (Kit-lot)" dropdown.
# Kit-lot prefix: GN = EpiFinder™ GenomePro, CN = EpiFinder™ cNUC.

library(dplyr)
library(tidyr)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3) {
    stop("Usage: Rscript data/make_bc_table.R <kit_lot> <plate_csv> <id_csv>")
}
lot <- args[1]
if (!grepl("^(GN|CN)[A-Z][0-9]{4}$", lot)) stop("<kit_lot> must look like GNB0201 or CNB0201")

plate_df <- read.csv(args[2], header = TRUE)
id_df <- read.csv(args[3], header = TRUE)

master_df <- plate_df |>
    pivot_longer(!row) |>
    mutate(coords = gsub("X", "", paste0(row, name))) |>
    rename(id = value) |>
    select(coords, id) |>
    left_join(id_df, by = c("id")) |>
    mutate(id_no = as.numeric(gsub("^[A-Z]+", "", id))) |>
    arrange(id_no) |>
    relocate(id_no)

if (any(is.na(master_df$sequence))) {
    stop("Barcode ids missing from ", args[3], ": ",
         paste(master_df$id[is.na(master_df$sequence)], collapse = ", "))
}

out_file <- file.path("data", paste0(lot, "_bcs.csv"))
write.csv(master_df, out_file, quote = FALSE, row.names = FALSE)
message("Wrote ", out_file)
