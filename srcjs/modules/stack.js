import uPlot from "uplot";

function stack(data, omit) {
  let data2 = [];
  let bands = [];
  let d0Len = data[0].length;
  let accum = Array(d0Len);

  for (let i = 0; i < d0Len; i++) accum[i] = 0;

  for (let i = 1; i < data.length; i++)
    data2.push(omit(i) ? data[i] : data[i].map((v, i) => (accum[i] += +v)));

  for (let i = 1; i < data.length; i++)
    !omit(i) &&
      bands.push({
        series: [data.findIndex((s, j) => j > i && !omit(j)), i]
      });

  bands = bands.filter(b => b.series[1] > -1);

  return {
    data: [data[0]].concat(data2),
    bands
  };
}

function getOpts(series) {
  return {
    scales: {
      x: {
        time: true
      }
    },
    series
  };
}

function getStackedOpts(series, data, interp) {
  let opts = getOpts(series);

  const interpolate = (d) => (interp ? interp(d) : d);

  let stacked = stack(
    interpolate(data),
    // series hidden at first display are not stacked
    i => !!opts.series[i] && opts.series[i].show === false
  );
  opts.bands = stacked.bands;

  opts.cursor = opts.cursor || {};
  opts.cursor.dataIdx = (u, seriesIdx, closestIdx, xValue) => {
    // no data yet for a series that has just been added
    if (!data[seriesIdx]) return null;
    return data[seriesIdx][closestIdx] === null ? null : closestIdx;
  };

  // use raw unstacked data for values and points
  const useRawData = (s) => {
    s.value = (u, v, si, i) => data[si][i];

    s.points = s.points || {};

    // scan raw unstacked data to return only real points
    s.points.filter = (u, seriesIdx, show, gaps) => {
      if (show) {
        let pts = [];
        data[seriesIdx].forEach((v, i) => {
          v !== null && pts.push(i);
        });
        return pts;
      }
    };
  };
  // x series (index 0) keeps its own format
  opts.series.forEach((s, i) => {
    if (i > 0) useRawData(s);
  });

  // always include 0: areas are stacked from 0
  opts.scales.y = {
    range: (u, min, max) => {
      let minMax = uPlot.rangeNum(Math.min(min, 0), Math.max(max, 0), 0.1, true);
      return [minMax[0], minMax[1]];
    }
  };

  opts.hooks = {
    init: [
      (u) => {
        const setData = u.setData;
        const addSeries = u.addSeries;

        const restack = (resetScales) => {
          let stacked = stack(interpolate(data), i => !u.series[i] || !u.series[i].show);
          u.delBand(null);
          stacked.bands.forEach(b => u.addBand(b));
          setData(stacked.data, resetScales);
        };

        // new data (e.g. sent with a proxy) are raw data: stack them
        u.setData = (newData, resetScales) => {
          if (!newData || newData.length < 1) {
            setData(newData, resetScales);
            return;
          }
          data = newData;
          restack(resetScales);
        };

        u.addSeries = (s, i) => {
          s = s || {};
          if (i !== 0) useRawData(s);
          addSeries(s, i);
        };

        u._restack = restack;
      }
    ],
    // restack on toggle
    setSeries: [
      (u) => {
        u._restack();
      }
    ]
  };

  return { opts, data: stacked.data };
}

export function stackedChart(options, _data, interp, el) {
  let { opts, data } = getStackedOpts(options.series, _data, interp);
  const userHooks = options.hooks || {};
  const hooks = Object.assign({}, userHooks);
  Object.keys(opts.hooks).forEach((key) => {
    hooks[key] = [].concat(userHooks[key] || [], opts.hooks[key]);
  });
  const finalOpts = Object.assign({}, options, {
    series: opts.series,
    bands: opts.bands,
    scales: Object.assign({}, opts.scales, options.scales || {}),
    cursor: Object.assign({}, options.cursor || {}, { dataIdx: opts.cursor.dataIdx }),
    hooks: hooks,
  });
  return new uPlot(finalOpts, data, el);
}
