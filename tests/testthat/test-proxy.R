test_that("uProxy() requires a session and handles namespaces", {
  expect_error(uProxy("plot", session = NULL), "server function")
  proxy <- uProxy("plot", session = fake_session())
  expect_s3_class(proxy, "uProxy")
  expect_identical(proxy$id, "plot")
  proxy <- uProxy("plot", session = fake_session(shiny::NS("mod")))
  expect_identical(proxy$id, "mod-plot")
  proxy <- uProxy("mod-plot", session = fake_session(shiny::NS("mod")))
  expect_identical(proxy$id, "mod-plot")
})

test_that("proxy methods send the right messages", {
  session <- fake_session()
  proxy <- uProxy("plot", session = session)

  uSetData(proxy, temperatures[1:3, 1:2])
  msg <- last_message(session)
  expect_identical(msg$type, "uplot-setData")
  expect_identical(msg$message$id, "plot")
  expect_length(msg$message$data, 2)

  uSetSeries(proxy, 2, show = FALSE)
  msg <- last_message(session)
  expect_identical(msg$type, "uplot-setSeries")
  expect_identical(msg$message$seriesIdx, 1)
  expect_identical(msg$message$options, list(show = FALSE))

  uAddSeries(proxy, 3, label = "new")
  msg <- last_message(session)
  expect_identical(msg$type, "uplot-addSeries")
  expect_identical(msg$message$seriesIdx, 2)
  expect_identical(msg$message$options$label, "new")

  uDelSeries(proxy, 3)
  expect_identical(last_message(session)$type, "uplot-delSeries")

  uSetScale(proxy, as.Date("1970-01-02"), as.Date("1970-01-03"))
  msg <- last_message(session)
  expect_identical(msg$type, "uplot-setScale")
  expect_identical(msg$message$limits, list(min = 86400, max = 172800))

  uRedraw(proxy)
  expect_identical(last_message(session)$type, "uplot-redraw")

  uCall(proxy, "setSelect", list(left = 0, width = 10), FALSE)
  msg <- last_message(session)
  expect_identical(msg$type, "uplot-api")
  expect_identical(msg$message$method, "setSelect")
  expect_length(msg$message$args, 2)

  expect_length(session$messages, 7)
})

test_that("proxy-only functions warn on uPlot objects", {
  p <- uPlot(temperatures)
  expect_warning(uRedraw(p), "uProxy")
  expect_warning(uSetSeries(p, 2, show = FALSE), "uProxy")
  expect_warning(uDelSeries(p, 2), "uProxy")
  expect_warning(uSetScale(p, 1, 2), "uProxy")
  expect_error(uCall(p, "redraw"), "uProxy")
})
