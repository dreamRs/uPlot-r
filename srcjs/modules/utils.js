// Retrieve the uPlot instance attached to an htmlwidget output
export function getWidget(id) {
  const el = document.getElementById(id);
  if (!el) return undefined;
  const instance = HTMLWidgets.getInstance(el);
  if (!instance || typeof instance.getWidget !== "function") return undefined;
  return instance.getWidget();
}
