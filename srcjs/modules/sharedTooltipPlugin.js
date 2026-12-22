// Shared tooltip: values of all visible series at the cursor position

import uPlot from "uplot";

const STYLE_ID = "u-tooltip-shared-style";

const CSS = `
.u-tooltip-shared {
  position: fixed;
  z-index: 10000;
  pointer-events: none;
  display: none;
  box-sizing: border-box;
  min-width: 120px;
  max-width: 400px;
  padding: 10px 14px;
  background: #FFF;
  color: #212121;
  border-radius: 8px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.2);
  font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
  font-size: 13px;
  line-height: 1.5;
}
.u-tooltip-shared-title {
  font-weight: bold;
  font-size: 15px;
  margin-bottom: 6px;
  white-space: nowrap;
}
.u-tooltip-shared-row {
  display: flex;
  align-items: center;
  gap: 6px;
  margin: 3px 0;
  white-space: nowrap;
}
.u-tooltip-shared-marker {
  flex: none;
  width: 10px;
  height: 10px;
  border-radius: 50%;
}
.u-tooltip-shared-value {
  font-weight: bold;
}
.u-tooltip-shared-label {
  color: #424242;
}
`;

const injectStyle = () => {
  if (document.getElementById(STYLE_ID)) return;
  const style = document.createElement("style");
  style.id = STYLE_ID;
  style.textContent = CSS;
  document.head.appendChild(style);
};

const seriesColor = (s) => {
  if (typeof s._stroke === "string") return s._stroke;
  if (typeof s._fill === "string") return s._fill;
  return "#757575";
};

const sharedTooltipPlugin = (opts = {}) => {
  const offset = opts.offset == null ? 15 : opts.offset;
  const margin = 8; // minimal distance to viewport borders
  let tooltip;
  let hovered = false;
  let tzDate = (ts) => new Date(ts * 1e3);
  let fmtDate = opts.dateFormat ? uPlot.fmtDate(opts.dateFormat) : null;

  function hide() {
    tooltip.style.display = "none";
  }

  function formatX(u, xVal, idx) {
    if (fmtDate && u.scales.x.time) return fmtDate(tzDate(xVal));
    // same format as in the legend
    return u.series[0].value(u, xVal, 0, idx);
  }

  function render(u, idx) {
    const rows = [];
    for (let i = 1; i < u.series.length; i++) {
      const s = u.series[i];
      if (!s.show) continue;
      // stacked chart: use the value of the series, not the cumulative one
      const v = u._rawValue ? u._rawValue(i, idx) : u.data[i][idx];
      if (v == null && !opts.showNull) continue;
      rows.push({ i, s, v });
    }
    if (opts.sort === "desc" || opts.sort === "asc") {
      const dir = opts.sort === "desc" ? -1 : 1;
      rows.sort((a, b) => {
        if (a.v == null) return 1;
        if (b.v == null) return -1;
        return dir * (a.v - b.v);
      });
    }

    tooltip.textContent = "";
    const title = document.createElement("div");
    title.className = "u-tooltip-shared-title";
    title.textContent = formatX(u, u.data[0][idx], idx);
    tooltip.appendChild(title);

    rows.forEach(({ i, s, v }) => {
      const row = document.createElement("div");
      row.className = "u-tooltip-shared-row";
      const marker = document.createElement("span");
      marker.className = "u-tooltip-shared-marker";
      marker.style.background = seriesColor(s);
      const value = document.createElement("span");
      value.className = "u-tooltip-shared-value";
      value.textContent = s.value(u, v, i, idx);
      const label = document.createElement("span");
      label.className = "u-tooltip-shared-label";
      label.textContent = s.label;
      row.appendChild(marker);
      row.appendChild(value);
      row.appendChild(label);
      tooltip.appendChild(row);
    });
    return rows.length;
  }

  function position(u) {
    const rect = u.over.getBoundingClientRect();
    const x = rect.left + u.cursor.left;
    // on a synchronized chart, the cursor may have no vertical position
    const cursorTop = u.cursor.top;
    const y =
      rect.top +
      (cursorTop >= 0 && cursorTop <= rect.height ? cursorTop : rect.height / 2);
    const w = tooltip.offsetWidth;
    const h = tooltip.offsetHeight;
    const vw = document.documentElement.clientWidth;
    const vh = document.documentElement.clientHeight;
    // right of the cursor, or left if not enough space
    let left = x + offset;
    if (left + w > vw - margin) left = x - offset - w;
    left = Math.max(margin, left);
    // vertically centered on the cursor, kept inside the viewport
    let top = y - h / 2;
    top = Math.min(Math.max(margin, top), vh - margin - h);
    tooltip.style.left = left + "px";
    tooltip.style.top = top + "px";
  }

  return {
    opts: (u, o) => {
      if (typeof o.tzDate === "function") tzDate = o.tzDate;
    },
    hooks: {
      init: [
        (u) => {
          injectStyle();
          tooltip = document.createElement("div");
          tooltip.className = "u-tooltip-shared";
          document.body.appendChild(tooltip);
          u.over.addEventListener("mouseenter", () => {
            hovered = true;
          });
          u.over.addEventListener("mouseleave", () => {
            hovered = false;
            hide();
          });
        },
      ],
      setCursor: [
        (u) => {
          const idx = u.cursor.idx;
          // cursor moved by a synchronized chart: display only if synced = TRUE
          const show = hovered || opts.synced === true;
          if (!show || idx == null || u.cursor.left < 0 || (hovered && u.cursor.top < 0)) {
            hide();
            return;
          }
          const n = render(u, idx);
          if (n === 0 && !opts.showEmpty) {
            hide();
            return;
          }
          tooltip.style.display = "block";
          position(u);
        },
      ],
      destroy: [
        () => {
          if (tooltip && tooltip.parentNode) tooltip.parentNode.removeChild(tooltip);
        },
      ],
    },
  };
};

export { sharedTooltipPlugin };
