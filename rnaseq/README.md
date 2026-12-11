# Differential analysis of 11 TRIP Clones from the raw counts.

A TRIP clone are single cells selected from the transgene pool in order to test the impact of IRs on transcription. Each of the 11 clones has their own unique integrations in random locations throughout the genome. To run differnential analysis of the rna counts, the authors contrast each clone to the remaining 10. Here are the steps:

![workflow](plots/workflow_rnaseq.pdf)

Summary of Each Step:

Reproducibility note: We used the qb26 conda enviornment for this assignment. 
1. Data used: 
- [gencode.vM25.annotation.gtf](https://www.gencodegenes.org/mouse/release_M25.html)
- From Akhtar et al 2013, Cell: Data S3 and Data S4

2. Follow ```trip-genomic-context/rnaseq/scripts/clone_liftover.R``` to convert assembly

3. Run ```trip-genomic-context/rnaseq/start_here/masterscript.R```

4. Visualize results as .html files in trip-genomic-context/rnaseq/plots directory. 

![Reproduced Figure](plots/6E_reproduced.png)


