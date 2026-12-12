import { ungzip } from "pako";

// Retrieve the uPlot instance attached to an htmlwidget output
export function getWidget(id) {
  const el = document.getElementById(id);
  if (!el) return undefined;
  const instance = HTMLWidgets.getInstance(el);
  if (!instance || typeof instance.getWidget !== "function") return undefined;
  return instance.getWidget();
}

// ---- Data decoding ----

function base64ToBytes(str) {
  if (typeof Uint8Array.fromBase64 === "function") {
    return Uint8Array.fromBase64(str);
  }
  const bin = atob(str);
  const n = bin.length;
  const bytes = new Uint8Array(n);
  for (let i = 0; i < n; i++) bytes[i] = bin.charCodeAt(i);
  return bytes;
}

// NaN (R's NA) to null: uPlot uses null for gaps
function naToNull(arr) {
  const out = new Array(arr.length);
  for (let i = 0; i < arr.length; i++) {
    const v = arr[i];
    out[i] = v !== v ? null : v;
  }
  return out;
}

const INT_TYPES = {
  i8: [Int8Array, -128],
  i16: [Int16Array, -32768],
  i32: [Int32Array, -2147483648],
};

function decodeColumn(col) {
  const bytes = base64ToBytes(col.data);
  const n = col.n;
  if (col.type === "seq") {
    const p = new Float64Array(bytes.buffer, bytes.byteOffset, 2);
    const start = p[0];
    const step = p[1];
    const out = new Float64Array(n);
    for (let i = 0; i < n; i++) out[i] = start + i * step;
    return out;
  }
  if (INT_TYPES[col.type]) {
    const [Ctor, naValue] = INT_TYPES[col.type];
    const ints = new Ctor(bytes.buffer, bytes.byteOffset, n);
    const scale = col.scale || 1;
    const out = col.na ? new Array(n) : new Float64Array(n);
    for (let i = 0; i < n; i++) {
      const v = ints[i];
      out[i] = col.na && v === naValue ? null : scale === 1 ? v : v / scale;
    }
    return out;
  }
  const arr = new Float64Array(bytes.buffer, bytes.byteOffset, n);
  return col.na ? naToNull(arr) : arr;
}

// Decode data sent by R (JSON, binary or gzipped JSON)
export function decodeData(data, gzipped = false) {
  if (data === null || data === undefined) return data;
  if (gzipped && typeof data === "string") {
    const bytes = base64ToBytes(data);
    return JSON.parse(new TextDecoder().decode(ungzip(bytes)));
  }
  if (data.binary === true && Array.isArray(data.columns)) {
    return data.columns.map(decodeColumn);
  }
  return data;
}
