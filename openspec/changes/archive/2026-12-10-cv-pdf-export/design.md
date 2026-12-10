# Design

## Context

Zie `proposal.md` — Why. Technische uitgangspunten die de aanpak bepalen:

- De site is één landingspagina; de content komt uit `data/authors/me.yaml`.
- De opmaak komt uit Tailwind v4, gecompileerd door de HugoBlox-module. Die CSS is
  gebonden aan het thema (donker) en aan module-versies.
- Hugo 0.154.5 (extended), Chromium en Chrome zijn aanwezig op de ontwikkel- en
  releasemachine; WeasyPrint, Typst en wkhtmltopdf niet.
- `release.sh` bouwt met `hugo --minify --cleanDestinationDir`, controleert `public/`,
  maakt een remote backup en rsync't naar `malandro:/var/www/cv-jolijn`.
- Er is geen tweede publicatieroute in gebruik (Netlify-config bestaat, wordt niet gebruikt).

## Goals / Non-Goals

**Goals:**
- Eén printpagina die zonder extra dependencies een PDF oplevert die inhoudelijk gelijk is
  aan de site.
- Opmaak die onafhankelijk is van de Tailwind/HugoBlox-build en dus niet stukgaat bij een
  module-update.
- Een release die niet kan slagen zonder werkende PDF.

**Non-Goals:**
- Meertalige PDF's; alleen Engels.
- Een PDF die identiek is aan de donkere webweergave.
- Automatische publicatie buiten `release.sh` om (Netlify/GitHub Actions).
- Gegenereerde PDF in git opslaan.

## Decisions

### Printpagina als losse layout met eigen CSS

Nieuwe layout `layouts/cv/single.html` die volledige HTML uitschrijft (geen BaseAll/block
overerving) plus `assets/css/cv-print.css`. Content-bestand `content/cv.md` met
`type: cv`, `private: true` en `sitemap: exclude`, plus een `noindex`-meta.

Waarom: de HugoBlox-basetemplate levert navigatie, footer, themaschakelaar en scripts mee.
Die zijn voor drukwerk allemaal ruis, en de Tailwind-build garandeert niet dat klassen uit
een nieuw template worden meegenomen. EigencSS met dezelfde `@font-face`-definities is
voorspelbaar. Alternatief (Tailwind-klassen hergebruiken in een eigen layout) is minder
werk maar koppelt de PDF-opmaak aan de module-scan en aan de donkere tokens.

### Zelfstandige HTML: CSS, fonts en foto inline

De layout inlinet de print-CSS, de twee woff2-bestanden (base64) en de foto (base64 data
URI). Chromium print vervolgens een `file://`-URL van `public/cv/index.html`.

Waarom: geen lokale webserver nodig tijdens de release, geen netwerkafhankelijkheid, en
geen race waarbij de PDF wordt gemaakt voordat de webfonts geladen zijn. Alternatief was
`hugo server` tijdens de release starten en via `http://localhost` printen; dat werkt ook,
maar voegt een poort, een wachttijd en een op te ruimen proces toe.

### Chromium headless als generator

`chromium --headless=new --disable-gpu --no-pdf-header-footer --print-to-pdf=<out>
--virtual-time-budget=5000 file://<abs>/public/cv/index.html`, met terugval op
`google-chrome`. Binair worden via `command -v` gezocht; ontbreekt beide, dan faalt de stap.

Waarom: Chromium is al aanwezig, rendert dezelfde CSS als de browser en levert
selecteerbare tekst met klikbare links. WeasyPrint zou een nieuwe Nix-dependency vragen en
heeft beperktere CSS-grid/`break-inside`-ondersteuning; Typst/LaTeX zou een tweede
templatewereld introduceren.

### Generatie ná de Hugo-build, in `public/`

Nieuwe functie `generate_pdf()` in `release.sh`, aangeroepen tussen `build_site` en
`verify_build`. Output: `public/uploads/cv-jolijn-van-der-toorren.pdf`.

Waarom: `--cleanDestinationDir` wist `public/`, dus genereren vóór de build is zinloos en
genereren ín `static/` zou een gegenereerd artefact in git zetten. De check in
`verify_build` (bestand bestaat en is niet leeg) maakt een mislukte generatie fataal.

### Zijbalk met donkere band, foto in kleur

CSS-grid: smalle linkerkolom (65 mm) met bovenin een donker vlak dat de foto draagt, en
daaronder een licht vlak met contact, skills, talen en interesses; rechterkolom met About,
Experience en Education. A4 met `@page { size: A4; margin: 14mm 12mm }`.

Waarom: de foto heeft een zwarte studioachtergrond; tegen een donker vlak verdwijnt die
rand vanzelf, zonder uitknipwerk of retouche. De foto wordt met Hugo's image processing
vierkant gecropt (`Fill 422x422 Center`) en als kleurenbeeld gebruikt, omdat een
grijstintenversie naast kleuraccenten vlak oogt.

### Drukvaste regels

- `break-inside: avoid` op ervaringen, opleidingen en skill-groepen.
- `break-after: avoid` op sectiekoppen.
- Geen niveaubalken: skills als regel tekst per categorie; categorieën zonder niveaus
  (Personal Strengths) als opsomming.
- Interesses als namen; `draft`-teksten worden net als op de site buiten productie
  weggelaten, dus nooit in de PDF.
- De sidebar herhaalt zich niet per pagina; alleen de rechterkolom loopt door.

## Risks / Trade-offs

- **Publicatie buiten `release.sh` om mist de PDF** → de knop-URL blijft bestaan maar het
  bestand ontbreekt. Mitigatie: foutcontrole in `release.sh`; bij een toekomstige
  CI-route dezelfde stap daar toevoegen.
- **Chromium-update verandert paginering** → acceptabel; de controle is visueel, niet
  pixel-exact. Mitigatie: `break-inside`-regels en een vaste A4-maat.
- **Base64-fonts blazen de HTML op** (±300 KB) → alleen op `/cv/`, geen invloed op de
  homepage. De pagina krijgt `noindex` en `data-pagefind-ignore`, dus geen zoekindex.
- **Print-CSS loopt uit de pas met het site-ontwerp** → bewust: de PDF is drukwerk, geen
  schermkopie. Kleurgebruik blijft beperkt tot de donkere band en accenten.
- **Oude PDF verdwijnt uit git** → terug te halen uit de history; de nieuwe PDF is altijd
  reproduceerbaar uit `me.yaml`.

## Migration Plan

1. Printlayout, CSS, content-bestand en PDF-stap toevoegen; lokaal `hugo` + de stap draaien.
2. PDF visueel controleren op paginering, foto en links.
3. Knop-URL omzetten, oude PDF verwijderen, `release.sh` uitvoeren.
4. Rollback: commit terugdraaien; de oude PDF staat nog in de git-history en de remote
   backup van `release.sh` bevat de vorige site.

## Open Questions

Geen.
