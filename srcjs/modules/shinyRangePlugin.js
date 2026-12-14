// Send the range of the x-axis to Shiny: input$<outputId>_range

const DELAY = 150;

const shinyRangePlugin = (inputId) => {
  let timer = null;
  let last = null;

  const send = (u) => {
    const { min, max } = u.scales.x;
    if (min == null || max == null) return;
    const xType = u._xType || { type: "numeric" };
    const value = { min: min, max: max, type: xType.type, tz: xType.tz };
    const key = min + "|" + max + "|" + xType.type + "|" + xType.tz;
    if (key === last) return;
    last = key;
    Shiny.setInputValue(inputId + ":uPlot.range", value);
  };

  return {
    hooks: {
      setScale: [
        (u, scaleKey) => {
          if (scaleKey !== "x") return;
          clearTimeout(timer);
          timer = setTimeout(() => send(u), DELAY);
        },
      ],
      destroy: [
        () => {
          clearTimeout(timer);
        },
      ],
    },
  };
};

export { shinyRangePlugin };
