import uPlot from "uplot";

const wheelZoomPlugin = (opts = {}) => {
  const factor = opts.factor || 0.75;

  let xMin, xMax, yMin, yMax, xRange, yRange;

  function clamp(nRange, nMin, nMax, fRange, fMin, fMax) {
    if (nRange > fRange) {
      nMin = fMin;
      nMax = fMax;
    } else if (nMin < fMin) {
      nMin = fMin;
      nMax = fMin + nRange;
    } else if (nMax > fMax) {
      nMax = fMax;
      nMin = fMax - nRange;
    }
    return [nMin, nMax];
  }

  function extent(arrays) {
    let min = Infinity;
    let max = -Infinity;
    for (const arr of arrays) {
      if (!arr) continue;
      for (const v of arr) {
        if (v != null && isFinite(v)) {
          if (v < min) min = v;
          if (v > max) max = v;
        }
      }
    }
    return [min, max];
  }

  // Full (unzoomed) limits computed from the data, so that they stay
  // correct after the data changes (setData / proxy)
  function setLimits(u) {
    let xArrs = [];
    let yArrs = [];
    if (u.mode == 2) {
      for (let i = 1; i < u.data.length; i++) {
        if (u.data[i]) {
          xArrs.push(u.data[i][0]);
          yArrs.push(u.data[i][1]);
        }
      }
    } else {
      xArrs = [u.data[0]];
      for (let i = 1; i < u.data.length; i++) {
        if (u.series[i] && u.series[i].scale === "y") yArrs.push(u.data[i]);
      }
    }
    let [x0, x1] = extent(xArrs);
    let [y0, y1] = extent(yArrs);
    if (!isFinite(x0) || !isFinite(y0)) {
      [x0, x1] = [u.scales.x.min, u.scales.x.max];
      [y0, y1] = [u.scales.y.min, u.scales.y.max];
    } else {
      if (u.mode == 2) [x0, x1] = uPlot.rangeNum(x0, x1, 0.1, true);
      [y0, y1] = uPlot.rangeNum(y0, y1, 0.1, true);
    }
    xMin = x0;
    xMax = x1;
    yMin = y0;
    yMax = y1;
    xRange = xMax - xMin;
    yRange = yMax - yMin;
  }

  return {
    hooks: {
      setData: [setLimits],
      ready: [
        (u) => {
          setLimits(u);

          const over = u.over;

          // wheel drag pan
          over.addEventListener("mousedown", (e) => {
            if (e.button == 1) {
              e.preventDefault();

              const left0 = e.clientX;
              const scXMin0 = u.scales.x.min;
              const scXMax0 = u.scales.x.max;
              const xUnitsPerPx = u.posToVal(1, "x") - u.posToVal(0, "x");

              function onmove(e) {
                e.preventDefault();
                const dx = xUnitsPerPx * (e.clientX - left0);
                u.setScale("x", {
                  min: scXMin0 - dx,
                  max: scXMax0 - dx,
                });
              }

              function onup() {
                document.removeEventListener("mousemove", onmove);
                document.removeEventListener("mouseup", onup);
              }

              document.addEventListener("mousemove", onmove);
              document.addEventListener("mouseup", onup);
            }
          });

          // wheel scroll zoom
          over.addEventListener(
            "wheel",
            (e) => {
              e.preventDefault();

              // read the size at event time: the chart may have been resized
              const rect = over.getBoundingClientRect();
              const { left, top } = u.cursor;

              const leftPct = left / rect.width;
              const btmPct = 1 - top / rect.height;
              const xVal = u.posToVal(left, "x");
              const yVal = u.posToVal(top, "y");
              const oxRange = u.scales.x.max - u.scales.x.min;
              const oyRange = u.scales.y.max - u.scales.y.min;

              const nxRange = e.deltaY < 0 ? oxRange * factor : oxRange / factor;
              let nxMin = xVal - leftPct * nxRange;
              let nxMax = nxMin + nxRange;
              [nxMin, nxMax] = clamp(nxRange, nxMin, nxMax, xRange, xMin, xMax);

              const nyRange = e.deltaY < 0 ? oyRange * factor : oyRange / factor;
              let nyMin = yVal - btmPct * nyRange;
              let nyMax = nyMin + nyRange;
              [nyMin, nyMax] = clamp(nyRange, nyMin, nyMax, yRange, yMin, yMax);

              u.batch(() => {
                u.setScale("x", { min: nxMin, max: nxMax });
                u.setScale("y", { min: nyMin, max: nyMax });
              });
            },
            { passive: false },
          );
        },
      ],
    },
  };
};

export { wheelZoomPlugin };
