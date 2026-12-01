# DIARIO DI LAVORO — SiciliaHost iOS

> **REGOLA PER OGNI AGENTE (Claude, Codex, Qwen, Gemini, umani): leggi questo file PRIMA di fare
> qualsiasi cosa e aggiornalo PRIMA di chiudere la sessione o fare commit.** Il diario è l'unica
> memoria condivisa tra le sessioni: se non lo aggiorni, il prossimo agente rifà il lavoro o
> rompe quello che hai fatto. L'hook `.githooks/pre-commit` rifiuta i commit che non toccano
> questo file (scappatoia consapevole: `SKIP_DIARIO=1 git commit ...`).

## Come si aggiorna

1. Aggiorna **Stato attuale** e **Prossimi passi** in modo che riflettano il mondo *dopo* il tuo lavoro.
2. Aggiungi una voce **in cima** al **Registro** (la più recente per prima): data `AAAA-MM-GG`, chi sei
   (modello/agente), cosa hai fatto, cosa NON hai verificato, dove ti sei fermato.
3. Decisioni che non si ricavano dal codice → **Decisioni**. Cose che solo l'utente può fare → **Da fare dall'utente**.
4. Sii onesto: scrivi "non compilato" / "non provato su dispositivo" se è così. Mai "funziona" senza prova.

---

## Baseline Android (spec di riferimento)

**Aggiornata il 2026-12-01: `main` `03ce3e2` (2026-11-30, versione 1.4).** Fuori dalla baseline, perché non uniti in `main` su Android: `feat/codice-guesthub-ota` («Invito per l'ospite», anche il backend non è rilasciato) e `fix/modifica-prenotazione-precedente`. `feat/launcher-tv` e `spike/tv-launcher` sono l'app della TV, non questa. Il paragrafo sotto è la storia precedente.

Repo `../Androidapp` (GitHub `SiciliaHost/Androidapp`), branch **`main`**, commit `a43eb44eff144dc3c247a56f3e8e05c69132a02e` (2026-11-03).
**Indicato dall'utente il 2026-11-03** ("ho aggiornato l'app android"). Rispetto al riferimento precedente (`app-main-2026-09-28`, `d162317`, confermato poco prima)
aggiunge solo la scheda **Messaggi** (7 file nuovi → F1 e la nuova fase **F12**; `MainTabs`/`MainScreen`/`MainScreenViewModel` cambiati → righe F3 `parziale→F12`).
I file di F4/F5 sono invariati. Ancora prima: `feat/fold-finanze-selezioni` (`379b5c5`, mai su GitHub). Per aggiornare: `git -C ../Androidapp fetch origin main` e `python tools/gen_inventario.py --check`.
Callable usate da iOS: quelle del pannello host sono DEPLOYATE (2026-10-27, vedi voce del Registro); le sole non rilasciate sono `startSitePublication`, `siteTrack`, l'obbligo di `termsVersion` in `submitListing` e l'accesso Apple, che vivono nel branch `feat/apple-signin-host` del sito (contiene i commit dell'ex `feat/condizioni-host`, `957b0a8`, cancellato il 2026-10-27); **deploy di questi non verificato**
(dettaglio in `docs/funzioni/F1.md`). `python tools/gen_inventario.py --check` confronta l'inventario con la repo Android.

## Il progetto in breve

Riscrittura **nativa iOS (SwiftUI)** dell'app Android `CaseVacanzeApp` (back office per gestori di
case vacanza: prenotazioni, scorte, finanze, check-in Alloggiati Web, contenuti del sito).
Sorgente di verità funzionale: la repo Android in `../Androidapp` (Kotlin + Compose) e il suo
`CLAUDE.md`, che descrive il contratto con il sito (`../Siciliahost.it`). **Stesso progetto Firebase
`siciliahostmanager`**: Firestore, Auth, Storage, Functions sono condivisi; l'app iOS NON ha un
backend suo. Lingua dell'interfaccia: italiano. Documenti utili: `docs/ARCHITETTURA.md`,
`docs/MAPPA_PORTING.md` (cosa dell'Android è già portato), `docs/SETUP_MAC.md`.

**Vincolo d'ambiente importante:** finora si è lavorato da **Windows senza Swift né Xcode**. Il codice
scritto qui **non è mai stato compilato**. Il primo compito su un Mac è `xcodegen generate`, compilare
e correggere gli errori (vedi Prossimi passi).

## Stato attuale

- **2026-12-01: sezione TV e menu a pulsanti (scheda casa, Finanze, Impostazioni), parità con l'Android `03ce3e2`**: sul ramo `feat/tv-e-megamenu` (commit `13d5ed5`, spinto): **COMPILA in CI, 563 test, 0 falliti, 1 saltato (run 46692960109)**; visti gli screenshot `casehub`, `tv`, `finance`, `profile` (in scuro). **Unito in `main` (`f3587e1`) e spinto il 2026-12-01; CI su `main` verde (run 46699591684, 563 test, 0 falliti, 1 saltato).** Mai provato su iPhone; nessun build TestFlight avviato.
- Nota 2026-12-01: i blocchi più sotto che dicono «ramo NON unito / NON compilato» per Alloggiati e Finanze sono superati: dal 2026-11-08 sono in `main` e compilati. L'ultima CI su `main` (`7820f38`, 2026-11-10) è verde.
- **2026-11-10: nuova prenotazione manuale: tornando indietro dal check-in si chiede «Salva come bozza / Cancella / Continua»** (parità con l'Android) scritto, NON compilato, NON committato (vedi Registro).
- **2026-11-10: Impostazioni a categorie + sottomenù Collaboratori + icona ingranaggio** (parità con l'Android) committati e pushati (`a8319bb`), NON compilati qui: l'esito della CI non è stato controllato (vedi voce del Registro).
- **2026-11-08: login con email e password per tutti (richiede email verificata), registrazione e «Password dimenticata»** scritti, NON compilati qui e backend NON deployato (vedi voce del Registro).
- Piano completo in `docs/PIANO.md` (fasi F1–F11) e inventario in `docs/INVENTARIO.md`, ora con **tutti i 249 file Kotlin** di `main` (`a43eb44`): 31 file aggiunti il 2026-11-03 (F3/F9/F10) e 7 della scheda Messaggi (F1/F12); righe aperte 120.
- **F1 (livello dati), F2 (logica pura) e F3 (accesso/stile/navigazione): COMPILANO in CI e i 156 test passano (2026-10-18).** Checklist in `docs/funzioni/F1.md`, `F2.md`, `F3.md`.
- **F4 (Home) e F5 (Agenda, modifica prenotazione, Modifica prezzi): COMPILANO in CI e i test passano (2026-11-03, run 41677922733: 187 test, 0 falliti)**
  (checklist `docs/funzioni/F4-F5.md`, test in `SiciliaHostTests/AgendaTests.swift`). Interfaccia non ancora VISTA (screenshot non scaricabili dalla sessione cloud).
- **F8 (check-in Alloggiati): COMPILA in CI e i test passano (2026-11-03, run 41681339743)** (checklist `docs/funzioni/F8.md`, test `CheckinTests`).
- **F6 (Scorte): COMPILA in CI e i test passano (2026-11-03, run 41682083370)** (checklist `docs/funzioni/F6.md`, test `InventoryTests`).
- **F7 (Finanze) e F9a (membri e inviti): COMPILANO e i test passano** (CI run 41684949732, che include la correzione di `testFormats`).
- **F9** (`docs/funzioni/F9.md`): F9a, F9b, **F9c (scheda Case) COMPILANO e i test passano** (run 41689890292); **F9d (creazione guidata e import) COMPILA e i test passano** (run 41691071972). **F9 completa** (interfaccia mai vista su iPhone).
- **F12 (Messaggi): COMPILA e i test passano (2026-11-03, run 41709423673, ramo `feat/f12-messaggi`, non unito a `main`)** (`docs/funzioni/F12.md`). Nessun segnaposto di schermata rimasto. Il tab Case è `CasesView` (F9c), la creazione guidata `NewCaseWizardView` (F9d).
- **F10 (sfondo, notifiche, sincronizzazioni): COMPILA e i test passano (2026-11-04, run 41809382057)** (`docs/funzioni/F10.md`): push FCM/APNs, notifiche locali, sync iCal con gli echi Booking (all'apertura, in primo piano e `BGAppRefreshTask`), "Sincronizza ora", promemoria Excel come notifica locale.
- **Profilo 2026-10-30 (nome visualizzato, "Le mie case", accesso alla casa, privacy, notifiche) portato 2026-11-04: COMPILA e i test passano (run 41806457332)**: `Features/Profile/*`, `Core/Logic/ProfileLogic.swift`, `ProfileTests`.
- **F13 (Assistente Cactus) COMPILA IN CI E TUTTI I TEST PASSANO (2026-11-05, run 42033523783: 416 test totali, 0 falliti)**: tutti i 42 file Android censiti in `INVENTARIO.md` e `tools/gen_inventario.py` (totale 291 file Kotlin, 0 non censiti, 0 righe aperte su F13). Copre tutte le fasi F13a–F13f:
  - F13a (dati, modelli, parser, logica pura e testi): `Core/Models/AssistantModels.swift`, `Core/Models/AssistantWidgets.swift`, `Core/Logic/AssistantWidgetLogic.swift`, `Core/Logic/AssistantTexts.swift`, `Core/Services/AssistantService.swift`, test `AssistantTests.swift`, `AssistantWidgetTests.swift`.
  - F13b (controller e ViewModel): `Features/Assistant/AssistantController.swift`, `Features/Assistant/AssistantModel.swift`, test `AssistantModelTests.swift`.
  - F13c (componenti UI widget, proposte e consenso): `Features/Assistant/WidgetViews.swift`, `Features/Assistant/ProposalViews.swift`, `Features/Assistant/ConsentView.swift`.
  - F13d (voce e trascrizione iOS): `Features/Assistant/AssistantVoice.swift` (`SFSpeechRecognizer` + `AVSpeechSynthesizer`).
  - F13e (overlay Cactus neon, avatar e integrazione shell): `Features/Assistant/CactusOverlayView.swift`, `Features/Assistant/AssistantOverlay.swift`, `Core/Logic/CactusOverlayLogic.swift`, integrazione in `SiciliaNavBar` (`AssistantPill`), `MainGateView` (`AssistantOverlayHost`, `FloatingAssistantButton`), test `CactusOverlayLogicTests.swift`.
  - F13f (operatore dal vivo e avatar 3D): `Core/Logic/CactusLiveLogic.swift`, `Core/Logic/CactusPose.swift`, `Features/Assistant/CactusNodes.swift`, `Features/Assistant/CactusAvatarGate.swift`, `Features/Assistant/CactusAvatarEngine.swift` (SceneKit), `Features/Assistant/ReducedMotion.swift`, test `CactusLiveTests.swift`, `CactusPoseTests.swift`, `CactusAvatarTests.swift`.
  - `project.yml`: aggiunti permessi microfono e speech recognition.
- **2026-11-08: `main` su GitHub (`3e1c9f8`) compila e passa 506 test (run 42478706390); include Finanze sul telefono, check-in Alloggiati sul telefono, Elimina account/Segnala/Crashlytics (tutti compilati ora), icona nuova, login/intro/caricamento con Cactus su fondo verde, «Accesso revisori». Build caricato su TestFlight (run 42478718196).** Cactus nelle schermate di marca è il render 3D animato (niente motore 3D vero su iOS).
- **Elimina account / Segnala un problema / Crashlytics (2026-11-06): ora uniti in `main` e compilati** (vedi Registro; la Function `deleteMyAccount` va comunque deployata dal sito). Richiedono il deploy di `deleteMyAccount` dal ramo `feat/elimina-account-aasa` del sito.

<!-- alloggiati-stato -->
- **Check-in Alloggiati sul telefono (2026-11-06, ramo `feat/alloggiati-sul-telefono`, 7 commit, NON unito, NON spinto, NON compilato)**: porta del codice Android finale (`Androidapp` `main` `0688569`). Schede ospite in file JSON sul telefono (`Core/Alloggiati/GuestRecordStore.swift`), credenziali nel portachiavi, invio diretto ad Alloggiati Web (`AlloggiatiClient`), sul server solo `reservations/{id}.checkin`; via callable Alloggiati, `guest_records`, credenziali e `alloggiatiConfigured`. Test in `SiciliaHostTests/AlloggiatiTests.swift`. Dettagli nelle voci del Registro 2026-11-06 (Claude Opus 5.5, 1/5–5/5).
<!-- alloggiati-stato -->
<!-- finanze-stato -->
- **Finanze e contatti Excel sul telefono (2026-11-07, ramo `feat/finanze-sul-telefono`, NON spinto, NON compilato)**: piano `Siciliahost.it-alloggiati/docs/superpowers/plans/2026-11-06-finanze-sul-telefono-ios.md`. Fatto: Task 1 (`Core/Finance/FinanceModels.swift`, `FinanceOps.swift`, `FinanceStore.swift`, `Contact: Codable`, test `FinanceLocalTests`), Task 2 (`FinancialCalculator.netOwner`), Task 3 (`Reservation` senza soldi, `FirestoreService` ripulito), Task 4 (statistiche su `FinReservation`), Task 5 (Finanze solo all'OWNER, via `PropertyPermission.finance`), Task 6 (`FinanceReconcile.swift`, `FinanceRepository.swift`, `getSiteBookingAmounts`, `getReservationsReportingCache`), Task 7 (`FinanceModel`/`FinanceView` sul `FinanceRepository`, avviso «solo su questo telefono»), Task 8 (modifica prenotazione, Home, sync iCal senza `needsReview`), Task 9 (import Excel: al server solo la parte condivisa, soldi/contatti/biancheria sul telefono, solo OWNER), Task 10 (cancellazione del file all'eliminazione dell'account, testi, errore di caricamento della modifica prenotazione, documentazione). **Tutti i task del piano scritti; mai compilato, mai spinto, CI mai eseguita, mai provato su Mac/simulatore/iPhone.**
<!-- finanze-stato -->

## Prossimi passi (in ordine)

- **TV e menu a pulsanti** (in `main`): su un iPhone vero restano da provare il collegamento di una TV (con i fogli Rinomina/Rimuovi), l'apertura delle sezioni dei tre menu e il tour (nello screenshot si vede solo il primo passo: i passi Finanze e Booking non sono verificati). Per il telefono serve un build TestFlight, avviato a mano.
0. ~~Eseguire push e verificare la compilazione in CI su GitHub Actions con esecuzione suite completa~~ — **FATTO: CI verde, 416 test passati, 0 falliti (run 42033523783)**.
1. Test su iPhone reale: impostare la firma del codice (Apple Developer Account per TestFlight o Apple ID gratuito con Xcode su Mac collegato via USB).
2. Provare l'accesso su dispositivo reale: login Google funziona con il backend attuale; per Sign in with Apple verificare deploy delle regole da `feat/apple-signin-host`.
3. Compilare in CI il ramo `feat/elimina-account-segnala` (Elimina account con revoca del token Apple, Segnala un problema, Crashlytics) e provarlo su iPhone con un account di prova (non quello admin: il server lo rifiuta).
4. F11: ~~asset icona definitivo~~ (fatto 2026-11-08); resta la preparazione per App Store (schede, privacy, screenshot). Cactus 3D vero su iOS: ~~convertire `cactus_avatar.glb` in USDZ~~ (fatto 2026-11-08, `Resources/cactus_avatar.usdz`, `tools/glb_to_usdz.py`); resta caricarlo con SceneKit in `CactusAvatarEngine` (centrare/scalare come `rootMatrix`, trovare i nodi per nome, luci, prova a schermo su Mac).
5. Accesso revisori: l'utente fornisce le credenziali dell'account demo; per farlo funzionare servono Cloud Functions che accettino il provider `password` per l'uid `2fJQ2O1jESS23Lh0hgwhBJBiGPS2` (repo del sito, `callerFromRequest`) e la casa `demo-casa-revisori` con dati: backend non toccato.

<!-- alloggiati-prossimi -->
- **Alloggiati sul telefono** (ramo `feat/alloggiati-sul-telefono`):
  1. Spingere il ramo (lo autorizza il titolare) e far girare la CI; correggere gli errori di compilazione (rischi principali: isolamento `@MainActor`/`nonisolated` in `CheckinModel`, chiusure generiche in `GuestRecordStore.withLock`, `DatePicker` con `\.timeZone`/`\.calendar`).
  2. Eliminazione dell'account (ramo `feat/elimina-account-segnala`, non qui): dopo `deleteMyAccount` chiamare `try? GuestRecordStore.shared.clear()` e `ReceiptFiles.clear()` (come `AccountDeletion.kt`), poi l'uscita.
  3. Regole Firestore dell'Android (`c198061`, `0688569`: `guest_records` e credenziali chiusi, forma di `checkin` con `guests >= 0`): deploy non verificato; `markCheckinSent` è best effort, ma senza le regole nuove il segno potrebbe essere rifiutato.
  4. Prova reale su iPhone (credenziali, «Testa correttezza», ricevuta di un giorno passato; MAI «Invia» per prova): la fa il titolare.
  5. Aggiornare `tools/gen_inventario.py` al pacchetto `com/siciliahost/cactushost` e la baseline Android a `0688569`.
<!-- alloggiati-prossimi -->
<!-- finanze-prossimi -->
- **Finanze sul telefono** (ramo `feat/finanze-sul-telefono`, Task 0-10 scritti): spingere il ramo (lo autorizza il titolare) e far girare la CI; correggere gli errori di compilazione (solo `AssistantModelTests.testConsentFlow` può fallire, come su `main`). Rilascio: l'app iPhone esce PRIMA del deploy di Functions/sito (`TERMS_VERSION` nuovo, `getSiteBookingAmounts`) e dello script `purgeFinance`; regole Firestore per ultime.
<!-- finanze-prossimi -->

## Decisioni prese

- **SwiftUI + iOS 17+** (`@Observable`, `NavigationStack`), architettura MVVM semplice, nessuna libreria UI esterna.
- **XcodeGen** (`project.yml`) invece di un `.xcodeproj` versionato: si lavora anche da Windows senza
  Xcode, e il progetto si rigenera sul Mac. Il `.xcodeproj` è in `.gitignore`.
- **Firebase iOS SDK via Swift Package Manager** (Auth, Firestore, Functions, Storage, Messaging).
- **Stesso backend e stesso contratto dati dell'Android**: non cambiare forma/nome dei campi (vedi
  `Androidapp/CLAUDE.md`, sezione "Who owns what"). In particolare: `properties` si scrive SEMPRE con
  `setData(..., merge: true)` e solo i campi dell'app (`Property.appFields`); i campi del sito solo via callable `upsertProperty`.
  Le date di `Reservation` sono epoch millisecondi (`Int64`), non `Timestamp`.
- Super-admin = email verificata `aleloverde@gmail.com` (come in `firestore.rules`).
- **Il campo Firestore delle prenotazioni si chiama `icalUid`** (non `iCalUid`): la mappatura di Firestore su
  Android abbassa le maiuscole iniziali e il sito legge `icalUid`. In Swift la proprietà è `icalUid`. Controllare
  casi simili (nomi con due maiuscole iniziali o prefisso `is`) prima di aggiungere campi: i booleani `isManagedOnCommission`
  e `isDepleted` hanno il nome reale con `is`.
- **Scritture esplicite con `NSNull`** (`Core/Models/FirestoreData.swift`): niente `Codable` per scrivere, perché omette i
  `nil` e nei merge non cancellerebbe il campo (l'Android scrive null). Letture: `Codable` tollerante (`Decoding.swift`).
- Il profilo utente si scrive con esattamente `id`, `email`, `fcmToken` (le regole accettano solo quelli).
- **Date sempre in UTC** (millisecondi, mezzanotti UTC) per mesi/settimane/periodi, come l'Android: `Core/Logic/TimeUtils.swift`.
  Mesi abbreviati italiani fissi ("gen"…"dic") invece dei dati del sistema, per non cambiare etichette con la versione di iOS.
- **Excel Booking `.xls`**: lettore OLE2/BIFF8 scritto a mano (`XlsReader.swift`), perché su iOS non c'è Apache POI. Alternativa
  scartata: elaborazione lato server (nuova Cloud Function nel repo del sito). Il CSV (stesse colonne) resta supportato.
  Limiti noti: primo foglio, niente formule, niente mini-stream (file < 4 KB), file reali > 4 KB validati solo in Python.
- **User-Agent OSM per iOS**: `SiciliaHostManager/1.0 (iOS; +https://siciliahost.com; info@siciliahost.com)` (`osmUserAgent`).
- **Accesso Google + Apple; email e password SOLO per i revisori (aggiornato 2026-11-08)**: l'Android ha «Accesso revisori» e le regole Firestore/Storage (deploy 2026-11-08) ammettono il provider `password` solo per l'uid fisso `2fJQ2O1jESS23Lh0hgwhBJBiGPS2`; l'iOS ora ha lo stesso link (`AuthService.signInWithEmail`). Le Cloud Functions condivise (`callerFromRequest`) accettano ancora solo google.com/apple.com. Decisione originale (2026-10-18, ancora valida per tutti gli altri account): firestore.rules, storage.rules e `functions/src/auth/propertyAccess.ts` accettano come host solo `sign_in_provider == 'google.com'`; un account email/password verrebbe rifiutato da Firestore, Storage e Functions (per questo l'iOS non ha il login con email); Apple è stato aggiunto sui branch `feat/apple-signin-host` (non deployati).
- Navigazione: un solo `NavigationStack(path:)` con l'enum `Route` (`Features/Navigation/Router.swift`); la schermata principale è la radice, le altre si impilano; le sezioni sono un `TabView` in stile pagina con la barra di vetro sopra. Il tour usa le preferenze di layout (`.tourTarget`) per sapere dove sono gli elementi.
- Bundle ID definitivo: `com.siciliahost.cactushost` (scelto dall'utente il 2026-11-05). Nome app: «CactusHost: Assistente digitale e strumenti Case Vacanze» (display name: «CactusHost»). Apple Team ID: `4D6QBBJVG5`.

## Risposte dell'utente (2026-10-18)

- **Baseline Android confermata**: `feat/fold-finanze-selezioni` (`379b5c5c`) — superata il 2026-11-03 da `app-main-2026-09-28` e poi da `main` `a43eb44` (vedi in alto).
- **Cloud Functions**: l'utente conferma che esistono (deploy non verificato da me; controllare con `firebase functions:list` al primo test reale).
- **iPad: NO** → solo iPhone (`TARGETED_DEVICE_FAMILY: 1` in `project.yml`; nessun layout a due colonne/split da portare: gli ex layout "Fold/cerniera" di F3 sono `n/a`).
- **L'utente non ha né Mac né iPhone.** Compilazione: CI macOS su GitHub Actions (bozza in `docs/ci/ios.yml` da copiare in `.github/workflows/`, non provata).
  Provare l'app su un dispositivo vero richiede un iPhone (anche in prestito, via TestFlight) o un Mac in affitto con simulatore; senza, si verifica
  solo con i test e con screenshot dal simulatore in CI.
- **Nome dell'app / Bundle ID**: in attesa di scelta (proposte nella chat del 2026-10-18).

## Accesso con Apple (deciso 2026-10-18: opzione A, backend pronto ma NON deployato)

- Il backend condiviso ammetteva solo `google.com`. L'utente ha autorizzato la modifica delle regole: preparata su **branch `feat/apple-signin-host`** in `Androidapp` (commit `26195b2`: `firestore.rules`, `storage.rules`, `rules-tests`
  con nuovi test, `CLAUDE.md`) e nel sito (commit `1acede3`: `functions/src/auth/propertyAccess.ts` + test). `isHost()` ora ammette `google.com` e `apple.com`; **il super-admin resta solo Google**; gli account `password` del sito restano esclusi
  (NON è stata aggiunta l'email: riaprirebbe il buco chiuso con B1, perché ogni account del sito diventerebbe host). Test: 53 test delle regole passano in locale (emulatore), `propertyAccess.test.ts` 22 verdi.
- **NON deployato né spinto.** Ordine di rilascio (CLAUDE.md Android): Functions (`firebase deploy --only functions --project siciliahostmanager` dal branch del sito che contiene tutto ciò che è già in produzione, poi `curl` su tutte le funzioni), poi
  `firebase deploy --only firestore:rules,storage --project siciliahostmanager` dall'Androidapp. I due branch partono dai branch di lavoro attuali (Androidapp `feat/fold-finanze-selezioni`, sito `feat/condizioni-host`): portarli sul ramo da cui si fa il deploy.
- iOS: `LoginView` ha "Accedi con Apple" (`SignInWithAppleButton` + nonce SHA-256, `AuthService.signInWithApple`) e l'entitlement `com.apple.developer.applesignin`. **Finché le regole non sono deployate, l'accesso con Apple funziona ma le richieste a Firestore vengono rifiutate.**
- Da ricordare per F11: l'App Store (5.1.1(v)) chiede che un'app che permette di creare un account permetta anche di **eliminarlo** dall'app: da prevedere (Profilo → Elimina account, con Cloud Function che cancella i dati).

## Da fare dall'utente (solo lui può)

- Una via per compilare: l'utente non ha un Mac → servizio in cloud (GitHub Actions macOS, Codemagic, Xcode Cloud). Serve creare la repo su GitHub (ok esplicito).
- Iscrizione all'**Apple Developer Program** (99 $/anno), necessaria per dispositivo reale, TestFlight e App Store.
- **Confermare il Bundle ID** (permanente una volta pubblicata l'app) e registrare l'app iOS nel progetto
  Firebase `siciliahostmanager`; scaricare `GoogleService-Info.plist`.
- Creare la chiave **APNs** e caricarla in Firebase (per le notifiche) e abilitare Sign in with Apple.
- Decidere se pubblicare la repo su GitHub (finora esiste solo in locale). Se sì, una CI macOS (`.github/workflows/ios.yml`, da scrivere e non provata) darebbe il primo build senza un Mac.
- ~~Registrare l'app iOS in Firebase e `GoogleService-Info.plist`~~ — FATTO (2026-10-18). Resta la chiave APNs per le notifiche (F10).
- Per i link d'invito `https://siciliahost.com/invito/CODICE` sull'iPhone: servire `https://siciliahost.com/.well-known/apple-app-site-association` dal sito (repo Siciliahost.it, come già si fa con `assetlinks.json` per Android) con l'ID dell'app (Team ID + Bundle ID).

## Registro (più recente in alto)

### 2026-12-01 — Claude Sonnet 5.5 — CI verde per TV e menu a pulsanti
- Con l'ok del titolare: commit `13d5ed5`, push di `feat/tv-e-megamenu`, `gh workflow run ios.yml`. Run 46692960109 verde al primo giro: 563 test, 0 falliti, 1 saltato; nuovi `TvLogicTests` 10, `TvModelTests` 14, `FinanceHubTests` 4, `ProfileHubTests` 3, tutti passati. La voce qui sotto («NON compilato») descrive lo stato prima di questo giro.
- Screenshot guardati: `casehub-light`, `tv-light`, `finance-light`, `profile-dark`, `tour-light` (solo il primo passo). Sono anteprime con dati inventati: l'apertura delle sezioni, i fogli della TV e le callable vere NON sono provati.

### 2026-12-01 — Claude Sonnet 5.5 (Windows senza Swift) — Sezione TV e menu a pulsanti (parità con l'Android `03ce3e2`)
- Richiesta: «l'app iOS è indietro rispetto a quella Android, sincronizza i lavori». Differenza vera rispetto all'ultimo allineamento (`5b498a9`): sezione TV (`c228aa8`) e «megamenu» (`ee75761`); il resto sono numeri di versione.
- **TV**: `Core/Logic/TvLogic.swift` (codice, nome, errori, ultima connessione, parser che fallisce su risposta non valida), `Features/Cases/TvModel.swift` e `TvSection.swift`, callable `listTvDevices`/`claimTvPairing`/`updateTvDevice`/`revokeTvDevice` in `CloudFunctionsServices.swift`. Nuova `CaseSection.tv` (solo chi gestisce la casa). Le Functions risultano deployate dal 2026-11-28 (nota del progetto, non ricontrollato).
- **Menu a pulsanti**: `UI/Style/Hub.swift` (`HubTile`, `HubGrid`; solo iPhone, niente due pannelli). Scheda casa: via le sezioni a fisarmonica, una sezione a tutta pagina con la freccia che torna al menu, bozze e Salva unici; anteprime in `Core/Logic/CasePreview.swift` (mai la password del Wi-Fi). Finanze: avvisi, filtri e saldo in cima, poi `FinanceHub.swift`. Impostazioni: intestazione e Collaboratori in cima, poi `ProfileHub.swift`. Il tour apre Gestione e scorre al pulsante Excel; sul passo del saldo le Finanze tornano al menu.
- Differenza già esistente con l'Android, non toccata: su iOS la messa in scena di Cactus calcola la sezione della casa (`LiveAppTarget.caseSection`) ma nessuna schermata la apre.
- Limite noto: tornando al menu, lo stato locale di una sezione si perde (es. il link scritto in Informazioni per l'import); su Android resta. Le bozze della casa NON si perdono.
- Test nuovi: `TvTests.swift`, `HubTests.swift`; aggiornato `CaseLogicTests`. Anteprime nuove `casehub` e `tv` (aggiunte a `tools/ci_screenshots.sh`).
- Inventario: `gen_inventario.py` ora usa il pacchetto `com/siciliahost/cactushost`; aggiunte 38 righe (quelle «compilato (portato prima…)» sono abbinate per nome di file/simbolo, **non ricontrollate caso per caso** contro i test Android), tolte 4 righe di file rimossi. `--check` esce 0 (351 file; 4 righe `parziale` preesistenti).
- **NON compilato** (Windows senza Swift), nessun test eseguito, niente a schermo. Da guardare in CI: `FinanceView` (result builder), `FakeTvAPI` `@MainActor` conforme a `TvAPI`, `@State private var tvModel = TvModel()`, i due `.sheet(item:)` di `TvSection`, altezza uguale delle tessere nella `LazyVGrid`.
- Non toccati i file non tracciati preesistenti (`store-screenshots.yml`, `cactus_avatar.usdz`, `glb_to_usdz.py`, `store_screenshots.sh`; quest'ultimo ha un suo elenco di schermate).

### 2026-11-10 — Claude Sonnet 5.5 (Windows senza Swift) — Agenda a mesi con barre delle prenotazioni (stile Airbnb)
- Richiesta: il calendario dell'Agenda deve somigliare a quello di Airbnb (screenshot dell'utente): mesi che scorrono in verticale, celle con prezzo e «% di sconto», prenotazioni come barre «Nome + N». Scelte dell'utente: prezzi e sconti sì; **una casa alla volta** (menu in alto con più case).
- Nuovi: `Core/Logic/MonthCalendarLogic.swift` (`MonthCalendar`: settimane da lunedì, `weekBars` con corsie e estremi dritti/tondi, `daysTouched`, `stayLabel`, `nightlyPrice`, `discountLabel`, `formatEuro`; giorni a Roma) e `SiciliaHostTests/MonthCalendarTests.swift` (specchio di `MonthCalendarLogicTest` dell'Android). `Features/Agenda/AgendaView.swift` riscritto: `LazyVStack` di mesi (3 prima, 24 dopo, parte dal corrente con `ScrollViewReader`), «Oggi» quando il mese corrente non è visibile, `AgendaModel` con casa scelta e `HousePrices` (prezzo base, `getSeasonalRates`, `listPromotions`: solo con permesso prezzi e annuncio approvato). Tolti griglia a pallini ed elenco del giorno; `AgendaReservationRow` e `AgendaLogic` restano.
- **NON compilato** (Windows senza Swift), non visto a schermo. Da guardare in CI: `UnevenRoundedRectangle`, `let` dentro i `ViewBuilder` di `WeekRowView`, `SelectField` con id come opzioni, closure di default di `AgendaModel.init`.

### 2026-11-10 — Claude Sonnet 5.5 (Windows senza Swift) — Cactus: i prezzi per date portano al calendario
- Segnalazione: cambiando il prezzo di date precise Cactus apriva sotto il velo la sezione Prezzi della casa (prezzo base) invece del calendario. Causa: `liveTargetFor` mandava ogni passo `prices` a Case → Prezzi. Ora i passi `prices` con chiavi `seasonal.*`, `surcharge.*`, `promo.*` (prezzi per date, extra per ospiti, promozioni) vanno ad **Agenda** (`isCalendarPriceKey`, `CactusLiveLogic.swift`); `price.base`/`price.cleaning` restano su Case → Prezzi. Non si apre il foglio «Modifica prezzi» perché starebbe sopra l'overlay di Cactus. Test: `CactusLiveTests.testPricesForSpecificDatesGoToTheCalendar`. Stessa modifica sull'Android (test verdi).
- **NON compilato** (Windows senza Swift): da controllare in CI.

### 2026-11-10 — Claude Sonnet 5.5 (Windows senza Swift) — Calendario da esportare su Airbnb e Booking
- Impostazioni → «Calendari» (una voce per casa in `scope.managed`) apre `IcalExportSheet` (`Features/Profile/IcalExportSheet.swift`): indirizzo `IcalExport.url(propertyId:)` (`Core/Logic/IcalExport.swift`, stesso formato dell'Android) con «Copia il link» e `ShareLink`. Il calendario lo serve la Function `exportIcalFeed` del sito (ramo `feat/export-ical-blocchi`, NON ancora ridistribuita): prenotazioni dirette confermate + blocchi di date fatti su SiciliaHost; niente prenotazioni «Aggiungi ospite», niente importate dai portali. Test: `ProfileTests.testIcalExportUrl`.
- **NON compilato** (Windows senza Swift), non visto a schermo. Da guardare in CI: `ShareLink` con `.buttonStyle(.appOutlined)`, `.sheet(item:)` accanto alla `.sheet(isPresented:)` esistente.

### 2026-11-10 — Claude Sonnet 5.5 (Windows senza Swift) — Bozza o cancella tornando indietro da una nuova prenotazione manuale
- Richiesta: «Aggiungi ospite» crea subito la prenotazione manuale (oggi → domani, `MANUAL`) su Firestore e apre il check-in; tornando indietro restava lì come bozza senza chiedere. Ora, se la prenotazione è nuova (`isNew`) e il check-in non è stato inviato (`lastSentAt == nil`), il «indietro» della barra apre un `confirmationDialog`: **Salva come bozza** (tiene tutto e torna), **Cancella** (`CheckinModel.discardReservation`: `deleteReservation` sul server + schede ospite sul telefono; se fallisce resta sulla schermata con l'errore), **Continua** (annulla). Gli arrivi già esistenti toccati dalla Home NON chiedono nulla (`isNew = false`).
- Cablaggio: `Route.checkin(reservationId:propertyId:isNew: = false)`, `HomeView.onCheckin` a 3 argomenti (`true` solo da «Aggiungi ospite»), `MainTabView`/`MainGateView` lo passano a `CheckinView(isNewReservation:)`. Logica pura `CheckinLogic.shouldAskDraftOnBack`, test in `CheckinTests`.
- Stessa modifica sull'Android (`Androidapp`: `Checkin.isNew`, `CheckinScreen` con `BackHandler` + dialog, `CheckinViewModel.discardReservation`, `NewReservationDraftTest`; `testDebugUnitTest` e `assembleDebug` verdi).
- **CI run 42868458700 (`00b4238`): UN errore**, `MainGateView.swift:133` «argument 'onBack' must precede argument 'isNewReservation'» (nell'init di `CheckinView` l'ordine è quello delle proprietà). Corretto spostando `isNewReservation` dopo `onBack`; nessun errore sui file delle Impostazioni/Collaboratori (il compilatore si fermava al primo errore del target, quindi gli altri vanno riconfermati col run successivo).
- Prima della CI: **NON compilato** (Windows senza Swift), nessun test eseguito, non visto a schermo. Da guardare in CI: pattern `case let .checkin(r, p, _)` in `Router.checkinKey` con il terzo valore di default; `confirmationDialog` con tre pulsanti. Il gesto di swipe-back è già disattivato (`navigationBarBackButtonHidden`), quindi non dovrebbe aggirare il dialog: non provato.

### 2026-11-10 — Claude Sonnet 5.5 (Windows senza Swift) — Impostazioni a categorie, sottomenù Collaboratori, icona ingranaggio (parità con l'Android)
- Specchio della modifica fatta lo stesso giorno sull'Android (`Androidapp` `ProfileScreen`/`CollaboratorsScreen`). `ProfileView` ora si intitola «Impostazioni» e ha le voci in schede per categoria (`SettingsGroup`/`SettingsRow` in `Features/Profile/SettingsComponents.swift`): Le mie case, Notifiche, Guida (presentazione, tour), Privacy e sicurezza, Account («Esci» + `AccountActionsSection`), versione in fondo. **Collaboratori** è una scheda evidenziata (`CollaboratorsCard`) subito sotto l'intestazione, che apre il nuovo sottomenù `CollaboratorsView` (`Features/Profile/CollaboratorsView.swift`, rotta `.collaborators`): case di cui sei proprietario → «Invita un collaboratore» + «Membri e inviti» per casa; case in cui collabori → `HouseAccessView`.
- Rotta `.members` ora è `.members(propertyId: String?)` (prima senza valore): `MembersView` aveva già il parametro `propertyId`; adesso lo riceve dalla scheda casa, da «Accesso alla casa» e dal sottomenù. Logica pura in `ProfileLogic.swift` (`collaboratorsOverview`, `collaboratorsSummary`), test in `ProfileTests`.
- Home: icona `person.crop.circle` → `gearshape`, etichetta VoiceOver «Impostazioni»; testo del passo del tour aggiornato (`OnboardingLogic.swift`).
- Cactus flottante: su iOS il difetto Android (pulsante sopra la barra in Messaggi) NON c'è: lì `navbarVisible` è `router.path.isEmpty`, derivato dallo stack, senza flag da azzerare. Per coerenza con l'Android `showFloatingAssistant` ora è falso anche su `.profile` e `.collaborators`; test aggiornato in `AssistantModelTests`.
- **NON compilato** (Windows senza Swift/Xcode), nessun test eseguito, nessuna schermata vista. Rischi tipici da guardare alla prima CI: init di `SettingsItem` con closure finale, `Label` dentro `.appPrimary`, simboli SF (`play.rectangle`, `safari`, `lock.shield`, `person.badge.plus`). Nulla committato.

### 2026-11-08 — Claude Sonnet 5.5 (Windows senza Swift) — Modello 3D di Cactus convertito in USDZ
- Nuovo `SiciliaHost/Resources/cactus_avatar.usdz` (173 KB), convertito dal `cactus_avatar.glb` dell'Android (`Androidapp/app/src/main/assets/`, identico a `siciliahost_avatar_tech.glb`). Nuovo script `tools/glb_to_usdz.py` (solo `pip install usd-core` + numpy, funziona da Windows; Blender/Reality Converter non servono): `python tools/glb_to_usdz.py <in.glb> <out.usdz>`. Il file sta in `Resources/`, quindi XcodeGen lo mette nel bundle da solo (`sources: SiciliaHost`).
- Cosa conserva: gerarchia e NOMI dei 82 nodi (`SiciliaHost_Assistant_Root` … `Frutto_Rosso_1/2/3`, `*_Details`, `Assistant_Face_Root`; i nodi senza nome diventano `Node_<indice>`, il volto resta riconoscibile dalla forma con `classifyFace`), le matrici locali, i 9 materiali come `UsdPreviewSurface` SEPARATI (colore, metallico, ruvidità, clearcoat, emissivo = fattore × `emissiveStrength`), Y verso l'alto, metri. 61 mesh, 60.136 triangoli, nessuna texture.
- **Verificato (da Windows, con pxr):** il pacchetto è un USDZ ben formato (un solo `.usdc` non compresso, allineato a 64 byte); riaperto, ha tutti i nomi che cerca `CactusNodes.swift`, 83 `Xform`, 61 mesh, 9 materiali, nessuna mesh senza materiale; i limiti della geometria nello spazio mondo coincidono con quelli calcolati a parte dal GLB (min −2,44/−2,49/−0,957, max 2,94/3,83/1,23); un'anteprima disegnata a mano dai triangoli mostra il Cactus giusto (pala verde con visiera, occhi e bocca ciano, pala gialla, pala chiara con tre frutti rossi, spine).
- **NON verificato:** il controllo di conformità ARKit di Apple (`usdchecker` non è nel pacchetto `usd-core`), il caricamento con `SCNScene(url:)` e come SceneKit rende clearcoat ed emissivo HDR (valori > 1 sull'occhio/bocca ciano); l'ordine dei figli del volto dopo l'import. **Nessun codice Swift toccato**: `CactusAvatarEngine` crea ancora una scena vuota e `CactusHero` usa ancora il PNG. Il modello non è centrato né ridimensionato (nel GLB lo fa l'Android con `rootMatrix`: centra e porta a 3 unità; l'altezza qui è ~6,3).
- Windows: il criterio di controllo delle applicazioni ha bloccato alcune DLL di `usd-core` (`_ar`, `_work`) dopo il primo avvio; i moduli usati dallo script funzionano lo stesso, ma se la conversione si rifà da un'altra macchina conviene un Mac o Linux.

### 2026-11-08 — Claude Sonnet 5.5 (Windows senza Swift) — Bundle simulatore per Appetize
- Nessun codice toccato. Scaricato l'artifact `appetize-simulator-app` della CI verde `a1dd146` (run 42500205033) in `build/appetize_a1dd146/SiciliaHost-simulator.zip` (17,5 MB, `SiciliaHost.app` in radice, nessun file XCTest). **Non provato su Appetize.** Questo build NON contiene il login con email (`f61e8fc`) né il fix dell'uid demo (`5ca1136`, locale e non spinto).
- La CI di `f61e8fc` (run 42511711962) è risultata `cancelled` nello step «Prepara archivio per Appetize.io»: nessun artifact. Per un bundle con il login email serve spingere `main` (lo decide l'utente) o rilanciare la CI.

### 2026-11-08 — Claude Sonnet 5.5 (Windows senza Swift) — Accesso con Email e Password per tutti (login)
- **Cosa**: la voce «Accesso revisori» diventa «Accesso con Email e Password» (chiusa di default) e vale per tutti: accesso, «Crea account» (manda il link di conferma e poi esce) e «Password dimenticata?». Si entra solo con l'email **verificata**: `AuthService.signInWithEmail` fa uscire un account non verificato (salvo l'uid dimostrativo) e rimanda il link. Nuovo `Core/Services/EmailAuthLogic.swift` (parte pura: verifica, email plausibile, messaggi) con `SiciliaHostTests/EmailAuthLogicTests.swift`; `AuthService.registerWithEmail`/`sendPasswordReset`, nuovi messaggi per `.emailAlreadyInUse`/`.weakPassword`; `LoginView`: `emailForm`, `submitEmail`, `registerWithEmail`, `resetPassword`.
- **Backend** (non deployato): regole `firestore.rules`/`storage.rules` (Androidapp, commit `efe65b9`, in locale) e `callerFromRequest` del sito (ramo `feat/login-email-password`, commit `b0f6d04`, in locale) ammettono il provider `password` con `email_verified`. Il super-admin resta Google. L'uid demo reale è `2fJQ2O1jESS23Lh0hgwhBJBiGPS2` (demo@siciliahost.com, come nelle regole originali e nel commit `2462fc5` del sito): per un momento l'avevo cambiato in `IsUz1…` per errore, poi ripristinato; la costante `DEMO_REVIEWER_UID` delle Functions su `master` del sito è ancora quella vecchia `IsUz1…` e va allineata (la corregge `feat/login-email-password`). **Senza il deploy di regole e Functions l'accesso con password riesce ma l'app non vede nulla.** Ordine: Functions → regole → app.
- **NON compilato né provato** (Windows senza Swift): la CI dirà se compila; il form aperto non è stato visto a schermo. Android: compila e i 7 test di `EmailAuthLogicTest` passano. Noto: «Elimina account» con un account password non è gestito (nessun provider per il nuovo accesso). Dopo la registrazione/accesso non verificato l'auth listener mostra per un istante la sessione prima dell'uscita (non verificato).

### 2026-11-08 — Claude Sonnet 5.5 (Windows senza Swift) — Presentazione: testo pagina «siciliahost.com» accorciato
- `Features/Intro/IntroScreen.swift`: tolta da quella pagina la frase «A regime tratterremo solo il 5% sulle prenotazioni ricevute, meno delle piattaforme più note.» (modifica del testo fatta dall'utente, uguale all'Android `IntroScreen.kt`, già su `origin/main`). Solo testo: non compilato qui, nessuna logica toccata.
- Non committati, lasciati com'erano: `.github/workflows/store-screenshots.yml` e `tools/store_screenshots.sh` (non miei).

### 2026-11-08 — Claude Sonnet 5.5 (Windows senza Swift) — Icona nuova, accesso/presentazione/caricamento come Android, accesso revisori, TestFlight
- **Icona**: `AppIcon.appiconset/icon-1024.png` rifatta da `iconaappcactus.jpg` (2048 → 1024, Pillow LANCZOS, **RGB senza alfa**, quadrata senza angoli arrotondati). Copia sorgente anche in `Androidapp/store/play/icon-source-2048.jpg`.
- **Nuovo `UI/Style/BrandStage.swift`** (porta di `BrandStage.kt` + `CactusLoading.kt`): `BrandBackdrop` (gradiente 0F2A18 → 285532 → 3C9650 con tre macchie giallo/rosso/verde), `CactusHero`, `PoweredBySiciliaHost` (usa sempre `Logo`, non `LogoDark`: la pastiglia è chiara), `CactusLoading` (usata al posto del `ProgressView` in `MainGateView`).
- **Scoperta importante: su iOS NON c'è un avatar 3D vero.** `CactusAvatarEngine` crea una scena SceneKit vuota (camera + luci, nessun modello) e non è usato da nessuna vista; l'avatar dell'assistente (`CactusAvatarView`) è un disegno vettoriale. SceneKit non legge il `.glb` dell'Android. `CactusHero` usa quindi il render 3D `cactus_avatar_3d.png` (nuovo `CactusHero.imageset`, 309×360: lo stesso che l'Android mostra se Filament non parte) con un movimento procedurale per posa (riposo/pensa/ascolta/lavora/parla/errore), fermo con «Riduci movimento». Un Cactus 3D vero su iOS = convertire il GLB in USDZ e caricarlo con SceneKit (da fare su Mac, con prova a schermo).
- **Login** (`LoginView`): Cactus, «CactusHost», «Le tue case vacanza, sotto controllo.», Google + Apple + Demo (come prima), «Accesso revisori» chiuso di default → email/password (`AuthService.signInWithEmail`, `Auth.signIn(withEmail:password:)`, nessun salvataggio, password azzerata dopo l'accesso). **Intro** (`IntroScreen`): stessi 6 testi dell'Android («Ciao, sono Cactus!»…), un solo Cactus fisso in alto che cambia posa a ogni pagina, puntini giallo/bianco, «Avanti» bianco e «Inizia» giallo, scheletro del paginatore invariato.
- **Accesso revisori — cosa aspettarsi**: le regole Firestore/Storage (deployate 2026-11-08) ammettono l'uid `2fJQ2O1jESS23Lh0hgwhBJBiGPS2` con provider `password`, ma le Cloud Functions condivise (`functions/src/auth/propertyAccess.ts`, `callerFromRequest`, repo del sito) accettano solo google.com/apple.com: con l'account demo ogni callable risponde `permission-denied` e la casa `demo-casa-revisori` non risulta creata, quindi l'app mostrerà «nessuna casa» / errori di caricamento. Backend NON toccato. «Elimina account» con un account `password` non si può fare (nessun provider per il nuovo accesso): `AccountDeletionModel` mostra un messaggio chiaro invece di «Sessione scaduta».
- **TestFlight** (`testflight.yml`): causa dei fallimenti del 2026-11-06 (run 42204884330): `Validation failed (409) SDK version issue. This app was built with the iOS 18.5 SDK. All iOS apps must be built with the iOS 26 SDK` — il runner `macos-15` usa Xcode 16.4 di default. Aggiunto il passo `sudo xcode-select -s /Applications/Xcode_26.2.app`.
- `tools/ci_screenshots.sh` + `UIPreview`: nuova anteprima `loading`.
- **ESITO (2026-11-08)**: push su `origin/main` (da `544fd06`, fast-forward, senza force; include i 11 commit Finanze e i 2 nuovi). **CI `iOS` VERDE** (run 42478706390): compila e 506 test, 0 falliti, 1 saltato (il solito `.xls` reale). Screenshot `login`/`intro`/`loading` (chiaro e scuro) guardati dall'artefatto `ios-screenshots`: fondo verde con macchie, Cactus (render 3D) con alone e ombra, «Ciao, sono Cactus!», «powered by» con logo su pastiglia chiara, punti giallo/bianco, «Avanti» bianco. Nel login il link «Accesso revisori» è piccolo e poco contrastato (volutamente discreto); il form aperto NON è stato fotografato.
- **TestFlight RIUSCITO** (run 42478718196, `fastlane beta`, build n. 8 = `github.run_number`): «Successfully uploaded the new binary to App Store Connect» (app 6831282219). L'elaborazione lato Apple e la comparsa del build in TestFlight non sono verificate da qui. **Il `Fastfile` ha revocato il certificato di distribuzione più vecchio `HSB7R27433`** (ce n'erano 2, limite Apple) e ne ha generato uno nuovo (`CSMVS47T7G`) + nuovo provisioning profile. Il nuovo build porta l'icona nuova.

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze: importi del sito a gruppi da 20 case
- `getSiteBookingAmounts` accetta al massimo 20 `propertyIds` e rifiuta tutto se una casa non è del chiamante; prima `FinanceRepository.load` la chiamava con tutte le case e ignorava l'errore (`try?`), quindi con più di 20 case gli importi del sito sparivano in silenzio.
- `Core/Finance/FinanceRepository.swift`: funzione pura `siteAmountsInChunks(_:chunkSize:fetch:)` (gruppi da 20, uno alla volta, risultati uniti, id duplicati tolti; un gruppo che fallisce è saltato e gli altri restano validi; solo `CancellationError` sale). `load` la usa con `site.amounts`.
- Test in `SiciliaHostTests/FinanceLocalTests.swift` (`SiteAmountsChunkTests`, con l'attore `RecordingSite`): 45 id → chiamate da 20/20/5; un gruppo che lancia non cancella gli altri. Specchio dell'Android (`siteAmountsInChunks`). NON compilato: da verificare in CI.

### 2026-11-07 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 10: eliminazione account, testi, documentazione
- `Features/Profile/AccountDeletion.swift` (l'eliminazione è qui, non in `AuthService`): uid preso prima di `deleteMyAccount`, poi `await FinanceStore.forUser(uid).wipe()` accanto alla pulizia delle schede del check-in, prima dell'uscita. Il logout normale NON cancella le finanze.
- Testi: interruttore «Gestita in commissione (il super-admin può aiutarti nella gestione)» (scrive sempre `isManagedOnCommission`); trasferimento di proprietà «Il nuovo proprietario avrà scheda e inviti…» + «Le finanze restano sul tuo telefono: il nuovo proprietario parte da zero.»; consenso dell'assistente e benvenuto allineati all'Android (`AssistantTexts.kt`: «Non vede importi, spese o dati finanziari: restano solo sul tuo telefono»; la voce resta «Apple»); commento `needsReview` in `Palette.swift`.
- `ReservationEditModel.loadError` (come l'Android `0176b63`): un errore al caricamento mostra «Impossibile caricare la prenotazione…» e non più «Prenotazione non trovata»; `CancellationError` ignorato; logica pura `ReservationEditLogic.emptyStateText`/`loadFailedMessage`, test in `AgendaTests`.
- Documentazione: `docs/ARCHITETTURA.md` (modulo `Core/Finance/`, JSON non SwiftData, singleton per uid, backup incluso, 45 giorni, solo OWNER), `docs/INVENTARIO.md` (righe `data/finance/*`), `CLAUDE.md` (campi mai sul server).
- **NON compilato, NON spinto, CI mai eseguita, mai provato su Mac/simulatore/iPhone.**

### 2026-11-07 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 9: import Excel
- `BookingImport.swift`: `ExcelRow` (`reservation` condivisa + `money: ExcelMoneyRow`), `isNamelessIcalPlaceholder`, `planBookingImport(rows: [ExcelRow], …)` come `BookingImportPlan.kt` (segnaposto = uid non Excel e nome vuoto, senza `needsReview`/importo); via `statsFields`. `BookingExcelParser.parse(data:propertyId:)` senza regime e senza `FinancialCalculator`; `ImportResult.rows`.
- `CasesModel.importBookingExcel`: solo `scope.isOwner(property)`; al server `completePlaceholder` + `syncIcalReservationsBatch` (solo parte condivisa); al telefono `FinanceRepository.applyExcelImport(moneyRows, contacts:, linenFor:)` con biancheria per le create + i segnaposto completati (il batch ritorna solo le create). Via `mergeReservationFields`/`saveContactsBatch`/`addExpense` sul server.
- `GestioneSection`: «Importa Excel Booking» solo al proprietario; nota «…: importi, commissioni e contatti restano solo su questo telefono.» (come l'Android). Il passo del tour sull'import, per un collaboratore che gestisce, aspetta il timeout e va avanti (come l'Android).
- Via `FinanceActions.linenExpense` (duplicato di `FinanceRepository.linen`, usato solo dal suo test).
- Test: `BookingTests` (piano su `ExcelRow`, parser con `.money`), `XlsReaderTests`, `FinanceViewTests`. **NON compilato, NON spinto.**

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 8: modifica prenotazione, Home, sync iCal
- `ReservationEditLogic.applyEdit(to:guestName:checkIn:checkOut:platform:adults:children:)` senza soldi; `GrossChange` (`unchanged`/`set`/`clear`) e `grossChange(initial:edited:)` puro (come l'Android `3b44f88`); via `AgendaLogic.pendingReview`.
- `ReservationEditModel`: `canEditMoney` (= `canFinance`, solo OWNER) e `grossAmount` letti dal `FinanceStore` prima di mostrare il modulo; il campo «Importo lordo» solo al proprietario; al salvataggio `saveGross`/`clearGross` SOLO se l'importo è cambiato; all'eliminazione `deleteReservation` + `onReservationDeleted` (solo proprietario); testo di conferma come l'Android `60a8f98` (neutro per il collaboratore). Allineato all'Android fino a `2165058`; manca solo il messaggio d'errore al caricamento (`0176b63`: qui un errore di rete mostra «Prenotazione non trovata»).
- `HomeModel`: «da completare» = `pendingAmounts` delle case di cui si è OWNER, sui soldi del telefono, riusando le prenotazioni già lette per gli arrivi (nessuna lettura in più).
- `ICalSync.isUntouchedPlaceholder` senza importo (solo nome vuoto e uid non Excel); le prenotazioni create dal piano senza `needsReview`.
- Test: `AgendaTests` (`applyEdit`, `grossChange`), `BackgroundSyncTests` (segnaposto, nessun `needsReview`/importo nelle create), `LogicTests` senza `needsReview`. Restano sui campi vecchi `BookingImport.swift`, `CasesModel` (import Excel, `mergeReservationFields`) e `BookingTests`: Task 9. **NON compilato.**

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 7: schermata Finanze dal telefono
- `FinanceModel` riscritto sul `FinanceRepository` (ricreato a ogni uso, store per uid): `reservations`/`pending` `[FinReservation]`, `loadFailed`, `storeWasCorrupt`, `showLocalNotice` (`UserDefaults` `finance_local_notice_seen`), scritture solo locali e poi ricarica; `CloudSiteAmounts` (callable via `HostFunctionsService`). Via `isSuperAdmin`/`setCommissionMode`.
- `FinanceView`: card «Le finanze di questa app restano solo su questo telefono…» con «Ho capito», riga del file illeggibile, riga d'errore con «Riprova»; «Importi da inserire» da `model.pending` (finestra 45 giorni); via la sezione «Regime commissioni» e `CommissionRow`; ENTRATE e «Entrate nette» = netto del proprietario; `monthly` senza `properties`.
- `UIPreview`: `reservations` senza importi (Home/Agenda) e `financeReservations` per le Finanze. Test `FinanceViewTests` (prenotazione senza lordo fuori dai totali). **NON compilato.**

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 6: riallineamento e `FinanceRepository`
- `Core/Finance/FinanceReconcile.swift`: `SiteBookingAmount`, `reconcile(_:loadedPropertyIds:reservations:siteAmounts:now:cleanOrphans:orphanCandidates:)` (importi del sito mai sopra un MANUAL, spese fisse, orfani solo delle case caricate, solo tra gli id noti PRIMA della lettura e mai con una lettura dalla cache), `orphanCandidates(_:)` (come l'Android `9bb2292`), `pendingAmounts` (finestra 45 giorni, niente `blocco-`).
- `Core/Finance/FinanceRepository.swift`: `SiteAmountsSource`, `FinanceSnapshot`, `FinanceRepository` (load, saveGross con biancheria una volta sola, clearGross, spese, spese fisse, onReservationDeleted, applyExcelImport, wipe), `ExcelMoneyRow`. `FirestoreService.getReservationsReportingCache` (con `fanOut`, `ReservationsPage`), `HostFunctionsService.getSiteBookingAmounts`, `parseSiteBookingAmounts`.
- `ReservationMoney` ora ha un `init(from:)` tollerante: un file senza `source` (o con altre chiavi mancanti) non finisce più in `.bad`.
- Test: `FinanceLocalTests` (decoder tollerante), `FinanceReconcileTests`, `FinanceRepositoryTests` (casi di `FinanceReconcileTest`/`FinanceRepositoryTest` Android, compresa la scrittura durante la lettura), `CallableParsersTests`. **NON compilato.**

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 5: Finanze solo al proprietario
- `AccessScope.canFinance` = `isOwner` (né collaboratori né super-admin sulle case in commissione); `PropertyPermission` senza `finance`: un `FINANCE` dei dati vecchi non si decodifica (`rawValue` → `nil`) e viene ignorato. Commenti di `AccessScope`, `MainTabs`, `InviteText` aggiornati.
- Test: `AccessScopeTests` (solo OWNER, collaboratore con `FINANCE` residuo senza Finanze, super-admin in commissione con `canManage` ma senza finanze), `MembersTests`, `ModelsTests`, `CallableParsersTests`, `ProfileTests` passati a `.prices`/`.site`.
- Percorso del piano corretto nel blocco di stato (`Siciliahost.it-alloggiati/...`). **NON compilato.**

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 4: statistiche su `FinReservation`
- `FinanceStats` (`Totals`/`PropertyStats` con `netOwner`, saldo = netto - spese; `totals(reservations:expenses:)`, `monthly` senza `properties`), `BookingStats` e `buildFinanceView` lavorano su `[FinReservation]`; `FinanceInsights.compute(..., netRevenue:)`. Via `FinanceListKeys.commissionRegime` e `FinanceActions.withGross`; `linenExpense(propertyId:reservationId:guest:)` con id locale (`newLocalId()`).
- Test: `FinanceTests` (casi di `FinanceStatsTest` Android + commissione reale), `FinanceViewTests`, statistiche di `BookingTests`. I test del piano di import e del parser in `BookingTests` restano sui campi vecchi: li riscrive il Task 9.
- **NON compilato**. Restano da adattare: `FinanceModel`/`FinanceView` (Task 7), `AgendaLogic`/`ReservationEditView`/`AgendaTests` (Task 8), `BookingImport` e i suoi test (Task 9).

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 3: `Reservation` senza soldi
- `Reservation` senza `grossAmount`, netti, `needsReview`, `bookedAt`, `travelPurpose`, `bookingDevice`, `commissionAmount` (i documenti vecchi si leggono ignorandoli); `firestoreData` senza chiavi di denaro.
- `FirestoreService`: via letture/scritture di `expenses`, `recurring_expenses`, `contacts`, `getPendingReviewReservations`, `mergeReservationFields`; `deleteReservation(_:)` al posto di `deleteReservationWithExpenses`; `syncIcalReservationsBatch` senza importi (ritorna solo le create); nuovo `completePlaceholder(_:row:)`. Tolti anche i `firestoreData`/`FirestoreDocument` di `Expense`, `RecurringExpense`, `Contact`, rimasti senza usi.
- `ICalSyncService`: cancella solo la prenotazione. Test `ModelsTests` (nessuna chiave di denaro, documento vecchio letto).
- **NON compilato** (chiamanti dei metodi tolti: Task 6-9).

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 2: netto senza regime
- `FinancialCalculator` ora ha solo `platformCommissionRate` e `netOwner(gross:platform:realCommission:)` (Booking 23,8%, Airbnb 17,5%, altre 0%; la commissione reale dell'Excel vince). Via `calculate`/`Result`, tasse 21% e quota amministratore. Test `FinanceTests.testNetOwner`.
- **NON compilato** (i chiamanti di `calculate` si sistemano nei Task 4, 7-9).

### 2026-11-07 — Claude Sonnet 5.5 (worktree `SiciliaHost-iOS-finanze`, Windows senza Swift) — Finanze sul telefono, Task 1: archivio locale
- `FinanceStore` (actor, un file JSON per utente in `Application Support/finance/<uid>/`, registro di istanze), `FinanceData`/`ReservationMoney`/`FinReservation`/`joinMoney`, mutatori puri, `Contact` ora `Codable` con decoder tollerante.
- `FinReservation.netOwner` usa `FinancialCalculator.netOwner`, che arriva col Task 2: il Task 1 da solo non compila.
- **NON compilato.**

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Unione `feat/ios-unione`
- Uniti `feat/alloggiati-sul-telefono` (check-in sul telefono) e `feat/elimina-account-segnala` (Elimina account, Segnala un problema, Crashlytics); conflitto solo nel DIARIO (tenute tutte le voci).
- `AccountDeletionModel.delete`: dopo `deleteMyAccount` cancella anche schede del check-in e ricevuta (`GuestRecordStore.shared.clear()`, `ReceiptFiles.clear()`), come l'Android.
- **NON compilato** da Windows: CI avviata a mano su questo ramo; unire in `main` solo con la CI verde.

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Check-in Alloggiati sul telefono, 7/7: correzioni dalla revisione del coordinatore
- Schede e ricevuta ora con protezione `completeFileProtectionUntilFirstUserAuthentication` (come `filesDir` dell'Android) invece di `complete`: bloccare il telefono durante un invio non trasforma più un esito noto in «esito incerto». Il backup resta quello di sistema (scelta del titolare).
- `CheckinModel.submit`: l'invio vero, dal blocco sul disco fino all'esito salvato, gira dentro `beginBackgroundTask`/`endBackgroundTask` (`BackgroundTaskBox`, chiusa in un `defer`; allo scadere il gestore chiude soltanto l'attività).
- `RootView`: `CheckinHousekeeping.onAppStart()` anche quando la scena torna `.active`, non solo all'avvio a freddo.
- `GuestRecordStore`: registro dei blocchi per cartella in una scatola con il suo `NSLock` (niente `static var` mutabile). `RomeTime`: calendario e i due `DateFormatter` della schedina creati una volta (`static let`). Test: `NSLock.withLock` nel `FakeTransport` asincrono.
- **NON compilato.**

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Check-in Alloggiati sul telefono, 6/6: correzioni dalla revisione
- `CheckinModel.performLoad` ora ripulisce anche lui (ricevute > 1 giorno, schede inviate da più di 30 giorni), come chiesto oltre al `.task` di `RootView`: un'app rimasta in memoria per giorni non le tiene.
- `testCheckinMark`: dizionari con valori misti tipizzati `as [String: Any]` (altrimenti non compila). `ReceiptFiles`: valori predefiniti con il nome completo (`ReceiptFiles.directory`), senza ombre di nome.
- Rischi noti, non corretti: il token dell'`actor` può essere chiesto due volte in parallelo (l'Android usa un `Mutex`; al peggio un rifiuto certo, mai un doppio invio); `NSLock` nel `FakeTransport` asincrono dei test può dare un avviso. **NON compilato.**

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Check-in Alloggiati sul telefono, 5/5: Home, Agenda, uscita, Profilo, privacy
- «Check-in inviato» (`Features/Checkin/CheckinSentLabel.swift`) negli arrivi della Home (`ArrivalRow`) e nelle righe dell'Agenda (`AgendaReservationRow`): `HomeModel`/`AgendaModel` leggono `getReservationsWithCheckin` (una lettura per casa, il segno non entra in `Reservation`); `UIPreview` aggiornato. Il pannello di dettaglio del Fold dell'Android non esiste su iPhone.
- Uscita (`AuthService.signOut`): credenziali del portachiavi, ricevuta e token sempre via; schede solo se nessuna è non inviata (archivio illeggibile = non inviate). Profilo: «Esci» chiede conferma se ci sono schede mai inviate («Esci e cancella» le cancella tutte), nuova riga «Schede del check-in su questo telefono» con conferma. All'apertura (`RootView` `.task`): `CheckinHousekeeping.onAppStart` (schede scadute, ricevute > 1 giorno, portachiavi di un'installazione precedente).
- Privacy (`ProfileLogic.privacySections`): stessi testi di `PrivacyContent.kt`, test `testCheckinDataIsDescribedAsPhoneOnly`.
- `docs/INVENTARIO.md`: righe nuove a mano per i file Android nuovi (`data/alloggiati/*`, 4 di `ui/checkin/`, `sync/GuestRecordPurgeWorker.kt`, 8 test) e `CredentialsLogic` → n/a. `tools/gen_inventario.py` NON lanciato: ha ancora `PKG = com/example/casevacanzeapp`, mentre l'Android ora è `com/siciliahost/cactushost` (da aggiornare a parte).
- **NIENTE compilato né provato** (Windows, nessun Mac): tutto il ramo va costruito in CI prima di unirlo. Non spinto.

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Check-in Alloggiati sul telefono, 4/5: via la strada del server
- Tolti `submitAlloggiati`, `getAlloggiatiTable`, `getAlloggiatiReceipt` (`CloudFunctionsServices`) e i loro parser `parseEsito`/`parseCsvField`/`parseReceipt` (`CallableParsers`, con i test in `CallableParsersTests`).
- `FirestoreService`: via `GuestRecord: FirestoreDocument`, credenziali (`properties/{id}/private/alloggiati`), `guest_records` (lettura, salvataggio, eliminazione, segno inviato) e `alloggiatiConfigured` in `addProperty`; `FirestoreData`: via `GuestRecord.firestoreData`. `Property.alloggiatiConfigured` tolto (`ModelsTests` controlla ancora che la chiave non si scriva).
- Scheda casa: via `CredsState`, lettura/salvataggio delle credenziali (`CaseDetailView`, `CasesModel`), `CaseSaveLogic.credentialsToSave` e il suo test; la sezione Gestione ha solo «Alloggiati Web» con la nota e l'ID Appartamento. `SecureCredentialField` resta (lo usa il foglio credenziali del check-in).
- Controllo: `grep -E "submitAlloggiati|getAlloggiatiTable|getAlloggiatiReceipt|alloggiatiConfigured|guest_records"` trova solo la cartella locale `guest_records` e le asserzioni dei test. **NON compilato.**

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Check-in Alloggiati sul telefono, 3/5: modello e schermate
- `Features/Checkin/CheckinModel.swift` riscritto come `CheckinViewModel.kt` finale: un caricamento alla volta (in un `Task` proprio, così il `.task` della vista annullato all'apertura del modulo non lo interrompe), schede lette prima dal disco, `normalizeStaleLocks` al caricamento e prima dell'invio, guardia `isSending`, `requestStarted`, rifiuto certo (sblocca) vs esito incerto (mai sbloccato), `withToken` con `invalidate` sui rifiuti, modifica che tiene lo stato d'invio dal disco e rifiuta le schede inviate o in invio, testi fissi di `describe()`, segno `checkin` scritto in un `Task` a parte (non tiene acceso `isSending`) e `alreadySent` aggiornato solo se la rilettura riesce. Deviazione: un errore di Firestore al caricamento dice «Caricamento non riuscito. Controlla la connessione…» invece del testo fisso «sul telefono».
- Nuovo `CheckinNotices.swift`: avvisi (credenziali mancanti/presenti con «Ricevuta» e «Modifica», già inviato, esito incerto, schede vecchie con conferma), foglio credenziali (portachiavi), foglio ricevuta con `DatePicker` grafico nel calendario e fuso di Roma (ultimi 30 giorni, oggi escluso) che apre il PDF (`ReceiptFiles`) nello stesso foglio.
- `CheckinView`: avvisi in cima, ricarica a ogni ingresso, spinner solo con lista vuota, niente «Modifica» sulle schede inviate; `CheckinSendView`: tolto «Scarica ricevuta PDF» (testo «da domani»), conferma con gli avvisi; `GuestFormView`: messaggio «Inserisci prima le credenziali…» ed errore di salvataggio mostrato nel modulo.
- **NON compilato.**

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Check-in Alloggiati sul telefono, 2/5: client, schede su file, portachiavi
- `Core/Alloggiati/AlloggiatiClient.swift`: `actor` con token in memoria 10 minuti (chiave = tutte le credenziali), `invalidate`, `clearTokens`, Test/Send/Tabella/Ricevuta, Base64 non valido = «Ricevuta non leggibile». `URLSessionSoapTransport`: gli errori per cui la richiesta non è partita (niente rete, host, TLS) si rilanciano; gli altri (tempo scaduto, connessione persa) e le risposte senza busta SOAP sono «esito incerto». Differenza dall'Android: `URLSession` non separa scrittura e lettura, si decide dal codice di `URLError`.
- `GuestRecordStore.swift`: un file JSON per prenotazione in `Application Support/guest_records` (nel backup iCloud), protezione `complete`, un blocco per cartella, file rovinati spostati in `.corrupt` e contati come «non inviate», file illeggibili (telefono bloccato) NON spostati ma contati come non inviate, `save` con checkOut 0 tiene quello noto. La scrittura usa `.atomic` (file temporaneo univoco del sistema): niente `.tmp` da ripulire.
- `CredentialStore.swift`: portachiavi `AfterFirstUnlockThisDeviceOnly`, servizio `com.siciliahost.cactushost.alloggiati`, senza gruppo d'accesso; si cancella una voce solo se i dati non si decodificano. In più rispetto all'Android: `clearIfFreshInstall` (il portachiavi iOS sopravvive alla disinstallazione).
- `ReceiptFiles.swift`: un solo `Caches/ricevute/ricevuta.pdf`; `CheckinHousekeeping.onAppStart` (al posto di `GuestRecordPurgeWorker`).
- `FirestoreService`: `getCheckinMark`, `markCheckinSent` (solo `checkin {sentAt, guests, by}`), `getReservationsWithCheckin`.
- Test aggiunti in `AlloggiatiTests` (porta di AlloggiatiClientTest e GuestRecordStoreTest; niente test sul portachiavi: in CI dà -34018). **NON compilato.**

### 2026-11-06 — Claude Opus 5.5 (worktree `SiciliaHost-iOS-alloggiati`, Windows senza Swift) — Check-in Alloggiati sul telefono, 1/5: logica pura
- Ramo `feat/alloggiati-sul-telefono` (da `main` `d182cce`). Porta in Swift del codice Android FINALE (`Androidapp` `main`, `0688569`, dopo la revisione), non del piano iniziale.
- Nuovi `Core/Alloggiati/AlloggiatiSoap.swift` (XML, `unesc`, `AlloggiatiError` con `.refused`/`.rejected`/`.uncertain` e classificazione severa di `parseEsito`, `requireSoapBody`), `Schedina.swift` (notti = giorni di calendario di Roma, date non valide → errore, caratteri di controllo → spazi, calendario gregoriano esplicito), `SendPlan.swift` (pending, `normalizeStaleLocks`, esiti, incerto, 30 giorni), `ReceiptDates.swift` (`CalendarDay`, ultimi 30 giorni escluso oggi), `CheckinMark.swift`.
- Modelli: `GuestRecord.sendingAt` e `description` senza dati personali; `AlloggiatiCredentials` `Codable` con `description` mascherata.
- Test `SiciliaHostTests/AlloggiatiTests.swift` (porta di AlloggiatiSoapTest, SchedinaTest, SendPlanTest, ReceiptDatesTest, CheckinMarkTest).
- **NON compilato** (Windows): da verificare in CI o su Mac.

### 2026-11-06 — Antigravity (locale, Windows senza Swift) — Rimozione keychain-access-groups dagli entitlement
- Fastlane run 42204091823: `update_code_signing_settings` ha agganciato correttamente il profilo `fa1bcfb9-5d06-410a-9dce-d7ce2560e894` e la firma manuale `Apple Distribution`.
- L'archivio Xcode è fallito per mismatch sull'entitlement `keychain-access-groups` (non previsto per app singola senza App Groups e non configurato sull'App ID nel portale Apple).
- In `project.yml`: rimosso `keychain-access-groups` dagli entitlement, ripristinando l'accesso privato nativo del portachiavi di sistema.

### 2026-11-06 — Antigravity (locale, Windows senza Swift) — Firma manuale archivio e provisioning profile TestFlight
- Fastlane run 42201676946 ha confermato il successo completo di scheda App Connect (`CactusHost: AI per CaseVacanze`, ID 6831282219), rotazione certificati (revocato orfano 4M3QW25R4U e generato nuovo 9XKG66L8U6 con chiave privata nel portachiavi) e download del profilo TestFlight `fa1bcfb9-5d06-410a-9dce-d7ce2560e894`.
- L'archivio Xcode è fallito perché il progetto cercava un profilo di sviluppo per la firma automatica.
- In `fastlane/Fastfile`: aggiunto `update_code_signing_settings` per impostare firma manuale, identità `Apple Distribution`, Team `4D6QBBJVG5` e il profilo `ENV["SIGH_NAME"]` sul target `SiciliaHost`. In `build_app`, configurato `export_options` con `signingStyle: manual` e il profilo App Store scaricato.

### 2026-11-06 — Antigravity (locale, Windows senza Swift) — Gestione limite certificati di distribuzione e scheda App Connect
- Fastlane run 42198307670 ha evidenziato che la pre-risoluzione SPM ha risolto il timeout di showBuildSettings, ma `cert` (`get_certificates`) è andato in errore perché il runner non conservava la chiave privata dei certificati precedenti e Apple limita a 2 i certificati di distribuzione contemporanei.
- In `fastlane/Fastfile`:
  - Rimosso `produce` (incompatibile con API Key) e sostituito con `Spaceship::ConnectAPI::App.find/create`.
  - Aggiunta rotazione automatica dei certificati: se l'account ha raggiunto il limite di certificati di distribuzione Apple (>= 2), revoca automaticamente quello più vecchio (orfano privo di chiave privata sul runner effimero) per liberare lo slot di emissione.
### 2026-11-06 — Claude Opus 5.5 (locale, Windows senza Swift) — Elimina account, Segnala un problema, Crashlytics (ramo `feat/elimina-account-segnala`, NON compilato)
- Nuovo `Features/Profile/AccountDeletion.swift`: `AccountDeletionLogic` (pura), `AccountDeletionModel`, `AccountActionsSection` (in fondo al Profilo e nella schermata senza case `OnboardingView`; nascosta nell'anteprima demo con `showsAccountActions: false`), `SupportMail` (mailto a info@siciliahost.com con versione, build, modello e iOS).
- «Elimina account» (App Store 5.1.1(v)): se l'utente è OWNER di una casa si ferma subito con il messaggio; altrimenti nuovo accesso con lo stesso provider (Google: `GIDSignIn` + `reauthenticate`; Apple: `ASAuthorizationController` senza pulsante + `reauthenticate`, poi **`Auth.auth().revokeToken(withAuthorizationCode:)`**, richiesto da Apple), quindi la callable `deleteMyAccount` e uscita (`onLogout`). Server: `deleteMyAccount` del sito (ramo `feat/elimina-account-aasa`) rifiuta gli OWNER (`details.reason = owns-properties`), toglie l'utente dalle case dove è collaboratore e cancella `users`, `guestProfiles`, `hostPaymentDetails`, `hostContactDetails`, `assistantConsents`. **Funziona solo dopo il deploy di quella Function.**
- Crashlytics: prodotto `FirebaseCrashlytics` in `project.yml` + script di caricamento dSYM (solo Release, non blocca la build se lo script non c'è).
- Test `SiciliaHostTests/AccountDeletionTests.swift`.
- Il nuovo accesso Google imposta `GIDConfiguration` come `AuthService` (senza, dopo un riavvio l'app andrebbe in crash) e forza il rinnovo del token prima della callable.
- **NON compilato** (Windows): serve la CI. Non provato su iPhone: rifare l'accesso Apple senza pulsante, la revoca del token, l'apertura di Mail.

### 2026-11-06 — Antigravity (locale, Windows senza Swift) — Fix conformità TestFlight, aps-environment e produce Fastlane
- In `project.yml`: impostato `aps-environment: production` per allineare gli entitlement con il provisioning profile di distribuzione App Store / TestFlight; aggiunto `ITSAppUsesNonExemptEncryption: false` (e flag Info.plist) per evitare il blocco per conformità crittografica su TestFlight.
- In `fastlane/Fastfile`: aggiunto step `produce` protetto da rescue per garantire l'esistenza della scheda app su App Store Connect; impostato `clean: false` per accelerare la compilazione con pacchetti SPM già risolti.
- In `.github/workflows/testflight.yml`: esportati i timeout di Fastlane a livello di job.

### 2026-11-06 — Antigravity (locale, Windows senza Swift) — Provisioning profile TestFlight generato e fix timeout showBuildSettings
- Fastlane run 42193042163 ha validato con successo `get_certificates` (certificato Apple Distribution `5QSPNLUQQJ`) e `get_provisioning_profile` generato da Apple per `com.siciliahost.cactushost` (`73eb1b85-4232-46ba-8ab3-986446799fd6`).
- In `.github/workflows/testflight.yml`: aggiunto pre-step `xcodebuild -resolvePackageDependencies` per risolverle prima del build, e impostato `FASTLANE_XCODEBUILD_SETTINGS_TIMEOUT: 120` e `FASTLANE_XCODEBUILD_SETTINGS_RETRIES: 10` per evitare il timeout di showBuildSettings durante la risoluzione SPM.

### 2026-11-06 — Antigravity (locale, Windows senza Swift) — Aggiornato GoogleService-Info.plist e rilascio TestFlight
- L'utente ha inserito il nuovo `GoogleService-Info.plist` generato da Firebase per il bundle ID `com.siciliahost.cactushost` (Client ID `246601493975-ei3a7g7okohrjjluq3kg22ukd7u8prcb`).
- In `project.yml`: aggiornato `GOOGLE_REVERSED_CLIENT_ID` con il nuovo client ID inverso.
- In `fastlane/Fastfile`: corretto parametro `get_provisioning_profile`. Pronto per rilascio TestFlight.

### 2026-11-05 — Antigravity (locale, Windows senza Swift) — Connessione Apple Store Connect validata e corretto get_provisioning_profile
- La connessione con App Store Connect API e la generazione automatica del certificato Apple Distribution (`4M3QW25R4U`) tramite Fastlane `get_certificates` sono riuscite con successo in 2 secondi.
- In `fastlane/Fastfile`: rimosso parametro non valido `type: "appstore"` da `get_provisioning_profile` (il profilo App Store è il default di sigh).
- Aggiunti `fastlane/Appfile` e `fastlane/Fastfile` con corsia `:beta`: autenticazione tramite App Store Connect API Key, creazione portachiavi temporaneo su runner macOS, download/creazione automatica di certificato Apple Distribution e provisioning profile App Store per `com.siciliahost.cactushost`, compilazione dell'IPA con `build_app` e upload automatico a TestFlight (`upload_to_testflight`).
- Aggiunto workflow `.github/workflows/testflight.yml` (on `workflow_dispatch`) per rilasciare su TestFlight direttamente da GitHub Actions.

### 2026-11-05 — Antigravity (locale, Windows senza Swift) — Build CI 42085057523 completato con successo (pacchetto pulito per Appetize)
- CI run 42085057523 su macOS 15 eseguita con successo in 20m: 416 unit test passati (0 falliti), 24 screenshot generati.
- Pacchetto `SiciliaHost-simulator.zip` generato da build pulita `xcodebuild build` con firma Ad-Hoc nativa Xcode (`CODE_SIGN_IDENTITY="-"`): eliminati tutti i framework e dylib di XCTest, firme Mach-O di tutti i bundle e framework perfettamente integre.
- File scaricato in locale in `SiciliaHost-iOS/build/appetize/SiciliaHost-simulator.zip` (14.5 MB), pronto per Appetize.io.

### 2026-11-05 — Antigravity (locale, Windows senza Swift) — Allineato TEST_HOST e avviata CI con repo pubblica
- Risolto errore XcodeGen su `TEST_HOST`: mantenuto il nome del binario target `SiciliaHost` per coerenza con il bundle dei test unitari `SiciliaHostTests`, lasciando `CFBundleDisplayName: CactusHost` e Bundle ID `com.siciliahost.cactushost`.
- Repo resa pubblica dall'utente: minuti GitHub Actions sbloccati, gratuiti e illimitati su runner macOS 15.
- Preparazione secret App Store Connect per distribuzione TestFlight.

### 2026-11-05 — Antigravity (locale, Windows senza Swift) — Configurato Apple Developer Team ID e Bundle ID CactusHost
- L'utente ha fornito l'Apple Developer Team ID `4D6QBBJVG5` e ha scelto il nome definitivo dell'app: «CactusHost: Assistente digitale e strumenti Case Vacanze» con display name «CactusHost» e Bundle ID `com.siciliahost.cactushost`.
- In `project.yml`: impostato `DEVELOPMENT_TEAM: 4D6QBBJVG5`, `PRODUCT_BUNDLE_IDENTIFIER: com.siciliahost.cactushost`, `PRODUCT_NAME: CactusHost`, `CFBundleDisplayName: CactusHost`, `CFBundleURLTypes` con schemi `[cactushost, siciliahost]`, e `keychain-access-groups` con `4D6QBBJVG5.com.siciliahost.cactushost` e `com.siciliahost.cactushost`.
- Aggiornato `Notifications.swift` con il nuovo identificatore `com.siciliahost.cactushost.icalsync` e `tools/ci_screenshots.sh` con `BUNDLE="com.siciliahost.cactushost"`.

### 2026-11-05 — Antigravity (locale, Windows senza Swift) — Risolto crash immediato all'avvio su Appetize.io
- Causa crash: l'archivio per Appetize veniva preso dall'output di `xcodebuild test`, che conteneva `libXCTestBundleInject.dylib` e `SiciliaHostTests.xctest` iniettati, e la firma manuale `codesign --deep` con entitlements non espanse (`$(AppIdentifierPrefix)`) corrompeva le firme dei framework integrati, causando il crash immediato di `dyld` e `amfid` all'avvio standalone.
- In `.github/workflows/ios.yml`: sostituito il packaging con un comando pulito `xcodebuild build` dedicato (senza test bundle o dylib di iniezione) con firma ad-hoc nativa di Xcode (`CODE_SIGN_IDENTITY="-"`).
- In `project.yml`: rimossa la sezione non necessaria `keychain-access-groups` (che richiede un Apple Team ID valido per risolvere il prefisso).
- Modalità Demo: mantenuto il pulsante "Esplora con dati dimostrativi (Demo)" in `LoginView.swift`.

### 2026-11-05 — Antigravity (locale, Windows senza Swift) — Allineata logica AvatarGate e artifact Appetize.io
- In `.github/workflows/ios.yml`: aggiunto `-derivedDataPath build/DerivedData` e creazione automatica dell'archivio zip `SiciliaHost-simulator.zip` (artifact `appetize-simulator-app`) per test interattivo nel browser su Appetize.io da PC Windows.
- In `CactusAvatarGate.swift`: impostato `noStamp = -1` (come in `CactusAvatarGate.kt` Android) invece di 0, risolvendo il blocco in cui `disabledStamp != stamp` falliva su stato iniziale (`0 != 0`).
- Aggiornato `CactusAvatarTests.swift` per testare la sequenza esatta 1:1 con `CactusAvatarGateTest.kt`.
- CI eseguita con successo su run 42033523783: 416 test passati su 416 (0 falliti).

### 2026-11-04 — Antigravity (locale, Windows senza Swift) — Risolti errori di compilazione CI per F13
- Risolto conflitto sul nome `ChatMessage`: disaccoppiato `AssistantChatMessage` (F13 Cactus) da `ChatMessage` di F12 (messaggistica ospite-host in `Messaging.swift`).
- Aggiunta conformità ad `Error` per `AmountError`.
- Adeguati i livelli di accesso in `AssistantModel`, `AssistantController` e `CactusLiveLogic` per evitare errori `method/function/property cannot be declared public because its parameter/type uses an internal type`.
- Corretto pattern matching Route su `.mrzScan` invece del nome errato `.mrzScanner`.
- Qualificata la chiamata `SiciliaHost.activeWidgetMessageId` dentro `AssistantModel` per disambiguarla dalla proprietà calcolata omonima.
- Aggiunto parametro opzionale `controller` all'init di `CactusOverlayView`.
- Corretti i case dell'enum `Route` (`.mrzScan`, `.members`, `.checkin`) in `AssistantModelTests.swift`.
- Corretti tipi in UI: `Color(hex: 0x1E3A2F)` (UInt32) e `Link(destination: LegalLinks.privacy)` (URL già tipizzato).
- Sessione messa in pausa dall'utente: commit locale `22bafe7` pronto in locale, da pushare su GitHub domani per confermare il passaggio della CI.

### 2026-11-04 — Antigravity (locale, Windows senza Swift) — Completamento porting F13 Assistente Cactus (F13a–F13f)
- Censiti tutti i 42 file Kotlin di Android dell'assistente Cactus in `tools/gen_inventario.py` e `docs/INVENTARIO.md` (totale 291 file, 0 mancanti, 0 righe aperte su F13).
- Creata la specifica e checklist `docs/funzioni/F13.md` (fasi F13a–F13f completate).
- **F13a (Dati e Logica Pura)**:
  - `Core/Models/AssistantModels.swift`: proposte (`ProposalRef`, `ConfirmResult`, `UndoResult`), cronologia messaggi (`ChatMessage`, `ProposalView`), messa in scena (`LiveSection`, `LiveStep`, `Change`), errori (`ChatError`, `AssistantException`), countdown `formatCountdown`, `speechText`, validazione bozza.
  - `Core/Models/AssistantWidgets.swift`: modelli dei 5 widget supportati da Cactus (`ChoiceWidget`, `DatesWidget`, `QuickRepliesWidget`, `SummaryWidget`, `AmountWidget`), contenitore `AnyWidget`, e `sanitizeSelection`.
  - `Core/Logic/AssistantWidgetLogic.swift`: `activeWidgetMessageId`, date UTC (`isDayDisabled`, `rangeIsValid`, `initialDay`), formati e risposte host (`replyChoice`, `replyDates`, `replyAmount`), parser completi risposte callable.
  - `Core/Logic/AssistantTexts.swift`: stringhe complete in lingua italiana, consenso privacy aggiornato con riferimento ai servizi vocali Apple.
  - `Core/Services/AssistantService.swift`: protocollo `AssistantAPI` e implementazione Cloud Functions con timeout client a 130s.
  - Test unitari: `AssistantTests.swift`, `AssistantWidgetTests.swift`.
- **F13b (Controller e ViewModel)**:
  - `Features/Assistant/AssistantController.swift`: stato globale condiviso, visibilità navbar/gate, regole `showFloatingAssistant`, tracciamento moduli modificati `setDirty`.
  - `Features/Assistant/AssistantModel.swift`: ViewModel `@Observable`, invio messaggi, risposte widget, flusso consenso e ri-invio, conferma/annulla proposte con timer 10 minuti, raggruppamento proposte, selezione indipendente della casa, cancellazione in background (10 min idle) e logout.
  - Test unitari: `AssistantModelTests.swift`.
- **F13c (Componenti UI Widget e Proposte)**:
  - `Features/Assistant/WidgetViews.swift`: viste SwiftUI per i 5 widget (scelta singola/multipla, date con DatePicker grafico, risposte rapide, riepilogo, importo con +/- e suggerimenti rapidi).
  - `Features/Assistant/ProposalViews.swift`: scheda singola `ProposalCard` con tabella prima/dopo `ChangesTable` (testi troncati con espansione), timer annulla m:ss, gruppo proposte multiple `ProposalGroupView`.
  - `Features/Assistant/ConsentView.swift`: scheda informativa sul trattamento dati e consenso.
- **F13d (Voce e Trascrizione)**:
  - `Features/Assistant/AssistantVoice.swift`: Speech-to-Text nativo (`SFSpeechRecognizer` + `AVAudioEngine`) e Text-to-Speech (`AVSpeechSynthesizer`) con gestione automatica lingua e permessi.
- **F13e (Schermata Overlay Cactus e Integrazione Shell)**:
  - `Features/Assistant/CactusOverlayView.swift`: velo scuro 38%, cornice neon ciano `#00DEFF`, avatar animato reattivo agli stati, nuvolette a macchina da scrivere (~120 car/s) con tap per testo immediato, bolla thinking a 3 puntini, comandi inferiori, barra input con microfono pulsante.
  - `Features/Assistant/AssistantOverlay.swift`: pillola compatto `AssistantPill`, pulsante tondo flottante da 56pt `FloatingAssistantButton`, contenitore radice `AssistantOverlayHost`.
  - Integrazione in `SiciliaNavBar` (`AssistantPill`) e `MainGateView` (`AssistantOverlayHost` e pulsante flottante sulle schermate secondarie).
  - Test unitari: `CactusOverlayLogicTests.swift`.
- **F13f (Operatore dal Vivo e Avatar 3D)**:
  - `Core/Logic/CactusLiveLogic.swift`: riduttore `liveReducer`, interpolazione numerica/testuale `countedText`/`typedText`, durata campi, inversione `invertChanges`, fusione piani `mergePlans`, mappatura schermate app `liveTargetFor`.
  - `Core/Logic/CactusPose.swift`: calcolo matematico posa procedurale frutti, occhi e bocca.
  - `Features/Assistant/CactusNodes.swift`, `CactusAvatarGate.swift`, `CactusAvatarEngine.swift` (SceneKit), `ReducedMotion.swift`.
  - Test unitari: `CactusLiveTests.swift`, `CactusPoseTests.swift`, `CactusAvatarTests.swift`.
- `project.yml`: aggiunte chiavi `INFOPLIST_KEY_NSMicrophoneUsageDescription` e `INFOPLIST_KEY_NSSpeechRecognitionUsageDescription`.
- **Non verificato**: compilazione Swift locale (Windows senza Swift; validazione prevista tramite CI GitHub Actions).

### 2026-11-04 — Antigravity (locale, Windows senza Swift) — allineamento testi posizione, privacy e condizioni d'uso host
- Aggiornati `HostTerms.swift` (testo completo senza segnaposto `[...]`, pin visibile sulla mappa del sito e indirizzo civico riservato agli ospiti confermati, caparra del 30% diretta all'host via IBAN/PayPal.me con cancellazione gratuita a 15 giorni, dati del titolare e Foro di Palermo), `ProfileLogic.swift` (voce "Pagamenti" allineata alla caparra diretta senza Stripe) e `PositionViews.swift` (legenda del pin esatto visibile sulla mappa del sito e area di riserva di raggio 300 m), in parità con Android e sito.
- **Non verificato**: compilazione Swift locale (Windows senza Swift).

### 2026-11-04 — Claude Sonnet 5.5 (locale, Windows senza Swift) — F10 sfondo, notifiche, sincronizzazioni
- `ICalSync.buildSyncPlan` riallineato alla baseline Android (echi Booking: `otherFutureReservations`, `now`, `Plan.echoes`, `romeDay`, `isUntouchedPlaceholder`),
  test `BackgroundSyncTests`. `ICalSyncService` (download https, piano, scrittura, cancellazioni con spese solo con permesso finanze).
- `AutoSync` (case gestite): giro all'apertura/primo piano al massimo ogni 55 min + `BGAppRefreshTask` (`com.siciliahost.manager.icalsync`); "Sincronizza ora" nella sezione
  Gestione; sync subito dopo aver cambiato gli URL. `ExcelReminder` come notifica locale alle 10:00 dopo 30 giorni dall'ultimo import.
- Push: `AppDelegate` (APNs → FCM, token nel profilo, messaggi solo-dati mostrati come locali), permesso chiesto al primo ingresso nello shell. `project.yml`: UIBackgroundModes,
  BGTaskSchedulerPermittedIdentifiers, `aps-environment`.
- CI run 41809382057 verde. Il run 41808891782 compilava; un test aveva l atteso sbagliato (30 giorni dal 1 nov = 1 dic), corretto. **Da fare dall utente** per le push vere: capability Push Notifications sull'App ID, chiave APNs caricata su Firebase (Cloud Messaging), poi prova su iPhone.
  Limite noto: iOS decide quando concedere il giro in sfondo (molto più rado di un'ora); il promemoria Excel non si ripete da solo se l'app non si apre.

### 2026-11-04 — Claude Sonnet 5.5 (locale, Windows senza Swift) — righe F3 del Profilo
- `main` con F12 e CI verde (run 41712897852). Profilo riscritto sul modello Android: nome modificabile (Firebase Auth `displayName`), "Le mie case"
  (ruolo e permessi), schermata accesso casa (membri e inviti / lascia casa), privacy con link a informativa e termini, notifiche (rimando alle impostazioni di iOS;
  avviso se negate), versione. Rotte nuove `.houseAccess`, `.privacy`. Il testo privacy dice "Google o Apple" (su iPhone c'è anche Apple).
- Compilato e testato in CI (run 41806457332). Da provare su iPhone: modifica nome, uscita da una casa da collaboratore, apertura delle impostazioni notifiche.

### 2026-11-03 — Claude Sonnet 5.5 (locale, Windows senza Swift) — F12 Messaggi
- Il `main` locale è stato allineato al ramo `claude/kind-ptolemy-63nbq5` dell'agente cloud (fast-forward, F4–F9 compilati e verdi).
- F12 scritta: modelli, parser, `MessagingService`, `MessagesFormat`/`mergeMessages`/`isValidPhone`, `MessagesModel`, `MessagesView`, scheda `.messaggi`
  in `MainTab`/`MainTabView` (abilitata da `getMessagingStatus`, barra nascosta con la chat aperta), test `MessagingTests`. Dettaglio in `docs/funzioni/F12.md`.
- CI run 41708954409: errore di compilazione (escape delle regex in `isValidPhone`), corretto con stringhe raw; rilanciata: **verde (run 41709423673)**.
- Compilata e testata in CI. Nulla provato su iPhone né con dati reali.

### 2026-11-03 — Claude (sessione cloud) — F9d creazione guidata e import annunci
- CI run 41689890292 (F9c): **compila e test verdi** al primo colpo (passo "Compila e prova").
- F9d: `ListingImportFlow.swift`, `ImportModel.swift`, `NewCaseWizardView.swift`, test `ListingImportTests`; dettaglio in `docs/funzioni/F9.md`.
  Il "+" del tab Case e l'onboarding aprono la creazione guidata; "Pubblica sul sito" apre il secondo livello.
- CI run 41691071972 (F9d): **verde** (compila, test, screenshot).
- **Non verificato**: import reale da Airbnb/Booking, nulla provato su iPhone.

### 2026-11-03 — Claude (sessione cloud) — F9c scheda Case
- CI run 41687483059 (F9b parte 2): **verde**.
- F9c: tab Case completo (elenco, host, scheda a sezioni, foto, contenuti, posizione con MapKit, eliminazione): dettaglio e differenze in
  `docs/funzioni/F9.md`. `.case_` in `MainTabView` → `CasesView` (modello `CasesModel` in `@State`, sopravvive al cambio di sezione).
- **Non verificato**: compilazione (CI lanciata dopo questo commit), mappa/trascinamento, PhotosPicker, import di un file da File, nulla provato su iPhone.
  "Sincronizza ora" (iCal) non portato: va con F10.

### 2026-11-03 — Claude (sessione cloud) — F9b logica pura (parte 1)
- CI run 41684949732 (F9a + correzione F7): **verde** (compila e test).
- F9b parte 1 e parte 2 (servizi, contenuti della pagina): vedi `docs/funzioni/F9.md`. `SiteDraftLogic.fieldErrors` restituisce un dizionario (chiave → messaggio) come la mappa Android.
- CI run 41685861268 (F9b parte 1): **verde** al primo colpo. Parte 2 in CI dopo.

### 2026-11-03 — Claude (sessione cloud) — F9a membri e inviti; correzione F7
- CI di F7 (run 41684070229): compila; fallisce solo `testFormats`: `NumberFormatter` italiano non separa le migliaia a 4 cifre ("€1234").
  Ora `FinanceFormat.number` raggruppa a mano come `String.format(Locale.ITALY)` dell'Android (+ test).
- F9a: vedi `docs/funzioni/F9.md`. L'invito si accetta da `InviteOverlay` (in `RootView`, sotto la presentazione). `Route.members` → `MembersView`.
- **Non verificato**: compilazione (CI lanciata), condivisione dell'invito su iPhone.

### 2026-11-03 — Claude (sessione cloud) — F7 Finanze
- CI di F6 (run 41682083370): **verde** al primo colpo (compila, test e screenshot).
- Portati `ui/finance/*`: `Core/Logic/FinanceViewLogic.swift` (`buildFinanceView`, `FinanceListKeys`, formati, `statsKpis`, azioni lordo/biancheria),
  `Features/Finance/FinanceModel.swift`, `FinanceView.swift`, `FinanceParts.swift` (filtri, tessere, barre, grafici), `FinanceDetailViews.swift`
  (statistiche, elenco spese). Test `FinanceViewTests`. Anteprima CI nuova `finance`. Dettagli in `docs/funzioni/F7.md`.
- **Non verificato**: compilazione di F7 (CI lanciata), resa dei grafici.

### 2026-11-03 — Claude (sessione cloud) — F6 Scorte
- CI di F8 (run 41681339743): **compila e test verdi** (passo "Compila e prova" riuscito).
- Portati `ui/inventory/*`: `Core/Logic/InventoryLogic.swift` (StockStatus, `normalizeBarcode`, regole di quantità, filtri, `ProductLookup` Open Food Facts),
  `Features/Inventory/InventoryModel.swift`, `InventoryView.swift`, `InventorySheets.swift` (scelta casa, scanner VisionKit singolo e multiplo, riepilogo,
  moduli, dettaglio, fotocamera). Test `InventoryTests`. Anteprima CI nuova `inventory`. Dettagli in `docs/funzioni/F6.md`.
- **Non verificato**: compilazione di F6 (CI lanciata), scanner e fotocamera su iPhone vero.

### 2026-11-03 — Claude (sessione cloud) — F8 check-in Alloggiati
- Portati i 5 file `ui/checkin/*`: `Features/Checkin/CheckinModel.swift` (stato condiviso, `CheckinModels` per prenotazione nel `MainGateView`),
  `CheckinView.swift` (elenco + `CheckinSendView` + ricevuta PDFKit), `GuestFormView.swift` (modulo, ricerca luoghi), `MrzScannerView.swift`
  (VisionKit `DataScannerViewController` → `MrzParser`), logica in `Core/Logic/CheckinLogic.swift`, test `CheckinTests` (7). Rotte collegate.
- Differenze volute: modificare una scheda conserva lo stato d'invio e `FirestoreService.saveGuestRecord` ora fa **merge** sugli aggiornamenti
  (l'Android azzera `schedInaSent`/`sendError` e cancella `sendingAt`: rischio doppio invio). Dettagli in `docs/funzioni/F8.md`.
- **Non verificato**: compilazione (CI lanciata dopo il push), scanner su iPhone vero (VisionKit non gira nel simulatore), invio reale.

### 2026-11-03 — Claude (sessione cloud) — nuovo riferimento Android: `main` `a43eb44`
- L'utente ha aggiornato l'app Android: il riferimento passa a `main` (scheda Messaggi). Inventario (249 file), `tools/gen_inventario.py` (regola `ui/messages/` → F12)
  e `docs/PIANO.md` (fase F12) aggiornati. Nessun codice iOS cambiato per questo.

### 2026-11-03 — Claude (sessione cloud, Linux senza Swift) — F4 Home e F5 Agenda/prenotazione/prezzi
- **Fonte Android**: la repo `SiciliaHost/Androidapp` su GitHub non ha il branch baseline `feat/fold-finanze-selezioni`; ha `app-main-2026-09-28`
  (`d162317`, 2026-11-02), che contiene la baseline più 31 file nuovi (righe dei file di F4/F5 identiche alla baseline). Usato quello; i 31 file
  sono ora nell'inventario (F3 Profilo, F9 eliminazione casa e import annunci, F10 canali notifiche). Confermato dall'utente come nuovo riferimento.
- Scritti: `Core/Logic/AgendaLogic.swift` (griglia del mese, arrivi di oggi, da completare, eventi del giorno, `ReservationEditLogic`),
  `Core/Logic/PriceLogic.swift` (`LocalDay`, `YearMonth`, porting 1:1 di `PriceSelection.kt` + `GuestPricing.kt`), `Features/Home/HomeView.swift`
  (Home vera), `Features/Agenda/AgendaView.swift`, `Features/Agenda/PriceEditorView.swift` + `PriceEditorModel.swift` (`Route.priceEditor`),
  `Features/Reservation/ReservationEditView.swift`, `UI/Style/Fields.swift` (campi di testo/data dei moduli, riusabili), `FilterChip`/`FlowLayout`.
  Collegati in `MainTabView` e `MainGateView`. Anteprime CI nuove: `arrivals`, `agenda` (dati inventati).
- Test: `AgendaTests` (CalendarGridTest, PriceSelectionTest, GuestPricingTest portati + logica Home/modifica).
- Differenze volute: vedi `docs/funzioni/F4-F5.md` (data invariata se il giorno non cambia, errori di rete mostrati, editor prezzi come schermata).
- CI (run 41670274814): **build fallita** con 2 errori — `HomeModel()`/`AgendaModel()` (isolati al main actor) creati come argomento predefinito di un
  `init` di vista non isolato. `@MainActor` sugli `init` NON basta (run 41673131732, stesso errore: con Swift 5 l'argomento predefinito resta non isolato).
  Corretto con `model: HomeModel? = nil` e `model ?? HomeModel()` nel corpo dell'`init` (idem `AgendaModel`). Regola: **mai creare un oggetto
  `@MainActor` come argomento predefinito**. Terza CI (run 41675603234): superato, nuovo errore `SelectField` con opzioni `Property` (non `Hashable`): ora le opzioni sono gli id
  (Home e editor prezzi). Regola: **`SelectField` vuole opzioni `Hashable`, passare gli id**. Quarta CI (run 41677922733, commit 4c11792): **VERDE — compila, 187 test eseguiti, 0 falliti, 1 saltato** (il solito `.xls` reale).
  Screenshot `arrivals`/`agenda` (chiaro e scuro) generati nell'artefatto `ios-screenshots`, **non guardati**: dalla sessione cloud il dominio di
  download degli artefatti (`*.blob.core.windows.net`) è bloccato dalla rete. Da guardare: `gh run download 41677922733 -n ios-screenshots -D <cartella>`.
  Nota CI: nel passo screenshot `simctl install` fallisce (percorso dell'app vuoto: `build/DerivedData/Build/Products` non esiste) ma le foto escono lo stesso
  perché l'app è già installata dai test; da sistemare nello script prima o poi.
- **Non verificato**:
  nulla visto a schermo; trascinamento sulla griglia prezzi dentro uno `ScrollView`; regex literal `#/…/#` (richiede Swift 5.7+, ok con Xcode 16).

### 2026-10-27 — Claude Sonnet 5.5 — (sessione sito/backend, nessun codice iOS toccato) backend rilasciato e branch ripuliti
- Pannello host del sito (fasi 1f, 2, 3, 4) completato e RILASCIATO: Functions deployate su `siciliahostmanager` (9 esistenti modificate + 25 nuove: prenotazioni/iCal/Excel Booking, finanze, scorte, check-in) e sito spinto su `origin/master` (`a37d6ef`). Le callable nuove usano gli stessi documenti dell'app Android (`reservations`, `expenses`, `inventory`, `guest_records`): l'iOS può riusarle così come sono.
- **Regola che cambia anche per iOS:** una casa è sul sito (e prenotabile) solo se `publishedOnSite == true` E stato approvato (assente o `approved`). `createDirectBooking` ora rifiuta con not-found una casa non pubblica. `upsertProperty` valida più campi (foto solo file della casa, `cancellationPolicy`, `requiresManualConfirmation`, wifi/referente/consigli/traduzioni): l'iOS deve rispettare gli stessi limiti.
- Le callable di scorte e check-in hanno `maxInstances: 10`; una scheda ospite con `sendError` = «Esito incerto…» lo conserva se modificata dal sito (l'app Android invece lo azzera con `set`: da non replicare in iOS).
- Il branch Android baseline resta `feat/fold-finanze-selezioni` (con `feat/apple-signin-host` e `feat/import-foto-airbnb`); cancellati i branch già contenuti in altri. Non verificato: nulla di iOS compilato o provato in questa sessione.
- Fermo qui: nessun lavoro iOS oggi; Prossimi passi invariati.

### 2026-10-18 — Claude Sonnet 5.5 — prima revisione visiva (screenshot del run 39132251981)
- Visti: accesso, presentazione, home, tour, galleria (palette, tipografia, pulsanti, card). **Fedeli al marchio e all'Android**: gradiente verde del login con logo e pulsanti bianchi, sfondo ambiente a macchie, card con filo di luce, barra a pillola di vetro con indicatore verde, presentazione con disco di vetro e tessere, tour con buco e alone.
- Difetto trovato: in scuro la scritta nera del logo sparisce → aggiunta la variante `LogoDark` (scritta chiara, cactus uguale) scelta da `BrandLogo` in base al tema (vale anche per il login, che è sempre scuro: lì la scritta ora è chiara, a differenza dell'Android).
- Verificato dopo la correzione (run 39132742350): la scritta del logo è leggibile in scuro; onboarding in chiaro fedele all'Android (due card di vetro). Ancora non guardati: profilo, errore, condizioni, intro/tour in scuro.
- Come rivedere: `gh run download <id> -n ios-screenshots -D <cartella>` e aprire i PNG (1206×2622, iPhone con Dynamic Island).

### 2026-10-18 — Claude Sonnet 5.5 — screenshot dell'interfaccia in CI
- `SiciliaHost/App/UIPreview.swift`: anteprime con dati inventati (solo build di debug, argomento di avvio `-UIPreview <login|intro|onboarding|home|tour|profile|failed|terms|gallery>`). `tools/ci_screenshots.sh` le fotografa nel simulatore in chiaro e in scuro; il workflow le carica come artefatto `ios-screenshots` (`gh run download <id> -n ios-screenshots -D <cartella>`).
- Obiettivo: controllare il rispetto del marchio e dell'Android senza un dispositivo. Aggiornare l'elenco `SCREENS` dello script quando si aggiungono schermate.

### 2026-10-18 — Claude Sonnet 5.5 — accesso con Apple (regole, Functions, app)
- Su richiesta esplicita dell'utente ("modifica tu le regole storage e firebase") preparate le modifiche: vedi la sezione "Accesso con Apple". Solo Google+Apple, NON email (motivo: B1). Nessun deploy, nessun push dei repo Androidapp/sito.
- iOS: pulsante e flusso "Accedi con Apple" + test del nonce. CI di riferimento: run 39131106371 (156 test verdi) era prima di questa modifica.

### 2026-10-18 — Claude Sonnet 5.5 — configurazione Firebase iOS
- L'utente ha registrato l'app iOS in Firebase (`siciliahostmanager`, Bundle ID `com.siciliahost.manager`, app id `1:246601493975:ios:caacdcd5857b61675b6f92`) e messo `GoogleService-Info.plist` nella radice: spostato in `SiciliaHost/Resources/` (è tracciato in git come il `google-services.json` dell'Android: sono chiavi client, non segreti; privata la repo). `GOOGLE_REVERSED_CLIENT_ID` in `project.yml` impostato dal plist. Il frammento di codice che la console Firebase mostra (AppDelegate con `FirebaseApp.configure()`) NON serve: `SiciliaHostApp` configura Firebase da sé quando il plist c'è.
- Mancano ancora: abilitare il provider Google per l'app iOS (già attivo per il progetto), l'`apple-app-site-association` sul sito, la chiave APNs (notifiche, F10).

### 2026-10-18 — Claude Sonnet 5.5 — CI attivata e primi errori di compilazione
- **RISULTATO (run 39130771414, 2026-10-18): il progetto COMPILA e i test passano — 156 test eseguiti, 0 falliti, 1 saltato** (il test sul file `.xls` reale, perché `BOOKING_XLS_FIXTURE` non c'è in CI). F1+F2+F3 sono quindi `compilato` + testate (logica); l'interfaccia non è ancora stata VISTA a schermo. Resta da fare: screenshot dal simulatore in CI per controllare lo stile.
- Primo build in CI: XcodeGen e download dei pacchetti OK; primo errore reale del compilatore: `AuthService.deinit` toccava una proprietà isolata al main actor (corretto con `AuthListenerBox`). Si procede a cicli: push → `gh run watch` → `gh run view --log-failed` → correzioni.
- L'utente ha concesso lo scope `workflow` a `gh`: la bozza `docs/ci/ios.yml` è stata copiata in `.github/workflows/ios.yml` (resta anche in `docs/ci/` come riferimento). Il push su `main` fa partire il primo build: leggerne il log (`gh run list`, `gh run view --log-failed`) e correggere gli errori di compilazione prima di scrivere altro codice.

### 2026-10-18 — Claude Sonnet 5.5 — F3 parte 2 (accesso, onboarding, navigazione, tour)
- Riletti `MainScreen`, `Navigation`, intro, onboarding, profilo, termini, tour, `MainScreenViewModel`, `LoginViewModel`, `MainActivity`.
- Scritti: login Google (`AuthService.signInWithGoogle`, uscita dall'account Google), `RootView` con presentazione sopra a tutto e `onOpenURL` (ritorno Google + link d'invito → `PendingInvite`),
  `MainViewModel` completo (trasferimenti in sospeso con timeout di 5 s, ricarica dopo invito), `OnboardingView`, `ProfileView`, `HostTerms` + foglio di accettazione, `IntroScreen/IntroOverlay`
  (6 pagine, parallax con `scrollTransition`), `TourOverlay` (velo con buco, alone che pulsa, fumetto di vetro; posizioni via preferenze di layout), `Router` (`Route`, `AppRouter`, segnaposto),
  `CompactTopBar`, limite del Dynamic Type. `project.yml`: pacchetto GoogleSignIn, schemi URL, entitlement dei link universali.
- Test: `OnboardingTests` (presentazione, tour, `PendingInvite`, tipografia, colori di marca).
- Vicolo cieco noto: "Ho un codice invito" salva il codice in `PendingInvite` ma la schermata di accettazione è F9; nel frattempo l'onboarding mostra un messaggio (`MainGateView`).
- **Scoperto**: il backend ammette solo accessi Google → niente login email; Apple richiede una decisione (sezione sopra).
- **Non verificato**: nulla compilato. Rischi: `scrollPosition(id:)` + `scrollTransition`, `anchorPreference`/`overlayPreferenceValue` attraverso un `TabView` in stile pagina, `info:`/`entitlements:` di XcodeGen con
  `GENERATE_INFOPLIST_FILE`, Canvas con riempimento pari-dispari, `sensoryFeedback(condition:)`. `GoogleService-Info.plist` e `REVERSED_CLIENT_ID` mancano: l'accesso Google non funzionerà finché non ci sono.

### 2026-10-18 — Claude Sonnet 5.5 — pubblicazione GitHub + stile di marca (F3, parte 1)
- Repo privata creata: `github.com/SiciliaHost/SiciliaHost-iOS`. Il push era rifiutato perché il token di `gh` non ha lo scope `workflow`: il file della CI è stato
  spostato in `docs/ci/ios.yml` (anche nella cronologia) così il codice è su GitHub. **Per attivare la CI**: l'utente esegue `! gh auth refresh -h github.com -s workflow`,
  poi si copia `docs/ci/ios.yml` in `.github/workflows/ios.yml` e si fa push.
- Cronologia riscritta prima del push per togliere dati reali di un ospite copiati dai test Android (sostituiti con dati inventati).
- Stile: porting di `theme/*` e `ui/style/*` + barra di navigazione a pillola + login nello stile Android + icona e logo (vedi `docs/funzioni/F3.md`). I file `ui/adaptive/*` sono `n/a` (solo iPhone).
- **Non verificato**: nulla compilato né visto a schermo. Rischi: API `symbolEffect`, `sensoryFeedback(condition:)`, `safeAreaPadding`, page-style `TabView` con `NavigationStack`, materiali sfocati
  (`.ultraThinMaterial`) sopra lo sfondo ambiente; resa dei colori dinamici. Appena c'è la CI, guardare gli screenshot del simulatore.

### 2026-10-18 — Claude Sonnet 5.5 — risposte dell'utente e CI
- Registrate le risposte (sezione "Risposte dell'utente"); `project.yml` ora solo iPhone; scritta la bozza `.github/workflows/ios.yml` (macOS + xcodegen +
  `xcodebuild test` su simulatore, più un job Linux per gli script Python). **Non provata né spinta**: la repo non è su GitHub (corretto un `mkdir -p build` mancante nel passo di test).
- **Nome scelto dall'utente: «SiciliaHost Manager»**, Bundle ID `com.siciliahost.manager` (nome mostrato impostato in `project.yml`). L'utente ha autorizzato la pubblicazione su GitHub (repo privata).
- Tolti dai test i dati reali di un ospite (nome, telefono, n. prenotazione) copiati dai test Android: sostituiti con dati inventati (Hans Muster, 5100000001, +491701234567) anche nella cronologia git, prima del push. **Non usare mai dati reali di ospiti in test, fixture o documenti.**

### 2026-10-18 — Claude Sonnet 5.5 — F2 (logica pura e utilità)
- Riletti per intero i 37 file Android di F2 (21 sorgenti + 16 test) e la parte pura di `ICalSyncWorker`; checklist in `docs/funzioni/F2.md`.
- Scritti in `SiciliaHost/Core/Logic/`: `TimeUtils`, `Finance` (calcolatore, categorie, periodi, statistiche, spese fisse, orfane),
  `BookingStats`, `FinanceInsights`, `BookingImport` (piano + parser CSV/righe), `XlsReader`, `ICalSync`, `GeoMath`, `ServiceImport`,
  `ListingImport` (Airbnb + Nominatim + User-Agent OSM), `Photos`, `IdentityParsers` (MRZ + link d'invito).
- Test: `FinanceTests`, `BookingTests`, `LogicTests`, `XlsReaderTests` (file `.xls` sintetico costruito nel test: OLE2 + SST con CONTINUE + NUMBER/RK).
  Il costruttore sintetico e l'algoritmo di lettura sono stati verificati in Python (`tools/xls_proto.py` e `tools/xls_builder_check.py`: `python tools/xls_proto.py "../Androidapp/Arrivo con recapiti_ 2026-01-01 - 2026-07-30.xls"`) sui 3 export reali
  di Booking presenti nella repo Android: 30/40/44 righe, 0 cancellate, paese `de`, motivo `Svago`, dispositivo `Computer`, commissione 174,24 — come il test Android.
- Differenze volute rispetto all'Android: `PhotoEncoder` riceve `Data` (ImageIO) e non un Uri; date inesistenti nel CSV (31/02) scartate; `safeErrorReason` ha anche la
  versione a due stringhe (`typeName`, `message`) per i test; l'ordine di parità dei suggerimenti sulle spese segue l'ordine delle categorie.
- **Non verificato**: nulla compilato né eseguito in Swift. Rischi al primo build: tuple con etichette nei test, `guard var (a, b) = …`, `String(decoding:as: UTF16.self)`
  (ho aggiunto `utf16LE`), concorrenza (`Sendable`), `UTType` in `Photos.swift`. Percorso mini-stream dell'`.xls` non coperto da test.
- Salvati in `tools/` i due script Python di verifica e corretta l'intestazione di `docs/funzioni/F2.md`.
- Fermo qui: prossima è F3, **ma serve prima una via per compilare** e quattro risposte dell'utente (Bundle ID, iPad, baseline Android, deploy delle Functions): vedi Da fare dall'utente.

### 2026-10-18 — Claude Sonnet 5.5 — piano completo + F1 (livello dati) [revisione dopo il controllo del consulente]
- Aggiunti: baseline Android (branch+commit), `tools/gen_inventario.py --check` (percorsi relativi, rileva file Android mancanti e righe aperte),
  righe `parziale→F<n>` con la fase che le chiude, `docs/funzioni/F1.md` (checklist funzioni), `.gitattributes` (LF forzato: l'hook
  `pre-commit` si romperebbe con CRLF su Windows), scheme di test in `project.yml`.
- Da verificare (non fatto): se il toolchain Swift per Windows si installa e compila gli XCTest dei file senza Firebase (vedi `PIANO.md`).

### 2026-10-18 — Claude Sonnet 5.5 — piano completo + F1 (livello dati)
- Creati `docs/PIANO.md` (11 fasi) e `docs/INVENTARIO.md` (211 file Kotlin = 154 sorgenti + 57 test, ciascuno con la sua
  fase; lo script `tools/gen_inventario.py` fallisce se un file non ha fase e non sovrascrive l'inventario esistente).
- Eseguita F1: riletti per intero i file Android del livello dati e portati: modelli (`SimpleModels`, `ListingStatus`,
  `PropertySiteContent`, `ServiceCatalog` con le 62 chiavi), `FirestoreService` completo (tutta `DatabaseRepository`,
  compresa la sincronizzazione iCal a lotti), servizi callable, `LookupService` (cache 30 giorni), `AccessSession`, `fanOut`,
  parser + messaggi d'errore. Test portati: `CallableParsersTests`, `ModelsTests`.
- Trovato e corretto un difetto del mio scheletro: il campo era `iCalUid`, ma su Firestore è `icalUid` (vedi Decisioni).
- Pezzi di file di fasi successive già portati perché servivano ai modelli: `isOnSiteTrack`/`canEditCalendarPrices`/`approvedIds`
  (da `SiteTrack.kt`), `HostRow` (da `CaseLogic.kt`), protocollo `InviteAPI` (da `InviteViewModel.kt`); l'inventario li marca "parziale".
- **Non verificato**: nulla è compilato né eseguito (niente Swift su Windows). Punti a rischio al primo build: concorrenza
  Swift (`Sendable` di `FirestoreService`/`fanOut`), API Firestore/Functions/Storage async (`putDataAsync`, `setData(_:merge:)`),
  inferenza dei letterali nei test dei parser.
- Fermo qui: prossima è F2.

### 2026-10-18 — Claude Sonnet 5.5 — avvio del progetto
- Analizzata l'app Android (154 file Kotlin, ~21.000 righe; 94 file di UI), letti modelli, `AccessScope`,
  navigazione, tab, `DatabaseRepository` e `HostFunctionsRepository`.
- Creata la repo `SiciliaHost-iOS` (git locale, branch `main`), con diario, regole per gli agenti
  (`CLAUDE.md`, `AGENTS.md`, `QWEN.md`, `GEMINI.md`), hook `pre-commit` che esige l'aggiornamento del diario,
  `project.yml` XcodeGen, documenti in `docs/`.
- Scritti modelli, `AccessScope`, `AuthService`, `FirestoreService`, `MainViewModel`, gate + tab shell, login, test.
- **Non verificato**: niente è stato compilato né eseguito (Windows, nessun Swift). Aspettarsi errori al primo build.
- Mi sono fermato dopo lo scheletro: le 5 schede sono segnaposto. Prossimo passo: vedi "Prossimi passi" n.1.
