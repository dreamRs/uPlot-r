import "widgets";
import uPlot from "uplot";
import "uplot/dist/uPlot.min.css";
import * as utils from "../modules/utils";
import { stackedChart } from "../modules/stack";
import { tooltipPlugin } from "../modules/tooltipPlugin";
import { legendAsTooltipPlugin } from "../modules/legendAsTooltipPlugin";
import { wheelZoomPlugin } from "../modules/wheelZoomPlugin";
import { columnHighlightPlugin } from "../modules/columnHighlightPlugin";
import { drawPoints } from "../modules/drawPoints";
import { drawHLine, drawVLine, drawVRect, drawHRect } from "../modules/draw";
import { candlestickPlugin } from "../modules/candlestickPlugin";
import { rangeSelectorPlugin } from "../modules/rangeSelectorPlugin";
import { sharedTooltipPlugin } from "../modules/sharedTooltipPlugin";
import { syncZoomPlugin, syncCursorPlugin } from "../modules/syncZoomPlugin";
import { shinyRangePlugin } from "../modules/shinyRangePlugin";
import * as dayjs from "dayjs";
import utc from "dayjs/plugin/utc";
import timezone from "dayjs/plugin/timezone";
dayjs.extend(utc);
dayjs.extend(timezone);

// Compute y-axes size from the longest tick label (from uPlot axis-autosize demo)
const autoSizeAxis = (self, values, axisIdx, cycleNum) => {
  const axis = self.axes[axisIdx];
  let axisSize = axis.ticks.size + axis.gap;
  const longestVal = (values || []).reduce((acc, val) => {
    val = String(val);
    return val.length > acc.length ? val : acc;
  }, "");
  if (longestVal !== "") {
    self.ctx.font = axis.font[0];
    axisSize += self.ctx.measureText(longestVal).width / devicePixelRatio;
  }
  axisSize = Math.ceil(axisSize);
  // during the same layout, size can only grow: ensure convergence
  // without truncating labels computed in a previous cycle
  if (cycleNum > 1) return Math.max(axisSize, axis._size || 0);
  return axisSize;
};

// Use auto size for y-axes when no size is provided
const setAxesSize = (options) => {
  let axes = options.axes || [];
  while (axes.length < 2) axes.push({});
  axes = axes.map((axis, i) => {
    axis = axis || {};
    if (i > 0 && axis.size === undefined) axis.size = autoSizeAxis;
    return axis;
  });
  options.axes = axes;
};

// Set if the x-axis is a time scale, unless defined by the user
// (empty lists in R are serialized as arrays)
const setTimeScale = (options, time) => {
  const scales = Object.assign({}, options.scales);
  scales.x = Object.assign({}, scales.x);
  if (scales.x.time == null) scales.x.time = time;
  options.scales = scales;
};

const toArray = (x) => (x == null ? [] : Array.isArray(x) ? x.slice() : [x]);

// Index of a series targeted by a proxy method (by name or by index)
const seriesIndex = (plot, obj) => {
  if (obj.seriesName == null) return obj.seriesIdx;
  const names = plot._seriesNames || [];
  let idx = names.indexOf(obj.seriesName);
  if (idx < 0) idx = plot.series.findIndex((s) => s.label === obj.seriesName);
  if (idx < 0) console.warn("uPlot: series '" + obj.seriesName + "' not found");
  return idx;
};

const getExtrasHeight = (u) => {
  let h = 0;
  const extras = u.root.querySelectorAll(":scope > .u-legend, :scope > .u-title, :scope > .u-range-selector");
  for (let extra of extras) {
    h += Math.floor(extra.offsetHeight);
  }
  return h;
};

HTMLWidgets.widget({
  name: "uPlot",

  type: "output",

  factory: function (el, width, height) {
    var plot, options, data, observer;

    // Called by uPlot to attach the chart to the DOM
    const attach = (u, init) => {
      if (observer) observer.disconnect();
      observer = new ResizeObserver((entries) => {
        for (let entry of entries) {
          const { width, height } = entry.contentRect;
          // container is hidden (e.g. inactive tab): keep the current size
          if (width <= 0 || height <= 0) continue;
          // apply the new width before measuring the legend and the title,
          // their height depends on the width available
          u.root.querySelector(".u-wrap").style.width = width + "px";
          u.setSize({
            width: width,
            height: height - getExtrasHeight(u),
          });
        }
      });
      observer.observe(el);
      el.appendChild(u.root);
      init();
    };

    return {
      renderValue: function (x) {
        if (observer) {
          observer.disconnect();
          observer = undefined;
        }
        if (typeof plot !== "undefined") {
          plot.destroy();
          plot = undefined;
        }
        options = x.config.options;
        options.width = el.clientWidth || width;
        options.height = el.clientHeight || height;
        setAxesSize(options);
        if (x.x_time != null) setTimeScale(options, x.x_time);
        const sync = options.cursor && options.cursor.sync;
        if (sync && sync.key && Array.isArray(sync.scales) && sync.scales[1] == null) {
          options.plugins = (options.plugins || []).concat(syncCursorPlugin());
        }
        if (HTMLWidgets.shinyMode && el.id) {
          options.plugins = (options.plugins || []).concat(
            shinyRangePlugin(el.id + "_range"),
          );
        }
        if (x.syncZoom) {
          options.plugins = (options.plugins || []).concat(
            syncZoomPlugin(x.syncZoom),
          );
        }
        if (x.tooltip) {
          options.plugins = (options.plugins || []).concat(
            sharedTooltipPlugin(x.tooltip),
          );
        }
        if (x.rangeSelector) {
          options.plugins = (options.plugins || []).concat(
            rangeSelectorPlugin(x.rangeSelector),
          );
        }
        data = utils.decodeData(x.config.data, x.encoding === "gzip");
        if (x.stacked) {
          if (!options.hooks) options.hooks = {};
          options.hooks.init = [].concat(options.hooks.init || [], [
            (u) => {
              [...u.root.querySelectorAll(".u-legend .u-series")].forEach(
                (el, i) => {
                  if (u.series[i]._hide) {
                    el.style.display = "none";
                  }
                },
              );
            },
          ]);
          plot = stackedChart(options, data, null, attach);
        } else {
          plot = new uPlot(options, data, attach);
        }
        // names of data columns, to find series by name in proxy methods
        plot._seriesNames = toArray(x.series_nms);
        // type of x values, to convert the range sent to Shiny
        plot._xType = x.x_type;
      },
      getWidget: function () {
        return plot;
      },
      resize: function (width, height) {
        // handled by ResizeObserver
      },
    };
  },
});

if (HTMLWidgets.shinyMode) {
  Shiny.addCustomMessageHandler("uplot-api", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      if (typeof plot[obj.method] !== "function") {
        console.warn("uPlot: unknown method '" + obj.method + "'");
        return;
      }
      plot[obj.method].apply(null, obj.args || []);
    }
  });
  Shiny.addCustomMessageHandler("uplot-setData", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      if (obj.names != null) plot._seriesNames = toArray(obj.names);
      if (obj.xType != null) plot._xType = obj.xType;
      const data = utils.decodeData(obj.data);
      if (plot._syncReady) {
        // chart synchronized with uSync(): keep the zoom shared by the group
        const { min, max } = plot.scales.x;
        plot.batch(() => {
          plot.setData(data);
          if (min != null && max != null) plot.setScale("x", { min: min, max: max });
        });
      } else {
        plot.setData(data);
      }
    }
  });
  Shiny.addCustomMessageHandler("uplot-setSeries", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      const idx = seriesIndex(plot, obj);
      if (idx >= 0) plot.setSeries(idx, obj.options);
    }
  });
  Shiny.addCustomMessageHandler("uplot-addSeries", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      plot.addSeries(obj.options, obj.seriesIdx);
      if (plot._seriesNames) {
        plot._seriesNames.splice(obj.seriesIdx, 0, obj.options.label || null);
      }
    }
  });
  Shiny.addCustomMessageHandler("uplot-delSeries", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      const idx = seriesIndex(plot, obj);
      if (idx >= 0) {
        plot.delSeries(idx);
        if (plot._seriesNames) plot._seriesNames.splice(idx, 1);
      }
    }
  });
  Shiny.addCustomMessageHandler("uplot-setScale", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      plot.setScale(obj.scaleKey, obj.limits);
    }
  });
  Shiny.addCustomMessageHandler("uplot-redraw", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      plot.redraw(obj.rebuildPaths, obj.recalcAxes);
    }
  });
}

export {
  uPlot,
  drawPoints,
  drawHLine,
  drawVLine,
  drawVRect,
  drawHRect,
  wheelZoomPlugin,
  tooltipPlugin,
  legendAsTooltipPlugin,
  columnHighlightPlugin,
  candlestickPlugin,
  rangeSelectorPlugin,
  sharedTooltipPlugin,
  syncZoomPlugin,
  dayjs,
};
