# Resources

Diese App lädt Produkt- und Perlendaten aus dem App-Sandbox-Verzeichnis (importierbar in den Einstellungen) oder aus dem App-Bundle.

Für eine Bundle-Integration kopiere folgende Dateien hierher:

- `produkte.json` (aus `scripts/produkte.json`)
- `perlen.ts` (aus `data/perlen.ts`)
- Bilder unter `images/` (z. B. `images/produkte`, `images/perlen`, `images/Galerie`, ...)

Die App sucht Bilder in `images/**` innerhalb des App-Bundles oder im App-Support-Verzeichnis.
