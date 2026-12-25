#' Whiteness index for dentistry
#'
#' Computes \eqn{WI_D = 0.511 L^* - 2.324 a^* - 1.100 b^*}, the CIELAB-based
#' index of Perez et al. (2016). Higher values look whiter.
#'
#' @param lab Colors: a numeric vector `c(L, a, b)`, or a matrix or data frame
#'   with one color per row and columns `L`, `a`, `b`.
#'
#' @return A numeric vector with one index per color.
#'
#' @references
#' Perez MM, Ghinea R, Rivas MJ, et al. (2016). Development of a customized
#' whiteness index for dentistry based on CIELAB color space. *Dental
#' Materials*, 32(3), 461-467. \doi{10.1016/j.dental.2015.12.008}
#'
#' @seealso [classify_difference()] with `measure = "whiteness"` to compare two
#'   values.
#'
#' @examples
#' # Before and after bleaching (made-up values)
#' wi <- whiteness_index(rbind(before = c(72, 2.5, 19), after = c(76, 1.2, 14)))
#' wi
#'
#' # The gain, and the smallest difference that half of the observers notice
#' unname(wi["after"] - wi["before"])
#' subset(dental_thresholds(), measure == "whiteness")$perceptibility
#' @export
whiteness_index <- function(lab) {
  x <- as_lab(lab)
  wi <- 0.511 * x[, 1L] - 2.324 * x[, 2L] - 1.100 * x[, 3L]
  if (is.null(rownames(x))) unname(wi) else wi
}

#' Translucency parameter
#'
#' The color difference between the same specimen measured over a black and over
#' a white backing. An opaque material gives zero; the more translucent, the
#' higher the value.
#'
#' @param lab_black,lab_white Colors measured over the black and the white
#'   backing, in any form accepted by [ciede2000()].
#' @param formula `"ciede2000"` for \eqn{TP_{00}} or `"cie76"` for
#'   \eqn{TP_{ab}}.
#'
#' @return A numeric vector with one value per specimen.
#'
#' @references
#' Salas M, Lucena C, Herrera LJ, et al. (2018). Translucency thresholds for
#' dental materials. *Dental Materials*, 34(8), 1168-1174.
#' \doi{10.1016/j.dental.2018.05.001}
#'
#' @seealso [classify_difference()] with `measure = "translucency"` to compare
#'   two materials.
#'
#' @examples
#' # Two ceramics of the same thickness (made-up values)
#' a <- translucency_parameter(c(62.0, -0.8, 4.0), c(78.5, 0.6, 12.1))
#' b <- translucency_parameter(c(66.5, -0.5, 6.2), c(77.9, 0.7, 12.8))
#' c(a, b)
#' classify_difference(a - b, "translucency")
#' @export
translucency_parameter <- function(lab_black, lab_white,
                                   formula = c("ciede2000", "cie76")) {
  formula <- match.arg(formula)
  p <- pair_lab(lab_black, lab_white, "lab_black", "lab_white")
  if (formula == "ciede2000") ciede2000(p$x, p$y) else delta_e_cie76(p$x, p$y)
}
