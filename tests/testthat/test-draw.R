hooks_js <- function(p) {
  vapply(p$x$config$options$hooks$drawAxes, as.character, character(1))
}

test_that("draw hooks are serialized correctly", {
  p <- uPlot(eco2mix[1:24, 1:2]) %>%
    uHookVLine(as.POSIXct(c("1970-01-01 00:01:00", "1970-01-01 00:02:00"), tz = "UTC"), dash = 5) %>%
    uHookHLine(52345.678912, color = "green", width = 3, scale = "y2") %>%
    uHookVRect(as.Date("1970-01-02"), as.Date("1970-01-03"), alpha = 0) %>%
    uHookHRect(c(1, 3), c(2, 4), fill = "red")
  js <- hooks_js(p)
  expect_length(js, 4)
  expect_true(all(vapply(p$x$config$options$hooks$drawAxes, inherits, logical(1), "JS_EVAL")))
  expect_identical(js[1], 'drawVLine({"xintercept":[60,120],"dash":[5]})')
  expect_identical(js[2], 'drawHLine({"yintercept":52345.678912,"color":"green","width":3,"scale":"y2"})')
  expect_identical(js[3], 'drawVRect({"xmin":86400,"xmax":172800,"alpha":0})')
  expect_identical(js[4], 'drawHRect({"ymin":[1,3],"ymax":[2,4],"fill":"red"})')
})

test_that("draw hooks validate rectangles bounds", {
  p <- uPlot(eco2mix[1:24, 1:2])
  expect_error(uHookVRect(p, 1:2, 3), "same length")
  expect_error(uHookHRect(p, 1, 2:3), "same length")
})
