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
import { ungzip } from "pako";
import * as dayjs from "dayjs";
import utc from "dayjs/plugin/utc";
import timezone from "dayjs/plugin/timezone";
dayjs.extend(utc);
dayjs.extend(timezone);

const getExtrasHeight = (u) => {
  let h = 0;
  const extras = u.root.querySelectorAll(".u-legend, .u-title");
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
          u.setSize({
            width: entry.contentRect.width,
            height: entry.contentRect.height - getExtrasHeight(u),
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
        data = x.config.data;
        if (x.use_gzipped_json) {
          const gezipedData = atob(data);
          const gzipedDataArray = Uint8Array.from(gezipedData, (c) =>
            c.charCodeAt(0),
          );
          const ungzipedData = ungzip(gzipedDataArray);
          const decodedData = new TextDecoder().decode(ungzipedData);
          data = JSON.parse(decodedData);
        }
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
      plot.setData(obj.data);
    }
  });
  Shiny.addCustomMessageHandler("uplot-setSeries", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      plot.setSeries(obj.seriesIdx, obj.options);
    }
  });
  Shiny.addCustomMessageHandler("uplot-addSeries", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      plot.addSeries(obj.options, obj.seriesIdx);
    }
  });
  Shiny.addCustomMessageHandler("uplot-delSeries", function (obj) {
    var plot = utils.getWidget(obj.id);
    if (plot) {
      plot.delSeries(obj.seriesIdx);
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
  dayjs,
};
