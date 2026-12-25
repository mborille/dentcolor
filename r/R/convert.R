#' Convert between CIELAB, CIE XYZ and sRGB
#'
#' @details
#' XYZ values are on the scale in which the reference white has `Y = 100`. The
#' default white is D65 for the 2-degree observer. The sRGB functions always use
#' D65, the white of sRGB.
#'
#' Saturated colors may not fit in sRGB. `in_srgb_gamut()` tells which ones do.
#' With `clip = TRUE`, a color outside sRGB is brought to the nearest edge of each
#' channel, so the color on the screen is only an approximation. With
#' `clip = FALSE`, it becomes `NA`.
#'
#' @param lab Colors: a numeric vector `c(L, a, b)`, or a matrix or data frame
#'   with one color per row and columns `L`, `a`, `b`.
#' @param xyz The same for `X`, `Y`, `Z`.
#' @param rgb The same for `R`, `G`, `B`, from 0 to 255.
#' @param hex Character vector of colors such as `"#D9C7A7"`. The `#` is
#'   optional.
#' @param white XYZ of the reference white.
#' @param clip What to do with colors outside sRGB. See Details.
#' @param tol Tolerance, in linear sRGB from 0 to 1.
#'
#' @return `lab_to_xyz()`, `xyz_to_lab()`, `srgb_to_lab()` and `hex_to_lab()`
#'   return a numeric matrix with one color per row. `lab_to_srgb()` returns an
#'   integer matrix with columns `R`, `G`, `B`. `lab_to_hex()` returns a
#'   character vector and `in_srgb_gamut()` a logical vector.
#'
#' @examples
#' lab_to_hex(c(74, 2, 18))
#' hex_to_lab(c("#FFFFFF", "#C5B596"))
#' lab_to_srgb(rbind(c(74, 2, 18), c(50, 120, -120)), clip = FALSE)
#' in_srgb_gamut(rbind(c(74, 2, 18), c(50, 120, -120)))
#' @name conversions
NULL

xyz_to_rgb_matrix <- matrix(
  c(
    3.2404542, -1.5371385, -0.4985314,
    -0.9692660, 1.8760108, 0.0415560,
    0.0556434, -0.2040259, 1.0572252
  ),
  nrow = 3L, byrow = TRUE
)

rgb_to_xyz_matrix <- matrix(
  c(
    0.4124564, 0.3575761, 0.1804375,
    0.2126729, 0.7151522, 0.0721750,
    0.0193339, 0.1191920, 0.9503041
  ),
  nrow = 3L, byrow = TRUE
)

check_white <- function(white) {
  if (!is.numeric(white) || length(white) != 3L || anyNA(white) || any(white <= 0)) {
    stop("`white` must have three positive numbers: X, Y and Z.", call. = FALSE)
  }
  as.double(white)
}

lab_to_linear_rgb <- function(x) {
  lab_to_xyz(x) %*% t(xyz_to_rgb_matrix) / 100
}

#' @rdname conversions
#' @export
lab_to_xyz <- function(lab, white = c(95.047, 100, 108.883)) {
  x <- as_lab(lab)
  white <- check_white(white)
  fy <- (x[, 1L] + 16) / 116
  f <- cbind(fy + x[, 2L] / 500, fy, fy - x[, 3L] / 200)
  t <- ifelse(f^3 > lab_eps, f^3, (116 * f - 16) / lab_kappa)
  t <- matrix(t, ncol = 3L)
  t[, 2L] <- ifelse(x[, 1L] > lab_kappa * lab_eps, fy^3, x[, 1L] / lab_kappa)
  out <- t * rep(white, each = nrow(x))
  dimnames(out) <- list(rownames(x), c("X", "Y", "Z"))
  out
}

#' @rdname conversions
#' @export
xyz_to_lab <- function(xyz, white = c(95.047, 100, 108.883)) {
  x <- as_color_matrix(xyz, c("X", "Y", "Z"), "xyz")
  white <- check_white(white)
  t <- x / rep(white, each = nrow(x))
  linear <- (lab_kappa * t + 16) / 116
  f <- ifelse(t > lab_eps, abs(t)^(1 / 3), linear)
  f <- matrix(f, ncol = 3L)
  out <- cbind(
    L = 116 * f[, 2L] - 16,
    a = 500 * (f[, 1L] - f[, 2L]),
    b = 200 * (f[, 2L] - f[, 3L])
  )
  rownames(out) <- rownames(x)
  out
}

#' @rdname conversions
#' @export
in_srgb_gamut <- function(lab, tol = 1e-9) {
  rgb <- lab_to_linear_rgb(as_lab(lab))
  unname(rowSums(rgb < -tol | rgb > 1 + tol) == 0)
}

#' @rdname conversions
#' @export
lab_to_srgb <- function(lab, clip = TRUE) {
  x <- as_lab(lab)
  lin <- lab_to_linear_rgb(x)
  inside <- rowSums(lin < -1e-9 | lin > 1 + 1e-9) == 0
  lin[] <- pmin(pmax(lin, 0), 1)
  enc <- ifelse(lin <= 0.0031308, 12.92 * lin, 1.055 * lin^(1 / 2.4) - 0.055)
  out <- matrix(as.integer(round(pmin(pmax(enc, 0), 1) * 255)), ncol = 3L)
  if (!isTRUE(clip)) out[!inside & !is.na(inside), ] <- NA_integer_
  dimnames(out) <- list(rownames(x), c("R", "G", "B"))
  out
}

#' @rdname conversions
#' @export
srgb_to_lab <- function(rgb) {
  x <- as_color_matrix(rgb, c("R", "G", "B"), "rgb")
  if (any(x < 0 | x > 255, na.rm = TRUE)) {
    stop("`rgb` values must be between 0 and 255.", call. = FALSE)
  }
  v <- x / 255
  lin <- ifelse(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055)^2.4)
  lin <- matrix(lin, ncol = 3L, dimnames = list(rownames(x), NULL))
  xyz_to_lab(lin %*% t(rgb_to_xyz_matrix) * 100)
}

#' @rdname conversions
#' @export
lab_to_hex <- function(lab, clip = TRUE) {
  x <- lab_to_srgb(lab, clip = clip)
  out <- sprintf("#%02X%02X%02X", x[, 1L], x[, 2L], x[, 3L])
  out[rowSums(is.na(x)) > 0] <- NA_character_
  if (!is.null(rownames(x))) names(out) <- rownames(x)
  out
}

#' @rdname conversions
#' @export
hex_to_lab <- function(hex) {
  if (!is.character(hex)) stop("`hex` must be a character vector.", call. = FALSE)
  h <- sub("^#", "", trimws(hex))
  bad <- !is.na(h) & !grepl("^[0-9A-Fa-f]{6}$", h)
  if (any(bad)) {
    stop("Invalid color: ", paste0("'", hex[bad], "'", collapse = ", "), ".", call. = FALSE)
  }
  part <- function(i) strtoi(substr(h, i, i + 1L), 16L)
  out <- srgb_to_lab(cbind(R = part(1L), G = part(3L), B = part(5L)))
  if (!is.null(names(hex))) rownames(out) <- names(hex)
  out
}
