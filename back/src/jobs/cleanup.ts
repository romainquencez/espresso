import { Pool } from "pg";
import { readdir, unlink } from "node:fs/promises";
import path from "node:path";

const THUMBNAILS_DIR = path.resolve("/opt/app/thumbnails");

async function main(): Promise<void> {
  const pool = new Pool({
    host: String(process.env.POSTGRES_HOST),
    port: Number(process.env.POSTGRES_PORT),
    database: String(process.env.POSTGRES_DB),
    user: String(process.env.POSTGRES_USER),
    password: String(process.env.POSTGRES_PASSWORD),
  });

  try {
    // Fichiers sur le disque
    let files: string[];
    try {
      files = (await readdir(THUMBNAILS_DIR)).filter((f) => f.endsWith(".avif"));
    } catch {
      console.log("Aucun dossier thumbnails trouvé.");
      return;
    }

    if (files.length === 0) {
      console.log("Aucun fichier thumbnail.");
      return;
    }

    // Images référencées en BDD
    const { rows } = await pool.query<{ image: string }>(
      "SELECT image FROM item WHERE image IS NOT NULL",
    );
    const referenced = new Set(rows.map((r) => r.image));

    // Suppression des orphelins
    let deleted = 0;
    for (const file of files) {
      if (!referenced.has(file)) {
        await unlink(path.join(THUMBNAILS_DIR, file));
        deleted++;
      }
    }

    console.log(
      `Nettoyage terminé : ${deleted} fichier(s) orphelin(s) supprimé(s) sur ${files.length} total.`,
    );
  } finally {
    await pool.end();
  }
}

main().catch((err) => {
  console.error("Erreur fatale:", err);
  process.exit(1);
});
