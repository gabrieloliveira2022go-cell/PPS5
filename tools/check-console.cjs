const fs = require("node:fs");
const vm = require("node:vm");
const assert = require("node:assert/strict");
const html = fs.readFileSync(process.argv[2] || "cache/payload/PPS5.html", "utf8");
const elements = new Map();
const events = {};
const state = new Map();
const gfx = new Proxy({}, { get: () => () => ({ addColorStop() {} }) });
function node() {
  const listeners = {};
  const parts = {};
  return { width: 960, height: 460, children: [], attrs: {},
    classList: { toggle() {} }, open: false,
    addEventListener(k, f) { listeners[k] = f; },
    dispatch(k, event = {}) { listeners[k]?.(event); },
    click() { this.dispatch("click"); },
    focus() { document.activeElement = this; },
    append(...children) { this.children.push(...children); },
    replaceChildren(...children) { this.children = children; },
    setAttribute(k, v) { this.attrs[k] = v; },
    removeAttribute(k) { delete this.attrs[k]; },
    querySelector(k) {
      if (k === '[aria-pressed="true"]') return this.children.find((child) => child.attrs["aria-pressed"] === "true");
      return parts[k] ??= node();
    },
    querySelectorAll() { return this.children; },
    getBoundingClientRect() { return { width: 960, height: 460 }; },
    getContext() { return gfx; },
    showModal() { this.open = true; },
    close() { this.open = false; }
  };
}
for (const [, id] of html.matchAll(/id="([^"]+)"/g)) elements.set(id, node());
const at = (id) => elements.get(id);
at("standby").hidden = true;
for (const id of ["quickClose", "quickRestart", "quickLibrary", "quickSound", "quickStandby"]) at("quickDialog").append(at(id));
const nav = ["home", "library", "profiles", "settings"].map((screen) =>
  Object.assign(node(), { dataset: { screen } }));
const document = { getElementById: at, createElement: node, hasFocus: () => true,
  querySelectorAll: (k) => k === "[data-screen]" ? nav : [],
  addEventListener(k, f) { events[k] = f; }
};
let pads = [];
const context = vm.createContext({
  document, window: { addEventListener() {} }, navigator: { getGamepads: () => pads }, devicePixelRatio: 1,
  localStorage: { getItem: (k) => state.get(k), setItem: (k, v) => state.set(k, v) },
  setInterval() {}, requestAnimationFrame() {}, performance,
});
const exec = (source) => vm.runInContext(source, context);
const key = (key) => events.keydown({ key, preventDefault() {} });
exec(html.match(/<script>([\s\S]+)<\/script>/)[1]);
assert.equal(at("title").textContent, "Rota Astral");
at("favorite").click();
nav[1].click();
at("filter").click();
assert.equal(at("tiles").children.filter((button) => !button.hidden).length, 1);
at("filter").click();
at("tiles").children[0].click();
assert.equal(exec("run.state"), "playing");
key("ArrowRight");
const before = exec("run.ship.x");
exec("frame(lastTime + 20)");
assert.ok(exec("run.ship.x") > before);
const timeBeforeSlowFrame = exec("run.time");
exec("frame(lastTime + 50)");
assert.ok(Math.abs(exec("run.time") - timeBeforeSlowFrame - .05) < 1e-6);
exec("run.objects.unshift({ ...run.ship, gem: true, speed: 0, r: 10 }); astral(0, 0, 0)");
assert.equal(state.get("pps5.astral.best"), "10");
key("Home");
assert.equal(at("quickDialog").open, true);
assert.equal(exec("run.state"), "paused");
const pausedTime = exec("run.time");
exec("frame(lastTime + 50)");
assert.equal(exec("run.time"), pausedTime);
key("Escape");
assert.equal(exec("run.state"), "playing");
key("Home");
at("quickStandby").click();
assert.equal(at("shell").inert, true);
exec("finishBootIntro()"); // A timer queued before the player skipped the intro.
assert.equal(at("shell").inert, true);
key("Enter");
assert.equal(at("shell").inert, false);
assert.equal(exec("run.state"), "paused");
nav[2].click();
at("profileName").value = "Marina";
at("profileForm").dispatch("submit", { preventDefault() {} });
assert.equal(at("activeName").textContent, "Marina");
assert.equal(exec("readProfile('astral.best', 0)"), 0);
assert.equal(exec("favorites().length"), 0);
nav[1].click();
at("tiles").children[2].click();
assert.equal(at("gameTitle").textContent, "Farol Prismático");
exec("Object.assign(run.ship, run.beacons[0]); frame(lastTime + 20)");
assert.equal(at("score").textContent, "Pontos 10");
exec("run.deadline = 0; frame(lastTime + 20)");
assert.equal(exec("run.state"), "done");
nav[1].click();
at("tiles").children[1].click();
exec("run.ball = { x: 65, y: 80, vx: 0, vy: -220 }; neon(0.02, 0)");
assert.equal(at("score").textContent, "Pontos 10");
pads = [{ id: "test", mapping: "standard", buttons: Array.from({length: 17}, (_, i) => ({pressed: i === 9})), axes: [0, 0] }];
exec("frame(lastTime + 20)");
assert.equal(at("padStatus").textContent, "Controle conectado");
assert.equal(at("quickDialog").open, true);
console.log("OK · favoritos, perfis separados, pausa, menu rápido, repouso, controle simulado e os três jogos.");

