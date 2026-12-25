# One color per row, columns L, a, b.
as_lab <- function(x, arg = "lab") {
  as_color_matrix(x, c("L", "a", "b"), arg)
}

as_color_matrix <- function(x, cols, arg) {
  msg <- sprintf(
    "`%s` must be a numeric vector of length 3 (%s) or a matrix or data frame with these 3 columns.",
    arg, paste(cols, collapse = ", ")
  )
  if (is.data.frame(x)) {
    if (all(cols %in% names(x))) x <- x[cols]
    x <- as.matrix(x)
  } else if (is.null(dim(x))) {
    if (length(x) != 3L) stop(msg, call. = FALSE)
    if (all(cols %in% names(x))) x <- x[cols]
    x <- matrix(x, nrow = 1L)
  } else if (is.matrix(x) && all(cols %in% colnames(x))) {
    x <- x[, cols, drop = FALSE]
  }
  if (!is.matrix(x) || ncol(x) != 3L || !(is.numeric(x) || all(is.na(x)))) {
    stop(msg, call. = FALSE)
  }
  storage.mode(x) <- "double"
  colnames(x) <- cols
  x
}

# Two sets of colors with the same number of rows; a single color is recycled.
pair_lab <- function(lab1, lab2, arg1 = "lab1", arg2 = "lab2") {
  x <- as_lab(lab1, arg1)
  y <- as_lab(lab2, arg2)
  if (nrow(x) != nrow(y)) {
    if (nrow(x) == 1L) {
      x <- x[rep(1L, nrow(y)), , drop = FALSE]
    } else if (nrow(y) == 1L) {
      y <- y[rep(1L, nrow(x)), , drop = FALSE]
    } else {
      stop(sprintf(
        "`%s` and `%s` must have the same number of colors, or one of them a single color.",
        arg1, arg2
      ), call. = FALSE)
    }
  }
  list(x = x, y = y)
}

rad <- function(deg) deg * pi / 180

# Hue angle in degrees, in [0, 360). Zero for achromatic colors.
hue_deg <- function(b, a) {
  h <- (atan2(b, a) * 180 / pi) %% 360
  h[a == 0 & b == 0] <- 0
  h
}

# Constants of the CIELAB transfer function (CIE 15).
lab_eps <- 216 / 24389
lab_kappa <- 24389 / 27
