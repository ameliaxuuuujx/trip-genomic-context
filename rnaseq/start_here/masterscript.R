#Instructions:
##Setup: we used the qb26 conda enviornment and ran everything locally on the provided mac (8 CPU cores and 16 GB of RAM)
## 1) To get mm10 assembly, first run liftover script to convert mm9 assembly '/Users/cmdb/trip-genomic-context/rnaseq/scripts/clone_liftover.R'
## 2) filter using '/Users/cmdb/trip-genomic-context/rnaseq/scripts/filter_intragenic_IRs.R'
## 3) run this master script
## 4) Visualize IRs near interesting loci in resgen with MicroC

#Initally this process was run without the master script but became important in the troubleshooting process:
#   Forgot to liftover :(
#   RE-ran deseq2 without shrinkage 
#   Re-analyzed multiple hypothesis testing limited to only the genes within the window
#   Filtering out all IRs that overlap genes, NOT genes that overlap IRs 
#   Re-analyzed considering only genes CLOSEST, not the window

#Load libraries
library(rmarkdown) 

#Use conda enviornment:
Sys.setenv(PATH = paste("/opt/anaconda3/envs/qb26/bin", Sys.getenv("PATH"), sep = ":"))

#Create object for file-paths
deseq_dir   <- file.path("/Users/cmdb/trip-genomic-context/rnaseq/results/compile_deseq")   
scripts_dir <- file.path("/Users/cmdb/trip-genomic-context/rnaseq/scripts")                 
plots_dir   <- file.path("/Users/cmdb/trip-genomic-context/rnaseq/plots")
plot_rmds   <- file.path(plots_dir, c("rnaseq_plot.Rmd",           # all window genes
                                      "rnaseq_plot_nearest.Rmd"))  # nearest gene per IR

# 1. DESeq2 for each clone as unshrunken. This step takes some time.
#Future direction: make an option here to choose either shrunken or unshrunken.To adjust this, you need to go to each .Rmd and uncomment the shrinkage commands for each clone.

for (cl in 16:26) {
  message("Running deseq_", cl, ".Rmd")
  rmd <- file.path(deseq_dir, paste0("deseq_", cl, ".Rmd"))
  render(rmd, envir = new.env(), knit_root_dir = dirname(rmd), quiet = TRUE)
}

# 2. Troublehsooting step: Genome-wide Holm to compare (creates C*_holms_res_table__df.tsv, needed by bedfiles.R)
message("Running multiple_hypothesis_testing.R")
source(file.path(scripts_dir, "multiple_hypothesis_testing.R"), local = new.env())

# 3. Gene and IR BED files (this is where log2FoldChange is written into the BED name field)
message("Running bedfiles.R")
source(file.path(scripts_dir, "bedfiles.R"), local = new.env())

# 4. bedtools window
message("Running bedtools.sh")
system2("bash", file.path(scripts_dir, "bedtools.sh"))

# 5. Holms correction only on genes within the window. 
message("Running multiple_hypothesis_testing_post_filtering.R")
source(file.path(scripts_dir, "multiple_hypothesis_testing_post_filtering.R"), local = new.env())

# 6. Plots (each Rmd is rendered in its own clean environment; HTML is written next to the Rmd)
for (rmd in plot_rmds) {
  message("Running ", basename(rmd))
  render(rmd, envir = new.env(), quiet = TRUE)
}

#Open .htmls located in trip-genomic-context/rnaseq/plots