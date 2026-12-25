#' Read a shade table
#'
#' Reads the CIELAB coordinates of a shade guide that you measured or took from
#' a published source. The package ships no table of any commercial guide.
#'
#' A JSON file has the elements `name`, `provenance` and `shades`, as in the
#' example that comes with the package. Reading it requires the
#' \pkg{jsonlite} package. A CSV file has one shade per row. In both, each shade
#' needs a `name` and the columns `L`, `a` and `b`; other columns, such as
#' `group` or standard deviations, are kept.
#'
#' Coordinates mean little without knowing how they were obtained. The function
#' warns when the provenance (status, method, instrument, illuminant and
#' observer) is missing or incomplete.
#'
#' @param file Path to a `.json` or `.csv` file.
#'
#' @return A data frame with one row per shade. The provenance is kept in the
#'   attribute `"provenance"`, and the name of the guide in `"table_name"`.
#'
#' @seealso [nearest_shade()]
#'
#' @examples
#' # An example file with invented numbers, only to show the format
#' file <- system.file("extdata", "example-table.json", package = "dentcolor")
#' if (requireNamespace("jsonlite", quietly = TRUE)) {
#'   shades <- read_shade_table(file)
#'   shades
#'   attr(shades, "provenance")$status
#' }
#' @export
read_shade_table <- function(file) {
  if (!is.character(file) || length(file) != 1L || !file.exists(file)) {
    stop("`file` must be the path to an existing file.", call. = FALSE)
  }
  if (grepl("\\.json$", file, ignore.case = TRUE)) {
    if (!requireNamespace("jsonlite", quietly = TRUE)) {
      stop("Reading a JSON table requires the 'jsonlite' package.", call. = FALSE)
    }
    raw <- jsonlite::fromJSON(file)
    shades <- raw$shades
    provenance <- as.list(raw$provenance)
    table_name <- raw$name
  } else {
    shades <- utils::read.csv(file, stringsAsFactors = FALSE, encoding = "UTF-8")
    provenance <- list()
    table_name <- NULL
  }
  shades <- check_shades(shades)
  needed <- c("status", "method", "instrument", "illuminant", "observer")
  filled <- vapply(needed, function(k) {
    v <- provenance[[k]]
    length(v) == 1L && !is.na(v) && nzchar(v)
  }, logical(1L))
  if (!all(filled)) {
    warning(
      "Shade table without complete provenance. Missing: ",
      paste(needed[!filled], collapse = ", "),
      ". Say so if you publish results based on it.",
      call. = FALSE
    )
  }
  attr(shades, "table_name") <- table_name
  attr(shades, "provenance") <- provenance
  shades
}

check_shades <- function(x) {
  cols <- c("name", "L", "a", "b")
  if (!is.data.frame(x) || nrow(x) == 0L || !all(cols %in% names(x))) {
    stop("A shade table needs at least one shade and the columns name, L, a and b.", call. = FALSE)
  }
  if (!all(vapply(x[c("L", "a", "b")], is.numeric, logical(1L)))) {
    stop("The columns L, a and b of a shade table must be numeric.", call. = FALSE)
  }
  x
}

#' Rank shades by their distance to a target color
#'
#' @param target One CIELAB color, as `c(L, a, b)`.
#' @param table A data frame with the columns `name`, `L`, `a` and `b`, such as
#'   the one returned by [read_shade_table()].
#' @param kL,kC,kH Parametric factors passed to [ciede2000()].
#'
#' @return A data frame with one row per shade, from the closest to the farthest:
#'   `name`, `L`, `a`, `b`, `delta_e00` (the CIEDE2000 difference to the target)
#'   and `class` (see [classify_difference()]). The first shade is the closest
#'   one, which does not mean that it is a good match: check `class`.
#'
#' @examples
#' # Made-up coordinates
#' shades <- data.frame(
#'   name = c("tab 1", "tab 2", "tab 3"),
#'   L = c(78.0, 73.0, 67.5),
#'   a = c(0.5, 2.8, 4.0),
#'   b = c(15.0, 21.0, 24.5)
#' )
#' nearest_shade(c(74, 2, 18), shades)
#' @export
nearest_shade <- function(target, table, kL = 1, kC = 1, kH = 1) {
  target <- as_lab(target, "target")
  if (nrow(target) != 1L) stop("`target` must be a single color.", call. = FALSE)
  table <- check_shades(table)
  out <- data.frame(
    name = as.character(table$name),
    L = table$L, a = table$a, b = table$b,
    stringsAsFactors = FALSE
  )
  out$delta_e00 <- ciede2000(target, out[c("L", "a", "b")], kL = kL, kC = kC, kH = kH)
  out$class <- classify_difference(out$delta_e00)
  out <- out[order(out$delta_e00), ]
  rownames(out) <- NULL
  out
}
