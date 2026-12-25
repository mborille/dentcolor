test_that("differences are classified against the published thresholds", {
  got <- classify_difference(c(0, 0.79, 0.8, 1.8, 1.81, NA))
  expect_equal(
    as.character(got),
    c("imperceptible", "imperceptible", "acceptable", "acceptable", "unacceptable", NA)
  )
  expect_s3_class(got, "ordered")
  expect_equal(as.character(classify_difference(2.0, "cie76")), "acceptable")
  expect_equal(as.character(classify_difference(-3.0, "whiteness")), "unacceptable")
  expect_equal(as.character(classify_difference(0.5, "translucency")), "imperceptible")
})

test_that("every measure in the table can be used", {
  for (m in dental_thresholds()$measure) {
    expect_equal(as.character(classify_difference(0, m)), "imperceptible")
  }
  expect_true(all(dental_thresholds()$perceptibility < dental_thresholds()$acceptability))
  expect_error(classify_difference(1, "gloss"))
  expect_error(classify_difference("1"), "numeric")
})
