test_that("uSync() synchronizes cursor and zoom by default", {
  p <- uPlot(temperatures) |> uSync("group1")
  expect_identical(p$x$config$options$cursor$sync$key, "group1")
  expect_false(p$x$config$options$cursor$sync$setSeries)
  expect_identical(p$x$config$options$cursor$sync$scales, list("x", NULL))
  expect_identical(p$x$syncZoom, "group1")
  json <- as.character(htmlwidgets:::toJSON(p$x$config$options$cursor$sync))
  expect_identical(json, '{"key":"group1","setSeries":false,"scales":["x",null]}')
})

test_that("uSync() options", {
  p <- uPlot(temperatures) |> uSync("g", series = TRUE, y = TRUE)
  expect_true(p$x$config$options$cursor$sync$setSeries)
  expect_identical(p$x$config$options$cursor$sync$scales, list("x", "y"))
  expect_null(p$x$config$options$cursor$sync$filters)
  p <- uPlot(temperatures) |> uSync("g", zoom = FALSE)
  expect_null(p$x$syncZoom)
  expect_identical(p$x$config$options$cursor$sync$key, "g")
  expect_s3_class(p$x$config$options$cursor$sync$filters$pub, "JS_EVAL")
  p <- uPlot(temperatures) |> uSync("g", cursor = FALSE)
  expect_null(p$x$config$options$cursor$sync)
  expect_identical(p$x$syncZoom, "g")
})

test_that("uSync() keeps other cursor options and can be called again", {
  p <- uPlot(temperatures) |>
    uCursor(drag = list(x = TRUE)) |>
    uSync("a") |>
    uSync("b", zoom = FALSE)
  expect_identical(p$x$config$options$cursor$drag, list(x = TRUE))
  expect_identical(p$x$config$options$cursor$sync$key, "b")
  expect_null(p$x$syncZoom)
})

test_that("uSync() validates its inputs", {
  expect_error(uSync(list(), "g"), "uPlot\\(\\) object")
  expect_error(uSync(uPlot(temperatures), c("a", "b")), "group")
  expect_error(uSync(uPlot(temperatures), "g", zoom = NA), "TRUE or FALSE")
  expect_error(uSync(uPlot(temperatures), "g", cursor = FALSE, series = TRUE), "requires")
})
