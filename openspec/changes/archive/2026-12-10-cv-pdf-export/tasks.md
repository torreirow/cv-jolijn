# Tasks

## 1. Printpagina

- [x] 1.1 `content/cv.md` toevoegen met `type: cv`, `private: true`, `sitemap: exclude`; controleer met `hugo` dat `/cv/index.html` bestaat en niet in `public/sitemap.xml` staat
- [x] 1.2 `layouts/cv/single.html` schrijven als volledige HTML-pagina (geen BaseAll) met `noindex` en `data-pagefind-ignore`; controleer dat de output geen navbar, footer of themaschakelaar bevat
- [x] 1.3 `assets/css/cv-print.css` toevoegen met de `@font-face`-definities, A4-`@page`, grid met donkere band en lichte sidebar; controleer in de browser dat de layout op A4-breedte klopt
- [x] 1.4 Alle CV-secties uit `me.yaml` renderen (kop, About, Experience, Education, Skills als tekstgroepen, Languages, Interests als namen); controleer dat elke ervaring en opleiding uit `me.yaml` in de HTML staat
- [x] 1.5 Drukregels toevoegen (`break-inside: avoid` op items, `break-after: avoid` op koppen) en concept-interesses weren; controleer dat een `draft`-tekst niet in `public/cv/index.html` staat
- [x] 1.6 Foto vierkant croppen met Hugo image processing en als kleurenbeeld in de donkere band plaatsen; controleer dat de afbeelding als data-URI in de HTML zit en de band zonder zichtbare rand sluit

## 2. PDF-generatie

- [x] 2.1 CSS, fonts en foto inlinen in de layout; controleer dat `public/cv/index.html` geen externe `href`/`src` naar css, fonts of afbeeldingen meer bevat
- [x] 2.2 Zelfstandig `pdf.sh` toevoegen dat de browser detecteert en `public/uploads/cv-jolijn-van-der-toorren.pdf` schrijft; controleer met `pdfinfo` dat het resultaat A4 is en met `pdftotext` dat de tekst selecteerbaar is
- [x] 2.3 `generate_pdf()` in `release.sh` opnemen tussen build en `verify_build`, met harde check op bestaan en bestandsgrootte; controleer dat het script stopt wanneer de browsernaam tijdelijk onvindbaar is

## 3. Overname van de oude PDF

- [x] 3.1 Knop "Download CV" in `content/_index.md` naar `uploads/cv-jolijn-van-der-toorren.pdf` wijzen; controleer met `grep` in `public/index.html` dat de link klopt
- [x] 3.2 `static/uploads/resume-jolijn_van_der_toorren.pdf` verwijderen en `.gitignore`/`README.md` bijwerken; controleer dat `public/uploads/` na een release alleen de nieuwe PDF bevat

## 4. Integratiecontrole

- [x] 4.1 Volledige `hugo` build plus PDF-stap lokaal draaien en de PDF visueel beoordelen op paginering, foto, links en leesbaarheid
- [x] 4.2 `openspec validate cv-pdf-export --strict` uitvoeren en de release-stap in droge modus controleren zonder te deployen

## Workflow follow-up

- Na afronding: `openspec archive cv-pdf-export` en de CHANGELOG bijwerken volgens `~/.claude/docs/openspec-workflow.md`.
