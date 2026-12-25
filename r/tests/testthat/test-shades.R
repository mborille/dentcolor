shades <- data.frame(
  name = c("dark", "close", "light"),
  L = c(67.5, 73.0, 78.0), a = c(4.0, 2.8, 0.5), b = c(24.5, 21.0, 15.0)
)

test_that("nearest_shade() sorts from the closest to the farthest", {
  got <- nearest_shade(c(74, 2, 18), shades)
  expect_equal(got$name, c("close", "light", "dark"))
  expect_false(is.unsorted(got$delta_e00))
  expect_equal(got$delta_e00[1], ciede2000(c(74, 2, 18), c(73.0, 2.8, 21.0)))
  expect_equal(got$class, classify_difference(got$delta_e00))
  expect_error(nearest_shade(rbind(c(74, 2, 18), c(70, 2, 18)), shades), "single color")
  expect_error(nearest_shade(c(74, 2, 18), shades["name"]), "shade table")
})

test_that("the example JSON table is read with its provenance", {
  skip_if_not_installed("jsonlite")
  file <- system.file("extdata", "example-table.json", package = "dentcolor")
  expect_no_warning(got <- read_shade_table(file))
  expect_equal(got$name, c("EX-1", "EX-2", "EX-3"))
  expect_equal(attr(got, "provenance")$status, "estimated")
  expect_equal(nrow(nearest_shade(c(74, 2, 18), got)), 3)
})

test_that("a table without provenance raises a warning", {
  csv <- tempfile(fileext = ".csv")
  on.exit(unlink(csv))
  write.csv(shades, csv, row.names = FALSE)
  expect_warning(got <- read_shade_table(csv), "provenance")
  expect_equal(got$L, shades$L)
  expect_error(read_shade_table("does-not-exist.csv"), "existing file")
})
