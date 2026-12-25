#' Color difference between two CIELAB colors
#'
#' `ciede2000()` computes the CIEDE2000 difference (\eqn{\Delta E_{00}}).
#' `delta_e_cie76()` computes the older Euclidean distance
#' (\eqn{\Delta E^*_{ab}}), useful to compare with earlier studies.
#'
#' The implementation follows Sharma, Wu and Dalal (2005), including the
#' handling of achromatic colors and of the hue discontinuity at 0/360 degrees,
#' and reproduces the 34 test pairs published by them. When two hues are
#' opposite, rounding in the last digit can move the hue difference to either
#' side of 180 degrees and change the result. Differences within 1e-9 degrees
#' of 180 are therefore treated as 180, so that the value does not depend on the
#' computer.
#'
#' @param lab1,lab2 Colors to compare: a numeric vector `c(L, a, b)`, or a matrix
#'   or data frame with one color per row and columns `L`, `a`, `b`. If one of
#'   them has a single color, it is compared with every color of the other.
#' @param kL,kC,kH Parametric factors for lightness, chroma and hue, 1:1:1 by
#'   default. Some dental studies use 2:1:1, that is, `kL = 2`.
#'
#' @return A numeric vector with one difference per pair of colors.
#'
#' @references
#' Sharma G, Wu W, Dalal EN (2005). The CIEDE2000 color-difference formula:
#' implementation notes, supplementary test data, and mathematical
#' observations. *Color Research and Application*, 30(1), 21-30.
#' \doi{10.1002/col.20070}
#'
#' @seealso [classify_difference()] to interpret the result.
#'
#' @examples
#' # A tooth and a shade tab (made-up values)
#' tooth <- c(74.0, 2.0, 18.0)
#' tab <- c(75.2, 1.9, 16.8)
#' ciede2000(tooth, tab)
#' delta_e_cie76(tooth, tab)
#'
#' # The same tooth against several tabs
#' tabs <- rbind(c(75.2, 1.9, 16.8), c(72.1, 2.9, 20.4), c(70.0, 3.5, 22.0))
#' ciede2000(tooth, tabs)
#' @export
ciede2000 <- function(lab1, lab2, kL = 1, kC = 1, kH = 1) {
  p <- pair_lab(lab1, lab2)
  L1 <- p$x[, 1L]
  a1 <- p$x[, 2L]
  b1 <- p$x[, 3L]
  L2 <- p$y[, 1L]
  a2 <- p$y[, 2L]
  b2 <- p$y[, 3L]

  c_bar7 <- ((sqrt(a1^2 + b1^2) + sqrt(a2^2 + b2^2)) / 2)^7
  g <- 0.5 * (1 - sqrt(c_bar7 / (c_bar7 + 25^7)))
  a1p <- (1 + g) * a1
  a2p <- (1 + g) * a2
  c1p <- sqrt(a1p^2 + b1^2)
  c2p <- sqrt(a2p^2 + b2^2)
  h1p <- hue_deg(b1, a1p)
  h2p <- hue_deg(b2, a2p)
  achromatic <- c1p * c2p == 0

  tol <- 1e-9
  dhp <- h2p - h1p
  apart <- abs(dhp) > 180 + tol
  dhp <- dhp - 360 * (dhp > 180 + tol) + 360 * (dhp < -180 - tol)
  dhp[achromatic] <- 0

  h_sum <- h1p + h2p
  h_bar <- h_sum / 2 + 180 * apart * ifelse(h_sum < 360, 1, -1)
  h_bar[achromatic] <- h_sum[achromatic]

  d_l <- L2 - L1
  d_c <- c2p - c1p
  d_h <- 2 * sqrt(c1p * c2p) * sin(rad(dhp) / 2)
  l_bar <- (L1 + L2) / 2
  c_bar <- (c1p + c2p) / 2

  t_hue <- 1 -
    0.17 * cos(rad(h_bar - 30)) +
    0.24 * cos(rad(2 * h_bar)) +
    0.32 * cos(rad(3 * h_bar + 6)) -
    0.20 * cos(rad(4 * h_bar - 63))
  d_theta <- 30 * exp(-((h_bar - 275) / 25)^2)
  r_c <- 2 * sqrt(c_bar^7 / (c_bar^7 + 25^7))
  r_t <- -sin(rad(2 * d_theta)) * r_c
  s_l <- 1 + 0.015 * (l_bar - 50)^2 / sqrt(20 + (l_bar - 50)^2)
  s_c <- 1 + 0.045 * c_bar
  s_h <- 1 + 0.015 * c_bar * t_hue

  term_l <- d_l / (kL * s_l)
  term_c <- d_c / (kC * s_c)
  term_h <- d_h / (kH * s_h)
  unname(sqrt(term_l^2 + term_c^2 + term_h^2 + r_t * term_c * term_h))
}

#' @rdname ciede2000
#' @export
delta_e_cie76 <- function(lab1, lab2) {
  p <- pair_lab(lab1, lab2)
  unname(sqrt(rowSums((p$y - p$x)^2)))
}
