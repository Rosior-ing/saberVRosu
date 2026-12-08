# CLAUDE.md — Aplicație notițe (fork Saber)

Fork personal al lui [Saber](https://github.com/saber-notes/saber) (Flutter/Dart, GPL-3.0), extins cu recunoaștere de scris, calcule automate și AI. Deocamdată doar uz personal.

## Despre mine și mediul de lucru

- Sunt Robert, student anul 3 la Ingineria și Robotica Industrială (Politehnica București). Comunică în **română**, direct, fără formalități.
- Laptop: **Windows 11**, PowerShell. Proiectul e în `C:\dev\saberVRosu`.
- Flutter 3.50.2 (stable), Android SDK 36, NDK 28.2.13676358, Rust (rustup) — necesar pentru `irondash_engine_context`.
- Tabletă: **Lenovo Idea Tab Pro (TB361FU)**, Android 16, ID dispozitiv `HA289RKL`. Stilou: Lenovo Tab Pen (AP401U).
- Compilare + instalare pe tabletă: `flutter run --release -d HA289RKL`.
  - Folosește mereu `--release` când testez scrisul; modul debug are lag fals.
- Dacă tableta nu apare în `flutter devices`, spune-mi să reconectez cablul și să aleg „File transfer”.

## Reguli de lucru

1. **O sesiune = un obiectiv mic.** Confirmă obiectivul la început, nu extinde scopul fără să întrebi.
2. **Cod nou în foldere separate**: `lib/recognition/`, `lib/math/`, `lib/ai/`, `lib/fonts/`, `lib/organize/`. Atinge editorul Saber existent (`lib/pages/editor/editor.dart`, `lib/components/canvas/`, `lib/data/tools/`) cât mai puțin, ca să pot prelua actualizări din upstream.
3. **Compatibilitate fișiere**: elementele noi în fișierul paginii sunt chei noi, opționale. Un Saber normal trebuie să deschidă notițele și să ignore ce e nou.
4. **După fiecare pas terminat**: `flutter analyze`, testele relevante (`flutter test`), apoi un commit Git cu mesaj clar în engleză. Nu face push fără să întrebi.
5. **Logică testabilă fără tabletă** (parser de calcule, unități, variabile, export, așezare text) → acoperă cu teste unitare în `test/`.
6. **Ce nu pot verifica decât pe tabletă** (lag, gesturi, recunoaștere pe scrisul meu) → spune-mi exact ce să testez și ce să urmăresc.
7. **Închiderea unui obiectiv**: când termini o etapă sau un sub-obiectiv, sau când scriu `/inchide-sesiune`, urmează protocolul din skill-ul `inchide-sesiune` (commit + intrare în jurnal + mesaj că pot da `/clear`). Nu începe alt obiectiv în aceeași sesiune.
8. **Jurnalul e memoria proiectului**: o sesiune nouă știe doar ce scrie în acest fișier. Ce nu e în jurnal se pierde la `/clear`.
9. Nu implementa nimic din „Pentru mai târziu” fără să-ți cer explicit.
10. Cheia API Claude stă doar în stocarea securizată (`flutter_secure_storage`), niciodată în cod sau în Git.

## Fapte utile despre Saber

- Pagina implicită: 1000 × 1400 (`lib/data/editor/page.dart`, `defaultWidth`/`defaultHeight`). Trebuie adusă la A4 exact (raport √2).
- O pagină (`EditorPage`) ține separat `strokes`, `images`, `quill` (text tastat), `laserStrokes`.
- Lasso: `lib/data/tools/select.dart` → `SelectResult` cu liniile și imaginile prinse.
- Linie de scris: `lib/components/canvas/_stroke.dart` (`perfect_freehand`).
- Recunoaștere forme existentă: `one_dollar_unistroke_recognizer` (cerc, dreptunghi).
- Patch-urile din `patches/` sunt doar pentru F-Droid; nu se aplică.

## Decizii luate (nu le rediscuta)

| Subiect | Decizie |
| --- | --- |
| Scris corectat | Font de mână lizibil, schimbabil din setări și per notiță |
| Momentul corectării | Automat, după o pauză de ~0,5–1 s |
| Scrisul original | Păstrat ascuns; un tap pe cuvânt arată alternative sau readuce originalul |
| Fonturi | 5–6 fonturi de mână lizibile + unul tipărit, toate cu ă â î ș ț |
| Calcul | La semnul `=`, 3–4 cifre semnificative; virgulă zecimală (accept și punct) |
| AI | API Claude: Haiku implicit, Sonnet pentru cereri grele |
| Pagină | A4 exact implicit |
| Sincronizare | Nextcloud păstrat, opțional; fără el totul e local |
| Interfață | Română |

## Etapele versiunii 1

Fiecare etapă e gata doar când criteriul ei merge pe tabletă.

- [x] **Etapa 0 – Pregătire**: Saber compilat nemodificat pe tabletă; pagină A4 exactă.
  - Gata: scriu cu build-ul meu, fără lag.
- [ ] **Etapa 1 – Recunoaștere**: Google ML Kit Digital Ink (`google_mlkit_digital_ink_recognition`, română + engleză, modele descărcate pe dispozitiv); index de text recunoscut; căutare în scris.
  - Gata: găsesc prin căutare un cuvânt scris de mână.
- [ ] **Etapa 2 – Scris citeț**: corectare automată; fonturi preset; alternative la tap; gest zigzag = șterge; linie verticală = inserează spațiu.
  - Gata: un rând scris devine text în sub 1 s și se corectează dintr-un tap.
- [ ] **Etapa 3 – Calcule**: calcul la `=` (+ − × ÷, paranteze, puteri); unități de măsură cu conversii (ex. 3,5 kW / 230 V = 15,2 A); variabile pe pagină (R = 10 Ω … I = U/R =) cu recalculare.
  - Gata: `I = U/R =` se calculează și se actualizează când schimb R.
- [ ] **Etapa 4 – PDF și import**: ecran împărțit (curs PDF + notițe); pagini goale între paginile PDF; decupare din PDF în notiță; link din notiță la o pagină din curs; scanare cu camera (ML Kit Document Scanner); OCR poză cu text tipărit → text în fontul ales (ML Kit Text Recognition); căutare în PDF + scris.
  - Gata: cursul stă lângă notițe și o poză cu text tipărit devine text în fontul meu.
- [ ] **Etapa 5 – AI**: cheie API în setări; buton ✨ în meniul lasso → panou cu două moduri: **Redactează** (inserează sub selecție text, formule randate, desene ca linii editabile) și **Discută** (conversație temporară, „Păstrează” pune rezumat în notiță); calcule 2D prin AI; formule și tabele din poze prin AI. Măsoară costul pe acțiune.
  - Gata: lasso pe o problemă → întrebare → răspuns inserat sau conversație care se închide.
- [ ] **Etapa 6 – Organizare și export**: materii, semestre, etichete; export pagină în Markdown / Word / LaTeX cu formule editabile.
  - Gata: export o pagină cu formule și o lipesc editabilă în Word.

## Pentru mai târziu (NU implementa acum)

Pagină infinită + export inteligent în A4 · modul CAD 2D ultra simplificat · modul tabel tip Excel cu export · font generat din scrisul meu · verificare rezolvare · grafice · fișe de recapitulare · simboluri tehnice recunoscute · server + abonament Pro.

## Jurnal de progres

- 2026-12-08: Setup pe laptop (Flutter, Android Studio, NDK, Rust). Fork `saberVRosu` clonat. Prima compilare a eșuat din lipsă de Rust; Rust instalat, compilarea urmează.
- 2026-12-08: **Etapa 0, pasul 1 – build pe tabletă.**
  - Făcut: Saber nemodificat compilat în release și instalat pe tabletă (`com.adilhanney.saber`). Rustup lipsea de fapt; instalat cu `winget install Rustlang.Rustup` (1.29.3). Identitatea Git e setată global (adresă `noreply` GitHub).
  - Fișiere: doar `CLAUDE.md`; niciun cod modificat.
  - Teste: `flutter analyze` curat. `flutter test` pe Windows, pe cod nemodificat: 53 pică (majoritatea diferențe de pixeli în teste golden, plus o cale de fișier și un fișier blocat la ștergere) – **punctul de referință**.
  - Capcane: testele rescriu sfârșiturile de linie în README-uri, `pubspec.yaml`, `version.dart` și altele (`git restore`). Fișierele `*/flutter/generated_plugin*` și `GeneratedPluginRegistrant.swift` apar modificate de dinainte; nu le comite.
  - Deschis: test de lag pe tabletă (scris rapid, scris cu zoom, pagină plină, respingerea palmei); avertismente la build despre versiunea Kotlin (2.4.10 → 2.4.20) și două pluginuri cu KGP, deocamdată inofensive. Skill-ul `inchide-sesiune` e în `.claude/skills/inchide-sesiune/SKILL.md`.
  - Următorul pas: după confirmarea testului de lag, pagina A4 exactă (`lib/data/editor/page.dart`), apoi testul butonului lateral.
- 2026-12-08: **Etapa 0 – marginile paginii pe tema întunecată.**
  - Test pe tabletă (Robert): zoom, pagină plină și respingerea palmei ok. Lag la scrisul rapid, prezent și în „aplicația mare” (presupus: Saber oficial). Marginile paginii negre nu se vedeau pe fundal negru, iar liniile începute în afara paginii se pierdeau.
  - Făcut: fundal gri (`kDarkBackdropColor`) în spatele paginilor, doar pe tema întunecată, în `lib/components/canvas/canvas_gesture_detector.dart`. Neverificat încă pe tabletă.
  - Decizie: stiloul nu are buton lateral; funcția și testul sunt scoase din plan.
  - Teste: `flutter analyze` curat. `test/editor_zoom_test.dart` + `test/sbn_test.dart`: 17 pică, aceleași cu și fără modificare.
  - Capcane: testele golden creează `test/failures/` (se șterge). `Colors` e ambiguu în fișierele care importă `vector_math` (`hide Colors`).
  - Deschis: lagul (n-am găsit în `lib/` sau `android/` nimic despre rata de refresh sau predicția stiloului; de verificat la câți Hz rulează ecranul în timpul scrisului). Pagina A4 încă nefăcută.
  - Următorul pas: investigarea lagului, apoi pagina A4 (1000 × 1414).
- 2026-12-08: **Etapa 0 – pagină A4 și lag la scrisul rapid.**
  - Făcut: pagina implicită e 1000 × 1000·√2 (notițele vechi își păstrează `w`/`h`). Predicție de vârf doar la afișare: `lib/ink/stroke_predictor.dart` (viteza din ultimele 30 ms, orizont 25 ms, max 40 unități) și `lib/ink/predicted_stroke.dart` (copie a liniei curente prelungită). Legături mici în `pen.dart`, `canvas_gesture_detector.dart` (timpul evenimentului), `_canvas_painter.dart`, `_stroke.dart`.
  - Aflat: ecranul are un singur mod de 90 Hz, deja activ (nu rata de refresh e cauza). Impeller Vulkan activ. `streamline` 0,5 mută capătul liniei doar 57% spre ultimul punct. Lagul există și în Saber oficial. Latența nu a fost măsurată.
  - Reglaj: `--dart-define=STROKE_PREDICTION_MS=0` oprește predicția; altă valoare schimbă orizontul.
  - Teste: `flutter analyze` curat; `flutter test`: aceleași 53 care picau înainte; teste noi în `test/stroke_predictor_test.dart`.
  - Deschis: confirmare pe tabletă (lag, colțuri/bucle cu vârfuri care depășesc, margini de pagină pe tema întunecată). Dacă nu ajunge, pasul mare e randare nativă cu latență mică (`androidx.graphics.lowlatency`).
  - Următorul pas: verdictul testului de scris; apoi reglaj sau închiderea Etapei 0.
- 2026-12-08: **Etapa 0 închisă.**
  - Robert a testat pe tabletă build-ul cu A4, fundal gri și predicție (25 ms): „e totul ok”. Predicția rămâne cu valorile actuale.
  - Teste: neschimbate față de intrarea anterioară (doar `CLAUDE.md` modificat). Nimic trimis cu push.
  - Următorul pas: Etapa 1, primul sub-obiectiv: adăugat `google_mlkit_digital_ink_recognition`, descărcare modele română + engleză și recunoașterea unui rând scris, în `lib/recognition/`. Indexul de text și căutarea vin după.
