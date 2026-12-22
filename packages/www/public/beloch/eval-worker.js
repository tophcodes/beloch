// Playground eval worker. Loads the committed jsoo bundle (a plain top-level
// script, not ESM/CJS — see packages/www/scripts/build-eval.sh) and evaluates one Beloch source string per message, replying
// with the raw JSON result string from belochFoldString. Three message shapes go
// out: `{ loaded, total }` while the runtime is still transferring, `{ ready: true }`
// once it is loaded, then `{ raw }` per evaluated message. Caller
// (Playground.astro) owns the timeouts and keeps them apart on that signal: the
// runtime download is a network cost, the evaluation that follows runs locally.
// If the evaluator hangs (e.g. a runaway program), the caller
// terminates this worker and spins up a fresh one, which loads the bundle again.
//
// The bundle is a classic script and has to enter this worker's global scope as
// such: it defines self.belochFoldString. The site's package.json
// "type":"module" does not affect it.

const FALLBACK_PARTS = [{ url: "/beloch/beloch-eval.js" }];

// Fetching the file by hand, rather than handing its URL to
// importScripts directly, is what makes the transfer measurable: the reader
// counts the bytes as they arrive, and the finished text enters the global
// scope through a blob URL, which importScripts loads with exactly the same
// classic-script semantics and without a second request. The denominator comes
// from runtime-manifest.json, which build-eval.sh writes from the file it just
// produced, so it cannot drift from what is served. Without the manifest the
// runtime still loads; only the progress does not.
async function loadRuntime() {
  let parts = null;
  try {
    const res = await fetch("/beloch/runtime-manifest.json");
    if (res.ok) parts = (await res.json()).parts;
  } catch (e) {
    /* no manifest: fall through to the unmeasured path */
  }
  if (!parts) {
    for (const part of FALLBACK_PARTS) importScripts(part.url);
    return;
  }

  const total = parts.reduce((n, p) => n + p.bytes, 0);
  let loaded = 0;
  // Reported once per percent. A transfer arrives in many
  // chunks, and the status line reads the same at 41.3 % as at 41.4 %.
  let reported = -1;
  const report = () => {
    const pct = Math.floor((loaded / total) * 100);
    if (pct === reported) return;
    reported = pct;
    self.postMessage({ loaded, total });
  };

  for (const part of parts) {
    const res = await fetch(part.url);
    if (!res.ok) throw new Error(`${part.url}: HTTP ${res.status}`);
    const chunks = [];
    const reader = res.body.getReader();
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      chunks.push(value);
      loaded += value.byteLength;
      report();
    }
    const url = URL.createObjectURL(new Blob(chunks, { type: "text/javascript" }));
    try {
      importScripts(url);
    } finally {
      URL.revokeObjectURL(url);
    }
  }
}

// Kick off the transfer at worker-creation time so that it overlaps with the
// user reading the page; the first eval awaits it regardless.
const runtimeReady = loadRuntime();

// Tell the caller the runtime is up, so it can stop timing the download and
// start timing the evaluation. A failed transfer sends nothing; the
// caller's load limit covers that, and the first eval reports the error.
runtimeReady.then(() => self.postMessage({ ready: true }));

self.onmessage = async (e) => {
  try {
    await runtimeReady;
    self.postMessage({ raw: self.belochFoldString(e.data) });
  } catch (err) {
    self.postMessage({ raw: JSON.stringify({ ok: false, kind: "error", message: String(err) }) });
  }
};
