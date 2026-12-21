# Robot Framework Guides — Vollständiges Doku-Review

**Datum:** 2026-09-03
**Umfang:** 50 Doku-Dateien, ~6.815 Zeilen, 257 externe Links
**Methode:** 9 parallele Review-Agenten mit exklusiver Datei-Zuständigkeit + automatisierte Link-Validierung
**Build-Status nach allen Änderungen:** ✅ `npm run build` läuft fehler- und warnungsfrei durch

---

## Inhaltsverzeichnis

1. [Executive Summary](#1-executive-summary)
2. [Direkt angewendete Fixes](#2-direkt-angewendete-fixes)
3. [RoboCorp-Referenzen: Inventar & Entfernung](#3-robocorp-referenzen-inventar--entfernung)
4. [Externe Link-Validierung](#4-externe-link-validierung)
5. [Style Guide: Typos + Umstrukturierungs-Analyse](#5-style-guide-typos--umstrukturierungs-analyse)
6. [Zentrale Findings-Liste (zum späteren Aktualisieren)](#6-zentrale-findings-liste-zum-späteren-aktualisieren)
7. [Struktur & Didaktik: Umstrukturierungsvorschläge](#7-struktur--didaktik-umstrukturierungsvorschläge)
8. [Festgelegte Richtung: Python-Tooling](#8-festgelegte-richtung-python-tooling-für-rf-projekte)
9. [Offene Entscheidungen](#9-offene-entscheidungen-für-dich)
10. [Prüfdurchgang 2026-09-13](#10-prüfdurchgang-2026-09-13)

---

## 1. Executive Summary

### Die fünf wichtigsten Erkenntnisse

**1. Ein interaktives Code-Beispiel rendert leer.** Der XML-Embed in `standard.mdx:42` zeigte auf `code-examples/standard_library/xml` — dieses Verzeichnis existiert nicht, der reale Pfad ist `code-examples/xml`. Im Browser verifiziert: der alte Pfad liefert einen komplett leeren Editor ohne Datei-Tab, der korrigierte lädt `XML_Test_Suite.robot` + `multiply.xml`. **Gefixt.** Ein Link-Checker kann das nicht finden, weil der kaputte Pfad in einem Query-Parameter steckt und die URL selbst sauber auflöst — gefunden durch Abgleich aller 14 `code-gh-url`-Pfade gegen das Repo. Es ist der einzige Treffer von 14.

**2. Der Sidebar öffnet mit "About".** `docs/about/_category_.json` hat `position: 1`, `getting_started` dagegen `position: 3`. Das erste, was ein Leser nach der Startseite navigatorisch angeboten bekommt, ist "wer wir sind". Zusätzlich ist Position 5 dreifach belegt (`examples`, `using_rf_in_ci_systems`, `style_guide.md`) und zwei Kategorien (`reporting_test_results`, `testcase_styles`) haben gar keine Position und sortieren deshalb alphabetisch ans Ende. Das ist die mechanische Wurzel des "unübersichtlich"-Gefühls — und ein Fünf-Zeichen-Fix. **Nicht gefixt** (bewusst: du wolltest Struktur als Vorschlag).

**3. Die größte inhaltliche Lücke ist nicht Duplikation, sondern die fehlende Mitte.** Es gibt auf der gesamten Seite keine Seite über *Tests ausführen und Ergebnisse lesen* — `robot`-CLI, `--include`/`--exclude`, `rebot`, Exit Codes, `log.html`/`report.html`. `parallel.mdx` und `flaky_tests.md` setzen dieses Wissen aber voraus. Wer `how_to_write_rf.mdx` durchgearbeitet hat, hat einen Test geschrieben und weiß nicht, wie man ihn startet.

**4. Vier kopierbare Code-Beispiele im Extending-Kapitel sind schlicht kaputt.** Verifiziert, nicht nur behauptet: `Class ListenerClass:` (ungültiges Python), ein `self` in einer Modul-Funktion, `test_case = suite.tests.append(...)` (append gibt `None` zurück → `AttributeError`), und zweimal `stats.passed` unter dem Label "Total number of Tests". Für ein "How to extend"-Kapitel ist das gravierender als jeder Prosafehler.

**5. Zwei Seiten sind durch externe Dienste unbrauchbar geworden.** `playground.md` baut komplett auf Dockers "Play with Docker" auf, das seit 1. März 2026 eingestellt ist. Und `docker.md` nutzt `mcr.microsoft.com/playwright:focal` — ein Tag, das Microsoft nicht mehr publiziert.

### Zahlen

| | Anzahl |
|---|---|
| Direkt angewendete Typo-/Grammatikfixes | **73** |
| Geänderte Dateien | 25 |
| Gesammelte Findings (nicht gefixt) | **62** |
| RoboCorp-Referenzen gefunden | **33** (in 7 Dateien) |
| RoboCorp-Referenzen entfernt/ersetzt | **20** |
| Externe URLs geprüft | 254 |
| Davon echt kaputt (im Browser verifiziert) | **2** |
| Davon inhaltlich umgezogen | 8 |
| Davon kosmetische Redirects | 32 |
| Falsch-Positive (Bot-Blocking, SPA-404, Beispiel-URLs) | **53** |
| Kaputter Embed-Pfad (vom Checker nicht sichtbar) | 1 |

---

## 2. Direkt angewendete Fixes

Alle Reviewer hatten die Auflage, Typos und Grammatik **direkt** zu fixen, dabei aber niemals Inhalte in Code-Blöcken anzufassen (Robot Framework ist whitespace-sensitiv — zwei Leerzeichen trennen Keyword von Argument; ein "aufgeräumter" Codeblock zerstört das Beispiel lautlos).

### 2.1 Typos & Grammatik (73 Fixes)

| Bereich | Fixes | Beispiele |
|---|---|---|
| Getting Started & Landing | 11 | "An vehicle" → "A vehicle", "Framwork" → "Framework", "enviromentson" → "environments", "will added" → "will be added" |
| Libraries | 5 | "Vehice Insurance" → "Vehicle Insurance", "talks to web browser" → "talks to a web browser", "setup an simulator" → "set up a simulator" |
| CI/CD & Docker | 5 | "one of the the official", "expose … for security vulnerabilities" → "to", "steps that needs" → "need" |
| Extending RF | 8 | "robot framework"/"python" → korrekte Großschreibung, "it possible" → "it is possible", "but it is the most common ones" → "but these are" |
| Examples | 2 | "seperate" → "separate", "a more test cases" → "more test cases" |
| Style Guide | 20 | "raws" → "rows", "n time" → "n times", `TODO's` → `TODOs`, `python`→`Python` (4×), 3 Heading-Level-Korrekturen |
| RoboCorp-Dateien | ~21 | "up-n-and running", "There two installation approaches", "via it's exposed interfaces" → "its" |
| **Gesamt** | **73** | |

### 2.2 Sachfixes, die ich selbst vorgenommen habe

Diese gingen über Typos hinaus, waren aber eindeutig Defekte und keine Geschmacksfragen:

| Datei | Was | Warum |
|---|---|---|
| `docs/different_libraries/standard.mdx:42` | Embed-Pfad `code-examples/standard_library/xml` → `code-examples/xml` | Verzeichnis existiert unter dem alten Pfad nicht — der Embed rendert leer. Per Playwright vorher/nachher verifiziert. Ich habe alle 14 `code-gh-url`-Pfade gegen das Repo geprüft; das war der einzige Treffer. |
| `docs/different_libraries/libraries.table.js` | Beschreibungen von Browser Library und SeleniumLibrary **entvertauscht** | Browser Library war als "uses popular Selenium tool internally" beschrieben, SeleniumLibrary als "powered by Playwright" — exakt andersherum. |
| `docs/different_libraries/libraries.table.js` | RPA Framework → PlatynUI | RoboCorp-Entfernung (Task 3) |
| `src/components/Grid/LibraryGrid.js` | RPA-Framework-Zeile entfernt | RoboCorp-Entfernung; dieser Grid wird tatsächlich auf `overview.mdx` gerendert |

**Karteileichen entdeckt:** `code-examples/soap` und `code-examples/style-guide` werden von keiner einzigen Doku-Seite referenziert.

---

## 3. RoboCorp-Referenzen: Inventar & Entfernung

33 Referenzen in 7 Dateien gefunden. 20 entfernt/ersetzt, 13 bewusst offen gelassen (siehe unten).

### 3.1 Ersetzungen (alle Ziele live verifiziert)

| Ersetzt | Durch | Verifiziert | Status |
|---|---|---|---|
| Robot Framework Language Server (VS Code, `robocorp.robotframework-lsp`) | **RobotCode** (`d-biehl.robotcode`) | Marketplace HTTP 200, robotcode.io HTTP 200 | Aktiv gepflegt, RF 7+, mit der RF Foundation entwickelt |
| RF Language Server (IntelliJ Plugin 16086) | **RobotCode JetBrains** (Plugin 26216) | plugins.jetbrains.com HTTP 200 | Gleiches Projekt |
| RCC (Environment Caching / Dependency Locking) | Vendor-neutrale Formulierung: Lock-File via pip/uv/Poetry/conda oder Container-Image | — | Kein Produkt empfohlen |
| RPA Framework (Desktop-UI-Bullet) | **PlatynUI** (`robotframework-PlatynUI`) | PyPI 0.9.2, 2025-11-04 | ⚠️ Upstream sagt selbst: noch nicht für Produktion empfohlen. Als *eine* Option neben FlaUI/Sikuli/ImageHorizon gelistet, nicht als *die* Empfehlung. |
| RPA Framework JavaAccessBridge | *(nichts)* | — | Kein gepflegtes Community-Äquivalent gefunden → ersatzlos entfernt |
| `rpaframework-core`, `rpaframework-recognition` (CI-Beispiel) | *(nichts)* | — | Wurden im Workflow gar nicht benutzt |

**Hinweis zum Projektstatus:** `rpaframework-core` wird auf PyPI weiterhin von Sema4.ai-Maintainern released (13.0.1, 2026-06-29) — es ist also technisch *nicht* verwaist. Entfernt wurde es rein wegen deiner Vorgabe, RoboCorp/Sema4.ai-Produkte zu strippen.

### 3.2 Betroffene Dateien

| Datei | Was passierte |
|---|---|
| `docs/getting_started/ide.mdx` | Alle 9 LSP-Referenzen weg. VS-Code-Abschnitt empfiehlt nur noch RobotCode; PyCharm-Abschnitt zeigt auf das RobotCode-JetBrains-Plugin. Ein doppelter PyCharm-Installationsblock (existierte sowohl als Heading als auch als Tab) wurde entfernt. |
| `docs/getting_started/rpa.md` | RCC aus Frontmatter-Description und Dependency-Absatz raus, vendor-neutral ersetzt |
| `docs/different_libraries/how_to_find_library.md` | RPA Framework → PlatynUI; JavaAccessBridge ersatzlos |
| `docs/using_rf_in_ci_systems/ci/github-actions.md` | `rpaframework-*` aus Beispiel-`requirements.txt` |
| `docs/different_libraries/libraries.table.js` | RPA-Framework-Eintrag → PlatynUI *(von mir, war außerhalb Agenten-Scope)* |
| `src/components/Grid/LibraryGrid.js` | RPA-Framework-Eintrag entfernt *(von mir, war außerhalb Agenten-Scope)* |

### 3.3 ⚠️ Braucht deine Entscheidung: `docs/different_libraries/rpa.md`

**Die gesamte Seite ist eine RoboCorp-Produktseite.** Titel, Intro, "Sponsored by Robocorp", "Optimized for Robocorp Control Room and Developer Tools", plus fünf Links (davon vier auf `robocorp.com`, die inzwischen alle auf `sema4.ai` weiterleiten). Nach dem Entfernen des RoboCorp-Inhalts bleibt nichts übrig. **Bewusst komplett unangetastet gelassen** — das ist eine Löschen-oder-Neuschreiben-Entscheidung, kein Edit.

Zwei Optionen:

1. **Seite löschen.** Achtung: `docs/getting_started/rpa.md:28` verlinkt sie als `[RPA libraries](/docs/different_libraries/rpa)`. Wegen `onBrokenLinks: 'throw'` bricht sonst der Build. Link müsste auf `how_to_find_library` umgebogen werden.
2. **Vendor-neutral neu schreiben** als "RPA with Robot Framework" — kurze Seite, die erklärt, dass RPA ganz normale RF-Libraries nutzt (Browser/Selenium für Web, Requests für APIs, FlaUI/PlatynUI/ImageHorizon für Desktop) und auf `how_to_find_library` zeigt. **Das ist meine Empfehlung** — hält URL und eingehenden Link am Leben.

Ich habe die Grid-Einträge bereits entfernt, d.h. die Seite ist aktuell aus der Übersichtstabelle raus, aber noch über `getting_started/rpa.md` erreichbar.

---

## 4. Externe Link-Validierung

254 eindeutige URLs automatisiert geprüft (HEAD mit GET-Fallback, Browser-User-Agent), anschließend jeder Treffer manuell trianguliert — der Checker allein ist zu dumm, um Beispiel-URLs in Codeblöcken von echten Referenzen zu unterscheiden.

### 4.1 Echt kaputt — Handlungsbedarf

Jede Statuscode-Auffälligkeit wurde anschließend **im echten Browser (Playwright)** gegengeprüft. Das ist bei dieser Doku nicht optional: von 63 Auffälligkeiten blieben nach dem Browser-Check nur 2 echte Defekte übrig.

| URL | Status | Browser-Befund | Fundort | Aktion |
|---|---|---|---|---|
| `marketplace.visualstudio.com/items?itemName=robocorp.robotframework-lsp` | 404 | ✅ **Echt weg** — "We're sorry, the page you requested cannot be found." | `ide.mdx:44,:115` | ✅ **Bereits entfernt** (RoboCorp-Cleanup) |
| `cognitiveqe.com/.../Robot_Framework_Granfana_Dashboard_Final.png` | 403 | ✅ **Echt weg** — Domain leitet auf einen *privaten* WordPress-Blog ("Private Site") | `grafana.md:13` | ❌ **Offen** |

**Wichtig zur Methodik:** Der VS Code Marketplace liefert **allen** Nicht-Browser-Clients 404 — auch für `d-biehl.robotcode`, das nachweislich live ist. Der Statuscode allein trägt hier also keine Aussage; erst der Browser-Check trennt die beiden Fälle sauber (RobotCode lädt normal, RoboCorp-LSP zeigt eine echte 404-Seite).

### 4.2 Inhalt umgezogen — Handlungsbedarf

| URL | Ziel | Fundort | Bewertung |
|---|---|---|---|
| `cognitiveqe.com/robot-framework-grafana-dashboard/` | `cognitiveqe.wordpress.com/...` | `grafana.md:19` | Checker sah HTTP 200, aber das Ziel ist **login-geschützt**. Inhalt faktisch weg. |
| `cognitiveqe.com/robot-framework-test-results-in-grafana-postgresql/` | dito | `grafana.md:16` | dito |
| `robocorp.com/` → `sema4.ai/` (**5 URLs**) | Sema4.ai | `different_libraries/rpa.md` | Teil der rpa.md-Entscheidung (Abschnitt 3.3) — nicht nur Redirect fixen, sondern entfernen |

**Empfehlung für `grafana.md`:** Die drei toten cognitiveqe-Referenzen entfernen und stattdessen auf die noch lebenden Grafana-Dashboard-Seiten zeigen (`grafana.com/grafana/dashboards/11541-...` ist bereits verlinkt).

### 4.3 Kosmetische Redirects (32) — niedrige Priorität

Überwiegend harmlos: `http`→`https`, `www`-Varianten, YouTube-Tracking-Parameter, entfernte Trailing-Hashes. **Eine Gruppe lohnt aber Sammelaktualisierung:** zahlreiche Repos sind in die MarketSquare-Org umgezogen und werden noch unter alten Owner-URLs verlinkt —

`bulkan/robotframework-requests`, `franz-see/Robotframework-Database-Library`, `guykisel/robotframework-faker`, `robotframework/SSHLibrary`, `rainmanwy/robotframework-SikuliLibrary`, `robotframework/SwingLibrary`, `robotframework/remoteswinglibrary`, `timdegroot1996/robotframework-dashboard` → alle jetzt unter `MarketSquare/…`. Ebenso `mozilla-services/axe-selenium-python` → `django-commons/…` und `kennethreitz/requests` → `psf/requests`.

### 4.4 Falsch-Positive (53) — kein Handlungsbedarf

Wichtig für künftige automatisierte Läufe: Diese *sehen* kaputt aus, sind es aber nicht.

- **SPA auf GitHub Pages (14 URLs):** `robotframework.org/embed/...`. `robotframework.org` liegt auf GitHub Pages, wo client-seitig geroutete Pfade HTTP **404** samt `404.html` ausliefern, die dann per JavaScript die App rendert. Per Playwright verifiziert: die Seite lädt den Code aus GitHub, hebt ihn hervor und hat einen funktionierenden RUN-Button. **Die Links sind in Ordnung.**
- **Absichtliche Beispiel-URLs in Codeblöcken:** `127.0.0.1:4723/wd/hub` (Appium-Default), `qaserver.mycompany.com:8080` (YAML-Beispiel), `local-site-for-node-modules` (npm-Registry-Platzhalter), `http://ip<some-ip>-...` (Prosa-Muster, vom Parser zerschnitten).
- **Bot-Blocking, als lebendig verifiziert:** VS Code Marketplace (RobotCode), `slack.robotframework.org` (301 auf gültigen Slack-Invite), IBM Db2 Docs.

> **Konsequenz für einen künftigen CI-Link-Check:** Ein reiner Statuscode-Checker produziert auf dieser Doku mehr Fehlalarme als Treffer (53 vs. 2) — die beiden größten Fehlerquellen sind SPA-Routing auf GitHub Pages und Hosts, die Nicht-Browser-Clients blocken. Wer das automatisieren will, braucht einen headless Browser plus eine Allowlist für Beispiel-Hosts, sonst ist das Ergebnis unbrauchbar. Zusätzlich sollte ein solcher Check die `code-gh-url`-Pfade der Embeds gegen `code-examples/` prüfen — genau dort saß der einzige echte Defekt, und keine URL-Prüfung der Welt findet ihn.

---

## 5. Style Guide: Typos + Umstrukturierungs-Analyse

**Auflage war:** keine inhaltlichen Änderungen, nur Typos — plus ein Plan, ob eine Docusaurus-freundlichere Struktur (mehrere Dateien) sinnvoll wäre.

### 5.1 Angewendet: 20 reine Typo-/Grammatikfixes

Kein einziger Codeblock angefasst, kein generierter Anchor-Slug verändert. Enthalten: doppeltes Wort, "raws"→"rows", "grow"→"grows", `TODO's`→`TODOs`, `python`→`Python` (4×), `json`→`JSON`, fehlende Artikel, zwei fehlende Punkte, Heading-Title-Case, drei Heading-Level-Korrekturen.

### 5.2 Empfehlung zur Umstrukturierung: **Als eine Seite lassen**

Das ist ein bewusst gegen die naheliegende Antwort gerichtetes Urteil, und die Begründung ist stark:

**Das Killerargument sind die Anchors.** Die Überschriften des Guides wiederholen sich absichtlich — `Sections`, `Settings`, `Variables`, `Test Cases Or Tasks`, `Keywords` kommen je 2–5× vor. Docusaurus vergibt deshalb entduplizierte Slugs: `#settings`, `#settings-1`, `#settings-2`, `#variables` … `#variables-4`. **Sobald diese Überschriften auf mehrere Dateien verteilt werden, setzen die Zähler zurück — und jeder dieser suffigierten Anchors ändert lautlos seine Bedeutung.** Der Link löst weiter auf, es gibt keinen 404, keine Broken-Anchor-Warnung — er landet nur auf der falschen Regel. Für einen Style Guide, der per Anchor in PR-Reviews und Slack-Threads zitiert wird, ist das der denkbar schlechteste Fehlermodus.

Dazu kommen: Ctrl-F über das gesamte Regelwerk (die Art, wie das Dokument tatsächlich benutzt wird) geht verloren; und die Upstream-Quelle ist ein separates Repo (`MarketSquare/robotframework-style-guide`), sodass ein Split hier eine strukturelle Divergenz erzeugt, durch die jeder künftige Sync neu gemappt werden muss.

**Das echte Problem ist Navigation, nicht Dateigröße — und das hat einen billigen Fix ohne Anchor-Risiko:**

```yaml
# docs/style_guide.md — Frontmatter ergänzen
toc_max_heading_level: 4
toc_min_heading_level: 2
```

Die Seite hat aktuell kein `toc_max_heading_level`, das rechte Inhaltsverzeichnis zeigt daher nur h2/h3 und versteckt ~80 h4/h5-Regeln. Mit dieser Änderung erscheint die tatsächliche Regelliste in der TOC — das löst den Großteil der gefühlten Unübersichtlichkeit zu einem Bruchteil des Risikos.

**Falls doch gesplittet werden soll:** Der vollständige Plan (Dateibaum, Zeilen-Mapping, komplettes Anchor-Inventar, Migrationsrisiken) liegt in `.review-details/style-guide.md`. Kernwarnung daraus: `@docusaurus/plugin-client-redirects` arbeitet **nur auf Pfaden, nicht auf Fragmenten** — es kann die Deep Anchors also *nicht* retten. Das einzige Mechanismus, der das könnte, ist ein selbstgeschriebener Client-seitiger Hash-Router auf dem alten Pfad mit expliziter `{alterHash → neuerPfad#neuerHash}`-Map. Echter Code, echte Wartung.

**Wichtiger struktureller Hinweis:** Alles Inhaltliche sollte zuerst upstream nach `MarketSquare/robotframework-style-guide` — diese Seite ist eine Downstream-Kopie.

---

## 6. Zentrale Findings-Liste (zum späteren Aktualisieren)

62 Findings gesammelt, **keines davon gefixt** — wie von dir vorgegeben. Sortiert nach Dringlichkeit.

### 6.1 🔴 Hoch — Anleitungen, die heute fehlschlagen

| ID | Datei | Problem | Vorgeschlagene Aktion |
|---|---|---|---|
| **CI-2** | `playground.md` (ganze Seite) | Baut komplett auf Dockers "Play with Docker" auf — **seit 1. März 2026 eingestellt**, also bereits abgelaufen. Die ganze Seite ist vermutlich unbenutzbar. | Erreichbarkeit prüfen; Seite durch Alternative ersetzen (Killercoda/LabEx) oder als historisch markieren |
| **CI-1** | `docker.md:130` | `FROM mcr.microsoft.com/playwright:focal` — Microsoft publiziert keine untaggten `focal`/`jammy`/`latest`-Tags mehr. Der Pull schlägt fehl oder landet auf einem uralten Image. | Auf versions-gepinntes Tag umstellen, z.B. `mcr.microsoft.com/playwright:v1.4x.0-jammy`, mit Hinweis, dass es zur robotframework-browser-Version passen muss |
| ~~**EXT-4**~~ | `prerunmodifier.md:155` | ❌ **WIDERLEGT im Prüfdurchgang 2026-09-13 (Abschnitt 10) — nicht anfassen.** `suite.tests` ist keine `list`, sondern `robot.model.testcase.TestCases` (eine `ItemList`), deren `append` das angehängte Element zurückgibt. Beispiel wörtlich ausgeführt → 4 Tests, korrekt. Ursprüngliche Behauptung: `test_case = suite.tests.append(test.deepcopy())` gebe `None` zurück und die Folgezeilen würfen `AttributeError`. | *(keine Aktion)* |
| **EXT-2** | `listeners.md:81` | `Class ListenerClass:` — Großbuchstabe, ungültiges Python, `SyntaxError`. ✅ verifiziert | → `class ListenerClass:` |
| **EXT-5** | `rf-api.md:93` **und** `:170` (heute `docs/080-extending/60-rf-api.md:108`, `:185`) | `print(f"Total number of Tests: {stats.passed}")` — Label sagt "Total", Wert ist `passed`. Zweimal identisch → Copy-Paste-Bug. ✅ verifiziert. ⚠️ **Unvollständig diagnostiziert (Abschnitt 10):** beide Zeilen werfen zusätzlich `AttributeError` — `stats.passed` existiert in RF 7.4.2 nicht (EB-2). Eine dritte Instanz des Label-Bugs steht auf `docs/080-extending/30-parsing-results.md:87` (EB-5). | `stats.total.total` statt `stats.passed` — Label allein zu korrigieren lässt das Beispiel crashen |
| **EXT-1** | `listeners.md:58` | "`library_import`, `resource_import`, `variables_import` are only available in the v2" — **seit RF 7.1 falsch**. v3 hat sie ebenfalls, mit objektbasierten Signaturen (`library_import(library, importer)`), die Inspektion *und* Modifikation erlauben. Gegen `ListenerInterface.rst` upstream verifiziert. | Satz umschreiben |

### 6.2 🟠 Mittel — veraltete Angaben, die Leser in die Irre führen

| ID | Datei | Problem | Aktion |
|---|---|---|---|
| **EXT-3** | `prerunmodifier.md:83` (heute `docs/080-extending/50-prerunmodifier.md:97`) | ⚠️ **Defekt real, Diagnose falsch (Abschnitt 10).** Nicht `TypeError` durch das überzählige `self`: ein *Modul* als Model-Modifier muss `visit_suite` anbieten, also scheitert es mit `AttributeError: module 'ReadTestNames' has no attribute 'visit_suite'` — **und RF loggt den Fehler und führt die Suite trotzdem aus**. | **Nicht** einfach `self` entfernen — das repariert nichts. Als `SuiteVisitor`-Subklasse schreiben (deshalb steht der ungenutzte `SuiteVisitor`-Import dort) |
| **GS-2** | `testing.mdx:196,218,248,288` | Erwartete Ausgabe als `Robot Framework 5.x.y` gezeigt; aktuell ist RF 7.x | Auf 7.x oder versionsagnostisch |
| **LIB-1** | `browser.md:15` | "Only Python 3.7 or newer is supported" — offizielle Browser-Docs sagen inzwischen **3.10+** | Auf 3.10 heben |
| **LIB-2** | `browser.md:13-47` | Der heute empfohlene "Batteries"-Pfad fehlt: `pip install "robotframework-browser[bb]"` + `rfbrowser install` bündelt Node.js und spart die separate Node-Installation | `[bb]` als primäre Option, manueller Node-Pfad als Alternative |
| **RC-2** | `github-actions.md:94-105` | `robotframework==4.1.3` (RF 4, von 2021), `selenium==4.12`, `actions/checkout@v3`, `actions/setup-python@v4`; dazu `runs-on: macos-latest` für einen simplen Webtest (teuer und ungewöhnlich) | Auf RF 7.x, `checkout@v4`, `ubuntu-latest`. Beim Überarbeiten laut Abschnitt 8 auf `astral-sh/setup-uv` + `uv sync --frozen` umstellen statt `setup-python` + `requirements.txt` |
| **IDE-1** | `start-here/editors/pycharm.mdx` | **📌 TODO: Das PyCharm-Kapitel muss überarbeitet werden.** Es wurde beim Split von `ide.mdx` bewusst *inhaltlich unverändert* übernommen (RC-3 + RC-8 zusammengeführt) und trägt daher weiterhin folgende Mängel: <br/>1. **Falsche Lizenzaussage** (Z. 22, 38): "PyCharm is a free and open-source IDE" stimmt nicht — Professional ist kommerziell. Seit 2025 gibt es das *unified* PyCharm mit Free Tier; ein separates `PyCharm Community Edition` zum Download gibt es so nicht mehr, die Anweisung "install the free `PyCharm Community Edition`" geht damit ins Leere. <br/>2. **Veraltete Screenshots** (`pycharm_conf_*.png`, `pycharm_run_*.gif`): zeigen noch das alte Language-Server-Plugin. <br/>3. **Evtl. überflüssige Schritte**: RobotCode für JetBrains hat native Run/Debug-Gutter-Actions — die "Add a Debug Configuration"-Schritte sind womöglich gar nicht mehr nötig. <br/>4. **Uralte Doku-Links** (Z. 32, 36): zeigen auf die JetBrains-Hilfe für **2021.3**. <br/>5. **Zweitplugin**: "Hyper RobotFramework Support" steht gleichwertig im Tab neben RobotCode, obwohl die Seite direkt darüber empfiehlt, *nur* RobotCode zu installieren. | Lizenz-/Editionsaussage gegen den aktuellen JetBrains-Stand korrigieren, Screenshots mit aktuellem RobotCode neu aufnehmen, Schritte an die RobotCode-UI anpassen, Links auf `/help/pycharm/latest/` ziehen, Rolle des Zweitplugins klären. Screenshots brauchen eine echte PyCharm-Installation — **kann ich nicht allein erledigen** |
| **CI-3** | `docker.md:167-188` | Paketliste für `ppodgorsek/robot-framework` nennt nur Firefox+Chromium; upstream sind Chrome und Edge dazugekommen, Basis ist jetzt Fedora, RF 7.x | Liste aktualisieren oder durch Link auf Upstream-README ersetzen |
| **EXT-8** | `releasing_your_own_libraries.md` | Enthält **null** Text-Anleitung — nur drei RoboCon-Videos von 2021/2022. Moderne Packaging-Praxis fehlt komplett; die Videos zeigen vermutlich `setup.py`-Workflows. | Text-Anleitung ergänzen: `pyproject.toml` + hatchling → `uv build` → `uv publish` mit Trusted Publishing. **Richtung in Abschnitt 8 festgelegt**, Umsetzung offen |
| **EX-1** | `restfulbooker.mdx` | Die Beispieltests sind reihenfolgeabhängig — lehrt eine schlechte RF-Praxis | Entkoppeln oder Abhängigkeit explizit erklären |
| **RC-6b** | `getting_started/rpa.md:22` | "by this point, you should have run your first bot" — die Seite zeigt aber nie, wie man einen Bot startet. Vermutlich Rest eines entfernten RCC-Quickstarts. | Satz umformulieren oder Anleitung ergänzen |

> **Zu `![](vscode-robotcode.gif)` in `getting_started/rpa.md:62`:** Das Bild ist **nicht** kaputt — die Datei liegt als `docs/getting_started/vscode-robotcode.gif` direkt daneben, der relative Pfad löst korrekt auf, und der Build bestätigt das. Einziger Mangel ist der fehlende Alt-Text (siehe 6.3).

### 6.3 🟡 Niedrig — Kosmetik, Konsistenz, Lücken

- **GS-3** `testing.mdx`: pyenv-Anleitung pinnt `Python 3.10.6` (alter Patch-Release). **Nicht nur die Version hochziehen** — laut Abschnitt 8 wird der Abschnitt durch `uv python install` ersetzt, was pyenv als separates Werkzeug überflüssig macht
- **LIB-3** `browser.md:31-36`: Beispielausgabe `node v18.12.0` — Node 18 ist EOL
- **LIB-5** `requests.md:7`: Link auf `kennethreitz/requests` statt `psf/requests`
- ~~**LIB-7**~~ `overview.mdx`: ❌ **WIDERLEGT (Abschnitt 10) — bereits behoben.** `docs/040-libraries/20-overview.mdx:11-13` trägt zwei einleitende Absätze plus Verweis auf `how-to-choose`. Finding schließen, nicht bearbeiten
- **LIB-8** `database.md:98` (heute `docs/040-libraries/60-database.md:108`): ⚠️ **halb widerlegt (Abschnitt 10)** — das Paket **existiert** (PyPI `ksycopg2` 2.9.1, 2026-07-01), und es ist auch *upstream* link-los; der ganze Abschnitt ist eine byte-genaue README-Kopie. Besser als LR-21 (Upstream-Kopie beenden) fassen denn als Kingbase-Fix
- **EXT-6** `prerunmodifier.md:45-53`: Link-Labels "Testsuite"/"Testcase" — echte API-Klassen heißen `TestSuite`/`TestCase`
- **EXT-7** `non-python_library.md:70`: Linktext sagt `robot-python-test-library`, URL zeigt auf `robot-rust-test-library`. ✅ verifiziert — auf einer Seite über Rust ist vermutlich der Text falsch
- **CI-4** `azure-devops.md:43-49` (heute `docs/060-ci-and-containers/30-ci/10-azure-devops.md:58-64`): ⚠️ **teilweise widerlegt (Abschnitt 10).** `PublishBuildArtifacts@1` ist **nicht** deprecated und trägt kein Legacy-Label — MS Learn führt `@1` weiterhin als aktuelle Version; die einzige einschlägige Aussage ist eine weiche Empfehlung „for faster performance". Der Wechsel bleibt richtig, die Begründung lautet *schneller*, nicht *deprecated*. Das ernstere Problem derselben Seite ist **CC-3** (self-hosted Pool + `UsePythonVersion@0`), das dieser Befund nicht gesehen hat
- **CI-5/CI-7**: Ungepinnte bzw. veraltete Versionen (`versionSpec: '3.10'`, `image: marketsquare/robotframework-browser` implizit `:latest`)
- **CI-6** `teamcity.md`: Leerer Stub
- **RC-5** `how_to_find_library.md`: Nach Entfernen von JavaAccessBridge bleiben nur RemoteSwing/Swing/Eclipse — allesamt Swing/SWT/Jython-Ära ohne jüngere Aktivität. Braucht evtl. einen "Legacy"-Hinweis.
- **RC-8** → hochgestuft nach **IDE-1** in 6.2, siehe dort
- **RC-4**: `static/img/rflsp.png` ist jetzt unreferenziert → löschen
- **RC-7** `getting_started/rpa.md:57-64`: `<Tabs>` mit genau *einem* `<TabItem>` — sieht komisch aus
- ~~**GS-5**~~ `contribute.md`: ⚠️ **gegenstandslos geworden (Abschnitt 10).** Die zitierte Zeile existiert nicht mehr — der Beispielblock (`docs/100-about/20-contribute.md:106-111`) zeigt nur noch `sidebar_label` und `title`, und die Seite verbietet `sidebar_position` inzwischen ausdrücklich (`:148-150`). Der verbleibende Mangel am selben Block ist **SH-7**: die fünf Taxonomie-Felder fehlen im Lehrbeispiel
- **GS-6** `start-here/learning-resources.mdx`: **Dateiname und Inhalt gehen auseinander.** Der Plan (7.7) sah die Seite als „`videos.mdx` + RFCP + Manual" vor; tatsächlich enthält sie weiterhin *nur* Videos — `title: Videos and Tutorials`, `sidebar_label: Videos`, drei Video-Abschnitte. Label und Inhalt stimmen also überein, der Dateiname greift einer Erweiterung vor, die nie stattfand. **Erschwerend:** seit `what-is-robot-framework.mdx` existiert, steht der Wegweiser User Guide / RFCP / Guides bereits dort — eine zweite Fassung in `learning-resources` wäre nach dem Diátaxis-Duplikationstest (7.2) fragwürdig. **Deine Entscheidung:** entweder Seite auf `videos.mdx` zurückbenennen und bei Videos belassen, oder um RFCP/Manual erweitern und den Wegweiser in `what-is-robot-framework` auf einen Verweis eindampfen
- ~~**EX-2**~~ `examples/`: ❌ **WIDERLEGT (Abschnitt 10) — nicht mehr zutreffend.** Kein CI-Snippet, kein `python-version`, kein `3.8` mehr unter `docs/090-examples/` oder in den eingebetteten `code-examples`. Die Beispielseiten wurden neu geschrieben. **EX-4** (`${HEADLESS}` mal `false`, mal `False`) ist dagegen **bestätigt** und weiterhin vorhanden — rein kosmetisch, RF konvertiert beide Formen
- ~~**GS-4**~~ `about_us.md:48`: ❌ **WIDERLEGT (Abschnitt 10).** `adrianyorke/robotframework-cookbook` ist gepflegt — pushed 2026-01-03, `archived: false`, 248 Stars, URL 200. Kein Bitrot. Die Governance-Frage (persönliches Repo von einer Org-Site verlinkt) bleibt, das technische Risiko nicht
- **SG-1/SG-2** Style Guide: Das Variables-Kapitel ist vor RF 7 entstanden und lehrt die inzwischen unerwünschten `Set * Variable`-Keywords statt der `VAR`-Syntax; `Default Tags` (seit RF 6 deprecated) steht in den vorbildhaften Settings-Blöcken und widerspricht dem Vertical-Order-Abschnitt. **→ gehört zuerst upstream ins Style-Guide-Repo.**

---

## 7. Struktur & Didaktik: Umstrukturierungsvorschläge

> **Überarbeitet nach Community-Feedback aus der RF-Content-Architecture-Arbeit.** Drei Konzepte sind eingeflossen — **Diátaxis** (vier Zwecke von Dokumentation), **EPPO** (Every Page Is Page One) und eine **Taxonomie** als zweite Navigationsachse. Sie haben den Plan an drei Stellen geschärft und an einer **korrigiert**; beides ist unten jeweils markiert.

### 7.1 Positionierung der drei Ressourcen

Die Formulierung aus dem Feedback ist präziser als meine ursprüngliche und wird übernommen:

- Das **Manual** erklärt Verhalten und Schnittstellen von Robot Framework.
- Der **RFCP-Syllabus** definiert Lernziele und Umfang der Zertifizierung.
- Die **Guides** helfen Menschen, Robot Framework und sein Ökosystem zu **lernen und anzuwenden** — durch praktische Anleitung und Erklärung.

Der Unterschied zu meiner Fassung ist nicht kosmetisch. Ich hatte die Grenzen als *Verbote* formuliert ("darf nicht besitzen"). Diese Fassung beschreibt **Zwecke**, und daraus folgt, dass Überlappung erlaubt ist, solange der Zweck sich unterscheidet. Das ist der bessere Maßstab — siehe 7.2.

#### ❗ Korrektur: test-agnostische Sprache

Mein Vorschlag hatte Sektionen `writing-tests/` und `running-tests/`. **Das zementiert genau die Test-Zentrierung, vor der das Feedback warnt.** Projekte organisieren, Dependencies verwalten, parallel ausführen, Ergebnisse auswerten — das gilt für Tests, RPA und jede andere Automatisierung gleichermaßen. Ein RPA-Nutzer, der seine Antwort unter „Writing **Tests**" suchen soll, liest sich als Gast in fremder Dokumentation.

Die Sektionsnamen sind in 7.7 entsprechend geändert. Der Punkt reicht aber weiter als die Verzeichnisnamen: Er ist ein Schreibkriterium für jede künftige Seite, und er gehört damit in `contribute.md`.

`docs/about/about_us.md` formuliert das Leitbild übrigens schon („The rich Robot Framework ecosystem … is as important to us as the Robot Framework Core itself") — die IA ist davon weggedriftet.

### 7.2 Diátaxis: der Duplikations-Test

| Zweck | Frage des Lesers | Wer besitzt das |
|---|---|---|
| **Tutorial** | „Bring es mir bei" — Lernen durch geführte Erfahrung | **Guides** |
| **How-to** | „Hilf mir, X zu erreichen" — ein konkretes Ziel | **Guides** |
| **Explanation** | „Hilf mir, es zu verstehen" — Konzepte, Abwägungen | **Guides** |
| **Reference** | „Sag mir die Details" — präzises Nachschlagen | **Manual**, Library-Docs |

#### Was das an meinem Plan ändert

Mein bisheriger Kürzungsvorschlag hat Duplikation am **Thema** gemessen. Diátaxis misst sie am **Zweck** — und das entlarvt meine Liste als an mehreren Stellen zu scharf.

Das Beispiel aus dem Feedback bringt es auf den Punkt: *Ein Walkthrough zum Organisieren gemeinsamer Keywords in Resource Files erfüllt einen anderen Zweck als die Dokumentation der Import-Regeln. Das Thema überlappt, der Walkthrough hat trotzdem Wert.*

| Seite | Mein alter Vorschlag | Nach Diátaxis |
|---|---|---|
| `testcase_styles/bdd.mdx` | „löschen und verlinken — oder neu schreiben" | **Neu schreiben, nicht löschen.** Das ist eine *Explanation*-Seite, und die gehört den Guides. Das Problem ist nicht die Überlappung mit UG §2.2.1, sondern dass die Ausführung schwach ist: Sie erklärt generisches Given/When/Then statt der RF-spezifischen Mechanik (Prefix-Stripping, Embedded Arguments) und der Abwägung, wann man BDD-Stil *nicht* nimmt. |
| `variables.mdx` „Variable Files" | „auf 3 Zeilen kürzen" | **Bleibt richtig — aber aus dem präzisen Grund:** Die *Referenz-Wiedergabe* der drei Dateitypen geht raus. Die `$`/`@`/`&`/`%`-Erklärung mit der Bierkasten-Analogie ist *Explanation* und bleibt, weil sie so im Manual nicht existiert. |
| `testcase_styles/datadriven.mdx` | „auf ~10 Zeilen Recap kürzen" | Dito: `Test Template` als Referenz raus, der DataDriver-Teil ist *How-to* und bleibt. |
| `getting_started/rpa.md` IDE-Abschnitt | „durch Link ersetzen" | **Unverändert.** Das ist keine Zweck-, sondern eine echte Duplikation derselben Seite innerhalb der Guides. |
| `releasing_your_own_libraries.md` | „Walkthrough schreiben" | **Unverändert und jetzt besser begründet:** Packaging ist *How-to*, das Manual deckt es bewusst nicht ab. Klar Guides-Territorium. |

**Die Regel in einem Satz:** Wiederholte **Referenz** rausschneiden, **Lehre** behalten.

Damit relativiert sich auch meine Zahl von „~400 Zeilen Kürzung". Realistisch bleiben davon vielleicht 150 Zeilen echte Referenz-Wiedergabe; der Rest ist Material, das umgeschrieben statt gelöscht werden will. Das ist mehr Arbeit als Löschen, aber es ist die Arbeit, die den Guides ihren Wert gibt.

#### Wo die Guides dem RFCP das Feld überlassen

Alles aus RFCP Ch3–Ch5 (User Keywords mit Argumenten, Setups/Teardowns, Init-Files, Tags, `Skip`, IF/FOR/WHILE) — **als systematischer Kurs**. Ein einzelnes How-to oder eine Explanation zu einem dieser Themen bleibt erlaubt, wenn es einen eigenen Zweck erfüllt. Das ist die Lockerung gegenüber meiner ursprünglichen Fassung, und sie folgt direkt aus Diátaxis.

### 7.3 EPPO: jede Seite ist Seite eins

Leser kommen über Google, Slack oder einen geteilten Link **direkt auf einer Unterseite** an, nicht über die Startseite. Daraus folgt ein Kontrakt, den jede Seite erfüllen muss:

1. **Für wen** ist sie?
2. **Wozu** verhilft sie — was soll der Leser danach können oder verstehen?
3. **Wie hängt sie** mit den anderen Ressourcen zusammen?

Praktisch heißt das ein kurzer Kopfblock: was die Seite abdeckt, was sie voraussetzt (Wissen **und** Setup), wohin es weitergeht — ohne jedes Grundlagenkonzept neu zu erklären.

#### Die Spannung zum Lernpfad, und ihre Auflösung

Ein Lernpfad ist sequenziell, EPPO ist es nicht. Das ist kein Widerspruch, wenn man die Seitentypen trennt:

- **Tutorials dürfen eine Reihenfolge haben** und sagen das explizit („Teil 3 von 5, setzt Teil 2 voraus"). Die Sequenz ist dort didaktisch gewollt.
- **How-to und Explanation stehen allein.** Wer per Google auf „Parallel ausführen" landet, darf nicht erst drei Seiten zurückblättern müssen.

Der Lernpfad ist damit ein **Angebot**, keine Voraussetzung. Das ändert nichts an seiner Struktur (7.5), aber es ändert, wie die Seiten darin geschrieben sein müssen.

#### Als Review-Kriterium

Die drei Fragen sind zugleich die Checkliste für jede **bestehende** Seite. Das ist ein billiger, gut verteilbarer Arbeitsschritt: Man kann ihn pro Seite einzeln erledigen, ohne dass vorher irgendetwas umstrukturiert sein muss — und er deckt auf, welche Seiten überhaupt keinen klaren Zweck haben. Meine Vermutung für die schwächsten Kandidaten: `playground.md`, `videos.mdx`, die Reporting-Stubs.

### 7.4 Taxonomie: die zweite Navigationsachse

Der Sidebar-Baum kodiert **eine** Ordnung — bei mir den Workflow. Eine Taxonomie erlaubt daneben eine thematische: Dieselbe CI-Tutorial-Seite erscheint unter „CI" **und** im Lernpfad. Ein Dokument, zwei Wege, keine Duplikation.

| Achse | Werte | Wozu |
|---|---|---|
| **Topic** | libraries, project structure, execution, CI, reporting, extending | Thematisches Finden quer zum Baum |
| **Content type** | tutorial, how-to, explanation, reference | Macht den Diátaxis-Zweck sichtbar — für Leser *und* für Reviewer |
| **Audience** | new users, regular users, contributors | Relevanz einschätzen |
| **Status** | draft, current, deprecated | Vertrauen; beantwortet „ist das noch aktuell?" ohne Ratespiel |
| **Applicable versions** | RF-/Library-Versionen | **Für euch die wertvollste Achse:** Die 62 Findings aus Abschnitt 6 sind zum größten Teil Versionsdrift. Dieses Feld macht Alterung sichtbar, statt sie zu verstecken. |

#### Technisch ist die erste Achse kostenlos

Verifiziert im installierten Plugin: `@docusaurus/plugin-content-docs` validiert bereits `tags` im Frontmatter (`frontMatter.js`) und generiert Tag-Seiten unter `tagsBasePath: 'tags'` → `/docs/tags/…`. Für **Topic** ist also nichts zu bauen, nur zu befüllen.

Die übrigen vier sind eigene Frontmatter-Felder. Sie brauchen entweder eine kleine Theme-Komponente zur Anzeige oder — deutlich billiger — sie werden zunächst nur **gepflegt und ausgewertet**, nicht gerendert. Ein Skript, das `status: deprecated` oder veraltete `applicable_versions` auflistet, liefert schon Wert, bevor eine einzige Zeile Theme-Code existiert.

#### Pilot — durchgeführt

Fünf bewusst unterschiedliche Seiten sind klassifiziert (Pfade nach der Umstrukturierung):

| Seite | Content type | Tags |
|---|---|---|
| `start-here/install.mdx` | tutorial | installation, getting-started |
| `ci-and-containers/ci/github-actions.md` | how-to | ci, github-actions |
| `libraries/how-to-choose.md` | explanation | libraries |
| `building-a-project/project-structure.mdx` | how-to | project-structure |
| `building-a-project/style-guide.md` | reference | conventions, style-guide |

**Technisch verifiziert:** Das Frontmatter-Schema des Docs-Plugins endet auf `.unknown()` (`plugin-content-docs/lib/frontMatter.js:42`), eigene Felder brechen den Build also nicht. `tags` ist nativ validiert und erzeugt Tag-Seiten unter `/docs/tags/…` ohne Zusatzcode. Alle Frontmatter-Blöcke im Repo parsen als gültiges YAML.

#### Auswertung

**Content type trägt sofort, und zwar mehr als erwartet.** Die Klassifikation zwingt zu einer Frage, die man sonst umgeht. `github-actions.md` etwa beginnt mit „This guide explains how to set up…" — als *How-to* deklariert, ist sofort sichtbar, dass die halbe Seite erklärt, was GitHub Actions *ist*. Das ist Explanation im How-to-Gewand. Solche Befunde fallen beim Taggen nebenbei ab.

**`applicable_versions` ist die wertvollste Achse — und beweist es sofort.** Drei der fünf Pilotseiten tragen dort einen konkreten Drift-Vermerk:

- `install.mdx` — RF-5.x-Beispielausgaben, Python 3.10.6 gepinnt (GS-2, GS-3)
- `github-actions.md` — `robotframework==4.1.3`, `actions/checkout@v3` (RC-2)
- `style-guide.md` — entstand vor der RF-7-`VAR`-Syntax (SG-1, SG-2)

Damit ist die Alterung **im Dokument selbst** sichtbar, statt nur in diesem Review. Das ist der Unterschied zwischen einer Fundliste, die verfällt, und einem Feld, das beim nächsten Lesen der Seite ins Auge springt.

**`style_guide.md` war der erwartete Grenzfall — und die Taxonomie hält ihn aus.** Es ist *Reference*, und Referenz gehört laut 7.2 zum Manual. Es liegt hier trotzdem richtig, weil das Manual Konventionen bewusst nicht normiert. Die Klassifikation macht die Ausnahme sichtbar, statt sie zu verschleiern — genau das, was ein Metadatenfeld leisten soll.

**`audience` bleibt der schwächste Kandidat**, wie vermutet. Bei `project-structure.mdx` war „new-users" oder „regular-users" eine Münzwurf-Entscheidung; die Seite ist für jemanden mit erstem Projekt gedacht, was in beide Kategorien fällt. Die Achse beschreibt eher den Leser als die Seite — und veraltet deshalb mit dem Leser, nicht mit dem Inhalt.

**Empfehlung:** `tags`, `content_type` und `applicable_versions` ausrollen. `status` mitnehmen, weil es billig ist und bei Seiten wie `ci-and-containers/playground.md` (Dienst eingestellt, CI-2) sofort trägt. `audience` weglassen, bis ein konkreter Anwendungsfall dafür auftaucht.

**Nächster Schritt für `applicable_versions`:** Das Feld ist nur so gut wie seine Pflege. Ein CI-Job, der die dort genannten Versionen gegen die aktuellen PyPI-Releases prüft, macht aus der Notiz eine Prüfung — das ist der offene Punkt aus 7.10.

### 7.5 Der Lernpfad — als Angebot, nicht als Voraussetzung

Sechs Ebenen. Die zentrale These bleibt: **Ebene 2 ist nicht die Aufgabe dieser Seite** — sie ist der Übergabepunkt an RFCP und Manual, und die Guides sollten diese Übergabe laut und explizit machen, statt sie halb abzudecken.

| Ebene | Inhalt | Status |
|---|---|---|
| **0 — Orientierung** (5 Min) | „Ist RF das Richtige für mich? Test, RPA oder anderes?" | ❌ **Fehlt.** `index.mdx` ist eine Wand aus 26 Karten ohne Reihenfolgesignal |
| **1 — Anfänger: etwas zum Laufen bringen** (60 Min) | Install, IDE, erste Automatisierung | ✅ vorhanden … **außer**: ❌ **„Ausführen und Ergebnisse lesen" fehlt komplett** — das größte Loch der Seite |
| **2 — Die Sprache lernen** (Tage) | Übergabe-Ebene | Guides besitzen hier den Wegweiser, nicht den Kurs |
| **3 — Praktiker: ein echtes Projekt** | Projektstruktur, Dependencies, Style, Linting | Teilweise — und **falsch einsortiert** (7.6) |
| **4 — Skalieren** | Parallel, Rerun, CI, Reporting | ✅ vorhanden, aber als Top-Level-Waisen |
| **5 — Erweitern** | Custom Libraries, Listener, API | ✅ vorhanden |

Nach EPPO (7.3) gilt: Ebene 1 darf als Tutorial-Sequenz geschrieben sein und ihre Reihenfolge benennen. Die Ebenen 3–5 bestehen aus How-tos und Explanations, die **einzeln** funktionieren müssen.

### 7.6 Falsch einsortierte Seiten

Unverändert gültig — das war Baum-Mechanik, die vom Feedback nicht berührt wird.

| Seite | Aktuell | Sollte sein | Warum |
|---|---|---|---|
| `examples/project_structure.mdx` (457 Z.) | unter „Examples" | **Ebene 3, Praktiker** | Das ist kein Beispiel, sondern *die* maßgebliche How-to-Seite zu `--pythonpath`, `${CURDIR}`, `PYTHONPATH` und Resource-File-Auflösung. Sie unter „Examples" zu begraben ist der Grund, warum die Frage ständig in Slack gestellt wird. |
| `testing.mdx` Poetry-Abschnitt | Ebene 1, allererste Seite | **Ebene 3, eigene Seite** | Dependency-Management ist ein Ebene-3-Thema mitten in der Anfängerseite. Beim Verschieben inhaltlich auf uv umstellen (Abschnitt 8) |
| `testing.mdx` pyenv-Abschnitt | Ebene 1, Install-Seite | **bleibt Ebene 1, aber ersetzt** | `uv python install` löst Python-Installation *und* Dependencies in einem Werkzeug (Abschnitt 8) |
| `style_guide.md` | Top-Level, `position: 5` | Ebene-3-Sektion | Richtige *Ebene*, falscher *Ort* — konkurriert visuell mit 6-Zeilen-Seiten, obwohl es 2015 Zeilen hat |
| `parsing_results.md` | Top-Level-Waise | **Ebene 5, Extending** | `ResultVisitor`/RF-API-Thema. `index.mdx` kartet es bereits unter „Custom Libraries and APIs" — der Sidebar widerspricht der Startseite |
| `parallel.mdx`, `flaky_tests.md` | Top-Level-Waisen | **Ebene 4** | `flaky_tests.md` hat außerdem `sidebar_label: Re-Execute failed tests` — Dateiname und Label passen nicht zusammen |
| `variables.mdx` | Top-Level-Waise | **Ebene 2** | |
| `playground.md` | Peer der CI-Sektion | Kind von `docker.md` | Eine Kuriosität, kein Peer |
| `about/` | **Position 1 — erster Eintrag** | **Letzter** | |

### 7.7 Informationsarchitektur — test-agnostisch benannt

Neun Sektionen in der Reihenfolge des Lernpfads. **Gegenüber der ersten Fassung umbenannt:** `writing-tests/` → `authoring/`, `running-tests/` → `execution/` (Begründung in 7.1).

```
docs/
├── index.mdx                                   (Pfad unverändert; als *Weg* schreiben, nicht als Kartenwand)
│
├── start-here/                                 "Start Here"              [Ebene 0-1]
│   ├── what-is-robot-framework.mdx             NEU — Orientierung + Test/RPA-Gabelung
│   │                                                 + expliziter Wegweiser Manual / RFCP / Guides
│   ├── install.mdx                             ← getting_started/testing.mdx (ohne Poetry;
│   │                                                 pyenv → uv python install, s. Abschnitt 8)
│   ├── set-up-your-ide.mdx                     ← getting_started/ide.mdx
│   ├── your-first-suite.mdx                    ← getting_started/how_to_write_rf.mdx
│   ├── run-and-read-results.mdx                NEU — robot-CLI, Exit Codes, log.html/report.html
│   ├── rpa-with-robot-framework.mdx            ← getting_started/rpa.md (IDE-Teil gelöscht)
│   └── learning-resources.mdx                  ← getting_started/videos.mdx + RFCP + Manual
│
├── authoring/                                  "Automatisierung schreiben" [Ebene 2]
│   ├── variables.mdx                           ← variables.mdx (Referenzteil gekürzt, s. 7.2)
│   ├── data-driven.mdx                         ← testcase_styles/datadriven.mdx
│   └── bdd-style.mdx                           ← testcase_styles/bdd.mdx (als Explanation neu schreiben)
│
├── building-a-project/                         "Ein echtes Projekt"        [Ebene 3]
│   ├── project-structure.mdx                   ← examples/project_structure.mdx
│   ├── dependency-management.mdx               NEU ← Poetry-Teil, auf uv umgestellt
│   ├── style-guide.md                          ← style_guide.md
│   ├── linting-and-formatting.mdx              NEU — Robocop, Robotidy, pre-commit
│   ├── tags-and-selection.mdx                  NEU
│   ├── configuration-and-environments.mdx      NEU
│   └── documenting-keywords.mdx                NEU — Docstrings + Libdoc
│
├── libraries/                                  ← different_libraries/
│   └── (bestehende Seiten)
│       ✗ selenium-to-browser-migration.mdx     GESTRICHEN (Entscheidung 2026-09-13)
│       ✗ locator-strategies.mdx                GESTRICHEN (Entscheidung 2026-09-13)
│
├── execution/                                  "Ausführen & Skalieren"     [Ebene 4]
│   ├── command-line.mdx                        NEU
│   ├── parallel-execution.mdx                  ← parallel.mdx
│   ├── rerunning-failed.md                     ← flaky_tests.md (umbenannt passend zum Label)
│   └── debugging-and-troubleshooting.mdx       NEU
│
├── ci-and-containers/                          ← using_rf_in_ci_systems/ (playground unter docker)
├── reporting/                                  ← reporting_test_results/ + NEU overview.mdx
├── extending/                                  ← extending_robot_framework/ (eine Ebene flacher)
│   └── parsing-results.md                      ← parsing_results.md
├── examples/                                   (project_structure zieht weg)
└── about/                                      [zuletzt] + Abgrenzungs- und Sprachregel in contribute.md
```

**Offene Benennungsfrage:** `your-first-suite.mdx` ist ein Kompromiss. RF nennt es je nach Kontext *test* oder *task*; ein wirklich neutraler Name („your-first-robot-file") ist umständlich. Das ist eine Entscheidung, die ihr als Community treffen solltet — sie betrifft nur diese eine Datei, aber sie ist symbolisch.

**Fehlende Seiten, nach Wert sortiert:** (1) `run-and-read-results`, (2) `linting-and-formatting`, ~~(3) `locator-strategies`~~, (4) `command-line`, (5) `tags-and-selection`, ~~(6) `selenium-to-browser-migration`~~, (7) `what-is-robot-framework`, (8) `configuration-and-environments`, (9) `debugging-and-troubleshooting`, (10) `documenting-keywords`.

> **Entscheidung 2026-09-13 — die beiden Web-Locator-Seiten entfallen.** René: *„lass die weg"* (Migration) / *„lass die locator weg"*. Die Rangliste bleibt unverändert stehen, damit nachvollziehbar ist, dass `locator-strategies` ursprünglich auf Platz 3 stand und bewusst gestrichen wurde, nicht vergessen.
>
> Kontext zur Entscheidung: „locator" kam im gesamten `docs/`-Baum **kein einziges Mal** vor, `selenium.md` und `browser.md` sind 60-Zeilen-Installations-Stubs. Die inhaltliche Lücke bleibt also bestehen — sie wird nur nicht von den Guides geschlossen. Wer sie später doch angehen will: keine der beiden Web-Libraries war lokal lauffähig installiert (unter `site-packages/Browser/` liegt nur ein übriggebliebenes Log-Verzeichnis, das `find_spec` fälschlich als Paket meldet), Locator-Verhalten lässt sich also nur mit frischer venv + `rfbrowser init` belegen. Für die Migrationsrichtung existiert Werkzeug **nur** für SeleniumLibrary → Browser (`robotframework-browser-migration`: `SeleniumStats` zählt genutzte SL-Keywords aus, `SeleniumLibraryToBrowser` deckt ~80 % davon auf Browser-Basis ab).

**Sonderfall `dependency-management.mdx`:** steht nicht in dieser Rangliste, weil der Inhalt existiert (Poetry-Abschnitt) und nur verschoben *und* auf uv umgestellt wird. Durch die Festlegung in Abschnitt 8 ist sie die am weitesten vorbereitete Seite des Plans. Gleiches gilt für den Packaging-Teil von `releasing_your_own_libraries.md`. Beide sind unabhängig von jeder Verschiebung umsetzbar.

### 7.8 Sidebar-Strategie: handkuratiert, plus Tag-Navigation

**Empfehlung: expliziter Sidebar statt Autogenerierung** — explizit auf den oberen zwei Ebenen, `{type: 'autogenerated'}` in den blattlastigen Sektionen (`libraries`, `ci-and-containers`, `reporting`, `examples`).

Begründung:

- **Das Versagen ist messbar:** Reihenfolge lebt in 11 `_category_.json`/Frontmatter-Stellen, Position 5 ist dreifach belegt, zwei Kategorien haben gar keine, und `about` steht auf 1. Autogenerierung *verursacht* das nicht, macht es aber unsichtbar — niemand sieht im PR die resultierende Gesamtreihenfolge.
- **Ein Lernpfad ist eine redaktionelle Aussage.** Die gehört in eine reviewbare Datei, nicht rekonstruiert aus 50 Frontmatter-Blöcken.
- **Nur ein expliziter Sidebar kann `type: 'link'`-Einträge tragen.** Das ist der beste Mechanismus für die Abgrenzung aus 7.1: Manual und RFCP-Syllabus *in den Sidebar* setzen, genau an der Stelle der Reise, wo der Leser sie braucht. Autogenerierung kann das nicht.
- **Kosten:** Eine neue Doku ohne Sidebar-Eintrag erzeugt eine Warnung und fehlt in der Navigation. Deshalb bleiben die Blatt-Sektionen autogeneriert — wer eine Library- oder CI-Seite ergänzt, braucht keine `sidebars.js`-Änderung.

**Neu durch die Taxonomie:** Der Baum ist damit nicht mehr die einzige Navigation. `/docs/tags/…` entsteht automatisch aus dem `tags`-Frontmatter und bietet den thematischen Zugang parallel zum Workflow-Zugang. Der Sidebar muss also **nicht** jedes Thema abbilden — das entlastet ihn und rechtfertigt die flachere Struktur oben.

Sobald der Sidebar explizit ist: **alle `sidebar_position`-Felder und alle `position`-Felder in `_category_.json` löschen**, sonst gibt es wieder zwei Quellen der Wahrheit.

### 7.9 Migrationsplan

`onBrokenLinks: 'throw'` ist gesetzt, interne Brüche lassen den Build also scheitern. Das ist das Sicherheitsnetz für den Großteil.

> ⚠️ **Was der Build-Checker NICHT sieht — vor jedem Verschieben von Hand prüfen:**
> - `src/components/Grid/ExampleGrid.js` baut hrefs aus einem `localpage`-Feld mit **nackten relativen Werten** (`"todo"`, `"insurance"`, …) als rohe `<a href>` in gridjs-HTML — für Docusaurus unsichtbar. Zieht `examples/` um, bricht die Tabelle **lautlos**.
> - Deep Anchors, insbesondere `how_to_write_rf.mdx` → `../style_guide.md#horizontal-spacing`.
> - Die ~26 `<Card to="/docs/...">`-Links in `index.mdx` — **ungeprüft**, ob der Checker die custom `HomepageCard`-Props erfasst.

**Phase 0 — Null URL-Änderung.**
1. `docs/about/_category_.json`: `position: 1` → `90`. Behebt den sichtbarsten Defekt.
2. `reporting_test_results` und `testcase_styles` explizite Positionen geben; die drei `position: 5`-Kollisionen auflösen.
3. `@docusaurus/plugin-client-redirects` hinzufügen, mit leerem `redirects: []` registrieren.
4. `sidebars.js` in einen expliziten Sidebar überführen, **der die heutige Reihenfolge exakt reproduziert** — reines Refactoring, vorher/nachher bauen und diffen.
5. Duplizierten IDE-Abschnitt aus `getting_started/rpa.md` löschen; stale `description` fixen.
6. **Abgrenzungsregel (7.1), Diátaxis-Zwecke (7.2) und die Test-Agnostik-Regel in `contribute.md` schreiben.** Das ist der billigste Schritt mit der längsten Wirkung: Er greift bei jedem künftigen PR.

**Phase 0.5 — Taxonomie-Pilot. ✅ erledigt.** Fünf Seiten klassifiziert und ausgewertet (siehe 7.4). Ergebnis: `tags`, `content_type`, `applicable_versions` und `status` ausrollen, `audience` weglassen.

**Phase 1 — Die fünf Waisen einsortieren. ✅ erledigt, dann von Phase 3 überholt.** Drei Waisen wanderten mit `slug:` bei erhaltenen URLs; die Slugs sind beim Wegfall der URL-Anforderung wieder entfernt worden.
Dateien gemäß 7.6 verschieben, auf jeder ein absolutes `slug:` setzen, das die alte URL erhält:
```yaml
# docs/building-a-project/style-guide.md
slug: /style_guide
```
Ergebnis: Sidebar und Dateibaum saniert, **keine URL ändert sich**. Höchster Wert bei geringstem Risiko. Im selben PR die relativen hrefs in `ExampleGrid.js` auf absolute `/docs/...` umstellen.

**Phase 2 — EPPO-Durchgang. ✅ erledigt.** Alle 50 Seiten gegen die drei Fragen aus 7.3 geprüft, mit sieben parallelen Agenten (je eine Sektion, exklusive Dateizuständigkeit). Ergebnis: 49/50 Seiten tragen jetzt `description`, `tags`, `content_type`, `status` und `applicable_versions`; jede hat eine Eröffnung, die Zielgruppe und Nutzen benennt, Voraussetzungen wo real, und Weiterführung am Ende. Ausnahme ist `libraries/rpa-framework.md`, das der anstehenden Entfernungsentscheidung unterliegt.

Die Verteilung ist selbst ein Befund: **34 How-to, 8 Explanation, 4 Reference, nur 3 Tutorial**. Für eine Seite, deren Zweck „lernen und anwenden" ist, fehlt die Tutorial-Ebene fast vollständig — das deckt sich mit dem Loch bei Ebene 1 (7.5). Und **7 Seiten sind ehrlich `draft` oder `deprecated`**, was vorher nirgends sichtbar war.

**Phase 3 — Sektionen umbenennen. ✅ erledigt.** Der Auslöser war die Klarstellung, dass die Kapitel-URLs *nicht* stabil bleiben müssen. Damit entfielen `@docusaurus/plugin-client-redirects`, die `slug:`-Ausnahmen und die gesamte Redirect-Abwägung — Phase 1 und 3 fielen in einen Durchgang zusammen.

Umgesetzt: 40 Dateien in die neun Sektionen aus 7.7 verschoben (alle per `git mv`, Historie erhalten), `testcase_styles/` in `authoring/` aufgelöst, `listeners_prerun_api/` eine Ebene flacher gezogen, `sidebars.js` neu geschrieben, sämtliche internen Links nachgezogen. Die IA lag dabei als **eine Datentabelle** vor, aus der Verschiebungen *und* Link-Ersetzungen abgeleitet wurden — so konnten die beiden nicht auseinanderlaufen.

Nebenbei entfernt: vier unreferenzierte GIFs (9,2 MB) und `libraries.table.js`, die schon vor der Umstrukturierung tot war.

**Phase 4 — Die fehlenden Seiten schreiben. 🔶 7 von 8 geschrieben** (ursprünglich 10 geplant, zwei am 2026-09-13 gestrichen).

Geschrieben: `start-here/run-and-read-results.mdx` (Tutorial), `execution/command-line.mdx` (How-to), `building-a-project/linting-and-formatting.mdx`, `building-a-project/dependency-management.mdx`. Der Poetry-Abschnitt ist dabei aus `start-here/install.mdx` herausgelöst worden (−136 Zeilen).

Zweite Staffel (alle vier gegen RF 7.4.2 **durch Ausführen** verifiziert, nicht aus dem Gedächtnis geschrieben): `building-a-project/tags-and-selection.mdx` (204 Z.), `building-a-project/documenting-keywords.mdx` (270 Z.), `building-a-project/configuration-and-environments.mdx` (258 Z.), `execution/debugging-and-troubleshooting.mdx` (354 Z.). Zusätzlich aufgeteilt: `getting_started/ide.mdx` → `start-here/editors/{index,vscode,pycharm}.mdx` (siehe **IDE-1** in 6.2 für die dabei übernommenen Altlasten).

Zwei Befunde aus dieser Phase:

- **Der Plan selbst war veraltet.** Er nannte „Robocop, Robotidy" als zwei Werkzeuge. Verifiziert: Robocop 9.0.0 (2026-08-26) beschreibt sich als „static code analysis tool **and code formatter**" mit den Kommandos `robocop check` und `robocop format`; Robotidy ist einverleibt und seit Juli 2025 still. Die Seite wäre ab Tag eins falsch gewesen.
- **Die User-Guide-Seite ist für automatisches Abrufen zu groß** — WebFetch schneidet sie vor den Abschnitten zu Return Codes und Rebot ab. Der Agent hat deshalb gegen das lokal installierte RF 7.4.2 verifiziert, durch Ausführen. Ergebnis u.a.: `robot --version` **und** `--help` liefern Exit Code 251; `rebot` kennt **kein** 253, anders als `robot`; `--merge` verweigert Outputs mit unterschiedlicher Root-Suite.

**Aus der zweiten Staffel gegengeprüft (ich selbst, nicht der schreibende Agent) — Verhalten, das der Intuition widerspricht und deshalb auf den Seiten explizit steht:**

| Nachgemessen | Ergebnis |
| --- | --- |
| Wiederholtes `--variable` vs. `--variablefile` | `-v` → **letzter** gewinnt, `-V` → **erster** gewinnt. Kontrolltest mit umgekehrter Reihenfolge bestätigt. `-V base.yaml -V override.yaml` überschreibt also *nicht* |
| `--variable A=wert` | wird **still verschluckt**, rc=0. Nur `:` trennt |
| `*** Variables ***` vs. `Variables`-Import derselben Datei | Sektion gewinnt — ein Default überschreibt lautlos die importierte Konfiguration |
| `--include smokeANDfastORslow` | zieht den nur-`slow`-Test mit: wird als `(smoke AND fast) OR slow` gelesen, **Klammern gibt es nicht** |
| `--include CANNOT-RUN` | matcht **nichts** — das große `NOT` darin wird als Operator gelesen. `cannot-run` funktioniert |
| `--exitonfailure` bei 3 Tests / 1 echtem Fehler | rc=**3**, nicht 1: die nicht gelaufenen Tests werden als FAIL gezählt |
| Fehlgeschlagener Library-Import **ohne** `--exitonerror` | `[ ERROR ]` auf der Konsole, Suite **PASS**, **rc=0** → ein CI-Job meldet grün. Mit `--exitonerror`: rc=1. **Praktisch die wichtigste Falle der ganzen Staffel** |
| Einfache vs. doppelte Backticks in `[Documentation]` | einfache = **Keyword-Link** (`<a class="name">`, bei Tippfehlern stillschweigend wirkungsloses `<span>`), Code braucht `` ``doppelte`` ``. Meine eigene Vorgabe an den Agenten war hier falsch |
| `libdoc -F MARKDOWN` | existiert in 7.4.2 **nicht** — null Treffer für „markdown" im installierten Paket. Steht als verifizierter Negativbefund auf der Seite |

`locator-strategies` und `selenium-to-browser-migration` sind am 2026-09-13 **gestrichen** worden (Begründung und Kontext in 7.7). Damit schrumpft Phase 4 von 10 auf 8 geplante Seiten.

Offen bleibt: `what-is-robot-framework` — plus der Packaging-Walkthrough in `extending/custom-libraries/releasing_your_own_libraries.md` (**EXT-8**).

**Zwei Untertreibungen in `execution/command-line.mdx`** (gefunden, nicht gefixt): `--exitonfailure` ist als „stops the run as soon as anything fails" beschrieben, ohne den aufgeblähten Exitcode; `--exitonerror` ohne den Hinweis, dass der Lauf ohne das Flag grün bleibt. Außerdem nennt die Seite nur Python- und YAML-Variablendateien — JSON geht seit RF 6.1 auch.

**Phase 5 — Referenz-Wiedergabe zurückschneiden** (7.2). Bewusst zuletzt: Inhalt kürzen zieht die meisten Einwände, und es lässt sich leichter argumentieren, sobald die IA die Arbeitsteilung sichtbar macht — und sobald der Content-type-Tag jeder Seite ihren Zweck ausweist.

### 7.10 Offene Punkte aus dem Feedback

1. **„Many's tutorial"** — im Feedback als Kandidat genannt, auf den verlinkt oder dessen Inhalt adaptiert werden könnte, bei vermiedener Doppelpflege. Ich kenne das Material nicht und kann es nicht einordnen. Sobald klar ist, worum es geht, lässt es sich über Content type und Topic einsortieren und die Verlinken-vs-Adaptieren-Frage sauber entscheiden.
2. **Wer pflegt `applicable_versions`?** Die Achse ist die wertvollste und zugleich die einzige, die aktiv veraltet. Ohne einen Automatismus (CI-Prüfung gegen aktuelle Releases) wird sie nach einem Jahr genauso unzuverlässig wie die Inhalte, die sie beschreiben soll.
3. **Benennung `your-first-suite.mdx`** (7.7) — Community-Entscheidung.
4. **Grenzfall `style_guide.md`** in der Diátaxis-Klassifikation (7.4) — der Pilot soll das klären.

---

## 8. Festgelegte Richtung: Python-Tooling für RF-Projekte

> **Status:** Richtungsentscheidung, dokumentiert — **noch nicht umgesetzt.** Keine Doku-Datei wurde dafür geändert. Sie ist die inhaltliche Vorentscheidung hinter mehreren Seiten der IA in Abschnitt 7.7.

Die Guides empfehlen an mehreren Stellen Python-Tooling (pyenv, Poetry, `pip install -r requirements.txt`, `setup.py`-Packaging in Videos). Diese Empfehlungen sind uneinheitlich und teils überholt. Festgelegte Linie für alle künftigen Doku-Änderungen:

**Grundsatz: Zwei unabhängige Achsen, die die aktuelle Doku vermischt.**
Dependency-/Environment-Management (uv, Poetry, pip-tools) und Build-Backend (hatchling, flit-core, setuptools, `uv_build`) sind getrennte Entscheidungen. Poetry deckt beides ab, was die Vermischung historisch begünstigt hat.

**Die wichtigste Konsequenz: Die meisten RF-Projekte brauchen gar kein Build-Backend.** Ein Testautomatisierungsprojekt ist eine Anwendung, kein Paket — es wird nicht auf PyPI veröffentlicht. `[build-system]` entfällt ersatzlos, und die Frage flit-vs-hatchling stellt sich nicht. Verifiziert: `uv init --no-package` erzeugt keine `[build-system]`-Sektion, `uv add robotframework` + `uv run robot` funktioniert ohne jedes Backend.

| Projekttyp | Dependencies / Environment | Build-Backend |
|---|---|---|
| **RF-Testprojekt** (der Normalfall) | `pyproject.toml` + **uv** + `uv.lock`, Dev-Tools in PEP-735 `[dependency-groups]` | **keins** |
| **RF-Library für PyPI** | dito | **hatchling** |
| Library mit kompilierten Anteilen | dito | maturin (Rust) / scikit-build-core / meson-python |

**Begründung uv** (Sachgründe, nicht Verbreitung):
- Ein Werkzeug ersetzt pyenv + venv + pip + pip-tools + pipx + twine. Weniger bewegliche Teile = weniger Fehlermodi in CI und beim Onboarding.
- **Plattformübergreifender Lockfile:** Eine `uv.lock` löst für alle Plattformen und Python-Versionen gleichzeitig auf. Für RF konkret relevant, weil Entwicklung typischerweise auf Windows und CI auf Linux läuft.
- **Für RF besonders wichtig:** Browser Library ist an eine Playwright-Version gekoppelt. Ohne Lockfile driftet das zwischen Entwickler-Maschine und CI auseinander — eine der häufigsten Ursachen für „läuft lokal, failt in CI".
- Standards statt proprietär: PEP 621 `[project]`, PEP 735 `[dependency-groups]`.
- Kein Lock-in: `uv export --format pylock.toml` (PEP 751) und `--format cyclonedx1.5` (SBOM) — beides verifiziert.

**Begründung hatchling für publizierte Libraries:** RF-Libraries liefern fast immer Nicht-Python-Payload aus (`.robot`-Resource-Files, JSON-Schemas, teils Binaries) und ziehen die Version fast immer dynamisch aus `__version__` oder Git-Tag. Genau dort brauchen minimale Backends Workarounds.

**Explizit nicht empfohlen:**
- **flit** — seine Nische (bewusst minimal, ein Modul, rein Python) wird von `uv_build` besser besetzt, wenn ohnehin uv im Einsatz ist. Es gibt heute keinen Fall, in dem flit die beste Wahl ist.
- **Poetry für neue Projekte** — nicht tot (2.4.2, aktiv gepflegt) und seit 2.0 mit PEP-621-Unterstützung, aber kein Grund mehr, neu damit anzufangen. Bestehende Poetry-Projekte sind kein Notfall.
- **Projektgröße als Kriterium** — „flit für normal, hatchling für groß" ist die falsche Achse. Das Kriterium ist der Bedarf an Build-Hooks, nicht die Größe. Und da hatchling im einfachen Fall nichts kostet, entfällt die Verzweigung: eine Entscheidungsachse weniger.

**Offene Punkte:**
- Der genaue Funktionsumfang von `uv_build` bei Datendateien ist ungeprüft. Für die Doku irrelevant (dort wird hatchling empfohlen), relevant nur, falls eine konkrete Library darauf umgestellt werden soll.
- `uv.lock` ist nicht das standardisierte Format — PEP 751 `pylock.toml` ist es. uv exportiert dorthin, arbeitet nativ aber mit dem eigenen.
- Astral ist VC-finanziert. Tools sind Apache/MIT-lizenziert, ein Fork wäre also möglich — für ein Foundation-nahes Projekt trotzdem eine legitime Governance-Frage.

**Betroffene Doku-Stellen** (Umsetzung offen):

| Stelle | Heute | Künftig |
|---|---|---|
| `testing.mdx` Z. 528–658 | Poetry-Abschnitt in der Anfängerseite | → `building-a-project/dependency-management.mdx`, uv primär, Poetry als „falls ihr es schon nutzt" |
| `testing.mdx` pyenv-Abschnitt (Finding **GS-3**) | pyenv mit gepinntem `Python 3.10.6` | → `uv python install` — ersetzt pyenv, statt nur die Versionsnummer hochzuziehen |
| `releasing_your_own_libraries.md` (Finding **EXT-8**) | drei RoboCon-Videos von 2021/22, null Text | → hatchling + `uv build` + `uv publish` mit PyPI Trusted Publishing (OIDC statt API-Token) |
| CI-Beispiele (`ci/*.md`, Finding **RC-2**) | `pip install -r requirements.txt` | → `uv sync --frozen` |

---

## 9. Offene Entscheidungen für dich

1. **`docs/different_libraries/rpa.md`** — löschen oder vendor-neutral neu schreiben? (Abschnitt 3.3; meine Empfehlung: neu schreiben, hält die URL am Leben)
2. **PlatynUI als Empfehlung?** Es ist pre-1.0 und upstream selbst sagt "noch nicht für Produktion empfohlen". Aktuell als *eine* Option neben FlaUI/Sikuli/ImageHorizon gelistet. Rausnehmen, wenn dir das zu früh ist.
3. **`surge.sh` in `how_to_write_rf.mdx`** — deine unkommittierte Änderung stellt dort *einen* Embed auf `robotframework.surge.sh` um, während die anderen 14 auf `robotframework.org` zeigen. Da `robotframework.org/embed` nachweislich funktioniert: war das ein Test, oder soll die Doku dorthin wandern? Aktuell ist es eine Inkonsistenz. Ich habe deine Änderung unangetastet gelassen.
4. **Style Guide splitten oder nicht?** Meine Empfehlung ist klar: nicht splitten, stattdessen `toc_max_heading_level: 4`. Der vollständige Split-Plan liegt aber bereit, falls du anders entscheidest.
5. **Wie viel URL-Bruch ist akzeptabel?** Phase 1 allein (null Bruch) behebt bereits den Großteil der *strukturellen* Beschwerde. Phase 2 kauft saubere URLs für den Preis von 40 Redirects. Nach Phase 1 + 3 aufzuhören ist eine völlig verteidigbare Position.
6. **Ist der RFCP-Syllabus eine stabile Abhängigkeit?** Die Empfehlung in 7.1 übergibt das Sprachlernen an RFCP. Falls dessen Prüfungs-Zuschnitt ihn zu einer schlechten Leseerfahrung macht, müssten die Guides doch einen "Syntax lernen"-Track besitzen.
7. **Wie weit ist das User-Guide-Rewrite, und überleben die Anchors?** Jede "durch Querverweis ersetzen"-Empfehlung erzeugt eine Abhängigkeit von UG-Anchor-Stabilität. Ändert das Rewrite die Section-IDs, brechen ~15 neue Deep Links gleichzeitig. Lohnt eine Absprache über eine Linking-Konvention (nur auf Kapitelebene verlinken?).
8. **Sind die Reporting-Stubs (10–46 Zeilen) zum Wachsen gedacht** oder sollen sie ein Link-Verzeichnis bleiben? Davon hängt ab, ob `reporting/` eine Sektion verdient oder in eine Seite mit fünf Unterabschnitten kollabieren sollte.

---

## 10. Prüfdurchgang 2026-09-13

Nach Abschluss der Phasen 3 und 4 ist der gesamte Doku-Baum ein zweites Mal geprüft worden — diesmal nicht lesend, sondern **ausführend**: sechs parallele Audit-Agenten mit exklusiver Sektions-Zuständigkeit, jeder mit der Auflage, jede Codezeile, jedes Kommando und jede Versionsangabe gegen Robot Framework 7.4.2 (Python 3.12.8, macOS) tatsächlich laufen zu lassen, statt sie zu bewerten. Ergebnis: **24 🔴, 48 🟠, 75 🟡** über 63 Doku-Seiten plus 23 Blog-Posts. Jeder 🔴-Befund ist mit Kommando, Exit Code und Fehlertext belegt; die zwei Ausnahmen (**SH-4** braucht ein Debian/Ubuntu-System, **LR-1** einen Appium-Server) sind ausdrücklich als hergeleitet gekennzeichnet.

Der wichtigste Einzelbefund ist eine Klasse, nicht ein Fall: **fünf der 24 🔴 scheitern still** — grüner Lauf, Exit Code 0, und trotzdem passiert nichts von dem, was die Seite verspricht. Ein aus `30-linting-and-formatting.mdx` gebautes Robocop-Gate kann wegen `select = ["all"]` (klein geschrieben) buchstäblich nie fehlschlagen; das zentrale Suite-Setup-Beispiel der Parallel-Seite nutzt Settings, die es nicht gibt, und meldet PASS; das `docker run`-Beispiel schreibt in einen nicht gemounteten Pfad. Diese Fälle sind gefährlicher als jeder laute Fehler, weil weder Leser noch CI etwas bemerkt.

Der Durchgang hat außerdem **Alt-Befunde abgeräumt**: `EXT-4`, `LIB-7`, `EX-2` und `GS-4` sind widerlegt, `CI-4` und `LIB-8` teilweise, `GS-5` ist durch die Umstrukturierung gegenstandslos geworden — alle sieben sind oben in §6.1–6.3 entsprechend markiert und dürfen **nicht** „repariert" werden. `EXT-3` ist real, aber falsch diagnostiziert: das überzählige `self` zu entfernen behebt gar nichts.

Alle Pfad- und Zeilenangaben der sechs Detailberichte sind nach der Sidebar-Umstellung **am Inhalt neu lokalisiert** worden, nicht hochgerechnet. Der Versatz ist nicht einheitlich — `20-install.mdx` und die vier CI-Systemseiten haben keine Zeile verloren, `10-docker.md` regional −1 bzw. −2.

| Sektion | 🔴 | 🟠 | 🟡 |
|---|---:|---:|---:|
| `docs/010-start-here/` + `docs/100-about/` | 4 | 6 | 15 |
| `docs/020-authoring/` + `docs/030-building-a-project/` | 6 | 10 | 10 |
| `docs/040-libraries/` + `docs/070-reporting/` | 4 | 8 | 12 |
| `docs/050-execution/` + `docs/090-examples/` | 3 | 6 | 16 |
| `docs/060-ci-and-containers/` | 3 | 9 | 8 |
| `docs/080-extending/` + `blog/` | 4 | 9 | 14 |
| **Gesamt** | **24** | **48** | **75** |

### 10.1 🔴 Hoch — still scheiternd (grüner Lauf, Exit Code 0)

| ID | Datei:Zeile | Befund | Beleg | Vorschlag |
|---|---|---|---|---|
| **AP-1** | `docs/030-building-a-project/30-linting-and-formatting.mdx:68-70` | `[tool.robocop.lint] select = ["all"]` matcht in Robocop 9.0.0 **keine einzige Rule**. Robocop lintet nichts, meldet `No issues found` und **exit 0** — ein aus dieser Seite gebautes CI-Gate kann nie fehlschlagen. Der magische Wert ist groß geschrieben: `ALL`. | Mit der Seiten-Config: `Option value 'all' from '--select' did not match with any rule name or id.` / `No issues found.` **RC=0**. Ohne Config: `Found 3 issues.` **RC=1**. Quelle: `robocop/linter/rules_list.py:20 → ALL = "ALL"`. | `select = ["ALL"]` — oder `select` ganz weglassen. |
| **EE-1** | `docs/050-execution/20-parallel-execution.mdx:205-206`, Prosa `:201`, `:224-225` | `Test Suite Setup` / `Test Suite Teardown` **sind keine Robot-Framework-Settings**. Es ist das zentrale Beispiel der Seite — und es ist wirkungslos. | Wörtlich ausgeführt: `[ ERROR ] … Non-existing setting 'Test Suite Setup'.` / `Did you mean: Suite Teardown`, danach `1 test, 1 passed`, `EXIT=0`. | `Suite Setup` / `Suite Teardown`. Die Aussage der Seite stimmt, sobald die Syntax korrekt ist. |
| **CC-1** | `docs/060-ci-and-containers/10-docker.md:101` | Das `docker run`-Beispiel schreibt nach `/project/results` — einen **nicht gemounteten** Containerpfad (Mountpoint ist `/my-project`). Der `results/`-Ordner des Lesers bleibt leer, im Widerspruch zur Prosa auf `:96-98`. | Robot legt das Verzeichnis an und beendet mit 0 — der Fehler ist unsichtbar. | `--outputdir /my-project/results` |
| **EE-2** | `docs/050-execution/20-parallel-execution.mdx:89-90`, `:94-95`, `:150` | PabotLib-Doku für pabot 5.x überholt: der Server startet **standardmäßig**, `--no-pabotlib` fehlt komplett, und das Beispiel der Seite tut das **Gegenteil** des Versprochenen. | `pabot/arguments.py:309-311`: `elif arg_name == "pabotlibhost": pabot_args["pabotlib"] = False`. Ausgeführt → `pabotlib= False`. | Abschnitt gegen pabot 5.x neu schreiben. |
| **AP-2** | `docs/030-building-a-project/30-linting-and-formatting.mdx:85-89` | `# robocop: disable=deprecated-keyword` ist doppelt falsch und wirkungslos: Robocop 9 kennt nur `off`/`on`, und eine Rule `deprecated-keyword` existiert nicht. | `disable=…` → `DEPR08` weiterhin gemeldet; `off=…` → unterdrückt. `robocop/linter/utils/disablers.py:28`. | `# robocop: off=deprecated-run-keyword-if` |

### 10.2 🔴 Hoch — harte Fehler und falsche Sachaussagen

| ID | Datei:Zeile | Befund | Beleg | Vorschlag |
|---|---|---|---|---|
| **SH-1** | `docs/010-start-here/20-install.mdx:255`, `:295` | `source .venv/bin/deactivate` — diese Datei existiert nicht. Scheitert für jeden Linux- und macOS-Leser. | `bash: .venv/bin/deactivate: No such file or directory`, rc=1. `deactivate` ist eine Shell-Funktion. | Durch schlichtes `deactivate` ersetzen. |
| **SH-2** | `docs/010-start-here/20-install.mdx:226`, `:230-231` | Windows-Deaktivierung doppelt falsch: Verweis auf `venv\Scripts\…` (der Tab legt `.venv` an), und `deactivate.ps1` gibt es in keinem CPython-venv. | `Activate.ps1:73` = `function global:deactivate …`; das `nt`-Skriptverzeichnis liefert nur `activate.bat` + `deactivate.bat`. | `.venv\Scripts\deactivate.bat`; PowerShell mit blankem `deactivate`. |
| **SH-3** | `docs/010-start-here/20-install.mdx:86-87`, `:99-102` | Der MacOs-Tab nutzt das **Linux**-Homebrew-Prefix `/home/linuxbrew/…` und schreibt pyenvs Init nach `~/.profile`/`~/.bashrc`, die macOS' Default-zsh nie liest. | docs.brew.sh: `/opt/homebrew` für Apple Silicon; `which brew` → `/opt/homebrew/bin/brew`. | Korrektes Prefix, `~/.zprofile`/`~/.zshrc`. Siehe GS-3/§8 — der Block soll ohnehin durch `uv python install` ersetzt werden. |
| **SH-4** | `docs/010-start-here/20-install.mdx:67-71`, `:181-195`, `:244` | Linux-Pfad endet zweimal hart: `python3-venv` fehlt in der apt-Zeile („ensurepip is not available"), und der globale `pip install robotframework` wird auf Debian 12 / Ubuntu 23.04+ mit `error: externally-managed-environment` verweigert. | pip 24.3.1 `misc.py:605` → `ExternallyManagedEnvironment` (PEP 668). **Nicht ausgeführt** — Prüfmaschine ist macOS. | `python3-venv` ergänzen; Hinweis, dass nur der venv-Weg funktioniert. |
| **AP-3** | `docs/030-building-a-project/10-project-structure.mdx:94, 163, 219, 269, 319, 347, 378, 386, 411, 421, 447` | Elf Codeblöcke enden mit nacktem `...` als Prosa-Auslassung. RF liest das als Fortsetzung des Settings — der Import bricht, die Keywords sind „not found". Betrifft fast jedes Snippet der Seite. | `Setting 'Resource' accepts only one value, got 2.` → `FAIL: No keyword with name 'G' found.` | `...`-Zeilen löschen oder aus dem Codeblock ziehen. |
| **AP-4** | `docs/030-building-a-project/10-project-structure.mdx:93`, `:162` | `Variables resources/variables.py` — **ein** Leerzeichen. RF verlangt 2+ und liest die ganze Zelle als Settingnamen. | `Non-existing setting 'Variables resources/variables.py'.` Mit 4 Leerzeichen → `1 test, 1 passed`. | `Variables    resources/variables.py` |
| **AP-5** | `docs/020-authoring/30-variables.mdx:137` | `Log List` ohne `Library Collections`; der Kommentar behauptet „Pass", der Test bricht in Zeile 4 ab und die lehrreichen `# Fail`-Zeilen werden nie erreicht. | `No keyword with name 'Log List' found.` RC=1. Mit Collections passt alles exakt zu den Kommentaren. | `Library    Collections` ergänzen. |
| **AP-6** | `docs/020-authoring/30-variables.mdx:205` vs. `:224` | Blocktitel `YamlVariables.yml`, Import `YamlVariables.yaml`. Wörtlich kopiert → Importfehler. Das Embed-Beispiel ist korrekt, die Seite hat den Tippfehler. | `Variable file 'YamlVariables.yaml' does not exist.` Nach Umbenennen: `3 tests, 3 passed`. | Blocktitel korrigieren. |
| **LR-1** | `docs/040-libraries/40-appium.md:64` | `http://127.0.0.1:4723/wd/hub` — Appium 2 hat den Base Path entfernt, der Session-Request 404t. Appium ist bei 3.7.0. | Appium-Migrationsguide: „change the base path … from `/wd/hub` to `/`". **Nicht ausgeführt** — kein Appium-Server. | `Open Application  http://127.0.0.1:4723  …` |
| **LR-2** | `docs/040-libraries/10-how-to-choose.md:44` | White Library steht ohne Vorbehalt als aktuelle Windows-Desktop-Option; Upstream hat sie **Dez 2019** für tot erklärt, letztes Release 2019-09-02. | README: „Deprecation notice — the underlying White framework has been deprecated (Dec 2019)". | Entfernen oder in eine „legacy/unmaintained"-Unterliste. |
| **LR-3** | `docs/040-libraries/90-standard.mdx:15` + `:31` | „nothing extra to install" — und dann `Library  Telnet`, das auf Python 3.13+ scheitert. | `uv venv -p 3.13` + RF 7.4.2 → `ModuleNotFoundError: No module named 'telnetlib'`. | Satz abschwächen, `Telnet` streichen oder `telnetlib-313-and-up` als Fußnote. |
| **LR-4** | `docs/070-reporting/20-allure.md:15` | Nennt das Paket `robotframework-allure`; es existiert nicht. Real ist **`allure-robotframework`**. | PyPI: `robotframework-allure` → 404; `allure-robotframework` → 2.16.0, 2026-04-27. | Umbenennen und die fehlende `pip install`-Zeile ergänzen. |
| **EE-3** | `docs/090-examples/40-restfulbooker.mdx:31` | Der erste Test macht **1342** sequenzielle Requests (~13 min, wachsend) gegen eine geteilte öffentliche Demo. Die Seite nennt die Beispiele „complete, runnable". | 1342 Records in der Liste; Lauf nach 2 Minuten noch in der Schleife, abgebrochen. | Liste begrenzen oder eine bekannte Buchung abrufen. |
| **CC-2** | `docs/060-ci-and-containers/30-ci/40-jenkins.md:65-82` | Die zweite Jenkinsfile ist **keine gültige Declarative Pipeline** und scheitert beim Parsen: `properties([...])` und vier nackte `def` direkt im `pipeline { }`-Block. | jenkins.io: „Blocks must only consist of Sections, Directives, Steps, or assignment statements" → `Unknown section "properties"`. | `parameters { … }`-Directive; `def`-Zeilen über `pipeline {`. |
| **CC-3** | `docs/060-ci-and-containers/30-ci/10-azure-devops.md:34-45` | Self-hosted Pool + `UsePythonVersion@0` — der Task kann auf self-hosted Agents kein Python laden und scheitert, sofern 3.10 nicht im Tool Cache liegt. Steht nirgends auf der Seite. | MS Learn: „Downloading python versions is not supported on self-hosted agents." | Auf `vmImage: 'ubuntu-latest'` umstellen oder Tool-Cache-Hinweis ergänzen; `versionSpec` auf `'3.12'`. |
| **EB-1** | `docs/080-extending/60-rf-api.md:97`, `:173-186` | Zweimal behauptet, `robot.run()` liefere ein `ExecutionResult`. Es liefert ein **`int`** — das ganze Schlussbeispiel ist nicht lauffähig. | `run() returned: <class 'int'> 1`. | Klarstellen, dass `run()` den Return Code liefert; für Ergebnisse `ExecutionResult` auf `output.xml`. |
| **EB-2** | `docs/080-extending/60-rf-api.md:107-108`, `:184-185` | `stats.failed` / `stats.passed` → **`AttributeError` in RF 7.4.2**. Die Schwesterseite macht es richtig. | `'Statistics' object has no attribute 'failed'`; `stats.total.failed/passed/total` → `1 1 2`. | `stats.total.failed` / `stats.total.total`. |
| **EB-3** | `docs/080-extending/60-rf-api.md:84-86` | `rc = run_cli([...])` — `exit=True` ist Default, `sys.exit()` beendet das Skript des Lesers an dieser Zeile. | `signature(run_cli) = (arguments=None, exit=True)`; „AFTER" wurde nie gedruckt. | `exit=False`, oder die Zuweisung weglassen. |
| **EB-4** | `docs/080-extending/50-prerunmodifier.md:84` | Die TestSuite-Property-Tabelle führt `keywords`; das Attribut existiert auf keiner der drei Model-Klassen (im RF-4-Rework durch `setup`/`teardown` ersetzt). | `hasattr(suite, 'keywords') → False` für `robot.model`, `robot.running`, `robot.result`. | Zeile löschen. |

### 10.3 Vollständige Liste

Die 🟠- und 🟡-Befunde, die widerlegten Alt-Befunde, die falsch diagnostizierten Fälle, die zwölf Maintainer-Entscheidungen und die Liste dessen, was nicht verifizierbar war, stehen in **`.review-details/verify/FINDINGS.md`**. Die sechs Einzelberichte mit Beleg-Details, Link-Tabellen und Ausführungsprotokollen liegen daneben: `start-here-about.md`, `authoring-project.md`, `libraries-reporting.md`, `execution-examples.md`, `ci-containers.md`, `extending-blog.md`.

### 10.4 Stand der Abarbeitung

| | Anzahl | Zustand |
| --- | ---: | --- |
| 🔴 Hoch | 24 | behoben, committet in `efc92166` |
| 🟠 Mittel | 48 | behoben, **nicht committet** |
| 🟡 Niedrig | 75 | offen |
| `NF-*` Nachträge | 8 | offen (Ausnahme: **NF-5** wurde beim CC-9-Fix miterledigt) |

**Acht Nachträge (`NF-1` … `NF-8`)** sind erst *beim Beheben* aufgetaucht, weil die Auditoren mangels installierter Library nur lesen statt ausführen konnten. Sie stehen im Abschnitt „Nachträge aus der Umsetzung" in `FINDINGS.md`. Der gravierendste:

> **NF-1 (🔴)** — `static/code-examples/browser/insurance.robot` **läuft nicht mehr** gegen die Tricentis-Demo-App: `Enter Insurant Data` bricht mit `TimeoutError … element is not visible` ab. Nachweislich vorbestehend — die Fassung aus `git show HEAD:` scheitert identisch. Die Seite bietet das Beispiel als vollständigen, lauffähigen Download an.

Ebenfalls beim Abarbeiten korrigiert wurden **sechs Befunde, deren Diagnose oder Beleg nicht stimmte** — darunter **EB-6**, dessen vorgeschlagener Fix (`BuiltIn().fatal_error()` / `raise FatalError` im Listener) nachweislich wirkungslos ist: RF fängt die Exception und führt den nächsten Test aus. Sie stehen unter „Falsch diagnostiziert" in `FINDINGS.md`.

---

## Anhang: Detailberichte

Die vollständigen Einzelberichte der neun Agenten (mit jeder einzelnen Fix-Zeile, jedem Finding-Detail, dem kompletten Anchor-Inventar des Style Guides, dem `sidebars.js`-Entwurf und der vollständigen Link-Tabelle) liegen unter `.review-details/`:

| Datei | Inhalt |
|---|---|
| `getting-started.md` | Landing, Getting Started, About |
| `libraries.md` | Library-Seiten |
| `ci-cd.md` | CI/CD, Docker, Playground |
| `extending.md` | Custom Libraries, Listener, RF-API |
| `examples.md` | Beispielseiten |
| `style-guide.md` | Style Guide inkl. vollständigem Split-Plan und Anchor-Inventar |
| `robocorp.md` | Vollständiges RoboCorp-Inventar (33 Referenzen, zeilengenau) |
| `links.md` | Link-Triage, alle 63 Auffälligkeiten kategorisiert |
| `structure.md` | Struktur- und Didaktik-Analyse, vollständige IA und `sidebars.js`-Entwurf |
| `link-report.md` | Roher Output des automatisierten Link-Checkers |
