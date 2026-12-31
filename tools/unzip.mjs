// Opens a zip file with nothing but Node, for machines that have no unzip or python3.
//   node tools/unzip.mjs <archive> <folder>
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { inflateRawSync } from 'node:zlib';
import { dirname, join, normalize } from 'node:path';

const [archive, folder] = process.argv.slice(2);
const d = readFileSync(archive);
let end = d.length - 22;
while (end >= 0 && d.readUInt32LE(end) !== 0x06054b50) end--;
if (end < 0) throw new Error(`${archive} isn't a zip file.`);
let at = d.readUInt32LE(end + 16);
for (let n = d.readUInt16LE(end + 10); n > 0; n--) {
  const method = d.readUInt16LE(at + 10), packed = d.readUInt32LE(at + 20);
  const nameLength = d.readUInt16LE(at + 28), start = d.readUInt32LE(at + 42);
  const name = normalize(d.toString('utf8', at + 46, at + 46 + nameLength));
  at += 46 + nameLength + d.readUInt16LE(at + 30) + d.readUInt16LE(at + 32);
  if (name.endsWith('/') || name.startsWith('..')) continue;
  const from = start + 30 + d.readUInt16LE(start + 26) + d.readUInt16LE(start + 28);
  const body = d.subarray(from, from + packed);
  mkdirSync(dirname(join(folder, name)), { recursive: true });
  writeFileSync(join(folder, name), method === 8 ? inflateRawSync(body) : body);
}
