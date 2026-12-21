# epiconfig
Web application to configure minute runs.

It is an R Shiny app that lets users name their samples per barcode, pick the
experiment layout and reference genome, and download the two config files the
[minute](https://github.com/NBISweden/minute) pipeline needs: `barcodes.tsv` and `minute.yaml`.

## Running the app

```bash
Rscript epiconfig.R          # opens the app in a browser
```

or from R: `shiny::runApp("app.R")`.

Required R packages: `shiny`, `dplyr`, `tidyr`, `yaml`, `DT`, `bslib`, `markdown`, `tibble`.

## App structure

All UI and server code lives in [app.R](app.R). Each tab loads its static text
from a Markdown file and reads its data from `data/`.

```mermaid
flowchart LR
    launcher["epiconfig.R<br/>(launcher)"] --> app

    subgraph app["app.R"]
        direction TB
        ui["ui (navbarPage)"]
        server["server"]
        helpers["helper functions<br/>makeSamplesTable · update_layout<br/>check_edit · available_references<br/>make_minute_yaml"]
        server --> helpers
    end

    subgraph tabs["Tabs"]
        about["About"]
        barcodes["Barcodes"]
        genomes["Genomes"]
        run["Run pipeline"]
        help["Help"]
    end
    ui --> tabs

    subgraph md["Markdown content"]
        about_md["about.md"]
        genomes_md["genomes.md"]
        run_md["run.md"]
        samples_md["samples.md"]
        faq_md["faq.md"]
    end

    subgraph www["www/"]
        logo["logo.png"]
        layout_png["layout.png"]
    end

    subgraph data["data/"]
        master["batchN_bcs.csv<br/>(Barcode batch dropdown)"]
        lay_s["layout_singlicates.csv"]
        lay_d["layout_duplicates.csv"]
        lay_t["layout_triplicates.csv"]
    end

    about --- about_md & logo
    genomes --- genomes_md
    run --- run_md
    help --- samples_md & layout_png & faq_md

    master & lay_s & lay_d & lay_t --> server
    server --> barcodes & genomes

    barcodes -- download --> bc_out[/"barcodes.tsv"/]
    genomes -- download --> yaml_out[/"minute.yaml"/]
```

### Data flow

1. At startup, the app lists every `data/batch<N>_bcs.csv` file (barcode coords → id → sequence) as a choice in the **Barcode batch** dropdown, labelled `B00N`, with the newest first. The `server` loads the selected batch and the three layout CSVs. Changing the batch swaps the barcode ids/sequences and keeps the sample names. Layouts and product settings are the same for all batches.
2. The **Barcodes** tab joins the selected layout onto the barcodes to build the editable samples table. Product choice limits layouts (*cNUC* → Singlicate only). Edits are checked for duplicate name/replicate pairs (`check_edit`).
3. **Download barcodes.tsv** writes the kept barcodes (name, replicate, sequence, genome), with the reference sample first.
4. The **Genomes** tab collects the FASTA and exclude-BED paths. **Download minute.yaml** writes them with `max_barcode_errors` set by product (GenomePro = 1, cNUC = 2).

## Files

| File | Purpose |
|------|---------|
| `app.R` | Shiny UI, server and helper functions |
| `epiconfig.R` | Launches the app in a browser |
| `about.md`, `genomes.md`, `run.md`, `samples.md`, `faq.md` | Tab text |
| `www/logo.png`, `www/layout.png` | Images (logo, GenomePro plate layout) |
| `data/batch<N>_bcs.csv` | Barcode set per batch (`coords,id,sequence` plus `id_no`). Add a file to add a batch |
| `data/layout_*.csv` | Sample/replicate layouts per plate position |
| `data/plate_bcs.csv`, `data/id_bcs.csv` | Sources for a batch barcode file |
| `data/make_bc_table.R` | Builds `batch<N>_bcs.csv` from a plate map and an id→sequence table: `Rscript data/make_bc_table.R <N> <plate_csv> <id_csv>` |
