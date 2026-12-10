const fs = require("node:fs");
const path = require("node:path");
const crypto = require("node:crypto");
const { spawn } = require("node:child_process");
const lock = require("./packages-lock.json");
const alphabet = "ybndrfg8ejkmcpqxot1uwisza345h769";
const destination = path.resolve(process.argv[2] || "cache/packages");

function packageChecksum(bytes) {
  const digest = crypto.createHash("blake2b512").update(bytes).digest();
  let carry = 0;
  let bits = 0;
  let output = "2$";
  for (const byte of digest) {
    carry |= byte << bits;
    bits += 8;
    while (bits >= 5) {
      output += alphabet[carry & 31];
      carry >>>= 5;
      bits -= 5;
    }
  }
  if (bits) output += alphabet[carry & 31];
  return output;
}
function valid(file, entry) {
  return fs.existsSync(file) && fs.statSync(file).size === entry.bytes &&
    packageChecksum(fs.readFileSync(file)) === entry.checksum;
}
function fetch(url, output) {
  return new Promise((resolve, reject) => {
    const executable = process.platform === "win32" ? "curl.exe" : "curl";
    const curl = spawn(executable, ["-fsSL", "--retry", "2", "-o", output, url], {
      windowsHide: true, stdio: "inherit",
    });
    curl.on("error", reject);
    curl.on("exit", (code) => code === 0 ? resolve() : reject(new Error("Falha no download: " + url)));
  });
}
async function main() {
  fs.mkdirSync(destination, { recursive: true });
  const queue = [...lock.packages];
  await Promise.all(Array.from({ length: 8 }, async () => {
    while (queue.length) {
      const entry = queue.shift();
      const file = path.join(destination, entry.name);
      if (valid(file, entry)) continue;
      const partial = file + ".part";
      await fetch(new URL(entry.remote, lock.repository).toString(), partial);
      if (!valid(partial, entry)) throw new Error("Soma inválida: " + entry.name);
      fs.renameSync(partial, file);
    }
  }));
  fs.writeFileSync(path.join(destination, "install-order"), lock.packages.map((entry) => entry.name).join("\n") + "\n");
  console.log(lock.packages.length + " pacotes verificados.");
}
main().catch((error) => { console.error(error.message); process.exitCode = 1; });

