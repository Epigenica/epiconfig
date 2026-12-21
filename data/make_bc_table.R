# Build a batch barcode table for the app.
#
# Usage (from the repo root):
#   Rscript data/make_bc_table.R <batch> <plate_csv> <id_csv>
# e.g.
#   Rscript data/make_bc_table.R 2 data/plate_bcs.csv data/id_bcs.csv
#
# <plate_csv>: plate map, columns row,2,3,4,5 with barcode ids in the cells
# <id_csv>:    barcode ids and sequences, columns id,sequence
# Writes data/batch<batch>_bcs.csv, which app.R lists in the "Barcode batch" dropdown.

library(dplyr)
library(tidyr)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3) {
    stop("Usage: Rscript data/make_bc_table.R <batch> <plate_csv> <id_csv>")
}
batch <- as.integer(args[1])
if (is.na(batch)) stop("<batch> must be a number, e.g. 3")

plate_df <- read.csv(args[2], header = TRUE)
id_df <- read.csv(args[3], header = TRUE)

master_df <- plate_df |>
    pivot_longer(!row) |>
    mutate(coords = gsub("X", "", paste0(row, name))) |>
    rename(id = value) |>
    select(coords, id) |>
    left_join(id_df, by = c("id")) |>
    mutate(id_no = as.numeric(gsub("A", "", id))) |>
    arrange(id_no) |>
    relocate(id_no)

if (any(is.na(master_df$sequence))) {
    stop("Barcode ids missing from ", args[3], ": ",
         paste(master_df$id[is.na(master_df$sequence)], collapse = ", "))
}

out_file <- file.path("data", paste0("batch", batch, "_bcs.csv"))
write.csv(master_df, out_file, quote = FALSE, row.names = FALSE)
message("Wrote ", out_file)
