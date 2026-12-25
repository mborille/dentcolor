test_that("whiteness_index() follows the published formula", {
  expect_equal(whiteness_index(c(100, 0, 0)), 51.1)
  expect_equal(whiteness_index(c(0, 1, 0)), -2.324)
  expect_equal(whiteness_index(c(0, 0, 1)), -1.1)
  expect_named(whiteness_index(rbind(before = c(72, 2, 19), after = c(76, 1, 14))), c("before", "after"))
})

test_that("translucency_parameter() is the difference between backings", {
  black <- c(62, -0.8, 4)
  white <- c(78.5, 0.6, 12.1)
  expect_equal(translucency_parameter(black, white), ciede2000(black, white))
  expect_equal(translucency_parameter(black, white, "cie76"), delta_e_cie76(black, white))
  expect_equal(translucency_parameter(white, white), 0)
  expect_error(translucency_parameter(c(1, 2), white), "lab_black")
})
