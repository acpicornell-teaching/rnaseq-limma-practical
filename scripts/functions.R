###############################################################################
##
## Small helper functions used by the analysis script
##
###############################################################################

## The same colours are used for the two groups in every figure
GROUP_COLOURS <- c(RD = "#E69F00", pCR = "#0072B2")

## Load the data prepared by scripts/00_get_data.R
load_brightness <- function() {
  file <- here::here("data", "brightness_ab.rds")
  if (!file.exists(file)) {
    stop("The data file is missing. Run START_HERE.R, or scripts/00_get_data.R, first.",
         call. = FALSE)
  }
  readRDS(file)
}

## Read a gene set file (GMT: one set per line, name + link + genes)
read_gmt <- function(file) {
  fields <- strsplit(readLines(file), "\t")
  sets <- lapply(fields, function(x) x[-(1:2)])
  names(sets) <- vapply(fields, `[`, character(1), 1)
  sets
}

load_gene_sets <- function() {
  list(
    hallmark = read_gmt(here::here("data", "h.all.v2025.1.Hs.symbols.gmt")),
    reactome = read_gmt(here::here("data", "c2.cp.reactome.v2025.1.Hs.symbols.gmt"))
  )
}

## Save a table as tab-separated text
save_table <- function(x, ..., row.names = TRUE) {
  write.table(x, file = here::here("out", ...), sep = "\t", quote = FALSE,
              col.names = if (row.names) NA else TRUE, row.names = row.names)
}

## Draw a plot into a PNG file inside the "out" folder
save_png <- function(..., width, height, plot) {
  png(filename = here::here("out", ...), width = width, height = height)
  on.exit(dev.off())
  force(plot)
  invisible(NULL)
}
