#To troubleshoot, I re-ran my rna-seq project as a single pipeline
#On my laptop, (8 CPU cores and 16 GB of RAM) it took about x minutes to run.

#Before Running, do this in bash to make conda enviorment called 'trip' from the home directory of the repo
#conda env create -f environment.yml

#Load libraries
library(rmarkdown) 

#Use conda enviornment:
#reproducibility: Conda env needs to be created so that non qb26 people can reproduce the figure
Sys.setenv(PATH = paste("/opt/anaconda3/envs/qb26/bin", Sys.getenv("PATH"), sep = ":"))

#Create object for file-paths
deseq_dir   <- file.path("/Users/cmdb/trip-genomic-context/rnaseq/results/compile_deseq")   
scripts_dir <- file.path("/Users/cmdb/trip-genomic-context/rnaseq/scripts")                 
plot_rmd    <- file.path("/Users/cmdb/trip-genomic-context/rnaseq/plots/rnaseq_plot.Rmd")

# 1. DESeq2 for each clone as unshrunken. 
#Future direction: make an option here to choose either shrunken or unshrunken.

for (cl in 16:26) {
  message("Running deseq_", cl, ".Rmd")
  rmd <- file.path(deseq_dir, paste0("deseq_", cl, ".Rmd"))
  render(rmd, envir = new.env(), knit_root_dir = dirname(rmd), quiet = TRUE)
}

# 2. Genome-wide Holm (creates C*_holms_res_table__df.tsv, needed by bedfiles.R)
message("Running multiple_hypothesis_testing.R")
source(file.path(scripts_dir, "multiple_hypothesis_testing.R"), local = new.env())

# 3. Gene and IR BED files (this is where log2FoldChange is written into the BED name field)
message("Running bedfiles.R")
source(file.path(scripts_dir, "bedfiles.R"), local = new.env())

# 4. bedtools window
message("Running bedtools.sh")
system2("bash", file.path(scripts_dir, "bedtools.sh"))

# 5. Holms correction only on genes within the window
message("Running multiple_hypothesis_testing_post_filtering.R")
source(file.path(scripts_dir, "multiple_hypothesis_testing_post_filtering.R"), local = new.env())

# 6. Plot
message("Running rnaseq_plot.Rmd")
render(plot_rmd, envir = new.env(), quiet = TRUE)

message("Pipeline complete.")