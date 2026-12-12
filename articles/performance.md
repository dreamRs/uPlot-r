# Performance

µPlot is one of the fastest JavaScript libraries to draw time series: it
can display millions of points while remaining fluid. This article
explains how {uPlot} sends data to the browser, what it costs, and gives
some tips for large datasets.

``` r

library(uPlot)
```

The package contains a light version of the `eco2mix` dataset (2025 -
2026), here we use the complete version (2012 - 2026), available in the
GitHub repository:

``` r

url <- "https://github.com/dreamRs/uPlot-r/raw/main/data-raw/eco2mix-full.rds"
path <- tempfile(fileext = ".rds")
download.file(url, path, mode = "wb", quiet = TRUE)
eco2mix_full <- readRDS(path)
```

## A large dataset

The complete `eco2mix` dataset contains hourly electricity data in
France from 2012 to 2026: 10 series of 131,031 points, so 1,310,310
values. The whole dataset can be displayed in a single chart:

``` r

uPlot(eco2mix_full) |>
  uOptions(title = "Electricity consumption and production in France") |>
  uColors(
    consumption = "#2F2F2F",
    nuclear = "#e4a701",
    hydraulic = "#2672b0",
    wind = "#72cbb7",
    solar = "#d66b0d",
    gas = "#f20809",
    coal = "#a68832",
    fuel = "#80549f",
    pumping = "#0e4269",
    bioenergies = "#156956"
  ) |>
  uTooltip(sort = "desc") |>
  uRangeSelector(start = as.POSIXct("2026-01-01"))
```

Zoom with the slider or by selecting an area, cursor and tooltip remain
instantaneous.

## How data are sent to the browser

Data used in a chart have to be sent from R to the browser, this step is
often the most expensive with large data. The `encoding` argument of
[`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md) (and
[`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md))
controls how it’s done:

- `"json"`: data are serialized in JSON, like in most htmlwidgets. JSON
  is a text format: each number is written with its digits, and creating
  it in R and reading it in the browser is slow for large data.
- `"binary"`: numeric vectors are sent in a binary format (encoded in
  base64), which is very fast to create in R and to decode in the
  browser. This encoding is **lossless**, and data are packed as much as
  possible:
  - regularly spaced x values (e.g. hourly data) are sent as a start
    value and a step,
  - values with at most 4 decimals are stored as integers on 1, 2 or 4
    bytes (instead of 8), and restored exactly in the browser,
  - other values are sent in double precision, missing values (`NA`) are
    kept.
- `"gzip"`: JSON compressed with gzip, which gives the smallest pages
  when data are compressible, but it’s slower to create in R and to
  decode in the browser.
- `"auto"` (default): `"binary"` from 10,000 values, `"json"` otherwise.

So in most cases, you don’t have anything to do: large data are
automatically sent in binary.

## Comparison

Let’s measure the time needed to create a page with a chart, and the
size of this page, for each encoding:

``` r

measure <- function(data, encoding) {
  file <- tempfile(fileext = ".html")
  time <- system.time({
    widget <- uPlot(data, encoding = encoding)
    htmlwidgets::saveWidget(widget, file, selfcontained = FALSE)
  })
  data.frame(
    encoding = encoding,
    time_s = round(time[["elapsed"]], 2),
    size_MB = round(file.size(file) / 1e6, 1)
  )
}
```

With the complete `eco2mix` dataset:

``` r

do.call(rbind, lapply(c("json", "gzip", "binary"), measure, data = eco2mix_full))
#>   encoding time_s size_MB
#> 1     json   0.47     7.6
#> 2     gzip   0.51     3.4
#> 3   binary   0.15     4.3
```

With 1 million points, regularly spaced and with 1 decimal:

``` r

n <- 1e6
simulated <- data.frame(
  time = as.POSIXct("2000-01-01", tz = "UTC") + seq_len(n) * 60,
  value = round(cumsum(rnorm(n)) + 1000, 1)
)
do.call(rbind, lapply(c("json", "gzip", "binary"), measure, data = simulated))
#>   encoding time_s size_MB
#> 1     json   2.78    16.0
#> 2     gzip   2.36     4.4
#> 3   binary   0.12     2.7
```

In the browser, decoding binary data is also faster than parsing JSON.
Times measured with Chromium (indicative, time from page loading to the
chart displayed):

| Data             |   JSON |     gzip | binary |
|:-----------------|-------:|---------:|-------:|
| 1 million points | 362 ms |   407 ms | 193 ms |
| 5 million points | 819 ms | 1,042 ms | 569 ms |

Memory used is also lower than with gzip, which needs to decompress a
large JSON string before parsing it.

## Rendering

Once data are in the browser, µPlot only draws what is visible: when
several points fall in the same pixel, they are aggregated so that only
a few segments are drawn by pixel. Drawing time depends on the number of
points in the visible range:

- about 25 to 40 ms for 1 million points visible (full view),
- 2 to 3 ms when zoomed on 5% of 1 million points,
- moving the cursor or updating the tooltip doesn’t depend on the number
  of points.

## Tips for large datasets

**Let the default encoding.** `encoding = "auto"` uses the binary format
for large data. Use `"gzip"` only if the size of the page matters more
than the time to create and display it.

**Round your values.** Values with few decimals are stored as small
integers, keep only the precision you need:

``` r

data$value <- round(data$value, 1)
```

**Use regular time steps.** Regularly spaced x values are almost free to
send. If some time steps are missing in your data, add them with `NA`
values (gaps will be displayed in the chart).

**Display a subset first.** The first draw is faster when only a part of
the data is visible, use
[`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md)
with `start` and `end`, or hide secondary series with
`uSeries(show = FALSE)`:

``` r

uPlot(eco2mix_full) |>
  uSeries("fuel", show = FALSE) |>
  uSeries("coal", show = FALSE) |>
  uRangeSelector(start = as.POSIXct("2026-01-01"))
```

**In Shiny, update data with a proxy.**
[`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md)
with [`uProxy()`](https://dreamrs.github.io/uPlot-r/reference/uProxy.md)
replaces data without recreating the chart, and also uses the binary
format for large data:

``` r

observeEvent(input$source, {
  uProxy("chart") |>
    uSetData(eco2mix[, c("datetime", input$source)])
})
```

**Aggregate very large data.** Beyond a few million points, a full view
takes more than 100 ms to draw and pages become heavy. If you don’t need
every point, aggregate data in R (e.g. hourly values to daily values)
before plotting.
