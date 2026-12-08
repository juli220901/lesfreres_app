# Les Frères – iOS-App

**Perlenarmbänder selbst gestalten und bestellen.**
Native iOS-App für mein eigenes Schmucklabel *Les Frères*: Kundinnen und Kunden
stellen im Editor Perle für Perle ihr eigenes Armband zusammen, stöbern im Shop,
bezahlen per Stripe und teilen ihre Designs im Feed.

> **Hinweis:** Der Shop ist nicht mehr aktiv, Bestellungen sind deaktiviert.
> Das Repo dient als Referenzprojekt. Ohne die unten beschriebenen Zugangsdaten
> lässt sich die App bauen, zeigt aber keine Inhalte.

![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS_26-0A84FF)
![Firebase](https://img.shields.io/badge/Firebase-Auth_·_Firestore_·_Storage-FFCA28?logo=firebase&logoColor=black)
![Stripe](https://img.shields.io/badge/Stripe-PaymentSheet-635BFF?logo=stripe&logoColor=white)

<p align="center">
  <img src="docs/images/shop.png" width="200" alt="Shop mit Produktliste">
  <img src="docs/images/editor.png" width="200" alt="Editor: Armband aus Perlen zusammenstellen">
  <img src="docs/images/produkt.png" width="200" alt="Produktdetail mit Größenauswahl">
  <img src="docs/images/warenkorb.png" width="200" alt="Warenkorb mit eigenem Design und Shop-Artikel">
</p>

## Funktionen

- **Armband-Editor:** Perlen aus Kategorien (Buchstaben, Farbig, Shiny, Smileys,
  Zahlen, fertige Gruppen) antippen und an beliebiger Stelle einfügen. Länge und
  Preis werden live berechnet, Verschluss in Silber oder Gold.
- **Shop:** Produkte nach Kategorie und Farbe filtern, Größe wählen, Rabattpreise,
  fertige Armbänder im Editor weiter anpassen
- **Warenkorb und Bezahlung:** Stripe PaymentSheet,
  Gutscheincodes und Shop-Guthaben
- **Konto:** Registrierung mit E-Mail-Bestätigung, Sign in with Apple,
  gespeicherte Designs, Bestellhistorie
- **Feed:** Fotos mit getragenen Armbändern posten, liken, kommentieren und das
  Design direkt im Editor öffnen
- **Katalog-Cache:** Produkte und Perlen werden nur neu geladen, wenn sich die
  Katalog-Version in Firestore ändert

## Technik

| Bereich | Umsetzung |
| --- | --- |
| Oberfläche | SwiftUI, eigenes Design-System (`DesignTokens`, `BrandColors`) |
| Zustand | `ObservableObject`-Stores je Bereich (`CartStore`, `EditorStore`, `AuthStore` …) |
| Backend | Firebase Auth, Cloud Firestore, Firebase Storage |
| Zahlung | Stripe PaymentSheet, PaymentIntent über das Backend des Webshops |
| Abhängigkeiten | Swift Package Manager (firebase-ios-sdk 12, stripe-ios 25) |
| Mindestversion | iOS 26 |

### Aufbau

| Ordner | Inhalt |
| --- | --- |
| `Lesfreres/App/` | App-Zustand, Farben, Design-Tokens |
| `Lesfreres/Models/` | Produkte, Perlen, Designs, Warenkorb, Bestellungen, Feed |
| `Lesfreres/Services/` | Firebase, Checkout, Katalog-Cache, Bilder |
| `Lesfreres/Stores/` | Zustandsverwaltung je Bereich |
| `Lesfreres/Views/` | Account, Shop, Editor, Warenkorb, Feed, Info |
| `scripts/` | Einmaliges Migrationsskript: Katalog nach Firebase hochladen |

## Was in diesem Repo fehlt

Zugangsdaten und Daten des Live-Shops sind bewusst nicht enthalten.

| Was fehlt | Wofür | Wo es hingehört | Woher |
| --- | --- | --- | --- |
| `GoogleService-Info.plist` | Verbindung zum Firebase-Projekt. **Ohne diese Datei schlägt der Build fehl**, weil Xcode sie als Ressource erwartet. | Projektwurzel, neben `GoogleService-Info.example.plist` | Firebase-Konsole → Projekteinstellungen → Deine Apps → iOS-App → *GoogleService-Info.plist* herunterladen. Die Vorlage zeigt den Aufbau. |
| `scripts/serviceAccountKey.json` | Admin-Zugang, nur für `scripts/migrate_to_firebase.py`. Die App selbst braucht ihn nicht. | `scripts/` | Firebase-Konsole → Projekteinstellungen → Dienstkonten → *Neuen privaten Schlüssel generieren*. Nie einchecken. |
| Katalogdaten | Produkte, Perlen und Perlengruppen. Die App lädt sie aus Firestore (`products`, `beads`, `beadGroups`, Version in `config/catalogVersion`). | Firestore, alternativ als `produkte.json`, `perlen.json`, `gruppen.json` im App-Bundle (siehe `Lesfreres/Resources/README.md`) | Wurden mit dem Migrationsskript aus den Daten des Webshops erzeugt. |
| Produkt- und Perlenbilder | Werden zur Laufzeit von `https://www.lesfreres.de/images` geladen. Nur die Galerie- und Generator-Bilder liegen im Repo. | Webserver des Shops | Webshop |
| Checkout-Backend | Erzeugt den Stripe-PaymentIntent (`POST /api/stripe/create-payment-intent`) und speichert Bestellungen (`POST /api/orders/create`). Gehört zum Webshop, nicht zu diesem Repo. | Eigener Server; URL über die Umgebungsvariable `CHECKOUT_BASE_URL` | Webshop |
| Firestore-Sicherheitsregeln | Zugriffsrechte für `users`, `posts`, `comments`, `likes`, `orders`, `storeCredits`, `vouchers`, `customKette` | Firebase-Konsole | Nicht im Repo |

## Projekt starten

1. Repo klonen und `Lesfreres.xcodeproj` in Xcode öffnen. Die Swift-Pakete
   lädt Xcode automatisch.
2. Eine eigene `GoogleService-Info.plist` in die Projektwurzel legen (siehe oben).
3. Unter *Signing & Capabilities* das eigene Team auswählen.
4. Bauen und im Simulator starten. Für den Bezahlvorgang muss `CHECKOUT_BASE_URL`
   im Scheme auf ein laufendes Checkout-Backend zeigen.

### Katalog nach Firebase migrieren

```bash
pip install firebase-admin
python3 scripts/migrate_to_firebase.py
```

Das Skript erwartet `produkte.json`, `perlen.json`, `gruppen.json` und die Bilder
in `Lesfreres/Resources/` (nicht im Repo), lädt sie in Firestore und Storage und
legt die Katalog-Version an. Details stehen im Kopf des Skripts.
