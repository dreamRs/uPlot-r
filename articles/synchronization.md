# Synchronize charts

When several charts share the same x-axis (e.g. the same time period),
it is often useful to explore them together: moving the cursor or
zooming in one chart is applied to the others. This vignette shows how
to synchronize charts with
[`uSync()`](https://dreamrs.github.io/uPlot-r/reference/uSync.md), and
how to combine it with the tooltip, the range selector and other
plugins, in documents and in Shiny applications.

``` r

library(uPlot)

# January 2025
january <- subset(eco2mix, datetime < as.POSIXct("2025-02-01", tz = "Europe/Paris"))
#> Warning in .check_tzones(e1, e2): 'tzone' attributes are inconsistent
```

## Synchronize charts

Give the same `group` to all the charts to synchronize:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uSync(group = "basic")
```

``` r

uPlot(january[, c("datetime", "nuclear", "wind")], height = "220px") |>
  uSync(group = "basic")
```

Move the cursor over one chart: the cursor is displayed at the same date
on the other one. Select an area to zoom on both charts, and
double-click to reset the zoom.

Several groups can be used on the same page, they are independent.

## What is synchronized

| Argument | Default | Synchronize |
|:---|:---|:---|
| `cursor` | `TRUE` | the cursor position on the x-axis |
| `zoom` | `TRUE` | the range of the x-axis, whatever how it’s changed: mouse selection, double-click, [`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md), wheel zoom plugin, [`uSetScale()`](https://dreamrs.github.io/uPlot-r/reference/uSetScale.md) and [`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md) in Shiny |
| `series` | `FALSE` | series visibility and focus, when clicking or hovering the legend |
| `y` | `FALSE` | the cursor position on the y-axis |

When `y = FALSE`, the horizontal line of the cursor is only displayed on
the chart hovered, since a position on the y-axis has no meaning on
charts with a different scale.

### Cursor only

With `zoom = FALSE`, each chart keeps its own zoom (mouse selection and
double-click only apply to the chart where they are made), only the
cursor is synchronized:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uSync(group = "cursor-only", zoom = FALSE)
```

``` r

uPlot(january[, c("datetime", "solar")], height = "220px") |>
  uSync(group = "cursor-only", zoom = FALSE)
```

### Zoom only

With `cursor = FALSE`, charts share the same zoom but the cursor stays
in the chart hovered:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uSync(group = "zoom-only", cursor = FALSE)
```

``` r

uPlot(january[, c("datetime", "solar")], height = "220px") |>
  uSync(group = "zoom-only", cursor = FALSE)
```

### Cursor on the y-axis

Use `y = TRUE` for charts sharing the same unit and the same range on
the y-axis, the horizontal line of the cursor is then displayed on all
charts at the same value:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uOptions(scales = list(y = list(range = c(0, 90000)))) |>
  uSync(group = "y-axis", y = TRUE)
```

``` r

uPlot(january[, c("datetime", "nuclear")], height = "220px") |>
  uOptions(scales = list(y = list(range = c(0, 90000)))) |>
  uSync(group = "y-axis", y = TRUE)
```

### Series

With `series = TRUE`, hiding a series by clicking on the legend hides it
in all charts, and hovering a series in the legend highlights it in all
charts. Series are matched by their position, so use this option with
charts having the same series, for example production in MW and as a
share of consumption:

``` r

production <- january[, c("datetime", "nuclear", "wind", "solar")]
share <- production
share[-1] <- lapply(production[-1], function(x) round(100 * x / january$consumption, 1))

uPlot(production, height = "220px") |>
  uAxesY(label = "MW") |>
  uSync(group = "series", series = TRUE)
```

``` r

uPlot(share, height = "220px") |>
  uAxesY(label = "% of consumption") |>
  uSync(group = "series", series = TRUE)
```

## Range selector

Since the zoom is synchronized whatever how it’s changed, a single
[`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md)
can be used to zoom on all the charts of a group. Here the slider is on
the last chart, and the first ones only display one week:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uSync(group = "range")
```

``` r

uPlot(january[, c("datetime", "nuclear", "wind", "solar")], height = "260px") |>
  uSync(group = "range") |>
  uRangeSelector(
    start = as.POSIXct("2025-01-06", tz = "Europe/Paris"),
    end = as.POSIXct("2025-01-13", tz = "Europe/Paris")
  )
```

The slider also follows the zoom made in the other charts: select an
area in the first chart to see the slider move. Each chart can have its
own slider if you prefer.

Another layout is a small chart at the bottom, dedicated to the slider,
to drive the detailed charts above (the slider shows the selected period
within the whole data):

``` r

uPlot(january[, c("datetime", "consumption")], height = "200px") |>
  uSeries("consumption", label = "Consumption (MW)", stroke = "#424242") |>
  uSync(group = "overview")
```

``` r

uPlot(january[, c("datetime", "wind")], height = "200px") |>
  uSeries("wind", label = "Wind (MW)", stroke = "#72cbb7", fill = "#72cbb733") |>
  uSync(group = "overview")
```

``` r

uPlot(january[, c("datetime", "consumption")], height = "120px") |>
  uSeries("consumption", stroke = "#848484") |>
  uOptions(legend = list(show = FALSE)) |>
  uAxesY(show = FALSE) |>
  uSync(group = "overview", cursor = FALSE) |>
  uRangeSelector(
    start = as.POSIXct("2025-01-13", tz = "Europe/Paris"),
    end = as.POSIXct("2025-01-20", tz = "Europe/Paris")
  )
```

Here the small chart is synchronized with `cursor = FALSE`: it only
shares the zoom of the group.

## Tooltips

By default,
[`uTooltip()`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md)
is only displayed on the chart hovered, the other charts display the
cursor at the same date:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uSync(group = "tooltip") |>
  uTooltip(date_format = "{DD}/{MM} at {HH}:{mm}")
```

``` r

uPlot(january[, c("datetime", "nuclear", "wind", "solar")], height = "260px") |>
  uSync(group = "tooltip") |>
  uTooltip(date_format = "{DD}/{MM} at {HH}:{mm}", sort = "desc") |>
  uRangeSelector()
```

Use `synced = TRUE` to display the tooltip on all charts of the group at
the same time, it is placed at the cursor position on the x-axis and
vertically centered:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uSync(group = "tooltip-synced") |>
  uTooltip(date_format = "{DD}/{MM} at {HH}:{mm}", synced = TRUE)
```

``` r

uPlot(january[, c("datetime", "nuclear", "wind", "solar")], height = "260px") |>
  uSync(group = "tooltip-synced") |>
  uTooltip(date_format = "{DD}/{MM} at {HH}:{mm}", synced = TRUE) |>
  uRangeSelector()
```

### Legend as tooltip

The `legendAsTooltipPlugin()` moves the legend into a tooltip following
the cursor, it can be combined with synchronization and the range
selector. The legend is displayed on the chart hovered:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uOptions(plugins = list(JS("legendAsTooltipPlugin()"))) |>
  uSync(group = "legend")
```

``` r

sources <- c("nuclear", "hydraulic", "wind", "solar", "gas")
uPlot(january[, c("datetime", sources)], height = "260px") |>
  uColors(
    nuclear = "#e4a701", hydraulic = "#2672b0", wind = "#72cbb7",
    solar = "#d66b0d", gas = "#f20809"
  ) |>
  uOptions(plugins = list(JS("legendAsTooltipPlugin()"))) |>
  uSync(group = "legend") |>
  uRangeSelector(
    start = as.POSIXct("2025-01-20", tz = "Europe/Paris"),
    end = as.POSIXct("2025-01-27", tz = "Europe/Paris")
  )
```

Compared to
[`uTooltip()`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md),
the legend as tooltip displays all series, including the ones with
missing values, with the same formatting as the legend. Note that it
can’t be clicked to hide a series, since it follows the cursor.

## Other zoom methods

The wheel zoom plugin (see
[`vignette("zoom-options")`](https://dreamrs.github.io/uPlot-r/articles/zoom-options.md))
also zooms on all the charts of a group:

``` r

uPlot(january[, c("datetime", "consumption")], height = "220px") |>
  uOptions(plugins = list(JS("wheelZoomPlugin({factor: 0.75})"))) |>
  uSync(group = "wheel")
```

``` r

uPlot(january[, c("datetime", "nuclear")], height = "220px") |>
  uOptions(plugins = list(JS("wheelZoomPlugin({factor: 0.75})"))) |>
  uSync(group = "wheel")
```

Note that the wheel zoom plugin also zooms on the y-axis, which is not
synchronized.

## Shiny

[`uSync()`](https://dreamrs.github.io/uPlot-r/reference/uSync.md) works
the same way in Shiny applications, with some specific behaviors:

- [`uSetScale()`](https://dreamrs.github.io/uPlot-r/reference/uSetScale.md)
  with a proxy zooms on all the charts of the group, use it on any chart
  of the group.
- `input$<outputId>_range` contains the range of the x-axis displayed,
  since the zoom is shared, use the one of any chart of the group.
- [`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md)
  with a proxy keeps the zoom of the group: the data are updated but the
  displayed period doesn’t change.
- A chart re-rendered (e.g. when an input used in
  [`renderUPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot-shiny.md)
  changes) joins the group with the current zoom.

To update a chart without losing the zoom, prefer a proxy with
[`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md)
to a new rendering. In the application below:

- the period selected in the
  [`dateRangeInput()`](https://rdrr.io/pkg/shiny/man/dateRangeInput.html)
  is applied to all charts with
  [`uSetScale()`](https://dreamrs.github.io/uPlot-r/reference/uSetScale.md),
  and the
  [`dateRangeInput()`](https://rdrr.io/pkg/shiny/man/dateRangeInput.html)
  is updated when zooming in the charts (with
  `input$consumption_range`),
- the production source is changed with
  [`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md),
  without recreating the chart,
- the overview chart at the bottom has a range selector and displays its
  legend as a tooltip.

``` r

library(shiny)
library(uPlot)

sources <- c("nuclear", "hydraulic", "wind", "solar", "gas", "bioenergies")

ui <- fluidPage(
  tags$h3("Electricity in France"),
  fluidRow(
    column(
      width = 4,
      dateRangeInput(
        inputId = "period",
        label = "Zoom on period:",
        start = "2025-01-01",
        end = "2025-01-31"
      )
    ),
    column(
      width = 4,
      selectInput(
        inputId = "source",
        label = "Production source:",
        choices = sources
      )
    )
  ),
  uPlotOutput(outputId = "consumption", height = "250px"),
  uPlotOutput(outputId = "production", height = "250px"),
  uPlotOutput(outputId = "overview", height = "220px")
)

server <- function(input, output, session) {

  output$consumption <- renderUPlot({
    uPlot(eco2mix[, c("datetime", "consumption")]) |>
      uSeries("consumption", label = "Consumption (MW)", stroke = "#424242") |>
      uSync(group = "eco2mix") |>
      uTooltip(date_format = "{DD}/{MM}/{YYYY} {HH}:{mm}")
  })

  # Rendered only once: the source is updated with a proxy,
  # so the chart is not recreated
  output$production <- renderUPlot({
    uPlot(eco2mix[, c("datetime", "nuclear")]) |>
      uSeries(2, label = "Production (MW)", stroke = "#2F6FB3") |>
      uSync(group = "eco2mix") |>
      uTooltip(date_format = "{DD}/{MM}/{YYYY} {HH}:{mm}")
  })

  # All sources, with legend displayed as a tooltip
  # and a range selector to zoom on all charts
  output$overview <- renderUPlot({
    uPlot(eco2mix[, c("datetime", sources)]) |>
      uColors(
        nuclear = "#e4a701", hydraulic = "#2672b0", wind = "#72cbb7",
        solar = "#d66b0d", gas = "#f20809", bioenergies = "#156956"
      ) |>
      uOptions(plugins = list(JS("legendAsTooltipPlugin()"))) |>
      uSync(group = "eco2mix") |>
      uRangeSelector(
        start = as.POSIXct("2025-01-01", tz = "Europe/Paris"),
        end = as.POSIXct("2025-02-01", tz = "Europe/Paris")
      )
  })

  # Change production source without recreating the chart
  observeEvent(input$source, {
    uProxy("production") |>
      uSetData(eco2mix[, c("datetime", input$source)])
  }, ignoreInit = TRUE)

  # Zoom on the period selected: applied to the whole group
  from_chart <- reactiveVal(NULL)
  observeEvent(input$period, {
    # ignore the update made below from the chart
    if (isTRUE(all(input$period == from_chart()))) return()
    uProxy("consumption") |>
      uSetScale(
        min = as.POSIXct(format(input$period[1]), tz = "Europe/Paris"),
        max = as.POSIXct(format(input$period[2] + 1), tz = "Europe/Paris")
      )
  }, ignoreInit = TRUE)

  # Update the period when zooming in the charts:
  # input$<outputId>_range contains the range of the x-axis displayed
  observeEvent(input$consumption_range, {
    range <- input$consumption_range
    dates <- as.Date(c(range[1], range[2] - 1), tz = "Europe/Paris")
    from_chart(dates)
    updateDateRangeInput(session, "period", start = dates[1], end = dates[2])
  })

}

shinyApp(ui, server)
```

The
[`dateRangeInput()`](https://rdrr.io/pkg/shiny/man/dateRangeInput.html)
and the charts update each other: the `from_chart` value avoids zooming
again on the period when it has just been updated from the charts. Note
that the period is converted to whole days in the
[`dateRangeInput()`](https://rdrr.io/pkg/shiny/man/dateRangeInput.html),
while the zoom in the charts can start and end at any time.

## Under the hood

[`uSync()`](https://dreamrs.github.io/uPlot-r/reference/uSync.md) uses
two mechanisms:

- the cursor synchronization is the one provided by µPlot (`cursor.sync`
  option), it can also be set directly with
  `uCursor(sync = list(key = ...))` for advanced settings (see [µPlot
  documentation](https://github.com/leeoniya/uPlot/tree/master/docs)),
- the zoom synchronization is done by {uPlot}: when the x-axis range of
  a chart changes, it’s applied to the other charts of the group.

Charts should have the same x-axis for the synchronization to make
sense: if their data cover different periods, the zoom applied to all
charts is the one of the chart where the zoom was made.
