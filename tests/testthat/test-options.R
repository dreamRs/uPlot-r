test_that("uOptions() merges options", {
  p <- uPlot(temperatures) |> uOptions(title = "a") |> uOptions(legend = list(show = FALSE))
  expect_identical(p$x$config$options$title, "a")
  expect_false(p$x$config$options$legend$show)
  expect_error(uOptions(list(), title = "a"), "uPlot\\(\\) object")
})

test_that("uSeries() works with a name or an index", {
  p <- uPlot(temperatures) |>
    uSeries("low", stroke = "blue", width = 2) |>
    uSeries(5, label = "Avg")
  expect_identical(p$x$config$options$series[[3]]$stroke, "blue")
  expect_identical(p$x$config$options$series[[3]]$width, 2)
  expect_identical(p$x$config$options$series[[3]]$label, "low")
  expect_identical(p$x$config$options$series[[5]]$label, "Avg")
  expect_error(uSeries(uPlot(temperatures), "unknown"), "not found")
  expect_error(uSeries(uPlot(temperatures), c("low", "high")), "'series'")
})

test_that("uAddSeries() adds a series on a uPlot object", {
  p <- uPlot(temperatures[, 1:2]) |> uAddSeries(3, label = "new")
  expect_identical(p$x$config$options$series[[3]]$label, "new")
})

test_that("uColors() sets strokes", {
  p <- uPlot(temperatures) |> uColors(low = "blue", high = "red")
  expect_identical(p$x$config$options$series[[3]]$stroke, "blue")
  expect_identical(p$x$config$options$series[[4]]$stroke, "red")
})

test_that("uBands() uses 0-based indices", {
  p <- uPlot(temperatures) |> uBands("low", "high", fill = "#ccc")
  band <- p$x$config$options$bands[[1]]
  expect_identical(band$series, c(3, 2))
  expect_identical(band$fill, "#ccc")
  expect_error(uBands(uPlot(temperatures), c("low", "high"), "high", fill = "#ccc"))
})

test_that("uAxesX(), uAxesY() and uCursor() merge options", {
  p <- uPlot(temperatures) |>
    uAxesX(label = "x") |>
    uAxesX(stroke = "red") |>
    uAxesY(label = "y") |>
    uAxesY(side = 1) |>
    uCursor(x = FALSE) |>
    uCursor(y = FALSE)
  expect_equal(p$x$config$options$axes[[1]], list(label = "x", stroke = "red"), ignore_attr = TRUE)
  expect_equal(p$x$config$options$axes[[2]], list(label = "y", side = 1), ignore_attr = TRUE)
  expect_identical(p$x$config$options$cursor, list(x = FALSE, y = FALSE))
})

test_that("uAxesY() can create a second y-axis", {
  p <- uPlot(temperatures) |>
    uAxesY(scale = "y2", side = 1) |>
    uAxesY(label = "y") |>
    uAxesY(scale = "y2", label = "y2")
  axes <- p$x$config$options$axes
  expect_length(axes, 3)
  expect_length(axes[[1]], 0)
  expect_equal(axes[[2]], list(label = "y"), ignore_attr = TRUE)
  expect_equal(axes[[3]], list(side = 1, scale = "y2", label = "y2"), ignore_attr = TRUE)
  p <- uPlot(temperatures) |> uAxesX(label = "x")
  expect_length(p$x$config$options$axes, 2)
  expect_error(uAxesY(p, scale = c("a", "b")), "'scale'")
})

test_that("uAxesX(), uAxesY() and uCursor() set options", {
  p <- uPlot(temperatures) |>
    uAxesX(label = "x") |>
    uAxesY(label = "y") |>
    uCursor(focus = list(prox = 30))
  expect_identical(p$x$config$options$axes[[1]]$label, "x")
  expect_identical(p$x$config$options$axes[[2]]$label, "y")
  expect_identical(p$x$config$options$cursor$focus$prox, 30)
})
