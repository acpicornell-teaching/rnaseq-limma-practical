###############################################################################
##
## THE ANALYSIS: what is different, before treatment, in the tumours that
## will respond completely to chemotherapy (pCR) compared with those that
## will not (RD)?
##
## Public BrighTNess data (GEO GSE164458), arms A and B: 359 patients.
## Author: Antonio C. Picornell
##
## HOW TO READ THIS SCRIPT
##   - Lines that start with ## are comments for people. R ignores them.
##   - The script has four stages, the same as the student guide. Each stage
##     saves its results in its own folder inside "out":
##
##       Stage 1  The data             What do we have?           out/1_data
##       Stage 2  Quality control      Can the patients be        out/2_quality_control
##                                     compared with one another?
##       Stage 3  Genes                Which genes differ         out/3_genes
##                                     between pCR and RD?
##       Stage 4  Pathways             Which biological           out/4_pathways
##                                     functions differ?
##
##     Stage 5, the conclusion, is not here: you write it.
##
## A NOTE ON THE METHOD
##   The values published in GEO are already normalised and on a log2 scale.
##   For this kind of data limma recommends the "limma-trend" method: lmFit()
##   followed by eBayes(trend = TRUE). voom() needs raw counts and is NOT used.
##
###############################################################################

suppressPackageStartupMessages({
  library("limma")
  library("fgsea")
  library("ggplot2")
  library("ggrepel")
  library("pheatmap")
  library("here")
})
source(here("scripts", "functions.R"))

## Smallest change of interest for treat(): 1.2-fold
TREAT_FC <- 1.2
## fgsea uses random sampling: a fixed seed gives the same result in every run
FGSEA_SEED <- 42

for (folder in c("1_data", "2_quality_control", "3_genes", "4_pathways")) {
  dir.create(here("out", folder), recursive = TRUE, showWarnings = FALSE)
}

stage <- function(title, question) {
  cat("\n", strrep("=", 78), "\n", title, "\n", question, "\n", strrep("=", 78), "\n\n",
      sep = "")
}
## A short line under the title of a plot that says what each dot or line is
reading_key <- function(text) mtext(text, side = 3, line = 0.3, cex = 0.9, col = "grey30")

###############################################################################
stage("STAGE 1. THE DATA", "What do we have?")
###############################################################################

brightness <- load_brightness()
## expr: the expression values. One row per gene, one column per patient
expr <- brightness$expr
## samples: what we know about each patient. One row per patient
samples <- brightness$samples
gene_sets <- load_gene_sets()

cat("Genes:", nrow(expr), " Patients:", ncol(expr), "\n\n")

cat("The first patients (table 'samples'):\n")
print(head(samples[, c("patient", "arm", "response")]), row.names = FALSE)

## A small piece of the big table, with seven well-known genes
example_genes <- intersect(c("ESR1", "PGR", "ERBB2", "MKI67", "GZMB", "ACTB", "INS"),
                           rownames(expr))
cat("\nA small piece of the expression table (table 'expr'), log2 values:\n")
print(round(expr[example_genes, 1:6], 2))

## How many patients are there in each group and in each treatment arm?
cat("\nPatients in each treatment arm and response group:\n")
print(table(arm = samples$arm, response = samples$response))

save_table(samples, "1_data", "patients.txt", row.names = FALSE)
save_table(round(expr[example_genes, 1:6], 2), "1_data", "expression_example.txt")

## If you ever need to leave a patient out of the analysis, this is the place:
## the patient has to disappear from BOTH tables, 'samples' and 'expr',
## before anything is calculated.

###############################################################################
stage("STAGE 2. QUALITY CONTROL", "Can the patients be compared with one another?")
###############################################################################

## --- Filter: remove the genes that are switched off in these tumours -------
## A gene is kept when its log2 value is above 1 in a number of patients equal
## to 70% of the smallest group
min_patients <- ceiling(0.7 * min(table(samples$response)))
keep <- rowSums(expr > 1) >= min_patients
expr_filtered <- expr[keep, ]
cat("Genes with log2 value > 1 in at least", min_patients, "patients:",
    nrow(expr_filtered), "of", nrow(expr), "\n")

patient_colours <- GROUP_COLOURS[as.character(samples$response)]
annotation <- data.frame(Response = samples$response, Arm = samples$arm,
                         row.names = samples$patient)
annotation_colours <- list(Response = GROUP_COLOURS, Arm = c(A = "grey30", B = "grey80"))
group_legend <- function(position = "topright", ...) {
  legend(position, legend = names(GROUP_COLOURS), title = "Response", ...)
}

## 1. Number of genes detected in each patient
detected <- colSums(expr > 1)
cat("Genes detected per patient: min", min(detected), " median", median(detected),
    " max", max(detected), "\n")
save_png("2_quality_control", "1_detected_genes.png", width = 1000, height = 600, plot = {
  by_size <- order(detected)
  barplot(detected[by_size], col = patient_colours[by_size], border = NA, space = 0,
          ylim = c(0, 1.25 * max(detected)),
          names.arg = rep("", length(detected)), xlab = "Patients, sorted",
          ylab = "Genes with log2 value > 1", main = "Genes detected per patient")
  reading_key("One bar per patient, from the one with fewest genes to the one with most")
  group_legend("topleft", fill = GROUP_COLOURS, bg = "white")
})

## 2. Distribution of expression, before and after the filter
draw_densities <- function(x, title) {
  curves <- apply(x, 2, density, from = 0, to = 12, n = 200)
  plot(NULL, xlim = c(0, 12), ylim = c(0, max(sapply(curves, function(d) max(d$y)))),
       xlab = "log2 expression", ylab = "Density (share of the genes)", main = title)
  for (i in seq_along(curves)) lines(curves[[i]], col = patient_colours[i])
  reading_key("One line per patient")
  group_legend(col = GROUP_COLOURS, lwd = 2)
}
save_png("2_quality_control", "2_density.png", width = 1200, height = 600, plot = {
  par(mfrow = c(1, 2))
  draw_densities(expr, "All genes")
  draw_densities(expr_filtered, "After removing the genes that are switched off")
})

## 3. Expression per patient
save_png("2_quality_control", "3_expression_boxplot.png", width = 1200, height = 600, plot = {
  boxplot(expr_filtered, outline = FALSE, col = patient_colours, border = patient_colours,
          medcol = "black", whisklty = 1, staplelty = 0, xaxt = "n",
          xlab = "Patients", ylab = "log2 expression", main = "Expression per patient")
  reading_key("One box per patient, with all its genes. Black mark: the median")
  group_legend(fill = GROUP_COLOURS, bg = "white")
})

## 4. A map of the patients: MDS
mds <- plotMDS(expr_filtered, plot = FALSE)
mds_axis <- paste0("Dimension ", 1:2, " (", round(100 * mds$var.explained[1:2]),
                   "% of the differences)")
save_png("2_quality_control", "4_MDS.png", width = 700, height = 700, plot = {
  plot(mds$x, mds$y, col = patient_colours, pch = 19, xlab = mds_axis[1], ylab = mds_axis[2],
       main = "A map of the patients (MDS)")
  reading_key("One dot per patient. Close dots are similar tumours")
  group_legend(col = GROUP_COLOURS, pch = 19)
})

## 5. The same map with another method: PCA
pca <- prcomp(t(expr_filtered))
pca_var <- round(100 * pca$sdev^2 / sum(pca$sdev^2), 1)
cat("PCA: PC1", pca_var[1], "%  PC2", pca_var[2], "%\n")
save_png("2_quality_control", "5_PCA.png", width = 800, height = 700, plot = print(
  ggplot(data.frame(pca$x[, 1:2], samples), aes(PC1, PC2, colour = response, shape = arm)) +
    geom_point(size = 3, alpha = 0.8) +
    scale_colour_manual(values = GROUP_COLOURS) +
    labs(title = "A map of the patients (PCA)",
         subtitle = "One dot per patient. Close dots are similar tumours",
         colour = "Response", shape = "Arm",
         x = paste0("PC1 (", pca_var[1], "% of the differences)"),
         y = paste0("PC2 (", pca_var[2], "% of the differences)")) +
    theme_bw(base_size = 16)
))

## 6. How similar is each patient to every other patient?
patient_cor <- cor(expr_filtered, method = "spearman")
cat("Correlation between patients: min", round(min(patient_cor), 2), " median",
    round(median(patient_cor[upper.tri(patient_cor)]), 2), "\n")
save_png("2_quality_control", "6_correlation.png", width = 900, height = 800, plot =
  pheatmap(patient_cor, main = "How similar are the patients? (Spearman correlation)",
           color = colorRampPalette(c("blue", "white", "red"))(50),
           annotation_col = annotation, annotation_colors = annotation_colours,
           show_rownames = FALSE, show_colnames = FALSE))

###############################################################################
stage("STAGE 3. GENES", "Which genes differ between pCR and RD?")
###############################################################################

## The model compares pCR with RD and takes the treatment arm into account
design <- model.matrix(~ response + arm, data = samples)
fit <- eBayes(lmFit(expr_filtered, design), trend = TRUE, robust = TRUE)

## top: the result. One row per gene, the most convincing genes first
top <- topTable(fit, coef = "responsepCR", number = Inf, sort.by = "P")
save_table(top, "3_genes", "DE_standard.txt")

significant <- top$adj.P.Val < 0.05
cat("Genes tested:", nrow(top), "\n")
cat("Genes with P < 0.05, not corrected:", sum(top$P.Value < 0.05), "\n")
cat("Significant genes (adjusted P < 0.05):", sum(significant),
    "| higher in pCR:", sum(significant & top$logFC > 0),
    "| lower in pCR:", sum(significant & top$logFC < 0), "\n")
cat("Largest significant change (fold):",
    round(2^max(abs(top$logFC[significant])), 2), "\n")

## A stricter question: is the change demonstrably larger than TREAT_FC?
fit_treat <- treat(lmFit(expr_filtered, design), fc = TREAT_FC, trend = TRUE, robust = TRUE)
top_treat <- topTreat(fit_treat, coef = "responsepCR", number = Inf, sort.by = "P")
save_table(top_treat, "3_genes", "DE_treat.txt")
cat("Genes demonstrably changing more than ", TREAT_FC, "-fold (treat, adjusted P < 0.05): ",
    sum(top_treat$adj.P.Val < 0.05), "\n", sep = "")

## 1. Mean-variance trend: the check of the limma-trend method
save_png("3_genes", "1_mean_variance.png", width = 700, height = 700, plot = {
  plotSA(fit, main = "Mean-variance trend", xlab = "Average log2 expression of the gene",
         ylab = "Variability between patients, sqrt(sigma)")
  reading_key("One dot per gene. Blue line: the trend")
})

## 2. Volcano plot
volcano <- data.frame(gene = rownames(top), logFC = top$logFC, logP = -log10(top$P.Value),
                      Result = ifelse(!significant, "Not significant",
                               ifelse(top$logFC > 0, "Higher in pCR", "Lower in pCR")))
save_png("3_genes", "2_volcano.png", width = 900, height = 800, plot = print(
  ggplot(volcano, aes(logFC, logP)) +
    geom_point(aes(colour = Result), size = 1.3, alpha = 0.6) +
    geom_hline(yintercept = -log10(0.05), linetype = "dashed", colour = "grey40") +
    geom_vline(xintercept = c(-1, 1), linetype = "dashed", colour = "grey40") +
    geom_text_repel(data = volcano[1:20, ], aes(label = gene), size = 4,
                    max.overlaps = Inf, seed = 1) +
    scale_colour_manual(values = c("Higher in pCR" = GROUP_COLOURS[["pCR"]],
                                   "Lower in pCR" = GROUP_COLOURS[["RD"]],
                                   "Not significant" = "grey70")) +
    labs(title = "Volcano plot: pCR compared with RD",
         subtitle = "One dot per gene. To the right: higher in pCR. Upwards: stronger evidence",
         x = "log2 fold change", y = "-log10(P-value)", colour = NULL) +
    theme_bw(base_size = 16) +
    theme(legend.position = "bottom")
))

## 3. MA plot
status <- decideTests(fit)[, "responsepCR"]
status <- c("Lower in pCR", "Not significant", "Higher in pCR")[status + 2]
save_png("3_genes", "3_MA_plot.png", width = 900, height = 700, plot = {
  plotMA(fit, coef = "responsepCR", status = status, main = "MA plot",
         xlab = "Average log2 expression of the gene", ylab = "log2 fold change",
         values = c("Higher in pCR", "Lower in pCR"),
         hl.col = GROUP_COLOURS[c("pCR", "RD")], hl.cex = 0.6, bg.col = "grey70",
         legend = "topright")
  reading_key("One dot per gene. Upwards: higher in pCR")
})

## 4. Boxplots of the four most significant genes
save_png("3_genes", "4_boxplot_top4.png", width = 800, height = 800, plot = {
  par(mfrow = c(2, 2))
  for (gene in rownames(top)[1:4]) {
    boxplot(expr_filtered[gene, ] ~ samples$response, main = gene, xlab = "",
            ylab = "log2 expression", col = GROUP_COLOURS, las = 1)
  }
})

## 5. Heatmap of the 50 most significant genes
save_png("3_genes", "5_heatmap_top50.png", width = 1000, height = 900, plot = {
  scaled <- t(scale(t(expr_filtered[rownames(top)[1:50], ])))
  scaled <- pmax(pmin(scaled, 3), -3)      # a few extreme values hide the rest
  pheatmap(scaled, main = "The 50 most significant genes (rows) in every patient (columns)",
           color = colorRampPalette(c("blue", "white", "red"))(50),
           annotation_col = annotation, annotation_colors = annotation_colours,
           show_colnames = FALSE, fontsize_row = 9)
})

###############################################################################
stage("STAGE 4. PATHWAYS", "Which biological functions differ?")
###############################################################################

## fgsea works on the list of all the genes, sorted from the most increased in
## pCR to the most increased in RD (by their t statistic)
ranking <- sort(setNames(top$t, rownames(top)), decreasing = TRUE)
camera_results <- list()
fgsea_results <- list()

for (collection in names(gene_sets)) {
  sets <- gene_sets[[collection]]

  ## Method 1: camera
  index <- ids2indices(sets, rownames(expr_filtered), remove.empty = TRUE)
  index <- index[lengths(index) >= 15 & lengths(index) <= 500]
  cam <- camera(expr_filtered, index, design, contrast = 2, inter.gene.cor = 0.01,
                trend.var = TRUE)
  camera_results[[collection]] <- cam
  save_table(cam, "4_pathways", paste0("camera_", collection, "_all.txt"))
  save_table(cam[cam$FDR < 0.05, ], "4_pathways",
             paste0("camera_", collection, "_significant.txt"))

  ## Method 2: fgsea
  set.seed(FGSEA_SEED)
  fg <- fgsea(pathways = sets, stats = ranking, minSize = 15, maxSize = 500, nPermSimple = 10000,
              BPPARAM = BiocParallel::SerialParam(progressbar = FALSE))
  fg <- as.data.frame(fg[order(fg$pval), ])
  ## fgsea cannot calculate a P-value for a few sets (NA): they are not counted
  fg_significant <- !is.na(fg$padj) & fg$padj < 0.05
  ## Keep the genes of the leading edge as text, so that the table can be saved
  fg$leadingEdge <- vapply(fg$leadingEdge, paste, character(1), collapse = ",")
  fgsea_results[[collection]] <- fg
  save_table(fg, "4_pathways", paste0("fgsea_", collection, "_all.txt"), row.names = FALSE)
  save_table(fg[fg_significant, ], "4_pathways",
             paste0("fgsea_", collection, "_significant.txt"), row.names = FALSE)

  cat(collection, "\n")
  cat("  camera:", sum(cam$FDR < 0.05), "of", nrow(cam), "significant |",
      sum(cam$FDR < 0.05 & cam$Direction == "Up"), "higher in pCR\n")
  cat("  fgsea: ", sum(fg_significant), "of", nrow(fg), "significant |",
      sum(fg_significant & fg$NES > 0), "higher in pCR |",
      sum(is.na(fg$padj)), "without P-value\n")
}

## Enrichment plots of the three most significant Hallmark sets
best <- fgsea_results$hallmark$pathway[1:3]
panels <- lapply(best, function(name) {
  plotEnrichment(gene_sets$hallmark[[name]], ranking) +
    labs(title = sub("HALLMARK_", "", name), y = "enrichment score",
         x = "all genes: higher in pCR (left) to higher in RD (right)")
})
save_png("4_pathways", "enrichment_hallmark.png", width = 1200, height = 400,
         plot = print(cowplot::plot_grid(plotlist = panels, nrow = 1)))

## Easier names for the four tables of this stage
hallmark_camera <- camera_results$hallmark
hallmark_fgsea <- fgsea_results$hallmark
reactome_camera <- camera_results$reactome
reactome_fgsea <- fgsea_results$reactome

###############################################################################
stage("THE ANALYSIS IS COMPLETE", "Stage 5, the conclusion, is yours.")
###############################################################################

writeLines(capture.output(sessionInfo()), here("out", "session_info.txt"))
cat("Results saved in:", here("out"), "\n")
