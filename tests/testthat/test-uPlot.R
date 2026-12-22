test_that("uPlot() works with a data.frame", {
  p <- uPlot(temperatures)
  expect_s3_class(p, "uPlot")
  expect_s3_class(p, "htmlwidget")
  expect_identical(p$x$series_nms, names(temperatures))
  expect_length(p$x$config$options$series, ncol(temperatures))
  expect_identical(p$x$config$options$series[[2]]$label, "temperature")
  expect_false(p$x$stacked)
})

test_that("uPlot() works with a list and without data", {
  p <- uPlot(list(1:3, 4:6))
  expect_s3_class(p, "uPlot")
  expect_length(p$x$config$options$series, 0)
  expect_s3_class(uPlot(), "uPlot")
})

test_that("user series options are kept", {
  p <- uPlot(temperatures, options = list(series = list(list(), list(label = "custom"))))
  expect_identical(p$x$config$options$series[[2]]$label, "custom")
})

test_that("stacked argument is passed to the widget", {
  p <- uPlot(temperatures, stacked = TRUE)
  expect_true(p$x$stacked)
  expect_null(p$x$config$stacked)
  expect_error(uPlot(temperatures, stacked = "yes"), "stacked")
})

test_that("gzipped data encode NA as null without rounding", {
  df <- data.frame(x = c(1, 2, 3), y = c(1.123456789, NA, 3))
  p <- uPlot(df, encoding = "gzip")
  expect_type(p$x$config$data, "character")
  json <- rawToChar(memDecompress(jsonlite::base64_dec(p$x$config$data), "gzip"))
  expect_identical(json, "[[1,2,3],[1.123456789,null,3]]")
})

test_that("uSetData() updates data and series names", {
  p <- uPlot() |> uSetData(temperatures)
  expect_identical(p$x$series_nms, names(temperatures))
  expect_length(p$x$config$options$series, ncol(temperatures))
  expect_silent(uColors(p, low = "blue"))
})

test_that("uSetData() keeps data compressed when encoding = 'gzip'", {
  p <- uPlot(temperatures, encoding = "gzip") |> uSetData(temperatures[1:10, ])
  expect_type(p$x$config$data, "character")
})

test_that("uScatter() creates one series per group", {
  p <- uScatter(iris$Sepal.Length, iris$Sepal.Width, color = iris$Species)
  expect_identical(p$x$config$options$mode, 2)
  expect_length(p$x$config$data, 4)
  labels <- vapply(p$x$config$options$series[-1], `[[`, "", "label")
  expect_identical(labels, levels(iris$Species))
  expect_true(p$x$config$options$legend$show)
})

test_that("uScatter() without color and with user options", {
  p <- uScatter(cars$speed, cars$dist, options = list(scales = list(y = list(range = c(0, 200)))))
  expect_length(p$x$config$data, 2)
  expect_identical(p$x$config$options$axes[[1]]$label, "cars$speed")
  expect_identical(p$x$config$options$axes[[2]]$label, "cars$dist")
  expect_identical(p$x$config$options$scales$y$range, c(0, 200))
  expect_false(p$x$config$options$legend$show)
  expect_error(uScatter(1:3, 1:2), "same length")
  expect_error(uScatter(1:3, 1:3, color = 1:2), "same length")
})

test_that("default series colors use the uPlot.palette option", {
  p <- uPlot(temperatures)
  expect_null(p$x$config$options$series[[1]]$stroke)
  expect_identical(p$x$config$options$series[[2]]$stroke, uPlot:::default_palette[1])
  withr_pal <- options(uPlot.palette = c("red", "blue"))
  on.exit(options(withr_pal))
  p <- uPlot(temperatures)
  strokes <- vapply(p$x$config$options$series[-1], `[[`, "", "stroke")
  expect_identical(strokes, c("red", "blue", "red", "blue"))
})

test_that("uPlot() with a named list is serialized as an array", {
  p <- uPlot(list(x = 1:3, y = 4:6))
  expect_identical(p$x$series_nms, c("x", "y"))
  expect_null(names(p$x$config$data))
})

test_that("uSetData() accepts a list", {
  p <- uPlot(temperatures) |> uSetData(list(1:3, 4:6))
  expect_length(p$x$config$data, 2)
  expect_identical(p$x$series_nms, names(temperatures))
})

test_that("uScatter() accepts an encoding", {
  p <- uScatter(cars$speed, cars$dist, encoding = "gzip")
  expect_type(p$x$config$data, "character")
  expect_error(uScatter(cars$speed, cars$dist, encoding = "binary"))
})

test_that("x-axis is not a time scale if first column is numeric", {
  num <- data.frame(x = 1:3, y = 4:6)
  expect_false(uPlot(num)$x$x_time)
  expect_null(uPlot(temperatures)$x$x_time)
  expect_null(uPlot(eco2mix[1:10, 1:2])$x$x_time)
  # not changed for a list (can be timestamps) and without data
  expect_null(uPlot(list(1:3, 4:6))$x$x_time)
  expect_null(uPlot()$x$x_time)
  # updated with data
  expect_false((uPlot() |> uSetData(num))$x$x_time)
  expect_null((uPlot(num) |> uSetData(temperatures))$x$x_time)
})
