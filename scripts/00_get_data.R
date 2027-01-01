###############################################################################
##
## Get the public BrighTNess data from GEO (accession GSE164458)
##
## Downloads two files from NCBI GEO (about 73 MB in total), checks them, keeps
## the patients of the two carboplatin arms and saves data/brightness_ab.rds.
## It only downloads what is missing, so it is safe to run it many times.
##
## Without internet: put the two .gz files in the "data" folder by hand, or
## copy a brightness_ab.rds prepared on another computer.
##
###############################################################################

local({

  GEO_URL <- "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE164nnn/GSE164458"
  EXPR_FILE <- "GSE164458_BrighTNess_RNAseq_log2_Processed_ASTOR.txt.gz"
  EXPR_MD5 <- "eabfb2848e0f3c85c16b182568f39da9"
  META_FILE <- "GSE164458_series_matrix.txt.gz"

  ## Arm A: carboplatin + veliparib + paclitaxel
  ## Arm B: carboplatin + paclitaxel
  ## (arm C, paclitaxel without carboplatin, is not used)
  ARMS <- c("A", "B")

  data_dir <- here::here("data")
  out_file <- file.path(data_dir, "brightness_ab.rds")

  if (file.exists(out_file)) {
    cat("The data are ready:", out_file, "\n")
    return(invisible(NULL))
  }

  old_options <- options(timeout = max(1800, getOption("timeout")))
  on.exit(options(old_options), add = TRUE)

  ## Download to a temporary name, so that an interrupted download is never
  ## mistaken for a complete file
  download <- function(url, file, md5 = NULL) {
    dest <- file.path(data_dir, file)
    is_good <- function(path) {
      file.exists(path) && (is.null(md5) || identical(unname(tools::md5sum(path)), md5))
    }
    if (is_good(dest)) return(dest)
    part <- paste0(dest, ".part")
    for (attempt in 1:3) {
      cat("Downloading ", file, " (attempt ", attempt, " of 3)...\n", sep = "")
      status <- tryCatch(utils::download.file(url, part, mode = "wb"),
                         error = function(e) { cat("  ", conditionMessage(e), "\n"); 1 })
      if (identical(as.integer(status), 0L) && is_good(part)) {
        file.rename(part, dest)
        return(dest)
      }
      unlink(part)
    }
    stop("Could not download ", file, " from GEO. ",
         "Check the internet connection and try again.", call. = FALSE)
  }

  expr_path <- download(paste0(GEO_URL, "/suppl/", EXPR_FILE), EXPR_FILE, EXPR_MD5)
  meta_path <- download(paste0(GEO_URL, "/matrix/", META_FILE), META_FILE)

  ## --- Patients -------------------------------------------------------------
  cat("Reading the patient information...\n")
  con <- gzfile(meta_path)
  meta_lines <- readLines(con)
  close(con)
  get_rows <- function(field) {
    rows <- grep(paste0("^!", field, "\t"), meta_lines, value = TRUE)
    lapply(strsplit(rows, "\t"), function(x) gsub('"', "", x[-1]))
  }
  characteristics <- do.call(rbind, get_rows("Sample_characteristics_ch1"))
  ## Each cell is "name: value"; search by name inside each patient
  get_value <- function(name) {
    prefix <- paste0(name, ": ")
    apply(characteristics, 2, function(x) {
      hit <- x[startsWith(x, prefix)]
      if (length(hit) == 1) substring(hit, nchar(prefix) + 1) else NA_character_
    })
  }
  samples <- data.frame(
    patient = sub("_RNAseq.*$", "", get_rows("Sample_title")[[1]]),
    geo = get_rows("Sample_geo_accession")[[1]],
    arm = get_value("planned_arm_code"),
    response = get_value("pathologic_complete_response"),
    rcb = get_value("residual_cancer_burden_class"),
    nodes = get_value("pretreatment_lymphnode_stage")
  )

  ## --- Expression -----------------------------------------------------------
  cat("Reading the expression matrix (this takes a few seconds)...\n")
  con <- gzfile(expr_path)
  header <- gsub('"', "", strsplit(readLines(con, n = 1), "\t")[[1]])
  close(con)
  columns <- scan(gzfile(expr_path), skip = 1, sep = "\t", quote = '"', quiet = TRUE,
                  what = c(list(""), rep(list(0), length(header) - 1)))
  expr <- do.call(cbind, columns[-1])
  dimnames(expr) <- list(columns[[1]], header[-1])

  ## --- Keep arms A and B, same order in both tables --------------------------
  samples <- samples[samples$arm %in% ARMS & samples$response %in% c("RD", "pCR"), ]
  stopifnot(all(samples$patient %in% colnames(expr)), !anyDuplicated(samples$patient),
            !anyDuplicated(rownames(expr)), !anyNA(expr))
  expr <- expr[, samples$patient]
  samples$response <- factor(samples$response, levels = c("RD", "pCR"))
  samples$arm <- factor(samples$arm, levels = ARMS)
  rownames(samples) <- samples$patient

  ## The numbers published in GEO; if they change, the guide is out of date
  if (!identical(as.vector(table(samples$response)), c(163L, 196L))) {
    warning("The number of patients differs from the one described in the guide.",
            call. = FALSE)
  }

  tmp <- paste0(out_file, ".part")
  saveRDS(list(expr = expr, samples = samples), tmp)
  file.rename(tmp, out_file)
  cat("Saved:", out_file, "\n")
  cat(" ", nrow(expr), "genes,", ncol(expr), "patients\n")
  print(table(arm = samples$arm, response = samples$response))
})
