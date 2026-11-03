import sharp from "sharp";
import { randomUUID } from "node:crypto";
import { mkdir } from "node:fs/promises";
import path from "node:path";

const THUMBNAILS_DIR = path.resolve("/opt/app/thumbnails");
const WIDTH = 1284;
// Limite la consommation mémoire de libvips (OOM sur le VPS)
const MAX_INPUT_PIXELS = 40_000_000;

sharp.concurrency(1);
sharp.cache(false);

export async function ensureThumbnailsDir(): Promise<void> {
  await mkdir(THUMBNAILS_DIR, { recursive: true });
}

export async function downloadAndProcessImage(
  url: string,
): Promise<string | null> {
  try {
    const response = await fetch(url, { signal: AbortSignal.timeout(10_000) });
    if (!response.ok) return null;

    const contentType = response.headers.get("content-type") ?? "";
    if (!contentType.startsWith("image/")) return null;

    const buffer = Buffer.from(await response.arrayBuffer());

    const filename = `${randomUUID()}.avif`;
    const outputPath = path.join(THUMBNAILS_DIR, filename);

    await sharp(buffer, { limitInputPixels: MAX_INPUT_PIXELS })
      .resize({ width: WIDTH, withoutEnlargement: true })
      .avif({ effort: 2 })
      .toFile(outputPath);

    return filename;
  } catch (err) {
    console.error(`Erreur lors du traitement de l'image ${url}:`, err);
    return null;
  }
}
