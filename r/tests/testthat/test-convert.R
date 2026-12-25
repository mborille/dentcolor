test_that("CIELAB and XYZ conversions are inverse of each other", {
  set.seed(1)
  lab <- cbind(L = runif(500, 0, 100), a = runif(500, -100, 100), b = runif(500, -100, 100))
  expect_equal(xyz_to_lab(lab_to_xyz(lab)), lab)
  d50 <- c(96.422, 100, 82.521)
  expect_equal(xyz_to_lab(lab_to_xyz(lab, d50), d50), lab)
  expect_error(lab_to_xyz(c(50, 0, 0), white = c(1, 2)), "white")
})

test_that("hexadecimal colors survive the round trip", {
  set.seed(2)
  hex <- sprintf("#%02X%02X%02X", sample(0:255, 500, TRUE), sample(0:255, 500, TRUE), sample(0:255, 500, TRUE))
  expect_equal(lab_to_hex(hex_to_lab(hex)), hex)
  expect_equal(lab_to_hex(hex_to_lab("c5b596")), "#C5B596")
})

test_that("white, black and gray land where they should", {
  expect_equal(lab_to_hex(c(100, 0, 0)), "#FFFFFF")
  expect_equal(lab_to_hex(c(0, 0, 0)), "#000000")
  gray <- srgb_to_lab(c(128, 128, 128))
  expect_true(all(abs(gray[, c("a", "b")]) < 1e-3))
  expect_equal(dim(srgb_to_lab(c(128, 128, 128))), c(1L, 3L))
})

test_that("colors outside sRGB are flagged", {
  x <- rbind(inside = c(74, 2, 18), outside = c(50, 120, -120))
  expect_equal(in_srgb_gamut(x), c(TRUE, FALSE))
  expect_false(anyNA(lab_to_srgb(x)))
  expect_equal(unname(is.na(lab_to_hex(x, clip = FALSE))), c(FALSE, TRUE))
  expect_type(lab_to_srgb(x), "integer")
})

test_that("invalid sRGB and hexadecimal colors are refused", {
  for (bad in c("#12345", "xyzxyz", "", "#GGGGGG")) expect_error(hex_to_lab(bad), "Invalid color")
  expect_error(hex_to_lab(123456), "character")
  expect_error(srgb_to_lab(c(0, 0, 300)), "between 0 and 255")
  expect_true(all(is.na(hex_to_lab(NA_character_))))
})
