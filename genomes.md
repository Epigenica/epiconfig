---
editor_options: 
  markdown: 
    wrap: 72
---

Here you can specify the reference genome you want to map the samples to.
Additionally, you can optionally define an exclude `BED` annotation file
(these can be for example artifact-prone annotated regions - see
[here](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6597582/) for more
information). You can leave the `BED` file blank if you do not wish to 
perform such filtering.

Reference genomes are FASTA files (compressed or uncompressed). You can
download them for example from the [UCSC](https://hgdownload.soe.ucsc.edu/downloads.html).
For example, you could use the *Homo Sapiens* [hg38
reference](https://hgdownload.soe.ucsc.edu/goldenPath/hg38/bigZips/hg38.fa.gz)
from UCSC.

Once you downloaded it, you can browse
for it on your file browser. If you just downloaded the example
above, it might be somewhere like your downloads folder `/Users/Downloads/hg38.fa.gz`. Otherwise
it might be in some other location. Just copy the file by `Cmd/Ctrl` + C or right click > copy file
and paste the contents of your clipboard on the corresponding field.
Once you are done, click the "Download YAML"
button to obtain a minute pipeline configuration file. You must place it 
next to the `fastq` directory.
