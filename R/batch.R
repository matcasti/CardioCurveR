#' Process many RR recordings in one call
#'
#' Reads, cleans and analyses a folder of files, a vector of file paths or a
#' list of recordings already in memory, and binds every result into one data
#' frame with one block of rows per recording. A recording that fails does not
#' stop the batch: its row carries `status = "error"` and the error message, so
#' large studies can be processed unattended and the problems reviewed later.
#'
#' `fun` receives each recording as an [rri] object (cleaned when `clean =
#' TRUE`) and may return a one-row data frame (e.g. [hrv_metrics()]), a data
#' frame with several rows (e.g. [hrv_windowed()]), a named vector (e.g.
#' `coef()` of a fitted model) or a list of scalars. With `fun = NULL` the
#' cleaned beats of every recording are returned in long format.
#'
#' @param x A directory (or several), a character vector of file paths, or a
#'   named list of `rri` objects, data frames or numeric vectors.
#' @param fun Function applied to each recording, or `NULL`.
#' @param ... Further arguments passed to `fun`.
#' @param pattern Regular expression selecting files when `x` is a directory.
#' @param recursive Search sub-directories.
#' @param read_args List of arguments for [read_rri()] (e.g.
#'   `list(unit = "s", column = "RR")`).
#' @param clean Clean each recording with [clean_rri()] before `fun`.
#' @param clean_args List of arguments for [clean_rri()].
#' @param workers Number of parallel workers. On Windows a socket cluster is
#'   used, which needs CardioCurveR to be installed.
#' @param progress Show a progress bar (sequential runs only).
#'
#' @returns A data frame with `id`, `source` (file path, or `NA` for objects
#'   in memory), `status` (`"ok"` or `"error"`), `message` (error or warnings),
#'   `n_total` (beats in the recording), `artifact_pct` (when cleaning) and the columns returned by `fun`.
#'   Write it to disk with `data.table::fwrite()` or `write.csv()`.
#'
#' @seealso [read_rri()] for the formats that can be read.
#'
#' @examples
#' # Three recordings written to a temporary folder
#' dir <- file.path(tempdir(), "rr_batch")
#' dir.create(dir, showWarnings = FALSE)
#' set.seed(1)
#' for (i in 1:3) writeLines(as.character(round(800 + 40 * rnorm(400))),
#'                           file.path(dir, sprintf("subject_%02d.txt", i)))
#'
#' # Standard HRV indices for every file
#' rri_batch(dir, hrv_metrics, domains = "time")
#'
#' # Any custom summary
#' rri_batch(dir, function(r) c(mean_hr = mean(60000 / r$RRi), n = nrow(r)))
#'
#' # Recordings already in memory, e.g. split by subject
#' recs <- split(sim_RRi$RRi_simulated, rep(1:2, length.out = nrow(sim_RRi)))
#' rri_batch(recs, hrv_metrics, domains = "time", clean = FALSE)
#'
#' @export
rri_batch <- function(x, fun = hrv_metrics, ..., pattern = "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$",
                      recursive = FALSE, read_args = list(), clean = TRUE, clean_args = list(),
                      workers = 1L, progress = interactive()) {
  .check_flag(clean, "clean"); .check_flag(progress, "progress")
  .check_scalar(workers, "workers", lower = 1)
  if (!is.null(fun)) fun <- match.fun(fun)
  items <- .batch_items(x, pattern, recursive)
  if (!length(items)) stop("No recordings found.", call. = FALSE)
  extra <- list(...)

  one <- function(i) .batch_one(items[[i]], names(items)[i], fun, extra, read_args,
                                clean, clean_args)
  n <- length(items); workers <- min(as.integer(workers), n)
  res <- if (workers > 1L && .Platform$OS.type == "unix") {
    parallel::mclapply(seq_len(n), one, mc.cores = workers)
  } else if (workers > 1L) {
    cl <- parallel::makeCluster(workers)
    on.exit(parallel::stopCluster(cl), add = TRUE)
    parallel::clusterEvalQ(cl, library(CardioCurveR))
    parallel::parLapply(cl, seq_len(n), one)
  } else {
    pb <- if (progress && n > 1L) utils::txtProgressBar(max = n, style = 3) else NULL
    out <- vector("list", n)
    for (i in seq_len(n)) {
      out[[i]] <- one(i)
      if (!is.null(pb)) utils::setTxtProgressBar(pb, i)
    }
    if (!is.null(pb)) close(pb)
    out
  }

  out <- as.data.frame(data.table::rbindlist(res, fill = TRUE))
  n_err <- sum(out$status[!duplicated(out$id)] == "error")
  if (n_err) message(sprintf("%d of %d recording(s) failed; see the `message` column.", n_err, n))
  out
}

#' Named list of inputs: files (from directories or paths) or objects.
#' @noRd
.batch_items <- function(x, pattern, recursive) {
  if (is.character(x)) {
    dirs <- x[dir.exists(x)]
    files <- c(x[!dir.exists(x)],
               unlist(lapply(dirs, list.files, pattern = pattern, full.names = TRUE,
                             recursive = recursive, ignore.case = TRUE)))
    missing <- files[!file.exists(files)]
    if (length(missing)) stop("File(s) not found: ", paste(missing, collapse = ", "), call. = FALSE)
    id <- sub("\\.(gz)$", "", basename(files), ignore.case = TRUE)
    id <- make.unique(tools::file_path_sans_ext(id), sep = "_")
    return(stats::setNames(as.list(files), id))
  }
  if (is.data.frame(x) || is.numeric(x)) x <- list(x)
  if (!is.list(x)) stop("`x` must be paths, a directory or a list of recordings.", call. = FALSE)
  nm <- names(x) %||% rep("", length(x))
  nm[!nzchar(nm)] <- paste0("rec_", seq_along(x))[!nzchar(nm)]
  stats::setNames(x, make.unique(nm, sep = "_"))
}

#' Process one recording; never throws.
#' @noRd
.batch_one <- function(item, id, fun, extra, read_args, clean, clean_args) {
  src <- if (is.character(item)) item else NA_character_
  warns <- character(0)
  res <- withCallingHandlers(tryCatch({
    r <- if (is.character(item)) do.call(read_rri, c(list(item), read_args)) else .as_rri_input(item)
    if (clean) r <- do.call(clean_rri, c(list(r), clean_args))
    val <- if (is.null(fun)) as.data.frame(r) else .as_row(do.call(fun, c(list(r), extra)))
    info <- data.frame(n_total = nrow(r))
    if (clean) info$artifact_pct <- 100 * attr(r, "cleaning")$share_flagged
    list(ok = TRUE, info = info, val = val)
  }, error = function(e) list(ok = FALSE, msg = conditionMessage(e))),
  warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") })

  head <- data.frame(id = id, source = src, status = if (res$ok) "ok" else "error",
                     message = if (res$ok) paste(warns, collapse = " | ") else res$msg)
  if (!res$ok) return(head)
  val <- res$val
  info <- res$info[, setdiff(names(res$info), names(val)), drop = FALSE]  # fun's columns win
  if (!ncol(info)) info <- NULL
  if (!nrow(val)) return(cbind(head, res$info))
  if (is.null(info)) return(cbind(head[rep(1L, nrow(val)), , drop = FALSE], val, row.names = NULL))
  cbind(head[rep(1L, nrow(val)), , drop = FALSE], info[rep(1L, nrow(val)), , drop = FALSE],
        val, row.names = NULL)
}

#' Coerce a function result to a data frame.
#' @noRd
.as_row <- function(v) {
  if (is.data.frame(v)) { v <- as.data.frame(v); class(v) <- "data.frame"; return(v) }
  if (is.atomic(v) && !is.null(names(v))) return(as.data.frame(as.list(v)))
  if (is.list(v) && !is.null(names(v)) && all(lengths(v) == 1L)) return(as.data.frame(v))
  stop("`fun` must return a data frame, a named vector or a named list of scalars.",
       call. = FALSE)
}
