
This table describes the different conditions/samples in your pool.
Each sample has a sample-specific barcode (identified by the coordinates
in the plate, `B` to `G`, `2-5`) that was used in the experimental protocol.

Here, you can name the samples with useful labels that will be used in the 
primary analysis. Each group of replicates should share the same label, as
indicated in the example.

The **Reference sample** is the sample that is scaled to 1x genome reference
in the final step of the pipeline. Generally, good samples to set as reference
are WildType or Control conditions.

The **Reference genome** specifies which genome to align the sequenced reads to.
In order to run the analysis, the configuration `yaml` file provided needs to 
have an entry with the same name. In the example, this would be an entry for 
`hg38`.

Double-click on the sample names to edit their names to match your experiment.
Replicates of the same sample should have the same name.

**Note: This layout is for EpiFinder™ GenomePro with replicates. While in cNUC the replicates are not used.**   

**Layout** refers to whether you are running duplicates (row-wise) or 
triplicates (column-wise):
