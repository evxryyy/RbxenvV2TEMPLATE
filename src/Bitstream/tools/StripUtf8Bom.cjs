const fs = require("node:fs");
const path = require("node:path");

const packageRoot = path.resolve(__dirname, "..");
const extensions = new Set([".lua", ".luau", ".ts"]);

// Remove only the UTF-8 signature. Preserve all other bytes and line endings.
function stripTree(directory) {
  if (!fs.existsSync(directory)) return 0;
  let count = 0;
  for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
    const filename = path.join(directory, entry.name);
    if (entry.isDirectory()) {
      count += stripTree(filename);
    } else if (entry.isFile() && extensions.has(path.extname(entry.name))) {
      const bytes = fs.readFileSync(filename);
      if (bytes.length >= 3 && bytes[0] === 0xef && bytes[1] === 0xbb && bytes[2] === 0xbf) {
        fs.writeFileSync(filename, bytes.subarray(3));
        count++;
        console.log(`Removed UTF-8 BOM: ${filename}`);
      }
    }
  }
  return count;
}

if (require.main === module) {
  // Paths are anchored to the package, regardless of the caller's directory.
  const directories = process.argv.slice(2);
  for (const directory of directories.length ? directories : ["src", "out"]) {
    stripTree(path.resolve(packageRoot, directory));
  }
}

module.exports = { stripTree };
