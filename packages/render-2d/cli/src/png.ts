// The credits of a program inside a PNG file.

// The signature and the IHDR chunk, which has to stand first: 8 + 25 bytes.
const AFTER_IHDR = 33;

// An uncompressed iTXt chunk, the PNG text chunk that holds UTF-8.
function textChunk(keyword: string, text: string): Buffer {
  // keyword, its end, no compression (flag and method), no language tag, no translated keyword
  const body = Buffer.from(`iTXt${keyword}\0\0\0\0\0${text}`, "utf8");
  const length = Buffer.alloc(4);
  length.writeUInt32BE(body.length - 4);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(Bun.hash.crc32(body));
  return Buffer.concat([length, body, crc]);
}

// `png` with `credits` in a text chunk of the keyword `Credits`; the file
// unchanged where there are none.
export function withCredits(png: Uint8Array, credits: string | null): Uint8Array {
  if (credits === null) return png;
  return Buffer.concat([
    png.subarray(0, AFTER_IHDR), textChunk("Credits", credits), png.subarray(AFTER_IHDR),
  ]);
}
