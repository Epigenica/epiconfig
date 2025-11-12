library(dplyr)

setwd("data")
plate_df <- read.csv("plate_bcs.csv", header = TRUE)
id_df <- read.csv("id_bcs.csv", header = TRUE)

master_df <- plate_df |> 
    pivot_longer(!row) |> 
    mutate(coords = gsub("X", "", paste0(row, name))) |> 
    rename(id = value) |> 
    select(coords, id) |> 
    left_join(id_df, by = c("id")) |>
    mutate(id_no = as.numeric(gsub("A", "", id))) |>
    arrange(id_no) |>
    relocate(id_no)

write.csv(master_df, "master_bcs.csv", quote = FALSE, row.names = FALSE)

layout_dups <- read.csv("layout_duplicates.csv", header = TRUE)
bcs <- layout_dups |> left_join(master_df) |> relocate(id, sequence, name, replicate)


layout_trips <- read.csv("layout_triplicates.csv", header = TRUE)
bcs <- layout_trips |> left_join(master_df) |> relocate(id, sequence, name, replicate)
