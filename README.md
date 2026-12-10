# CV Jolijn van der Toorren

Persoonlijke CV-website van Jolijn van der Toorren, gebouwd met [Hugo](https://gohugo.io/) en het [HugoBlox Academic CV](https://hugoblox.com/templates/academic-cv/) template.

**Live**: [cv-jolijn.toorren.net](https://cv-jolijn.toorren.net/)

---

## Ontwikkelen

### Met Nix (aanbevolen)

De repository bevat een `flake.nix` die een complete ontwikkelomgeving opzet met alle benodigde tools:

| Tool | Doel |
| :--- | :--- |
| `hugo` | Static site generator |
| `nodejs_20` + `pnpm` | Frontend build (Tailwind CSS, Pagefind) |
| `go` | Hugo modules (HugoBlox dependencies) |
| `git` | Versie beheer en Hugo module downloads |
| `hugoblox` | HugoBlox CLI (via `npx hugoblox@latest`) |

```bash
# Activeer de dev shell (start automatisch zsh)
nix develop
```

Na activering zijn alle tools beschikbaar en toont de shell de actieve Hugo versie.

### Zonder Nix

Installeer handmatig: Hugo 0.154.5+, Go 1.21.5+, Node 22+, pnpm.

---

## Lokale ontwikkelserver

```bash
cd cv-jolijn
pnpm install
pnpm run dev
```

De site is dan beschikbaar op [http://localhost:1313](http://localhost:1313).

---

## Content bewerken

### Via Quiqr (aanbevolen)

De map `cv-jolijn/quiqr/` bevat een configuratie voor [Quiqr](https://quiqr.org/), een desktop CMS voor Hugo. Open het project in Quiqr voor een grafische editor.

Beschikbare secties in Quiqr:

- **CV Profiel** — alle CV-data: naam, biografie, werkervaring, opleiding, vaardigheden, talen (`data/authors/me.yaml`)
- **Opleiding** — detailpagina's per opleiding (`content/education/`)

### Handmatig

De belangrijkste bestanden:

| Bestand | Inhoud |
| :--- | :--- |
| `data/authors/me.yaml` | Alle CV-data (naam, ervaring, vaardigheden, talen) |
| `content/_index.md` | Homepage: het volledige cv op één pagina |
| `content/experience.md` | Redirect van `/experience/` naar `/#experience` |
| `content/education/*.md` | Opleidingspagina's |
| `config/_default/params.yaml` | Thema, kleuren en site-instellingen |

#### Interests met popup

Een interest in `data/authors/me.yaml` is een gewone naam (chip zonder popup) of
een object met een toelichting. De chip krijgt dan een ⓘ en opent een popup:

```yaml
interests:
  - name: Music
    text: "Definitieve tekst: overal zichtbaar, ook live."
  - name: Writing
    draft: "Concept: alleen zichtbaar buiten productie, met label DRAFT."
  - Travelling
```

`text` wint van `draft`. Concepten verschijnen alleen in de lokale preview
(`hugo server -e private`); de productiebuild (`release.sh`) toont dan een gewone chip
en zet de concepttekst niet in de HTML. Een tekst live zetten: `draft:` → `text:`.

---

## De CV-PDF

De downloadbare PDF wordt niet meer handmatig gemaakt, maar komt uit de site zelf:

```bash
hugo --quiet && ./pdf.sh
```

`pdf.sh` print de printpagina `/cv/` met Chromium headless naar
`public/uploads/cv-jolijn-van-der-toorren.pdf`. Die pagina is zelfstandig — CSS, fonts en
foto zitten inline — dus er is geen webserver of netwerk nodig.

`release.sh` roept dezelfde stap automatisch aan en stopt met een foutmelding als de PDF
niet ontstaat. De PDF staat in `public/` en wordt dus niet in git opgenomen: de inhoud
komt altijd uit `data/authors/me.yaml`.

De printpagina is lokaal te bekijken op `/cv/` (bijvoorbeeld met `hugo server`); op het
scherm toont hij een A4-vel, in de browser is Ctrl+P dus meteen bruikbaar. Live hoort de
pagina niet te bestaan: `release.sh` verwijdert `public/cv/` na het printen en nginx geeft
op de server een 404.

---

## Publiceren

De site wordt automatisch gepubliceerd via het `release.sh` script:

```bash
./release.sh
```

Dit bouwt de site, genereert de CV-PDF, maakt een release-tag aan en pusht naar
GitHub Pages.

---

## Projectstructuur

```
jolijn-cv/
├── cv-jolijn/           # Hugo site
│   ├── config/_default/ # Hugo configuratie (hugo.yaml, params.yaml, menus.yaml)
│   ├── content/         # Markdown content (incl. cv.md voor /cv/)
│   ├── data/authors/    # CV-data (me.yaml)
│   ├── assets/          # Media (foto, iconen) en cv-print.css
│   ├── layouts/cv/      # Printlayout voor de CV-PDF
│   ├── pdf.sh           # Genereert de CV-PDF (Chromium headless)
│   └── quiqr/           # Quiqr CMS configuratie
├── flake.nix            # Nix dev shell
└── papers/              # Academische literatuur en leesfiches
```

---

## Beheer

Deze site wordt onderhouden door [TorreiroW](https://github.com/TorreiroW).
