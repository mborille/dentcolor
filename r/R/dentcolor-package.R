#' dentcolor: color science for restorative and esthetic dentistry
#'
#' Colors are given in CIELAB (illuminant D65, 2-degree observer). Every
#' function accepts one color, as a numeric vector `c(L, a, b)`, or many
#' colors, as a matrix or data frame with one color per row.
#'
#' * Differences: [ciede2000()], [delta_e_cie76()]
#' * Interpretation: [classify_difference()], [dental_thresholds()]
#' * Dental indices: [whiteness_index()], [translucency_parameter()]
#' * Shade tables: [read_shade_table()], [nearest_shade()]
#' * Conversions: [lab_to_srgb()], [lab_to_hex()], [lab_to_xyz()] and their
#'   inverses
#'
#' The package provides methods, not data. Published coordinates of commercial
#' shade guides change with the batch, the instrument, the measuring geometry
#' and the backing, so no table is shipped. Measure your own tabs or use a
#' source that you can cite.
#'
#' Nothing here replaces a spectrophotometer or the visual check with the
#' patient. The thresholds are quality-control references obtained under
#' controlled viewing conditions, not clinical decision rules.
#'
#' @keywords internal
"_PACKAGE"
