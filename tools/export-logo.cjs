const path = require("node:path");
const fs = require("node:fs");
const { PNG } = require(process.env.PPS5_PNGJS || "pngjs");
const { GIFEncoder, applyPalette, quantize } = require(process.env.PPS5_GIFENC || "gifenc");

const project = path.resolve(__dirname, "..");
const directory = path.join(project, "boot", "frames");
const names = fs.readdirSync(directory).filter((name) => /^logo-\d\d\.png$/.test(name)).sort();
if (names.length !== 24) throw new Error("São esperados 24 quadros PNG.");
const animation = GIFEncoder();
const terminal = ["-- Generated from the PPS5 boot PNGs by tools/export-logo.cjs.", "return {"];
for (let index = 0; index < names.length; index++) {
  const frame = PNG.sync.read(fs.readFileSync(path.join(directory, names[index])));
  const palette = quantize(frame.data, 80);
  animation.writeFrame(applyPalette(frame.data, palette), frame.width, frame.height, {
    palette, repeat: -1, delay: index === names.length - 1 ? 570 : 64
  });
  terminal.push("    {");
  for (let row = 0; row < 10; row++) {
    let line = "";
    for (let column = 0; column < 30; column++) {
      const x = 124 + 8 * column;
      const y = 31 + 16 * row;
      let r = 0, g = 0, b = 0;
      for (const dy of [0,4,8]) for (const dx of [0,3,6]) {
        const offset = 4 * ((y + dy) * frame.width + x + dx);
        r += frame.data[offset]; g += frame.data[offset+1]; b += frame.data[offset+2];
      }
      line += Math.max(r, g, b) < 570 ? "." : r > b ? "r" : b-r > 720 ? "b" : "v";
    }
    terminal.push('        "' + line + '",');
  }
  terminal.push("    },");
}
terminal.push("}", "");
fs.writeFileSync(path.join(directory, "text.lua"), terminal.join("\n"));
animation.finish();
const gif = Buffer.from(animation.bytes());
if (process.argv[2]) fs.writeFileSync(path.resolve(process.argv[2]), gif);
if (process.argv[3]) {
  const page = path.resolve(process.argv[3]);
  const source = fs.readFileSync(page, "utf8");
  const replacement = 'data-animation="data:image/gif;base64,' + gif.toString("base64") + '"';
  const pattern = /data-animation="(?:__PPS5_INTRO__|data:image\/gif;base64,[^"]*)"/;
  if (!pattern.test(source)) throw new Error("Não encontrei o destino da animação no HTML.");
  fs.writeFileSync(page, source.replace(pattern, replacement));
}

