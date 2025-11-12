This table describes your set of libraries or ChIPs. You should have obtained
a set of FASTQ files from the sequencing step of this protocol. Each pair of
FASTQ files defines an IP, for example: H3K27me3_R1.fastq.gz,
H3K27me3_R2.fastq.gz. To include these on the analysis, you need to specify
H3K27me3 as the **fastq_name** - Just remove the _R1.fastq.gz termination from
the base file name. The shorter version of this is a way for you
to specify cleaner names, as the resulting output files will be a combination
of libraries and samples. You can keep both **fastq_name** and **short** the
same if you do not want to change the names. As before, you can edit these
cells by double-clicking on the cells.

Among those libraries, choose one as Input sample (the one with no ChIP). This
is used to normalize read counts and make the quantification accurate. 

When you are done editing this, you can "Download libraries.tsv" and
"Download groups.tsv". Put these files next to your `fastq/` folder.