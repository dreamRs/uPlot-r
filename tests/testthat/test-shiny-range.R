test_that("type of x values is stored", {
  expect_identical(uPlot(temperatures)$x$x_type, list(type = "Date"))
  p <- uPlot(data.frame(t = as.POSIXct("2025-01-01", tz = "Europe/Paris"), y = 1))
  expect_identical(p$x$x_type, list(type = "POSIXct", tz = "Europe/Paris"))
  expect_identical(uPlot(data.frame(x = 1:3, y = 1:3))$x$x_type, list(type = "numeric"))
  expect_identical(uPlot()$x$x_type, list(type = "numeric"))
  expect_identical(uPlot(list(as.Date("2025-01-01"), 1))$x$x_type, list(type = "Date"))
  expect_identical(uScatter(1:3, 1:3)$x$x_type, list(type = "numeric"))
  p <- uPlot(data.frame(x = 1:3, y = 1:3)) |> uSetData(temperatures)
  expect_identical(p$x$x_type, list(type = "Date"))
})

test_that("x type is not serialized with data", {
  p <- uPlot(data.frame(x = as.Date("1970-01-02"), y = 2), encoding = "json")
  expect_identical(as.character(htmlwidgets:::toJSON(p$x$config$data)), "[[86400],[2]]")
})

test_that("proxy uSetData() sends the type of x values", {
  session <- fake_session()
  uProxy("plot", session = session) |> uSetData(temperatures[1:3, 1:2])
  expect_identical(last_message(session)$message$xType, list(type = "Date"))
})

test_that("range sent by the browser is converted", {
  expect_null(uPlot:::convert_range(NULL))
  expect_null(uPlot:::convert_range(list(min = 1)))
  expect_identical(uPlot:::convert_range(list(min = 1, max = 2.5, type = "numeric")), c(1, 2.5))
  expect_identical(uPlot:::convert_range(list(min = 1, max = 2)), c(1, 2))
  # Date: rounded to include the whole range
  rng <- uPlot:::convert_range(list(min = 86400 * 1.5, max = 86400 * 3.2, type = "Date"))
  expect_identical(rng, as.Date(c("1970-01-02", "1970-01-05")))
  # POSIXct, with time zone
  rng <- uPlot:::convert_range(list(min = 0, max = 3600, type = "POSIXct", tz = "Europe/Paris"))
  expect_s3_class(rng, "POSIXct")
  expect_identical(attr(rng, "tzone"), "Europe/Paris")
  expect_identical(format(rng, "%H:%M"), c("01:00", "02:00"))
  expect_identical(as.numeric(rng), c(0, 3600))
})
