test_that("uTooltip() stores its parameters", {
  p <- uPlot(temperatures) |> uTooltip()
  expect_identical(p$x$tooltip, list(sort = "none", showNull = FALSE, offset = 15, synced = FALSE))
  expect_null(p$x$config$options$legend$show)
})

test_that("uTooltip() options", {
  p <- uPlot(temperatures) |>
    uTooltip(date_format = "{DD}/{MM}", sort = "desc", show_null = TRUE, hide_legend = TRUE, offset = 20)
  expect_identical(p$x$tooltip$dateFormat, "{DD}/{MM}")
  expect_identical(p$x$tooltip$sort, "desc")
  expect_true(p$x$tooltip$showNull)
  expect_identical(p$x$tooltip$offset, 20)
  expect_false(p$x$config$options$legend$show)
})

test_that("uTooltip() validates its inputs", {
  expect_error(uTooltip(list()), "uPlot\\(\\) object")
  expect_error(uTooltip(uPlot(temperatures), sort = "random"))
  expect_error(uTooltip(uPlot(temperatures), date_format = 1), "date_format")
  expect_error(uTooltip(uScatter(cars$speed, cars$dist)), "scatter")
})

test_that("uTooltip() synced option", {
  p <- uPlot(temperatures) |> uTooltip(synced = TRUE)
  expect_true(p$x$tooltip$synced)
  expect_error(uTooltip(uPlot(temperatures), synced = "yes"), "synced")
})
