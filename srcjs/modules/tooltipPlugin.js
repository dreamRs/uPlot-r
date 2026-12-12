import uPlot from "uplot";

const tooltipPlugin = (
  formatDate = "{YYYY}/{MM}/{DD} {HH}:{mm}:{ss}",
  separator = " - ",
  shiftX = 10,
  shiftY = 10,
) => {
  let tooltipLeftOffset = 0;
  let tooltipTopOffset = 0;

  const tooltip = document.createElement("div");
  tooltip.className = "u-tooltip";
  tooltip.style.position = "absolute";
  tooltip.style.display = "none";
  tooltip.style.pointerEvents = "none";
  tooltip.style.zIndex = 100;
  tooltip.style.padding = "4px";
  tooltip.style.border = "2px solid black";
  tooltip.style.background = "#FFF";

  let seriesIdx = null;
  let dataIdx = null;
  let over;
  let tooltipVisible = false;

  const fmtDate = uPlot.fmtDate(formatDate);

  function formatX(u, xVal) {
    if (u.scales.x.time) {
      return fmtDate(new Date(xVal * 1e3));
    }
    return u.series[0].value(u, xVal, 0, dataIdx);
  }

  function showTooltip() {
    if (!tooltipVisible) {
      tooltip.style.display = "block";
      over.style.cursor = "crosshair";
      tooltipVisible = true;
    }
  }

  function hideTooltip() {
    if (tooltipVisible) {
      tooltip.style.display = "none";
      over.style.cursor = null;
      tooltipVisible = false;
    }
  }

  function setTooltip(u) {
    const xVal = u.data[0][dataIdx];
    const yVal = u.data[seriesIdx][dataIdx];
    if (yVal == null || xVal == null) {
      hideTooltip();
      return;
    }
    showTooltip();

    const serie = u.series[seriesIdx];
    const top = u.valToPos(yVal, serie.scale);
    const lft = u.valToPos(xVal, "x");

    tooltip.style.top = tooltipTopOffset + top + shiftY + "px";
    tooltip.style.left = tooltipLeftOffset + lft + shiftX + "px";
    tooltip.style.borderColor = serie._stroke;
    tooltip.textContent =
      formatX(u, xVal) +
      separator +
      serie.value(u, yVal, seriesIdx, dataIdx);
  }

  return {
    hooks: {
      ready: [
        (u) => {
          over = u.over;
          tooltipLeftOffset = parseFloat(over.style.left);
          tooltipTopOffset = parseFloat(over.style.top);
          u.root.querySelector(".u-wrap").appendChild(tooltip);
        },
      ],
      setCursor: [
        (u) => {
          const c = u.cursor;
          if (dataIdx != c.idx) {
            dataIdx = c.idx;
            if (dataIdx == null) hideTooltip();
            else if (seriesIdx != null) setTooltip(u);
          }
        },
      ],
      setSeries: [
        (u, sidx) => {
          if (seriesIdx != sidx) {
            seriesIdx = sidx;
            if (sidx == null) hideTooltip();
            else if (dataIdx != null) setTooltip(u);
          }
        },
      ],
    },
  };
};

export { tooltipPlugin };
