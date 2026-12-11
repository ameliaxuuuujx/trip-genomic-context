#Convert mm9 IR locations to mm10
#https://genome.ucsc.edu/cgi-bin/hgLiftOver 

#Load libraries
library(dplyr)
library(tidyr)

#paths
input_table  <- "/Users/cmdb/trip-genomic-context/rnaseq/data/mmc4.txt" #Data S3. Raw Count Data of mPGK IRs in Monoclonal Cell Lines, Related to Figure 6
bed_out      <- "trip_IRs_mm9.bed"     # BED to upload to liftOver, saved to working directory
lifted_bed   <- "/Users/cmdb/trip-genomic-context/rnaseq/data/hglft_genome_2c98e9_1b3370.bed"       # BED downloaded from liftOver
final_table  <- "/Users/cmdb/trip-genomic-context/rnaseq/data/trip_clone_IRs.txt"        # rebuilt table

sep <- "_"   # delimiter used to separate the names

#Make bedfile for orginal mm9 assembly
trip <- read.delim(input_table, header = TRUE, stringsAsFactors = FALSE)

bed <- trip %>%
  mutate(
    row_id = row_number(),
    name   = paste(row_id, TRIP_cell_line, barcode, chromosome, position, strand,
                   normalization_counts, expression_counts, sep = sep),
    start  = position - 1, #convert to bed 0-based system
    end    = position,
    score  = 0
  ) %>%
  dplyr::select(chromosome, start, end, name, score, strand)

write.table(bed, bed_out, sep = "\t", quote = FALSE,
            row.names = FALSE, col.names = FALSE)

#Use UCSC Liftover and download converted bed file. 

lifted <- read.delim(lifted_bed, header = FALSE, stringsAsFactors = FALSE,
                     comment.char = "#")


#Convert Lifted bed file back to table format
lifted <- lifted[, 1:6]
colnames(lifted) <- c("new_chromosome", "new_start", "new_end",
                      "name", "score", "new_strand")

trip_lifted <- lifted %>%
  separate(name,
           into = c("row_id", "TRIP_cell_line", "barcode", "old_chromosome",
                    "old_position", "old_strand",
                    "normalization_counts", "expression_counts"),
           sep = paste0("\\", sep), convert = TRUE) %>%
  mutate(position = new_start + 1) %>%     # back to 1-based
  arrange(row_id) %>%
  transmute(TRIP_cell_line,
            barcode,
            chromosome = new_chromosome,
            position,
            strand     = new_strand,
            normalization_counts,
            expression_counts)

write.table(trip_lifted, final_table, sep = "\t", quote = FALSE,
            row.names = FALSE)
