# Proposal

## Why

De CV-website is de enige bron van waarheid voor Jolijns CV, maar de downloadbare PDF
(`static/uploads/resume-jolijn_van_der_toorren.pdf`) is een los, handmatig gemaakt
document: Nederlands, twee pagina's, en inhoudelijk niet gekoppeld aan `data/authors/me.yaml`.
Bij elke inhoudelijke wijziging moet die PDF opnieuw met de hand worden vormgegeven, en
tot dat gebeurt loopt de download achter op de site.

## What Changes

- Nieuwe printpagina `/cv/`: een lichte, printervriendelijke weergave van het volledige
  CV uit `data/authors/me.yaml`, met eigen CSS, buiten de sitemap en buiten het menu.
- Opmaak met sidebar: donkere band bovenin met kleurenfoto, lichte sidebar eronder met
  contact, skills, talen en interesses; rechterkolom met About, Experience en Education.
  Skills als tekstgroepen in plaats van niveau-balken; interesses als namen.
- Nieuwe PDF-generatiestap in `release.sh`, ná de Hugo-build: Chromium headless maakt
  `public/uploads/cv-jolijn-van-der-toorren.pdf`. Het script faalt als de PDF niet
  ontstaat, zodat er nooit een site zonder werkende download wordt gepubliceerd.
- De knop "Download CV" op de homepage wijst naar de gegenereerde PDF.
- **BREAKING**: de bestaande Nederlandse PDF vervalt; de download is vanaf nu Engels en
  identiek aan de site-inhoud.

## Capabilities

### New Capabilities

- `cv-pdf-export`: het kunnen tonen en genereren van een printklare PDF-versie van het CV,
  inclusief printpagina, opmaakregels en de garantie dat de download na publicatie
  overeenkomt met de CV-data.

### Modified Capabilities

- Geen: er bestaan nog geen specs in dit project.

## Impact

- `layouts/` — nieuwe printlayout en print-CSS (geen Tailwind-utilities).
- `config/_default/hugo.yaml` — output/sectie voor `/cv/` indien nodig.
- `content/_index.md` — knop-URL naar de nieuwe PDF.
- `release.sh` — nieuwe stap plus controle; vereist `chromium` of `google-chrome` op de
  releasemachine.
- `static/uploads/` — oude PDF verwijderen.
- `me.png` — vierkante crop voor gebruik in de sidebar.
- Geen wijziging aan `data/authors/me.yaml`: de PDF leest de bestaande data.
