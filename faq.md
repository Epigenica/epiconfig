---
editor_options: 
  markdown: 
    wrap: 72
---

**Q: What is the primary analysis input?**

**A:** The main pipeline inputs are the set of FASTQ files that come out
of the sequencing run. You need to put these in a `fastq/` folder, get
the config from this app and you will be ready to run it locally on your
computer. You can check how to install the pipeline in the workflow's
[GitHub repository](https://github.com/NBISweden/minute).

**Q: What is the output of the primary analysis?**

**A:** The main outputs are a set of Input-normalized and scaled bigWig
files that are directly and quantitatively comparable to each other. You
can browse them using tools like
[IGV](https://software.broadinstitute.org/software/igv/) or use other
summary tools to visualize the results. Additionally, html QC reports
are also generated.

**Q: I want to know the exact steps performed in the primary analysis**

**A:** You can check the workflow details in the workflow's [GitHub
repository](https://github.com/NBISweden/minute) or the [minute
preprint](https://www.biorxiv.org/content/10.1101/2022.03.14.484318v1).

**Q: What does BED exclude annotation mean? I do not have such a file, what can I do?**

A: This is an option to use a BED file that includes genomic loci that you want to be excluded from the analysis. These could be either artifact-prone regions, repetitive genome or anything else. It is optional, so if you are not interested in this feature, you can leave the field blank. [ENCODE has a publication](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6597582/) on this topic.