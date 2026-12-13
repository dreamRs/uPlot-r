// Synchronize the x scale (zoom) of charts in the same group:
// mouse selection, range selector, wheel zoom, uSetScale() or uSetData()

const groups = {};

const readyMembers = (group, u) =>
  [...groups[group]].filter((other) => other !== u && other._syncReady);

const syncZoomPlugin = (group) => {
  return {
    hooks: {
      init: [
        (u) => {
          if (!groups[group]) groups[group] = new Set();
          groups[group].add(u);
        },
      ],
      ready: [
        (u) => {
          // a chart joining a group already displayed (e.g. re-rendered in Shiny)
          // adopts the current zoom of the group
          const others = readyMembers(group, u);
          u._syncReady = true;
          if (others.length > 0) {
            const { min, max } = others[0].scales.x;
            if (min != null && max != null) u.setScale("x", { min: min, max: max });
          }
        },
      ],
      setScale: [
        (u, scaleKey) => {
          // ignore initial scaling, before the chart is ready
          if (scaleKey !== "x" || !u._syncReady) return;
          const { min, max } = u.scales.x;
          if (min == null || max == null) return;
          readyMembers(group, u).forEach((other) => {
            const s = other.scales.x;
            // same range: nothing to do (also avoid infinite loops)
            if (s.min === min && s.max === max) return;
            other.setScale("x", { min: min, max: max });
          });
        },
      ],
      destroy: [
        (u) => {
          if (groups[group]) groups[group].delete(u);
        },
      ],
    },
  };
};

// When the cursor y position is not synchronized: hide the horizontal
// cursor line on charts moved by another chart of the group
const syncCursorPlugin = () => {
  let hovered = false;
  return {
    hooks: {
      init: [
        (u) => {
          u.over.addEventListener("mouseenter", () => {
            hovered = true;
          });
          u.over.addEventListener("mouseleave", () => {
            hovered = false;
          });
        },
      ],
      setCursor: [
        (u) => {
          const line = u.root.querySelector(".u-cursor-y");
          if (line) line.style.visibility = hovered ? "" : "hidden";
        },
      ],
    },
  };
};

export { syncZoomPlugin, syncCursorPlugin };
