// Range selector: a slider below the plotting area to zoom on the x-axis

const STYLE_ID = "u-range-selector-style";

const CSS = `
.u-range-selector {
  position: relative;
  box-sizing: border-box;
  width: 100%;
}
.u-range-icon {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  display: flex;
  color: #424242;
}
.u-range-track {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  box-sizing: border-box;
  border-radius: 999px;
  background: var(--u-range-background);
  cursor: pointer;
  touch-action: none;
}
.u-range-selection {
  position: absolute;
  top: 0;
  bottom: 0;
  border-radius: 999px;
  background: var(--u-range-color);
  cursor: grab;
  touch-action: none;
}
.u-range-selection.u-range-dragging {
  cursor: grabbing;
}
.u-range-handle {
  position: absolute;
  top: 50%;
  transform: translate(-50%, -50%);
  width: 14px;
  border-radius: 6px;
  background: var(--u-range-handle);
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: ew-resize;
  touch-action: none;
}
`;

const ICON = `<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round">
<circle cx="10" cy="10" r="6.5"/><line x1="15" y1="15" x2="21" y2="21"/></svg>`;

const GRIP = `<svg width="6" height="10" viewBox="0 0 6 10"><g fill="#FFF">
<circle cx="1" cy="1" r="1"/><circle cx="5" cy="1" r="1"/>
<circle cx="1" cy="5" r="1"/><circle cx="5" cy="5" r="1"/>
<circle cx="1" cy="9" r="1"/><circle cx="5" cy="9" r="1"/></g></svg>`;

const withDefault = (v, d) => (v === undefined || v === null ? d : v);
const clamp = (v, min, max) => Math.min(Math.max(v, min), max);

const injectStyle = () => {
  if (document.getElementById(STYLE_ID)) return;
  const style = document.createElement("style");
  style.id = STYLE_ID;
  style.textContent = CSS;
  document.head.appendChild(style);
};

const rangeSelectorPlugin = (opts = {}) => {
  const height = withDefault(opts.height, 16);
  const padding = 8; // vertical space around the track (handles are taller)
  const minWidth = 6; // minimal width of the selection in pixels

  let u, container, track, selection, handleLeft, handleRight, icon;
  let fullMin = null;
  let fullMax = null;
  let trackWidth = 0;

  const valToPx = (v) => ((v - fullMin) / (fullMax - fullMin)) * trackWidth;
  const pxToVal = (px) => fullMin + (px / trackWidth) * (fullMax - fullMin);

  function computeFullRange() {
    const xs = u.data && u.data[0];
    fullMin = fullMax = null;
    if (!xs || xs.length === 0) return;
    let min = Infinity;
    let max = -Infinity;
    for (const v of xs) {
      if (v != null && isFinite(v)) {
        if (v < min) min = v;
        if (v > max) max = v;
      }
    }
    if (!isFinite(min)) return;
    fullMin = min;
    fullMax = max > min ? max : min + 1;
  }

  // current selection in pixels
  function currentPx() {
    let l = valToPx(u.scales.x.min);
    let r = valToPx(u.scales.x.max);
    l = clamp(l, 0, trackWidth);
    r = clamp(r, 0, trackWidth);
    return [l, r];
  }

  function update() {
    const ok =
      fullMin !== null &&
      trackWidth > 0 &&
      u.scales.x.min != null &&
      u.scales.x.max != null;
    container.style.visibility = ok ? "visible" : "hidden";
    if (!ok) return;
    const [l, r] = currentPx();
    selection.style.left = l + "px";
    selection.style.width = Math.max(r - l, 0) + "px";
    handleLeft.style.left = l + "px";
    handleRight.style.left = r + "px";
  }

  function layout() {
    const left = parseFloat(u.over.style.left) || 0;
    trackWidth = parseFloat(u.over.style.width) || 0;
    track.style.left = left + "px";
    track.style.width = trackWidth + "px";
    if (icon) icon.style.left = Math.max(left - 28, 0) + "px";
    update();
  }

  function setRange(min, max) {
    u.setScale("x", { min: min, max: max });
  }

  function startDrag(e, mode) {
    if (fullMin === null || trackWidth <= 0) return;
    e.preventDefault();
    e.stopPropagation();
    const target = e.currentTarget;
    target.setPointerCapture(e.pointerId);
    const x0 = e.clientX;
    const [l0, r0] = currentPx();
    let raf = null;
    let pending = null;
    if (mode === "pan") selection.classList.add("u-range-dragging");

    function onMove(ev) {
      const dx = ev.clientX - x0;
      let l = l0;
      let r = r0;
      if (mode === "left") {
        l = clamp(l0 + dx, 0, r0 - minWidth);
      } else if (mode === "right") {
        r = clamp(r0 + dx, l0 + minWidth, trackWidth);
      } else {
        const w = r0 - l0;
        l = clamp(l0 + dx, 0, trackWidth - w);
        r = l + w;
      }
      pending = [pxToVal(l), pxToVal(r)];
      if (raf === null) {
        raf = requestAnimationFrame(() => {
          raf = null;
          setRange(pending[0], pending[1]);
        });
      }
    }

    function onUp(ev) {
      if (target.hasPointerCapture(ev.pointerId)) {
        target.releasePointerCapture(ev.pointerId);
      }
      target.removeEventListener("pointermove", onMove);
      target.removeEventListener("pointerup", onUp);
      target.removeEventListener("pointercancel", onUp);
      selection.classList.remove("u-range-dragging");
    }

    target.addEventListener("pointermove", onMove);
    target.addEventListener("pointerup", onUp);
    target.addEventListener("pointercancel", onUp);
  }

  function makeHandle(side) {
    const h = document.createElement("div");
    h.className = "u-range-handle u-range-handle-" + side;
    h.style.height = height + padding + "px";
    h.innerHTML = GRIP;
    h.addEventListener("pointerdown", (e) => startDrag(e, side));
    return h;
  }

  function init(self) {
    u = self;
    injectStyle();

    container = document.createElement("div");
    container.className = "u-range-selector";
    container.style.height = height + padding * 2 + "px";
    container.style.setProperty("--u-range-color", withDefault(opts.color, "#4DA3FF"));
    container.style.setProperty("--u-range-handle", withDefault(opts.handleColor, "#2F6FB3"));
    container.style.setProperty("--u-range-background", withDefault(opts.background, "#EFEFEF"));

    if (opts.showIcon !== false) {
      icon = document.createElement("div");
      icon.className = "u-range-icon";
      icon.innerHTML = ICON;
      container.appendChild(icon);
    }

    track = document.createElement("div");
    track.className = "u-range-track";
    track.style.height = height + "px";

    selection = document.createElement("div");
    selection.className = "u-range-selection";
    selection.addEventListener("pointerdown", (e) => startDrag(e, "pan"));

    handleLeft = makeHandle("left");
    handleRight = makeHandle("right");

    track.appendChild(selection);
    track.appendChild(handleLeft);
    track.appendChild(handleRight);
    container.appendChild(track);

    // click on the track: center the selection on this position
    track.addEventListener("pointerdown", (e) => {
      if (e.target !== track || fullMin === null) return;
      const rect = track.getBoundingClientRect();
      const [l0, r0] = currentPx();
      const w = r0 - l0;
      const l = clamp(e.clientX - rect.left - w / 2, 0, trackWidth - w);
      setRange(pxToVal(l), pxToVal(l + w));
    });
    // double-click: reset to the full range
    track.addEventListener("dblclick", () => {
      if (fullMin !== null) setRange(fullMin, fullMax);
    });

    const wrap = u.root.querySelector(".u-wrap");
    wrap.parentNode.insertBefore(container, wrap.nextSibling);
  }

  return {
    hooks: {
      init: [init],
      ready: [
        (self) => {
          computeFullRange();
          layout();
          if (fullMin !== null && (opts.start != null || opts.end != null)) {
            setRange(withDefault(opts.start, fullMin), withDefault(opts.end, fullMax));
          }
        },
      ],
      setSize: [layout],
      setScale: [
        (self, key) => {
          if (key === "x") update();
        },
      ],
      setData: [
        (self) => {
          computeFullRange();
          update();
        },
      ],
    },
  };
};

export { rangeSelectorPlugin };
