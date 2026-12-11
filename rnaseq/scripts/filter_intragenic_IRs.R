# filter_intragenic_IRs.R
#rewrites the output.txt file from clone_liftover.R to remove any IRs inside of genes

#Libraries
library(rtracklayer)
library(GenomicRanges)

#Paths
ir_table   <- "/Users/cmdb/trip-genomic-context/rnaseq/data/trip_clone_IRs.txt"
gtf_file   <- "/Users/cmdb/trip-genomic-context/rnaseq/data/gencode.vM25.annotation.gtf"
kept_out   <- "/Users/cmdb/trip-genomic-context/rnaseq/data/trip_clone_IRs.txt"
removed_out <- "/Users/cmdb/trip-genomic-context/rnaseq/data/trip_clone_IRs_intragenic.txt"


irs <- read.delim(ir_table, header = TRUE, stringsAsFactors = FALSE)

ir_gr <- GRanges(seqnames = irs$chromosome,
                 ranges   = IRanges(start = irs$position, width = 1),  # 1-based
                 strand   = irs$strand)
#Load GTF file
gtf   <- import(gtf_file)
genes <- gtf[gtf$type == "gene"]

#Match the 
#This step was done with help of AI.
if (!any(grepl("^chr", seqlevels(genes)))) {
  seqlevels(genes) <- paste0("chr", seqlevels(genes))
  seqlevels(genes)[seqlevels(genes) == "chrMT"] <- "chrM"
}

# ---- Find overlaps (strand-agnostic: an IR inside a gene on either strand) ---
hits <- findOverlaps(ir_gr, genes, ignore.strand = TRUE)
in_gene <- seq_along(ir_gr) %in% queryHits(hits)

removed <- irs[in_gene, ]
kept <- irs[!in_gene, ]

#Write table
write.table(kept, kept_out, sep = "\t", quote = FALSE, row.names = FALSE)
write.table(removed, removed_out, sep = "\t", quote = FALSE, row.names = FALSE)
