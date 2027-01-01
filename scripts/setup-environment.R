#!/usr/bin/env Rscript
################################################################################
# INSTALL THE R PACKAGES NEEDED BY THE ANALYSIS
################################################################################
#
# Works the same on Windows, macOS and Linux, from RStudio or from a terminal.
# It never asks questions and it is safe to run as many times as you want:
# when everything is already installed it finishes in a second.
#
# Usage:
#   RStudio:   open tnbc-brightness.Rproj, then run START_HERE.R (it calls this
#              script for you), or open this file and click "Source"
#   Terminal:  Rscript scripts/setup-environment.R
#
# Installation modes:
#   "latest" (default)
#       Installs the current pre-built version of every package for the R
#       version in use. On Windows and macOS nothing is compiled, so no
#       Rtools, Xcode, Homebrew or administrator rights are needed.
#   "exact"
#       Restores the exact package versions recorded in renv.lock (R 4.5.2,
#       Bioconductor 3.22) with renv. Meant for strict reproducibility; it
#       may compile packages from source. Select it before running:
#         Sys.setenv(TNBC_SETUP_MODE = "exact")
#
#
# The result is stored in TNBC_SETUP_OK (TRUE when all packages are usable).
#
################################################################################

tnbc_setup <- function() {

  ## Packages loaded by scripts/01_analysis.R
  needed <- c("limma", "statmod", "fgsea",
              "ggplot2", "ggrepel", "pheatmap", "cowplot",
              "here")

  is_installed <- function(pkgs) {
    vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)
  }

  banner <- function(title) {
    cat("\n", strrep("=", 78), "\n", title, "\n", strrep("=", 78), "\n\n", sep = "")
  }

  banner("CHECKING R PACKAGES")

  ## The project folder must be the working directory
  if (!file.exists("renv.lock") || !dir.exists("scripts")) {
    cat("ERROR: R is not working inside the project folder.\n")
    cat("  Current folder: ", getwd(), "\n", sep = "")
    cat("  Close RStudio, double-click the file 'tnbc-brightness.Rproj' and try again.\n\n")
    return(FALSE)
  }

  mode <- tolower(Sys.getenv("TNBC_SETUP_MODE", "latest"))
  if (!mode %in% c("latest", "exact")) {
    cat("ERROR: TNBC_SETUP_MODE must be 'latest' or 'exact', not '", mode, "'.\n\n", sep = "")
    return(FALSE)
  }

  r_version <- getRversion()
  cat("R version:     ", as.character(r_version), "\n", sep = "")
  cat("Package folder:", .libPaths()[1], "\n")
  cat("Install mode:  ", mode, "\n\n", sep = "")

  if (r_version < "4.5.0") {
    cat("WARNING: this R version is old. If the installation below fails,\n")
    cat("  install the current R from https://cran.r-project.org and try again.\n\n")
  }

  ## Give slow connections time to download the larger packages
  old_options <- options(timeout = max(600, getOption("timeout")))
  on.exit(options(old_options), add = TRUE)

  if (mode == "exact") {

    cat("Restoring the exact versions recorded in renv.lock...\n")
    cat("This may take 10-30 minutes the first time.\n\n")
    restored <- tryCatch({
      if (!requireNamespace("renv", quietly = TRUE)) {
        utils::install.packages("renv", repos = "https://cloud.r-project.org")
      }
      options(renv.consent = TRUE)
      renv::restore(prompt = FALSE)
      TRUE
    }, error = function(e) {
      cat("\nERROR while restoring packages:\n  ", conditionMessage(e), "\n", sep = "")
      FALSE
    })
    if (!restored) {
      cat("\nCheck your internet connection and, on Linux, the system libraries\n")
      cat("listed in README.md. Then run this script again.\n\n")
    }

  } else {

    missing <- needed[!is_installed(needed)]

    if (length(missing) == 0) {
      cat("All packages are already installed. Nothing to do.\n")
    } else {
      cat("Packages to install:", paste(missing, collapse = ", "), "\n")
      cat("This needs an internet connection and takes 5-15 minutes the first time.\n")
      cat("Lots of text will scroll by: that is normal. Please wait until you see\n")
      cat("the INSTALLATION SUMMARY.\n\n")

      if (Sys.info()[["sysname"]] == "Linux") {
        cat("NOTE (Linux): packages are compiled from source. If this fails,\n")
        cat("  install the system libraries listed in README.md first.\n\n")
      }

      ## Use plain CRAN plus the Bioconductor release that matches this R
      ## version (not the repositories pinned in renv.lock), and never try
      ## to compile a package when a pre-built one exists
      options(repos = c(CRAN = "https://cloud.r-project.org"),
              install.packages.compile.from.source = "never")

      tryCatch({
        if (!requireNamespace("BiocManager", quietly = TRUE)) {
          utils::install.packages("BiocManager")
        }
        BiocManager::install(missing, update = FALSE, ask = FALSE)
      }, error = function(e) {
        cat("\nERROR while installing packages:\n  ", conditionMessage(e), "\n", sep = "")
      })
    }
  }

  banner("INSTALLATION SUMMARY")

  installed <- is_installed(needed)
  for (pkg in needed) {
    if (installed[[pkg]]) {
      cat(sprintf("  OK       %-14s %s\n", pkg, as.character(utils::packageVersion(pkg))))
    } else {
      cat(sprintf("  MISSING  %-14s\n", pkg))
    }
  }

  if (all(installed)) {
    cat("\nAll packages are ready. You can now run the analysis (START_HERE.R).\n\n")
  } else {
    cat("\nSome packages could not be installed:",
        paste(needed[!installed], collapse = ", "), "\n")
    cat("  1. Check that the computer is connected to the internet.\n")
    cat("  2. Run this script again (it only retries what is missing).\n")
    cat("  3. If it still fails, install the current R from\n")
    cat("     https://cran.r-project.org and try again.\n\n")
  }

  all(installed)
}

TNBC_SETUP_OK <- tnbc_setup()

## Report success or failure to the shell when run with Rscript
if (!interactive() && sys.nframe() == 0L) {
  quit(save = "no", status = if (isTRUE(TNBC_SETUP_OK)) 0 else 1)
}
