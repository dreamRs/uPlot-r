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
    xintercept = as.POSIXct("2012-01-01 08:00:00"),
    color = "orange"
  ) |>
  uHookVLine(
    xintercept = as.POSIXct("2012-01-01 14:00:00"),
    color = "magenta", dash = c(5, 5)
  ) |>
  uHookHLine(
    yintercept = 50000,
    color = "green",
    width = 3
  ) |>
  uHookHLine(
    yintercept = 56000,
    color = "blue", dash = c(5, 5)
  ) |>
  uHookVRect(
    xmin = as.POSIXct("2012-01-01 02:00:00"),
    xmax = as.POSIXct("2012-01-01 05:00:00"),
    fill = "grey",
    alpha = 0.3
  ) |>
  uHookHRect(
    ymin = 45000,
    ymax = 46500,
    fill = "red",
    alpha = 0.1
  )

{"x":{"config":{"data":[[1325372400,1325376000,1325379600,1325383200,1325386800,1325390400,1325394000,1325397600,1325401200,1325404800,1325408400,1325412000,1325415600,1325419200,1325422800,1325426400,1325430000,1325433600,1325437200,1325440800,1325444400,1325448000,1325451600,1325455200],[58315,56231,55532,52496,49161,46656,45827,45580,45770,45730,47421,49114,50975,53651,51025,49148,48335,49256,54425,57333,57752,56054,53890,56577]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"drawAxes":["drawVLine({\"xintercept\":1325404800,\"color\":\"orange\"})","drawVLine({\"xintercept\":1325426400,\"color\":\"magenta\",\"dash\":[5,5]})","drawHLine({\"yintercept\":50000,\"color\":\"green\",\"width\":3})","drawHLine({\"yintercept\":56000,\"color\":\"blue\",\"dash\":[5,5]})","drawVRect({\"xmin\":1325383200,\"xmax\":1325394000,\"fill\":\"grey\",\"alpha\":0.3})","drawHRect({\"ymin\":45000,\"ymax\":46500,\"fill\":\"red\",\"alpha\":0.1})"]}}},"use_gzipped_json":false,"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"]},"evals":["config.options.hooks.drawAxes.0","config.options.hooks.drawAxes.1","config.options.hooks.drawAxes.2","config.options.hooks.drawAxes.3","config.options.hooks.drawAxes.4","config.options.hooks.drawAxes.5"],"jsHooks":[]}

# Equivalent with JS functions
uPlot(eco2mix[1:24, c(1, 2)]) |>
  uOptions(
    hooks = list(
      drawAxes = list(
        # Horizontal lines
        JS("drawHLine({yintercept: 50000, color: 'green', width: 3})"),
        JS("drawHLine({yintercept: 56000, color: 'blue', dash: [5, 5]})"),
        # Vertical line
        JS("drawVLine({xintercept: 1325383200, color: 'orange', width: 3})"),
        # Vertical band
        JS("drawVRect({xmin: 1325419200, xmax: 1325430000, fill: 'grey', alpha: 0.3})"),
        # Horizontal band
        JS("drawHRect({ymin: 45000, ymax: 46500, fill: 'red', alpha: 0.1})")
      )
    )
  )

{"x":{"config":{"data":[[1325372400,1325376000,1325379600,1325383200,1325386800,1325390400,1325394000,1325397600,1325401200,1325404800,1325408400,1325412000,1325415600,1325419200,1325422800,1325426400,1325430000,1325433600,1325437200,1325440800,1325444400,1325448000,1325451600,1325455200],[58315,56231,55532,52496,49161,46656,45827,45580,45770,45730,47421,49114,50975,53651,51025,49148,48335,49256,54425,57333,57752,56054,53890,56577]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"drawAxes":["drawHLine({yintercept: 50000, color: 'green', width: 3})","drawHLine({yintercept: 56000, color: 'blue', dash: [5, 5]})","drawVLine({xintercept: 1325383200, color: 'orange', width: 3})","drawVRect({xmin: 1325419200, xmax: 1325430000, fill: 'grey', alpha: 0.3})","drawHRect({ymin: 45000, ymax: 46500, fill: 'red', alpha: 0.1})"]}}},"use_gzipped_json":false,"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"]},"evals":["config.options.hooks.drawAxes.0","config.options.hooks.drawAxes.1","config.options.hooks.drawAxes.2","config.options.hooks.drawAxes.3","config.options.hooks.drawAxes.4"],"jsHooks":[]}
# Full JS function to draw horizontal line
uPlot(eco2mix[1:24, c(1, 2)]) |>
  uOptions(
    hooks = list(
      draw = list(
        JS(
          "u => {
            let y = u.valToPos(50000, 'y', true);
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

{"x":{"config":{"data":[[1325372400,1325376000,1325379600,1325383200,1325386800,1325390400,1325394000,1325397600,1325401200,1325404800,1325408400,1325412000,1325415600,1325419200,1325422800,1325426400,1325430000,1325433600,1325437200,1325440800,1325444400,1325448000,1325451600,1325455200],[58315,56231,55532,52496,49161,46656,45827,45580,45770,45730,47421,49114,50975,53651,51025,49148,48335,49256,54425,57333,57752,56054,53890,56577]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"draw":["u => {\n            let y = u.valToPos(50000, 'y', true);\n            let xl = u.valToPos(u.scales.x.min, 'x', true);\n            let xr = u.valToPos(u.scales.x.max, 'x', true);\n            u.ctx.save();\n            u.ctx.beginPath();\n            u.ctx.moveTo(xl, y);\n            u.ctx.lineTo(xr, y);\n            u.ctx.strokeStyle = 'blue';\n            u.ctx.lineWidth = 2;\n            u.ctx.setLineDash([5, 5]);\n            u.ctx.stroke();\n            u.ctx.restore();\n          }"]}}},"use_gzipped_json":false,"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"]},"evals":["config.options.hooks.draw.0"],"jsHooks":[]}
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
            let xl = u.valToPos(1325397600, 'x', true);
            let xr = u.valToPos(1325412000, 'x', true);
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

{"x":{"config":{"data":[[1325372400,1325376000,1325379600,1325383200,1325386800,1325390400,1325394000,1325397600,1325401200,1325404800,1325408400,1325412000,1325415600,1325419200,1325422800,1325426400,1325430000,1325433600,1325437200,1325440800,1325444400,1325448000,1325451600,1325455200],[58315,56231,55532,52496,49161,46656,45827,45580,45770,45730,47421,49114,50975,53651,51025,49148,48335,49256,54425,57333,57752,56054,53890,56577]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"hooks":{"drawAxes":["u => {\n            let yt = u.valToPos(u.scales.y.max, 'y', true);\n            let yb = u.valToPos(u.scales.y.min, 'y', true);\n            let xl = u.valToPos(1325397600, 'x', true);\n            let xr = u.valToPos(1325412000, 'x', true);\n            u.ctx.save();\n            u.ctx.beginPath();\n            u.ctx.fillStyle = 'red';\n            u.ctx.globalAlpha = 0.1;\n            u.ctx.fillRect(xl, yt, xr - xl, yb - yt);\n            u.ctx.restore();\n          }"]}}},"use_gzipped_json":false,"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"]},"evals":["config.options.hooks.drawAxes.0"],"jsHooks":[]}
```
