################################################################################
#
#   START HERE
#
#   Click the "Source" button (top right corner of this panel) and wait.
#
#   This runs the whole TNBC RNAseq analysis:
#     1. installs the R packages it needs (first time only, 5-15 minutes)
#     2. downloads the public data from GEO (first time only, 73 MB)
#     3. runs the analysis script, scripts/01_analysis.R, in four stages:
#          the data, quality control, genes and pathways
#     4. opens the "out" folder, where the plots and tables are saved
#
#   You do not need to type or change anything.
#   Running it again is always safe: it only repeats the analysis.
#
################################################################################

## Locate the project folder, even when this file was opened on its own
## instead of through tnbc-brightness.Rproj
tnbc_find_project <- function() {
  is_project <- function(dir) {
    file.exists(file.path(dir, "renv.lock")) && dir.exists(file.path(dir, "scripts"))
  }
  candidates <- getwd()
  for (frame in sys.frames()) {
    if (!is.null(frame$ofile)) candidates <- c(candidates, dirname(frame$ofile))
  }
  ## RStudio's own function, so that no extra package is needed
  editor_file <- tryCatch(get(".rs.api.getSourceEditorContext", mode = "function")()$path,
                          error = function(e) NULL)
  if (length(editor_file) == 1 && nzchar(editor_file)) {
    candidates <- c(candidates, dirname(editor_file))
  }
  for (dir in candidates) {
    if (is_project(dir)) return(normalizePath(dir))
  }
  NULL
}

tnbc_project <- tnbc_find_project()
if (is.null(tnbc_project)) {
  stop("Cannot find the project folder.\n",
       "Close RStudio, double-click the file 'tnbc-brightness.Rproj', ",
       "open START_HERE.R and click 'Source' again.", call. = FALSE)
}
setwd(tnbc_project)

## Use the project's own package folder (no administrator rights needed)
if (!"renv" %in% loadedNamespaces()) {
  source("renv/activate.R")
}

## Step 1: install the packages (does nothing when they are already there)
source("scripts/setup-environment.R")
if (!isTRUE(TNBC_SETUP_OK)) {
  stop("The R packages could not be installed. Read the messages above, ",
       "check the internet connection and click 'Source' again.", call. = FALSE)
}

## Tell the "here" package where the project is. It is called this way so
## that RStudio does not show a "package not installed" warning for this file
## before the packages have been installed.
getExportedValue("here", "i_am")("START_HERE.R")

## Step 2: get the data (does nothing when they are already there)
source("scripts/00_get_data.R")

## Step 3: run the analysis

## The tables that are worth exploring afterwards, with what each one is
tnbc_tables <- c(
  samples         = "the patients: one row per patient, with arm and response",
  expr            = "the data: one row per gene, one column per patient",
  expr_filtered   = "the same, without the genes that are switched off",
  top             = "stage 3: one row per gene, the most convincing first",
  top_treat       = "stage 3: the same with the stricter test (treat)",
  hallmark_camera = "stage 4: Hallmark gene sets, method CAMERA",
  hallmark_fgsea  = "stage 4: Hallmark gene sets, method fgsea",
  reactome_camera = "stage 4: Reactome pathways, method CAMERA",
  reactome_fgsea  = "stage 4: Reactome pathways, method fgsea"
)

tnbc_run <- function(script) {
  cat("\n", strrep("#", 78), "\n## Running ", script, "\n", strrep("#", 78), "\n", sep = "")
  ok <- tryCatch({
    results <- new.env()
    source(file.path("scripts", script), local = results)
    ## Leave the main tables in the RStudio "Environment" panel
    for (name in intersect(names(tnbc_tables), ls(results))) {
      assign(name, get(name, envir = results), envir = globalenv())
    }
    TRUE
  }, error = function(e) {
    cat("\nERROR in ", script, ":\n  ", conditionMessage(e), "\n", sep = "")
    FALSE
  })
  graphics.off()
  ok
}

tnbc_results <- c(
  "01_analysis.R" = tnbc_run("01_analysis.R")
)

## Step 4: show where the results are
cat("\n", strrep("=", 78), "\n", sep = "")
cat("The results are in the folder:\n  ", file.path(tnbc_project, "out"), "\n\n", sep = "")
cat("  out/1_data              stage 1: the patients and a piece of the data\n")
cat("  out/2_quality_control   stage 2: quality control plots\n")
cat("  out/3_genes             stage 3: gene tables and plots\n")
cat("  out/4_pathways          stage 4: pathway tables and plots\n")
if (interactive() && all(tnbc_results)) {
  cat("\nYou can also explore the tables here in RStudio: click a name in the\n")
  cat("Environment panel (top right), or type for example  View(top)\n\n")
  for (name in names(tnbc_tables)) {
    cat(sprintf("  %-16s %s\n", name, tnbc_tables[[name]]))
  }
}
cat(strrep("=", 78), "\n", sep = "")

## The last line says how it went, so that it is what stays on screen
if (all(tnbc_results)) {
  cat("FINISHED. Everything worked.\n")
} else {
  cat("FINISHED WITH ERRORS in:", paste(names(tnbc_results)[!tnbc_results], collapse = ", "), "\n")
}

## Open the results folder in the file explorer (not during automated tests)
if (interactive() || !nzchar(Sys.getenv("CI"))) {
  try({
    tnbc_out <- normalizePath(file.path(tnbc_project, "out"))
    switch(Sys.info()[["sysname"]],
           Windows = shell.exec(tnbc_out),
           Darwin  = system2("open", shQuote(tnbc_out)),
           ## Linux: only when there is a desktop to open it with (not in a container)
           if (nzchar(Sys.which("xdg-open"))) system2("xdg-open", shQuote(tnbc_out), wait = FALSE))
  }, silent = TRUE)
}

## Report failure to the shell when run with Rscript (used by the automated tests)
if (!interactive() && !all(tnbc_results)) {
  quit(save = "no", status = 1)
}
