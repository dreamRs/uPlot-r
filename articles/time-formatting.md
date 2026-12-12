# Time formatting

``` r

library(uPlot)
```

Date-time formats available in µPlot templates, with their R equivalent
in [`format()`](https://rdrr.io/r/base/format.html) (when one exists):

| µPlot | Description | Example | R |
|:---|:---|:---|:---|
| `{YYYY}` | Full year | 2025 | `%Y` |
| `{YY}` | 2-digit year | 25 | `%y` |
| `{MMMM}` | Month name | July | `%B` |
| `{MMM}` | Abbreviated month name | Jul | `%b` |
| [MM](https://github.com/RobinHankin/MM) | Month (zero-padded) | 07 | `%m` |
| `{M}` | Month | 7 |  |
| `{DD}` | Day of month (zero-padded) | 09 | `%d` |
| `{D}` | Day of month | 9 |  |
| `{WWWW}` | Weekday name | Monday | `%A` |
| `{WWW}` | Abbreviated weekday name | Mon | `%a` |
| `{HH}` | Hour, 24h (zero-padded) | 03 | `%H` |
| `{H}` | Hour, 24h | 3 |  |
| `{h}` | Hour, 12h | 9 | (`%I` is zero-padded) |
| `{AA}` | AM / PM | AM | `%p` |
| `{aa}` | am / pm | am |  |
| `{mm}` | Minutes (zero-padded) | 08 | `%M` |
| `{m}` | Minutes | 8 |  |
| `{ss}` | Seconds (zero-padded) | 04 | `%S` |
| `{s}` | Seconds | 4 |  |
| `{fff}` | Milliseconds | 374 |  |

Dates are displayed in the time zone of the browser, see
[below](#time-zone) to use another one.

## Format date-time globally

Use the same format in legend and axes :

``` r

uPlot(eco2mix[1:150, c(1, 2, 6)]) |> 
  uOptions(
    fmtDate = JS("tpl => uPlot.fmtDate('{DD}/{MM}\\n{H}h');")
  )
```

Change months and days labels :

``` r

uPlot(temperatures[1:150, c(1, 2)]) |> 
  uOptions(
    fmtDate = htmlwidgets::JS(
      sprintf(
        "tpl => uPlot.fmtDate('{WWW} {DD}\\n{MMMM}', %s);",
        jsonlite::toJSON(list(
          MMMM = c("janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"),
          MMM = c("jan","fév","mar","avr","mai","juin","juil","août","sept","oct","nov", "déc"),
          WWWW = c("dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi"),
          WWW = c("dim","lun","mar","mer","jeu","ven","sam")
        ))
      )
    )
  )
```

## Format legend

Specify format to use in date-time serie options :

``` r

uPlot(eco2mix[1:150, c(1, 2, 6)]) |>
  uSeries(
    serie = "datetime", # column name
    value = "{DD}/{MM}/{YYYY} at {H}h"
  )
```

## Format x axis

Always use same format for axis ticks :

``` r

uPlot(eco2mix[1:950, c(1, 2, 6)]) |>
  uAxesX(
    values = "{DD}/{MM} {H}h"
  )
```

Specify a custom array to highlight breakpoints and deal with different
levels of zoom :

``` r

eco2mix |> 
  subset(format(datetime, "%Y") == "2020", select = c(1, 2, 6)) |> 
  uPlot(use_gzipped_json = TRUE) |>
  uAxesX(
    values = list(
      #    tick incr        Default        year                         month day                     hour  min           sec   mode
      list(3600 * 24 * 365, "{YYYY}",      NULL,                        NULL, NULL,                   NULL, NULL,         NULL, 1),
      list(3600 * 24 * 28,  "{MMM}",       "\n{YYYY}",                  NULL, NULL,                   NULL, NULL,         NULL, 1),
      list(3600 * 24,       "{DD}/{MM}",   "\n{YYYY}",                  NULL, NULL,                   NULL, NULL,         NULL, 1),
      list(3600,            "{H}h",        "\n{DD}/{MM}/{YY}",          NULL, "\n{DD}/{MM}",          NULL, NULL,         NULL, 1),
      list(60,              "{H}:{mm}",    "\n{DD}/{MM}/{YY}",          NULL, "\n{DD}/{MM}",          NULL, NULL,         NULL, 1),
      list(1,               ":{ss}",       "\n{DD}/{MM}/{YY} {H}:{mm}", NULL, "\n{DD}/{MM} {H}:{mm}", NULL, "\n{H}:{mm}", NULL, 1),
      list(0.001,           ":{ss}.{fff}", "\n{DD}/{MM}/{YY} {H}:{mm}", NULL, "\n{DD}/{MM} {H}:{mm}", NULL, "\n{H}:{mm}", NULL, 1)
    )
  )
```

Custom month names combined with axis formatting:

``` r

eco2mix |> 
  subset(format(datetime, "%Y") == "2020", select = c(1, 2, 6)) |> 
  uPlot(use_gzipped_json = TRUE) |>
  uOptions(
    fmtDate = JS(
      sprintf(
        "tpl => uPlot.fmtDate(tpl, %s);",
        jsonlite::toJSON(list(
          MMMM = c("janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"),
          MMM = c("jan","fév","mar","avr","mai","juin","juil","août","sept","oct","nov", "déc"),
          WWWW = c("dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi"),
          WWW = c("dim","lun","mar","mer","jeu","ven","sam")
        ))
      )
    )
  ) |> 
  uAxesX(
    values = list(
      #    tick incr        Default        year                         month day                     hour  min           sec   mode
      list(3600 * 24 * 365, "{YYYY}",      NULL,                        NULL, NULL,                   NULL, NULL,         NULL, 1),
      list(3600 * 24 * 28,  "{MMM}",       "\n{YYYY}",                  NULL, NULL,                   NULL, NULL,         NULL, 1),
      list(3600 * 24,       "{DD}/{MM}",   "\n{YYYY}",                  NULL, NULL,                   NULL, NULL,         NULL, 1),
      list(3600,            "{H}h",        "\n{DD}/{MM}/{YY}",          NULL, "\n{DD}/{MM}",          NULL, NULL,         NULL, 1),
      list(60,              "{H}:{mm}",    "\n{DD}/{MM}/{YY}",          NULL, "\n{DD}/{MM}",          NULL, NULL,         NULL, 1),
      list(1,               ":{ss}",       "\n{DD}/{MM}/{YY} {H}:{mm}", NULL, "\n{DD}/{MM} {H}:{mm}", NULL, "\n{H}:{mm}", NULL, 1),
      list(0.001,           ":{ss}.{fff}", "\n{DD}/{MM}/{YY} {H}:{mm}", NULL, "\n{DD}/{MM} {H}:{mm}", NULL, "\n{H}:{mm}", NULL, 1)
    )
  )
```

Note that in `uPlot.fmtDate`, first argument is `tpl` which is default
formatting.

Each row of the `values` list defines formats to use for a given tick
increment (in seconds): the default format, then the format to use when
the year, month, day, hour, minute or second changes between two ticks
(`NULL` to keep the default). See [µPlot
documentation](https://github.com/leeoniya/uPlot/tree/master/docs) for
more details.

## Time zone

By default, dates are displayed in the time zone of the browser of the
user. Use the `tzDate` option to display them in a fixed time zone:

``` r

uPlot(eco2mix[1:48, c("datetime", "consumption")]) |> 
  uOptions(
    tzDate = JS("ts => uPlot.tzDate(new Date(ts * 1e3), 'Europe/Paris')")
  )
```

With `"Etc/UTC"`, dates are displayed in UTC.

## Format date-time with dayjs

You can also format date-time with timezone support using the dayjs
JavaScript library (see <https://day.js.org/docs/en/display/format>):

``` r

eco2mix |> 
  subset(format(datetime, "%Y") == "2020", select = c(1, 2, 6)) |> 
  uPlot(use_gzipped_json = TRUE) |>
  uOptions(
    fmtDate = JS("(tpl) => (date) => dayjs(date).tz('Europe/Paris').format(tpl)")
  ) |> 
  uSeries(
    serie = "datetime", # column name
    value = "DD/MM/YYYY [at] H[h]" # format to be applied in legend, use [] to escape characters
  ) |> 
  uAxesX(
    values = list( # format to be applied in x-axis according to zoom level
      #    tick incr        Default    year                month day              hour  min        sec   mode
      list(3600 * 24 * 365, "YYYY",    NULL,               NULL, NULL,            NULL, NULL,      NULL, 1),
      list(3600 * 24 * 28,  "MMM",     "\nYYYY",           NULL, NULL,            NULL, NULL,      NULL, 1),
      list(3600 * 24,       "DD/MM",   "\nYYYY",           NULL, NULL,            NULL, NULL,      NULL, 1),
      list(3600,            "HH",      "\nDD/MM/YY",       NULL, "\nDD/MM",       NULL, NULL,      NULL, 1),
      list(60,              "HH:mm",   "\nDD/MM/YY",       NULL, "\nDD/MM",       NULL, NULL,      NULL, 1),
      list(1,               ":ss",     "\nDD/MM/YY HH:mm", NULL, "\nDD/MM HH:mm", NULL, "\nHH:mm", NULL, 1),
      list(0.001,           ":ss.fff", "\nDD/MM/YY HH:mm", NULL, "\nDD/MM HH:mm", NULL, "\nHH:mm", NULL, 1)
    )
  )
```
