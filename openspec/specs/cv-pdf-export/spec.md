# cv-pdf-export Specification

## Purpose

Maakt van de CV-website een printklare PDF die automatisch uit dezelfde CV-data wordt
gegenereerd, zodat de downloadbare versie nooit achterloopt op de site.

## Requirements

### Requirement: Printpagina met het volledige CV

De site SHALL een printpagina op `/cv/` publiceren die het volledige CV uit
`data/authors/me.yaml` toont: kop met naam, rol en contactgegevens, About, Experience,
Education, Skills, Languages en Interests.

#### Scenario: Printpagina bezoeken

- **WHEN** een bezoeker `/cv/` opent
- **THEN** ziet hij één doorlopende pagina met alle CV-secties in lichte kleuren
- **AND** verschijnt de pagina niet in het hoofdmenu of de sitemap

#### Scenario: CV-data gewijzigd

- **WHEN** een ervaring, opleiding, skill of taal in `me.yaml` wordt toegevoegd of gewijzigd
- **THEN** toont `/cv/` na een nieuwe build die wijziging zonder aparte bewerking

### Requirement: Printopmaak volgens vaste regels

De printpagina SHALL een sidebar-layout gebruiken met een donkere band bovenin voor de
kleurenfoto en een lichte sidebar eronder, en SHALL zich gedragen als drukwerk in plaats
van als webpagina.

#### Scenario: Interactieve elementen

- **WHEN** de printpagina wordt gerenderd
- **THEN** zijn navigatie, themaschakelaar, popups en andere bedieningselementen afwezig

#### Scenario: Skills en interesses

- **WHEN** de printpagina skills en interesses toont
- **THEN** staan skills als tekstgroepen zonder niveaubalken
- **AND** staan interesses als namen zonder toelichting

#### Scenario: Paginaovergangen

- **WHEN** de inhoud over meerdere A4-pagina's valt
- **THEN** wordt een functie of opleiding niet halverwege over twee pagina's gesplitst
- **AND** blijft een sectiekop bij de bijbehorende inhoud staan

### Requirement: PDF wordt bij publicatie gegenereerd

`release.sh` SHALL na de Hugo-build een PDF genereren op
`public/uploads/cv-jolijn-van-der-toorren.pdf` en SHALL afbreken wanneer dat bestand niet
ontstaat.

#### Scenario: Geslaagde release

- **WHEN** `release.sh` een build uitvoert
- **THEN** bestaat `public/uploads/cv-jolijn-van-der-toorren.pdf` voordat de deploy start
- **AND** is de PDF een A4-document met selecteerbare tekst

#### Scenario: Generator niet beschikbaar

- **WHEN** de PDF-generatiestap geen bruikbare browser vindt of geen bestand oplevert
- **THEN** stopt `release.sh` met een foutmelding en wordt er niets gedeployd

#### Scenario: Concepten

- **WHEN** een interest alleen een `draft`-tekst heeft
- **THEN** verschijnt die concepttekst niet in de PDF

### Requirement: Downloadlink wijst naar de gegenereerde PDF

De homepage SHALL een "Download CV"-knop hebben die verwijst naar de bij publicatie
gegenereerde PDF, en de voorheen handmatige PDF SHALL komen te vervallen.

#### Scenario: Knop gebruiken

- **WHEN** een bezoeker op "Download CV" klikt
- **THEN** downloadt hij de Engels-talige PDF die inhoudelijk overeenkomt met de site
- **AND** is de oude Nederlandse PDF niet meer beschikbaar
