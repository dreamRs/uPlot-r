import uPlot from "uplot";

const deg360 = 2 * Math.PI;

const drawPoints = (u, seriesIdx, idx0, idx1) => {
  const size = 5 * devicePixelRatio;

  uPlot.orient(
    u,
    seriesIdx,
    (
      series,
      dataX,
      dataY,
      scaleX,
      scaleY,
      valToPosX,
      valToPosY,
      xOff,
      yOff,
      xDim,
      yDim,
      moveTo,
      lineTo,
      rect,
      arc,
    ) => {
      const d = u.data[seriesIdx];
      const p = new Path2D();

      u.ctx.fillStyle = series.stroke();

      for (let i = 0; i < d[0].length; i++) {
        const xVal = d[0][i];
        const yVal = d[1][i];

        if (
          xVal >= scaleX.min &&
          xVal <= scaleX.max &&
          yVal >= scaleY.min &&
          yVal <= scaleY.max
        ) {
          const cx = valToPosX(xVal, scaleX, xDim, xOff);
          const cy = valToPosY(yVal, scaleY, yDim, yOff);
          p.moveTo(cx + size / 2, cy);
          arc(p, cx, cy, size / 2, 0, deg360);
        }
      }

      u.ctx.fill(p);
    },
  );

  return null;
};

export { drawPoints };
