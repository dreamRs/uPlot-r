// Hooks to draw lines and rectangles on the plotting area

const withDefault = (v, d) => (v === undefined || v === null ? d : v);
const toArray = (v) => (Array.isArray(v) ? v : [v]);

// Restrict drawing to the plotting area (no overflow over axes)
const clipToPlot = (u) => {
  const { left, top, width, height } = u.bbox;
  u.ctx.beginPath();
  u.ctx.rect(left, top, width, height);
  u.ctx.clip();
};

const strokeLines = (u, opts, makeSegment) => {
  const values = toArray(withDefault(opts.value, 0));
  u.ctx.save();
  clipToPlot(u);
  u.ctx.strokeStyle = withDefault(opts.color, "#000");
  u.ctx.lineWidth = withDefault(opts.width, 1) * devicePixelRatio;
  u.ctx.setLineDash(
    toArray(withDefault(opts.dash, [])).map((d) => d * devicePixelRatio),
  );
  u.ctx.beginPath();
  values.forEach((v) => {
    const [x0, y0, x1, y1] = makeSegment(v);
    u.ctx.moveTo(x0, y0);
    u.ctx.lineTo(x1, y1);
  });
  u.ctx.stroke();
  u.ctx.restore();
};

const fillRects = (u, opts, makeRect) => {
  const mins = toArray(withDefault(opts.min, 0));
  const maxs = toArray(withDefault(opts.max, 0));
  u.ctx.save();
  clipToPlot(u);
  u.ctx.fillStyle = withDefault(opts.fill, "#848484");
  u.ctx.globalAlpha = withDefault(opts.alpha, 0.1);
  mins.forEach((min, i) => {
    const max = maxs[i % maxs.length];
    const [x, y, w, h] = makeRect(min, max);
    u.ctx.fillRect(x, y, w, h);
  });
  u.ctx.restore();
};

const drawHLine = (opts = {}) => {
  const scale = opts.scale || "y";
  return (u) => {
    const { left, width } = u.bbox;
    strokeLines(u, { ...opts, value: opts.yintercept }, (v) => {
      const y = u.valToPos(v, scale, true);
      return [left, y, left + width, y];
    });
  };
};

const drawVLine = (opts = {}) => {
  const scale = opts.scale || "x";
  return (u) => {
    const { top, height } = u.bbox;
    strokeLines(u, { ...opts, value: opts.xintercept }, (v) => {
      const x = u.valToPos(v, scale, true);
      return [x, top, x, top + height];
    });
  };
};

const drawVRect = (opts = {}) => {
  const scale = opts.scale || "x";
  return (u) => {
    const { top, height } = u.bbox;
    fillRects(u, { ...opts, min: opts.xmin, max: opts.xmax }, (min, max) => {
      const xl = u.valToPos(min, scale, true);
      const xr = u.valToPos(max, scale, true);
      return [xl, top, xr - xl, height];
    });
  };
};

const drawHRect = (opts = {}) => {
  const scale = opts.scale || "y";
  return (u) => {
    const { left, width } = u.bbox;
    fillRects(u, { ...opts, min: opts.ymin, max: opts.ymax }, (min, max) => {
      const yb = u.valToPos(min, scale, true);
      const yt = u.valToPos(max, scale, true);
      return [left, yt, width, yb - yt];
    });
  };
};

export { drawHLine, drawVLine, drawVRect, drawHRect };
