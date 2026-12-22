# Hooks for drawing lines and rectangles

Hooks for drawing lines and rectangles

## Usage

``` r
uHookVLine(uplot, xintercept, color = NULL, width = NULL, dash = NULL)

uHookHLine(
  uplot,
  yintercept,
  color = NULL,
  width = NULL,
  dash = NULL,
  scale = NULL
)

uHookVRect(uplot, xmin, xmax, fill = NULL, alpha = NULL)

uHookHRect(uplot, ymin, ymax, fill = NULL, alpha = NULL, scale = NULL)
```

## Arguments

- uplot:

  Chart created with
  [`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md).

- xintercept, yintercept:

  Coordinates for lines, can be vectors of several values to draw
  several lines.

- color, fill:

  Color.

- width:

  Width for lines (in CSS pixels).

- dash:

  Line dash pattern, e.g. `c(5, 5)`.

- scale:

  Scale key to use for y values, default to `"y"`.

- xmin, xmax, ymin, ymax:

  Coordinates for rectangles, can be vectors to draw several rectangles
  (`xmin` and `xmax`, or `ymin` and `ymax`, must have the same length).

- alpha:

  Transparency parameter.

## Value

An `htmlwidget` object of class `"uPlot"`.

## Examples

``` r
library(uPlot)

uPlot(eco2mix[1:24, c(1, 2)]) |>
  uHookVLine(
    xintercept = as.POSIXct("2025-01-01 08:00:00"),
    color = "orange"
  ) |>
  uHookVLine(
    xintercept = as.POSIXct("2025-01-01 14:00:00"),
    color = "magenta", dash = c(5, 5)
  ) |>
  uHookHLine(
    yintercept = 60000,
    color = "green",
    width = 3
  ) |>
  uHookHLine(
    yintercept = 65000,
    color = "blue", dash = c(5, 5)
  ) |>
  uHookVRect(
    xmin = as.POSIXct("2025-01-01 02:00:00"),
    xmax = as.POSIXct("2025-01-01 05:00:00"),
    fill = "grey",
    alpha = 0.3
  ) |>
  uHookHRect(
    ymin = 55000,
    ymax = 57000,
    fill = "red",
    alpha = 0.1
  )

{"x":{"config":{"data":[[1735686000,1735689600,1735693200,1735696800,1735700400,1735704000,1735707600,1735711200,1735714800,1735718400,1735722000,1735725600,1735729200,1735732800,1735736400,1735740000,1735743600,1735747200,1735750800,1735754400,1735758000,1735761600,1735765200,1735768800],[65184,62493,61803,60417,58005,56503,56568,57383,57715,57880,58802,59750,61057,63200,60679,57924,56451,56641,60446,63078,63178,60916,59000,60741]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"drawAxes":["drawVLine({\"xintercept\":1735718400,\"color\":\"orange\"})","drawVLine({\"xintercept\":1735740000,\"color\":\"magenta\",\"dash\":[5,5]})","drawHLine({\"yintercept\":60000,\"color\":\"green\",\"width\":3})","drawHLine({\"yintercept\":65000,\"color\":\"blue\",\"dash\":[5,5]})","drawVRect({\"xmin\":1735696800,\"xmax\":1735707600,\"fill\":\"grey\",\"alpha\":0.3})","drawHRect({\"ymin\":55000,\"ymax\":57000,\"fill\":\"red\",\"alpha\":0.1})"]}}},"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"],"x_type":{"type":"POSIXct","tz":"UTC"},"x_time":null},"evals":["config.options.hooks.drawAxes.0","config.options.hooks.drawAxes.1","config.options.hooks.drawAxes.2","config.options.hooks.drawAxes.3","config.options.hooks.drawAxes.4","config.options.hooks.drawAxes.5"],"jsHooks":[]}

# Equivalent with JS functions
uPlot(eco2mix[1:24, c(1, 2)]) |>
  uOptions(
    hooks = list(
      drawAxes = list(
        # Horizontal lines
        JS("drawHLine({yintercept: 60000, color: 'green', width: 3})"),
        JS("drawHLine({yintercept: 65000, color: 'blue', dash: [5, 5]})"),
        # Vertical line
        JS("drawVLine({xintercept: 1735696800, color: 'orange', width: 3})"),
        # Vertical band
        JS("drawVRect({xmin: 1735732800, xmax: 1735743600, fill: 'grey', alpha: 0.3})"),
        # Horizontal band
        JS("drawHRect({ymin: 55000, ymax: 57000, fill: 'red', alpha: 0.1})")
      )
    )
  )

{"x":{"config":{"data":[[1735686000,1735689600,1735693200,1735696800,1735700400,1735704000,1735707600,1735711200,1735714800,1735718400,1735722000,1735725600,1735729200,1735732800,1735736400,1735740000,1735743600,1735747200,1735750800,1735754400,1735758000,1735761600,1735765200,1735768800],[65184,62493,61803,60417,58005,56503,56568,57383,57715,57880,58802,59750,61057,63200,60679,57924,56451,56641,60446,63078,63178,60916,59000,60741]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"drawAxes":["drawHLine({yintercept: 60000, color: 'green', width: 3})","drawHLine({yintercept: 65000, color: 'blue', dash: [5, 5]})","drawVLine({xintercept: 1735696800, color: 'orange', width: 3})","drawVRect({xmin: 1735732800, xmax: 1735743600, fill: 'grey', alpha: 0.3})","drawHRect({ymin: 55000, ymax: 57000, fill: 'red', alpha: 0.1})"]}}},"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"],"x_type":{"type":"POSIXct","tz":"UTC"},"x_time":null},"evals":["config.options.hooks.drawAxes.0","config.options.hooks.drawAxes.1","config.options.hooks.drawAxes.2","config.options.hooks.drawAxes.3","config.options.hooks.drawAxes.4"],"jsHooks":[]}
# Full JS function to draw horizontal line
uPlot(eco2mix[1:24, c(1, 2)]) |>
  uOptions(
    hooks = list(
      draw = list(
        JS(
          "u => {
            let y = u.valToPos(60000, 'y', true);
            let xl = u.valToPos(u.scales.x.min, 'x', true);
            let xr = u.valToPos(u.scales.x.max, 'x', true);
            u.ctx.save();
            u.ctx.beginPath();
            u.ctx.moveTo(xl, y);
            u.ctx.lineTo(xr, y);
            u.ctx.strokeStyle = 'blue';
            u.ctx.lineWidth = 2;
            u.ctx.setLineDash([5, 5]);
            u.ctx.stroke();
            u.ctx.restore();
          }"
        )
      )
    )
  )

{"x":{"config":{"data":[[1735686000,1735689600,1735693200,1735696800,1735700400,1735704000,1735707600,1735711200,1735714800,1735718400,1735722000,1735725600,1735729200,1735732800,1735736400,1735740000,1735743600,1735747200,1735750800,1735754400,1735758000,1735761600,1735765200,1735768800],[65184,62493,61803,60417,58005,56503,56568,57383,57715,57880,58802,59750,61057,63200,60679,57924,56451,56641,60446,63078,63178,60916,59000,60741]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"draw":["u => {\n            let y = u.valToPos(60000, 'y', true);\n            let xl = u.valToPos(u.scales.x.min, 'x', true);\n            let xr = u.valToPos(u.scales.x.max, 'x', true);\n            u.ctx.save();\n            u.ctx.beginPath();\n            u.ctx.moveTo(xl, y);\n            u.ctx.lineTo(xr, y);\n            u.ctx.strokeStyle = 'blue';\n            u.ctx.lineWidth = 2;\n            u.ctx.setLineDash([5, 5]);\n            u.ctx.stroke();\n            u.ctx.restore();\n          }"]}}},"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"],"x_type":{"type":"POSIXct","tz":"UTC"},"x_time":null},"evals":["config.options.hooks.draw.0"],"jsHooks":[]}
# JS function to draw a rectangle
# (use unix timestamp on x axis)
uPlot(eco2mix[1:24, c(1, 2)]) |>
  uOptions(
    hooks = list(
      drawAxes = list(
        JS(
          "u => {
            let yt = u.valToPos(u.scales.y.max, 'y', true);
            let yb = u.valToPos(u.scales.y.min, 'y', true);
            let xl = u.valToPos(1735711200, 'x', true);
            let xr = u.valToPos(1735725600, 'x', true);
            u.ctx.save();
            u.ctx.beginPath();
            u.ctx.fillStyle = 'red';
            u.ctx.globalAlpha = 0.1;
            u.ctx.fillRect(xl, yt, xr - xl, yb - yt);
            u.ctx.restore();
          }"
        )
      )
    )
  )

{"x":{"config":{"data":[[1735686000,1735689600,1735693200,1735696800,1735700400,1735704000,1735707600,1735711200,1735714800,1735718400,1735722000,1735725600,1735729200,1735732800,1735736400,1735740000,1735743600,1735747200,1735750800,1735754400,1735758000,1735761600,1735765200,1735768800],[65184,62493,61803,60417,58005,56503,56568,57383,57715,57880,58802,59750,61057,63200,60679,57924,56451,56641,60446,63078,63178,60916,59000,60741]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"drawAxes":["u => {\n            let yt = u.valToPos(u.scales.y.max, 'y', true);\n            let yb = u.valToPos(u.scales.y.min, 'y', true);\n            let xl = u.valToPos(1735711200, 'x', true);\n            let xr = u.valToPos(1735725600, 'x', true);\n            u.ctx.save();\n            u.ctx.beginPath();\n            u.ctx.fillStyle = 'red';\n            u.ctx.globalAlpha = 0.1;\n            u.ctx.fillRect(xl, yt, xr - xl, yb - yt);\n            u.ctx.restore();\n          }"]}}},"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"],"x_type":{"type":"POSIXct","tz":"UTC"},"x_time":null},"evals":["config.options.hooks.drawAxes.0"],"jsHooks":[]}
```
