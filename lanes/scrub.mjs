// scrub.mjs <dir>: before the logs of a run go back to the private repository, every value of the secrets named in
// SCRUB (env names, space separated) is replaced by *** in every file of <dir>, and a log over 20 MB keeps its tail.
// Binary results (an APK and its parts) are left as they are. Prints counts only, never a value or a line of a log.
import fs from 'node:fs';
import path from 'node:path';

const dir = process.argv[2];
const MAX = 20 * 1024 * 1024;
const BINARY = /\.(apk|ipa|png|zip|gz)$|\.part-[a-z]+$/;
// a value under 8 characters is no secret worth the damage to a log (an alias, a short word)
const values = (process.env.SCRUB ?? '')
  .split(/\s+/)
  .filter(Boolean)
  .flatMap((name) => {
    const v = process.env[name] ?? '';
    return v.length >= 8 ? [v, ...v.split(/\r?\n/).filter((l) => l.length >= 8)] : [];
  });
let files = 0;
let hits = 0;
let cut = 0;
for (const name of fs.readdirSync(dir, { recursive: true })) {
  const file = path.join(dir, String(name));
  if (!fs.statSync(file).isFile() || BINARY.test(file)) continue;
  files += 1;
  let bytes = fs.readFileSync(file);
  if (bytes.length > MAX) {
    bytes = bytes.subarray(bytes.length - MAX);
    cut += 1;
  }
  let text = bytes.toString('latin1');
  for (const v of values) {
    const needle = Buffer.from(v, 'utf8').toString('latin1');
    const parts = text.split(needle);
    hits += parts.length - 1;
    text = parts.join('***');
  }
  fs.writeFileSync(file, Buffer.from(text, 'latin1'));
}
console.log(`scrub: ${files} files, ${hits} secret values replaced, ${cut} logs cut to their last 20 MB`);
