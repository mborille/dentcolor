#' Published visual thresholds in dentistry
#'
#' The 50:50% perceptibility threshold is the difference that half of the
#' observers notice. The 50:50% acceptability threshold is the difference that
#' half of them no longer accept.
#'
#' All values were obtained with panels of observers under controlled viewing
#' conditions: monochromatic ceramic in a viewing booth (color), resin composite
#' discs (translucency) and simulated teeth on a calibrated display
#' (whiteness). Dentists, technicians and laypersons do not judge alike, so take
#' them as references for quality control and not as clinical rules.
#'
#' @return A data frame with one row per measure and the columns `measure`,
#'   `perceptibility`, `acceptability`, `source` and `doi`.
#'
#' @references
#' Paravina RD, Ghinea R, Herrera LJ, et al. (2015). Color difference thresholds
#' in dentistry. *Journal of Esthetic and Restorative Dentistry*, 27(S1), S1-S9.
#' \doi{10.1111/jerd.12149}
#'
#' Salas M, Lucena C, Herrera LJ, et al. (2018). Translucency thresholds for
#' dental materials. *Dental Materials*, 34(8), 1168-1174.
#' \doi{10.1016/j.dental.2018.05.001}
#'
#' Perez MM, Herrera LJ, Carrillo F, et al. (2019). Whiteness difference
#' thresholds in dentistry. *Dental Materials*, 35(2), 292-297.
#' \doi{10.1016/j.dental.2018.11.022}
#'
#' @examples
#' dental_thresholds()
#' @export
dental_thresholds <- function() {
  data.frame(
    measure = c("ciede2000", "cie76", "translucency", "translucency_cie76", "whiteness"),
    perceptibility = c(0.80, 1.20, 0.62, 1.33, 0.72),
    acceptability = c(1.80, 2.70, 2.62, 4.43, 2.62),
    source = c(
      "Paravina et al. 2015", "Paravina et al. 2015",
      "Salas et al. 2018", "Salas et al. 2018", "Perez et al. 2019"
    ),
    doi = c(
      "10.1111/jerd.12149", "10.1111/jerd.12149",
      "10.1016/j.dental.2018.05.001", "10.1016/j.dental.2018.05.001",
      "10.1016/j.dental.2018.11.022"
    ),
    stringsAsFactors = FALSE
  )
}

#' Classify a difference against the visual thresholds
#'
#' Answers the question of a shade match: would these two pass as equal? When the
#' aim is a change, as in bleaching, the reading is the opposite. In that case,
#' compare the difference with the perceptibility threshold in
#' [dental_thresholds()].
#'
#' @param difference Numeric vector of differences: color differences from
#'   [ciede2000()] or [delta_e_cie76()], or differences between two values of
#'   [translucency_parameter()] or [whiteness_index()]. The sign is ignored.
#' @param measure What the difference refers to: `"ciede2000"`, `"cie76"`,
#'   `"translucency"`, `"translucency_cie76"` or `"whiteness"`, as listed in
#'   [dental_thresholds()].
#'
#' @return An ordered factor with the levels `"imperceptible"` (below the
#'   perceptibility threshold), `"acceptable"` (visible, up to the acceptability
#'   threshold) and `"unacceptable"`.
#'
#' @seealso [dental_thresholds()] for the values and their limits.
#'
#' @examples
#' classify_difference(c(0.4, 1.2, 3.0))
#'
#' # Do a crown and the tooth next to it look equally white? (made-up values)
#' crown <- whiteness_index(c(75.0, 1.6, 16.0))
#' tooth <- whiteness_index(c(74.2, 1.7, 16.5))
#' classify_difference(crown - tooth, "whiteness")
#' @export
classify_difference <- function(difference, measure = "ciede2000") {
  if (!is.numeric(difference)) stop("`difference` must be numeric.", call. = FALSE)
  ref <- dental_thresholds()
  measure <- match.arg(measure, ref$measure)
  ref <- ref[ref$measure == measure, ]
  d <- abs(difference)
  code <- 1L + (d >= ref$perceptibility) + (d > ref$acceptability)
  levels <- c("imperceptible", "acceptable", "unacceptable")
  factor(levels[code], levels = levels, ordered = TRUE)
}
