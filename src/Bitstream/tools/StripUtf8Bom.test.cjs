const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { test } = require("node:test");
const { stripTree } = require("./StripUtf8Bom.cjs");

function fixture(run) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), "bitstream-bom-"));
  try { run(root); }
  finally { fs.rmSync(root, { recursive: true, force: true }); }
}

const bom = Buffer.from([0xef, 0xbb, 0xbf]);

test("removes the leading BOM recursively without changing directives, UTF-8, or CRLF", () => fixture(root => {
  fs.mkdirSync(path.join(root, "packages"));
  const body = Buffer.from('--!strict\r\n--!native\r\n--!optimize 2\r\n-- français\r\n');
  for (const name of ["index.luau", "packages/Helper.lua", "Reader.d.ts"]) {
    fs.writeFileSync(path.join(root, name), Buffer.concat([bom, body]));
  }
  assert.equal(stripTree(root), 3);
  for (const name of ["index.luau", "packages/Helper.lua", "Reader.d.ts"]) {
    assert.deepEqual(fs.readFileSync(path.join(root, name)), body);
  }
  assert.equal(stripTree(root), 0);
}));

test("preserves clean files, internal U+FEFF, and unsupported file types", () => fixture(root => {
  const files = {
    "clean.luau": Buffer.from('--!strict\nreturn "\uFEFF"\n'),
    "empty.lua": Buffer.alloc(0),
    "short.ts": Buffer.from([0xef, 0xbb]),
    "asset.bin": Buffer.concat([bom, Buffer.from([0, 1, 2])]),
  };
  for (const [name, bytes] of Object.entries(files)) fs.writeFileSync(path.join(root, name), bytes);
  assert.equal(stripTree(root), 0);
  for (const [name, bytes] of Object.entries(files)) assert.deepEqual(fs.readFileSync(path.join(root, name)), bytes);
}));

test("handles a BOM-only file and an absent output directory", () => fixture(root => {
  fs.writeFileSync(path.join(root, "only.luau"), bom);
  assert.equal(stripTree(root), 1);
  assert.equal(fs.readFileSync(path.join(root, "only.luau")).length, 0);
  assert.equal(stripTree(path.join(root, "missing-out")), 0);
}));
