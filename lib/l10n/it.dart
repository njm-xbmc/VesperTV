/// Italian UI strings, keyed by the English text in the code (see l10n.dart).
///
/// Standard Italian. TV labels are often narrow, so short forms are used on
/// purpose (AGG., G/V/P for standings, etc.). Keep every `{placeholder}`
/// exactly as in the key. `{s}` is an English-style plural "s" filled in by
/// the code; Italian plurals don't work that way (canale/canali), so those
/// strings are phrased to avoid it.
const Map<String, String> kIt = {
  'Channel link':
      'Link del canale',
  'Copy link':
      'Copia link',
  'Link copied':
      'Link copiato',
  'Channel not found for this link':
      'Nessun canale trovato per questo link',
  'Title not found for this link':
      'Nessun titolo trovato per questo link',
  "Titles opened from other apps":
      "Titoli aperti da altre app",
  "When another app (a launcher such as Vesper Home) opens a movie or show that both Media Hub and your playlists have: ask each time, or open its Media Hub page or its playlist page right away. A title only one of them has opens there.":
      "Quando un'altra app (un launcher come Vesper Home) apre un film o una serie che hanno sia Media Hub sia le tue playlist: chiedi ogni volta, oppure apri subito la sua pagina di Media Hub o la sua pagina nella playlist. Un titolo che ha solo uno dei due si apre lì.",
  "My playlists":
      "Le mie playlist",
  'Opening this link on an Android device with VesperTV plays this channel. Use it in a remote or automation app.':
      'Aprendo questo link su un dispositivo Android con VesperTV parte questo canale. Usalo in un\'app di telecomando o automazione.',
  "New episodes": "Nuovi episodi",
  "Notify me": "Avvisami",
  "NEW": "NUOVO",
  "Airs today": "In onda oggi",
  "Airs tomorrow": "In onda domani",
  "Airs in {count} days": "In onda tra {count} giorni",
  "{code} is available": "{code} è disponibile",
  "{count} new episodes - {code} is available":
      "{count} nuovi episodi - {code} è disponibile",
  "You'll be told when a new episode is out":
      "Riceverai un avviso quando esce un nuovo episodio",
  "New episode alerts off for this show":
      "Avvisi dei nuovi episodi disattivati per questa serie",
  "This show's Media Hub source was removed.":
      "La fonte Media Hub di questa serie è stata rimossa.",
  "Discord": "Discord",
  "Direct support through Discord": "Supporto diretto su Discord",
  "Questions, help with setup, feature ideas and release news: join the VesperTV community on Discord.":
      "Domande, aiuto con la configurazione, idee e novità sulle versioni: unisciti alla community di VesperTV su Discord.",
  "VesperTV is free, with no ads. See how you can help keep it running.":
      "VesperTV è gratuito, senza pubblicità. Scopri come aiutarlo ad andare avanti.",
  "Show a test popup": "Mostra un popup di prova",
  "A sample goal alert for 8 seconds.":
      "Un avviso gol di esempio per 8 secondi.",
  "Guide": "Guida",
  "Live TV guide layout, full-screen video, compact rows":
      "Layout della guida, video a schermo intero, righe compatte",
  "{n} titles": "{n} titoli",
  "No game at this time": "Nessuna partita a quest'ora",
  "Wide cards": "Schede larghe",
  "Movies and TV Shows rows show bigger 16:9 cards with the backdrop. A title without one shows its poster until the provider sends it.":
      "Le righe di Film e Serie TV mostrano schede 16:9 più grandi con l'immagine di sfondo. Un titolo senza sfondo mostra la locandina finché il fornitore non lo invia.",
  "Open groups as expanded catalog": "Apri i gruppi come catalogo esteso",
  "Movies and TV Shows groups open the full poster grid instead of the rows.":
      "I gruppi Film e Serie TV aprono la griglia completa di locandine invece delle righe.",
  "Compact guide": "Guida compatta",
  "Shorter Timeline rows so more channels fit in the same space.":
      "Righe più basse nella timeline per mostrare più canali.",
  "Preview on highlight": "Anteprima alla selezione",
  "The channel you stop on plays in the preview and in Home's mini player, without pressing OK. OK again opens it full screen.":
      "Il canale su cui ti fermi va in onda nell'anteprima e nel mini player della Home, senza premere OK. Premendo di nuovo OK si apre a schermo intero.",
  "Transparent popups": "Popup trasparenti",
  "Reminders and goal alerts lose their background and outline, keeping only the logo and text.":
      "Promemoria e avvisi gol perdono sfondo e contorno, mantenendo solo logo e testo.",
  "Use with playlist": "Usa con la playlist",
  "Save EPG URL": "Salva URL della guida",
  "Custom EPG URL saved.": "URL guida personalizzato salvato.",
  "Custom EPG URL cleared.": "URL guida personalizzato rimosso.",
  "Pick a playlist, then paste a third-party XMLTV link. Leave it blank to use the guide of that playlist. A channel is only filled in when the ids in the feed match the playlist.":
      "Scegli una playlist, poi incolla un link XMLTV di terze parti. Lascia vuoto per usare la guida della playlist. Un canale si compila solo se gli id della fonte corrispondono a quelli della playlist.",
  // Sports Trak quality preference (moved from the league bar).
  "Prefer higher-quality channels among game matches":
      "Preferisci i canali di qualità superiore tra quelli della partita",
  "On by default. Your saved channel choices still come first. Turn this off to keep the usual match order. Saved for this viewer.":
      "Attivo per impostazione predefinita. I canali scelti e salvati mantengono la priorità. Disattiva per mantenere il normale ordine delle corrispondenze. Salvato per questo profilo.",
  // Android phone player touch lock.
  "Lock touch controls": "Blocca i comandi touch",
  "Unlock touch controls": "Sblocca i comandi touch",
  "Touch controls locked": "Comandi touch bloccati",
  // Media Hub custom posters.
  "Add {imdb_id} or {tmdb_id} where the title goes.":
      "Aggiungi {imdb_id} o {tmdb_id} dove va il titolo.",
  "Custom posters": "Locandine personalizzate",
  "Custom posters off: Media Hub shows the sources' posters.":
      "Locandine personalizzate disattivate: Media Hub mostra le locandine delle fonti.",
  "Example: {url}": "Esempio: {url}",
  "Media Hub posters from a poster service":
      "Locandine di Media Hub da un servizio di locandine",
  "Poster address": "Indirizzo delle locandine",
  "Saved. Media Hub posters now come from this address.":
      "Salvato. Le locandine di Media Hub ora arrivano da questo indirizzo.",
  "Show Media Hub posters from a poster service of your choice, for example one that adds ratings. Paste its poster address with {imdb_id} (or {tmdb_id}) where the title goes; include your own key if the service needs one.":
      "Mostra le locandine di Media Hub dal servizio che preferisci, per esempio uno che aggiunge i voti. Incolla il suo indirizzo delle locandine con {imdb_id} (o {tmdb_id}) dove va il titolo; includi la tua chiave se il servizio la richiede.",
  "Turn off": "Disattiva",
  "When a title has no matching ID, its normal poster is shown. Leave empty to turn it off.":
      "Se un titolo non ha l'identificativo richiesto, viene mostrata la sua locandina normale. Lascia vuoto per disattivare.",
  // Media Hub experience (progressive sources, rows, discovery).
  "Add your TMDB key for collections and cast credits":
      "Aggiungi la tua chiave TMDB per collezioni e cast",
  "Airs {date}": "In onda {date}",
  "All sources": "Tutte le fonti",
  "Any source": "Qualsiasi fonte",
  "Auto-play preferred stream": "Riproduci automaticamente il flusso preferito",
  "Cast and credits": "Cast e crediti",
  "Collection": "Collezione",
  "Continue series": "Continua la serie",
  "Could not load credits.": "Impossibile caricare i crediti.",
  "Could not load this title. Try again.":
      "Impossibile caricare questo titolo. Riprova.",
  "Customize": "Personalizza",
  "Customize Media Hub": "Personalizza Media Hub",
  "Customize rows": "Personalizza righe",
  "Explore more": "Esplora altro",
  "Explore this genre": "Esplora questo genere",
  "Hide a row without disabling its playback source.":
      "Nascondi una riga senza disattivarne la fonte di riproduzione.",
  "Hide row": "Nascondi riga",
  "If no stream matches, choose one manually. Format and language information comes from your sources.":
      "Se nessun flusso corrisponde, scegline uno manualmente. Le informazioni su formato e lingua provengono dalle tue fonti.",
  "Leave empty to reset": "Lascia vuoto per ripristinare",
  "Loading": "Caricamento",
  "Loading recommendations…": "Caricamento consigli…",
  "Looking for streams…": "Ricerca flussi…",
  "Maximum quality": "Qualità massima",
  "Any language": "Qualsiasi lingua",
  "Any quality": "Qualsiasi qualità",
  "Media Hub audio language": "Lingua audio di Media Hub",
  "More like this": "Altri simili",
  "No compatible source for this title. Add a playback source in Media Hub settings.":
      "Nessuna fonte compatibile per questo titolo. Aggiungi una fonte di riproduzione nelle impostazioni di Media Hub.",
  "No credits found.": "Nessun credito trovato.",
  "No results": "Nessun risultato",
  "No streams": "Nessun flusso",
  "Pin row": "Fissa riga",
  "Playback preferences": "Preferenze di riproduzione",
  "Prefer SDR": "Preferisci SDR",
  "Preferred source": "Fonte preferita",
  "Rename row": "Rinomina riga",
  "Results": "Risultati",
  "Retry recommendations": "Riprova i consigli",
  "Search sources": "Fonti di ricerca",
  "Show row": "Mostra riga",
  "Sources": "Fonti",
  "Servers": "Server",
  "Sources · searching…": "Fonti · ricerca…",
  "Unavailable": "Non disponibile",
  "subtitles": "sottotitoli",
  // Sports matchup information and activation.
  "Key stats": "Statistiche chiave",
  "Latest goal": "Ultimo gol",
  "Last play": "Ultima azione",
  "Game situation": "Situazione della partita",
  "OK: watch here  ·  Hold: pick the channel":
      "OK: guarda qui  ·  Tieni premuto: scegli il canale",
  "Click: watch here  ·  Hold: pick the channel":
      "Clic: guarda qui  ·  Tieni premuto: scegli il canale",
  "Open full Live TV": "Apri TV in diretta completa",
  // Startup profile selector.
  "Launch with profiles selector": "Avvia con il selettore dei profili",
  'Also behind "Who is watching?"': 'Anche dietro «Chi sta guardando?»',
  'Shows while your profile is highlighted. Needs Launch with profiles selector (Settings > Profiles & startup).':
      'Appare quando il tuo profilo è evidenziato. Richiede Avvia con il selettore dei profili (Impostazioni > Profili e avvio).',
  "Choose a profile after the splash, before the app opens. Applies from the next start.":
      "Scegli un profilo dopo la schermata iniziale, prima di aprire l’app. Si applica dal prossimo avvio.",
  "Lock": "Blocco",
  "Lock with PIN": "Blocca con PIN",
  "Opening this profile asks for the parental PIN. After VesperTV starts or was left for a while, it shows \"Who is watching?\" instead.":
      "Aprire questo profilo richiede il PIN parentale. Quando VesperTV si avvia o è stato lasciato per un po', mostra invece «Chi sta guardando?».",
  "Lock profiles again": "Blocca di nuovo i profili",
  "For profiles with Lock with PIN on: how long VesperTV can be left before it shows \"Who is watching?\" again.":
      "Per i profili con «Blocca con PIN»: quanto tempo VesperTV può restare lasciato prima di mostrare di nuovo «Chi sta guardando?».",
  "Every time VesperTV is left": "Ogni volta che si esce da VesperTV",
  "After 1 minute": "Dopo 1 minuto",
  "After {n} minutes": "Dopo {n} minuti",
  "After 1 hour": "Dopo 1 ora",
  "Who is watching?": "Chi sta guardando?",
  "Choose your profile to get started.": "Scegli il tuo profilo per iniziare.",
  "Welcome, {name}": "Benvenuto, {name}",
  "Could not switch profile. Please try again.":
      "Impossibile cambiare profilo. Riprova.",

  "Sports Mode": "Modalità Sport",
  "Make Sports Trak your home, with your top five leagues at the side.":
      "Usa Sports Trak come pagina iniziale, con i tuoi primi cinque campionati a lato.",
  "Could not change Sports Mode. Try again.":
      "Impossibile cambiare la modalità Sport. Riprova.",
  // Media Hub source cards.
  "Enabled": "Attiva",
  "Media server": "Server multimediale",
  "Tracker lists": "Liste di monitoraggio",
  "Catalogs only": "Solo cataloghi",
  "Streams only": "Solo flussi",
  "Catalogs + streams": "Cataloghi + flussi",
  "Provides video playback": "Fornisce la riproduzione video",
  "Refresh Media Hub after changing Other.":
      "Aggiorna Media Hub dopo aver modificato Altro.",
  "Playback sources": "Sorgenti di riproduzione",
  "These sources provide the video when you press Play.":
      "Queste sorgenti forniscono il video quando premi Riproduci.",
  "No playback sources yet.": "Nessuna sorgente di riproduzione.",
  "Catalogs & lists": "Cataloghi e liste",
  "Discover titles here; playback comes from your sources above.":
      "Scopri i titoli qui; la riproduzione usa le sorgenti qui sopra.",
  "Popular · New · Featured": "Popolari · Novità · In evidenza",
  "Catalogs for stream-only sources":
      "Cataloghi per sorgenti che offrono solo flussi",
  "Hold OK on Enabled to remove a source.":
      "Tieni premuto OK su Attiva per rimuovere una sorgente.",
  "Show under Other keeps a source behind the Other genre filter in Movies and TV Shows.":
      "Mostra in Altro colloca una sorgente nel filtro di genere Altro in Film e Serie TV.",

  "Remove from history": "Rimuovi dalla cronologia",
  "Automatically play the largest file":
      "Riproduci automaticamente il file più grande",
  "Use the largest known file size when starting a title. Resume keeps your selected stream.":
      "Scegli il file di dimensione nota maggiore all’avvio. La ripresa mantiene il flusso selezionato.",
  "IPTV copies in Sources": "Copie IPTV nelle Fonti",
  "Faster downloads for big files": "Download più veloce dei file grandi",
  "Big movie files (4K remuxes) download over up to 3 connections at once when one connection is slower than the movie needs, so a slow server doesn't freeze the picture.":
      "I file di film grandi (remux 4K) si scaricano su fino a 3 connessioni insieme quando una sola è più lenta di quanto serve al film, così un server lento non blocca l'immagine.",
  "When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.":
      "Quando avvii un film o un episodio di Media Hub, l'elenco Fonti offre anche lo stesso titolo dalle tue playlist IPTV (abbinato per nome e anno, o per id TMDB). Disattivato per impostazione predefinita.",
  "Prefer highest quality": "Preferisci la qualità più alta",
  "Remind me for every game: {team}": "Ricordami ogni partita: {team}",
  "Stop team reminders: {team}": "Disattiva promemoria: {team}",
  "Remind me": "Ricordamelo",
  "Cancel reminder": "Annulla promemoria",
  "15 minutes before and at game time (while VesperTV is open)":
      "15 minuti prima e all’inizio della partita (con VesperTV aperto)",
  "Reminder set": "Promemoria impostato",
  "Reminder cancelled": "Promemoria annullato",
  "Could not save reminder.": "Impossibile salvare il promemoria.",
  "This game has already started.": "Questa partita è già iniziata.",
  "Your team: {home} vs {away}": "La tua squadra: {home} contro {away}",
  "Starts in 15 minutes": "Inizia tra 15 minuti",
  "Is about to start": "Sta per iniziare",

  "Display": "Schermo",
  "Match the TV to the video's frame rate and resolution":
      "Adatta il televisore alla frequenza dei fotogrammi e alla risoluzione del video",
  "Match frame rate": "Adatta frequenza fotogrammi",
  "Switches the TV to the video's frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again. Leaving the app gives the TV its own setting back.":
      "Porta il televisore alla frequenza dei fotogrammi del video pochi secondi dopo l’avvio (50 Hz per i canali britannici ed europei, 24 Hz per i film), per un movimento fluido. Lo schermo diventa nero per un secondo o due durante il cambio; i canali con la stessa frequenza non cambiano più. Uscendo dall’app il televisore torna alla sua impostazione.",
  "Only switch between 50 and 60 Hz": "Cambia solo tra 50 e 60 Hz",
  "Films at 24 frames per second keep the current rate, so fewer switches.":
      "I film a 24 fotogrammi al secondo mantengono la frequenza attuale: meno cambi.",
  "Match resolution": "Adatta risoluzione",
  "Switches the TV to the video's resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.":
      "Porta il televisore alla risoluzione del video (1080p, 4K…) così l’upscaling lo fa il televisore. Disattivato: questo dispositivo scala ogni video alla sua risoluzione attuale.",
  "Stream HDR": "HDR dello stream",
  "No (SDR)": "No (SDR)",
  "Home": "Home",
  "Today's games": "Partite di oggi",
  "Recent channels": "Canali recenti",
  "Recent recordings": "Registrazioni recenti",
  "Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.":
      "Le tue ultime registrazioni in una fila della Home. OK ne riproduce una, tieni premuto OK per riprodurla o eliminarla. Solo per questo profilo.",
  "Favourite channels": "Canali preferiti",
  "New movies": "Nuovi film",
  "New TV shows": "Nuove serie",
  'Series': "Serie TV",
  "Series{tab}": "Serie TV{tab}",
  "Open by default": "Apri come predefinito",
  "Move": "Sposta",
  "Move to More": "Sposta in Altro",
  "Move to tabs": "Sposta nelle schede",
  "Open by default…": "Apri come predefinito…",
  "Reset tab order": "Ripristina l'ordine delle schede",
  "Tab order": "Ordine delle schede",
  "Tab order (left column)": "Ordine delle schede (colonna sinistra)",
  "On Demand": "On demand",
  "On Demand opens on": "On demand apre",
  "Movie": "Film",
  "Move row up": "Sposta la riga su",
  "Move row down": "Sposta la riga giù",
  "Hide this row": "Nascondi questa riga",
  "Edit Home rows…": "Modifica righe della Home…",
  "Home rows": "Righe della Home",
  "Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.":
      "Ancora niente. Guarda un canale, un film o una serie e comparirà nella Home.",
  "Native video surface (beta)": "Superficie video nativa (beta)",
  "Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.":
      "Mostra l’immagine come le app TV native, per un HDR sbiadito o lampi verdi sotto la guida (Fire TV Cube, NVIDIA Shield). Riavvia l’app dopo averlo cambiato. Se l’immagine manca, è nel posto sbagliato o i menu appaiono male, disattivalo e inviaci un log.",
  "Close the app completely and open it again to apply this change.":
      "Chiudi completamente l’app e riaprila per applicare questa modifica.",
  "Green flicker fix (test)": "Correzione sfarfallio verde (test)",
  "For green flashes on the picture while the guide or a menu is over it (NVIDIA Shield). Unlike Compatibility video it keeps HDR. Applies from the next channel. If the guide or menus disappear behind the video, turn it off.":
      "Per i lampi verdi sull’immagine quando la guida o un menu è sopra (NVIDIA Shield). A differenza di Video compatibile mantiene l’HDR. Si applica dal canale successivo. Se la guida o i menu spariscono dietro il video, disattivalo.",
  'Automatic: on for this device.':
      'Automatico: attivo per questo dispositivo.',
  '1 hour': '1 ora',
  '{h} hours': '{h} ore',

  'Sort groups': 'Ordina gruppi',
  'Provider order': 'Ordine del fornitore',
  'Name A–Z': 'Nome A–Z',
  'Name Z–A': 'Nome Z–A',

  // ── Startup / catalog sync ───────────────────────────────────────────
  'Starting...': "Avvio…",
  'Content updated': "Contenuti aggiornati",
  'Startup failed:\n{bootstrapError}': "Avvio non riuscito:\n{bootstrapError}",
  'Retry': "Riprova",
  'Your catalog has never been fully synced.':
      "Il catalogo non è mai stato sincronizzato del tutto.",
  'Your catalog was last fully synced earlier today.':
      "Ultima sincronizzazione completa del catalogo: oggi, poco fa.",
  'Your catalog was last fully synced {days} day{s} ago.':
      "Ultima sincronizzazione completa del catalogo: {days} g fa.",
  'Update content now?': "Aggiornare i contenuti adesso?",
  'This can take a few minutes on a large catalog. Skipping opens the app with what\'s already cached.':
      "Con un catalogo grande può richiedere qualche minuto. Se salti, l'app si apre con ciò che è già in cache.",
  'Skip for now': "Non ora",
  'Update': "Aggiorna",
  'Loading movies & TV shows...': "Caricamento di film e serie…",
  'Connecting to server...': "Connessione al server…",
  'Updating Content': "Aggiornamento contenuti",
  '{done} / {total} categories': "{done} / {total} categorie",
  'This happens every few days to keep your catalog current — everyday launches open straight in.':
      "Succede ogni pochi giorni per tenere aggiornato il catalogo; negli altri giorni l'app si apre subito.",
  'Re-checks every visible category for new content. This can take a few minutes on a large catalog.':
      "Ricontrolla ogni categoria visibile in cerca di nuovi contenuti. Con un catalogo grande può richiedere qualche minuto.",
  'Cancel': "Annulla",

  // ── Multiview ────────────────────────────────────────────────────────
  'Multiview': "Multivista",
  'Layout': "Layout",
  '2 channels': "2 canali",
  '4 channels': "4 canali",
  '= audio — click a channel to switch':
      "= audio — clicca un canale per cambiare",
  'Reload': "Ricarica",
  'Change channel': "Cambia canale",
  'Remove': "Rimuovi",
  'Search channels...': "Cerca canali…",
  'Before you start': "Prima di iniziare",
  'Every screen in Multiview is its own connection to your provider. Your playlist must allow at least as many connections as screens you open (see Max connections in Playlist Manager).\n\nIf two screens share an account that allows only one connection, they keep kicking each other off and will freeze or buffer. Tip: use channels from different playlists, one per account.\n\nA screen that freezes restarts on its own. If it doesn\'t, press OK on it and choose Reload.':
      "Ogni schermo della Multivista è una connessione separata al tuo provider. La tua lista deve consentire almeno tante connessioni quanti sono gli schermi aperti (vedi Connessioni max. in Gestione liste).\n\nSe due schermi condividono un account che consente una sola connessione, si scollegano a vicenda e si bloccano o vanno in buffering. Consiglio: usa canali di liste diverse, una per account.\n\nUno schermo bloccato si riavvia da solo. Se non succede, premi OK su di esso e scegli Ricarica.",
  'Don\'t show this again': "Non mostrare più",
  'OK': "OK",
  'Couldn\'t start that channel': "Impossibile avviare il canale",
  'This box can\'t decode this many full-HD screens at once. Close a screen, or pick an HD or SD version of a channel.':
      "Questo dispositivo non riesce a decodificare così tanti schermi Full HD insieme. Chiudi uno schermo o scegli una versione HD o SD di un canale.",
  'For 3 or 4 screens, 720p channels play smoothest.':
      "Con 3 o 4 schermi, i canali a 720p sono i più fluidi.",
  'Screen {n} now plays a 720p copy: {name}':
      "Lo schermo {n} passa a una copia a 720p: {name}",
  'Multiview frame saver': "Risparmio fotogrammi Multiview",
  'Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can\'t keep up.':
      "Gli schermi Multiview senza audio saltano un fotogramma su due (un canale a 50 fps va a 25), così il dispositivo può decodificare più schermi insieme. Lo schermo con l'audio mostra sempre tutti i fotogrammi. Auto: solo quando il dispositivo non tiene il passo.",
  'Always': "Sempre",
  'Auto (on)': "Auto (attivo)",
  'Frame saver': "Risparmio fotogrammi",
  'Frame saver on: silent screens skip every other frame so this box can keep up.':
      "Risparmio fotogrammi attivo: gli schermi senza audio saltano un fotogramma su due perché il dispositivo tenga il passo.",
  'Full screen': "Schermo intero",
  'Windowed': "In finestra",
  '4 screens': "4 schermi",
  '1 + 3 screens': "1 + 3 schermi",
  'Move to the big screen': "Sposta sullo schermo grande",
  'Swap mode': "Modalità scambio",
  'SWAP': "SCAMBIO",
  'Arrows swap · OK or Back to finish': "Frecce: scambia · OK o Indietro: fine",
  '2 screens': "2 schermi",
  '= audio — Select to switch, hold Select for options':
      "= audio — OK per cambiare, tieni premuto OK per le opzioni",
  'Pick a channel': "Scegli un canale",
  'No channels found': "Nessun canale trovato",
  'Open in Multiview': "Apri in Multivista",

  // ── Player ───────────────────────────────────────────────────────────
  'Recall — recently watched': "Recenti — visti di recente",
  'No other live channels watched yet this session.':
      "Nessun altro canale in diretta visto in questa sessione.",
  'Recall — go back to a recent channel': "Recenti — torna a un canale recente",
  'Remove from favorites': "Rimuovi dai preferiti",
  'Add to favorites': "Aggiungi ai preferiti",
  'Reload channel': "Ricarica canale",
  'Previous episode': "Episodio precedente",
  'Next episode': "Episodio successivo",
  'Ending now': "In chiusura",
  '{minutes} min left': "Mancano {minutes} min",
  'Back': "Indietro",
  'Fit to screen': "Adatta allo schermo",
  'Fill screen': "Riempi lo schermo",
  'Closed captions (CC) — if the channel broadcasts them':
      "Sottotitoli (CC) — se il canale li trasmette",
  'Up Next': "A seguire",
  'Playing in {countdown}s': "Riproduzione tra {countdown} s",
  'Playing now...': "Riproduzione…",
  'Play now': "Riproduci ora",
  'Dismiss': "Ignora",
  'Select a channel to start watching': "Scegli un canale per iniziare",
  'Switch to {p}: {name}': "Passa a {p}: {name}",
  'Switch to {playlistName}: {name}': "Passa a {playlistName}: {name}",
  'Technical details': "Dettagli tecnici",
  "This is a Dolby Vision video, and this device can't play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.":
      "Questo video è in Dolby Vision e questo dispositivo non può riprodurre questo tipo di Dolby Vision. Scegli una versione senza DV (HDR10 o SDR) se la tua fonte ne offre una.",
  "This channel is protected (DRM) and couldn't be unlocked. The keys in your playlist may be out of date, or this device can't play this kind of protection.":
      "Questo canale è protetto (DRM) e non è stato possibile sbloccarlo. Le chiavi della tua playlist potrebbero essere scadute, oppure questo dispositivo non supporta questo tipo di protezione.",
  "The server sent an empty answer instead of the video. This channel may only play in its own country.":
      "Il server ha inviato una risposta vuota invece del video. Questo canale potrebbe essere visibile solo nel suo paese.",
  "This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.":
      "Questo flusso continuava a interrompersi e a ripartire, quindi la riproduzione è stata fermata. Riprova il canale tra poco o scegline un altro.",
  'This device\'s video decoder couldn\'t play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.':
      "Il decoder video di questo dispositivo non è riuscito a riprodurre questo flusso; probabilmente è 4K HDR (HEVC 10 bit). Se il tuo provider offre una versione HD (non 4K) di questo canale o titolo, prova quella. Se un'altra app riproduce questo flusso su questo dispositivo, segnalacelo con una foto dei dettagli tecnici qui sotto.",
  'Playback error:\n{raw}': "Errore di riproduzione:\n{raw}",
  "Server error {code}": "Errore del server {code}",
  "The provider's server had a problem. Try again in a moment.":
      "Il server del provider ha avuto un problema. Riprova tra un momento.",
  "The provider refused the stream: check that your account is active and not already in use on another device.":
      "Il provider ha rifiutato lo stream: verifica che il tuo account sia attivo e non già in uso su un altro dispositivo.",
  "The provider has no stream at this address: the channel or title may have been removed.":
      "Il provider non ha nessuno stream a questo indirizzo: il canale o il titolo potrebbe essere stato rimosso.",
  "The provider rejected the request.":
      "Il provider ha rifiutato la richiesta.",
  "Couldn't reach the provider's server. Check your internet connection, or the server may be down.":
      "Impossibile raggiungere il server del provider. Controlla la connessione a Internet, oppure il server potrebbe essere inattivo.",
  "Couldn't find the provider's server address. Check your internet connection or DNS settings, or try again later.":
      "Impossibile trovare l'indirizzo del server del provider. Controlla la connessione a Internet o le impostazioni DNS, oppure riprova più tardi.",
  'Subtitles': "Sottotitoli",
  "1 game": "1 partita",
  "{live} live": "{live} in diretta",
  "Leagues with games": "Campionati con partite",
  "All leagues": "Tutti i campionati",
  "{n} games": "{n} partite",
  "{n} games · {live} live": "{n} partite · {live} in diretta",
  "No games": "Nessuna partita",
  "Favourite networks": "Reti preferite",
  "Favourite this network": "Aggiungi questa rete ai preferiti",
  "Remove from favourite networks": "Rimuovi dalle reti preferite",
  "Networks": "Reti",
  "Other sports channels": "Altri canali sportivi",
  "On now": "In onda",
  "Programmes": "Programmi",
  "No channel matches these filters.":
      "Nessun canale corrisponde a questi filtri.",
  "No sports channels found in your playlists.":
      "Nessun canale sportivo trovato nelle tue playlist.",
  "Empty list: hold OK on any channel card to add it here.":
      "Lista vuota: tieni premuto OK su una scheda canale per aggiungerla qui.",
  "OK · Full screen   Hold OK · Pick a channel   Back · Stop":
      "OK · Schermo intero   Tieni OK · Scegli un canale   Indietro · Ferma",
  "OK · Preview   Hold OK · Pick a channel or add to a list":
      "OK · Anteprima   Tieni OK · Scegli un canale o aggiungilo a una lista",
  "See all": "Vedi tutto",
  "Update automatically": "Aggiorna automaticamente",
  "Live stream format: HLS": "Formato dello streaming live: HLS",
  "Off: MPEG-TS (default, fastest start). On: HLS, like the HLS option in TiviMate. Plays about 10 seconds further behind live, but hides servers that send live TV in bursts. Applies from the next channel.":
      "Disattivato: MPEG-TS (predefinito, avvio più rapido). Attivato: HLS, come l'opzione HLS di TiviMate. Va circa 10 secondi più indietro rispetto alla diretta, ma nasconde i server che inviano la TV in diretta a scatti. Vale dal canale successivo.",
  "On: when an update is due, it runs at launch without asking. Off: the app asks \"Update content now?\" first.":
      "Attivo: quando un aggiornamento è dovuto, parte all'avvio senza chiedere. Disattivo: l'app chiede prima «Aggiornare i contenuti ora?».",
  "Open on": "Apri su",
  "{section}. Where the app opens after starting. With \"Resume last channel in full screen\" on, the channel then plays in the background instead.":
      "{section}. Dove si apre l'app all'avvio. Con «Riprendi l'ultimo canale a schermo intero» attivo, il canale viene riprodotto in sottofondo.",
  "Subtitle size": "Dimensione sottotitoli",
  "Enter a name first": "Inserisci prima un nome",
  "Dolby Vision (profile {p}, no HDR10 fallback)":
      "Dolby Vision (profilo {p}, senza fallback HDR10)",
  "Dolby Vision (profile {p}, HDR10 compatible)":
      "Dolby Vision (profilo {p}, compatibile HDR10)",
  "Dolby Vision (profile {p}, HLG compatible)":
      "Dolby Vision (profilo {p}, compatibile HLG)",
  "Dolby Vision (profile {p})": "Dolby Vision (profilo {p})",
  "Extra small": "Molto piccola",
  "Small": "Piccola",
  "Normal": "Normale",
  "Large": "Grande",
  "Extra large": "Molto grande",
  'Off': "Disattivati",
  'Forced': "Forzati",
  'Online': 'Online',
  'Search online subtitles': 'Cerca sottotitoli online',
  'From your add-ons (Settings > Playlists & sources > Online subtitles)':
      'Dai tuoi componenti (Impostazioni > Playlist e sorgenti > Sottotitoli online)',
  'Online subtitles': 'Sottotitoli online',
  'No subtitles found for this title.':
      'Nessun sottotitolo trovato per questo titolo.',
  "Couldn't download that subtitle. Try another.":
      'Impossibile scaricare questo sottotitolo. Provane un altro.',
  'Add-ons': 'Componenti aggiuntivi',
  'Online subtitles in more languages': 'Sottotitoli online in più lingue',
  'Remove {name}?': 'Rimuovere {name}?',
  "That link isn't a subtitle add-on (only subtitle add-ons are supported).":
      'Questo link non è un componente di sottotitoli (sono supportati solo quelli).',
  'That add-on is already in the list.': "Questo componente è già nell'elenco.",
  '{name} added.': '{name} aggiunto.',
  "Add-ons find subtitles online for movies and episodes, in many languages. They are free community services, separate from your provider — VesperTV only uses them for subtitles. Turn one on, then pick \"Search online subtitles\" in the player's Subtitles button.":
      'I componenti aggiuntivi trovano sottotitoli online per film ed episodi, in molte lingue. Sono servizi gratuiti della community, separati dal tuo provider — VesperTV li usa solo per i sottotitoli. Attivane uno, poi scegli «Cerca sottotitoli online» nel pulsante Sottotitoli del player.',
  'Subtitle add-ons': 'Componenti per sottotitoli',
  'Subtitles in 60+ languages from OpenSubtitles.org':
      'Sottotitoli in oltre 60 lingue da OpenSubtitles.org',
  'Hold OK to remove': 'Tieni premuto OK per rimuovere',
  'Add an add-on': 'Aggiungi un componente',
  'Add-on link (ends with manifest.json)':
      'Link del componente (termina con manifest.json)',
  'Only subtitle add-ons work here. When one is on, the title and episode you are watching are sent to it to find subtitles; nothing else is shared.':
      "Qui funzionano solo componenti per sottotitoli. Quando uno è attivo, gli vengono inviati il titolo e l'episodio che guardi per trovare i sottotitoli; non viene condiviso nient'altro.",
  'Looking for {language} subtitles…': "Cerco sottotitoli in {language}…",
  'No {language} subtitles for this title.':
      "Nessun sottotitolo in {language} per questo titolo.",
  'No {language} subtitles online for this title.':
      "Nessun sottotitolo in {language} online per questo titolo.",
  'Track {id}': "Traccia {id}",
  'Audio {n}': "Audio {n}",
  'Audio Track': "Traccia audio",
  'Audio track': "Traccia audio",

  // ── Catalog / browse ─────────────────────────────────────────────────
  'Sort': "Ordina",
  'Default': "Predefinito",
  'A to Z': "A-Z",
  'Z to A': "Z-A",
  'Rating (high to low)': "Voto (dal più alto)",
  'Date added/updated': "Data aggiunta/agg.",
  'Fetching TMDB release dates... {done}/{total}':
      "Recupero date di uscita da TMDB… {done}/{total}",
  'Added to Favorites': "Aggiunto ai preferiti",
  'Removed from Favorites': "Rimosso dai preferiti",
  'No items in this group.': "Nessun elemento in questo gruppo.",
  'Re-checks your M3U playlist URL(s) for new content.':
      "Ricontrolla l'URL delle tue liste M3U in cerca di nuovi contenuti.",
  'Set your playlist source in Settings first.':
      "Prima imposta la tua lista nelle Impostazioni.",
  'Continue Watching': "Continua a guardare",
  'Search': "Cerca",
  'Update content': "Agg. contenuti",
  'Update EPG now': "Agg. guida",
  'Settings': "Impostazioni",
  'No TV shows found. Pick a category on the left.':
      "Nessuna serie trovata. Scegli una categoria a sinistra.",
  'No channels found.': "Nessun canale trovato.",
  'Loading playlist...': "Caricamento lista…",
  'Failed to load playlist.': "Impossibile caricare la lista.",
  'Open Settings': "Apri Impostazioni",
  '{p}% watched': "Visto al {p}%",
  'Resume': "Riprendi",
  'Play': "Riproduci",
  'Restart': "Dall'inizio",
  'Failed to load episodes.': "Impossibile caricare gli episodi.",
  "Your provider has no episodes for this show. If it is also in Movies, play it from there.":
      "Il tuo provider non ha episodi per questa serie. Se è anche in Film, riproducila da lì.",
  'No episodes found.': "Nessun episodio trovato.",
  'Season {season}': "Stagione {season}",
  'Expand catalog': "Catalogo completo",
  'Expand collection': "Collezione completa",
  'Draw the menus inside the app window':
      "Disegna i menu nella finestra dell'app",
  'On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.':
      "Attivo per impostazione predefinita. Disattivato, i menu hanno un proprio livello, che alcuni box disegnano in modo più fluido, ma altri mostrano fotogrammi disegnati a metà (la parte bassa nera con un bordo seghettato) mentre un canale è in riproduzione nella guida o nella Home. Riavvia l'app dopo la modifica.",
  'Keep groups open': "Tieni aperti i gruppi",
  'The TV tab\'s groups stay open beside the channels after you pick one.':
      "I gruppi della scheda TV restano aperti accanto ai canali dopo averne scelto uno.",
  'Show channels while moving through groups':
      "Mostra i canali scorrendo i gruppi",
  'The channels of the group you move onto show right away, without pressing OK.':
      "I canali del gruppo su cui ti fermi compaiono subito, senza premere OK.",
  'Quality on the preview': "Qualità nell'anteprima",
  'HD, FHD or 4K and the frame rate in a corner of the guide\'s preview.':
      "HD, FHD o 4K e la frequenza dei fotogrammi in un angolo dell'anteprima della guida.",
  'Keep the side panel open': "Tieni aperto il pannello laterale",
  'Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.':
      "Sinistra nel lettore a schermo intero apre il pannello laterale (Ultimi canali, Le mie squadre, In diretta). Attivo: resta aperto dopo aver scelto un canale. Indietro lo chiude.",
  'Switch channels while moving in the side panel':
      "Cambia canale scorrendo il pannello laterale",
  'The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.':
      "Il canale cambia quando la selezione si ferma su di esso, senza premere OK. Il pannello laterale resta aperto.",
  'NFL RedZone button': "Pulsante NFL RedZone",
  'The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.':
      "Il pulsante RedZone accanto a Classifica, mostrato quando una lista ha un canale NFL RedZone. Salvato per questo profilo.",
  'Hide this button': "Nascondi questo pulsante",
  'Settings > {tab} brings it back.': "Impostazioni > {tab} lo fa tornare.",
  'Enter a full http(s):// link to an XMLTV file.':
      "Inserisci un link http(s):// completo a un file XMLTV.",
  'This guide is already in the list.': "Questa guida è già nell'elenco.",
  'Five extra guides at most.': "Cinque guide aggiuntive al massimo.",
  'Guide added. Updating the guide…':
      "Guida aggiunta. Aggiornamento della guida…",
  'Guide removed.': "Guida rimossa.",
  'More guides for this playlist': "Altre guide per questa lista",
  'They load after the guide of the playlist, in this order. A channel an earlier guide already fills keeps it, so these only fill the gaps. A channel is filled when the ids in the feed match it, or once you assign it a guide channel.':
      "Si caricano dopo la guida della lista, in quest'ordine. Un canale già coperto da una guida precedente la mantiene, quindi queste riempiono solo i vuoti. Un canale viene coperto quando gli ID del file corrispondono, oppure dopo che gli assegni un canale della guida.",
  'Another guide (XMLTV) URL': "URL di un'altra guida (XMLTV)",
  'Add guide': "Aggiungi guida",
  'Oldest': "Meno recenti",
  'Most popular': "Più popolari",
  'Filter': "Filtra",
  'Catalog': "Catalogo",
  'Decade': "Decennio",
  'Clear filters': "Rimuovi filtri",
  'Loading every title…': "Caricamento di tutti i titoli…",
  'These titles carry nothing to filter by.':
      "Questi titoli non hanno nulla da filtrare.",
  "Finding years…": "Ricerca degli anni…",
  'No titles match these filters.':
      "Nessun titolo corrisponde a questi filtri.",
  '{n}s': "Anni {n}",
  'Year': "Anno",
  'All years': "Tutti gli anni",
  'Browse': "Sfoglia",
  'Playlist': "Lista",
  'Previous': "Precedente",
  'Next': "Successivo",
  'Loading...': "Caricamento…",
  'Loading…': "Caricamento…",
  'No recently added movies yet': "Ancora nessun film aggiunto di recente",
  'Loading movie categories...': "Caricamento categorie film…",
  'No recently added shows yet': "Ancora nessuna serie aggiunta di recente",
  'Loading TV show categories...': "Caricamento categorie serie…",
  "What's New": "Novità",

  // ── Search ───────────────────────────────────────────────────────────
  'Switch Profile': "Cambia profilo",
  'Restricted': "Limitato",
  'Search everything...': "Cerca ovunque…",
  'Search everything... (press OK to type)': "Cerca ovunque… (OK per scrivere)",
  'Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.':
      "Il catalogo completo si sta ancora caricando in background ({warmCatalogDone}/{warmCatalogTotal} categorie); alcuni risultati potrebbero mancare.",
  'Search Live TV, Movies & TV Shows': "Cerca in TV in diretta, film e serie",
  'Recent searches': "Ricerche recenti",
  'Clear': "Cancella",
  'Live TV': "TV in diretta",
  'Movies': "Film",
  'TV Shows': "Serie TV",
  'Nothing found': "Nessun risultato",

  // ── Sports ───────────────────────────────────────────────────────────
  'Sports': "Sport",
  'this team': "questa squadra",
  'My Teams': "Le mie squadre",
  'Last channels': "Ultimi canali",
  'No other source found for this game.':
      "Nessun'altra fonte trovata per questa partita.",
  '◀ ▶ tabs  ·  OK to watch  ·  Back to close':
      "◀ ▶ schede  ·  OK per guardare  ·  Indietro per chiudere",
  'None of your teams play today.': "Nessuna delle tue squadre gioca oggi.",
  'Follow teams from {tab} > Standings to see them here.':
      "Segui le squadre da {tab} > Classifica per vederle qui.",
  'No games from your leagues are live right now.':
      "Nessuna partita dei tuoi campionati è in diretta ora.",
  'Hold OK on a team to unfollow · on a game to pick the channel':
      "Tieni premuto OK su una squadra per non seguirla più · su una partita per scegliere il canale",
  'Add team': "Aggiungi squadra",
  'Follow one from Standings': "Seguine una dalla classifica",
  'Could not load': "Caricamento non riuscito",
  'Follow your teams to see them here': "Segui le tue squadre per vederle qui",
  'Follow another team': "Segui un'altra squadra",
  'Add team opens Standings: hold OK on a team to follow it.':
      "«Aggiungi squadra» apre la classifica: tieni premuto OK su una squadra per seguirla.",
  'This team could not be loaded. Check the connection.':
      "Impossibile caricare questa squadra. Controlla la connessione.",
  'Next 2 weeks': "Prossime 2 settimane",
  'No games in the next two weeks.':
      "Nessuna partita nelle prossime due settimane.",
  'vs': "vs",
  'at': "@",
  'Today {time}': "Oggi {time}",
  'Tomorrow {time}': "Domani {time}",
  'Last game: {opponent} · Final': "Ult. partita: {opponent} · Finale",
  'Last game: {result} {mine}-{other} {opponent}':
      "Ult. partita: {result} {mine}-{other} {opponent}",
  'LIVE': "LIVE",
  'Looking…': "Ricerca…",
  'TEAM': "SQUADRA",
  'Later today': "Più tardi oggi",
  'Tomorrow': "Domani",
  'Not played': "Non giocate",
  'Scheduled': "In programma",
  'Live now': "In diretta",
  'Final': "Finale",
  'All': "Tutto",
  'Edit leagues': "Campionati",
  'Scores hidden': "Risultati nascosti",
  'Scores shown': "Risultati visibili",
  'Yesterday': "Ieri",
  'Today': "Oggi",
  'Day': "Giorno",
  'OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games':
      "OK: guarda  ·  OK di nuovo: schermo intero  ·  Tieni premuto OK: statistiche  ·  ▼ tutte le partite",
  'OK again on a game: full screen  ·  ▶❚❚: stop':
      "OK di nuovo su una partita: schermo intero  ·  ▶❚❚: ferma",
  'Standings': "Classifica",
  '{name} standings': "Classifica {name}",
  '{name} championship': "Campionato {name}",
  'No games on this day for your leagues':
      "Nessuna partita in questo giorno nei tuoi campionati",
  'Try another day, or add leagues with Edit leagues.':
      "Prova un altro giorno o aggiungi campionati con il pulsante Campionati.",
  'Live now  {count}': "In diretta  {count}",
  'Live': "In diretta",
  'Starts in {p}{p2}m': "Inizia tra {p}{p2} min",
  'Looking for the channel…': "Ricerca del canale…",
  'No channel found — OK to pick one':
      "Nessun canale trovato — OK per sceglierne uno",
  'Hold OK to pick or swap the channel':
      "Tieni premuto OK per scegliere o cambiare canale",
  'Hold OK: pick the channel  ·  ▶❚❚: watch here':
      "Tieni premuto OK: scegli il canale  ·  ▶❚❚: guarda qui",
  'Tap the game again: full screen  ·  Back: stop':
      "Tocca di nuovo la partita: schermo intero  ·  Indietro: ferma",
  'Tap: watch here  ·  Hold: pick the channel':
      "Tocca: guarda qui  ·  Tieni premuto: scegli il canale",
  'Play here': "Riproduci qui",
  '{channel} · plays at the top of {tab}':
      "{channel} · in onda in cima a {tab}",
  '▶❚❚: watch this game  ·  Back: playing game':
      "▶❚❚: guarda questa partita  ·  Indietro: partita in corso",
  'OK: full screen  ·  ▶❚❚ or Back: stop':
      "OK: schermo intero  ·  ▶❚❚ o Indietro: ferma",
  'Still looking for channels…': "Ricerca dei canali in corso…",
  'No channel found for this game': "Nessun canale trovato per questa partita",
  'On {matches} channel{s}': "Canali: {matches}",
  'Pick the channel': "Scegli il canale",
  'Choose a different channel': "Scegli un altro canale",
  'Search your channels — it can be remembered for this game or team':
      "Cerca tra i tuoi canali; la scelta può essere ricordata per questa partita o squadra",
  'Forget my pick': "Dimentica la mia scelta",
  'Go back to the automatic match': "Torna alla scelta automatica",
  'Remember this channel?': "Ricordare questo canale?",
  'Just this game': "Solo questa partita",
  'Best for channels named after one game':
      "Ideale per canali col nome di una partita",
  'Always for the {shortName}': "Sempre per {shortName}",
  'Best for a regular channel, like a regional network':
      "Ideale per un canale fisso, come una rete regionale",
  'Leagues': "Campionati",
  'Save': "Salva",
  'Pick the channel for {title}': "Scegli il canale per {title}",
  'Search channels': "Cerca canali",
  'No channels match "{query}"': "Nessun canale corrisponde a «{query}»",
  '{results}{p} channels': "{results}{p} canali",
  '{group} · Now: {now}': "{group} · Ora: {now}",
  'Preseason': "Precampionato",
  'Pick a league above, then hold OK on a team to follow it. Back returns to My Teams.':
      "Scegli un campionato in alto, poi tieni premuto OK su una squadra per seguirla. Indietro torna a Le mie squadre.",
  'Standings could not be loaded. Check the connection.':
      "Impossibile caricare la classifica. Controlla la connessione.",
  'switch conference': "cambia conference",
  'switch table': "cambia tabella",
  'Hold OK on a team to follow it (My Teams)':
      "Tieni premuto OK su una squadra per seguirla (Le mie squadre)",
  'Your pick': "La tua scelta",
  'Found by its name': "Trovato dal nome",
  'Found in the guide': "Trovato nella guida",
  "Team's channel, no guide listing": "Canale della squadra, non nella guida",
  "Broadcaster, no guide listing": "Emittente, non nella guida",
  "Only on a hidden channel": "Solo su un canale nascosto",
  "Not in your guide yet": "Non ancora nella tua guida",
  "On a hidden channel — OK to pick one":
      "Su un canale nascosto — OK per sceglierne uno",
  "Not in your guide yet — OK to pick one":
      "Non ancora nella tua guida — OK per sceglierne uno",
  "Only found on {channel}, which is hidden in your lists.":
      "Trovato solo su {channel}, che è nascosto nelle tue liste.",
  "Your guide doesn't cover this game's time yet. Update the guide closer to the game.":
      "La tua guida non copre ancora l'orario di questa partita. Aggiorna la guida più vicino alla partita.",
  "No channel name or guide listing names this game.":
      "Nessun nome di canale né programma della guida cita questa partita.",
  'Some scores could not be loaded. Check the connection.':
      "Alcuni risultati non sono stati caricati. Controlla la connessione.",
  'Unfollow': "Non seguire più",
  'Follow': "Segui",
  'Remove from My Teams': "Rimuovi da Le mie squadre",
  'Add to My Teams — their games show first in {tab}':
      "Aggiungi a Le mie squadre: le loro partite appaiono per prime in {tab}",
  // Results (W/L/D = won/lost/draw) and standings columns.
  'W': "V",
  'L': "P",
  'D': "N",
  'T': "N",
  'GP': "G",
  'GD': "DR",
  'PTS': "PT",
  'OTL': "PS",
  'DIFF': "DIFF",
  'STRK': "SERIE",
  'L10': "ULT10",
  'REC': "V-P",
  'PF': "PF",
  'PA': "PS",
  'HOME': "CASA",
  'AWAY': "TRASF",
  'PCT': "PCT",
  'GB': "DIST",

  // ── TV home ──────────────────────────────────────────────────────────
  'TV': "TV",
  'Favorites': "Preferiti",
  'Favourites': "Preferiti",
  'Remove from Favourites': "Rimuovi dai preferiti",
  'Add to Favourites': "Aggiungi ai preferiti",
  'Cancel Hide': "Annulla nascondi",
  'Hide Group': "Nascondi gruppo",
  'Move Up / Down': "Sposta su / giù",
  "Show": "Mostra",
  "Hide": "Nascondi",
  "Hidden here · {n} groups": "Nascosta qui · {n} gruppi",
  "At least one playlist stays shown.": "Almeno una playlist resta visibile.",
  "{name} hidden in {tab}": "{name} nascosta in {tab}",
  "{name} shown in {tab}": "{name} visibile in {tab}",
  "Playlists": "Playlist",
  "Jump to playlist": "Vai alla playlist",
  "{n} groups": "{n} gruppi",
  "Background video": "Video in sottofondo",
  "Mute": "Disattiva audio",
  "Unmute": "Riattiva audio",
  "Show under Other": "Mostra in Altro",
  "On: this source only appears behind the Other genre filter (Movies and TV Shows). Off: in the main rows. Press Refresh in Media Hub after changing this.":
      "Attivo: questa fonte compare solo dietro il filtro di genere Altro (Film e Serie TV). Disattivo: nelle righe principali. Premi Aggiorna in Media Hub dopo averlo cambiato.",
  "Use the Other filter in Media Hub > Movies / TV Shows > Genre to see this source.":
      "Usa il filtro Altro in Media Hub > Film / Serie TV > Genere per vedere questa fonte.",
  "Back to main": "Torna al principale",
  "Compatibility video": "Video compatibile",
  "Turn this on if the picture shows twice, in the wrong size or as coloured stripes (older Fire TV sticks). Applies from the next channel. On by default on Android 7 and older.":
      "Attivalo se l'immagine appare doppia, della dimensione sbagliata o a strisce colorate (vecchie chiavette Fire TV). Vale dal canale successivo. Attivo di default su Android 7 e precedenti.",
  "Hide the live picture behind other pages":
      "Nascondi l'immagine in diretta dietro le altre pagine",
  "A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device's software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.":
      "Un canale in diretta continua dietro {tab}, Impostazioni e Cerca. Alcune chiavette Fire TV continuano a mostrare la sua immagine sopra quelle pagine. Attivalo se succede: l'audio continua, solo l'immagine viene nascosta finché non torni indietro. Aggiornare il software del dispositivo (Fire TV: Impostazioni > La mia Fire TV > Informazioni > Verifica aggiornamenti) può risolvere anche questo.",
  'Go to row': "Vai alla fila",
  "Typing a server address and password with a remote is painful. Scan this code with your phone camera and sign in there — the details appear here for you to check and connect.":
      "Digitare l'indirizzo di un server e una password con il telecomando è scomodo. Scansiona questo codice con la fotocamera del telefono e accedi lì: i dati compaiono qui per verificarli.",
  "Check the details here, then press Connect.":
      "Controlla i dati qui, poi premi Collega.",
  "{n} other catalogs": "{n} altri cataloghi",
  "Use the Other filter in Media Hub > Movies > Genre to see this content.":
      "Usa il filtro Altri in Media Hub > Film > Genere per vedere questi contenuti.",
  "Backup & restore": "Backup e ripristino",
  "Save everything to a file on this device":
      "Salva tutto in un file su questo dispositivo",
  "Back up now": "Esegui backup ora",
  "Playlists, favourites, profiles, progress and settings, saved to {path}":
      "Playlist, preferiti, profili, avanzamento e impostazioni, salvati in {path}",
  "Automatic backup": "Backup automatico",
  "When VesperTV starts. Keeps the last {n}.":
      "All'avvio di VesperTV. Conserva gli ultimi {n}.",
  "How often": "Frequenza",
  "Every day": "Ogni giorno",
  "Every 3 days": "Ogni 3 giorni",
  "Every week": "Ogni settimana",
  "Every 2 weeks": "Ogni 2 settimane",
  "Every month": "Ogni mese",
  "Restore from a file": "Ripristina da un file",
  "Pick a backup file, e.g. after reinstalling VesperTV":
      "Scegli un file di backup, ad esempio dopo aver reinstallato VesperTV",
  "Backups": "Backup",
  "No backups yet.": "Nessun backup per ora.",
  "Backups include your playlist logins. Keep the files private.":
      "I backup contengono le credenziali delle tue playlist. Tieni i file privati.",
  "Manual": "Manuale",
  "Restore this backup": "Ripristina questo backup",
  "Restore": "Ripristina",
  "Restore backup?": "Ripristinare il backup?",
  "Everything on this device (playlists, favourites, profiles, settings) is replaced by the backup from {from}. Your current setup is saved as an automatic backup first. VesperTV closes afterwards.":
      "Tutto ciò che è su questo dispositivo (playlist, preferiti, profili, impostazioni) viene sostituito dal backup del {from}. La configurazione attuale viene prima salvata come backup automatico. Poi VesperTV si chiude.",
  "the chosen file": "il file scelto",
  "Backup restored": "Backup ripristinato",
  "Backup saved to {path}": "Backup salvato in {path}",
  "Backup failed: {error}": "Backup non riuscito: {error}",
  "VesperTV needs storage access to save backups.":
      "VesperTV ha bisogno dell'accesso alla memoria per salvare i backup.",
  "Couldn't read the backup folder: {error}":
      "Impossibile leggere la cartella dei backup: {error}",
  "Couldn't read this backup: {error}":
      "Impossibile leggere questo backup: {error}",
  "Couldn't delete this backup.": "Impossibile eliminare questo backup.",
  "This device has no file picker. Copy the backup into {path} on this device instead.":
      "Questo dispositivo non ha un selettore di file. Copia il backup in {path} su questo dispositivo.",
  "This file is not a VesperTV backup.":
      "Questo file non è un backup di VesperTV.",
  "Up / Down moves {name}. OK when done.":
      "Su / Giù sposta {name}. OK per finire.",
  "Mix playlists in Favourites": "Unisci le playlist nei preferiti",
  "Mix playlists in groups": "Unisci le playlist nei gruppi",
  "The TV tab's groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.":
      "I gruppi della scheda TV di tutte le playlist in un unico elenco da ordinare liberamente (Sposta su / giù, Ordina gruppi), invece di un blocco per playlist. Ogni profilo ha il suo.",
  "All playlists": "Tutte le playlist",
  "TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.":
      "I preferiti di TV, Film e Serie TV di tutte le playlist in un unico elenco dalla A alla Z, invece di un elenco per playlist.",
  'Move to Top': "Sposta in cima",
  'Unhide this channel': "Mostra di nuovo il canale",
  'Hide this channel': "Nascondi questo canale",
  'Double': "Doppio",
  'for groups': "per i gruppi",
  'Exit': "Esci",
  'Exit {appName}?': "Uscire da {appName}?",
  'Are you sure you want to exit {appName}?':
      "Vuoi davvero uscire da {appName}?",
  'Stay': "Resta",
  'History': "Cronologia",
  'No channels watched yet.': "Nessun canale guardato finora.",
  'Update Content': "Agg. contenuti",
  'Minimize': "Riduci a icona",
  'Close': "Chiudi",
  'Exit {appName}': "Esci da {appName}",
  'Long-press a group elsewhere to favorite the whole thing.':
      "Tieni premuto OK su un gruppo altrove per aggiungerlo tutto ai preferiti.",
  'Nothing playing': "Nessuna riproduzione",
  'Click to resume': "Clicca per riprendere",
  'Filter channels in this group...': "Filtra i canali del gruppo…",
  'Close filter': "Chiudi filtro",
  'Hidden — find it again in Settings > Playlist Manager > Hidden Channels':
      "Nascosto: lo ritrovi in Impostazioni > Gestione liste > Canali nascosti",
  'Unhidden': "Di nuovo visibile",
  'No favorited movies or TV shows yet.\nHold Select on a poster to add one.':
      "Ancora nessun film o serie nei preferiti.\nTieni premuto OK su una locandina per aggiungerne uno.",
  'No favorited movies yet.': "Ancora nessun film nei preferiti.",
  'No favorited TV shows yet.': "Ancora nessuna serie nei preferiti.",
  'No favorite channels yet — press Down while watching one to add it.':
      "Ancora nessun canale preferito: premi Giù mentre ne guardi uno per aggiungerlo.",
  'Updating…': "Aggiornamento…",
  'No program data': "Nessun palinsesto",
  'No program data available': "Palinsesto non disponibile",
  'Next: {title} ({p})': "Dopo: {title} ({p})",
  'Focus a program to see details':
      "Seleziona un programma per vedere i dettagli",
  'Space': "Spazio",
  'Loading EPG…': "Caricamento guida…",

  // ── Welcome ──────────────────────────────────────────────────────────
  'Hey beautiful Human,': "Ciao, splendido umano,",
  'Hey beautiful Human': "Ciao, splendido umano",
  'Welcome to VesperTV': "Benvenuto in VesperTV",
  'Add your first playlist?': "Aggiungere la tua prima lista?",
  'Add a playlist to kick things off, or skip for now if you just want to browse and discover the app without content.':
      "Aggiungi una lista per cominciare, oppure salta per ora se vuoi solo esplorare l'app senza contenuti.",

  // ── Add playlist ─────────────────────────────────────────────────────
  'Add Playlist': "Aggiungi lista",
  'Paste some text first.': "Prima incolla del testo.",
  "Couldn't find anything usable in that text.":
      "Niente di utilizzabile in quel testo.",
  'Received from your phone — check the details, then press Add Playlist.':
      "Ricevuto dal telefono: controlla i dati, poi premi «Aggiungi lista».",
  'Scan the code with your phone and send the form first.':
      "Prima scansiona il codice col telefono e invia il modulo.",
  'Playlist name is required.': "Il nome della lista è obbligatorio.",
  'Server, username, and password are all required.':
      "Server, nome utente e password sono obbligatori.",
  'M3U playlist URL is required.': "L'URL della lista M3U è obbligatorio.",
  'Playlist updated.': "Lista aggiornata.",
  'Playlist added.': "Lista aggiunta.",
  'Download content': "Scarica contenuti",
  'This provider has a large catalog. Download everything in the background, or choose which groups to include first?':
      "Questo provider ha un catalogo grande. Scaricare tutto in background o scegliere prima quali gruppi includere?",
  'Choose Groups First': "Scegli i gruppi",
  'Download All': "Scarica tutto",
  'Edit Playlist': "Modifica lista",
  'Playlist source': "Origine della lista",
  'M3U URL': "URL M3U",
  'Xtream Codes': "Xtream Codes",
  'Smart Add': "Aggiunta smart",
  'From phone': "Dal telefono",
  'Playlist name': "Nome della lista",
  'Name': "Nome",
  'e.g. My Provider, or 8kStrong': "es. Il mio provider, o 8kStrong",
  'M3U Playlist URL': "URL della lista M3U",
  'EPG (XMLTV) URL': "URL della guida (XMLTV)",
  'Paste the message your provider sent you — we\'ll pull out the server, username, and password.':
      "Incolla il messaggio che ti ha mandato il provider: ne ricaviamo server, nome utente e password.",
  'Paste provider message': "Incolla messaggio del provider",
  'Parse': "Analizza",
  'Confirm the server': "Conferma il server",
  'No server URL found in that text — enter it below.':
      "Nessun URL del server in quel testo: inseriscilo qui sotto.",
  'Server URL (e.g. http://host:port)':
      "URL del server (es. http://host:porta)",
  'Username': "Nome utente",
  'Password': "Password",
  'Custom EPG (XMLTV) URL — optional':
      "URL guida personalizzata (XMLTV) — facoltativo",
  'Leave blank to use the panel\'s own xmltv.php. Set this if your provider\'s EPG is empty or unreliable (e.g. a third-party feed like EPGgenius) — it only fills in a channel if that feed\'s ids match this panel\'s.':
      "Lascia vuoto per usare l'xmltv.php del pannello. Compilalo se la guida del tuo provider è vuota o poco affidabile (es. una fonte esterna come EPGgenius); un canale viene compilato solo se gli ID di quella fonte coincidono con quelli del pannello.",
  'Paste different text': "Incolla un altro testo",
  'Status': "Stato",
  'Failed to add playlist: {p}': "Impossibile aggiungere la lista: {p}",
  'Save Changes': "Salva modifiche",
  'Fill in the form on the left, then press {p} above.':
      "Compila il modulo a sinistra, poi premi «{p}» in alto.",
  'Unexpected Xtream API response': "Risposta inattesa dell'API Xtream",
  'Invalid Xtream username/password':
      "Nome utente o password Xtream non validi",
  'Xtream account is not active (status: {status})':
      "L'account Xtream non è attivo (stato: {status})",

  // ── Phone pairing ────────────────────────────────────────────────────
  'Code expired': "Codice scaduto",
  'Add from your phone': "Aggiungi dal telefono",
  'Typing a long password with a remote is painful. Scan this code with your phone camera and fill in the form there — it appears here for you to check and add.':
      "Scrivere una password lunga col telecomando è una fatica. Scansiona questo codice con la fotocamera del telefono e compila lì il modulo: comparirà qui per controllarlo e aggiungerlo.",
  'Scan with your phone (mobile data is fine).':
      "Scansiona col telefono (vanno bene anche i dati mobili).",
  'Connect your phone to the same Wi-Fi as this TV, then scan.':
      "Collega il telefono allo stesso Wi-Fi di questa TV, poi scansiona.",
  'Fill in the form and tap Send to TV.':
      "Compila il modulo e tocca «Send to TV».",
  'Check the details here, then press Add Playlist.':
      "Controlla i dati qui, poi premi «Aggiungi lista».",
  'Waiting for your phone…': "In attesa del telefono…",
  'Or open on the phone:': "Oppure apri sul telefono:",
  'Your details are encrypted on the phone; the relay only passes along scrambled data and deletes it.':
      "I tuoi dati vengono cifrati sul telefono; il relay inoltra solo dati cifrati e poi li cancella.",
  'New code': "Nuovo codice",
  'Phone on this Wi-Fi? Use the Wi-Fi code':
      "Telefono su questo Wi-Fi? Usa il codice Wi-Fi",
  'Phone not on this Wi-Fi? Use the other code':
      "Telefono non su questo Wi-Fi? Usa l'altro codice",

  // ── Channel linking / EPG matching ───────────────────────────────────
  'Add and enable a second playlist first — a link connects a channel on one playlist to its equivalent on another.':
      "Prima aggiungi e attiva una seconda lista: un collegamento unisce un canale di una lista al suo equivalente in un'altra.",
  'Auto-Pair Channels': "Abbina auto.",
  'Unpair Channels': "Separa canali",
  'Reviewing {reviewFilter} auto-paired channel{s} — type to search all instead':
      "Revisione dei canali abbinati auto. ({reviewFilter}): scrivi per cercare in tutti",
  'Search your channels': "Cerca tra i tuoi canali",
  'Not linked': "Non collegato",
  'Linked channel no longer available':
      "Il canale collegato non è più disponibile",
  'Linked to {p}: {name}': "Collegato a {p}: {name}",
  'Clear link': "Rimuovi collegamento",
  'Link "{name}"': "Collega «{name}»",
  'Search other playlists\' channels': "Cerca tra i canali delle altre liste",
  'No matches.': "Nessuna corrispondenza.",
  'No EPG feed has been loaded yet this session — run "Update EPG Now" first so there\'s a channel directory to match against.':
      "Nessuna guida caricata in questa sessione: esegui prima «Agg. guida» per avere un elenco di canali.",
  'No EPG feed has been loaded yet this session — run "Update EPG Now" above first so there\'s a channel directory to search.':
      "Nessuna guida caricata in questa sessione: esegui prima «Agg. guida» (in alto) per avere un elenco di canali.",
  'Assigned: {p}': "Assegnato: {p}",
  'Matched automatically': "Abbinato automaticamente",
  'Clear assignment': "Rimuovi assegnazione",
  'Assign "{channelName}"': "Assegna «{channelName}»",
  'Search the EPG feed\'s channels': "Cerca tra i canali della guida",
  'No EPG feed has been loaded yet this app session — go back and run "Update EPG Now" first.':
      "Nessuna guida caricata in questa sessione: torna indietro ed esegui prima «Agg. guida».",
  'Now: {title}': "Ora: {title}",
  'No current program data': "Nessun programma in corso",
  'Channels are pairing, please wait…':
      "Abbinamento dei canali in corso, attendi…",
  'No new matches found — anything still unmatched needs a manual pick.':
      "Nessuna nuova corrispondenza: il resto va scelto a mano.",
  'Paired {paired} channel{s} automatically.':
      "Canali abbinati automaticamente: {paired}.",
  'Review': "Rivedi",
  'Continue': "Continua",
  'Nothing was auto-paired — there\'s nothing to undo.':
      "Nessun abbinamento automatico: niente da annullare.",
  'Undo {autoPairedCount} automatic pairing{s}? Anything you\'ve set by hand is kept.':
      "Annullare gli abbinamenti automatici ({autoPairedCount})? Ciò che hai impostato a mano resta.",
  'Unpair': "Separa",

  // ── Check for updates ────────────────────────────────────────────────
  'Couldn\'t open the download link.':
      "Impossibile aprire il link di download.",
  'Allow installing updates': "Consenti l'installazione degli aggiornamenti",
  'Android needs one-time permission for VesperTV to install an update it downloaded. The next screen is Android\'s own settings — turn the toggle on, then come back here and press Install again.':
      "Android richiede un permesso una tantum perché VesperTV installi un aggiornamento scaricato. La schermata successiva è nelle impostazioni di Android: attiva l'opzione, poi torna qui e premi di nuovo Installa.",
  'Check for Updates': "Cerca aggiornamenti",
  'Current version: —': "Versione attuale: —",
  'Current version: {currentVersion}': "Versione attuale: {currentVersion}",
  'Checking...': "Verifica…",
  'You\'re on the latest version.': "Hai l'ultima versione.",
  'Check Again': "Ricontrolla",
  'Version {version} is available': "È disponibile la versione {version}",
  'Open Download Page': "Apri pagina di download",
  'Opens in your browser — unzip the download and run VesperTV.exe to update, replacing the old folder.':
      "Si apre nel browser: estrai il file scaricato e avvia VesperTV.exe per aggiornare, sostituendo la cartella precedente.",
  "Opens in your browser — open the downloaded file and drag VesperTV into Applications, replacing the old one.":
      "Si apre nel browser: apri il file scaricato e trascina VesperTV in Applicazioni, sostituendo la versione precedente.",
  'Download & Install': "Scarica e installa",
  'Downloading update... {p}%': "Download aggiornamento… {p}%",
  'Download complete.': "Download completato.",
  'Install': "Installa",
  'Android will ask you to confirm the install — that\'s normal, not every app can skip it.':
      "Android ti chiederà di confermare l'installazione: è normale, non tutte le app possono saltare questo passaggio.",
  'Something went wrong: {p}': "Qualcosa è andato storto: {p}",
  'unknown error': "errore sconosciuto",
  'Try Again': "Riprova",
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minute.':
      "GitHub sta limitando temporaneamente i controlli da questa rete: riprova tra circa {n} minuto.",
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minutes.':
      "GitHub sta limitando temporaneamente i controlli da questa rete: riprova tra circa {n} minuti.",
  'GitHub is temporarily rate-limiting update checks from this network — try again shortly.':
      "GitHub sta limitando temporaneamente i controlli da questa rete: riprova tra poco.",

  // ── EPG settings ─────────────────────────────────────────────────────
  'No EPG URL set yet — add a playlist first.':
      "Nessun URL della guida: prima aggiungi una lista.",
  'Cache cleared.': "Cache svuotata.",
  'EPG': "Guida (EPG)",
  'General': "Generale",
  'EPG Matching': "Abbin. guida",
  'Channel Pairing': "Abbin. canali",
  'Auto-refresh interval': "Intervallo di agg. automatico",
  '{p} hours': "{p} ore",
  'EPG never updated': "Guida mai aggiornata",
  'EPG last updated: {p}': "Ultimo agg. della guida: {p}",
  'Update EPG Now': "Agg. guida",
  'Clear Cache': "Svuota cache",
  'Clears the cached EPG and catalog data — playlist source, favorites, and group visibility are kept.':
      "Svuota la guida e il catalogo in cache; origine delle liste, preferiti e visibilità dei gruppi restano.",
  'Fixes a channel with no program data by manually assigning it to an entry in the loaded EPG feed — useful when a provider\'s own id doesn\'t match a third-party source.':
      "Sistema un canale senza palinsesto assegnandolo a mano a una voce della guida caricata; utile quando l'ID del provider non coincide con una fonte esterna.",
  'Links a channel on one playlist to its equivalent on another. If a live channel fails to load, or you switch to it yourself from the player, playback can fall back to the paired channel on the other playlist instead.':
      "Collega un canale di una lista al suo equivalente in un'altra. Se un canale in diretta non si carica, o se cambi tu dal lettore, la riproduzione può passare al canale abbinato dell'altra lista.",

  // ── General settings ─────────────────────────────────────────────────
  'Clear search & channel history?':
      "Cancellare la cronologia di ricerche e canali?",
  'Removes your recent searches and the History list of live channels.':
      "Rimuove le ricerche recenti e la cronologia dei canali in diretta.",
  'Search and channel history cleared.':
      "Cronologia di ricerche e canali cancellata.",
  'Clear Movies & TV Shows history?':
      "Cancellare la cronologia di film e serie?",
  'Removes Continue Watching and the saved progress of every movie and episode.':
      "Rimuove Continua a guardare e i progressi salvati di ogni film ed episodio.",
  'Movies & TV Shows history cleared.':
      "Cronologia di film e serie cancellata.",
  'Language': "Lingua",
  'Follows the device language': "Segue la lingua del dispositivo",
  'Automatic': "Automatica",
  "Fallback": "Riserva",
  'Startup': "Avvio",
  'Resume last channel in full screen':
      "Riprendi l'ultimo canale a schermo intero",
  'Opens the last live channel full screen after the splash.':
      "Apre l'ultimo canale in diretta a schermo intero dopo la schermata iniziale.",
  'Resume last channel with the guide open':
      "Riprendi l'ultimo canale con la guida aperta",
  'Plays the last live channel in the small preview, with the channel list.':
      "Riproduce l'ultimo canale in diretta nella piccola anteprima, con l'elenco dei canali.",
  'Both off: nothing plays at startup (a "Hold > to resume" reminder instead).':
      "Entrambi disattivati: all'avvio non parte nulla (al suo posto un promemoria «Tieni premuto > per riprendere»).",
  'Tabs': "Schede",
  'Hide Movies and TV Shows': "Nascondi Film e Serie TV",
  'Removes both tabs and their search results, e.g. if you watch movies and shows elsewhere.':
      "Rimuove le due schede e i relativi risultati di ricerca, ad es. se guardi film e serie altrove.",
  'Favorite channels are in the TV tab, under Favourites.':
      "I canali preferiti sono nella scheda TV, sotto Preferiti.",
  'Show the Multiview tip': "Mostra il consiglio Multivista",
  'The connections reminder shown when opening Multiview.':
      "Il promemoria sulle connessioni all'apertura della Multivista.",
  'Resume reminder': "Promemoria di ripresa",
  'Show the "Hold > to resume" reminder':
      "Mostra il promemoria «Tieni premuto > per riprendere»",
  'The pill at the bottom while a channel plays in the background. Off: hidden.':
      "La pillola in basso mentre un canale è in riproduzione in background. Disattivato: nascosta.",
  'The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.':
      "La pillola in basso mentre un canale è in riproduzione in background. Disattivato: nascosta; tenere premuto Destra riprende comunque.",
  'Clear search & channel history': "Cancella cronologia di ricerche e canali",
  'Recent searches and the live channel History':
      "Ricerche recenti e cronologia dei canali in diretta",
  'Clear Movies & TV Shows history': "Cancella cronologia di film e serie",
  'Continue Watching and saved progress':
      "«Continua a guardare» e progressi salvati",

  // ── Group management / hidden channels ───────────────────────────────
  'Leave group selection?': "Uscire dalla selezione dei gruppi?",
  'Your show/hide choices are saved, and anything still visible will start downloading — same as pressing Done.':
      "Le tue scelte mostra/nascondi vengono salvate e tutto ciò che è visibile inizierà a scaricarsi, come premendo Fatto.",
  'Leave': "Esci",
  'Save playlist?': "Salvare la lista?",
  'Your playlist will be saved with the selected groups. You can always add or remove groups later in Settings > Group Management.':
      "La lista sarà salvata con i gruppi scelti. Potrai sempre aggiungere o togliere gruppi in Impostazioni > Gestione gruppi.",
  'Confirm': "Conferma",
  'Group Management': "Gestione gruppi",
  'Done': "Fatto",
  'If you are done selecting your groups, press Confirm below.\n\nIf you are not done yet, press Left to go back to your categories.':
      "Se hai finito di scegliere i gruppi, premi Conferma qui sotto.\n\nAltrimenti premi Sinistra per tornare alle categorie.",
  'No categories yet — load a playlist first.':
      "Nessuna categoria: prima carica una lista.",
  'Search groups': 'Cerca gruppi',
  "Countries": "Paesi",
  "Countries and prefixes": "Paesi e prefissi",
  "{count} hidden": "{count} nascosti",
  "Shown groups": "Gruppi visibili",
  "Hidden groups": "Gruppi nascosti",
  "No groups here.": "Nessun gruppo qui.",
  "Hide every group": "Nascondi tutti i gruppi",
  "Then select the countries to keep.": "Poi scegli i paesi da tenere.",
  "All hidden. Select the countries to keep.":
      "Tutto nascosto. Scegli i paesi da tenere.",
  "Found at the start of the group names. Select one to show or hide all its groups at once.":
      "Trovati all'inizio dei nomi dei gruppi. Scegline uno per mostrare o nascondere tutti i suoi gruppi in una volta.",
  "1 group": "1 gruppo",
  "{count} groups": "{count} gruppi",
  "{shown} of {total} shown": "{shown} di {total} visibili",
  "Groups without a country": "Gruppi senza paese",
  '{shown} of {total} groups': '{shown} di {total} gruppi',
  'Show results': 'Mostra risultati',
  'Hide results': 'Nascondi risultati',
  'No groups start with "{query}".': 'Nessun gruppo inizia con «{query}».',
  'Show All': "Mostra tutto",
  'Hide All': "Nascondi tutto",
  'Hidden channels': "Canali nascosti",
  'No channels are individually hidden. Hide one from its row in the Live TV list.':
      "Nessun canale nascosto singolarmente. Nascondine uno dalla sua riga nell'elenco TV in diretta.",
  'Unhide': "Mostra",
  'Show group': "Mostra gruppo",
  'Hide group': "Nascondi gruppo",

  // ── Playlist manager / priority ──────────────────────────────────────
  'Playlist Manager': "Gestione liste",
  'Playlist Priority': "Priorità liste",
  'Which playlist\'s groups show first, per tab':
      "Quale lista mostra prima i suoi gruppi, per scheda",
  'No playlists yet — tap "Add Playlist" above to get started.':
      "Ancora nessuna lista: premi «Aggiungi lista» in alto per iniziare.",
  'Delete playlist?': "Eliminare la lista?",
  'This removes "{name}"\'s login and cached catalog from this device. Its favorited channels/movies stay in your shared Favorites list, but will no longer play unless you add this playlist back.':
      "Rimuove da questo dispositivo l'account e il catalogo in cache di «{name}». I suoi canali e film preferiti restano nei Preferiti, ma non si riprodurranno finché non aggiungi di nuovo questa lista.",
  'Delete': "Elimina",
  'Add backup server': "Aggiungi server di riserva",
  'The full address, exactly like the main one — for example http://backup.example.com:8080':
      "L'indirizzo completo, come quello principale; ad esempio http://backup.example.com:8080",
  'Server address': "Indirizzo del server",
  'Add': "Aggiungi",
  'Edit login': "Modifica account",
  'Delete playlist': "Elimina lista",
  'This Playlist': "Questa lista",
  'Playlist enabled': "Lista attiva",
  'Frees up this account\'s stream slot for another device — stops playback here immediately, keeps everything else intact.':
      "Libera la connessione di questo account per un altro dispositivo: ferma subito la riproduzione qui e lascia intatto tutto il resto.",
  'Login Details': "Dati dell'account",
  'Server': "Server",
  'Expires': "Scadenza",
  'Max connections': "Connessioni max.",
  'Backup Servers': "Server di riserva",
  'None yet. If your provider gave you more than one server address for this same account, add them here and this playlist will try them in order whenever the main one can\'t be reached.':
      "Nessuno. Se il provider ti ha dato più indirizzi di server per questo stesso account, aggiungili qui: la lista li proverà in ordine quando quello principale non risponde.",
  'Same username and password as above — only the address differs. Tried in order, a few seconds apart, and whichever answers is used first next time.':
      "Stessi nome utente e password di sopra; cambia solo l'indirizzo. Vengono provati in ordine, a pochi secondi l'uno dall'altro, e quello che risponde viene usato per primo la volta successiva.",
  'Content Overview': "Panoramica contenuti",
  'Not loaded yet.': "Non ancora caricato.",
  '{p} live channels · {p2} movie categories · {p3} TV show categories':
      "{p} canali in diretta · {p2} categorie di film · {p3} categorie di serie",
  '{p} live · {p2} movies · {p3} TV shows':
      "{p} in diretta · {p2} film · {p3} serie",
  'Last updated: {p}': "Ultimo agg.: {p}",
  'Added: {p}': "Aggiunta: {p}",
  'Hidden Channels': "Canali nascosti",
  'Hide a group here and it\'s excluded from the background download too, not just the browse tabs.':
      "Un gruppo nascosto qui viene escluso anche dal download in background, non solo dalle schede.",
  'Full Catalog Sync': "Sincronizzazione completa del catalogo",
  'Update content every': "Aggiorna i contenuti ogni",
  '1 day': "1 giorno",
  '{d} days': "{d} giorni",
  'A stale sync prompts "Update content now?" on launch instead of running automatically.':
      "Una sincronizzazione vecchia mostra «Aggiornare i contenuti adesso?» all'avvio invece di partire da sola.",
  'in use': "in uso",
  'Remove {server}': "Rimuovi {server}",
  'Which playlist\'s groups show first — set independently for each tab below.':
      "Quale lista mostra prima i suoi gruppi; si imposta separatamente per ogni scheda qui sotto.",
  'Add another enabled playlist to set a priority between them.':
      "Aggiungi un'altra lista attiva per impostare una priorità tra le due.",
  'Live TV order': "Ordine TV in diretta",
  'Movies order': "Ordine film",
  'TV Shows order': "Ordine serie",
  'Move up': "Sposta su",
  'Move down': "Sposta giù",
  'Move left': "Sposta a sinistra",
  'Move right': "Sposta a destra",
  'Playlist added': "Lista aggiunta",
  'This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.':
      "Questa lista è disattivata su questo dispositivo: attivala in Impostazioni > Gestione liste per guardare.",

  // ── Profiles / PIN ───────────────────────────────────────────────────
  'Profiles': "Profili",
  'Add Profile': "Aggiungi profilo",
  'Rename profile': "Rinomina profilo",
  'Delete "{name}"?': "Eliminare «{name}»?",
  'Their favorites, hidden groups, and watch history are deleted too. This can\'t be undone.':
      "Vengono eliminati anche preferiti, gruppi nascosti e cronologia. Non si può annullare.",
  'Switch to another profile before deleting this one':
      "Passa a un altro profilo prima di eliminare questo",
  'Delete profile': "Elimina profilo",
  'This is the active profile': "Questo è il profilo attivo",
  'Switch to this profile': "Passa a questo profilo",
  'Rename': "Rinomina",
  'What this profile can see': "Cosa può vedere questo profilo",
  'Groups — {name}': "Gruppi — {name}",
  'Hidden channels — {name}': "Canali nascosti — {name}",
  'For a child — hides every group, including adult content, by default. A parent unhides specific categories per playlist afterward in Group Management. A PIN is required to switch away from this profile or to open Settings while it\'s active.':
      "Per un bambino: nasconde tutti i gruppi per impostazione predefinita, compresi i contenuti per adulti. Poi un genitore mostra categorie specifiche per ogni lista in Gestione gruppi. Serve un PIN per uscire da questo profilo o aprire le Impostazioni mentre è attivo.",
  'Create': "Crea",
  'Incorrect PIN': "PIN errato",
  "PINs didn't match — try again": "I PIN non coincidono: riprova",
  'Enter PIN': "Inserisci il PIN",
  'Confirm PIN': "Conferma il PIN",
  'Set a PIN': "Imposta un PIN",
  'Too many attempts — try again in {p}s':
      "Troppi tentativi: riprova tra {p} s",

  // ── Settings menu ────────────────────────────────────────────────────
  'M3U URL or Xtream Codes login': "URL M3U o account Xtream Codes",
  'Every playlist: login, groups, enable/disable':
      "Tutte le liste: account, gruppi, attiva/disattiva",
  'Separate favorites, history & hidden groups per viewer':
      "Preferiti, cronologia e gruppi nascosti separati per persona",
  'Language and history': "Lingua e cronologia",
  'Language, startup, Multiview and history':
      "Lingua, avvio, Multivista e cronologia",
  'Theme': "Tema",
  'Clock, accent color, layout': "Orologio, colore, layout",
  'Auto-refresh, channel matching & pairing, clear cache':
      "Agg. automatico, abbinamento canali, svuota cache",
  'TMDB (Release Dates)': "TMDB (date di uscita)",
  'Optional key for sorting by real release date':
      "Chiave facoltativa per ordinare per data di uscita reale",
  'Download and install the latest release':
      "Scarica e installa l'ultima versione",
  'Version —': "Versione —",
  'Version {version}': "Versione {version}",
  'Report any bugs or glitches to noxqcx@gmail.com':
      "Segnala bug o problemi a noxqcx@gmail.com",

  // ── Theme ────────────────────────────────────────────────────────────
  'Show clock': "Mostra orologio",
  'Displays the current time in the top bar':
      "Mostra l'ora nella barra in alto",
  "Clock in full screen": "Orologio a schermo intero",
  "A small clock in the top-right corner of the full-screen player":
      "Un piccolo orologio nell'angolo in alto a destra del lettore a schermo intero",
  'Theme color': "Colore del tema",
  'Auto picks phone vs TV layout by screen size — force one if your box isn\'t detected correctly.':
      "«Auto» sceglie il layout telefono o TV in base allo schermo; forzane uno se il tuo box non viene riconosciuto bene.",
  'Live TV guide': "Guida TV in diretta",
  'Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel\'s now/next at a time.':
      "«Palinsesto» mostra tutti i canali insieme in una griglia scorrevole, invece dell'ora/dopo di un canale alla volta.",
  'Full-screen video behind the guide':
      "Video a schermo intero dietro la guida",
  'The live channel fills the screen behind a see-through guide showing 3 rows':
      "Il canale in diretta riempie lo schermo dietro una guida trasparente a 3 righe",
  'Auto': "Auto",
  'Phone': "Telefono",
  'Timeline': "Palinsesto",
  'Platinum': "Platino",
  'Rosé': "Rosé",
  'Neon Purple': "Viola neon",
  'Neon Green': "Verde neon",
  'Aqua': "Acquamarina",
  'Red': "Rosso",
  'Blue': "Blu",
  'Dark / Gold': "Nero / Oro",
  "Graphite": "Grafite",
  "Focus style": "Stile del focus",
  "Standard": "Standard",
  "Quiet": "Discreto",
  "How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.":
      "Come appare l'elemento selezionato. Discreto: si solleva appena con un contorno sottile e una tinta leggera, senza bagliore né anello dorato, e senza Finitura raffinata. Solo per questo profilo.",

  // ── TMDB ─────────────────────────────────────────────────────────────
  'Cleared — TMDB sorting is now off':
      "Cancellata: l'ordinamento TMDB è disattivato",
  'Saved — key verified with TMDB ✓': "Salvata: chiave verificata con TMDB ✓",
  'Saved, but TMDB rejected this key — double-check it\'s correct':
      "Salvata, ma TMDB ha rifiutato la chiave: controlla che sia giusta",
  'What\'s New refreshed from TMDB': "Novità aggiornate da TMDB",
  'TMDB (The Movie Database) is a free, independent movie and TV database — not your IPTV provider. Adding your own free TMDB key lets VesperTV look up a title\'s actual real-world release date, which powers two things: a "TMDB" sort option on any group\'s "Expand catalog" screen, and a more accurate "What\'s New" row (ordered by real release date instead of just when your provider added the title).':
      "TMDB (The Movie Database) è un database di film e serie gratuito e indipendente, non il tuo provider IPTV. Con una tua chiave TMDB gratuita, VesperTV trova la data di uscita reale di un titolo, utile per due cose: un ordinamento «TMDB» nella schermata «Catalogo completo» di ogni gruppo e una riga «Novità» più precisa (ordinata per data di uscita reale invece che per quando il provider ha aggiunto il titolo).",
  'This is completely optional and free — VesperTV works 100% without it. Without a key, sorting just falls back to whenever your provider added or updated each title, which is still available and works fine on its own.':
      "È del tutto facoltativa e gratuita: VesperTV funziona al 100% anche senza. Senza chiave, l'ordinamento usa la data in cui il provider ha aggiunto o aggiornato ogni titolo, che funziona bene comunque.",
  'To get one: create a free account at themoviedb.org, then generate an API key under Settings > API (choose "Personal use" when asked) and paste it below. VesperTV never collects or shares it — it\'s stored only on this device.':
      "Per ottenerla: crea un account gratuito su themoviedb.org, genera una chiave API in Settings > API (scegli «Personal use» quando richiesto) e incollala qui sotto. VesperTV non la raccoglie né la condivide mai: resta solo su questo dispositivo.",
  'TMDB API Key': "Chiave API TMDB",
  'What\'s New only re-checks TMDB about once a week on its own. Use this to force it right now instead of waiting — useful right after saving a key for the first time.':
      "Novità ricontrolla TMDB da sola circa una volta a settimana. Usa questo per forzarla subito; utile appena salvata una chiave per la prima volta.",
  'Refresh What\'s New Now': "Aggiorna Novità ora",
  'This product uses the TMDB API but is not endorsed or certified by TMDB.':
      "Questo prodotto usa l'API TMDB ma non è approvato né certificato da TMDB.",

  // ── Loading phases / connection ──────────────────────────────────────
  'No Title': "Senza titolo",
  'Reconnecting...': "Riconnessione…",
  'Trying to reconnect on backup servers ({p}/{candidates})...':
      "Tentativo di riconnessione ai server di riserva ({p}/{candidates})…",
  'Finding live channels... ({p} found)':
      "Ricerca canali in diretta… ({p} trovati)",
  'Finding movies... ({p} found)': "Ricerca film… ({p} trovati)",
  'Finding TV shows... ({p} found)': "Ricerca serie… ({p} trovate)",
  'Connecting to {label} ({p}/{candidates})...':
      "Connessione a {label} ({p}/{candidates})…",
  'Connected to {label}': "Connesso a {label}",
  'Connecting to {label} ({p}/{candidates})... failed':
      "Connessione a {label} ({p}/{candidates})… non riuscita",
  'Finding live channels...': "Ricerca canali in diretta…",
  'Finding live channels... ({loadedLive} found)':
      "Ricerca canali in diretta… ({loadedLive} trovati)",
  'Finding movie categories...': "Ricerca categorie di film…",
  'Finding movies... ({vodCategories} categories found)':
      "Ricerca film… ({vodCategories} categorie trovate)",
  'Finding TV show categories...': "Ricerca categorie di serie…",
  'Finding TV shows... ({seriesCategories} categories found)':
      "Ricerca serie… ({seriesCategories} categorie trovate)",
  'Loading full catalog in the background — {p}':
      "Caricamento del catalogo completo in background — {p}",
  'Ready': "Pronto",
  '{done}/{total} categories': "{done}/{total} categorie",

  'Failed to load EPG (HTTP {code})':
      "Impossibile caricare la guida (HTTP {code})",
  'Failed to load playlist from {host} (HTTP {code})':
      "Impossibile caricare la lista da {host} (HTTP {code})",
  'Xtream request to {server} failed: {action} (HTTP {code})':
      "Richiesta Xtream a {server} non riuscita: {action} (HTTP {code})",
  'Main': "Principale",
  '{h}h ': "{h} h ",

  // ── Small widgets ────────────────────────────────────────────────────
  'Unpin': "Rimuovi dai preferiti",
  'Pin as favorite': "Fissa nei preferiti",
  'Next: {p}': "Dopo: {p}",
  'NOW: {title} ({p}-{p2})': "ORA: {title} ({p}-{p2})",
  'NEXT: {title} ({p})': "DOPO: {title} ({p})",
  'Hold ': "Tieni premuto ",
  ' to resume': " per riprendere",
  'Expand sidebar': "Espandi pannello",
  'Collapse sidebar': "Comprimi pannello",
  'Pinned channels': "Canali fissati",
  'League manager': "Gestione campionati",
  'Your leagues': "I tuoi campionati",
  'League bank': "Archivio campionati",
  'Every league is added.': "Tutti i campionati sono aggiunti.",
  'Added · hold to send back': "Aggiunto · tieni premuto per rimetterlo",
  '{name} is back in the league bank':
      "{name} è tornato nell'archivio campionati",
  'England': "Inghilterra",
  'Spain': "Spagna",
  'Germany': "Germania",
  'Italy': "Italia",
  'France': "Francia",
  'Europe': "Europa",
  'Cups': "Coppe",
  'Americas': "Americhe",
  'World': "Mondo",
  'Women': "Femminile",
  'Basketball': "Basket",
  'Hockey': "Hockey",
  'Baseball': "Baseball",
  'Other': "Altri",
  'Golf': "Golf",
  'Tennis': "Tennis",
  'Rugby': "Rugby",
  'Cricket': "Cricket",
  'Darts': "Freccette",
  'Fighting': "Combattimento",
  'Motorsport': "Motori",
  'Always for {name}': "Sempre per {name}",
  'Best for a channel that carries the whole series':
      "Ideale per un canale che trasmette tutta la serie",
  'Next game: {date}': "Prossima partita: {date}",
  'No upcoming games listed yet for this league.':
      "Ancora nessuna partita in programma per questo campionato.",
  'Transfer to another device': "Trasferisci su un altro dispositivo",
  'Copy all of your data to another device':
      "Copia tutti i tuoi dati su un altro dispositivo",
  'Copies your playlists, favorites, hidden groups, profiles, watch progress, {tab} (leagues, favourite league, My Teams) and settings to another device. On the same Wi-Fi it goes straight across; anywhere else it goes through an encrypted upload only the code can open. Channels, movies and the guide download again on the new device.':
      "Copia liste, preferiti, gruppi nascosti, profili, progressi, {tab} (campionati, campionato preferito, Le mie squadre) e impostazioni su un altro dispositivo. Sullo stesso Wi-Fi passa direttamente; altrove passa da un caricamento cifrato che solo il codice può aprire. Canali, film e guida vengono scaricati di nuovo sul nuovo dispositivo.",
  'This setup is too big to upload. Use the same-Wi-Fi transfer instead.':
      "Questa configurazione è troppo grande da caricare. Usa invece il trasferimento sullo stesso Wi-Fi.",
  'Couldn\'t reach the VesperTV transfer server. Check this device\'s internet connection and try again.':
      "Impossibile raggiungere il server di trasferimento VesperTV. Controlla la connessione internet di questo dispositivo e riprova.",
  '{n} hour': "{n} ora",
  '{n} hours': "{n} ore",
  '{n} day': "{n} giorno",
  '{n} days': "{n} giorni",
  'Your setup is encrypted on this device and uploaded. Any device that enters the code can copy it until it expires — even with this device turned off. How long should it stay available?':
      "La configurazione viene cifrata su questo dispositivo e caricata. Qualsiasi dispositivo che inserisce il codice può copiarla fino alla scadenza, anche con questo dispositivo spento. Per quanto tempo deve restare disponibile?",
  'Encrypting and uploading…': "Cifratura e caricamento…",
  'Works on any network until {time}':
      "Funziona su qualsiasi rete fino a: {time}",
  'Anyone with this code can copy your setup, playlist logins included. Changes made after this upload aren\'t in it — upload again to update it.':
      "Chiunque abbia questo codice può copiare la configurazione, credenziali delle liste comprese. Le modifiche fatte dopo questo caricamento non sono incluse: carica di nuovo per aggiornarla.",
  'Upload again': "Carica di nuovo",
  'Delete now': "Elimina ora",
  'Nothing was found for that code. Check it — the upload may also have expired or been deleted.':
      "Non è stato trovato nulla per questo codice. Controllalo: il caricamento potrebbe anche essere scaduto o eliminato.",
  '9 digits on the same Wi-Fi, 16 digits over the internet':
      "9 cifre sullo stesso Wi-Fi, 16 via internet",
  '24-hour clock': "Orologio a 24 ore",
  'Times show as 21:30': "Gli orari appaiono così: 21:30",
  'Times show as 9:30 PM': "Gli orari appaiono così: 9:30 PM",
  'Welcome back, legend': "Bentornato, leggenda",
  'No favourites yet. Hold Select on a poster or a group to add one.':
      "Ancora nessun preferito. Tieni premuto OK su una locandina o un gruppo per aggiungerne uno.",
  'Rotate': "Ruota",
  'You have great taste': "Hai davvero buon gusto",
  'Looking sharp today': "Oggi sei in gran forma",
  'You make this place better': "Rendi questo posto migliore",
  'Hey superstar': "Ciao, superstar",
  'You deserve this break': "Ti meriti questa pausa",
  'You\'re doing amazing': "Stai andando alla grande",
  'Hello, wonderful you': "Ciao, persona meravigliosa",
  'Smart choice, as always': "Ottima scelta, come sempre",
  'You light up the room': "Illumini la stanza",
  'Keep shining, you\'ve got this': "Continua a brillare, ce la fai",
  'You earned some fun today': "Oggi ti sei meritato un po' di svago",
  'The world is better with you in it': "Il mondo è migliore con te",
  'Hey champ, welcome in': "Ciao campione, benvenuto",
  'Send from this device': "Invia da questo dispositivo",
  'Shows a code to enter on the other device':
      "Mostra un codice da inserire sull'altro dispositivo",
  'Both devices on the same Wi-Fi?':
      "Entrambi i dispositivi sullo stesso Wi-Fi?",
  'Send directly, without uploading': "Invia direttamente, senza caricare",
  'Receive on this device': "Ricevi su questo dispositivo",
  'Replaces this device\'s setup with the other one\'s':
      "Sostituisce la configurazione di questo dispositivo con quella dell'altro",
  'This device isn\'t on a Wi-Fi or wired home network.':
      "Questo dispositivo non è su una rete Wi-Fi o via cavo.",
  'Sent! Finish on the other device.':
      "Inviato! Completa sull'altro dispositivo.",
  'This code has expired. Go back and start again.':
      "Questo codice è scaduto. Torna indietro e ricomincia.",
  'On the other device, open Settings > Backup & devices > Transfer to another device > Receive, and enter:':
      "Sull'altro dispositivo, apri Impostazioni > Backup e dispositivi > Trasferisci su un altro dispositivo > Ricevi e inserisci:",
  'This device: {address} · the code works once, for 10 minutes':
      "Questo dispositivo: {address} · il codice vale una volta, per 10 minuti",
  'Couldn\'t find the other device. Check the code, and that both devices are on the same Wi-Fi with the code still showing.':
      "Impossibile trovare l'altro dispositivo. Controlla il codice e che entrambi siano sullo stesso Wi-Fi con il codice ancora visibile.",
  'That code isn\'t right. Check it on the other device.':
      "Il codice non è corretto. Controllalo sull'altro dispositivo.",
  'That code has expired or was already used. Start again on the other device.':
      "Il codice è scaduto o è già stato usato. Ricomincia sull'altro dispositivo.",
  'The transfer didn\'t go through. Try again.':
      "Il trasferimento non è riuscito. Riprova.",
  'Transfer complete': "Trasferimento completato",
  '{app} will close now. Open it again to load your playlists.':
      "{app} ora si chiuderà. Riaprilo per caricare le tue liste.",
  'Enter the code shown on the other device':
      "Inserisci il codice mostrato sull'altro dispositivo",
  'Ready to copy': "Pronto da copiare",
  '{playlists} playlists · {profiles} profiles · {favorites} favorites':
      "Liste: {playlists} · Profili: {profiles} · Preferiti: {favorites}",
  'This replaces the playlists, favorites and settings on this device.':
      "Questo sostituisce liste, preferiti e impostazioni di questo dispositivo.",
  'Replace my data': "Sostituisci i miei dati",
  'Enter the address shown under the code on the other device (This device: …)':
      "Inserisci l'indirizzo mostrato sotto il codice sull'altro dispositivo (Questo dispositivo: …)",
  'Code: {code}': "Codice: {code}",
  'Type the address instead': "Inserisci l'indirizzo",
  '{n} playlist': "{n} lista",
  '{n} playlists': "{n} liste",
  '{n} profile': "{n} profilo",
  '{n} profiles': "{n} profili",
  '{n} favorite': "{n} preferito",
  '{n} favorites': "{n} preferiti",
  'Clear favourites?': "Cancellare i preferiti?",
  "Removes every starred item and favourite group from this tab's Favourites.":
      "Rimuove tutti gli elementi con stella e i gruppi preferiti dai Preferiti di questa scheda.",
  'Favourites cleared.': "Preferiti cancellati.",
  'Delete watched history?': "Eliminare la cronologia di visione?",
  'Removes the History list of live channels.':
      "Cancella l'elenco Cronologia dei canali in diretta.",
  'Watched history deleted.': "Cronologia di visione eliminata.",
  'NFL RedZone channel': "Canale NFL RedZone",
  // Series detail screen
  'Resume {code}': "Riprendi {code}",
  'Play {code}': "Riproduci {code}",
  '{n} seasons': "{n} stagioni",
  '{n} episodes': "{n} episodi",
  '1 episode': "1 episodio",
  '{m} min': "{m} min",
  '{h} h {m} min': "{h} h {m} min",
  'Episode {n}': "Episodio {n}",
  'Watched': "Visto",
  'More': "Altro",
  'Watching': "In visione",
  'Marked as watched': "Segnato come visto",
  'Marked as unwatched': "Segnato come non visto",
  'Hold to mark as watched': "Tieni premuto per segnare come visto",
  'Hold to mark as unwatched': "Tieni premuto per segnare come non visto",
  'Cast: {names}': "Cast: {names}",
  'Director: {names}': "Regia: {names}",
  'Specials': "Speciali",
  'Movie and TV artwork and data may come from TMDB (The Movie Database).':
      "Le immagini e i dati di film e serie possono provenire da TMDB (The Movie Database).",
  '{appName} {version} is available': "{appName} {version} è disponibile",
  "What's new:": "Novità:",
  'A new version is ready to install.':
      "Una nuova versione è pronta per l'installazione.",
  'Skip this version': "Salta questa versione",
  'Later': "Più tardi",
  'See all · stats': "Vedi tutto · statistiche",
  'Live games': "Partite in diretta",
  'Click a game for its stats': "Clicca una partita per le sue statistiche",
  'No games are live right now': "Nessuna partita in diretta ora",
  'RED ZONE': "RED ZONE",
  'No channel': "Nessun canale",
  'Watch on {channel}': "Guarda su {channel}",
  'No channel found. Hold OK on the game in {tab} to pick one.':
      "Nessun canale trovato. Tieni premuto OK sulla partita in {tab} per sceglierne uno.",
  '▲▼ scroll · Back closes': "▲▼ scorri · Indietro chiude",
  'Passing': "Passaggi",
  'Rushing': "Corse",
  'Receiving': "Ricezioni",
  'Defense': "Difesa",
  'Kicking': "Calci",
  'Forwards': "Attaccanti",
  'Defensemen': "Difensori",
  'Goalies': "Portieri",
  'Batting': "Battuta",
  'Pitching': "Lanciatori",
  'Players': "Giocatori",
  'No stats for this game yet.':
      "Ancora nessuna statistica per questa partita.",
  "No stats for tennis matches.":
      "Nessuna statistica per le partite di tennis.",
  'Top performers': "Migliori giocatori",
  'Injuries': "Infortuni",
  'Goals': "Gol",
  'pen.': "rig.",
  'Team stats': "Statistiche di squadra",
  'OK = stats · hold OK = channels · ▶❚❚ = watch':
      "OK = statistiche · tieni premuto OK = canali · ▶❚❚ = guarda",
  '{channel} · full screen': "{channel} · schermo intero",
  // ── Archive tab ──────────────────────────────────────────────────────
  "Add a source": "Aggiungi una fonte",
  "Couldn't load the catalog: {error}":
      "Impossibile caricare il catalogo: {error}",
  "Couldn't reach that link.": "Impossibile raggiungere quel link.",
  "This link failed at the provider. Choose another stream.":
      "Questo link non ha funzionato presso il provider. Scegli un altro stream.",
  "Menu": "Menu",
  "No playable stream for this title.":
      "Nessuno stream riproducibile per questo titolo.",
  "No sources yet.": "Ancora nessuna fonte.",
  "None of your sources has TV shows.": "Nessuna delle tue fonti ha serie TV.",
  "None of your sources has movies.": "Nessuna delle tue fonti ha film.",
  "Nothing here yet.": "Ancora niente qui.",
  "Refresh": "Aggiorna",
  "Source link (ends with manifest.json)":
      "Link della fonte (termina con manifest.json)",
  "That source is already in the list.": "Quella fonte è già nell'elenco.",
  "This source lists no episodes for this show.":
      "Questa fonte non elenca episodi per questa serie.",
  "VesperTV ships no sources. The titles you open are requested from the source you added; nothing else is shared.":
      "VesperTV non include fonti. I titoli che apri vengono richiesti alla fonte che hai aggiunto; nient'altro viene condiviso.",
  "Your sources": "Le tue fonti",
  "{n} TV show catalogs": "{n} cataloghi di serie",
  "{n} movie catalogs": "{n} cataloghi di film",
  "Check the link here, then press Add.":
      "Controlla il link qui, poi premi Aggiungi.",
  "Hide Movies": "Nascondi Film",
  "Hide TV Shows": "Nascondi Serie TV",
  "Hide What's New": "Nascondi Novità",
  "Hide Recordings": "Nascondi registrazioni",
  "Typing a key with a remote is painful. Scan this code with your phone camera and paste the key there — it appears here for you to check and save.":
      "Digitare una chiave con il telecomando è scomodo. Scansiona questo codice con la fotocamera del telefono e incolla lì la chiave: apparirà qui per controllarla e salvarla.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and save.":
      "Digitare un link lungo con il telecomando è scomodo. Scansiona questo codice con la fotocamera del telefono e incolla lì il link: apparirà qui per controllarlo e salvarlo.",
  "Paste the key and tap Send to TV.":
      "Incolla la chiave e tocca Invia alla TV.",
  "Check it here, then press Save.": "Controlla qui, poi premi Salva.",
  "Paste the link and tap Send to TV.":
      "Incolla il link e tocca Invia alla TV.",
  "Removes the Movies tab and movie search results.":
      "Rimuove la scheda Film e i film dai risultati di ricerca.",
  "Removes the TV Shows tab and show search results.":
      "Rimuove la scheda Serie TV e le serie dai risultati di ricerca.",
  "Removes What's New from Movies and TV Shows: they open on All.":
      "Rimuove le Novità da Film e Serie TV: si aprono su Tutto.",
  "Removes the Recordings tab.": "Rimuove la scheda Registrazioni.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and add.":
      "Digitare un link lungo con il telecomando è faticoso. Scansiona questo codice con la fotocamera del telefono e incolla lì il link — apparirà qui da controllare e aggiungere.",
  // Archive: rows, search, stream picker
  'Popular': 'Popolari',
  'New': 'Novità',
  'Featured': 'In evidenza',
  'Search movies': 'Cerca film',
  'Search TV shows': 'Cerca serie TV',
  'Title': 'Titolo',
  'Searching…': 'Ricerca…',
  'Clear search': 'Cancella ricerca',
  'Results for "{query}"': 'Risultati per «{query}»',
  'No results for "{query}"': 'Nessun risultato per «{query}»',
  'Choose a stream': 'Scegli un flusso',
  "Couldn't replay the stream you picked. Choose one to resume.":
      "Impossibile riprodurre il flusso scelto. Scegline uno per riprendere.",
  'Stream {n}': 'Flusso {n}',
  // Transfer: Archive tab data
  // Media Hub tab (was Extras, before that Archive) + Multiview toggle
  // Trakt & Simkl (trackers_screen.dart, tracker rows)
  'Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.':
      "Tracciamento della visione fornito da Trakt e Simkl; VesperTV non è affiliato né approvato da nessuno dei due.",
  "Sports scores, schedules and standings come from ESPN's and TheSportsDB's public data; VesperTV is not affiliated with or endorsed by either.":
      "Risultati, calendari e classifiche sportive provengono dai dati pubblici di ESPN e TheSportsDB; VesperTV non è affiliato né approvato da nessuno dei due.",
  'Powered by Trakt (trakt.tv) and Simkl (simkl.com).':
      "Basato su Trakt (trakt.tv) e Simkl (simkl.com).",
  'VesperTV is not affiliated with or endorsed by Trakt or Simkl.':
      "VesperTV non è affiliato né approvato da Trakt o Simkl.",
  'Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.':
      "Dati sportivi da ESPN e TheSportsDB, tempi per saltare la sigla da IntroDB. VesperTV non è affiliato né approvato da loro, né da alcuna lega o squadra mostrata.",
  'The scores provider asked us to slow down. Scores will be back in a few minutes.':
      "Il fornitore dei risultati ci ha chiesto di rallentare. I risultati torneranno tra qualche minuto.",
  'ESPN refused this connection. VPNs are often blocked: try another VPN server or turn the VPN off.':
      "ESPN ha rifiutato questa connessione. Le VPN sono spesso bloccate: prova un altro server VPN o disattiva la VPN.",
  "ESPN refused the Sports helper too: in your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "ESPN ha rifiutato anche l'assistente sport: nella tua app VPN, escludi VesperTV Sports helper dalla VPN (split tunneling).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN ha rifiutato questa connessione. Le VPN sono spesso bloccate: prova un altro server VPN, disattiva la VPN oppure aggiungi l'assistente sport (Impostazioni > Sports Trak) ed escludilo dalla VPN.",
  "Scores with a VPN":
      "Risultati con una VPN",
  "Sports helper installed":
      "Assistente sport installato",
  "Add the Sports helper":
      "Aggiungi l'assistente sport",
  "ESPN, where Sports Trak gets its scores, refuses most VPN servers. The free Sports helper is a small separate app: leave it out of your VPN (split tunneling) and Sports Trak's score requests skip the VPN, while VesperTV and your channels stay in it. It only fetches scores, only for VesperTV.":
      "ESPN, da cui Sports Trak prende i risultati, rifiuta la maggior parte dei server VPN. L'assistente sport gratuito è una piccola app separata: escludila dalla VPN (split tunneling) e le richieste di risultati di Sports Trak saltano la VPN, mentre VesperTV e i tuoi canali restano dentro. Scarica solo risultati, solo per VesperTV.",
  "Leave it out of your VPN":
      "Escludilo dalla VPN",
  "The Sports helper is installed. In your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "L'assistente sport è installato. Nella tua app VPN, escludi VesperTV Sports helper dalla VPN (split tunneling).",
  'Trakt & Simkl': 'Trakt e Simkl',
  'Track what you watch, lists in the Media Hub':
      'Traccia ciò che guardi, liste nel Media Hub',
  'Connected as {name} — press OK to disconnect':
      'Connesso come {name} — premi OK per disconnettere',
  'Not available in this build yet':
      'Non ancora disponibile in questa versione',
  'Connect a watch tracker: what you watch in the Media Hub is marked as watched on your account, and your lists show up as Media Hub rows. Nothing is sent unless you connect an account.':
      'Collega un servizio di tracciamento: ciò che guardi nel Media Hub viene segnato come visto sul tuo account e le tue liste compaiono come righe nel Media Hub. Non viene inviato nulla se non colleghi un account.',
  'Watchlist and trending rows, scrobbling':
      'Righe watchlist e tendenze, scrobbling',
  'Watching and plan-to-watch rows, scrobbling':
      'Righe in visione e da vedere, scrobbling',
  'Titles from your lists play through your stream add-ons (Media Hub sources), by IMDb id. Only titles with an IMDb id are reported.':
      'I titoli delle tue liste vengono riprodotti tramite i tuoi add-on di flussi (fonti Media Hub), per id IMDb. Vengono segnalati solo i titoli con un id IMDb.',
  '{name} connected.': '{name} collegato.',
  'Disconnect {name}?': 'Disconnettere {name}?',
  'Its rows leave the Media Hub and plays are no longer reported. Your account itself is untouched.':
      'Le sue righe escono dal Media Hub e le riproduzioni non vengono più segnalate. Il tuo account non viene modificato.',
  'Disconnect': 'Disconnetti',
  'Couldn\'t reach {name}. Check the connection.':
      'Impossibile raggiungere {name}. Controlla la connessione.',
  'The code expired. Try again.': 'Il codice è scaduto. Riprova.',
  'Sign-in was not completed. Try again.':
      'L\'accesso non è stato completato. Riprova.',
  'Connect {name}': 'Collega {name}',
  'On your phone or computer, open': 'Sul telefono o sul computer, apri',
  'and enter this code:': 'e inserisci questo codice:',
  'Waiting for you to approve…': 'In attesa della tua approvazione…',
  'Try again': 'Riprova',
  'Trakt watchlist': 'Watchlist Trakt',
  'Trending on Trakt': 'Di tendenza su Trakt',
  'Watching on Simkl': 'In visione su Simkl',
  'Simkl plan to watch': 'Da vedere su Simkl',
  // Multiview picker: Live now / Sports shortcuts
  '{n} channels': '{n} canali',
  'No live games on your channels right now':
      'Nessuna partita in diretta sui tuoi canali al momento',
  // Media Hub: Connect Jellyfin / Emby (media_server_screen.dart)
  'Connect Jellyfin / Emby': 'Collega Jellyfin / Emby',
  'User name': 'Nome utente',
  'Connect': 'Collega',
  'Enter the server address and your user name.':
      'Inserisci l\'indirizzo del server e il tuo nome utente.',
  'Wrong user name or password.': 'Nome utente o password errati.',
  'This account has no movie or TV library.':
      'Questo account non ha librerie di film o serie.',
  'Couldn\'t find a Jellyfin or Emby server at that address.':
      'Nessun server Jellyfin o Emby trovato a questo indirizzo.',
  'Sign in to your own Jellyfin or Emby server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server (no transcoding).':
      'Accedi al tuo server Jellyfin o Emby: le sue librerie di film e serie compaiono nel Media Hub. I file vengono riprodotti così come sono salvati sul server (senza transcodifica).',
  'Your password is only sent to your server. VesperTV keeps the sign-in token the server gives back, not the password.':
      'La password viene inviata solo al tuo server. VesperTV conserva il token di accesso restituito dal server, non la password.',
  'Media Hub': 'Media Hub',
  'Media Hub sources': 'Fonti Media Hub',
  'Add-on sources for the Media Hub tab':
      'Fonti add-on per la scheda Media Hub',
  'Clear Media Hub?': 'Cancellare il Media Hub?',
  'Clear Media Hub': 'Cancella Media Hub',
  'Media Hub cleared.': 'Media Hub cancellato.',
  'Include Media Hub tab data': 'Includi i dati della scheda Media Hub',
  'Media Hub sources and their watch progress are sent too':
      'Vengono inviati anche le fonti Media Hub e i progressi di visione',
  'The other device keeps its own Media Hub sources':
      'L\'altro dispositivo mantiene le proprie fonti Media Hub',
  'Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.':
      'Aggiungi una fonte per sfogliare film e serie. Funziona qualsiasi fonte che segua il formato add-on catalogo/flusso.',
  'That link isn\'t a Media Hub source (it needs movie or series streams).':
      'Quel link non è una fonte Media Hub (servono flussi di film o serie).',
  'Removes every Media Hub source and its saved catalog from this device.':
      'Rimuove tutte le fonti Media Hub e il loro catalogo salvato da questo dispositivo.',
  'Hide Media Hub': 'Nascondi Media Hub',
  'Removes the Media Hub tab.': 'Rimuove la scheda Media Hub.',
  'Hide Multiview': 'Nascondi Multivista',
  'Removes the Multiview row and the player\'s Open in Multiview button.':
      'Rimuove la riga Multivista e il pulsante Apri in Multivista del lettore.',
  // Extras genre filter
  'Genre': 'Genere',
  'All genres': 'Tutti i generi',
  'genre.Action': 'Azione',
  'genre.Adventure': 'Avventura',
  'genre.Animation': 'Animazione',
  'genre.Biography': 'Biografico',
  'genre.Comedy': 'Commedia',
  'genre.Crime': 'Crimine',
  'genre.Documentary': 'Documentario',
  'genre.Drama': 'Drammatico',
  'genre.Family': 'Famiglia',
  'genre.Fantasy': 'Fantasy',
  'genre.History': 'Storico',
  'genre.Horror': 'Horror',
  'genre.Mystery': 'Mistero',
  'genre.Romance': 'Sentimentale',
  'genre.Sci-Fi': 'Fantascienza',
  'genre.Sport': 'Sport',
  'genre.Thriller': 'Thriller',
  'genre.War': 'Guerra',
  'genre.Western': 'Western',
  'genre.Reality-TV': 'Reality',
  'genre.Talk-Show': 'Talk show',
  'genre.Game-Show': 'Quiz',
  // Sports: favourite league
  'OK: show/hide or add · Hold OK: favourite league, or send an added league back to the bank':
      'OK: mostra/nascondi o aggiungi · Tieni premuto OK: campionato preferito, o rimetti nell\'archivio un campionato aggiunto',
  'Make favourite league': 'Rendi campionato preferito',
  'Remove from favourite': 'Togli dai preferiti',
  '{tab} opens on it and its games come first in Live now':
      '{tab} si apre su di esso e le sue partite vengono prima in In diretta',
  'Send back to the league bank': 'Rimetti nell\'archivio dei campionati',
  'Favourite league': 'Campionato preferito',
  // Player side panel: Pull stats
  '◀ ▶ tabs  ·  OK to watch  ·  Hold OK for stats  ·  Back to close':
      '◀ ▶ schede  ·  OK per guardare  ·  Tieni premuto OK: statistiche  ·  Indietro per chiudere',
  // Sports hero on Windows
  'Click the game again or Enter: full screen  ·  Esc: stop':
      'Clicca di nuovo la partita o Invio: schermo intero  ·  Esc: ferma',
  'Click again: watch here  ·  Hold: pick the channel':
      'Clicca di nuovo: guarda qui  ·  Tieni premuto: scegli il canale',
  // Extras floating Search / Genre bar
  'Movie genres': 'Generi di film',
  'TV show genres': 'Generi di serie',
  // Extras: watched history + recent searches
  'Recently watched': 'Visti di recente',
  'Clear recent searches': 'Cancella ricerche recenti',
  // Data pool (player stream details, Settings > General)
  "Data pool": "Data pool",
  "Data pool display": "Mostra il Data pool",
  "Press OK while a live channel plays to open a second card under the channel info with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Premi OK mentre è in onda un canale live per aprire una seconda scheda sotto le info del canale con i dettagli dello stream: risoluzione, fotogrammi al secondo, codec, bitrate, varianti di qualità, tracce audio, buffer e HDR. Disattivato: OK mostra solo le info del canale.",
  "Reading the stream…": "Lettura dello stream…",
  "Video": "Video",
  "Video bitrate": "Bitrate video",
  "Picture": "Immagine",
  "Quality variants": "Varianti di qualità",
  "One (not adaptive)": "Una (non adattivo)",
  "Audio": "Audio",
  "Audio tracks": "Tracce audio",
  "Stream": "Stream",
  "Buffered": "Nel buffer",
  "{seconds} s": "{seconds} s",
  "State": "Stato",
  "Buffering…": "Buffering…",
  "Playing for {time}": "In riproduzione da {time}",
  "Paused": "In pausa",
  "Device HDR": "HDR del dispositivo",
  "Not reported by the stream": "Non indicato dallo stream",
  "Mono": "Mono",
  "Stereo": "Stereo",
  "Direct stream": "Stream diretto",
  "Yes": "Sì",
  "No": "No",
  "Stream bitrate": "Bitrate dello stream",
  "Declared bitrate": "Bitrate dichiarato",
  "Dropped frames": "Fotogrammi persi",
  "(measured)": "(misurato)",
  "Measuring…": "Misurazione…",
  // Settings categories (left panel)
  "Playlists & guide": "Liste e guida",
  "Your playlists and their logins, the TV guide (EPG) and the viewer profiles.":
      "Le tue liste e i loro accessi, la guida TV (EPG) e i profili.",
  "Everything the Media Hub uses: its add-on sources, online subtitles, Trakt & Simkl watch tracking and the optional TMDB key.":
      "Tutto ciò che usa il Media Hub: le fonti add-on, i sottotitoli online, il monitoraggio Trakt e Simkl e la chiave TMDB facoltativa.",
  "Interface": "Interfaccia",
  "How the app looks and what it shows: theme, tabs, matching the TV's frame rate, the player's extras and reminders.":
      "Aspetto dell’app e cosa mostra: tema, schede, frequenza dei fotogrammi del televisore, extra del lettore e promemoria.",
  "Hide Movies, TV Shows, Media Hub, Recordings or Multiview":
      "Nascondi Film, Serie TV, Media Hub, Registrazioni o Multiview",
  "Fixes for the picture on some Fire TV sticks":
      "Correzioni per l’immagine su alcune chiavette Fire TV",
  "Dolby Atmos to your soundbar or receiver":
      "Dolby Atmos alla tua soundbar o al ricevitore",
  "Surround passthrough (Dolby Atmos)": "Audio surround diretto (Dolby Atmos)",
  "Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.":
      "Invia l'audio Dolby Digital, Dolby Atmos e DTS così com'è alla soundbar o al ricevitore (passthrough HDMI), così può riprodurre l'Atmos. Disattivato: questo dispositivo converte prima quell'audio in stereo/5.1 normale e l'Atmos si perde. Attivato, il volume di quell'audio si regola solo sulla TV o sul ricevitore, e se su un canale non senti nulla, disattivalo. Il Multiview usa sempre l'audio normale (lì il passthrough lasciava suonare gli schermi silenziati). Vale dal canale successivo.",
  "Stream details when you press OK on a channel":
      "Dettagli del flusso quando premi OK su un canale",
  "One list for every playlist, or one per playlist":
      "Un elenco per tutte le liste, o uno per lista",
  "The connections tip when opening Multiview":
      "Il suggerimento sulle connessioni all’apertura di Multiview",
  "The \"Hold > to resume\" pill":
      "La pillola «Tieni premuto > per riprendere»",
  "Language and clock, what plays when the app starts, Fast startup, and clearing your history.":
      "Lingua e orologio, cosa parte all’avvio, Avvio rapido e la cancellazione della cronologia.",
  "App language and 24-hour clock": "Lingua dell’app e orologio 24 ore",
  "Resume the last channel, Fast startup":
      "Riprendi l’ultimo canale, Avvio rapido",
  "Clear searches, channels, Continue Watching":
      "Cancella ricerche, canali, Continua a guardare",
  "Device & data": "Dispositivo e dati",
  "Move your whole setup to another device, keep a backup of it, and update VesperTV.":
      "Copia l’intera configurazione su un altro dispositivo, conservane un backup e aggiorna VesperTV.",
  // Own live groups (Move to group)
  "Move to group…": "Sposta in un gruppo…",
  "Move {name} to": "Sposta {name} in",
  "New group…": "Nuovo gruppo…",
  "Back to {group}": "Torna in {group}",
  "New group": "Nuovo gruppo",
  "Group name": "Nome del gruppo",
  "{name} is now in {group}": "{name} ora è in {group}",
  "Delete this group": "Elimina questo gruppo",
  "{group} deleted. Its channels are back in their groups.":
      "{group} eliminato. I suoi canali tornano nei loro gruppi.",
  // Fast startup
  "Press Back to use the app now. Movies and TV Shows keep updating behind it.":
      "Premi Indietro per usare subito l’app. Film e Serie TV continuano ad aggiornarsi in background.",
  "Update while VesperTV is closed": "Aggiorna quando VesperTV è chiuso",
  "The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "La guida e le tue playlist si aggiornano con la solita frequenza anche ad app chiusa, così sono pronte quando la apri. Alcuni box lo mettono in pausa in standby. Anche quando VesperTV resta sullo schermo senza che nessuno lo usi: mai mentre qualcosa è in riproduzione o in registrazione o suona V-Musik, né per 30 minuti dopo il telecomando.",
  "Update in the background": "Aggiorna in background",
  "When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.":
      "Quando è il momento di aggiornare i contenuti, apre subito la TV in diretta e aggiorna Film e Serie TV in background. Si completano nei prossimi minuti e il telecomando può risultare più lento fino alla fine. Si applica dal prossimo avvio.",
  "Fast startup": "Avvio rapido",
  "Ask before exiting": "Chiedi prima di uscire",
  "Back on the first screen asks before leaving, so one Back too many doesn't close the app.":
      "Indietro nella prima schermata chiede prima di uscire: un Indietro di troppo non chiude l’app.",
  "Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn't close the app.":
      "Menu nella prima schermata mostra un avviso e un secondo Menu va alla schermata Home di Apple TV: un Menu di troppo non chiude l’app.",
  "Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.":
      "Apre l’app senza aspettare il caricamento di Film e Serie TV; si completano qualche secondo dopo. Per dispositivi veloci — lascialo disattivato su un box più vecchio se l’app si chiude da sola subito dopo l’avvio. Vale dal prossimo avvio.",
  // Group hold menu: New group
  "{group} created. Hold OK on a channel > Move to group… to add channels.":
      "{group} creato. Tieni premuto OK su un canale > Sposta in un gruppo… per aggiungere canali.",
  // Channel menu: Remove from group
  "Remove from {group}": "Rimuovi da {group}",
  // Settings > Device & data > Send log
  "Send log": "Invia log",
  "Send the app's log to the developer":
      "Invia il log dell'app allo sviluppatore",
  "Sending...": "Invio...",
  "Send again": "Invia di nuovo",
  "Log sent. Your code:": "Log inviato. Il tuo codice:",
  "Mention this code on Reddit or Discord with what happened, so the developer can find your log.":
      "Indica questo codice su Reddit o Discord insieme a cosa è successo, così lo sviluppatore trova il tuo log.",
  "Something not working? Send the app's log to the VesperTV developer. It holds what the app did recently (this session and the last one) and your device model, nothing else.":
      "Qualcosa non funziona? Invia il log dell'app allo sviluppatore di VesperTV. Contiene ciò che l'app ha fatto di recente (questa sessione e la precedente) e il modello del dispositivo, nient'altro.",
  "Server addresses, user names, passwords and other private details are removed before sending.":
      "Indirizzi dei server, nomi utente, password e altri dati privati vengono rimossi prima dell'invio.",
  "Too many logs sent from here. Try again in an hour.":
      "Troppi log inviati da qui. Riprova tra un'ora.",
  "Couldn't send the log. Check the internet connection and try again.":
      "Impossibile inviare il log. Controlla la connessione a Internet e riprova.",
  // Recordings (Sports Trak recording, Recordings tab)
  "Watch live": "Guarda in diretta",
  "Play from the start": "Riproduci dall'inizio",
  "What has been recorded so far": "Quanto registrato finora",
  "Stop recording": "Interrompi la registrazione",
  "Keeps what has been recorded": "Conserva quanto registrato",
  "Cancel recording": "Annulla la registrazione",
  "Delete recording": "Elimina la registrazione",
  "Frees {size}": "Libera {size}",
  "Removes it from the list": "La rimuove dall'elenco",
  "Recordings": "Registrazioni",
  "Recording every {team} game": "Registra ogni partita di {team}",
  "Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.":
      "Ancora nessuna registrazione. Tieni premuto OK su una partita in {tab} e scegli Registra, oppure tieni premuto OK su un canale in diretta.",
  "Recording now": "In registrazione",
  "Recorded": "Registrati",
  "{used} of {cap} GB used": "{used} usati su {cap} GB",
  "{size} in the network folder": "{size} nella cartella di rete",
  "Copy to this device": "Copia su questo dispositivo",
  "{size}, to watch without the network": "{size}, da guardare senza rete",
  "Play from the network folder": "Riproduci dalla cartella di rete",
  "Copying to this device. It shows under Downloading.":
      "Copia su questo dispositivo in corso. Appare in Download in corso.",
  "On the network folder": "Nella cartella di rete",
  "Looking in the network folder…": "Ricerca nella cartella di rete…",
  "The network folder can't be reached: {reason}":
      "Impossibile raggiungere la cartella di rete: {reason}",
  "Nothing new there. Downloads and recordings that another device saves there show up here.":
      "Niente di nuovo. I download e le registrazioni salvati lì da un altro dispositivo appaiono qui.",
  "Save only": "Salva soltanto",
  "Saved. Its files show in Recordings; this device keeps saving to itself.":
      "Salvato. I suoi file appaiono in Registrazioni; questo dispositivo continua a salvare su se stesso.",
  "Taking a tablet on a trip? Set up the same folder on it with Save only, then copy what the TV saved there: Recordings > On the network folder.":
      "Un tablet in viaggio? Imposta su di esso la stessa cartella con Salva soltanto, poi copia ciò che la TV vi ha salvato: Registrazioni > Nella cartella di rete.",
  "The file is no longer in the network folder":
      "Il file non è più nella cartella di rete",
  "REC · {size}": "REG · {size}",
  "Waiting for a channel": "In attesa di un canale",
  "Interrupted · {size}": "Interrotta · {size}",
  "Missed": "Persa",
  "Failed": "Non riuscita",
  "Live channel": "Canale in diretta",
  "Start early: {min} min": "Inizia prima: {min} min",
  "Before a show's or game's scheduled start":
      "Prima dell'inizio previsto di un programma o di una partita",
  "Keep recording: {min} min": "Continua a registrare: {min} min",
  "After a show's or game's scheduled end, for overtime and late programmes. Ends sooner when another recording needs the connection.":
      "Dopo la fine prevista di un programma o di una partita, per supplementari e ritardi. Finisce prima se un'altra registrazione ha bisogno della connessione.",
  "Space for recordings: {gb} GB": "Spazio per le registrazioni: {gb} GB",
  "{used} used. Recording stops when this is full or the storage has less than 1 GB left.":
      "{used} usati. La registrazione si ferma quando lo spazio è pieno o resta meno di 1 GB.",
  "Save recordings to": "Salva le registrazioni in",
  "USB drive / SD card": "Chiavetta USB / scheda SD",
  "This device": "Questo dispositivo",
  "{free} free of {total}": "{free} liberi su {total}",
  "Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.":
      "Collega una chiavetta USB o una scheda SD per registrare lì. Le registrazioni su questo dispositivo vengono eliminate se VesperTV viene disinstallato.",
  "Recording in progress": "Registrazione in corso",
  "{title} is recording on {channel}. Your playlist allows one connection, so playing another of its channels stops the recording.":
      "{title} è in registrazione su {channel}. La tua playlist consente una connessione, quindi guardare un altro dei suoi canali interrompe la registrazione.",
  "Recording cancelled": "Registrazione annullata",
  "Not enough free space to record": "Spazio insufficiente per registrare",
  "Recording {title}": "Registrazione di {title}",
  "{title} will be recorded": "{title} verrà registrata",
  "No longer recording every {team} game":
      "Le partite di {team} non vengono più registrate",
  "Every {team} game will be recorded":
      "Ogni partita di {team} verrà registrata",
  "Waiting for a channel in the guide": "In attesa di un canale nella guida",
  "Record": "Registra",
  "{channel} · starts now": "{channel} · inizia ora",
  "{channel} · from {time}": "{channel} · dalle {time}",
  "Stop recording every {team} game":
      "Smetti di registrare ogni partita di {team}",
  "Record every {team} game": "Registra ogni partita di {team}",
  "Recordings already made are kept": "Le registrazioni già fatte restano",
  "One team at a time, on the channel {tab} picks":
      "Una squadra alla volta, sul canale scelto da {tab}",
  "Replaces {team}": "Sostituisce {team}",
  "Recording stopped": "Registrazione interrotta",
  "Margins, space and where recordings are saved":
      "Margini, spazio e dove si salvano",
  "Record until the show ends": "Registra fino alla fine del programma",
  "Record until I stop it": "Registra finché non la interrompo",
  "Keeps going across shows (4 hours at most)":
      "Continua tra un programma e l'altro (massimo 4 ore)",
  "{title} · stops at {time}": "{title} · si ferma alle {time}",
  "No guide for this channel: stops after 2 hours":
      "Nessuna guida per questo canale: si ferma dopo 2 ore",
  // Media Hub: Ready tag / Debrid accounts
  "Cleared": "Cancellato",
  "Saved — key verified ✓": "Salvato — chiave verificata ✓",
  "Saved, but {service} rejected the key — double-check it":
      "Salvato, ma {service} ha rifiutato la chiave — controllala",
  "This page doesn't add movies or shows":
      "Questa pagina non aggiunge film o serie",
  "Open Media Hub sources": "Apri le fonti Media Hub",
  "What these keys do": "A cosa servono queste chiavi",
  "Only for the \"Ready\" tag. Add content in Media Hub sources":
      "Solo per l'etichetta «Pronto». I contenuti si aggiungono in Fonti Media Hub",
  // Sports Trak: League bank heading for college conferences
  "College": "Universitario",
  // Settings > General > Support VesperTV
  "Support VesperTV": "Sostieni VesperTV",
  "How you can help": "Come aiutare",
  "VesperTV is free and always will be: no ads, no tracking, no paid features. The support page shows how you can help pay for the server, the website and development.":
      "VesperTV è gratuito e lo sarà sempre: niente pubblicità, niente tracciamento, nessuna funzione a pagamento. La pagina di supporto spiega come aiutare a pagare il server, il sito e lo sviluppo.",
  "Supporting is a thank-you, never a paywall: everyone gets the same app.":
      "Sostenere è un grazie, mai un accesso a pagamento: tutti hanno la stessa app.",
  // Settings > General > Remote tips
  "Language and clock, what plays when the app starts, Fast startup, your Home wallpaper, clearing your history, and remote tips.":
      "Lingua e orologio, cosa parte all'avvio, Avvio rapido, il tuo sfondo della Home, cancellare la cronologia e i trucchi del telecomando.",
  "Remote tips": "Trucchi telecomando",
  "Every hold menu and shortcut, on your phone":
      "Ogni menu a pressione lunga e scorciatoia, sul tuo telefono",
  "Every hold menu and remote shortcut, on one page: hold OK on channels, groups and posters, the side panel on ← in full screen, Multiview, Sports Trak and more.":
      "Ogni menu a pressione lunga e scorciatoia del telecomando in una sola pagina: tenere premuto OK su canali, gruppi e locandine, il pannello laterale con ← a schermo intero, Multiview, Sports Trak e altro.",
  "Scan with your phone, or open": "Inquadra con il telefono, oppure apri",
  "Open": "Apri",
  "The basics: hold OK (about half a second) opens a menu almost everywhere. Back always steps out one level. OK twice on a channel = full screen.":
      "Le basi: tenere premuto OK (circa mezzo secondo) apre un menu quasi ovunque. Indietro esce sempre di un livello. OK due volte su un canale = schermo intero.",
  "Fetching…": "Recupero…",
  // Media Hub: list-only sources
  "Plays through your other sources": "Si riproduce con le tue altre sorgenti",
  // Search: Media Hub results
  "Search Live TV, Movies, TV Shows & the Media Hub":
      "Cerca TV in diretta, film, serie TV e il Media Hub",
  // Player: what an unreadable link really served
  "This file's format can't be played here. Try another stream (an MKV or MP4 one).":
      "Il formato di questo file non può essere riprodotto qui. Prova un altro flusso (MKV o MP4).",
  "Your source sent a message instead of the video:":
      "La tua sorgente ha inviato un messaggio invece del video:",
  "Check your source (plan limits, active downloads), or pick another stream.":
      "Controlla la sorgente (limiti del piano, download attivi) oppure scegli un altro flusso.",
  // Media Hub: import add-ons (pasted links, Stremio)
  "Added to the Media Hub: {names}": "Aggiunto al Media Hub: {names}",
  "Added to subtitle add-ons: {names}":
      "Aggiunto agli add-on dei sottotitoli: {names}",
  "Already added: {names}": "Già aggiunto: {names}",
  "Not usable in VesperTV: {names}": "Non utilizzabile in VesperTV: {names}",
  "Couldn't reach: {names}": "Non raggiungibile: {names}",
  "On your phone, scan the code or open":
      "Sul telefono, inquadra il codice o apri",
  "Code": "Codice",
  "Add {n} add-ons": "Aggiungi {n} add-on",
  "Already added": "Già aggiunto",
  "Can't play in VesperTV": "Non riproducibile in VesperTV",
  "Several links at once work too.": "Funzionano anche più link insieme.",
  "{n} links checked": "{n} link controllati",
  // Data pool on movies / episodes
  "Press OK while a channel, movie or episode plays to open a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Premi OK durante la riproduzione di un canale, un film o un episodio per aprire una scheda con i dettagli del flusso: risoluzione, fotogrammi al secondo, codec, bitrate, varianti di qualità, tracce audio, buffer e HDR. Disattivato: OK mostra solo le info del canale.",
  "Stream details when you press OK while watching":
      "Dettagli del flusso premendo OK durante la visione",
  // CFL official feed
  'East Division': 'Divisione Est',
  'West Division': 'Divisione Ovest',
  'Score unavailable': 'Punteggio non disponibile',
  'Passing yards': 'Yard su passaggio',
  'Rushing yards': 'Yard su corsa',
  'Net offence': 'Attacco netto',
  'First downs': 'Primi down',
  'Sacks': 'Sack',
  '2nd down conversions': 'Conversioni al 2° down',
  'Turnovers': 'Palle perse',
  'Penalties (yards)': 'Penalità (yard)',
  'Field goals': 'Field goal',
  'Time of possession': 'Tempo di possesso',
  'Punting': 'Punt',
  'Kickoffs': 'Kickoff',
  'Kickoff returns': 'Ritorni di kickoff',
  'Punt returns': 'Ritorni di punt',

  "Pick channels myself": "Scegli i miei canali",
  "All groups": "Tutti i gruppi",
  "{count} selected": "{count} selezionati",
  "Select results": "Seleziona risultati",
  "Clear results": "Deseleziona risultati",
  "Browse all channels": "Sfoglia tutti i canali",
  "My sports channels": "I miei canali sportivi",
  "List name": "Nome elenco",
  "Add to list": "Aggiungi a elenco",
  "Create list": "Crea elenco",
  "Edit list": "Modifica elenco",
  "Versions": "Versioni",
  "My lists": "I miei elenchi",
  "League networks": "Canali delle leghe",
  "Sports networks": "Canali sportivi",
  "Regional channels": "Canali regionali",
  "Channels": "Canali",
  "Games": "Partite",
  "Use a playlist group": "Usa un gruppo della playlist",
  "Rename list": "Rinomina elenco",
  "Delete list": "Elimina elenco",

  "Filters": "Filtri",
  "Edit tags": "Modifica etichette",
  "Country": "Paese",
  "Network": "Rete",
  "Sport": "Sport",
  "League": "Lega",
  "Group": "Gruppo",
  "Unknown": "Sconosciuto",
  "Clear all": "Cancella tutto",
  "Keep this list updated": "Mantieni aggiornato questo elenco",
  "Comma-separated tags": "Etichette separate da virgole",
  "Add sources": "Aggiungi fonti",
  "More sources": "Altre fonti",
  "Your added source": "Fonte aggiunta da te",
  "This game": "Questa partita",
  "hockey": "Hockey",
  "basketball": "Pallacanestro",
  "football": "Football americano",
  "soccer": "Calcio",
  "baseball": "Baseball",
  "tennis": "Tennis",
  "golf": "Golf",
  "racing": "Automobilismo",

  "Trailer": "Trailer",
  "Cast": "Cast",
  "Unable to open trailer": "Impossibile aprire il trailer",
  "Next episode airs {date}": "Il prossimo episodio va in onda il {date}",
  "Next episode: {code} · {date}": "Prossimo episodio: {code} · {date}",
  "YouTube playback needs Android System WebView or Microsoft Edge WebView2.":
      "La riproduzione di YouTube richiede Android System WebView o Microsoft Edge WebView2.",
  "YouTube could not play this video ({code}).":
      "YouTube non può riprodurre questo video ({code}).",
  "Open in YouTube": "Apri in YouTube",
  "Back 10 seconds": "Indietro di 10 secondi",
  "Forward 10 seconds": "Avanti di 10 secondi",
  "Play / pause": "Riproduci / pausa",
  "Mark season watched": "Segna stagione come vista",
  "Mark season unwatched": "Segna stagione come non vista",
  "Season {season} marked as watched": "Stagione {season} segnata come vista",
  "Season {season} marked as unwatched":
      "Stagione {season} segnata come non vista",
  "Colour": "Colore",
  "Kids profile": "Profilo bambini",
  "Photo": "Foto",
  "Profile": "Profilo",
  "Actions": "Azioni",
  "Active": "Attivo",
  "Kids & PIN": "Bambini e PIN",
  "Scan with your phone to add a photo":
      "Scansiona con il telefono per aggiungere una foto",
  "Choose a photo": "Scegli una foto",
  "Remove photo": "Rimuovi foto",
  "Choose a photo and tap Send to TV.":
      "Scegli una foto e tocca Invia alla TV.",
  "Your photo appears here automatically.":
      "La foto appare qui automaticamente.",
  "Could not read photo. Choose a JPEG or PNG under 2 MB.":
      "Impossibile leggere la foto. Scegli un JPEG o PNG inferiore a 2 MB.",
  "Could not save profile. Try again.":
      "Impossibile salvare il profilo. Riprova.",
  "Watch history": "Cronologia di visione",
  "Hidden groups and channels": "Gruppi e canali nascosti",
  "Home rows layout": "Disposizione righe Home",
  "What should this profile get from Main?":
      "Cosa deve ricevere questo profilo da Principale?",
  "Copies are independent. Playlists, accounts and device settings stay shared.":
      "Le copie sono indipendenti. Playlist, account e impostazioni del dispositivo restano condivisi.",
  "Everything": "Tutto",
  "None": "Nessuno",
  "Save name": "Salva nome",
  "Saving…": "Salvataggio…",
  "Profile restrictions are fixed when the profile is created.":
      "Le restrizioni vengono fissate alla creazione del profilo.",
  "{n} groups allowed": "{n} gruppi consentiti",
  "{groups} groups hidden · {channels} channels hidden":
      "{groups} gruppi nascosti · {channels} canali nascosti",
  "Main cannot be deleted": "Impossibile eliminare Principale",
  "Hold OK on a profile to edit it. Hold OK on a season to mark it watched or unwatched.":
      "Tieni premuto OK su un profilo per modificarlo o su una stagione per segnarla vista o non vista.",
  'Coming soon': 'Prossimamente',
  "Expand": "Espandi",
  "Fill the screen with the Timeline guide":
      "Riempi lo schermo con la guida dei programmi",
  "Channel numbers": "Numeri dei canali",
  "Show a number before each channel in the guide.":
      "Mostra un numero davanti a ogni canale nella guida.",
  "Long channel names on two lines": "Nomi lunghi dei canali su due righe",
  "Channel names that don't fit go on a second line in the guide.":
      "I nomi dei canali che non entrano vanno su una seconda riga nella guida.",
  "Programme details in the guide": "Dettagli del programma nella guida",
  "Stay on a programme for 1 second to see its description under it.":
      "Resta 1 secondo su un programma per vederne la descrizione sotto.",
  "The live channel fills the screen behind a see-through guide":
      "Il canale in diretta riempie lo schermo dietro una guida semitrasparente",
  "Source: {source}": "Fonte: {source}",
  "File size: {size}": "Dimensione del file: {size}",
  "File size unavailable": "Dimensione del file non disponibile",

  // Automatic detail trailers.
  "Automatic trailers": "Trailer automatici",
  "Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.":
      "Riproduci automaticamente con audio i trailer disponibili nelle pagine di film e serie IPTV e Media Hub.",
  "Trailers": "Trailer",
  "Play trailers automatically on movie and show pages":
      "Riproduzione automatica dei trailer nelle pagine di film e serie",
  "Trailers on Media Hub cards": "Trailer nelle schede del Media Hub",
  "Resting on a title in Media Hub's rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide).":
      "Restando su un titolo nelle righe e nelle collezioni del Media Hub, la sua scheda si allarga e riproduce il trailer, con l'audio (Collezione completa: con Locandine su Larghe).",
  "Remove \"{title}\" from history?": "Rimuovere \"{title}\" dalla cronologia?",
  "Import from storage": "Importa da memoria esterna",
  "Add M3U playlists and Media Hub sources from USB or external storage":
      "Aggiungi playlist M3U e fonti Media Hub da USB o memoria esterna",
  "Choose a folder": "Scegli una cartella",
  // Add Playlist > File (2026-12-05).
  "This file is empty.": "Questo file è vuoto.",
  "This file is too big (over {mb} MB).":
      "Questo file è troppo grande (oltre {mb} MB).",
  "This file is one stream (HLS), not a list of channels.":
      "Questo file è un singolo flusso (HLS), non un elenco di canali.",
  "This is not a channel playlist. Choose an M3U file.":
      "Non è una lista di canali. Scegli un file M3U.",
  "All files": "Tutti i file",
  "Send it from your phone": "Invialo dal telefono",
  "Scan this code with your phone on the same Wi-Fi as this TV and pick the playlist file there (Downloads, Google Drive, iCloud…). It comes straight to this TV, not through the internet.":
      "Inquadra questo codice con il telefono, sullo stesso Wi-Fi di questa TV, e scegli lì il file della lista (Download, Google Drive, iCloud…). Arriva direttamente su questa TV, senza passare da internet.",
  "No network address found. Connect this TV to your Wi-Fi or network, then try again.":
      "Nessun indirizzo di rete trovato. Collega questa TV al Wi-Fi o alla rete e riprova.",
  "Pick the playlist file and tap Send to TV.":
      "Scegli il file della lista e tocca «Send to TV».",
  "Check the name here, then press Add Playlist.":
      "Controlla il nome qui, poi premi Aggiungi lista.",
  "Receiving… {size}": "Ricezione… {size}",
  "Received {name}. Send another file to replace it.":
      "{name} ricevuto. Invia un altro file per sostituirlo.",
  "This device has no file picker. Send the file from your phone instead.":
      "Questo dispositivo non ha un selettore di file. Invia invece il file dal telefono.",
  "Could not read this file.": "Impossibile leggere questo file.",
  "Received {name} from your phone. Check the name, then press Add Playlist.":
      "{name} ricevuto dal telefono. Controlla il nome, poi premi Aggiungi lista.",
  "Playlist file": "File della lista",
  "Copying the file…": "Copia del file…",
  "Current file: {name}": "File attuale: {name}",
  "No file chosen yet.": "Nessun file scelto.",
  "Choose a file": "Scegli un file",
  "Choose another file": "Scegli un altro file",
  "The playlist stays on this device: Sync leaves it out, Transfer and backups take it along. Update Content reads this copy again; for a newer file, choose it again.":
      "La lista resta su questo dispositivo: la sincronizzazione la esclude, il trasferimento e i backup la portano con sé. Agg. contenuti rilegge questa copia; per un file più recente, sceglilo di nuovo.",
  "Choose a playlist file first.": "Scegli prima un file di lista.",
  "The file is gone. Choose it again.":
      "Il file non c'è più. Scegli di nuovo il file.",
  "File": "File",
  "On this device only: Sync leaves it out. Update Content reads this copy again; for a newer file, choose it again.":
      "Solo su questo dispositivo: la sincronizzazione la esclude. Agg. contenuti rilegge questa copia; per un file più recente, sceglilo di nuovo.",
  "Choose the file again": "Scegli di nuovo il file",
  "The playlist file is no longer on this device. Choose it again in Playlist Manager.":
      "Il file della lista non è più su questo dispositivo. Sceglilo di nuovo in Gestione liste.",
  "Page does not open on the phone? A VPN on this TV can block it: turn the VPN off while you send the file.":
      "La pagina non si apre sul telefono? Una VPN su questa TV può bloccarla: disattiva la VPN mentre invii il file.",
  "Import from storage?": "Importare dalla memoria esterna?",
  "Import": "Importa",
  "Import \"{name}\"? M3U playlists and included Media Hub sources are added without replacing your current setup.":
      "Importare \"{name}\"? Le playlist M3U e le fonti Media Hub incluse vengono aggiunte senza sostituire la configurazione attuale.",
  "Import M3U playlists and Media Hub source links from USB, SD card or external storage. Choose M3U/M3U8 playlists or TXT/JSON source files.":
      "Importa playlist M3U e collegamenti a fonti Media Hub da USB, scheda SD o memoria esterna. Scegli playlist M3U/M3U8 o file di fonti TXT/JSON.",
  "Could not read this storage location. Use Choose a folder to grant access.":
      "Impossibile leggere questa posizione. Usa Scegli una cartella per concedere accesso.",
  "No folder picker on this device. Browse the storage devices below instead.":
      "Questo dispositivo non ha un selettore di cartelle. Sfoglia le memorie elencate sotto.",
  "No playlists or source files in this folder.":
      "Nessuna playlist o file di fonti in questa cartella.",
  "Imported {items} playlist items and {sources} Media Hub sources. {existing} sources already existed; {failed} could not be reached.":
      "Importati {items} elementi delle playlist e {sources} fonti Media Hub. {existing} fonti erano già presenti; {failed} non erano raggiungibili.",
  "Could not import this file. Choose an M3U channel playlist or a TXT/JSON file containing Media Hub manifest links.":
      "Impossibile importare questo file. Scegli una lista di canali M3U o un file TXT/JSON con collegamenti ai manifest di Media Hub.",
  "Hide profiles": "Nascondi profili",
  "Hides the profiles row on Home.": "Nasconde la riga dei profili nella Home.",
  "Mini player on Home": "Mini player nella Home",
  "OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.":
      "OK su una scheda live la avvia in alto a destra nella Home, OK di nuovo la apre a schermo intero (con Anteprima alla selezione attiva, la scheda su cui ti fermi parte da sola). Play/Pausa o tenere premuto OK la ferma.",
  "Stop mini player": "Ferma il mini player",
  "Turn off the mini player": "Disattiva il mini player",
  "Turn on the mini player": "Attiva il mini player",
  "Preferred audio language": "Lingua audio preferita",
  "Preferred subtitle language": "Lingua dei sottotitoli preferita",
  "Source default": "Predefinita della sorgente",
  "Movies and episodes use these languages when available. Your manual track choices take priority when resuming.":
      "Film ed episodi usano queste lingue quando disponibili. Le tracce scelte manualmente hanno la priorità alla ripresa.",
  "Playback": "Riproduzione",
  "Frame rate & resolution": "Frequenza fotogrammi e risoluzione",
  "Video, audio, subtitles, trailers and player behaviour.":
      "Video, audio, sottotitoli, trailer e comportamento del lettore.",
  "Theme, tabs, favourites and how the app looks.":
      "Tema, schede, preferiti e aspetto dell’app.",
  "Audio languages, subtitles and surround sound":
      "Lingue audio, sottotitoli e audio surround",
  "Media Hub playback": "Riproduzione Media Hub",
  "Default stream selection for movies and episodes":
      "Selezione predefinita del flusso per film ed episodi",
  "Boxing": "Pugilato",
  "Stream sources": "Sorgenti dello streaming",
  "Up/Down: browse · OK: switch · Back: close":
      "Su/Giù: sfoglia · OK: cambia · Indietro: chiudi",
  "Could not load stream sources.":
      "Impossibile caricare le sorgenti dello streaming.",
  "Could not switch stream. Try another source.":
      "Impossibile cambiare streaming. Prova un’altra sorgente.",
  "Current stream": "Streaming attuale",
  "Size unknown": "Dimensione sconosciuta",
  "View source URL": "Visualizza URL della fonte",
  "Source URL": "URL della fonte",
  "Copy URL": "Copia URL",
  "URL copied": "URL copiato",
  "Goals alert": "Avviso gol",
  "Score alerts for My Teams on any screen":
      "Avvisi di punteggio per Le mie squadre su ogni schermata",
  "Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.":
      "Mostra un avviso in alto a sinistra quando segna una squadra in Le mie squadre. Gli avvisi seguono gli aggiornamenti del punteggio e si interrompono quando i punteggi sono nascosti.",
  "{team} scored!": "{team} ha segnato!",
  "{first} {firstScore} – {secondScore} {second}":
      "{first} {firstScore} – {secondScore} {second}",
  'Catch-up is not available for this channel.':
      'La TV on demand non è disponibile per questo canale.',
  'This programme is not available in catch-up.':
      'Questo programma non è disponibile in replay.',
  "Hide Catch-up group": "Nascondi il gruppo Replay",
  "Removes the TV tab's Catch-up row (every channel you can replay).":
      "Toglie la riga Replay dalla scheda TV (tutti i canali da rivedere).",
  "No channels with catch-up.": "Nessun canale con replay.",
  "Catch-up playlists": "Playlist con replay",
  "Hidden here · {n} channels": "Nascosta qui · {n} canali",
  'Catch-up': 'Replay',
  'Previous programme': 'Programma precedente',
  'Next programme': 'Programma successivo',
  'Watch from the start': "Guarda dall'inizio",
  '{time} behind live': '{time} indietro rispetto alla diretta',
  'Back to live': 'Torna alla diretta',
  'Catch-up {time}': 'Replay {time}',
  'Now': 'Adesso',
  "Refined finish": "Finitura raffinata",
  "Glossy surfaces, reflections and blur. Uses more graphics resources.":
      "Superfici lucide, riflessi e sfocatura. Usa più risorse grafiche.",
  "Video HDR": "HDR video",
  "Decoder HDR": "HDR decodificato",
  "Unknown / not reported": "Sconosciuto / non indicato",
  "{format} (stream)": "{format} (flusso)",
  "{format} (decoder)": "{format} (decoder)",
  "File size": "Dimensione del file",

  // Match-specific score alerts.
  "Remove goals alert for {league}": "Rimuovi gli avvisi gol per {league}",
  "Goals alert for all of {league}": "Avvisi gol per tutta la {league}",
  "Notify me of every goal in this league (while VesperTV is open). Hide scores pauses alerts.":
      "Avvisami di ogni gol di questa lega (con VesperTV aperto). Nascondi punteggi mette in pausa gli avvisi.",
  "Watch game button": "Pulsante Guarda la partita",
  "A reminded game offers Watch game in the player at kickoff":
      "Una partita con promemoria propone Guarda la partita nel player al calcio d'inizio",
  "When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.":
      "Quando una partita con promemoria sta per iniziare, un pulsante Guarda la partita appare nel player per 10 minuti. Premi Su dalla barra del player per raggiungerlo, poi OK per passare alla partita sul canale migliore. Imposta un promemoria tenendo premuto OK sulla partita. {app} deve essere aperto. Salvato per questo profilo.",
  "Watch game": "Guarda la partita",
  // The player's Game stats option and Sports Trak's game menu (2026-12-05).
  "Game stats": "Statistiche partita",
  "When the next episode starts by itself":
      "Quando l'episodio successivo parte da solo",
  "Play the next episode": "Riproduci l'episodio successivo",
  "30 seconds before the end": "30 secondi prima della fine",
  "When the episode ends": "Alla fine dell'episodio",
  "Never": "Mai",
  "{when}. On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "{when}. Negli episodi delle serie, la scheda Prossimo fa il conto alla rovescia e l'episodio successivo parte da solo. Mai: nessun conto alla rovescia, l'episodio va fino alla fine.",
  "Set goals alert for this match": "Attiva gli avvisi gol per questa partita",
  "Remove goals alert for this match":
      "Rimuovi gli avvisi gol per questa partita",
  "Notify me when either team scores (while VesperTV is open). Hide scores pauses alerts.":
      "Avvisami quando segna una delle squadre (mentre VesperTV è aperto). Nascondere i punteggi sospende gli avvisi.",
  "Could not save score alert.": "Impossibile salvare l’avviso del punteggio.",
  // Game reminder timing.
  "1 hour before": "1 ora prima",
  "1 day before": "1 giorno prima",
  "1 week before": "1 settimana prima",
  "At game time only": "Solo all’inizio della partita",
  "15 minutes before": "15 minuti prima",
  "Reminder timing": "Orario del promemoria",
  "Advance reminders also notify at game time. VesperTV must be open.":
      "I promemoria anticipati avvisano anche all’inizio della partita. VesperTV deve essere aperto.",
  "This reminder time has passed":
      "L’orario di questo promemoria è già passato",
  "Choose when to be reminded (while VesperTV is open)":
      "Scegli quando ricevere il promemoria (mentre VesperTV è aperto)",
  "Starts in 1 hour": "Inizia tra 1 ora",
  "Starts in 1 day": "Inizia tra 1 giorno",
  "Starts in 1 week": "Inizia tra 1 settimana",
  "Schedule": "Calendario",
  "Every game of the season, cups included":
      "Tutte le partite della stagione, coppe comprese",
  "Could not load the schedule.": "Impossibile caricare il calendario.",
  "OK: stats, watch or game menu · Hold OK: game menu · CH+/CH-: month":
      "OK: statistiche, guarda o menu partita · Tieni premuto OK: menu partita · CH+/CH-: mese",
  "No game this day.": "Nessuna partita in questo giorno.",
  "Next game": "Prossima partita",
  "Newest": "Novità",
  'What happens when a catch-up programme ends':
      "Cosa succede quando finisce un programma in replay",
  'Keep playing after the programme': "Continua dopo il programma",
  "Off: catch-up pauses when the programme you picked ends, so the next one doesn't start on its own; press Play to carry on. On: it keeps going like the channel did.":
      "Disattivato: il replay va in pausa alla fine del programma scelto, così il successivo non parte da solo; premi Play per continuare. Attivato: prosegue come ha fatto il canale.",
  "Channel schedule": "Palinsesto del canale",
  "▲ ▼ programmes  ·  OK to watch  ·  Back to close":
      "▲ ▼ programmi  ·  OK per guardare  ·  Indietro per chiudere",
  "On now  ·  OK to watch live": "In onda  ·  OK per guardare in diretta",
  "Catch-up  ·  OK to watch from the start":
      "Catch-up  ·  OK per guardare dall'inizio",
  "Upcoming": "In arrivo",
  "Show group counts": "Mostra il numero per gruppo",
  "How many channels, movies or shows each group holds, beside its name.":
      "Quanti canali, film o serie contiene ogni gruppo, accanto al nome.",
  "{m} min back": "{m} min indietro",

  // Upcoming TV programmes
  "Starts in 5 minutes": "Inizia tra 5 minuti",
  "5 minutes before and at programme time (while VesperTV is open)":
      "5 minuti prima e all’inizio del programma (con VesperTV aperto)",
  "Overlaps {title}. Your playlist has no free recording connection.":
      "Si sovrappone a {title}. La playlist non ha connessioni libere per registrare.",
  "Records the programme start to end. Manage it in Recordings.":
      "Registra il programma dall’inizio alla fine. Gestiscilo in Registrazioni.",
  "Could not schedule recording. Check recording storage and try again.":
      "Impossibile programmare la registrazione. Controlla lo spazio di archiviazione e riprova.",
  "▲ ▼ programmes  ·  OK for options  ·  Back to close":
      "▲ ▼ programmi  ·  OK per le opzioni  ·  Indietro per chiudere",
  "Upcoming  ·  OK to remind or record":
      "In programma  ·  OK per promemoria o registrazione",
  "Recording scheduled. Android may delay the start without exact alarm access.":
      "Registrazione programmata. Android può ritardare l’inizio senza accesso alle sveglie esatte.",

  // Plex media-server connector.
  "Connect Jellyfin / Emby / Plex": "Collega Jellyfin / Emby / Plex",
  "Connect Plex": "Collega Plex",
  "Sign in on your phone and choose a Plex server":
      "Accedi dal telefono e scegli un server Plex",
  "Sign in with Plex on your phone, then choose a server. Your movie and TV libraries appear in the Media Hub. Files play directly, without transcoding.":
      "Accedi a Plex dal telefono, poi scegli un server. Le librerie di film e serie appaiono nel Media Hub. I file vengono riprodotti direttamente, senza transcodifica.",
  "Could not connect to Plex. Try again.":
      "Impossibile connettersi a Plex. Riprova.",
  "Plex sign-in expired. Try again.": "Accesso a Plex scaduto. Riprova.",
  "Plex access was denied. Sign in again.":
      "Accesso a Plex negato. Accedi di nuovo.",
  "Could not reach this Plex server. Check that it is online and accessible from this device.":
      "Impossibile raggiungere questo server Plex. Verifica che sia online e accessibile da questo dispositivo.",
  "Choose a Plex server": "Scegli un server Plex",
  "No Plex servers are available on this account.":
      "Nessun server Plex disponibile per questo account.",
  "Sign in again": "Accedi di nuovo",
  "Scan the QR code or visit {url} and enter this code:":
      "Scansiona il codice QR o visita {url} e inserisci questo codice:",

  // Title page row order.
  "Customize title page": "Personalizza la pagina del titolo",
  "Choose the order of rows below title details. Saved for this viewer.":
      "Scegli l’ordine delle righe sotto i dettagli del titolo. Salvato per questo profilo.",

  // My Teams preferred channel.
  "Set preferred channel": "Scegli canale preferito",
  "Automatic channel": "Canale automatico",
  "Preferred channel for {team}": "Canale preferito per {team}",
  "Saved channel is unavailable": "Il canale salvato non è disponibile",
  "Hold OK on a team for schedule, preferred channel or unfollow · on a game to pick the channel":
      "Tieni premuto OK su una squadra: calendario, canale preferito o smetti di seguire · su una partita: scegli canale",

  // Sports channel country preferences.
  "Channel preferences and settings for {tab}.":
      "Preferenze dei canali e impostazioni di {tab}.",
  "Preferred channel countries": "Paesi preferiti per i canali",
  "Prefer local channels while keeping other matches available":
      "Dai priorità ai canali locali mantenendo disponibili le altre corrispondenze",
  "Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.":
      "Dai priorità a questi paesi tra i canali corrispondenti alla partita. Gli altri paesi restano disponibili. I canali scelti per partite e squadre mantengono la precedenza.",
  "Selected countries have equal priority. Match evidence comes before country, then video quality within each group. Saved for this viewer.":
      "I paesi selezionati hanno la stessa priorità. Le prove della corrispondenza vengono prima del paese, poi la qualità video in ogni gruppo. Salvato per questo profilo.",
  "No country preference": "Nessuna preferenza di paese",
  "Keep the current automatic ranking": "Mantieni l’ordine automatico attuale",
  "Canada": "Canada",
  "United States": "Stati Uniti",
  "United Kingdom": "Regno Unito",
  "Portugal": "Portogallo",
  "Greece": "Grecia",
  "Ireland": "Irlanda",
  "Netherlands": "Paesi Bassi",
  "Belgium": "Belgio",
  "Switzerland": "Svizzera",
  "Austria": "Austria",
  "Denmark": "Danimarca",
  "Sweden": "Svezia",
  "Norway": "Norvegia",
  "Finland": "Finlandia",
  "Poland": "Polonia",
  "Czechia": "Cechia",
  "Slovakia": "Slovacchia",
  "Hungary": "Ungheria",
  "Romania": "Romania",
  "Bulgaria": "Bulgaria",
  "Croatia": "Croazia",
  "Serbia": "Serbia",
  "Slovenia": "Slovenia",
  "Bosnia and Herzegovina": "Bosnia ed Erzegovina",
  "Albania": "Albania",
  "Türkiye": "Turchia",
  "Ukraine": "Ucraina",
  "Australia": "Australia",
  "New Zealand": "Nuova Zelanda",
  "Brazil": "Brasile",
  "Mexico": "Messico",
  "Argentina": "Argentina",
  "Cyprus": "Cipro",
  "Estonia": "Estonia",
  "Latvia": "Lettonia",
  "Lithuania": "Lituania",
  "Luxembourg": "Lussemburgo",
  "Malta": "Malta",
  "Iceland": "Islanda",
  // Sports preferred playlist.
  "Preferred playlist": "Playlist preferita",
  "Try matching channels from this playlist first":
      "Cerca prima i canali corrispondenti in questa playlist",
  "Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.":
      "Tra corrispondenze comparabili, dai priorità a questa playlist, poi ai paesi preferiti e infine alla qualità video. Le tue scelte di canale per partite e squadre restano prioritarie. Le altre playlist restano disponibili.",
  "Your preferred playlist is unavailable or disabled. Other matching playlists will be used.":
      "La playlist preferita non è disponibile o è disattivata. Verranno usate altre playlist con corrispondenze.",
  "No playlist preference": "Nessuna preferenza di playlist",
  "Disabled": "Disattivata",
  "No playlists yet": "Nessuna playlist ancora",
  "Selected countries have equal priority. Match evidence comes first, then preferred playlist, country and video quality. Saved for this viewer.":
      "I paesi selezionati hanno la stessa priorità. Prima conta la corrispondenza della partita, poi la playlist preferita, il paese e la qualità video. Salvato per questo profilo.",
  "Rank countries equally": "Dai la stessa priorità a tutti i paesi",
  // Hide empty sports leagues.
  "Hide leagues with no games": "Nascondi i campionati senza partite",
  "Show only leagues with games on the selected day":
      "Mostra solo i campionati con partite nel giorno selezionato",
  "Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.":
      "Segue il giorno selezionato in Sports Trak. I campionati restano visibili mentre i calendari vengono caricati o non sono disponibili. I campionati salvati e il loro ordine restano in Modifica campionati. Salvato per questo profilo.",
  // Updater storage and download checks.
  "Free about {mb} MB and try again.": "Libera circa {mb} MB e riprova.",
  "Could not check free storage. Restart VesperTV and try again.":
      "Impossibile verificare lo spazio libero. Riavvia VesperTV e riprova.",
  "Could not check the update size. Check for updates and try again.":
      "Impossibile verificare la dimensione dell’aggiornamento. Cerca gli aggiornamenti e riprova.",
  "Download failed. Please try again.": "Download non riuscito. Riprova.",
  // IPTV cast portraits.
  "Metadata provided by TMDB.": "Metadati forniti da TMDB.",
  "No matching title found in your playlists.":
      "Nessun titolo corrispondente trovato nelle tue playlist.",
  "Skip intro": "Salta l'intro",
  "Skip recap": "Salta il riassunto",
  "Skip credits": "Salta i titoli di coda",
  "Skip intro and credits button":
      "Pulsante per saltare intro e titoli di coda",
  "Skip intros and credits on TV show episodes":
      "Salta intro e titoli di coda negli episodi",
  "On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show's IMDb id, season and episode number, nothing else.":
      "Negli episodi delle serie, un pulsante salta l'intro, il riassunto e i titoli di coda (o avvia l'episodio successivo). Premi OK mentre è visibile. I tempi vengono da IntroDB (introdb.app), un database comunitario gratuito: riceve solo l'id IMDb della serie, la stagione e il numero dell'episodio.",
  "Betting odds": "Quote scommesse",
  "Show betting odds": "Mostra le quote",
  "The line and over/under on game cards, more in the game stats":
      "La linea e il totale (over/under) sulle schede delle partite, di più nelle statistiche",
  "Show the line and over/under on games":
      "Mostra la linea e il totale delle partite",
  "Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.":
      "Le quote arrivano con i punteggi (un solo bookmaker, soprattutto leghe nordamericane) e compaiono prima e durante una partita. Solo visualizzazione: {app} non accetta scommesse e non rimanda a nessun bookmaker. Salvato per questo profilo.",
  "Moneyline": "Vincente",
  "Spread": "Handicap",
  "Over": "Over",
  "Under": "Under",
  "Draw": "Pareggio",
  "Favourite": "Favorito",
  "Total": "Totale",
  "Betting odds · {book}": "Quote · {book}",
  "Playlist editor": "Editor playlist",
  "Rename, hide copies, fallbacks and stream test, from your phone or PC":
      "Rinomina, nascondi copie, canali di riserva e test degli stream, dal telefono o dal PC",
  "Rename, change logos, hide copies and dead streams, set fallback channels and clean up the guide, from your phone or PC. Your provider's playlist is never changed: edits are kept on this device and run again on every content update.":
      "Rinomina canali, cambia i loghi, nascondi copie e stream morti, scegli canali di riserva e pulisci la guida, dal telefono o dal PC. La playlist del tuo provider non viene mai modificata: le modifiche restano su questo dispositivo e si riapplicano a ogni aggiornamento.",
  "Could not open the editor: {e}": "Impossibile aprire l'editor: {e}",
  "Phone: scan the code.": "Telefono: scansiona il codice.",
  "PC: open this address in a browser":
      "PC: apri questo indirizzo in un browser",
  "and enter the code": "e inserisci il codice",
  "Same Wi-Fi or network as this device. The editor closes when you leave this screen.":
      "Stessa Wi-Fi o rete di questo dispositivo. L'editor si chiude quando esci da questa schermata.",
  "Open in browser": "Apri nel browser",
  "Saved from your phone or PC: {name}":
      "Salvato dal telefono o dal PC: {name}",
  "Stream test {done}/{total}: {name}": "Test stream {done}/{total}: {name}",
  "Stream test: {done}/{total} tested.": "Test stream: {done}/{total} testati.",
  "Switch to another copy when a channel fails":
      "Passa a un'altra copia quando un canale non funziona",
  "If a channel doesn't start or keeps dropping, play its next copy (FHD, then HD…) or your fallback channels, without an error screen.":
      "Se un canale non parte o si interrompe, viene riprodotta la copia successiva (FHD, poi HD…) o i tuoi canali di riserva, senza schermata di errore.",
  "Hide lower-quality copies": "Nascondi le copie di qualità inferiore",
  "Only the best copy of each channel is listed; the others stay as automatic fallbacks.":
      "Viene mostrata solo la copia migliore di ogni canale; le altre restano come riserva automatica.",
  "Hide separator rows": "Nascondi le righe separatrici",
  "Rows like ##### SPORTS #####": "Righe come ##### SPORTS #####",
  "{n} channels hidden by the editor": "{n} canali nascosti dall'editor",
  "Rename channel": "Rinomina canale",
  "Channel name": "Nome del canale",
  "Rename…": "Rinomina…",
  "Use the provider's name": "Usa il nome del provider",
  "Trying another copy: {name}": "Provo un'altra copia: {name}",
  "Previous month": "Mese precedente",
  "Next month": "Mese successivo",
  "Pause": "Pausa",
  "No guide information": "Nessuna informazione di guida",
  "Playing {name}": "In riproduzione: {name}",
  "Up": "Su",
  "Down": "Giù",
  "Recently added": "Aggiunti di recente",
  "Recently added channels": "Canali aggiunti di recente",
  "Adds a TV tab group with the channels your playlists added in the last 14 days.":
      "Aggiunge un gruppo nella scheda TV con i canali aggiunti dalle tue playlist negli ultimi 14 giorni.",
  "No channels added in the last 14 days.":
      "Nessun canale aggiunto negli ultimi 14 giorni.",
  "Live buffer": "Buffer della diretta",
  "Buffer": "Buffer",
  "Gradual": "Progressivo",
  "Hide short dropouts on live channels":
      "Nasconde le brevi interruzioni sui canali live",
  "Small (1.5 seconds)": "Piccolo (1,5 secondi)",
  "Gradual (starts fast, builds up)": "Graduale (parte subito, si accumula)",
  "building at 96 % speed": "accumulo al 96 % della velocità",
  "4 seconds": "4 secondi",
  "8 seconds": "8 secondi",
  "12 seconds": "12 secondi",
  "{size}. Live channels store this much before playing, so short dropouts from the server don't show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.":
      "{size}. I canali live accumulano questa riserva prima di partire, così le brevi interruzioni del server non si vedono. Più grande nasconde interruzioni più lunghe, ma i canali partono dopo e restano indietro di quel tempo rispetto alla diretta. Vale dal prossimo canale.",
  "Seasons": "Stagioni",
  "Playlist editor (Test flight)": "Editor playlist (Test flight)",
  "Add screen": "Aggiungi schermo",
  "Enlarge screen": "Ingrandisci schermo",
  "Equal screens": "Schermi uguali",
  "Exit full screen": "Esci da schermo intero",
  "Remove screen": "Rimuovi schermo",
  "= audio follows the selected screen · OK for options · hold OK to enlarge":
      "= l'audio segue lo schermo scelto · OK per le opzioni · tieni premuto OK per ingrandire",
  "Search and add": "Cerca e aggiungi",
  "Hide league names": "Nascondi i nomi dei campionati",
  "Show league names": "Mostra i nomi dei campionati",
  "Check up to 4 live games, then choose Open Multiview":
      "Seleziona fino a 4 partite in diretta, poi scegli Apri Multiview",
  "Only live games can be added":
      "Si possono aggiungere solo partite in diretta",
  "Multiview shows up to 4 screens": "Multiview mostra fino a 4 schermi",
  "Check at least one live game": "Seleziona almeno una partita in diretta",
  "Open Multiview ({n})": "Apri Multiview ({n})",
  "Play in Multiview": "Guarda in Multiview",
  "Check other live games to watch together":
      "Seleziona altre partite in diretta da guardare insieme",
  "{n} sources": "{n} fonti",
  "Not listed yet": "Non ancora in elenco",
  "The newest episode may not be in the catalog yet. Press Play to ask your sources.":
      "L'episodio più recente potrebbe non essere ancora nel catalogo. Premi Riproduci per chiedere alle tue fonti.",
  "The channel stopped. Still trying to reconnect...":
      "Il canale si è fermato. Riprovo a riconnettermi…",
  "Software video": "Video software",
  "Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.":
      "Attiva se canali o film restano neri mentre l'audio o lo stream va. Mostra il video senza passare dalla scheda grafica. Usa più CPU in 4K. Vale dal prossimo video.",
  "For PCs where video stays black": "Per i PC dove il video resta nero",

  // Cloud sync settings.
  "Sync": "Sincronizzazione",
  "Keep your setup and watch progress together across devices":
      "Mantieni configurazione e avanzamento tra i dispositivi",
  "Keep your setup and watch progress together across devices. No account needed.":
      "Mantieni configurazione e avanzamento tra i dispositivi. Nessun account necessario.",
  "Restart now": "Riavvia ora",
  "Your playlists and sources from your other devices are ready. Restart VesperTV to load them.":
      "Le playlist e le fonti dei tuoi altri dispositivi sono pronte. Riavvia VesperTV per caricarle.",
  "Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.":
      "Alcune modifiche appaiono dopo il riavvio di VesperTV. Le foto del profilo restano su ogni dispositivo. Le playlist importate da un file (chiavetta USB, scheda SD o cartella) non si sincronizzano: importa il file su ogni dispositivo. Le playlist aggiunte con un link o un account Xtream si sincronizzano normalmente.",
  "The sync code was reset on another device. Link this device again.":
      "Il codice di sincronizzazione è stato reimpostato su un altro dispositivo. Collega di nuovo questo dispositivo.",
  "Not synced yet": "Non ancora sincronizzato",
  "Last sync: {time}": "Ultima sincronizzazione: {time}",
  "Sync now": "Sincronizza ora",
  "Link a device": "Collega un dispositivo",
  "Show recovery code": "Mostra codice di recupero",
  "Reset sync code": "Reimposta codice di sincronizzazione",

  "Stop syncing on this device":
      "Interrompi la sincronizzazione su questo dispositivo",
  "Your data stays on this device. Other devices keep syncing.":
      "I tuoi dati restano su questo dispositivo. Gli altri dispositivi continuano a sincronizzarsi.",
  "Set up sync": "Configura sincronizzazione",
  "I have a code": "Ho un codice",
  "Recovery code": "Codice di recupero",
  "Save this code. It's the only way back in if you lose all your devices. We can't recover it.":
      "Conserva questo codice. È l’unico modo per recuperare l’accesso se perdi tutti i dispositivi. Non possiamo recuperarlo.",
  "On the other device, open Settings > Backup & devices > Sync > I have a code.":
      "Sull’altro dispositivo, apri Impostazioni > Backup e dispositivi > Sincronizzazione > Ho un codice.",
  "Expires in {time}": "Scade tra {time}",
  "I saved my recovery code": "Ho salvato il mio codice di recupero",
  "Enter your 26-character recovery code":
      "Inserisci il codice di recupero di 26 caratteri",
  "Enter the 16-digit link code shown on the other device":
      "Inserisci il codice di collegamento di 16 cifre mostrato sull’altro dispositivo",
  "Use a link code": "Usa un codice di collegamento",
  "Use a recovery code": "Usa un codice di recupero",
  "Link code": "Codice di collegamento",
  "Join sync": "Unisciti alla sincronizzazione",

  // Sync device limit and reset.
  "This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.":
      "Questa sincronizzazione ha già {max} dispositivi. Interrompi la sincronizzazione su uno di essi e riprova. Un dispositivo inutilizzato per 30 giorni libera automaticamente il suo posto.",
  "Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.":
      "La reimpostazione del codice di sincronizzazione elimina tutti i tuoi dati crittografati dal server. Tutti gli altri dispositivi smettono di sincronizzarsi e devono essere collegati di nuovo con un nuovo codice. Conserva il nuovo codice di recupero.",
  "This code works for one device, once. Create a new code to link another device.":
      "Questo codice funziona una sola volta, per un solo dispositivo. Crea un nuovo codice per collegare un altro dispositivo.",
  "Sync a phone? Scan the QR code":
      "Sincronizzare un telefono? Scansiona il codice QR",
  "This device already syncs. To link it with the scanned code, stop syncing here first.":
      "Questo dispositivo è già sincronizzato. Per collegarlo con il codice scansionato, interrompi prima la sincronizzazione qui.",
  "Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.":
      "Unirsi alla sincronizzazione del dispositivo che ha mostrato questo codice? Da allora entrambi avranno le stesse playlist, preferiti e impostazioni.",
  "Guide transparency": "Trasparenza della guida",
  "{percent}%": "{percent}%",
  "0% is solid; 100% is clear.": "0% è opaco; 100% è trasparente.",

  // Collapsible league bank sports.
  "Football 🏈": "Football americano 🏈",
  "Football ⚽": "Calcio ⚽",
  "Hockey 🏒": "Hockey 🏒",
  "Basketball 🏀": "Basket 🏀",
  "Baseball ⚾": "Baseball ⚾",
  "Golf ⛳": "Golf ⛳",
  "Fighting 🥊": "Combattimento 🥊",
  "Motorsport 🏎️": "Sport motoristici 🏎️",
  "Tennis 🎾": "Tennis 🎾",
  "Rugby 🏉": "Rugby 🏉",
  "Cricket 🏏": "Cricket 🏏",
  "Darts 🎯": "Freccette 🎯",
  "Volleyball 🏐": "Pallavolo 🏐",
  "Australian football 🏉": "Football australiano 🏉",
  "Hide Live TV": "Nascondi TV in diretta",
  "Removes the Live TV tab.": "Rimuove la scheda TV in diretta.",
  "Hide Sports Trak": "Nascondi Sports Trak",
  "Removes Sports Trak from navigation and turns off Sports Mode.":
      "Rimuove Sports Trak dalla navigazione e disattiva la modalità Sport.",
  "Choose which tabs to show.": "Scegli quali schede mostrare.",

  // Native outside-app overlay capability test.
  "Alerts over other apps (beta)": "Avvisi sopra le altre app (beta)",
  "Checking overlay access…":
      "Verifica dell’autorizzazione di sovrapposizione…",
  "Overlay access granted": "Sovrapposizione autorizzata",
  "Open settings to allow overlays":
      "Apri le impostazioni per consentire la sovrapposizione",
  "Overlay access not available": "Sovrapposizione non disponibile",
  "Open overlay settings": "Apri impostazioni di sovrapposizione",
  "Allow VesperTV to display over other apps, then return here.":
      "Consenti a VesperTV di comparire sopra le altre app, poi torna qui.",
  "Test popup over other apps": "Prova popup sopra le altre app",
  "Overlay test running. Switch to another app.":
      "Test in corso. Passa a un’altra app.",
  "Waits 10 seconds, shows a test card for 6 seconds, then stops.":
      "Attende 10 secondi, mostra una scheda di prova per 6 secondi, poi si arresta.",
  "Test popup in 10 seconds. Switch to another app.":
      "Popup di prova tra 10 secondi. Passa a un’altra app.",
  "The overlay test could not start. Check overlay access and try again.":
      "Impossibile avviare il test. Controlla l’autorizzazione di sovrapposizione e riprova.",
  "Test finished. Check whether the popup appeared in the other app.":
      "Test terminato. Controlla se il popup è apparso nell’altra app.",
  "Overlay test cancelled.": "Test di sovrapposizione annullato.",
  "The overlay test could not run on this device.":
      "Impossibile eseguire il test di sovrapposizione su questo dispositivo.",
  "VesperTV overlay test": "Test di sovrapposizione VesperTV",
  "This test closes after 6 seconds.": "Questo test si chiude dopo 6 secondi.",
  "Overlay tests": "Test di sovrapposizione",
  "No delay": "Nessun ritardo",
  "{value} · sound later": "{value} · audio più tardi",
  "{value} · sound earlier": "{value} · audio prima",
  "Audio sync": "Sincronia audio",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. OK when it matches.":
      "L’audio è in anticipo sull’immagine? Premi Destra. In ritardo? Premi Sinistra. OK quando coincide.",
  "Reset": "Ripristina",
  "Audio delay": "Ritardo audio",
  "For sound that is ahead of or behind the picture. Also in the player: Audio sync.":
      "Per un audio in anticipo o in ritardo rispetto all’immagine. Anche nel lettore: Sincronia audio.",

  // Android phone sports notifications.
  "Phone notifications": "Notifiche del telefono",
  "Game reminders": "Promemoria partite",
  "Goal alerts": "Avvisi gol",
  "Following games": "Partite seguite",
  "Following goals: {game}": "Gol seguiti: {game}",
  "Starting now": "Inizia ora",
  "Stop": "Interrompi",
  "Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.":
      "Ricevi su questo telefono promemoria delle partite e avvisi dei gol seguiti, anche quando l’app è chiusa. Salvato per questo profilo.",
  "Game reminders and goal alerts while the app is closed":
      "Promemoria partite e avvisi gol quando l’app è chiusa",
  "{home} vs {away}": "{home} contro {away}",
  "Channels list": "Elenco canali",
  "Stream info": "Info stream",
  "TV add-on": "Add-on TV",
  "TV add-on lists a source of live channels under Media Hub > Live TV (on by itself for TV-type add-ons).":
      "Add-on TV mostra una fonte di canali in diretta in Media Hub > TV in diretta (attivo da solo per gli add-on di tipo TV).",
  "No live channels. In Media Hub sources, turn on TV add-on for a source of live channels.":
      "Nessun canale in diretta. Nelle fonti Media Hub, attiva Add-on TV per una fonte di canali in diretta.",
  "◀ Catch-up": "◀ Replay",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. Hold to go faster. OK when it matches.":
      "L’audio è in anticipo sull’immagine? Premi Destra. In ritardo? Premi Sinistra. Tieni premuto per andare più veloce. OK quando coincide.",
  // Subtitle sync (player, per title).
  "Subtitle sync": "Sincronia sottotitoli",
  "{value} · subtitles later": "{value} · sottotitoli più tardi",
  "{value} · subtitles earlier": "{value} · sottotitoli prima",
  "Subtitles too early? Press Right. Too late? Press Left. Hold to go faster. OK when they match.":
      "Sottotitoli in anticipo? Premi Destra. In ritardo? Premi Sinistra. Tieni premuto per andare più veloce. OK quando coincidono.",
  "Saved for this channel.": "Salvato per questo canale.",
  "Saved for this title.": "Salvato per questo titolo.",
  "Saved for every episode of this show.":
      "Salvato per tutti gli episodi di questa serie.",
  "This removes it for every profile on this device. To hide it for this profile only, turn off Enabled instead.":
      "La rimuove per tutti i profili di questo dispositivo. Per nasconderla solo in questo profilo, disattiva Attiva.",
  "Enabled and Show under Other are your own for each profile; sources are shared on this device.":
      "Attiva e Mostra in Altro sono di ogni profilo; le fonti sono condivise su questo dispositivo.",
  "Downloading playlist... {mb} MB": "Download della lista… {mb} MB",
  "The server stopped sending the playlist after {mb} MB. Try again later.":
      "Il server ha smesso di inviare la lista dopo {mb} MB. Riprova più tardi.",
  "The server did not answer within {s} seconds.":
      "Il server non ha risposto entro {s} secondi.",
  "The server closed the connection without answering.":
      "Il server ha chiuso la connessione senza rispondere.",
  "This is a VesperTV backup.": "Questo è un backup di VesperTV.",
  "Only add its Media Hub sources": "Aggiungi solo le sue fonti Media Hub",
  "Add M3U playlists, Media Hub sources or a backup from USB or external storage":
      "Aggiungi liste M3U, fonti Media Hub o un backup da USB o memoria esterna",
  "This device has no file picker. Copy the backup onto a USB drive and open it in Import from storage.":
      "Questo dispositivo non ha un selettore di file. Copia il backup su una chiavetta USB e aprilo in Importa da memoria esterna.",
  "Preparing {name} for faster starts. This happens once... {p}%":
      "Preparazione di {name} per avvii più rapidi. Solo questa volta... {p}%",
  "Goal disallowed after review": "Gol annullato dopo la revisione",
  "Score overturned after review": "Punteggio annullato dopo la revisione",
  // Vesper AI
  "I did not hear anything.": "Non ho sentito nulla.",
  "Listening stopped because another screen opened. Press Talk to try again, or type instead.":
      "L'ascolto si è interrotto perché si è aperta un'altra schermata. Premi Parla per riprovare, oppure scrivi.",
  "I did not understand \"{text}\". Try \"play TSN 1\", \"what's on\" or \"open the movies\". Add your own AI in Settings > Vesper AI for anything else.":
      "Non ho capito «{text}». Prova «metti TSN 1», «cos'è questo» o «apri i film». Aggiungi la tua IA in Impostazioni > Vesper AI per tutto il resto.",
  "Opened {title}": "{title} aperto",
  "Playing {title}": "In riproduzione: {title}",
  "Playing {game} on {title}": "{game} su {title}",
  "Playing": "In riproduzione",
  "Stopped": "Fermato",
  "Nothing is playing.": "Non è in riproduzione nulla.",
  "now: {title}": "ora: {title}",
  "next: {title} at {time}": "dopo: {title} alle {time}",
  "No guide for {title}.": "Nessuna guida per {title}.",
  "That is not in the guide.": "Non è nella guida.",
  "No favourites yet.": "Ancora nessun preferito.",
  "Added {title} to Favourites": "{title} aggiunto ai preferiti",
  "Removed {title} from Favourites": "{title} rimosso dai preferiti",
  "Nothing watched yet.": "Non hai ancora guardato nulla.",
  "No games today.": "Nessuna partita oggi.",
  "today": "oggi",
  "tomorrow": "domani",
  "yesterday": "ieri",
  "I could not find \"{title}\" in your playlists.":
      "Non ho trovato «{title}» nelle tue playlist.",
  "I could not find \"{title}\" in Media Hub.":
      "Non ho trovato «{title}» in Media Hub.",
  "No channel shows a {title} game today.":
      "Nessun canale trasmette una partita di {title} oggi.",
  "I could not find the channel \"{title}\".":
      "Non ho trovato il canale «{title}».",
  "That section is hidden.": "Quella sezione è nascosta.",
  "This channel cannot be rewound.": "Questo canale non si può riavvolgere.",
  "Not available on Windows yet.": "Non ancora disponibile su Windows.",
  "No next episode.": "Nessun episodio successivo.",
  "No previous episode.": "Nessun episodio precedente.",
  "No subtitles in this file.": "Nessun sottotitolo in questo file.",
  "This stream has no audio tracks to choose from.":
      "Questo flusso non ha tracce audio da scegliere.",
  "That language is not in this stream.":
      "Quella lingua non è in questo flusso.",
  "This channel has no closed captions.":
      "Questo canale non ha sottotitoli per non udenti.",
  "No subtitles in that language.": "Nessun sottotitolo in quella lingua.",
  "That did not work.": "Non ha funzionato.",
  "Talk from my phone": "Parla dal mio telefono",
  "Scan with your phone. Works on any network, and the page has its own microphone button.":
      "Scansiona con il telefono. Funziona su qualsiasi rete e la pagina ha il suo pulsante microfono.",
  "Scan with your phone on the same Wi-Fi as this TV, then type or tap the microphone on your phone's keyboard.":
      "Scansiona con il telefono sulla stessa Wi-Fi di questa TV, poi scrivi o tocca il microfono della tastiera.",
  "This TV is not on a Wi-Fi or wired network.":
      "Questa TV non è su una rete Wi-Fi o cablata.",
  "Same Wi-Fi instead": "Meglio la stessa Wi-Fi",
  "Phone not on this Wi-Fi?": "Telefono non su questa Wi-Fi?",
  "AI app": "App di IA",
  "VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.":
      "VesperTV non può usare il microfono. Consentilo in Impostazioni Android > App > VesperTV, oppure scrivi.",
  "Voice needs the internet.": "La voce richiede Internet.",
  "The microphone is busy. Try again.": "Il microfono è occupato. Riprova.",
  "Voice is not available on this device. Type, or talk from your phone.":
      "La voce non è disponibile su questo dispositivo. Scrivi o parla dal telefono.",
  "Press Talk and say what you want to watch.":
      "Premi Parla e di' cosa vuoi guardare.",
  "Type what you want, or talk from your phone.":
      "Scrivi cosa vuoi o parla dal telefono.",
  "Listening...": "Ascolto...",
  "Thinking...": "Sto pensando...",
  "Built-in commands": "Comandi integrati",
  "Or type here": "Oppure scrivi qui",
  "Talk": "Parla",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\".":
      "Prova: «metti TSN 1», «cos'è questo», «pausa», «indietro 30 secondi», «apri i film», «metti la partita della Juventus».",
  "Learned: {key}": "Imparato: {key}",
  "Vesper uses its built-in commands only.":
      "Vesper usa solo i comandi integrati.",
  "Saved. Add the model name (and the key for OpenAI).":
      "Salvato. Aggiungi il nome del modello (e la chiave per OpenAI).",
  "Saved. Add your key to use it.":
      "Salvato. Aggiungi la tua chiave per usarlo.",
  "Saved — it answered: {text}": "Salvato — ha risposto: {text}",
  "Your AI key": "La tua chiave IA",
  "Tell VesperTV what you want: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"put on the Habs game\". Everyday commands work without any AI. Add your own AI below for anything else (\"make me a movie night list\", \"hide every Turkish group\"), or link the AI app you already use.":
      "Di' a VesperTV cosa vuoi: «metti TSN 1», «cos'è questo», «pausa», «indietro 30 secondi», «metti la partita della Juventus». I comandi di tutti i giorni funzionano senza IA. Aggiungi qui sotto la tua IA per tutto il resto («fammi una lista di film per venerdì», «nascondi tutti i gruppi turchi»), oppure collega l'app di IA che usi già.",
  "Talk to Vesper now": "Parla con Vesper",
  "Opens the Vesper panel": "Apre il pannello di Vesper",
  "Voice": "Voce",
  "Remote voice button opens Vesper":
      "Il tasto vocale del telecomando apre Vesper",
  "The microphone / search button of your remote, while VesperTV is open. Off: it opens the device's own assistant.":
      "Il tasto microfono / ricerca del telecomando, con VesperTV aperto. Disattivato: apre l'assistente del dispositivo.",
  "Press your remote's button now...": "Premi ora il tasto del telecomando...",
  "Teach it your remote's button": "Insegnagli il tasto del telecomando",
  "For a remote whose button is not found by itself":
      "Per un telecomando il cui tasto non viene riconosciuto da solo",
  "Forget the learned button": "Dimentica il tasto imparato",
  "If nothing happens, your TV keeps that button for its own assistant (Fire TV always does). Use Talk to Vesper, the mic in Search, or your phone.":
      "Se non succede nulla, la TV tiene quel tasto per il suo assistente (Fire TV lo fa sempre). Usa Parla con Vesper, il microfono in Cerca o il telefono.",
  "Read replies aloud": "Leggi le risposte ad alta voce",
  "A QR code for your phone: type or speak there":
      "Un codice QR per il telefono: scrivi o parla lì",
  "Make Vesper the TV's assistant (advanced)":
      "Rendi Vesper l'assistente della TV (avanzato)",
  "On some Android TV boxes the remote's assistant button can open Vesper even outside VesperTV. From a computer with ADB connected to the box, run:":
      "Su alcuni box Android TV il tasto assistente del telecomando può aprire Vesper anche fuori da VesperTV. Da un computer con ADB collegato al box, esegui:",
  "To undo it, pick your assistant again in the TV's settings (Apps > Default apps > Assistant), or run: adb shell settings delete secure assistant. Google TV and Fire TV may ignore it.":
      "Per annullare, scegli di nuovo l'assistente nelle impostazioni della TV (App > App predefinite > Assistente) o esegui: adb shell settings delete secure assistant. Google TV e Fire TV potrebbero ignorarlo.",
  "Your AI": "La tua IA",
  "Bring your own AI key: VesperTV sends what you say and what it finds in your playlists straight to that AI, never through us. You pay the AI service for what you use.":
      "Usa la tua chiave IA: VesperTV invia ciò che dici e ciò che trova nelle tue playlist direttamente a quell'IA, mai tramite noi. Paghi il servizio IA per quello che usi.",
  "OpenAI-compatible": "Compatibile OpenAI",
  "Key from console.anthropic.com. Models: {list}.":
      "Chiave da console.anthropic.com. Modelli: {list}.",
  "Key from aistudio.google.com.": "Chiave da aistudio.google.com.",
  "OpenAI, or any service with the same API (OpenRouter, Groq, Mistral, a local Ollama or LM Studio): its address, model name and key.":
      "OpenAI o qualsiasi servizio con la stessa API (OpenRouter, Groq, Mistral, un Ollama o LM Studio locale): indirizzo, nome del modello e chiave.",
  "Model": "Modello",
  "Default: {model}": "Predefinito: {model}",
  "API key": "Chiave API",
  "Address": "Indirizzo",
  "Save and test": "Salva e prova",
  "Key from phone": "Chiave dal telefono",
  "AI apps": "App di IA",
  "Use VesperTV from the AI app you already have (Claude, ChatGPT or any app with MCP connectors), on your phone or computer, by voice or text, with your own subscription. Plays and changes are confirmed on the TV.":
      "Usa VesperTV dall'app di IA che hai già (Claude, ChatGPT o qualsiasi app con connettori MCP), su telefono o computer, a voce o per iscritto, con il tuo abbonamento. Riproduzioni e modifiche si confermano sulla TV.",
  "Let AI apps control VesperTV":
      "Lascia che le app di IA controllino VesperTV",
  "Requests pass through the VesperTV relay to this TV while the app is open. The relay keeps nothing.":
      "Le richieste passano dal relay di VesperTV a questa TV mentre l'app è aperta. Il relay non conserva nulla.",
  "Scan with your phone to copy this connector address, then add it in your AI app:":
      "Scansiona con il telefono per copiare questo indirizzo del connettore, poi aggiungilo nella tua app di IA:",
  "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (developer mode, no authentication).":
      "Claude: Impostazioni > Connettori > Aggiungi connettore personalizzato. ChatGPT: Impostazioni > Connettori > Crea (modalità sviluppatore, senza autenticazione).",
  "Connecting to the relay...": "Connessione al relay...",
  "Connected to the relay": "Connesso al relay",
  "Keep this address private: anyone with it can control VesperTV while it is open.":
      "Tieni privato questo indirizzo: chi lo ha può controllare VesperTV mentre è aperto.",
  "Ask on the TV first": "Chiedi prima sulla TV",
  "Playing, hiding, changing settings or clearing history from an AI app waits for OK on the TV.":
      "Riprodurre, nascondere, cambiare impostazioni o cancellare la cronologia da un'app di IA aspetta OK sulla TV.",
  "Reset the address": "Reimposta l'indirizzo",
  "The old address stops working; add the new one":
      "Il vecchio indirizzo smette di funzionare; aggiungi quello nuovo",
  "Recent requests": "Richieste recenti",
  "Talk to VesperTV with your remote's microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.":
      "Parla con VesperTV con il microfono del telecomando, il telefono o scrivendo. Usa la tua IA per fare di più, o collega l'app di IA che usi già.",
  "Voice, your own AI, AI apps": "Voce, la tua IA, app di IA",
  "An AI app wants to play {title}.": "Un'app di IA vuole riprodurre {title}.",
  "An AI app wants to open {title}.": "Un'app di IA vuole aprire {title}.",
  "An AI app wants to hide {count} groups ({words}).":
      "Un'app di IA vuole nascondere {count} gruppi ({words}).",
  "An AI app wants to delete your group {group}.":
      "Un'app di IA vuole eliminare il tuo gruppo {group}.",
  "An AI app wants to show {count} groups ({words}).":
      "Un'app di IA vuole mostrare {count} gruppi ({words}).",
  "An AI app wants {game} to play on {channel} in {tab}.":
      "Un'app di IA vuole che {game} vada su {channel} in {tab}.",
  "An AI app wants to set the channels of {count} games in {tab}.":
      "Un'app di IA vuole scegliere il canale di {count} partite in {tab}.",
  "An AI app wants to switch to the profile {name}.":
      "Un'app di IA vuole passare al profilo {name}.",
  "An AI app wants to create the kids profile {name}.":
      "Un'app di IA vuole creare il profilo bambini {name}.",
  "An AI app wants to create the profile {name}.":
      "Un'app di IA vuole creare il profilo {name}.",
  "An AI app wants to rename the profile {name} to {new}.":
      "Un'app di IA vuole rinominare il profilo {name} in {new}.",
  "Delete the profile {name}? Its favourites and history are deleted too.":
      "Eliminare il profilo {name}? Anche i suoi preferiti e la cronologia verranno eliminati.",
  "An AI app wants to let {name} see {count} groups ({words}).":
      "Un'app di IA vuole consentire a {name} di vedere {count} gruppi ({words}).",
  "An AI app wants to block {count} groups ({words}) for {name}.":
      "Un'app di IA vuole bloccare {count} gruppi ({words}) per {name}.",
  "An AI app wants to change the parental PIN.":
      "Un'app di IA vuole cambiare il PIN parentale.",
  "An AI app wants to edit your playlist: {what}.":
      "Un'app di IA vuole modificare la tua playlist: {what}.",
  "An AI app wants to undo its playlist change: {what}.":
      "Un'app di IA vuole annullare la sua modifica alla playlist: {what}.",
  "{n} channels hidden": "{n} canali nascosti",
  "{n} channels shown again": "{n} canali di nuovo visibili",
  "{n} channels renamed": "{n} canali rinominati",
  "fallback channels changed": "canali di riserva modificati",
  "rules changed": "regole modificate",
  "settings changed": "impostazioni modificate",
  "Nothing found.": "Nessun risultato.",
  "No channel in your playlists carries {game}.":
      "Nessun canale delle tue playlist trasmette {game}.",
  "Main guide": "Guida principale",
  "Extra guide {number}": "Guida aggiuntiva {number}",
  "Use EPG logo": "Usa logo EPG",
  "Use provider logo": "Usa logo del fornitore",
  "All guide sources": "Tutte le fonti della guida",
  "No EPG logo": "Nessun logo EPG",
  "Logo selected. Save changes to apply it.":
      "Logo selezionato. Salva le modifiche per applicarlo.",
  "Provider logo selected. Save changes to apply it.":
      "Logo del fornitore selezionato. Salva le modifiche per applicarlo.",
  "The viewer changed. Reopen the playlist editor.":
      "Il profilo è cambiato. Riapri l’editor della playlist.",
  "Logo URLs must be HTTP(S) links of at most 1000 characters.":
      "Gli URL dei loghi devono essere link HTTP(S) di massimo 1000 caratteri.",
  "Guide sources": "Fonti della guida",
  "Guide and logo": "Guida e logo",
  "Using the channel's default guide match.":
      "È in uso la corrispondenza predefinita della guida del canale.",
  "The TV is loading the guide. Search again when it finishes.":
      "La TV sta caricando la guida. Cerca di nuovo al termine.",
  "No matching guide channels. Try fewer words or Update EPG Now.":
      "Nessun canale corrispondente. Prova meno parole o Aggiorna EPG ora.",
  "Decoder": "Decodificatore",
  "Software": "Software",
  "Hardware ({api})": "Hardware ({api})",
  "Stream details from a button in the player bar":
      "Dettagli dello stream da un pulsante della barra del lettore",
  "Adds a Data pool button to the player bar (or press I) that opens a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.":
      "Aggiunge un pulsante Data pool alla barra del lettore (o premi I) che apre una scheda con i dettagli dello stream: risoluzione, fotogrammi al secondo, codec, bitrate, varianti di qualità, tracce audio, buffer, HDR e decodificatore.",
  "Arrows or a click swap · Esc to finish":
      "Frecce o un clic per scambiare · Esc per finire",
  "Recent": "Recenti",
  "Start over": "Dall'inizio",
  "Stretched": "Allungato",
  "Crop": "Ritaglia",
  "Fit height": "Adatta altezza",
  "Fit width": "Adatta larghezza",
  "Slight zoom": "Zoom leggero",
  "Cinema zoom": "Zoom cinema",
  "Fit": "Adatta",
  "Fill": "Riempi",
  // Vesper AI
  "Your watch list is empty.": "La tua lista è vuota.",
  "Added {title} to your watch list": "{title} aggiunto alla tua lista",
  "{title} is already on your watch list": "{title} è già nella tua lista",
  "Ask me anything about what's on: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".":
      "Chiedimi qualsiasi cosa su cosa c'è: «metti TSN 1», «cosa c'è stasera», «metti la partita della Juventus», «fammi una lista di film per venerdì», «nascondi tutti i gruppi turchi», «indietro 30 secondi».",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Add your own AI in Settings > Vesper AI for anything else.":
      "Prova: «metti TSN 1», «cos'è questo», «pausa», «indietro 30 secondi», «apri i film», «metti la partita della Juventus», «aggiungi alla mia lista». Aggiungi la tua IA in Impostazioni > Vesper AI per tutto il resto.",
  "Vesper shortcut": "Scorciatoia Vesper",
  "A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).":
      "Una riga ✨ Vesper 🎙️ nel menu TV, sotto Cerca (un microfono nell'intestazione sul telefono).",
  "Things to ask": "Cosa chiedere",
  "Without any AI (remote, typing or phone):":
      "Senza IA (telecomando, tastiera o telefono):",
  "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"":
      "«metti TSN 1» · «pausa» · «indietro 30 secondi» · «canale successivo» · «prossimo episodio» · «in diretta» · «cos'è questo» · «quando gioca la Juventus» · «apri i film» · «cerca Dune» · «metti la partita della Juventus» · «partite di oggi» · «aggiungi alla mia lista» · «i miei preferiti» · «aiuto»",
  "With your AI, or from Claude / ChatGPT:":
      "Con la tua IA, o da Claude / ChatGPT:",
  "\"make me a movie night list for Friday\" (it goes on your watch list on Home) · \"hide every Turkish group\" · \"what crime shows do I have?\" · \"is the Leafs game on, and on which channel?\" · \"play the newest episode of something like Severance\" · \"pause the TV\" · \"tell the TV dinner is ready\"":
      "«fammi una lista di film per venerdì» (va nella tua lista nella Home) · «nascondi tutti i gruppi turchi» · «che serie poliziesche ho?» · «c'è la partita della Juventus, e su che canale?» · «metti qualcosa come Severance» · «metti in pausa la TV» · «di' alla TV che la cena è pronta»",
  "Added to watch list": "Aggiunto a La mia lista",
  "Removed from watch list": "Rimosso da La mia lista",
  "This title's Media Hub source is not available.":
      "La fonte Media Hub di questo titolo non è disponibile.",
  "Nothing on your watch list yet. Open a movie or show and choose Watch list.":
      "Ancora niente in La mia lista. Apri un film o una serie e scegli La mia lista.",
  "Hold OK on a title to take it off the list.":
      "Tieni premuto OK su un titolo per toglierlo dalla lista.",
  "Continue Watching · Media Hub": "Continua a guardare · Media Hub",
  "Mark as done": "Segna come visto",
  "Mark as not done": "Segna come non visto",
  "Hold OK on a title to mark it done or take it off the list.":
      "Tieni premuto OK su un titolo per segnarlo come visto o toglierlo dalla lista.",
  "Watch list": "La mia lista",
  "Remove from watch list": "Rimuovi dalla lista",
  "turn on": "attivare",
  "turn off": "disattivare",
  "Hide scores": "Nascondi i punteggi",
  "Clear Media Hub history": "Cancella cronologia di Media Hub",
  "An AI app wants to change settings: {what}.":
      "Un'app di IA vuole cambiare impostazioni: {what}.",
  "An AI app wants to: {what}.": "Un'app di IA vuole: {what}.",
  "An AI app wants to clear your watch list.":
      "Un'app di IA vuole svuotare la tua lista.",
  "Game card size": "Dimensione delle schede partita",
  "Smaller cards for sitting closer to the TV":
      "Schede più piccole per guardare più vicino alla TV",
  "Medium": "Media",
  "The original size, for watching from across the room":
      "La dimensione originale, per guardare dall'altra parte della stanza",
  "Smaller cards, more games on screen":
      "Schede più piccole, più partite sullo schermo",
  "The most games on screen, for sitting close to the TV":
      "Il maggior numero di partite sullo schermo, per guardare vicino alla TV",
  "Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.":
      "Cambia le schede partita nelle righe di {tab}, Vedi tutto e In diretta. Grande è la dimensione originale. Salvato per questo spettatore.",
  "This TV is on a VPN, so this code goes through the internet.":
      "Questa TV è su una VPN, quindi questo codice passa da Internet.",
  "Page does not open? A VPN on this TV can block it: use \"Phone not on this Wi-Fi?\" below.":
      "La pagina non si apre? Una VPN su questa TV può bloccarla: usa «Telefono non su questa Wi-Fi?» qui sotto.",
  "Games layout": "Layout delle partite",
  "Game cards, or a TV guide-style list":
      "Schede partita, o un elenco stile guida TV",
  "Cards": "Schede",
  "Game cards in rows": "Schede partita in righe",
  "A TV guide-style list, one game per row":
      "Un elenco stile guida TV, una partita per riga",
  "Guide lists the day's games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.":
      "Guida elenca le partite del giorno sotto il confronto, una per riga, con la lega, il punteggio o l'orario e il canale. Scorrendo le leghe a sinistra si vedono le loro partite. OK guarda, OK di nuovo va a schermo intero, tieni premuto OK apre il menu della partita. Schede resta l'impostazione predefinita. Salvato per questo spettatore.",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: game menu":
      "OK: guarda  ·  OK di nuovo: schermo intero  ·  Tieni premuto OK: menu partita",
  "Sort favourites": "Ordina preferiti",
  "Revert to original order": "Ripristina l’ordine originale",
  "the app's own storage": "memoria interna dell'app",
  "Export a backup": "Esporta un backup",
  "Save a backup file anywhere on this Mac":
      "Salva un file di backup ovunque su questo Mac",
  "Backup exported.": "Backup esportato.",
  "TV home screen": "Schermata home della TV",
  "Show on the TV home screen": "Mostra nella schermata home della TV",
  "Continue watching and your Watch list in the launcher's Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy.":
      "Continua a guardare e La mia lista nella riga Watch Next del launcher, più una riga con i tuoi canali preferiti. Per i launcher Android TV come Projectivy.",
  "Continue watching and favourites on the TV launcher":
      "Continua a guardare e preferiti nel launcher della TV",
  // iPhone picture-in-picture (2026-11-09).
  "Picture-in-picture": "Picture-in-picture",
  "Picture-in-picture isn't available for this stream. It works with live channels from Xtream playlists and MP4 files.":
      "Il picture-in-picture non è disponibile per questo flusso. Funziona con i canali live delle playlist Xtream e i file MP4.",
  "Picture-in-picture couldn't open this stream.":
      "Il picture-in-picture non è riuscito ad aprire questo flusso.",
  "Opening picture-in-picture…": "Apertura del picture-in-picture…",
  "Playing in picture-in-picture": "In riproduzione in picture-in-picture",
  "Watch here": "Guarda qui",
  "VesperTV may not use the microphone. Allow Microphone and Speech Recognition in Settings > VesperTV, or type instead.":
      "VesperTV non può usare il microfono. Consenti Microfono e Riconoscimento vocale in Impostazioni > VesperTV, oppure scrivi.",
  // Downloads and the network folder (recording_service.dart).
  "Like watching": "Come in visione",
  "No limit": "Nessun limite",
  "{n} Mbit/s": "{n} Mbit/s",
  "Tonight at {time}": "Stanotte alle {time}",
  "Today at {time}": "Oggi alle {time}",
  "Tomorrow at {time}": "Domani alle {time}",
  "Download set for {when}. It shows in Recordings.":
      "Download programmato: {when}. Compare in Registrazioni.",
  "Downloading. It shows in Recordings.":
      "Download in corso. Compare in Registrazioni.",
  "About {size}": "Circa {size}",
  "about {time} at your speed limit ({speed})":
      "circa {time} con il tuo limite di velocità ({speed})",
  "Network folder": "Cartella di rete",
  "{free} free": "{free} liberi",
  "Download \"{title}\"": "Scarica «{title}»",
  "Download {n} episodes": "Scarica {n} episodi",
  "A download uses one connection to your provider. On an account with only one, it waits while you watch. It can slow your stream on Wi-Fi, and some providers don't allow downloads.":
      "Un download usa una connessione del tuo provider. Su un account con una sola, aspetta mentre guardi. Può rallentare lo streaming in Wi-Fi, e alcuni provider non permettono i download.",
  "It can slow what you watch on Wi-Fi while it runs.":
      "Mentre è in corso può rallentare ciò che guardi in Wi-Fi.",
  "Best: download overnight.": "Meglio: scaricare di notte.",
  "Saves to {where}": "Salva su: {where}",
  "◀ ▶ change the time": "◀ ▶ cambia l'ora",
  "Tap the arrows to change the time": "Tocca le frecce per cambiare l'ora",
  "Download now": "Scarica ora",
  "Waits while you watch, if your account has one connection":
      "Aspetta mentre guardi, se il tuo account ha una connessione",
  "Download": "Scarica",
  "Download at {time}": "Download alle {time}",
  "Waiting to download": "In attesa di download",
  "Downloading {pct}%": "Download {pct}%",
  "Downloading {size}": "Download {size}",
  "Downloaded": "Scaricato",
  "Download stopped": "Download interrotto",
  "Play what's downloaded": "Riproduci la parte scaricata",
  "{done} of {total}": "{done} di {total}",
  "Resume download": "Riprendi il download",
  "Instead of {time}": "Invece che alle {time}",
  "Cancel download": "Annulla il download",
  "Stop download": "Interrompi il download",
  "Keeps what has been downloaded": "Conserva la parte già scaricata",
  "Delete download": "Elimina il download",
  "Not enough storage space": "Spazio di archiviazione insufficiente",
  "Bigger than the space left for recordings":
      "Più grande dello spazio rimasto per le registrazioni",
  "The source sent a short clip, not the file. Try again later or pick another stream.":
      "La fonte ha inviato una breve clip, non il file. Riprova più tardi o scegli un altro stream.",
  "This stream is a playlist (HLS), not a file. It can't be downloaded.":
      "Questo stream è una playlist (HLS), non un file. Non si può scaricare.",
  "Connecting…": "Connessione…",
  "Connected. {free} free.": "Connesso. {free} liberi.",
  "Connected.": "Connesso.",
  "Couldn't use this folder: {reason}":
      "Impossibile usare questa cartella: {reason}",
  "Saved. Recordings and downloads go to the network folder.":
      "Salvato. Registrazioni e download vanno nella cartella di rete.",
  "Record and download to a shared folder on a computer or NAS on your network, instead of this device. On Windows: right-click a folder > Properties > Sharing.":
      "Registra e scarica in una cartella condivisa su un computer o NAS della tua rete, invece che su questo dispositivo. Su Windows: clic destro su una cartella > Proprietà > Condivisione.",
  "The user name and password stay on this device. Wi-Fi carries the video twice (in, then to the folder), so a wired connection or overnight downloads work best.":
      "Nome utente e password restano su questo dispositivo. Il Wi-Fi trasporta il video due volte (in entrata, poi verso la cartella), quindi una connessione via cavo o i download notturni funzionano meglio.",
  "Shared folder": "Cartella condivisa",
  "Folder inside it (made if missing)":
      "Cartella al suo interno (creata se manca)",
  "User name (empty for a guest share)":
      "Nome utente (vuoto per una condivisione ospite)",
  "Test": "Prova",
  "Save and use it": "Salva e usala",
  "Network folders don't work on this device":
      "Le cartelle di rete non funzionano su questo dispositivo",
  "Wrong user name or password, or no access to this folder":
      "Nome utente o password errati, o nessun accesso a questa cartella",
  "No shared folder with that name": "Nessuna cartella condivisa con quel nome",
  "The computer didn't answer": "Il computer non ha risposto",
  "Address not found": "Indirizzo non trovato",
  "Can't reach the computer (is it on, and sharing turned on?)":
      "Impossibile raggiungere il computer (è acceso, con la condivisione attiva?)",
  "Address and shared folder are needed":
      "Servono l'indirizzo e la cartella condivisa",
  "About the video's own bitrate: to the provider it looks like someone watching. The safest choice.":
      "Circa il bitrate del video: per il provider sembra qualcuno che guarda. La scelta più sicura.",
  "As fast as the source sends. Some providers don't allow this.":
      "Veloce quanto invia la fonte. Alcuni provider non lo permettono.",
  "At most this speed.": "Al massimo questa velocità.",
  "Downloads": "Download",
  "Speed limit: {speed}": "Limite di velocità: {speed}",
  "Always slower while you watch something.":
      "Sempre più lento mentre guardi qualcosa.",
  "Suggested start: {time}": "Inizio suggerito: {time}",
  "What Download offers first: overnight, while nobody watches":
      "Cosa propone per primo Scarica: di notte, quando nessuno guarda",
  "Save recordings and downloads to": "Salva registrazioni e download su",
  "Set up a network folder": "Configura una cartella di rete",
  "Network folder settings": "Impostazioni della cartella di rete",
  "A shared folder on a computer or NAS (SMB)":
      "Una cartella condivisa su un computer o NAS (SMB)",
  "Downloads: the Download button on a movie or show page.":
      "Download: il pulsante Scarica nella pagina di un film o di una serie.",
  "Downloading": "Download in corso",
  "Waiting": "In attesa",
  "Waits for a free connection": "Aspetta una connessione libera",
  "Waiting its turn": "In attesa del suo turno",
  "Downloaded · {size}": "Scaricato · {size}",
  "Interrupted · {pct}": "Interrotto · {pct}",
  "Stopped · {pct}": "Fermato · {pct}",
  "This episode: {code}": "Questo episodio: {code}",
  "{season}: all {n} episodes": "{season}: tutti i {n} episodi",
  "{season}: the {n} not downloaded yet":
      "{season}: i {n} non ancora scaricati",
  "{n} without a downloadable stream, left out.":
      "{n} senza stream scaricabile, esclusi.",
  "Typing a folder address and password with a remote is painful. Scan this code with your phone camera and fill them in there — they appear here for you to check and save.":
      "Digitare l'indirizzo di una cartella e una password con il telecomando è scomodo. Scansiona questo codice con la fotocamera del telefono e inseriscili lì — compaiono qui per controllarli e salvarli.",
  "Check the details here, then press Save and use it.":
      "Controlla i dati qui, poi premi Salva e usala.",
  "Home wallpaper": "Sfondo della Home",
  "Shows behind Home when the card you are on has no picture of its own, instead of the live channels' colours.":
      "Appare dietro la Home quando la scheda selezionata non ha un’immagine propria, al posto dei colori dei canali in diretta.",
  "Could not read the picture. Choose a JPEG or PNG under 15 MB.":
      "Impossibile leggere l’immagine. Scegli un JPEG o PNG sotto i 15 MB.",
  "On: your picture shows behind Home.":
      "Attivo: la tua immagine appare dietro la Home.",
  "A picture of your own behind Home.": "Un’immagine tua dietro la Home.",
  "Hide Downloads": "Nascondi download",
  "Removes the Downloads tab.": "Rimuove la scheda Download.",
  "Speed, space and where downloads are saved":
      "Velocità, spazio e dove vengono salvati i download",
  "Space for downloads: {gb} GB": "Spazio per i download: {gb} GB",
  "{used} used. Downloads stop when this is full or the drive has less than 1 GB left.":
      "{used} usati. I download si fermano quando è pieno o il disco ha meno di 1 GB libero.",
  "Save downloads to": "Salva i download in",
  "This computer": "Questo computer",
  "Download set for {when}. It shows in Downloads.":
      "Download programmato {when}. Compare in Download.",
  "Downloading. It shows in Downloads.":
      "Download in corso. Compare in Download.",
  "VesperTV has to be open then (minimized is fine).":
      "VesperTV deve essere aperto a quell'ora (anche ridotto a icona).",
  // Series recording (2026-11-10).
  "Record this show": "Registra questo programma",
  "Record series…": "Registra la serie…",
  "Record series": "Registra la serie",
  "Every showing of {title} on this channel":
      "Ogni messa in onda di {title} su questo canale",
  "Every showing of {title} on {channel}":
      "Ogni messa in onda di {title} su {channel}",
  "Stop series recording": "Interrompi la registrazione della serie",
  "Series recording stopped. Recordings made stay.":
      "Registrazione della serie interrotta. Le registrazioni fatte restano.",
  "Recordings made stay.": "Le registrazioni fatte restano.",
  "Cancels {count} scheduled. Recordings made stay.":
      "Annulla {count} programmate. Le registrazioni fatte restano.",
  "Every airing": "Ogni messa in onda",
  "Skip repeats": "Salta le repliche",
  "Not an episode it already has (same guide description)":
      "Non un episodio già registrato (stessa descrizione nella guida)",
  "Series recording on. Airings are added as the guide lists them.":
      "Registrazione serie attiva. Le messe in onda si aggiungono quando la guida le mostra.",
  "Series recording on: {count} scheduled":
      "Registrazione serie attiva: {count} programmate",
  "{count} skipped (no free connection)":
      "{count} saltate (nessuna connessione libera)",
  "Series recordings": "Serie registrate",
  "Waiting for the guide": "In attesa della guida",
  "{count} scheduled": "{count} programmate",
  "Next: {when}": "Prossima: {when}",
  "No repeats": "Senza repliche",
  // Compact UI (2026-11-10).
  "Compact UI": "Interfaccia compatta",
  "Smaller tabs, groups and channel rows so more fit on screen. Just for this profile.":
      "Schede, gruppi e righe dei canali più piccoli per vederne di più sullo schermo. Solo per questo profilo.",
  // Settings rework (2026-11-10).
  "Playlists & sources": "Playlist e sorgenti",
  "Where your channels, movies and shows come from.":
      "Da dove arrivano i tuoi canali, film e serie.",
  "TV guide (EPG)": "Guida TV (EPG)",
  "Appearance": "Aspetto",
  "Colours, language, Home, tabs and how lists look.":
      "Colori, lingua, Home, schede e aspetto degli elenchi.",
  "Look": "Stile",
  "The colour of the focus outline, the selected tab and badges. Each profile has its own.":
      "Il colore del contorno di selezione, della scheda scelta e dei badge. Ogni profilo ha il suo.",
  "Language and clock": "Lingua e ora",
  "A picture of your own behind Home and Settings, just for this profile.":
      "Un'immagine tua dietro Home e Impostazioni, solo per questo profilo.",
  "Profiles row on Home": "Riga dei profili in Home",
  "The profile cards at the top of Home.":
      "Le schede dei profili in cima alla Home.",
  "Catch-up group": "Gruppo Replay",
  "The TV tab's Catch-up row (every channel you can replay).":
      "La riga Replay della scheda TV (tutti i canali da rivedere).",
  "Movies & TV Shows": "Film e serie TV",
  "Audio & subtitles": "Audio e sottotitoli",
  "On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "Negli episodi delle serie, la scheda Prossimo fa il conto alla rovescia e l'episodio successivo parte da solo. Mai: nessun conto alla rovescia, l'episodio va fino alla fine.",
  "Profiles & startup": "Profili e avvio",
  "Who is watching, and what happens when the app opens.":
      "Chi sta guardando e cosa succede all'apertura dell'app.",
  "Resume last channel": "Riprendi l'ultimo canale",
  "What plays after the splash.": "Cosa parte dopo la schermata iniziale.",
  "What plays after the splash. Off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Cosa parte dopo la schermata iniziale. Disattivato: all'avvio non parte nulla (al suo posto un promemoria «Tieni premuto > per riprendere»).",
  "With the guide open": "Con la guida aperta",
  "Recordings & downloads": "Registrazioni e download",
  "Backup & devices": "Backup e dispositivi",
  "Help": "Aiuto",
  "Tips, support and how to reach us.":
      "Consigli, supporto e come contattarci.",
  "Advanced": "Avanzate",
  "Fixes for some devices and extra tools. Most people never need these.":
      "Correzioni per alcuni dispositivi e strumenti extra. Alla maggior parte delle persone non servono mai.",
  "Device fixes": "Correzioni dispositivo",
  "Hide the picture behind other pages":
      "Nascondi l'immagine dietro le altre pagine",
  "Info and tips": "Info e consigli",
  "Keys and services": "Chiavi e servizi",
  "Start here": "Per iniziare",
  "An M3U link or an Xtream Codes login":
      "Un link M3U o un accesso Xtream Codes",
  "Start early": "Inizia prima",
  "Keep recording": "Continua a registrare",
  "Speed limit": "Limite di velocità",
  "Suggested start": "Inizio suggerito",
  "Storage": "Spazio",
  "Space for recordings": "Spazio per le registrazioni",
  "Space for downloads": "Spazio per i download",
  "{min} min": "{min} min",
  "Search settings": "Cerca impostazioni",
  "Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.":
      "Scrivi una parola, come sottotitoli, ora o Atmos. OK su un risultato lo cambia lì.",
  "No setting matches \"{query}\".":
      "Nessuna impostazione corrisponde a «{query}».",
  "{count} more settings match: keep typing.":
      "Altre {count} impostazioni corrispondono: continua a scrivere.",
  // Media Hub sources as one list, Manage from phone, row eye (2026-11-11).
  "Streams": "Stream",
  "Media servers": "Server multimediali",
  "Manage from phone": "Gestisci dal telefono",
  "{n} sources · {on} on": "{n} fonti · {on} attive",
  "No sources here yet. Add one with Add a source.":
      "Ancora nessuna fonte qui. Aggiungine una con Aggiungi una fonte.",
  "Add, remove, turn on or off and copy links from your phone.":
      "Aggiungi, rimuovi, attiva o disattiva e copia link dal telefono.",
  "Show the code": "Mostra il codice",
  "Scan it with your phone's camera":
      "Scansionalo con la fotocamera del telefono",
  "Your phone gets this TV's list of sources: add, remove, turn on or off, copy a link. From any network.":
      "Il telefono riceve l’elenco delle fonti di questa TV: aggiungi, rimuovi, attiva o disattiva, copia un link. Da qualsiasi rete.",
  "Not available right now. Try again in a moment.":
      "Non disponibile ora. Riprova tra un momento.",
  "Scan with your phone's camera.": "Scansiona con la fotocamera del telefono.",
  "Works from any network while VesperTV is open, for an hour after its last use. On and Under Other are for the profile in use here.":
      "Funziona da qualsiasi rete con VesperTV aperto, per un’ora dall’ultimo uso. Attiva e In Altro valgono per il profilo in uso qui.",
  "Order, rename, pin or hide its rows":
      "Ordina, rinomina, fissa o nascondi le righe",
  "The rows of the Media Hub tab. Hiding a row keeps its source.":
      "Le righe della scheda Media Hub. Nascondere una riga mantiene la sua fonte.",
  "Refresh Media Hub": "Aggiorna il Media Hub",
  "Reads every add-on again: new catalogs, logos, versions":
      "Rilegge ogni componente: nuovi cataloghi, loghi, versioni",
  "Media Hub refreshed.": "Media Hub aggiornato.",
  "Catalogs": "Cataloghi",
  'Discover': 'Scopri',
  "More catalogs": "Altri cataloghi",
  "Lists": "Liste",
  "Built in": "Integrata",
  "Under Other": "In Altro",
  "On. OK turns it off, Right for its options.":
      "Attiva. OK la disattiva, Destra per le opzioni.",
  "Off. OK turns it on, Right for its options.":
      "Disattiva. OK la attiva, Destra per le opzioni.",
  "On for this profile. OK turns it off, Right for its options.":
      "Attiva per questo profilo. OK la disattiva, Destra per le opzioni.",
  "Off for this profile. OK turns it on, Right for its options.":
      "Disattiva per questo profilo. OK la attiva, Destra per le opzioni.",
  "Options for {name}: Show under Other, TV add-on, its link and Remove.":
      "Opzioni di {name}: Mostra in Altro, componente TV, il link e Rimuovi.",
  "This removes it from this device.": "Verrà rimossa da questo dispositivo.",
  "On this device": "Su questo dispositivo",
  "Just for this profile": "Solo per questo profilo",
  "Its channels in Media Hub > Live TV":
      "I suoi canali in Media Hub > TV in diretta",
  "See and copy its link": "Vedi e copia il link",
  "From this device": "Da questo dispositivo",
  "For every profile on this device":
      "Per tutti i profili di questo dispositivo",
  "Scan, paste the link on your phone":
      "Scansiona e incolla il link sul telefono",
  "Your whole list on your phone": "Tutta la lista sul telefono",
  "Sign in once, pick your add-ons": "Accedi una volta, scegli i componenti",
  "Your own media server": "Il tuo server multimediale",
  "Your lists in the Media Hub": "Le tue liste nel Media Hub",
  "OpenSubtitles, or any subtitle add-on":
      "OpenSubtitles o qualsiasi componente di sottotitoli",
  "An add-on link ends with manifest.json.":
      "Un link di componente finisce con manifest.json.",
  "Checks the link, then adds it": "Controlla il link, poi lo aggiunge",
  "Other ways": "Altri modi",
  "Show this row": "Mostra questa riga",
  "Hidden": "Nascosta",
  "OK shows them": "OK li mostra",
  "Tap to show them": "Tocca per mostrarli",
  "Collections": "Raccolte",
  "Rows of tiles on the Media Hub tab, like Nuvio: each tile opens a page of catalogs from your add-ons.":
      "File di riquadri nella scheda Media Hub, come Nuvio: ogni riquadro apre una pagina di cataloghi dei tuoi componenti aggiuntivi.",
  "Add from a link": "Aggiungi da un link",
  "A Nuvio collections file (.json)": "Un file di raccolte di Nuvio (.json)",
  "Tiles need their catalogs in your add-ons (AIOMetadata with the same catalogs). Missing ones are left out.":
      "I riquadri hanno bisogno dei loro cataloghi nei tuoi componenti aggiuntivi (AIOMetadata con gli stessi cataloghi). Quelli mancanti vengono omessi.",
  "Send the file link from your phone": "Invia il link del file dal telefono",
  "Community pack: Nuvio Perfect Collections":
      "Pacchetto della community: Nuvio Perfect Collections",
  "Streaming, genres, studios, decades… made for the AIOMetadata catalogs of the same setup":
      "Streaming, generi, studi, decenni… fatto per i cataloghi AIOMetadata della stessa configurazione",
  "Hide their catalogs from the rows": "Nascondi i loro cataloghi dalle file",
  "A catalog in a collection shows only on its tile's page":
      "Un catalogo in una raccolta appare solo nella pagina del suo riquadro",
  "{found} of {n} tiles found in your add-ons":
      "{found} riquadri su {n} trovati nei tuoi componenti aggiuntivi",
  "None of its catalogs are in your add-ons: add the AIOMetadata setup it was made for.":
      "Nessuno dei suoi cataloghi è nei tuoi componenti aggiuntivi: aggiungi la configurazione AIOMetadata per cui è stata fatta.",
  "OK for its options: on or off, Home, order, update, remove.":
      "OK per le sue opzioni: attiva o disattiva, Home, ordine, aggiorna, rimuovi.",
  "Turn on": "Attiva",
  "Update from its link": "Aggiorna dal suo link",
  "{n} collections added. They show on the Media Hub tab.":
      "{n} raccolte aggiunte. Appaiono nella scheda Media Hub.",
  "No collections in that file.": "Nessuna raccolta in quel file.",
  "Collections file link": "Link del file di raccolte",
  "Rows of tiles, like Nuvio": "File di riquadri, come Nuvio",
  "This tile's catalogs aren't in your add-ons. Add the add-on its collection was made for (AIOMetadata) with the same catalogs.":
      "I cataloghi di questo riquadro non sono nei tuoi componenti aggiuntivi. Aggiungi il componente per cui è stata fatta la sua raccolta (AIOMetadata) con gli stessi cataloghi.",
  "{n} catalogs": "{n} cataloghi",
  "Show on Home": "Mostra nella Home",
  "Remove from Home": "Togli dalla Home",
  "On Home": "Nella Home",
  "Turn off this collection": "Disattiva questa raccolta",
  "{name} is off. Settings > Media Hub sources > Collections turns it back on.":
      "{name} è disattivata. Impostazioni > Fonti Media Hub > Raccolte la riattiva.",
  "Streaming is on. Turn on the other collections here when you want them.":
      "Streaming è attiva. Attiva qui le altre raccolte quando le vuoi.",
  // Interface size (2026-11-11).
  "Interface size": "Dimensione dell'interfaccia",
  "Compact": "Compatta",
  "Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.":
      "Compatta mostra più righe sullo schermo. Grande ingrandisce testo e righe per leggere meglio. Solo per questo profilo.",
  // Remote buttons (Settings > Backup & devices > Remote)
  "Play / Pause": "Riproduci / Pausa",
  "Stop playback": "Interrompi la riproduzione",
  "Full screen on the playing channel":
      "Schermo intero sul canale in riproduzione",
  "Previous channel": "Canale precedente",
  "Channel up": "Canale +",
  "Channel down": "Canale -",
  "Channel info": "Info canale",
  "Live guide": "Guida TV",
  "Next audio track": "Traccia audio successiva",
  "Subtitles on / off": "Sottotitoli sì / no",
  "Picture mode": "Modalità immagine",
  "Record this channel": "Registra questo canale",
  "Player options": "Opzioni del lettore",
  "Side drawer": "Pannello laterale",
  "Last channel": "Ultimo canale",
  "Player bar": "Barra del lettore",
  "Back to the guide": "Torna alla guida",
  "Nothing": "Niente",
  "Fast forward": "Avanti veloce",
  "Rewind": "Indietro veloce",
  "Last": "Ultimo",
  "Info": "Info",
  "Bookmark": "Segnalibro",
  "Assistant": "Assistente",
  "Green": "Verde",
  "Yellow": "Giallo",
  "Input": "Ingresso",
  "Not available here": "Non disponibile qui",
  "This stream has one audio track.":
      "Questo flusso ha una sola traccia audio.",
  "Audio: {name}": "Audio: {name}",
  "Subtitles off": "Sottotitoli disattivati",
  "Subtitles on": "Sottotitoli attivati",
  "No subtitles in this stream": "Nessun sottotitolo in questo flusso",
  "Subtitles: {name}": "Sottotitoli: {name}",
  "No live channel is playing.": "Nessun canale in diretta in riproduzione.",
  "Button {key}": "Tasto {key}",
  "Nothing arrived. If you pressed a button, your device keeps it for itself.":
      "Non è arrivato nulla. Se hai premuto un tasto, il tuo dispositivo lo tiene per sé.",
  "Buttons your box keeps": "Tasti che il box tiene per sé",
  "If Android says it is a restricted setting":
      "Se Android dice che è un'impostazione con restrizioni",
  "Open {app}'s App info, allow restricted settings, then turn it on again.":
      "Apri le info app di {app}, consenti le impostazioni con restrizioni, poi riattivalo.",
  "Nothing arrived. Your device keeps that button for itself: turn on Buttons your box keeps below, then try again.":
      "Non è arrivato nulla. Il dispositivo tiene quel tasto per sé: attiva Tasti che il box tiene per sé qui sotto, poi riprova.",
  "{button}: short press": "{button}: pressione breve",
  "{button} set. Hold it too? Open the button below.":
      "{button} impostato. Anche la pressione lunga? Apri il tasto qui sotto.",
  "{button}: hold": "{button}: pressione lunga",
  "Short press: {action}": "Pressione breve: {action}",
  "Hold: {action}": "Pressione lunga: {action}",
  "Forget this button": "Dimentica questo tasto",
  "Remote buttons": "Tasti del telecomando",
  "Give your remote's spare buttons a job in {app}: a short press and a hold each. They work while {app} is open, for this profile on this device.":
      "Dai un compito in {app} ai tasti liberi del telecomando: una pressione breve e una lunga ciascuno. Funzionano mentre {app} è aperto, per questo profilo su questo dispositivo.",
  "Press the button on your remote now...":
      "Premi ora il tasto sul telecomando...",
  "Add a button": "Aggiungi un tasto",
  "OK cancels": "OK annulla",
  "Then choose what it does": "Poi scegli cosa fa",
  "Press: {action}": "Pressione: {action}",
  "OK, Back and the arrows keep their jobs. A button set here only does what you set: a hold you leave on Nothing does nothing.":
      "OK, Indietro e le frecce mantengono il loro compito. Un tasto impostato qui fa solo ciò che scegli: una pressione lunga lasciata su Niente non fa nulla.",
  "Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.":
      "Copia l’intera configurazione su un altro dispositivo, conservane un backup, aggiorna VesperTV e configura il telecomando.",
  "Remote": "Telecomando",
  "Give spare buttons a job": "Dai un compito ai tasti liberi",
  "Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.":
      "Premi un tasto del telecomando, poi scegli cosa fanno una pressione breve e una lunga: aprire i Preferiti o la guida, cambiare traccia audio, registrare... Per questo profilo su questo dispositivo.",
  "Left in the player": "Sinistra nel lettore",
  "Right in the player": "Destra nel lettore",
  "Up in the player": "Su nel lettore",
  "Down in the player": "Giù nel lettore",
  "Hold Left in the player": "Sinistra nel lettore (tenuto premuto)",
  "Hold Right in the player": "Destra nel lettore (tenuto premuto)",
  "Hold Up in the player": "Su nel lettore (tenuto premuto)",
  "Hold Down in the player": "Giù nel lettore (tenuto premuto)",
  "Held about half a second. With one set, the normal press waits until you let go.":
      "Tenuto premuto circa mezzo secondo. Con un'azione scelta, la pressione normale aspetta che lasci il tasto.",
  "In the full-screen player on a live channel, with nothing on screen.":
      "Nel lettore a schermo intero su un canale in diretta, senza nulla sullo schermo.",
  "Reset remote buttons": "Ripristina i tasti del telecomando",
  "Forget every button and put the arrows back":
      "Dimentica tutti i tasti e ripristina le frecce",
  "Forget every button you set and put the player's arrows back as they were?":
      "Dimenticare tutti i tasti impostati e riportare le frecce del lettore come prima?",
  // Vesper AI: TV guide (EPG) matching confirms.
  "An AI app wants to add a TV guide to {playlist}.":
      "Un'app di IA vuole aggiungere una guida TV a {playlist}.",
  "An AI app wants to remove a TV guide from {playlist}.":
      "Un'app di IA vuole rimuovere una guida TV da {playlist}.",
  "An AI app wants to link {count} channels to the TV guide.":
      "Un'app di IA vuole collegare {count} canali alla guida TV.",
  "An AI app wants to unlink {count} channels from the TV guide.":
      "Un'app di IA vuole scollegare {count} canali dalla guida TV.",
  "An AI app wants to undo its TV guide change.":
      "Un'app di IA vuole annullare la sua modifica alla guida TV.",
  "Goals alert delay": "Ritardo dell'avviso gol",
  "Wait before showing a goal, so the popup doesn't come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.":
      "Attendi prima di mostrare un gol, così l'avviso non arriva prima che tu lo veda. I flussi HLS sono spesso 20-30 secondi indietro. Salvato per questo profilo.",
  "{n} seconds": "{n} secondi",
  // Hold menu on movie / show posters (2026-11-13).
  "Mark every episode watched": "Segna tutti gli episodi come visti",
  "Mark every episode unwatched": "Segna tutti gli episodi come non visti",
  "Mark as watched": "Segna come visto",
  "Mark as unwatched": "Segna come non visto",
  "Couldn't load the episodes": "Impossibile caricare gli episodi",
  "{count} episodes marked as watched": "{count} episodi segnati come visti",
  "{count} episodes marked as unwatched":
      "{count} episodi segnati come non visti",
  // Multiview: a recording beside live channels
  "Add a recording": "Aggiungi una registrazione",
  "Play a recording here": "Riproduci qui una registrazione",
  "Back 30 s": "Indietro 30 s",
  "Forward 30 s": "Avanti 30 s",
  // Vesper AI on the iPhone / computer player
  "Closed captions are not available in this player.":
      "I sottotitoli per non udenti non sono disponibili in questo lettore.",
  // App Store build (media servers and Trakt / Simkl only)
  "Reads your sources again": "Rilegge le tue fonti",
  "A media server or Trakt / Simkl": "Un server multimediale o Trakt / Simkl",
  "Your own media server, or your Trakt / Simkl lists.":
      "Il tuo server multimediale, o le tue liste Trakt / Simkl.",
  "Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.":
      "Collega il tuo server Jellyfin, Emby o Plex, o le tue liste Trakt / Simkl, in Impostazioni > Fonti Media Hub.",
  "Your media server and Trakt / Simkl lists":
      "Il tuo server multimediale e le tue liste Trakt / Simkl",
  "Give this code to the developer with what happened, so your log can be found.":
      "Dai questo codice allo sviluppatore insieme a cosa è successo, così potrà trovare il tuo registro.",
  "From your media server": "Dal tuo server multimediale",
  // App Store build: collections for the viewer's server
  "Bring your own collections for your server":
      "Porta le tue collezioni per il tuo server",
  "Bring your own collections for your server: rows of tiles on the Media Hub tab, each opening a page of your server's libraries.":
      "Porta le tue collezioni per il tuo server: file di riquadri nella scheda Media Hub, ognuno apre una pagina con le librerie del tuo server.",
  "A collections file (.json)": "Un file di collezioni (.json)",
  "Tiles need their catalogs as libraries on your server. Missing ones are left out.":
      "I riquadri hanno bisogno dei loro cataloghi come librerie sul tuo server. Quelli mancanti vengono omessi.",
  "{found} of {n} tiles found on your server":
      "{found} di {n} riquadri trovati sul tuo server",
  "None of its catalogs are libraries on your server yet.":
      "Nessuno dei suoi cataloghi è ancora una libreria del tuo server.",
  "This tile's catalogs aren't libraries on your server yet.":
      "I cataloghi di questo riquadro non sono ancora librerie del tuo server.",
  // Minimalist (Settings > Appearance)
  "Minimalist": "Minimalista",
  "A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.":
      "Un lettore IPTV semplice: la guida classica compatta, gruppi che si richiudono, niente Finitura raffinata e niente Home, profili, Sports Trak o Media Hub. Disattivalo per rimettere tutto com'era. Le schede si possono anche riattivare una alla volta.",
  "Removes the Home tab.": "Rimuove la scheda Home.",
  "Press Menu again to go to the Apple TV Home screen.":
      "Premi di nuovo Menu per tornare alla schermata Home di Apple TV.",
  // Vesper AI settings tool + guide order (2026-11-14).
  "Hide Home": "Nascondi Home",
  "An AI app wants to change the order of the TV guides of {playlist}.":
      "Un'app di IA vuole cambiare l'ordine delle guide TV di {playlist}.",
  "No other source for this channel.": "Nessun'altra fonte per questo canale.",
  "Add another source": "Aggiungi un'altra fonte",
  "Any channel, any playlist: tried first if this one fails":
      "Qualsiasi canale, qualsiasi playlist: provata per prima se questa non funziona",
  "Another source for {channel}": "Un'altra fonte per {channel}",
  "That source is already on the list.": "Questa fonte è già nell'elenco.",
  "Type a channel name.": "Scrivi il nome di un canale.",
  "Showing the first {n}. Type more to narrow it down.":
      "Solo i primi {n}. Scrivi di più per restringere.",
  // Stream badges (2026-11-16).
  "Stream badges": "Badge delle fonti",
  "Picture badges on Media Hub sources (4K, HDR, Atmos…)":
      "Badge con immagini sulle fonti del Media Hub (4K, HDR, Atmos…)",
  "Saved. Media Hub sources now show these badges.":
      "Salvato. Le fonti del Media Hub ora mostrano questi badge.",
  "This address is not a badge pack.":
      "Questo indirizzo non è un pacchetto di badge.",
  "Could not download the badge pack ({error}).":
      "Impossibile scaricare il pacchetto di badge ({error}).",
  "Show picture badges such as 4K, Dolby Vision or Atmos on Media Hub sources. Paste the address of a badge pack made for Nuvio or Fusion (their badge URL).":
      "Mostra badge con immagini come 4K, Dolby Vision o Atmos sulle fonti del Media Hub. Incolla l'indirizzo di un pacchetto di badge fatto per Nuvio o Fusion (il loro URL dei badge).",
  "Without a pack, sources show VesperTV's own tags. Leave empty to turn it off.":
      "Senza pacchetto, le fonti mostrano le etichette di VesperTV. Lascia vuoto per disattivarlo.",
  "Badge pack address": "Indirizzo del pacchetto di badge",
  "{n} badges in this pack": "{n} badge in questo pacchetto",
  "{n} could not be read and are left out.":
      "{n} non sono leggibili e sono esclusi.",
  "Stream badges saved: {n} badges. Turn them on or off under Stream badges.":
      "Badge delle fonti salvati: {n} badge. Attivali o disattivali in Badge delle fonti.",
  "Badge pack removed: sources show VesperTV's own tags.":
      "Pacchetto di badge rimosso: le fonti mostrano le etichette di VesperTV.",
  "Show stream badges": "Mostra i badge delle fonti",
  "Change badge pack": "Cambia pacchetto di badge",
  "Add a badge pack": "Aggiungi un pacchetto di badge",
  "Its address, typed or from your phone":
      "Il suo indirizzo, digitato o dal telefono",
  "Remove badge pack": "Rimuovi pacchetto di badge",
  "Sources show VesperTV's own tags":
      "Le fonti mostrano le etichette di VesperTV",
  "Every stream of a channel in the player's Sources":
      "Tutti i flussi di un canale nelle Fonti del lettore",
  "Dispatcharr switched the channel to {stream}.":
      "Dispatcharr ha passato il canale a {stream}.",
  "Dispatcharr refused the saved sign-in. Sign in again.":
      "Dispatcharr ha rifiutato l'accesso salvato. Accedi di nuovo.",
  "Dispatcharr doesn't answer right now.":
      "Dispatcharr non risponde in questo momento.",
  "Couldn't find a Dispatcharr server at that address.":
      "Nessun server Dispatcharr trovato a quell'indirizzo.",
  "Connected to {server} as {user}": "Connesso a {server} come {user}",
  "No playlist loads from this server yet.":
      "Nessuna playlist viene ancora caricata da questo server.",
  "Playlists on this server: {names}": "Playlist su questo server: {names}",
  "In the player, Sources lists every stream Dispatcharr has for the channel. Picking one plays it for you only: other viewers keep theirs.":
      "Nel lettore, Fonti elenca tutti i flussi che Dispatcharr ha per il canale. Sceglierne uno lo riproduce solo per te: gli altri spettatori mantengono il loro.",
  "Add as a playlist": "Aggiungi come playlist",
  "Sources in the player": "Fonti nel lettore",
  "Which streams Sources lists for a Dispatcharr channel":
      "Quali stream mostra Fonti per un canale Dispatcharr",
  "Dispatcharr's first": "Prima quelli di Dispatcharr",
  "Then VesperTV's matches: quality copies, fallbacks, other playlists":
      "Poi quelli trovati da VesperTV: copie di altra qualità, riserve, altre playlist",
  "Only Dispatcharr's": "Solo quelli di Dispatcharr",
  "The channel and the streams you assigned to it in Dispatcharr":
      "Il canale e gli stream che gli hai assegnato in Dispatcharr",
  "Only VesperTV's": "Solo quelli di VesperTV",
  "Quality copies, fallbacks and other playlists, as without Dispatcharr":
      "Copie di altra qualità, riserve e altre playlist, come senza Dispatcharr",
  "An AI app wants to save the network folder {folder}.":
      "Un'app IA vuole salvare la cartella di rete {folder}.",
  "An AI app wants to forget the network folder {folder}.":
      "Un'app IA vuole dimenticare la cartella di rete {folder}.",
  "Select…": "Seleziona…",
  "Stop selecting": "Smetti di selezionare",
  "{count} added to Favourites": "{count} aggiunti ai Preferiti",
  "{count} removed from Favourites": "{count} rimossi dai Preferiti",
  "Add to group…": "Aggiungi a un gruppo…",
  "Add {count} channels to": "Aggiungi {count} canali a",
  "{count} added to {group}": "{count} aggiunti a {group}",
  "{count} selected · OK: tick · Hold OK: see options · Back: done":
      "{count} selezionati · OK: spunta · Tieni premuto OK: vedi le opzioni · Indietro: fine",
  "Subscription ended": "Abbonamento scaduto",
  "Subscription ends today": "L'abbonamento scade oggi",
  "Subscription ends tomorrow": "L'abbonamento scade domani",
  "Subscription ends in {days} days": "L'abbonamento scade tra {days} giorni",
  "Renew with your provider so it keeps playing.":
      "Rinnova con il tuo provider per continuare a guardare.",
  "Add another playlist from it": "Aggiungi un'altra playlist da esso",
  "Dispatcharr merges several provider streams into each channel. Sign in to load its channels and to pick those streams from the player's Sources.":
      "Dispatcharr riunisce più flussi dei fornitori in ogni canale. Accedi per caricare i suoi canali e scegliere quei flussi dalle Fonti del lettore.",
  "Your password is only sent to your server, once. VesperTV keeps your Dispatcharr API key (an existing one is reused, never replaced), not the password.":
      "La tua password viene inviata solo al tuo server, una volta. VesperTV conserva la tua chiave API di Dispatcharr (una esistente viene riutilizzata, mai sostituita), non la password.",
  "Too many tries. Wait a minute, then connect again.":
      "Troppi tentativi. Attendi un minuto, poi riconnettiti.",
  "This Dispatcharr user has no XC password, so it would be added as an M3U playlist. For an Xtream playlist (steadier, with catch-up, movies and shows), give the user an XC password in Dispatcharr (Users > Edit), then come back here.":
      "Questo utente Dispatcharr non ha una password XC, quindi verrebbe aggiunto come playlist M3U. Per una playlist Xtream (più stabile, con catch-up, film e serie), assegnagli una password XC in Dispatcharr (Users > Edit), poi torna qui.",
  "Enter the server address, then your user name and password or your API key.":
      "Inserisci l'indirizzo del server, poi nome utente e password oppure la chiave API.",
  "Dispatcharr refused this API key.":
      "Dispatcharr ha rifiutato questa chiave API.",
  "Or your API key": "Oppure la tua chiave API",
  "Instead of the user name and password": "Al posto di nome utente e password",
  "Your Dispatcharr only allows the password sign-in from some networks. Use your API key instead.":
      "Il tuo Dispatcharr consente l'accesso con password solo da alcune reti. Usa la tua chiave API.",
  "Dispatcharr refused the sign-in (HTTP {code}).":
      "Dispatcharr ha rifiutato l'accesso (HTTP {code}).",
  "Your password works, but your server refused to hand over your API key (HTTP {code}). Paste your API key instead.":
      "La password funziona, ma il server ha rifiutato di fornire la chiave API (HTTP {code}). Incolla invece la chiave API.",
  // Tuliprox (2026-11-19)
  "Tuliprox refused the saved sign-in. Sign in again.":
      "Tuliprox ha rifiutato l'accesso salvato. Accedi di nuovo.",
  "Tuliprox doesn't answer right now.":
      "Tuliprox non risponde in questo momento.",
  "This login can't see the server's streams. Sign in with an admin login to list a channel's sources.":
      "Questo accesso non vede gli stream del server. Accedi con un account amministratore per vedere le fonti di un canale.",
  "Enter the Web UI address, your user name and password.":
      "Inserisci l'indirizzo della Web UI, il nome utente e la password.",
  "Couldn't find a Tuliprox Web UI at that address. Add its path, for example /admin.":
      "Nessuna Web UI di Tuliprox a questo indirizzo. Aggiungi il suo percorso, per esempio /admin.",
  "Tuliprox refused the sign-in (HTTP {code}).":
      "Tuliprox ha rifiutato l'accesso (HTTP {code}).",
  "Watching now: {n}": "Stanno guardando: {n}",
  "Provider connections in use": "Connessioni ai provider in uso",
  "In the player, Sources lists the providers Tuliprox merged into the channel and the one on air. Picking one switches the stream on the server, for everyone watching that channel.":
      "Nel player, Fonti mostra i provider che Tuliprox ha unito nel canale e quello in onda. Sceglierne uno cambia lo stream sul server, per tutti quelli che guardano quel canale.",
  "Tuliprox can merge the same channel from several providers into one and switch between them on the server. Sign in with your Tuliprox Web UI login to see and switch those sources from the player's Sources.":
      "Tuliprox può unire lo stesso canale di più provider in uno e passare dall'uno all'altro sul server. Accedi con il tuo account della Web UI di Tuliprox per vedere e cambiare queste fonti da Fonti nel player.",
  "Web UI address": "Indirizzo della Web UI",
  "Your password is only sent to your server, once. VesperTV keeps a sign-in token, not the password.":
      "La password viene inviata solo al tuo server, una volta. VesperTV conserva un token di accesso, non la password.",
  "Changing source to {stream}…": "Cambio fonte su {stream}…",
  "Source changed to {stream}.": "Fonte cambiata: {stream}.",
  "Source {n}": "Fonte {n}",
  "Not working right now": "Non funziona in questo momento",
  "Someone else is watching this channel on the server, so its source can't be switched just for you.":
      "Qualcun altro sta guardando questo canale sul server, quindi la sua fonte non può essere cambiata solo per te.",
  "Tuliprox is already switching. Try again in a moment.":
      "Tuliprox sta già cambiando. Riprova tra un momento.",
  "Wait a moment before switching again.":
      "Aspetta un momento prima di cambiare di nuovo.",
  "That source didn't start. Still on the one before.":
      "Quella fonte non è partita. Resta quella di prima.",
  "Tuliprox couldn't start this channel from any of its sources. Try again later, or pick another channel.":
      "Tuliprox non è riuscito ad avviare questo canale da nessuna delle sue fonti. Riprova più tardi o scegli un altro canale.",
  "Your account is already watching on all the screens it allows. Stop one of them, or wait a moment and try again.":
      "Il tuo account sta già guardando su tutti gli schermi consentiti. Fermane uno, oppure aspetta un momento e riprova.",
  "All of the server's provider connections are in use. Try again later, or watch a channel that's already playing.":
      "Tutte le connessioni del provider del server sono in uso. Riprova più tardi o guarda un canale già in riproduzione.",
  "A stream or recording with a higher priority took this connection.":
      "Uno stream o una registrazione con priorità più alta ha preso questa connessione.",
  "Your account on this server has expired.":
      "Il tuo account su questo server è scaduto.",
  "The server is still setting up this account. Try again in a few minutes.":
      "Il server sta ancora configurando questo account. Riprova tra qualche minuto.",
  "The stream session ended. Start the channel again.":
      "La sessione dello stream è terminata. Avvia di nuovo il canale.",
  "This source is in maintenance. Try again later.":
      "Questa fonte è in manutenzione. Riprova più tardi.",
  "Playing now on the server, ready to join (in Sources): {channels}":
      "In riproduzione sul server, pronti da raggiungere (in Fonti): {channels}",
  "Playing now on the server": "In riproduzione sul server",
  "Tuliprox didn't switch the source.": "Tuliprox non ha cambiato la fonte.",
  "Switch a channel's providers from the player's Sources":
      "Cambia i provider di un canale da Fonti nel player",
  "Add a playlist from this server": "Aggiungi una playlist da questo server",
  "Use an existing user": "Usa un utente esistente",
  "Pick a user, then type its password":
      "Scegli un utente, poi scrivi la sua password",
  "Create a user for this TV": "Crea un utente per questa TV",
  "A new user with 1 connection and a password VesperTV picks":
      "Un nuovo utente con 1 connessione e una password scelta da VesperTV",
  "This login can't manage the server's users.":
      "Questo accesso non può gestire gli utenti del server.",
  "Pick a user": "Scegli un utente",
  "Which playlist?": "Quale playlist?",
  "Create {user} on {playlist}?": "Creare {user} su {playlist}?",
  "1 connection, a password VesperTV picks. You can delete the user in the Tuliprox Web UI.":
      "1 connessione, una password scelta da VesperTV. Puoi eliminare l'utente nella Web UI di Tuliprox.",
  "Tuliprox didn't create the user (HTTP {code}).":
      "Tuliprox non ha creato l'utente (HTTP {code}).",
  "Tuliprox's first": "Prima Tuliprox",
  "Only Tuliprox's": "Solo Tuliprox",
  "The channel and the providers Tuliprox merged into it":
      "Il canale e i provider che Tuliprox vi ha unito",
  "Quality copies, fallbacks and other playlists, as without Tuliprox":
      "Copie di qualità, riserve e altre playlist, come senza Tuliprox",
  "Which streams Sources lists for a Tuliprox channel":
      "Quali stream Fonti mostra per un canale Tuliprox",
  // TV launcher "Live now in Sports" row (2026-11-21).
  "Live games on the TV home screen":
      "Partite in diretta nella schermata Home della TV",
  "Live now in Sports": "In diretta nello Sport",
  "A \"Live now in Sports\" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game's channel.":
      "Una riga «In diretta nello Sport» con le partite in corso nei tuoi campionati di Sports Trak trasmesse da uno dei tuoi canali. Una scheda riproduce il canale della partita.",
  // Update channel (2026-11-21).
  "Test build {version} is available":
      "Versione di prova {version} disponibile",
  "Update channel": "Canale di aggiornamento",
  "Stable": "Stabile",
  "Test builds": "Versioni di prova",
  "One tested update a week.": "Un aggiornamento testato a settimana.",
  "Fixes as soon as they are made, before the weekly update. A test build can have new bugs: send a log if something breaks.":
      "Le correzioni appena sono pronte, prima dell'aggiornamento settimanale. Una versione di prova può avere nuovi bug: invia un log se qualcosa non va.",
  "Player": "Lettore",
  "Player bar transparency": "Trasparenza della barra del lettore",
  "Options row transparency": "Trasparenza della riga delle opzioni",
  "The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear.":
      "La barra informazioni del canale in basso e la barra di film / episodi. 0% è opaco, 15% come prima, 100% è trasparente.",
  "The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear.":
      "La riga di pulsanti che si apre con Giù (Canali, Sottotitoli, Multiview...). 0% è opaco, 15% come prima, 100% è trasparente.",
  // Silo connector (2026-11-21).
  "Connect a media server": "Collega un server multimediale",
  "Jellyfin, Emby or Plex": "Jellyfin, Emby o Plex",
  "Connect Silo": "Collega Silo",
  "Sign in with a code on this screen, then pick a profile":
      "Accedi con un codice su questo schermo, poi scegli un profilo",
  "Sign in to your Silo server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server.":
      "Accedi al tuo server Silo: le sue librerie di film e serie TV compaiono nel Media Hub. I file vengono riprodotti così come sono salvati sul server.",
  "Couldn't find a Silo server at that address.":
      "Nessun server Silo trovato a quell'indirizzo.",
  "On your phone, scan the QR code, or open {url} and enter this code:":
      "Sul telefono, scansiona il codice QR oppure apri {url} e inserisci questo codice:",
  "Sign in with a password instead": "Accedi con una password",
  "Sign in with a code instead": "Accedi con un codice",
  "Sign-in was refused on the server.":
      "L'accesso è stato rifiutato sul server.",
  "Could not connect to Silo. Try again.":
      "Impossibile connettersi a Silo. Riprova.",
  "Too many tries. Try again in a few minutes.":
      "Troppi tentativi. Riprova tra qualche minuto.",
  "Choose a profile": "Scegli un profilo",
  "PIN for {name}": "PIN di {name}",
  "Wrong PIN.": "PIN errato.",
  "Sign in": "Accedi",
  "The server sign-in has expired. Connect the server again in Settings.":
      "L'accesso al server è scaduto. Ricollega il server in Impostazioni.",
  "The server can't play this file: {reason}":
      "Il server non può riprodurre questo file: {reason}",
  "The server can't play this file right now.":
      "Il server non può riprodurre questo file in questo momento.",
  // Apple TV touch surface (2026-11-21).
  "Touch surface": "Superficie touch",
  "How lightly a swipe on the Siri Remote moves the selection. This device only.":
      "Quanto basta uno scorrimento sul Siri Remote per spostare la selezione. Solo questo dispositivo.",
  "Less sensitive": "Meno sensibile",
  "Very sensitive": "Molto sensibile",
  // First launch > From another device (2026-11-22).
  "From another device": "Da un altro dispositivo",
  "Already use VesperTV on another device? Bring your playlists, favourites and settings here.":
      "Usi già VesperTV su un altro dispositivo? Porta qui le tue liste, i preferiti e le impostazioni.",
  "Both devices stay up to date. On the other device: Settings > Backup & devices > Sync > Link a device, then enter its code here.":
      "Entrambi i dispositivi restano aggiornati. Sull’altro dispositivo: Impostazioni > Backup e dispositivi > Sincronizzazione > Collega un dispositivo, poi inserisci qui il suo codice.",
  "Receive a transfer": "Ricevi un trasferimento",
  "Copies everything once. On the other device: Settings > Backup & devices > Transfer to another device > Send from this device.":
      "Copia tutto una volta sola. Sull’altro dispositivo: Impostazioni > Backup e dispositivi > Trasferisci su un altro dispositivo > Invia da questo dispositivo.",
  "Restore a backup": "Ripristina un backup",
  "From a backup file VesperTV saved":
      "Da un file di backup salvato da VesperTV",
  // Backup folder (iPhone / iPad) + iCloud backups (2026-11-22).
  "this Apple TV": "questa Apple TV",
  "Sign in to iCloud in this device's Settings to keep backups in iCloud.":
      "Accedi a iCloud nelle Impostazioni di questo dispositivo per tenere i backup in iCloud.",
  "iCloud is restricted on this device.":
      "iCloud è limitato su questo dispositivo.",
  "iCloud backups aren't available in this build yet.":
      "I backup su iCloud non sono ancora disponibili in questa versione.",
  "iCloud can't be reached right now. Try again later.":
      "iCloud non è raggiungibile al momento. Riprova più tardi.",
  "Your iCloud storage is full.": "Lo spazio di iCloud è pieno.",
  "Restore from iCloud": "Ripristina da iCloud",
  "Backups your iPhone, iPad or Apple TV saved to iCloud with this Apple ID. Each device keeps its newest one there.":
      "I backup che il tuo iPhone, iPad o Apple TV ha salvato su iCloud con questo ID Apple. Ogni dispositivo vi tiene il più recente.",
  "No backups in iCloud yet. On the other device: Settings > Backup & devices > Backup & restore > Also save to iCloud.":
      "Ancora nessun backup su iCloud. Sull’altro dispositivo: Impostazioni > Backup e dispositivi > Backup e ripristino > Salva anche su iCloud.",
  "Backup saved to {path}, but not to iCloud: {error}":
      "Backup salvato in {path}, ma non su iCloud: {error}",
  "Backup folder": "Cartella dei backup",
  "Backups now go to {name}.": "Ora i backup vanno in {name}.",
  "On this device. Choose iCloud Drive, OneDrive or a network share in Files instead.":
      "Su questo dispositivo. Scegli invece iCloud Drive, OneDrive o una condivisione di rete in File.",
  "Also save to iCloud": "Salva anche su iCloud",
  "Each backup also goes to your iCloud, so your other Apple devices (Apple TV too) can restore it. iCloud keeps the newest one from this device.":
      "Ogni backup va anche sul tuo iCloud, così gli altri dispositivi Apple (anche Apple TV) possono ripristinarlo. iCloud tiene il più recente di questo dispositivo.",
  "From a backup your iPhone, iPad or Apple TV saved to iCloud":
      "Da un backup che il tuo iPhone, iPad o Apple TV ha salvato su iCloud",
  "Switches the TV to the video's frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV's Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again.":
      "Porta il televisore alla frequenza fotogrammi del video quando inizia (50 Hz per i canali britannici ed europei, 24 Hz per i film), per un movimento fluido. Attiva anche Adatta frequenza fotogrammi in Impostazioni > Video e audio > Adatta contenuto dell’Apple TV (tvOS 17 o successivo). Lo schermo diventa nero per un secondo o due durante il cambio; i canali con la stessa frequenza non cambiano di nuovo.",
  "Frame rate": "Frequenza fotogrammi",
  "Sound out": "Audio in uscita",
  "Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV's home screen when VesperTV is in its top row (Top Shelf).":
      "Continua a guardare, nuovi episodi, la tua lista da guardare e i tuoi canali preferiti sopra la schermata Home dell’Apple TV quando VesperTV è nella riga in alto (Top Shelf).",
  "Rename group": "Rinomina gruppo",
  "You already have a group named {group}.":
      "Hai già un gruppo chiamato {group}.",
  "{group} now holds both groups. Hold OK on it > Use the provider's name to split them.":
      "{group} ora contiene entrambi i gruppi. Tieni premuto OK su di esso > Usa il nome del provider per separarli.",
  "{group} is now called {name}.": "{group} ora si chiama {name}.",
  "I could not find the group \"{title}\".":
      "Non ho trovato il gruppo «{title}».",
  "An AI app wants to rename your group {group} to {name}.":
      "Un’app di IA vuole rinominare il tuo gruppo {group} in {name}.",
  "No profile": "Nessun profilo",
  "Every profile": "Tutti i profili",
  "Only this profile ({name})": "Solo questo profilo ({name})",
  "Which profiles get it?": "Quali profili lo avranno?",
  "Only this profile": "Solo questo profilo",
  "This profile": "Questo profilo",
  "Already added, now also on for the profiles you picked: {names}":
      "Già aggiunti, ora attivi anche per i profili scelti: {names}",
  "Added, off for this profile": "Aggiunto, disattivato per questo profilo",
  "{name} was already added for other profiles. It is on for the profiles you picked now.":
      "{name} era già aggiunto per altri profili. Ora è attivo per i profili scelti.",
  "Always hidden on a Kids profile": "Sempre nascosto in un profilo bambini",
  "Groups named XXX, Adult, Porn or 18+ are always hidden on a Kids profile.":
      "I gruppi chiamati XXX, Adult, Porn o 18+ sono sempre nascosti in un profilo bambini.",
  "Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player's game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs.":
      "Spento, disattiva tutte le funzioni sport su questo dispositivo: la scheda, la Modalità Sport, le partite nella Home e nella schermata iniziale della TV, gli avvisi gol, i promemoria delle partite e le schede partita del player. Leghe, squadre e scelte restano salvate. Per nascondere solo la scheda, usa Impostazioni > Interfaccia > Schede.",
  "Allow {app} to install apps on the next screen, then come back and press this again.":
      "Consenti a {app} di installare app nella schermata successiva, poi torna qui e premi di nuovo.",
  "Downloading…": "Download in corso…",
  "A recording on the Tuliprox server failed.":
      "Una registrazione sul server Tuliprox non è riuscita.",
  "A recording on the Tuliprox server is ready.":
      "Una registrazione sul server Tuliprox è pronta.",
  "Another device on your account took over this stream.":
      "Un altro dispositivo del tuo account ha preso questo flusso.",
  "Channel {id}": "Canale {id}",
  "Delete from the server": "Elimina dal server",
  "Every {day} at {time}": "Ogni {day} alle {time}",
  "Not working right now · tried again in {n} s":
      "Non funziona ora · nuovo tentativo tra {n} s",
  "On the Tuliprox server": "Sul server Tuliprox",
  "On the Tuliprox server ({server})": "Sul server Tuliprox ({server})",
  "On your own connection now. Pick a source in Sources to switch just for you.":
      "Ora sei sulla tua connessione. Scegli una fonte in Fonti per cambiare solo per te.",
  "Only a .ts stream can get its own connection. This one plays as HLS.":
      "Solo un flusso .ts può avere una connessione propria. Questo è riprodotto come HLS.",
  "Record on the server": "Registra sul server",
  "Record weekly on the server": "Registra ogni settimana sul server",
  "Recording is switched off on this server.":
      "La registrazione è disattivata su questo server.",
  "Someone else is watching this channel on the server. Pick \"Your own connection\" in Sources first, then the source.":
      "Qualcun altro sta guardando questo canale sul server. Scegli prima «La tua connessione» in Fonti, poi la fonte.",
  "Stop it and cancel the ones coming up": "Interrompila e annulla le prossime",
  "Stop weekly recording": "Interrompi la registrazione settimanale",
  "Stopping": "Interruzione in corso",
  "The server didn't take the recording.":
      "Il server non ha accettato la registrazione.",
  "The server is already recording as many shows as you are allowed at that time.":
      "Il server sta già registrando tutti i programmi consentiti a quell'ora.",
  "The server is already recording this show.":
      "Il server sta già registrando questo programma.",
  "The server records {title} every week.":
      "Il server registrerà {title} ogni settimana.",
  "The server records {title}.": "Il server registrerà {title}.",
  "The server's disk is full.": "Il disco del server è pieno.",
  "This Tuliprox version can only record weekly. A one-time recording needs a newer Tuliprox.":
      "Questa versione di Tuliprox registra solo ogni settimana. Una registrazione singola richiede un Tuliprox più recente.",
  "This account may not record on the server.":
      "Questo account non può registrare sul server.",
  "This show has already ended or has no times in the guide.":
      "Questo programma è già finito o non ha orari nella guida.",
  "Tuliprox couldn't give this channel its own connection.":
      "Tuliprox non è riuscito a dare a questo canale una connessione propria.",
  "Tuliprox moved this channel to another of its sources.":
      "Tuliprox ha spostato questo canale su un'altra delle sue fonti.",
  "Tuliprox records it, even with this box off.":
      "Tuliprox lo registra, anche con questo box spento.",
  "Unstable": "Instabile",
  "Uses one more provider connection":
      "Usa una connessione del provider in più",
  "Waiting for a connection": "In attesa di una connessione",
  "Weekly": "Ogni settimana",
  "You have as many weekly recordings on the server as you are allowed.":
      "Hai già tutte le registrazioni settimanali consentite sul server.",
  "You're the only one watching it on the server: pick the source you want directly.":
      "Lo stai guardando solo tu sul server: scegli direttamente la fonte che vuoi.",
  "Your own connection": "La tua connessione",
  "Your recording space on the server is full.":
      "Il tuo spazio di registrazione sul server è pieno.",
  "{n} % reliable": "affidabile al {n} %",
  "{title} · every {day} at {time}": "{title} · ogni {day} alle {time}",
  "{used} of {cap} used on the server": "{used} di {cap} usati sul server",
  "{used} used on the server": "{used} usati sul server",
  "Delete from the network folder": "Elimina dalla cartella di rete",
  "Gone for every device that uses this folder.":
      "Sparisce per tutti i dispositivi che usano questa cartella.",
  "Delete {title} from the network folder?":
      "Eliminare {title} dalla cartella di rete?",
  "Keep it": "Tienilo",
  "Deleted from the network folder.": "Eliminato dalla cartella di rete.",
  "Couldn't delete it from the network folder.":
      "Impossibile eliminarlo dalla cartella di rete.",
  // Hold OK on a group > Colour… (2026-11-25).
  "Orange": "Arancione",
  "Purple": "Viola",
  "Pink": "Rosa",
  "No colour": "Nessun colore",
  "Colour…": "Colore…",
  "Group colour": "Colore del gruppo",
  // Sports Trak > Find games in hidden groups (2026-11-25).
  "Find games in hidden groups": "Cerca le partite nei gruppi nascosti",
  "Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.":
      "I canali delle partite possono venire anche dai gruppi in diretta che hai nascosto: un gruppo nascosto per tenere in ordine la TV porta ancora le sue partite. I canali nascosti uno per uno restano esclusi. Mai su un profilo Bambini. Salvato per questo spettatore.",
  // Settings > Appearance > Column lines (2026-11-25).
  "White": "Bianco",
  "Column lines": "Linee delle colonne",
  // Column lines > Transparent (2026-11-29).
  "Transparent": "Trasparente",
  "The colour of the lines between the columns and in the guide. Just for this profile.":
      "Il colore delle linee tra le colonne e nella guida. Solo per questo profilo.",
  // Settings > Appearance > Guide text (2026-12-11).
  "Guide text": "Testo della guida",
  "Theme match": "Come il tema",
  "The colour of the programme titles and channel names in the Timeline guide. Just for this profile.":
      "Il colore dei titoli dei programmi e dei nomi dei canali nella guida Timeline. Solo per questo profilo.",
  // Settings > Appearance > Now playing tag (2026-12-11).
  "Now playing tag": "Etichetta «In riproduzione»",
  "The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.":
      "Il colore dell’etichetta «In riproduzione» sul programma del canale in onda, nella guida Timeline. Solo per questo profilo.",
  "Back {seconds} s": "Indietro {seconds} s",
  "Ahead {seconds} s": "Avanti {seconds} s",
  "◀ Rewind": "◀ Indietro",
  "Skip buttons": "Pulsanti di salto",
  // Player > Speed (movies, episodes, recordings, catch-up).
  "Speed": "Velocità",
  "Playback speed": "Velocità di riproduzione",
  "Surround passthrough sends this sound to your receiver as it is, so the speed can't change. Turn it off in Settings > Playback to change speed.": "Il passthrough surround invia questo audio così com'è al ricevitore, quindi la velocità non può cambiare. Disattivalo in Impostazioni > Riproduzione per cambiare velocità.",
  "How far one press of the back / ahead buttons and the remote's Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.":
      "Di quanto salta una pressione dei pulsanti indietro / avanti e di Riavvolgi / Avanti veloce del telecomando, su film, episodi, catch-up e TV in diretta in pausa. Tenendoli premuti salta sempre di più.",
  "Pause & rewind live TV": "Pausa e riavvolgi la TV in diretta",
  "Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don't have it. Applies from the next channel.":
      "I canali in diretta tengono gli ultimi minuti su questo dispositivo mentre guardi, con la stessa connessione: Pausa ferma l'immagine, non lo stream, e Play riprende da dove eri. I pulsanti indietro / avanti e Riavvolgi si muovono al suo interno (un replay), LIVE torna al presente. Usa spazio di archiviazione mentre guardi (circa 2 GB per 30 minuti di un canale HD, cancellato al cambio canale); con poco spazio libero tiene circa 30 secondi in memoria. I canali in formato HLS (.m3u8) non lo hanno. Vale dal canale successivo.",
  "The update to {version} didn't install: this device still has the version above. Try again; if it fails again, free some storage or install it with the Downloader app.":
      "L'aggiornamento {version} non si è installato: questo dispositivo ha ancora la versione qui sopra. Riprova; se non riesce di nuovo, libera spazio o installalo con l'app Downloader.",
  "Episodes": "Episodi",
  "Up/Down: browse · Left/Right: season · OK: play · Back: close":
      "Su/Giù: sfoglia · Sinistra/Destra: stagione · OK: riproduci · Indietro: chiudi",
  "Up/Down: browse · OK: play · Back: close":
      "Su/Giù: sfoglia · OK: riproduci · Indietro: chiudi",
  "Select more groups…": "Seleziona altri gruppi…",
  "Colour for {count} groups": "Colore per {count} gruppi",
  "Choose a colour ({count})": "Scegli un colore ({count})",
  "OK: tick · Back: cancel · Right: choose the colour":
      "OK: seleziona · Indietro: annulla · Destra: scegli il colore",
  "My groups": "I miei gruppi",
  "Skip": "Salto",

  // Media Hub: a source that found torrent links only (no debrid service).

  // Trailers: YouTube's bot check refused this connection (a VPN).

  // Live group styles + the Favourites / History / Catch-up hold menu (2026-11-26).
  "Live styles…": "Stili animati…",
  "Live styles": "Stili animati",
  "Live style for {count} groups": "Stile animato per {count} gruppi",
  "Getting live styles…": "Recupero degli stili animati…",
  "Couldn't get the live styles. Check the connection and try again.":
      "Impossibile ottenere gli stili animati. Controlla la connessione e riprova.",
  "Seasonal": "Stagionali",
  "Fun": "Divertenti",
  "Clear favourites…": "Svuota preferiti…",
  "Delete watched history…": "Elimina cronologia…",

  // Your live styles (import your own, 2026-11-27).
  "Your live styles": "I tuoi stili animati",
  "Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….":
      "Sfondi animati per i gruppi fatti da te: aggiungili con un link o dal telefono, poi sceglili in Colore… > Stili animati….",
  "Scan this code with your phone camera and paste a link to your style file, or the style itself — it appears here for you to check and import.":
      "Inquadra questo codice con la fotocamera del telefono e incolla il link del tuo file di stile, o lo stile stesso: compare qui per controllarlo e importarlo.",
  "1 style imported. Hold OK on a group > Colour… > Live styles… to use it.":
      "1 stile importato. Tieni premuto OK su un gruppo > Colore… > Stili animati… per usarlo.",
  "{n} styles imported. Hold OK on a group > Colour… > Live styles… to use them.":
      "{n} stili importati. Tieni premuto OK su un gruppo > Colore… > Stili animati… per usarli.",
  "{n} left out: nothing this version can draw.":
      "{n} esclusi: niente che questa versione sappia disegnare.",
  "Could not download the style file ({error}).":
      "Impossibile scaricare il file di stile ({error}).",
  "This is too big for a style file.": "È troppo grande per un file di stile.",
  "No style in it can be drawn: check the shapes and motions it uses.":
      "Nessuno stile si può disegnare: controlla le forme e i movimenti usati.",
  "This is not a live style. Paste a link to a style file or the style itself.":
      "Questo non è uno stile animato. Incolla il link di un file di stile o lo stile stesso.",
  "It came from a link with {n} styles: they all go (the link would bring it back).":
      "Viene da un link con {n} stili: vengono tolti tutti (il link lo riporterebbe).",
  "Make your own moving backgrounds for groups and bring them in here: a link to a style file, or the style itself.":
      "Crea i tuoi sfondi animati per i gruppi e aggiungili qui: il link di un file di stile, o lo stile stesso.",
  "How to make one, with a starter file: {address}. An AI app connected to VesperTV can also make one for you.":
      "Come crearne uno, con un file di partenza: {address}. Anche un’app di IA collegata a VesperTV può crearlo per te.",
  "Link or style": "Link o stile",
  "No styles of your own yet.": "Ancora nessuno stile tuo.",
  "Your styles": "I tuoi stili",
  "OK on a style removes it.": "OK su uno stile lo rimuove.",
  "Your own styles…": "I tuoi stili…",
  // Trakt & Simkl: an account per profile; the phone's Connect window.
  "Connected as {name} ({profiles}) — press OK for options":
      "Connesso come {name} ({profiles}) — premi OK per le opzioni",
  "Each profile can have its own account: connect it while that profile is in use.":
      "Ogni profilo può avere il proprio account: collegalo mentre quel profilo è in uso.",
  "Use {name} ({profiles})": "Usa {name} ({profiles})",
  "Sign in with another account": "Accedi con un altro account",
  "Profiles: {profiles}": "Profili: {profiles}",
  "Use another account on this profile":
      "Usa un altro account su questo profilo",
  "Every profile that uses it is disconnected: {profiles}.":
      "Vengono disconnessi tutti i profili che lo usano: {profiles}.",
  "Copied":
      "Copiato",
  "Copy code":
      "Copia codice",
  "Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.":
      "Ancora niente sul server Tuliprox. Tieni premuto OK su un canale in diretta e scegli Registra sul server.",
  // Pause & rewind live TV on computers / iPhone / Apple TV (mpv).
  "Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.":
      "I canali in diretta tengono gli ultimi minuti su questo dispositivo mentre guardi a schermo intero, con la stessa connessione: Pausa ferma l'immagine, non lo stream, e Play riprende da dove eri. I pulsanti indietro / avanti si muovono al suo interno, LIVE torna al presente; con un telecomando, Su dai pulsanti raggiunge la linea del tempo (Sinistra / Destra, poi OK). Usa spazio di archiviazione mentre guardi: la copia cresce finché il canale è in onda (circa 3 GB all'ora per un canale HD) fino a {gb} GB su questo dispositivo, poi il canale si riapre in diretta per un attimo. Viene cancellata al cambio canale o allo stop. Vale dal canale successivo.",

  // Multiview presets (2026-11-28).
  "Presets": "Preset",
  "Multiview presets": "Preset Multiview",
  "Save these screens as a preset": "Salva questi schermi come preset",
  "No presets yet. Save the screens on show to bring them back in one step.":
      "Nessun preset. Salva gli schermi visibili per riaverli in un solo passaggio.",
  "Hold a preset to rename, replace or delete it":
      "Tieni premuto un preset per rinominarlo, sostituirlo o eliminarlo",
  "Replace with these screens": "Sostituisci con questi schermi",
  "Rename preset": "Rinomina preset",
  "Preset name": "Nome del preset",
  "Saved as a preset: {name}": "Salvato come preset: {name}",
  "Replace which preset?": "Quale preset sostituire?",
  "You can keep 5 presets. Pick the one these screens replace.":
      "Puoi tenere 5 preset. Scegli quello che questi schermi sostituiscono.",
  "{n} of this preset's channels weren't found":
      "{n} canali di questo preset non trovati",
  "This preset's channels weren't found": "Canali di questo preset non trovati",
  "1 screen": "1 schermo",
  "{n} screens": "{n} schermi",
  // Search: one result per movie / show, its copies in "Choose a source".
  "Choose a source · {n} available":
      "Scegli una fonte · {n} disponibili",
  // Subtitle style (2026-11-29).
  "Subtitle style":
      "Stile sottotitoli",
  "Subtitle background":
      "Sfondo sottotitoli",
  "Subtitle colour":
      "Colore sottotitoli",
  "Subtitle font":
      "Carattere sottotitoli",
  "Black box":
      "Riquadro nero",
  "Faded box":
      "Riquadro sfumato",
  "Outline only":
      "Solo contorno",
  "Shadow only":
      "Solo ombra",
  "Serif":
      "Con grazie",
  "Monospace":
      "Monospaziato",
  "Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player's Subtitles menu.":
      "Sottotitoli di testo e sottotitoli per non udenti, su questo dispositivo. I sottotitoli a immagine (DVB, PGS) mantengono il loro aspetto. Anche nel menu Sottotitoli del lettore.",
  // Media Hub: Search again (Discord, 2026-11-27).
  "Search again":
      "Cerca di nuovo",
  "Slow add-ons often answer the second time.":
      "I componenti aggiuntivi lenti spesso rispondono la seconda volta.",
  "OK: search again · Back: close":
      "OK: cerca di nuovo · Indietro: chiudi",
  // Open by itself (Settings > Startup, 2026-11-27).
  "Open by itself":
      "Apertura automatica",
  "Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.":
      "Apre {app} all'avvio del box, o anche quando esce dallo standby. Si apre come al solito: Apri su e Riprendi l'ultimo canale decidono dove.",
  "When the box starts":
      "All'avvio del box",
  "After a restart or a power cut.":
      "Dopo un riavvio o un'interruzione di corrente.",
  "When the box starts or wakes up":
      "All'avvio o all'uscita dallo standby",
  "Waking up needs the free remote buttons add-on.":
      "L'uscita dallo standby richiede il componente gratuito dei tasti del telecomando.",
  "Done: {app} opens by itself when the box starts or wakes up.":
      "Fatto: {app} si apre da solo all'avvio del box o all'uscita dallo standby.",
  "Done: {app} opens by itself when the box starts.":
      "Fatto: {app} si apre da solo all'avvio del box.",
  "Waking up needs the add-on":
      "L'uscita dallo standby richiede il componente",
  "Android doesn't tell a sleeping app that the box woke up. The free \"{name}\" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android's Accessibility settings.":
      "Android non avvisa un'app addormentata che il box si è svegliato. Il componente gratuito “{name}” invece sì: apre {app} quando il box si sveglia o si avvia. Installalo, poi attivalo nelle impostazioni di accessibilità di Android.",
  "Install the add-on":
      "Installa il componente",
  "Update the add-on":
      "Aggiorna il componente",
  "This needs the newest \"{name}\" add-on: it opens {app} when the box wakes up or starts.":
      "Serve l'ultima versione del componente “{name}”: apre {app} quando il box si sveglia o si avvia.",
  "Turn on the add-on":
      "Attiva il componente",
  "Turn on \"{name}\" in Android's Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.":
      "Attiva “{name}” nelle impostazioni di accessibilità di Android. Se Android dice che è un'impostazione con restrizioni, consenti prima le impostazioni con restrizioni nelle sue info app. Tasti del telecomando ha entrambe le cose.",
  "Open Remote buttons":
      "Apri Tasti del telecomando",
  "Allow Display over other apps":
      "Consenti Mostra sopra altre app",
  "To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.":
      "Per aprirsi da solo dopo un riavvio, Android deve consentire a {app} di mostrarsi sopra altre app: attivalo per {app} nella schermata successiva. Il componente gratuito dei tasti del telecomando può aprirlo al suo posto.",
  "Open the setting":
      "Apri l'impostazione",
  "One more step":
      "Ancora un passo",
  "This box hides Android's Display over other apps page. The free \"{name}\" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.":
      "Questo box nasconde la pagina Android “Mostra sopra altre app”. Il componente gratuito “{name}” apre {app} al suo posto: Impostazioni > Backup e dispositivi > Tasti del telecomando.",
  // Settings > Sync > Devices on this sync (2026-11-29).
  "Devices on this sync":
      "Dispositivi di questa sincronizzazione",
  "{used} of {max} places used. A device unused for 30 days frees its place on its own.":
      "{used} posti usati su {max}. Un dispositivo inutilizzato per 30 giorni libera il suo posto da solo.",
  "Remove one to make room for this device.":
      "Rimuovine uno per fare spazio a questo dispositivo.",
  "A device without a name":
      "Un dispositivo senza nome",
  "Its name shows once it has VesperTV 1.0.74 or newer.":
      "Il nome appare quando avrà VesperTV 1.0.74 o successivo.",
  "Remove {name}":
      "Rimuovi {name}",
  "It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.":
      "Smette di sincronizzare e il suo posto si libera. Ciò che contiene resta lì. Per sincronizzarlo di nuovo, collegalo con un nuovo codice.",
  "Another device removed this one from the sync. Link it again to sync.":
      "Un altro dispositivo ha rimosso questo dalla sincronizzazione. Collegalo di nuovo per sincronizzare.",
  "Last synced: {time}":
      "Ultima sincronizzazione: {time}",
  // Settings > Appearance > Look > Main tabs (2026-11-29).
  "Main tabs":
      "Schede principali",
  "Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile.":
      "Dove stanno le schede principali: la colonna a sinistra o una pillola in alto (Impostazioni, Agg. contenuti, Vesper AI ed Esci sono nel suo Altro). La pillola può restare visibile o nascondersi mentre navighi: Su la fa tornare. Solo per questo profilo.",
  "Left column":
      "Colonna a sinistra",
  "Top pill":
      "Pillola in alto",
  "Top pill, slides away":
      "Pillola in alto, si nasconde",
  // Group Management > Use your phone.
  "Use your phone":
      "Usa il telefono",
  "Sort the groups on your phone":
      "Ordina i gruppi sul telefono",
  "Choose on your phone":
      "Scegli sul telefono",
  "Scan the code with your phone: the playlist editor opens on these groups (Live TV, Movies and TV Shows at the top). Hide, show and move them, then press Save groups there: they change here at once.":
      "Inquadra il codice con il telefono: l'editor della playlist si apre su questi gruppi (Live TV, Movies e TV Shows in alto). Nascondili, mostrali e spostali, poi premi Save groups: cambiano qui subito.",
  "When you are done, press Confirm here to save the playlist and download the groups you kept.":
      "Quando hai finito, premi Conferma qui per salvare la playlist e scaricare i gruppi che hai tenuto.",
  "Same Wi-Fi or network as this device. The phone stays connected until you leave Group Management.":
      "Stessa rete Wi-Fi o rete di questo dispositivo. Il telefono resta collegato finché non esci da Gestione gruppi.",
  // Settings > Faster downloads: any file that comes in slower than it plays (2026-11-29).
  "Unlimited": "Illimitate",
  "Faster downloads: Media Hub":
      "Download più veloci: Media Hub",
  "Movies and episodes from your Media Hub sources load over up to 3 connections at once when one connection is slower than they play, so a slow server doesn't freeze the picture.":
      "Film ed episodi delle tue fonti Media Hub si caricano con fino a 3 connessioni insieme quando una sola è più lenta della riproduzione, così un server lento non blocca l'immagine.",
  "Your provider allows 1 connection. A second one would cut the movie, so this stays off.":
      "Il tuo provider consente 1 connessione. Una seconda interromperebbe il film, quindi resta disattivato.",
  "A heavy movie can take up to {n} of your provider's connections at once. If someone else uses the same account, a stream can be cut.":
      "Un film pesante può occupare fino a {n} connessioni del tuo provider insieme. Se qualcun altro usa lo stesso account, uno stream può interrompersi.",
  "VesperTV can't see how many connections your provider allows. Only turn it on if it allows more than one.":
      "VesperTV non può vedere quante connessioni consente il tuo provider. Attivalo solo se ne consente più di una.",
  "Stays on 1 connection: {names}.":
      "Resta su 1 connessione: {names}.",
  "Off for {names}: 1 connection":
      "Disattivato per {names}: 1 connessione",
  "Faster downloads: IPTV":
      "Download più veloci: IPTV",
  "Big movies and episodes from your playlists load over up to 3 connections at once. Only turn it on if your provider allows more than one connection: with one, it cuts the movie.":
      "Film ed episodi grandi delle tue playlist si caricano con fino a 3 connessioni insieme. Attivalo solo se il tuo provider consente più di una connessione: con una sola, interrompe il film.",
  // Data pool overlay (Settings > Advanced).
  "Data pool overlay":
      "Sovrapposizione del Data pool",
  "Download speed and stream numbers in a corner":
      "Velocità di download e dati dello stream in un angolo",
  "Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.":
      "Tiene le righe che spunti qui sotto in un angolo del lettore mentre è in riproduzione un canale, un film o un episodio: la velocità reale con cui il tuo provider invia lo stream, quanto serve allo stream, i dati usati e il buffer. Quando la velocità di download resta sotto quanto serve allo stream diventa ambra: il provider o la connessione è troppo lento per quello stream e si fermerà a caricare.",
  "Overlay corner":
      "Angolo della sovrapposizione",
  "Top left":
      "In alto a sinistra",
  "Top right":
      "In alto a destra",
  "Bottom left":
      "In basso a sinistra",
  "Bottom right":
      "In basso a destra",
  "Overlay transparency":
      "Trasparenza della sovrapposizione",
  "How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.":
      "Quanto dell'immagine si vede attraverso lo sfondo della sovrapposizione. 100 %: solo il testo, con un'ombra.",
  "Download speed":
      "Velocità di download",
  "How fast the provider sends it (last 5 s)":
      "Quanto velocemente lo invia il provider (ultimi 5 s)",
  "Bitrate":
      "Bitrate",
  "The bitrate the stream plays at":
      "Il bitrate a cui viene riprodotto lo stream",
  "Data used":
      "Dati usati",
  "Downloaded since the stream started":
      "Scaricato dall'inizio dello stream",
  "Seconds of video ready ahead":
      "Secondi di video pronti in anticipo",
  "Resolution, frame rate and codec":
      "Risoluzione, frame rate e codec",
  "Codec and channels":
      "Codec e canali",
  "Frames the device could not show in time":
      "Fotogrammi che il dispositivo non è riuscito a mostrare in tempo",
  "Reconnects":
      "Riconnessioni",
  "Dropped connections the player opened again":
      "Connessioni cadute che il lettore ha riaperto",
  "A line of the Data pool overlay.":
      "Una riga della sovrapposizione del Data pool.",
  "{count} connections":
      "{count} connessioni",
  "buffer full":
      "buffer pieno",
  "(file average)":
      "(media del file)",
  "(declared)":
      "(dichiarato)",
  // Data pool overlay: the player's button + size.
  "Hide overlay":
      "Nascondi sovrapposizione",
  "Show overlay":
      "Mostra sovrapposizione",
  "While it is on, the player has a Hide overlay / Show overlay button.":
      "Quando è attiva, il lettore ha un pulsante Nascondi / Mostra sovrapposizione.",
  "Overlay size":
      "Dimensione della sovrapposizione",
  "How big the overlay's text is: 100 % is the usual size.":
      "La dimensione del testo della sovrapposizione: 100 % è quella abituale.",
  "Show / hide the Data pool overlay":
      "Mostra / nascondi la sovrapposizione del Data pool",
  // Media Hub > Movies > What's New (digital releases).
  "Movies out on digital in the last 30 days":
      "Film usciti in digitale negli ultimi 30 giorni",
  // What's New spotlight (Media Hub / Home).
  "TV Show":
      "Serie TV",
  "New series":
      "Nuova serie",
  "New season {n}":
      "Nuova stagione {n}",
  "More info":
      "Altre info",
  "What's New on Home":
      "Novità sulla Home",
  "A slideshow of new movies and shows":
      "Una presentazione di nuovi film e serie",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons.":
      "La presentazione Novità del Media Hub in cima alla Home: film appena usciti in digitale (noleggio, acquisto o streaming) e serie con una nuova stagione, i più visti prima. Riproduci o Altre info su ognuno; si riproducono con i tuoi add-on di stream del Media Hub.",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.":
      "La presentazione Novità del Media Hub in cima alla Home: film appena usciti in digitale (noleggio, acquisto o streaming) e serie con una nuova stagione, i più visti prima. Riproduci o Altre info su ognuno; si riproducono dal tuo server multimediale.",
  // Select… > Hide + the History group switch.
  "History group":
      "Gruppo Cronologia",
  "The TV tab's History row (the channels you watched last). Each profile has its own.":
      "La riga Cronologia della scheda TV (gli ultimi canali guardati). Ogni profilo ha la sua.",
  "Hide History group":
      "Nascondi il gruppo Cronologia",
  "Hide these channels":
      "Nascondi questi canali",
  "{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels":
      "{count} nascosti: li ritrovi in Impostazioni > Gestione liste > Canali nascosti",
  // Catch-up picked again in the guide: where it was left.
  "Resumed at {time}": "Ripreso dalle {time}",
  // Free guides by country (epgshare01).
  "Up to {count} extra guides per playlist.":
      "Fino a {count} guide aggiuntive per lista.",
  "Remove this guide from the playlist? The channels it filled go back to no guide.":
      "Rimuovere questa guida dalla lista? I canali che riempiva tornano senza guida.",
  "Free guides by country":
      "Guide gratuite per paese",
  "The list of free guides did not answer. Try again later.":
      "L'elenco delle guide gratuite non risponde. Riprova più tardi.",
  "Reading the list of free guides…":
      "Lettura dell'elenco delle guide gratuite…",
  "Added":
      "Aggiunta",
  "{count} channels without a guide":
      "{count} canali senza guida",
  "Fill the channels that have no guide with free guides from {site}, a free site run on donations. VesperTV links your channels to their channels by name. A guide only fills the channels no earlier guide fills.":
      "Riempi i canali senza guida con guide gratuite di {site}, un sito gratuito sostenuto da donazioni. VesperTV collega i tuoi canali ai loro in base al nome. Una guida riempie solo i canali che nessuna guida precedente riempie.",
  "Add the ticked guides ({count})":
      "Aggiungi le guide selezionate ({count})",
  "Suggested for this playlist":
      "Consigliate per questa lista",
  "Added to this playlist":
      "Aggiunte a questa lista",
  "Networks and sports":
      "Reti e sport",
  "Linking your channels…":
      "Collegamento dei tuoi canali…",
  "Loading the programmes…":
      "Caricamento dei programmi…",
  "Downloading the guides…":
      "Download delle guide…",
  "This can take a few minutes. You can leave this page: it carries on.":
      "Può richiedere qualche minuto. Puoi lasciare questa pagina: continua da solo.",
  "Adding the guides did not work: {error}":
      "Aggiunta delle guide non riuscita: {error}",
  "No channel was linked: the names in these guides did not match your channels.":
      "Nessun canale collegato: i nomi in queste guide non corrispondono ai tuoi canali.",
  "{count} channels now have a guide.":
      "{count} canali ora hanno una guida.",
  "{count} more might be a match: link them yourself in EPG Matching (the next tab).":
      "Altri {count} potrebbero corrispondere: collegali tu in Abbin. guida (la scheda successiva).",
  "Not downloaded: {names}. They are tried again at the next guide update.":
      "Non scaricate: {names}. Nuovo tentativo al prossimo aggiornamento della guida.",
  "An AI app wants to add {count} free guides.":
      "Un'app di IA vuole aggiungere {count} guide gratuite.",
  "An AI app wants to remove {count} free guides.":
      "Un'app di IA vuole rimuovere {count} guide gratuite.",
  "Your provider refused this channel: too many connections on this account. Still trying to reconnect...":
      "Il tuo provider ha rifiutato questo canale: troppe connessioni su questo account. Sto ancora provando a riconnettermi...",
  "Your provider refused this channel (HTTP {code}). The account may be in use on another device, expired or blocked. Still trying to reconnect...":
      "Il tuo provider ha rifiutato questo canale (HTTP {code}). L'account potrebbe essere in uso su un altro dispositivo, scaduto o bloccato. Sto ancora provando a riconnettermi...",
  "Your provider doesn't have this channel any more (HTTP {code}). Still trying to reconnect...":
      "Il tuo provider non ha più questo canale (HTTP {code}). Sto ancora provando a riconnettermi...",
  // Speed test (2026-11-30).
  "Speed test":
      "Test di velocità",
  "How fast your internet and your provider are":
      "Quanto sono veloci la tua connessione e il tuo provider",
  "Tests this device's internet, then your provider on one of your live channels. Whatever is playing stops during the test.":
      "Prova la connessione internet di questo dispositivo, poi il tuo provider su uno dei tuoi canali in diretta. Ciò che è in riproduzione si ferma durante il test.",
  "See how fast this device's internet is, and how fast your provider sends one of your channels.":
      "Scopri quanto è veloce la connessione internet di questo dispositivo e quanto velocemente il tuo provider invia uno dei tuoi canali.",
  "Whatever is playing stops during the test. The internet part uses Cloudflare's free speed test: about 10 seconds, up to 300 MB on a fast line.":
      "Ciò che è in riproduzione si ferma durante il test. La parte internet usa il test di velocità gratuito di Cloudflare: circa 10 secondi, fino a 300 MB su una linea veloce.",
  "Start the test":
      "Avvia il test",
  "Test again":
      "Ripeti il test",
  "Channel: {name}":
      "Canale: {name}",
  "Choose the channel to test":
      "Scegli il canale da provare",
  "Play a live channel once to test your provider too.":
      "Guarda un canale in diretta una volta per provare anche il tuo provider.",
  "Testing the internet...":
      "Test della connessione...",
  "Testing {name}...":
      "Test di {name}...",
  "Internet":
      "Internet",
  "Ping {n} ms":
      "Ping {n} ms",
  "Enough for 4K":
      "Sufficiente per il 4K",
  "Enough for HD, not 4K":
      "Sufficiente per l'HD, non per il 4K",
  "Enough for SD only":
      "Sufficiente solo per l'SD",
  "Too slow for most channels":
      "Troppo lenta per la maggior parte dei canali",
  "Your provider":
      "Il tuo provider",
  "Keeps up: this channel comes in faster than it plays.":
      "Tiene il passo: questo canale arriva più velocemente di quanto si riproduce.",
  "Just keeps up: a busy moment could make it buffer.":
      "Tiene il passo a fatica: un momento di carico potrebbe farlo bufferizzare.",
  "Too slow: this channel comes in slower than it plays, so it will buffer.":
      "Troppo lento: questo canale arriva più lentamente di quanto si riproduce, quindi andrà in buffering.",
  "Needs {need} Mbit/s, came in at {got} Mbit/s":
      "Richiede {need} Mbit/s, è arrivato a {got} Mbit/s",
  "Came in at {n} Mbit/s. VesperTV can't tell what this channel needs (not MPEG-TS or HLS).":
      "Arrivato a {n} Mbit/s. VesperTV non può sapere di cosa ha bisogno questo canale (non è MPEG-TS né HLS).",
  "Started in {s} s":
      "Partito in {s} s",
  "The provider refused the channel (HTTP {code}). If your subscription allows one connection, make sure nothing else is playing on it.":
      "Il provider ha rifiutato il canale (HTTP {code}). Se il tuo abbonamento consente una sola connessione, assicurati che non ci sia altro in riproduzione.",
  "The provider answered but sent no picture.":
      "Il provider ha risposto ma non ha inviato immagini.",
  "The provider didn't answer.":
      "Il provider non ha risposto.",
  "Skipped: a recording is using your provider connection.":
      "Saltato: una registrazione sta usando la connessione del tuo provider.",
  "Couldn't reach the speed test server. Check the internet connection.":
      "Impossibile raggiungere il server del test di velocità. Controlla la connessione internet.",
  "All good: your internet and your provider keep up with this channel.":
      "Tutto bene: la tua connessione e il tuo provider tengono il passo con questo canale.",
  "Your internet is fast enough: the slow part is your provider (or the way to its server).":
      "La tua connessione è abbastanza veloce: la parte lenta è il tuo provider (o il percorso fino al suo server).",
  "Your internet is too slow for this channel.":
      "La tua connessione è troppo lenta per questo canale.",
  "Cloudflare's speed test is pausing this connection after too many tests. Try again in {n} min.":
      "Il test di velocità di Cloudflare sta mettendo in pausa questa connessione dopo troppi test. Riprova tra {n} min.",
  "Media Hub rows": "Righe del Media Hub",
  "Your categories": "Le tue categorie",
  "No trailer found for this title.":
      "Nessun trailer trovato per questo titolo.",
  "On digital {date}": "In digitale dal {date}",
  // What's New slideshow switch (Media Hub, phones too).
  "What's New slideshow":
      "Presentazione Novità",
  "The slideshow of new movies and shows at the top of the Media Hub's Movies and TV Shows. Off: they open on their rows.":
      "La presentazione di nuovi film e serie in cima a Film e Serie TV nel Media Hub. Disattivata: si aprono sulle loro righe.",
  // Sync on your own Tuliprox (Tuliprox 3.3.215+).
  "Couldn't reach your Tuliprox server ({host}). Check this device's internet connection and try again.":
      "Impossibile raggiungere il tuo server Tuliprox ({host}). Controlla la connessione Internet di questo dispositivo e riprova.",
  "Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV's server, or ask the server's owner to turn it on again.":
      "Il tuo server Tuliprox ({host}) ha disattivato la sincronizzazione Vesper per questo utente della playlist. Riporta la sincronizzazione sul server di VesperTV, oppure chiedi al proprietario del server di riattivarla.",
  "Your Tuliprox server ({host}) refused the playlist's sign-in. Check the playlist's user name and password, or move the sync back to VesperTV's server.":
      "Il tuo server Tuliprox ({host}) ha rifiutato l'accesso della playlist. Controlla nome utente e password della playlist, oppure riporta la sincronizzazione sul server di VesperTV.",
  "Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV's server.":
      "Il tuo server Tuliprox ({host}) non ha più spazio per la sincronizzazione. Libera spazio sul server, oppure riporta la sincronizzazione sul server di VesperTV.",
  "Kept on VesperTV's server (up to {max} devices).":
      "Conservata sul server di VesperTV (fino a {max} dispositivi).",
  "Kept on your Tuliprox server ({host}), no device limit.":
      "Conservata sul tuo server Tuliprox ({host}), senza limite di dispositivi.",
  "Move the sync back to VesperTV's server":
      "Riporta la sincronizzazione sul server di VesperTV",
  "Move the sync to your Tuliprox server":
      "Sposta la sincronizzazione sul tuo server Tuliprox",
  "VesperTV's server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.":
      "Il server di VesperTV accetta fino a {max} dispositivi. I tuoi dispositivi seguono alla prossima sincronizzazione; oltre {max}, un dispositivo smette di sincronizzarsi finché non ne viene rimosso un altro.",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can't read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they're updated.":
      "I tuoi dispositivi seguono alla prossima sincronizzazione, senza limite di dispositivi. Tutto continua a sincronizzarsi: ogni playlist, Tuliprox o no. Il tuo Tuliprox ({host}) conserva solo i dati sigillati: non può leggerli. I dispositivi con VesperTV 1.0.74 o precedente restano sulla vecchia copia finché non vengono aggiornati.",
  "Where should the sync live?":
      "Dove tenere la sincronizzazione?",
  "Your Tuliprox server":
      "Il tuo server Tuliprox",
  "{host} · no device limit. It stores your data sealed: it can't read it.":
      "{host} · senza limite di dispositivi. Conserva i tuoi dati sigillati: non può leggerli.",
  "VesperTV's server":
      "Il server di VesperTV",
  "Up to {max} devices.":
      "Fino a {max} dispositivi.",
  "{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.":
      "{used} dispositivi in questa sincronizzazione. Il tuo server Tuliprox non ha limite di dispositivi. Un dispositivo inutilizzato per 30 giorni esce da solo.",
  // Network folder on Apple TV / iPhone (2026-12-01).
  "Watch what another device records or downloads to a shared folder":
      "Guarda ciò che un altro dispositivo registra o scarica in una cartella condivisa",
  "No folder with that name in the shared folder":
      "Nessuna cartella con quel nome nella cartella condivisa",
  "This computer only accepts SMB 3, which VesperTV can't use on this device yet":
      "Questo computer accetta solo SMB 3, che VesperTV non può ancora usare su questo dispositivo",
  "Saved. Its videos show in Recordings.":
      "Salvato. I suoi video compaiono in Registrazioni.",
  "Watch what another VesperTV device (an Android box) records or downloads to a shared folder on a computer or NAS. Use the same folder, user name and password as on that device.":
      "Guarda ciò che un altro dispositivo VesperTV (un box Android) registra o scarica in una cartella condivisa su un computer o un NAS. Usa la stessa cartella, lo stesso nome utente e la stessa password di quel dispositivo.",
  "The user name and password stay on this device. The videos show in Recordings > On the network folder.":
      "Il nome utente e la password restano su questo dispositivo. I video compaiono in Registrazioni > Nella cartella di rete.",
  "Folder inside it":
      "Cartella al suo interno",

  // Media Hub usenet streams (UsenetStreams).
  // Data pool: Rebuffers (GitHub #32).
  "Rebuffers": "Interruzioni buffer",
  "Times the picture stopped to buffer on this channel, and for how long":
      "Volte in cui l'immagine si è fermata per il buffering su questo canale, e per quanto tempo",
  "On this profile only ({name}). Each profile has its own switch; off on every profile frees the account's stream slot.":
      "Solo su questo profilo ({name}). Ogni profilo ha il suo interruttore; disattivata su tutti i profili, libera la connessione dell'account.",
  "This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.":
      "Questa lista è disattivata per questo profilo: attivala in Impostazioni > Gestione liste per guardare.",
  // Settings > Appearance > Live TV > Your provider's channel numbers.
  "Your provider's channel numbers": "Numeri dei canali del tuo fornitore",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote's number keys to change channel. A playlist without numbers counts its rows.":
      "I numeri che il tuo fornitore o server (come Tuliprox o Dispatcharr) dà ai suoi canali, o i tuoi dall'Editor playlist, nella guida. Digitane uno con i tasti numerici del telecomando per cambiare canale. Una lista senza numeri conta le sue righe.",
  "No channel {n}": "Nessun canale {n}",
  // Catch-up group: the day button beside the guide's search button.
  "Go to a day": "Vai a un giorno",
  "{day}: pick a time": "{day}: scegli un orario",
  // Radio screen (a channel with sound and no picture).
  "Radio": "Radio",
  // Sync on a Dispatcharr (2026-12-02).
  "Couldn't reach your Dispatcharr server ({host}). Check this device's internet connection and try again.":
      "Impossibile raggiungere il tuo server Dispatcharr ({host}). Controlla la connessione Internet di questo dispositivo e riprova.",
  "Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV's server.":
      "Il tuo server Dispatcharr ({host}) non ha uno spazio per i dati delle app: serve Dispatcharr 0.33 o più recente. Aggiorna Dispatcharr, oppure tieni la sincronizzazione sul server di VesperTV.",
  "Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV's server, then move it to Dispatcharr again.":
      "Il tuo server Dispatcharr ({host}) ha rifiutato l'accesso che VesperTV conserva per la sincronizzazione. Riporta la sincronizzazione sul server di VesperTV, poi spostala di nuovo su Dispatcharr.",
  "Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app's data in Dispatcharr (Users, App Data), or keep the sync on VesperTV's server.":
      "Il tuo utente Dispatcharr su {host} non ha più spazio per i dati delle app ({size} necessari, {limit} liberi). Cancella i dati di un'altra app in Dispatcharr (Utenti, App Data), oppure tieni la sincronizzazione sul server di VesperTV.",
  "Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV's server. Dispatcharr's admin may be able to raise the limit.":
      "La tua sincronizzazione occupa {size} e il tuo server Dispatcharr ({host}) conserva fino a {limit} per app. Resta sul server di VesperTV. L'amministratore di Dispatcharr potrebbe alzare il limite.",
  "Move the sync to your Dispatcharr server":
      "Sposta la sincronizzazione sul tuo server Dispatcharr",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can't read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV's server on its own. Devices on an older VesperTV stay on the old copy until they're updated.":
      "I tuoi dispositivi la seguono alla prossima sincronizzazione, senza limite di dispositivi. Tutto continua a sincronizzarsi: ogni playlist. Il tuo Dispatcharr ({host}) conserva solo i dati sigillati nei suoi dati delle app: non può leggerli. Dispatcharr conserva una quantità limitata per app (128 KB se il suo amministratore non l'ha alzata): se la sincronizzazione la supera, torna da sola sul server di VesperTV. I dispositivi con un VesperTV più vecchio restano sulla copia precedente finché non vengono aggiornati.",
  "Kept on your Dispatcharr server ({host}), no device limit.":
      "Conservata sul tuo server Dispatcharr ({host}), senza limite di dispositivi.",
  "The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV's server. Your devices follow at their next sync.":
      "La sincronizzazione ha superato quanto il tuo server Dispatcharr ({host}) conserva per una app ({limit}), quindi è tornata sul server di VesperTV. I tuoi dispositivi la seguono alla prossima sincronizzazione.",
  "{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.":
      "{used} dispositivi in questa sincronizzazione. Il tuo server Dispatcharr non ha limite di dispositivi. Ogni dispositivo mostra quando ha inviato l'ultima modifica.",
  "Your Dispatcharr server ({host}) doesn't let this device's network in (Dispatcharr's Network Access settings). Allow it there, or keep the sync on VesperTV's server.":
      "Il tuo server Dispatcharr ({host}) non lascia entrare la rete di questo dispositivo (impostazioni Network Access di Dispatcharr). Consentila lì, oppure tieni la sincronizzazione sul server di VesperTV.",
  // Settings > Playback > Live TV > Connection check (2026-12-02).
  "Connection check":
      "Controllo connessioni",
  "Before a live channel opens, VesperTV asks your provider how many of the account's connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.":
      "Prima che un canale in diretta si apra, VesperTV chiede al tuo fornitore quante connessioni dell'account sono in uso. Quando l'account è pieno (un'altra TV, uno schermo del Multiview), lo stesso canale viene riprodotto da un'altra delle tue playlist invece di interrompere l'altro flusso. Solo playlist Xtream, per i canali che anche un'altra playlist ha. Questi canali possono metterci un attimo in più a partire.",
  "{full} is full ({active} of {max} in use): playing from {other}":
      "{full} è pieno ({active} di {max} in uso): riproduzione da {other}",
  "In use now":
      "In uso ora",
  "{active} of {max}":
      "{active} di {max}",
  "{active} (no limit)":
      "{active} (senza limite)",
  // Playlist selector: connections in use (2026-12-02).
  "{active} of {max} connections in use":
      "{active} di {max} connessioni in uso",
  "{active} connections in use (no limit)":
      "{active} connessioni in uso (senza limite)",
  // Search: Row / List per category (2026-12-02).
  "Row": "Riga",
  "List": "Elenco",
  "Grid": "Griglia",
  "Showing {shown} of {total}: type more to narrow it down": "Mostrati {shown} di {total}: scrivi di più per restringere",
  // Apple TV / App Store builds: What's New + channel numbers help (2026-12-02).
  "New digital releases of movies and shows in the Media Hub. They play from your own media server.":
      "Le nuove uscite digitali di film e serie nel Media Hub. Si riproducono dal tuo server multimediale.",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.":
      "I numeri che il tuo fornitore o server (come Tuliprox o Dispatcharr) dà ai suoi canali, o i tuoi dall'Editor playlist, nella guida. Una lista senza numeri conta le sue righe.",
  // Settings > Playback > Player app, Open in external player (2026-12-03).
  "Player app": "App di riproduzione",
  "The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android's list. Once one is chosen, the player's options row has an External player button.":
      "L'app che apre gli stream con Apri nel lettore esterno (tieni premuto OK su un canale, un film o un episodio): una di questo dispositivo che apre i link video (installa VLC, MX Player... per vederla qui), oppure Chiedi ogni volta per l'elenco di Android. Una volta scelta, la riga delle opzioni del lettore ha un pulsante Lettore esterno.",
  "Ask each time": "Chiedi ogni volta",
  "Not set": "Non scelta",
  "Open in the external player automatically":
      "Apri automaticamente nel lettore esterno",
  "Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player's External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV's player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV's own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don't work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.":
      "Disattivato: solo gli stream che scegli si aprono nell'app di riproduzione (Apri nel lettore esterno tenendo premuto OK, o il pulsante Lettore esterno del lettore). TV in diretta, Film ed episodi o Tutto: quelli si aprono lì da soli invece che nel lettore di VesperTV. L'anteprima della guida, il mini lettore della Home, Multiview, i trailer, le registrazioni e i canali protetti (DRM) si riproducono ancora qui. Le funzioni di VesperTV (pausa della diretta, comandi del catch-up, Multiview, registrazione, Fonti, la sovrapposizione del Data pool) non funzionano nell'altra app. Film ed episodi riprendono da dove li hai lasciati quando l'app lo comunica a VesperTV.",
  "Movies & episodes": "Film ed episodi",
  "Open in external player": "Apri nel lettore esterno",
  "Open in {app}": "Apri in {app}",
  "Open in another player…": "Apri in un altro lettore…",
  "Play in external player": "Riproduci nel lettore esterno",
  "VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC's Settings > Audio.":
      "VLC: per ricordare dove eri, VLC deve poter accedere alla memoria (Impostazioni Android > App > VLC > Autorizzazioni). Niente audio? Attiva l'uscita audio digitale (passthrough) in Impostazioni di VLC > Audio.",
  "VesperTV couldn't see where VLC stopped. To keep your place, allow VLC's storage access (Android Settings > Apps > VLC > Permissions).":
      "VesperTV non ha potuto vedere dove si è fermato VLC. Per ricordare dove eri, consenti a VLC l'accesso alla memoria (Impostazioni Android > App > VLC > Autorizzazioni).",
  "External player": "Lettore esterno",
  "This channel keeps starting over at your provider.":
      "Questo canale ricomincia di continuo dal tuo provider.",
  "This channel keeps starting over at your provider. Try another source.":
      "Questo canale ricomincia di continuo dal tuo provider. Prova un'altra sorgente.",
  "{app} is not installed any more. Playing in VesperTV.":
      "{app} non è più installata. Riproduzione in VesperTV.",
  "{app} can't open this link. Playing in VesperTV.":
      "{app} non può aprire questo link. Riproduzione in VesperTV.",
  "No other app can play this. Playing in VesperTV.":
      "Nessun'altra app può riprodurlo. Riproduzione in VesperTV.",
  "Play with": "Riproduci con",
  // Settings > Appearance > Look > Frosted tab bar (phones, 2026-12-03).
  "Frosted tab bar": "Barra delle schede smerigliata",
  "The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.":
      "Le barre delle schede in fondo allo schermo (schede principali, Media Hub) diventano di vetro smerigliato trasparente: la pagina scorre sotto, sfocata. Solo per questo profilo.",
  // Settings > Playback > Video player (AetherEngine, iOS / tvOS 18+).
  "Video player": "Lettore video",
  "Automatic: full screen goes on with mpv, on the preview's own stream, and uses AetherEngine (through Apple's own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can't open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie.":
      "Automatico: lo schermo intero continua con mpv, sullo stesso flusso dell'anteprima, e usa AetherEngine (tramite il lettore video di Apple) per Dolby Vision e HDR, così la TV passa alla modalità HDR, e per l'audio Dolby Atmos o TrueHD annunciato dalle etichette o dal nome, così l'Atmos con altezza arriva al ricevitore. Un canale o un film già riprodotto così si apre subito con AetherEngine. Un flusso che AetherEngine non riesce ad aprire viene riprodotto con mpv. AetherEngine: tutto lo schermo intero, senza mai passare a mpv (anche l'Atmos che nulla annuncia). mpv: il lettore che VesperTV ha sempre avuto. L'anteprima, il mini lettore e il Multiview usano sempre mpv. Si applica dal prossimo canale o film.",
  "Stream info in Multiview":
      "Info stream in Multivista",
  "Every Multiview screen shows the lines ticked below for its own stream. Multiview's top bar and each screen's OK menu have a Stream info button that turns it on and off.":
      "Ogni schermo di Multivista mostra le righe spuntate qui sotto per il proprio stream. La barra in alto di Multivista e il menu OK di ogni schermo hanno un pulsante Info stream che lo attiva e lo disattiva.",
  "Show stream info":
      "Mostra info stream",
  "Hide stream info":
      "Nascondi info stream",
  // V-Musik (2026-12-04).
  "Play next":
      "Riproduci dopo",
  "Add to queue":
      "Aggiungi alla coda",
  "Start radio":
      "Avvia radio",
  "Remove from Liked songs":
      "Rimuovi da Brani che ti piacciono",
  "Like":
      "Mi piace",
  "Add to playlist…":
      "Aggiungi a una playlist…",
  "Go to album":
      "Vai all'album",
  "Go to artist":
      "Vai all'artista",
  "Remove from queue":
      "Rimuovi dalla coda",
  "Remove from this playlist":
      "Rimuovi da questa playlist",
  "{title} plays next":
      "{title} sarà riprodotto dopo",
  "Added to the queue":
      "Aggiunto alla coda",
  "{title} radio":
      "Radio di {title}",
  "Add to playlist":
      "Aggiungi a una playlist",
  "New playlist…":
      "Nuova playlist…",
  "New playlist":
      "Nuova playlist",
  "Added to {name}":
      "Aggiunto a {name}",
  "Send the link from your phone":
      "Invia il link dal telefono",
  "Type the link":
      "Digita il link",
  "Reading the playlist…":
      "Lettura della playlist…",
  "Finding songs: {done} of {total}":
      "Ricerca dei brani: {done} di {total}",
  "{name}: {found} of {total} songs found":
      "{name}: {found} brani trovati su {total}",
  "Playing from":
      "In riproduzione da",
  "Shuffle":
      "Riproduzione casuale",
  "Repeat":
      "Ripeti",
  "Repeat all":
      "Ripeti tutto",
  "Repeat this song":
      "Ripeti questo brano",
  "Now playing":
      "In riproduzione",
  "Lyrics":
      "Testo",
  "Up next":
      "A seguire",
  "Sound":
      "Audio",
  "No lyrics for this song.":
      "Nessun testo per questo brano.",
  "Stops in {minutes} min":
      "Si ferma tra {minutes} min",
  "Same loudness for every song":
      "Stesso volume per tutti i brani",
  "Keep playing similar songs":
      "Continua con brani simili",
  "When an album or playlist ends, a radio of its last song carries on.":
      "Quando un album o una playlist finisce, continua una radio dell'ultimo brano.",
  "Stops at the end of this song":
      "Si ferma alla fine di questo brano",
  "Stop the music":
      "Ferma la musica",
  "{minutes} minutes":
      "{minutes} minuti",
  "End of this song":
      "Fine di questo brano",
  "Album":
      "Album",
  "Artist":
      "Artista",
  "Length {time}":
      "Durata {time}",
  "Liked songs":
      "Brani che ti piacciono",
  "{name} mix":
      "Mix di {name}",
  "Removed from your library":
      "Rimosso dalla tua libreria",
  "Saved to your library":
      "Salvato nella tua libreria",
  "Rename playlist":
      "Rinomina la playlist",
  "Clear history?":
      "Cancellare la cronologia?",
  "Quick picks start over from what you play next.":
      "Le scelte rapide ripartiranno da ciò che ascolterai dopo.",
  "Clear history":
      "Cancella la cronologia",
  "Songs you like show here. Hold OK on a song (or press and hold it) and pick Like.":
      "I brani che ti piacciono compaiono qui. Tieni premuto OK su un brano (o tienilo premuto) e scegli Mi piace.",
  "Songs you play show here.":
      "I brani che ascolti compaiono qui.",
  "Add songs with Add to playlist… in a song's menu (hold OK on it, or press and hold it).":
      "Aggiungi brani con Aggiungi a una playlist… nel menu di un brano (tieni premuto OK su di esso, o tienilo premuto).",
  "{n} song": "{n} brano",
  "{n} songs": "{n} brani",
  "Top songs":
      "Brani più ascoltati",
  "Mix":
      "Mix",
  "All songs":
      "Tutti i brani",
  "Saved":
      "Salvato",
  "Library":
      "Libreria",
  "Songs, albums, artists":
      "Brani, album, artisti",
  "Top results":
      "Risultati principali",
  "Top result":
      "Risultato principale",
  "Songs":
      "Brani",
  "Albums":
      "Album",
  "Artists":
      "Artisti",
  "Videos":
      "Video",
  "Nothing found for \"{query}\".":
      "Nessun risultato per «{query}».",
  "{artist} station":
      "Stazione di {artist}",
  "Starting {name}…":
      "Avvio di {name}…",
  "Play a few songs: your quick picks are made from what you listen to.":
      "Ascolta qualche brano: le tue scelte rapide nascono da ciò che ascolti.",
  "Quick picks":
      "Scelte rapide",
  "Based on what you play":
      "In base a ciò che ascolti",
  "Listen again":
      "Ascolta di nuovo",
  "Your stations":
      "Le tue stazioni",
  "Station":
      "Stazione",
  "Forgotten favourites":
      "Preferiti dimenticati",
  "Stations of the artists you play most show here. Or pick a mood below.":
      "Qui compaiono le stazioni degli artisti che ascolti di più. Oppure scegli un mood qui sotto.",
  "Song radios":
      "Radio dei brani",
  "From songs you played":
      "Dai brani che hai ascoltato",
  "Moods & genres":
      "Mood e generi",
  "Your music":
      "La tua musica",
  "Your playlists":
      "Le tue playlist",
  "Saved albums":
      "Album salvati",
  "Saved playlists":
      "Playlist salvate",
  "Couldn't play {title}.":
      "Impossibile riprodurre {title}.",
  "3 songs in a row couldn't play, so the music is paused. Check the connection, then press Play.":
      "Impossibile riprodurre 3 brani di fila, quindi la musica è in pausa. Controlla la connessione, poi premi Riproduci.",
  "Hide V-Musik":
      "Nascondi V-Musik",
  "Hides V-Musik (music).":
      "Nasconde V-Musik (musica).",
  // V-Musik (2026-12-04).
  // V-Musik (2026-12-04).
  "About":
      "Info",
  "MORE":
      "ALTRO",
  "LESS":
      "MENO",
  "For you":
      "Per te",
  "Search your library":
      "Cerca nella tua libreria",
  "Artists you follow":
      "Artisti che segui",
  // Player > Sleep timer; Settings > TV guide (EPG) > Guide times.
  "Sleep timer": "Timer di spegnimento",
  "Timer off": "Nessun timer",
  "{n} minutes": "{n} minuti",
  "End of this programme ({time})": "Fine di questo programma ({time})",
  "Sleep": "Spegnimento",
  "Sleep · {n} min": "Spegnimento · {n} min",
  "Still watching?": "Stai ancora guardando?",
  "The sleep timer stops playback in a minute.":
      "Il timer di spegnimento ferma la riproduzione tra un minuto.",
  "Keep watching ({n} more minutes)": "Continua a guardare (altri {n} minuti)",
  "Stop now": "Ferma ora",
  "Guide time": "Orario della guida",
  "Guide times": "Orari della guida",
  "If every programme of a guide starts too early or too late, move that guide's times here.":
      "Se tutti i programmi di una guida iniziano troppo presto o troppo tardi, sposta qui i suoi orari.",
  "Guide time saved. Updating the guide…":
      "Orario della guida salvato. Aggiornamento della guida…",
  "Guide's own times": "Orari originali della guida",
  "{h} h": "{h} h",
  // Hold OK on a group > Lock with PIN (groups locked with the parental PIN).
  "Lock again now": "Blocca di nuovo ora",
  "Remove the PIN lock": "Rimuovi il blocco con PIN",
  "The PIN lock is off for {group}.":
      "Il blocco con PIN di {group} è disattivato.",
  "{group} is locked with the PIN. Its channels show again once the PIN opens it.":
      "{group} è bloccato con il PIN. I suoi canali tornano visibili quando il PIN lo apre.",
  "This group is locked with the PIN.": "Questo gruppo è bloccato con il PIN.",
  "Select the group to enter the PIN.":
      "Seleziona il gruppo per inserire il PIN.",
  "Locked with the PIN": "Bloccato con il PIN",
  "This channel is in a group locked with the PIN. Open the group with the PIN to watch it.":
      "Questo canale fa parte di un gruppo bloccato con il PIN. Apri il gruppo con il PIN per guardarlo.",
  "Groups opened with the PIN lock again at the same time.":
      "I gruppi aperti con il PIN si bloccano di nuovo nello stesso momento.",
  // Sports Trak > a finished game > Highlights.
  "Highlights": "Highlights",
  "Condensed game": "Partita condensata",
  "Recap": "Riepilogo",
  "Goal": "Gol",
  "Looking for highlights…": "Ricerca degli highlights…",
  "No highlights yet. The leagues usually post them within a few hours after the game.":
      "Ancora nessun highlight. Le leghe di solito li pubblicano entro poche ore dalla fine della partita.",
  "This video could not be opened.": "Impossibile aprire questo video.",
  // Settings > Playlist Manager > a playlist > DNS.
  "DNS": "DNS",
  "System": "Sistema",
  "DNS for this provider": "DNS per questo provider",
  "System: your internet provider's DNS, and Cloudflare / Google when it can't find this provider. Cloudflare or Google: always theirs, for a provider your internet provider blocks. For this provider's lists, guides and channels, on this device only. Applies from the next channel.":
      "Sistema: il DNS del tuo provider Internet, poi Cloudflare / Google quando non trova questo provider. Cloudflare o Google: sempre il loro, per un provider che il tuo provider Internet blocca. Per liste, guide e canali di questo provider, solo su questo dispositivo. Vale dal prossimo canale.",
  // Settings > Playlist Manager > a playlist > User agent (2026-12-07).
  "User agent": "User agent",
  "User agent for this provider": "User agent per questo provider",
  "Sends: {agent}": "Invia: {agent}",
  "Edit…": "Modifica…",
  "What this playlist's list, guide and channels tell the provider they are. Some providers only play, or only play without ads, in apps they know. A channel's own user agent from the playlist still wins. Applies from the next channel.":
      "Ciò che la lista, la guida e i canali di questa lista dichiarano di essere al provider. Alcuni provider riproducono, o riproducono senza pubblicità, solo nelle app che conoscono. Lo user agent proprio di un canale nella lista ha comunque la precedenza. Si applica dal prossimo canale.",
  "Logos only": "Solo loghi",
  "The guide shows each channel's logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name.":
      "La guida mostra il logo di ogni canale senza il nome, più grande, in una colonna più stretta che lascia più spazio ai programmi. Un canale senza logo mantiene il suo nome.",
  // Settings > Appearance > Live TV > Channel name width; Release notes.
  "Channel name width": "Larghezza dei nomi dei canali",
  "How wide the Timeline's channel column is. Wider fits long channel names; the programmes get less room.":
      "Quanto è larga la colonna dei canali nel Palinsesto. Più larga, i nomi lunghi ci stanno; i programmi hanno meno spazio.",
  "Wide": "Larga",
  "Wider": "Più larga",
  "Up: read all the notes": "Su: leggi tutte le note",
  "Release notes": "Note di rilascio",
  "What changed in each version": "Cosa è cambiato in ogni versione",
  "Test build {version}": "Versione di prova {version}",
  "Installed": "Installata",
  "No release notes found.": "Nessuna nota di rilascio trovata.",
  // WireGuard per playlist (2026-12-04).
  "A key in the WireGuard file is not valid.":
      "Una chiave del file WireGuard non è valida.",
  "A playlist through a WireGuard tunnel (VPN), on this device only":
      "Una lista attraverso un tunnel WireGuard (VPN), solo su questo dispositivo",
  "Connected: the WireGuard server answers.":
      "Connesso: il server WireGuard risponde.",
  "Couldn't download the WireGuard file ({error}).":
      "Impossibile scaricare il file WireGuard ({error}).",
  "Couldn't find the WireGuard server's address.":
      "Impossibile trovare l'indirizzo del server WireGuard.",
  "Couldn't read this file.":
      "Impossibile leggere questo file.",
  "No WireGuard tunnels on this device yet.":
      "Ancora nessun tunnel WireGuard su questo dispositivo.",
  "No playlist uses it yet":
      "Nessuna lista lo usa ancora",
  "OK on a tunnel: test, rename or remove it. A playlist picks its tunnel in Settings > Playlist Manager.":
      "OK su un tunnel: provalo, rinominalo o rimuovilo. Una lista sceglie il suo tunnel in Impostazioni > Gestione liste.",
  "Pick a file":
      "Scegli un file",
  "Play without WireGuard":
      "Guarda senza WireGuard",
  "Play without WireGuard?":
      "Guardare senza WireGuard?",
  "Keep the V-Musik server reachable":
      "Mantieni raggiungibile il server V-Musik",
  "This box turns its network off in standby, so phones and Apple TVs can't reach the V-Musik server then. To keep it on, choose Increased energy in the box's energy modes.":
      "Questo dispositivo spegne la rete in standby, quindi in quel momento telefoni e Apple TV non possono raggiungere il server V-Musik. Per tenerla attiva, scegli «Energia maggiore» nelle modalità energetiche del dispositivo.",
  "A Fire TV can stop answering while it sleeps, so phones and Apple TVs may lose the V-Musik server until it wakes up.":
      "Un Fire TV può smettere di rispondere mentre è in sospensione, quindi telefoni e Apple TV possono perdere il server V-Musik finché non si riattiva.",
  "Open energy modes":
      "Apri modalità energetiche",
  "Send a playlist's lists, guides and channels through a WireGuard tunnel: the .conf file from your VPN provider or your own WireGuard server. Nothing else on this device goes through it, and no VPN permission is asked. Kept on this device only: import it on each device.":
      "Fai passare caricamento, guide e canali di una lista attraverso un tunnel WireGuard: il file .conf del tuo provider VPN o del tuo server WireGuard. Nient'altro su questo dispositivo ci passa e non viene chiesto nessun permesso VPN. Salvato solo su questo dispositivo: importalo su ogni dispositivo.",
  "Test the tunnel":
      "Prova il tunnel",
  "The WireGuard file has no Address.":
      "Il file WireGuard non ha un Address.",
  "The WireGuard file has no AllowedIPs.":
      "Il file WireGuard non ha AllowedIPs.",
  "The WireGuard file has no [Peer] with an Endpoint.":
      "Il file WireGuard non ha un [Peer] con un Endpoint.",
  "The WireGuard file's Endpoint should look like server:51820.":
      "L'Endpoint del file WireGuard deve essere tipo server:51820.",
  "The WireGuard server didn't answer: check the file and this device's internet.":
      "Il server WireGuard non ha risposto: controlla il file e la connessione internet di questo dispositivo.",
  "The WireGuard tunnel didn't start: {reason}":
      "Il tunnel WireGuard non è partito: {reason}",
  "The WireGuard tunnel stopped.":
      "Il tunnel WireGuard si è fermato.",
  "The tunnel is up, but this playlist's server didn't answer through it.":
      "Il tunnel funziona, ma il server di questa lista non ha risposto attraverso di esso.",
  "This is not a WireGuard file: it has no [Interface] with a PrivateKey.":
      "Questo non è un file WireGuard: non ha un [Interface] con una PrivateKey.",
  "This playlist's lists, guides and channels go through the tunnel, on this device only; its DNS is the tunnel's. Applies from the next channel.":
      "Caricamento, guide e canali di questa lista passano per il tunnel, solo su questo dispositivo; il suo DNS è quello del tunnel. Vale dal prossimo canale.",
  "Used by {names}":
      "Usato da {names}",
  "WireGuard":
      "WireGuard",
  "WireGuard file or a link to it":
      "File WireGuard o un link al file",
  "WireGuard isn't in this build of VesperTV.":
      "WireGuard non è in questa versione di VesperTV.",
  "WireGuard tunnel":
      "Tunnel WireGuard",
  "WireGuard tunnels…":
      "Tunnel WireGuard…",
  "Without it, this channel connects straight to the provider and your internet provider can see it. VesperTV asks again once the tunnel answers.":
      "Senza, questo canale si collega direttamente al provider e il tuo provider internet può vederlo. VesperTV lo chiederà di nuovo quando il tunnel risponde.",
  "Your tunnels":
      "I tuoi tunnel",
  "{name} imported. Pick it for a playlist in Playlist Manager.":
      "{name} importato. Sceglilo per una lista in Gestione liste.",
  "{n} playlists use it: they go back to their usual connection.":
      "{n} liste lo usano: tornano alla loro connessione abituale.",
  "No tunnel":
      "Nessun tunnel",
  "Scan this code with your phone camera on the same Wi-Fi, then paste or pick the WireGuard file there. It comes straight to this TV over your Wi-Fi, for you to check and import.":
      "Inquadra questo codice con la fotocamera del telefono sulla stessa Wi-Fi, poi incolla o scegli lì il file WireGuard. Arriva direttamente su questa TV tramite la tua Wi-Fi, da controllare e importare.",
  // V-Musik settings: the YouTube Music account, merged bars (2026-12-05).
  "Google didn't sign you in. Try again.":
      "Google non ti ha fatto accedere. Riprova.",
  "Signed in as {name}.":
      "Accesso effettuato come {name}.",
  "This device has no Wi-Fi address, so a phone can't reach it.":
      "Questo dispositivo non ha un indirizzo Wi-Fi, quindi un telefono non può raggiungerlo.",
  "V-Musik settings":
      "Impostazioni di V-Musik",
  "Merge the bars when scrolling":
      "Unisci le barre durante lo scorrimento",
  "Like Square: scrolled down, the player and the tabs become one bar. Its Home button brings the tabs back; the top of the page shows both again.":
      "Come Square: scorrendo verso il basso, il player e le schede diventano un'unica barra. Il suo pulsante Home riporta le schede; in cima alla pagina si vedono di nuovo entrambi.",
  "Scan this with an Android phone that has VesperTV, on the same Wi-Fi as this TV. Sign in to Google there: the sign-in comes straight here.":
      "Inquadra questo codice con un telefono Android che ha VesperTV, sulla stessa Wi-Fi di questa TV. Accedi a Google da lì: l'accesso arriva direttamente qui.",
  "On an iPhone, use Sign in on this TV.":
      "Su un iPhone, usa Accedi su questa TV.",
  "The sign-in stays on this device, for this profile only. It never goes into sync, backups, Transfer or Send log, and never to VesperTV.":
      "L'accesso resta su questo dispositivo, solo per questo profilo. Non entra mai nella sincronizzazione, nei backup, nel Trasferimento né in Invia log, e non arriva mai a VesperTV.",
  "Sign out":
      "Esci",
  "Sign in on this TV":
      "Accedi su questa TV",
  "Sign in with Google":
      "Accedi con Google",
  "The TV didn't take it. Open Use your phone on the TV again and scan its new QR.":
      "La TV non l'ha ricevuto. Riapri Usa il telefono sulla TV e inquadra il suo nuovo QR.",
  "Couldn't reach {tv}. Is this phone on the same Wi-Fi?":
      "Impossibile raggiungere {tv}. Questo telefono è sulla stessa Wi-Fi?",
  "Done: {name} is signed in on {tv}.":
      "Fatto: {name} ha effettuato l'accesso su {tv}.",
  "Your Google sign-in goes straight to the TV over your Wi-Fi. This phone keeps nothing.":
      "Il tuo accesso Google va direttamente alla TV tramite la tua Wi-Fi. Questo telefono non conserva nulla.",
  "This device can't show Google's sign-in page.":
      "Questo dispositivo non può mostrare la pagina di accesso di Google.",
  "Sending to {tv}…":
      "Invio a {tv}…",
  "Open VesperTV on this phone and sign in with Google there. The sign-in goes straight to the TV over your Wi-Fi.":
      "Apri VesperTV su questo telefono e accedi a Google da lì. L'accesso va direttamente alla TV tramite la tua Wi-Fi.",
  "Open VesperTV":
      "Apri VesperTV",
  "VesperTV isn't on this phone. Install it, or use Sign in on this TV.":
      "VesperTV non è su questo telefono. Installalo oppure usa Accedi su questa TV.",
  // Startup > Open on: V-Musik (2026-12-05).
  "No channel plays at start: music and live TV never play together.":
      "Nessun canale parte all'avvio: musica e TV in diretta non suonano mai insieme.",
  // V-Musik: Import from Spotify, Open VesperTV on V-Musik (2026-12-05).
  "Open VesperTV on V-Musik":
      "Apri VesperTV su V-Musik",
  "This device only (never synced). No channel plays at start.":
      "Solo su questo dispositivo (mai sincronizzato). Nessun canale parte all'avvio.",
  "One playlist or album":
      "Una playlist o un album",
  "A public playlist's or album's link.":
      "Il link di una playlist o di un album pubblico.",
  "This device can't open a file picker.":
      "Questo dispositivo non può aprire un selettore di file.",
  "2. Bring the file here":
      "2. Porta qui il file",
  "Send it from my phone":
      "Invialo dal mio telefono",
  "Choose the file":
      "Scegli il file",
  "In the file:":
      "Nel file:",
  "Liked Songs ({n})":
      "Brani che ti piacciono ({n})",
  "Playlists ({n})":
      "Playlist ({n})",
  "Saved albums ({n})":
      "Album salvati ({n})",
  "Artists you follow ({n})":
      "Artisti che segui ({n})",
  "Finding your albums and artists: {n} of {total}":
      "Ricerca dei tuoi album e artisti: {n} di {total}",
  "Saving to your library…":
      "Salvataggio nella tua libreria…",
  "You can leave this page: it carries on while VesperTV is open.":
      "Puoi lasciare questa pagina: continua finché VesperTV è aperto.",
  "Stop (nothing is added)":
      "Interrompi (non viene aggiunto nulla)",
  "Added: {liked} liked songs, {playlists} playlists, {saved} albums and artists.":
      "Aggiunti: {liked} brani che ti piacciono, {playlists} playlist, {saved} album e artisti.",
  "Import another file":
      "Importa un altro file",
  "…and {n} more.":
      "…e altri {n}.",
  "3. Open Library":
      "3. Apri la Libreria",
  "Sending…":
      "Invio…",
  "Sent. Carry on on the TV.":
      "Inviato. Continua sulla TV.",
  "It didn't arrive. Is this phone on the same Wi-Fi?":
      "Non è arrivato. Questo telefono è sullo stesso Wi-Fi?",
  // Settings > Appearance > Tabs > Favourites (2026-12-05).
  "Adds a tab with your favourite movies and shows.":
      "Aggiunge una scheda con i tuoi film e serie TV preferiti.",
  "Favourites tab": "Scheda Preferiti",
  // Sports Trak > Highlights page (2026-12-05).
  "Last 3 days": "Ultimi 3 giorni",
  "Last 7 days": "Ultimi 7 giorni",
  "Last 30 days": "Ultimi 30 giorni",
  "This season": "Questa stagione",
  "Team": "Squadra",
  "All teams": "Tutte le squadre",
  "No finished games on these days.": "Nessuna partita finita in questi giorni.",
  "1 video": "1 video",
  "{n} videos": "{n} video",
  "No videos yet": "Ancora nessun video",
  "OK: the videos": "OK: i video",
  "OK: the videos · Hold OK: the game menu": "OK: i video · Tieni premuto OK: menu della partita",
  "An AI app wants to make the V-Musik playlist \"{name}\" with {count} songs.":
      "Un'app di IA vuole creare la playlist V-Musik \"{name}\" con {count} brani.",
  "An AI app wants to add {count} songs to the V-Musik playlist \"{name}\".":
      "Un'app di IA vuole aggiungere {count} brani alla playlist V-Musik \"{name}\".",
  "An AI app wants to save {count} albums and artists to your V-Musik library.":
      "Un'app di IA vuole salvare {count} album e artisti nella tua Libreria V-Musik.",
  "An AI app wants to remove {count} albums and artists from your V-Musik library.":
      "Un'app di IA vuole rimuovere {count} album e artisti dalla tua Libreria V-Musik.",
  "Optional: your own Quick picks, playlists and library":
      "Facoltativo: le tue Scelte rapide, playlist e libreria",
  "Sound, equalizer and what plays next":
      "Audio, equalizzatore e cosa suona dopo",
  "Glass, the bars and Now playing":
      "Vetro, barre e In riproduzione",
  "What V-Musik keeps, and cleaning up":
      "Cosa conserva V-Musik e come fare pulizia",
  "App":
      "App",
  "Startup and language":
      "Avvio e lingua",
  "Equalizer, output and quality":
      "Equalizzatore, uscita e qualità",
  "Listening":
      "Ascolto",
  "What plays when a list ends":
      "Cosa suona quando finisce una lista",
  "What VesperTV opens on":
      "Cosa mostra VesperTV all’apertura",
  "V-Musik speaks VesperTV's language ({language}). Change it in VesperTV's Settings.":
      "V-Musik usa la lingua di VesperTV ({language}). Cambiala nelle impostazioni di VesperTV.",
  "Glass":
      "Vetro",
  "The mini player and the tab bar":
      "Il mini player e la barra delle schede",
  "Frost":
      "Sfocatura",
  "See-through: the page shows through, blurred. Off: solid glass, lighter on the phone.":
      "Trasparente: la pagina si vede attraverso, sfocata. Disattivato: vetro pieno, più leggero per il telefono.",
  "Frost amount":
      "Intensità della sfocatura",
  "Tint":
      "Tinta",
  "Light along the edge":
      "Luce lungo il bordo",
  "A bright rim and a sheen on the glass.":
      "Un bordo luminoso e un riflesso sul vetro.",
  "Back to the first look":
      "Torna allo stile iniziale",
  "Bars":
      "Barre",
  "The mini player and the tabs while scrolling":
      "Il mini player e le schede durante lo scorrimento",
  "The background behind the song":
      "Lo sfondo dietro il brano",
  "Background":
      "Sfondo",
  "The cover's colours":
      "I colori della copertina",
  "Lighter":
      "Più chiaro",
  "Black":
      "Nero",
  "Covers cleared. They download again when they show.":
      "Copertine eliminate. Vengono scaricate di nuovo quando servono.",
  "Clear listening history?":
      "Cancellare la cronologia di ascolto?",
  "Quick picks start over from what you play next. Your liked songs and playlists stay.":
      "Le Scelte rapide ripartono da ciò che ascolti da ora. I brani che ti piacciono e le playlist restano.",
  "Listening history cleared.":
      "Cronologia di ascolto cancellata.",
  "Covers":
      "Copertine",
  "Library: {liked} liked songs, {playlists} playlists":
      "Libreria: {liked} brani che ti piacciono, {playlists} playlist",
  "Listening history: {n} plays":
      "Cronologia di ascolto: {n} riproduzioni",
  "Queue":
      "Coda",
  "Cleaning up":
      "Pulizia",
  "Covers and listening history":
      "Copertine e cronologia di ascolto",
  "Clear covers":
      "Elimina copertine",
  "They download again when they show.":
      "Vengono scaricate di nuovo quando servono.",
  "Clear listening history":
      "Cancella cronologia di ascolto",
  "Quick picks start over. Your library stays.":
      "Le Scelte rapide ripartono da zero. La tua libreria resta.",
  "One per line: English":
      "it",
  "Equalizer":
      "Equalizzatore",
  "Turned off":
      "Disattivato",
  "Custom":
      "Personalizzato",
  "Preamp":
      "Preamp",
  "Reset to flat":
      "Riporta a piatto",
  "Save as preset":
      "Salva come preset",
  "Saved as {name}":
      "Salvato come {name}",
  "Delete preset":
      "Elimina preset",
  "Delete the preset {name}?":
      "Eliminare il preset {name}?",
  "Touch and drag the bands":
      "Tocca e trascina le bande",
  "Left / Right picks a band, Up / Down moves it":
      "Sinistra / Destra sceglie una banda, Su / Giù la regola",
  "Flat":
      "Piatto",
  "Bass boost":
      "Potenzia bassi",
  "Bass reducer":
      "Riduci bassi",
  "Treble boost":
      "Potenzia alti",
  "Treble reducer":
      "Riduci alti",
  "Vocal":
      "Voce",
  "Spoken word":
      "Parlato",
  "Loudness":
      "Loudness",
  "Rock":
      "Rock",
  "Pop":
      "Pop",
  "Hip-hop":
      "Hip-hop",
  "Electronic":
      "Elettronica",
  "Classical":
      "Classica",
  "Jazz":
      "Jazz",
  "Acoustic":
      "Acustica",
  "Output":
      "Uscita",
  "The system's choice":
      "La scelta del sistema",
  "Not connected":
      "Non connesso",
  "Not connected: the system's choice plays until it's back":
      "Non connesso: suona la scelta del sistema finché non torna",
  "Phone speaker":
      "Altoparlante del telefono",
  "Built-in speaker":
      "Altoparlante integrato",
  "Wired headphones":
      "Cuffie con filo",
  "Bluetooth":
      "Bluetooth",
  "Hearing aid":
      "Apparecchio acustico",
  "USB audio":
      "Audio USB",
  "HDMI":
      "HDMI",
  "HDMI ARC (soundbar or receiver)":
      "HDMI ARC (soundbar o ricevitore)",
  "Optical / digital out":
      "Uscita ottica / digitale",
  "Line out":
      "Uscita di linea",
  "Dock":
      "Dock",
  "High":
      "Alta",
  "Data saver":
      "Risparmio dati",
  "AAC, about 130 kbit/s":
      "AAC, circa 130 kbit/s",
  "HE-AAC, about 50 kbit/s: less than half the data":
      "HE-AAC, circa 50 kbit/s: meno della metà dei dati",
  "Sound quality":
      "Qualità del suono",
  "Watch the video":
      "Guarda il video",
  "Couldn't play the video.":
      "Impossibile riprodurre il video.",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "V-Musik server is on":
      "Il server V-Musik è attivo",
  "Phones and Apple TVs can play V-Musik from this device.":
      "Telefoni e Apple TV possono riprodurre V-Musik da questo dispositivo.",
  "V-Musik server":
      "Server V-Musik",
  "Devices signed in with the old password have to sign in again.":
      "I dispositivi che hanno effettuato l'accesso con la vecchia password devono accedere di nuovo.",
  "Share V-Musik":
      "Condividi V-Musik",
  "On":
      "Attivo",
  "Use this device as a V-Musik server":
      "Usa questo dispositivo come server V-Musik",
  "VesperTV on an iPhone, iPad or Apple TV plays V-Musik from this device.":
      "VesperTV su iPhone, iPad o Apple TV riproduce V-Musik da questo dispositivo.",
  "Keep this device on and VesperTV open: Back keeps the server running, Exit VesperTV stops it.":
      "Tieni acceso questo dispositivo e VesperTV aperto: Indietro lascia il server in funzione, Esci da VesperTV lo ferma.",
  "Your login":
      "Il tuo accesso",
  "For the profile in use. Each profile has its own.":
      "Per il profilo in uso. Ogni profilo ha il suo.",
  "Away from home (Tailscale)":
      "Fuori casa (Tailscale)",
  "User":
      "Utente",
  "Signed in":
      "Dispositivi connessi",
  "A device":
      "Un dispositivo",
  "New password":
      "Nuova password",
  "How to":
      "Come fare",
  "On the iPhone, iPad or Apple TV":
      "Su iPhone, iPad o Apple TV",
  "On the iPhone, iPad or Apple TV: VesperTV > Settings > Media Hub sources > Media servers > Jellyfin, Emby or Plex. Type the address, your profile name and this password. The V-Musik tab then appears.":
      "Su iPhone, iPad o Apple TV: VesperTV > Impostazioni > Fonti Media Hub > Server multimediali > Jellyfin, Emby o Plex. Inserisci l'indirizzo, il nome del tuo profilo e questa password. Poi compare la scheda V-Musik.",
  "Away from home (the car, the gym): install Tailscale on this device and on the iPhone, sign in to the same account, then use the Tailscale address.":
      "Fuori casa (in auto, in palestra): installa Tailscale su questo dispositivo e sull'iPhone, accedi con lo stesso account, poi usa l'indirizzo Tailscale.",
  "The server couldn't start: port {port} is in use.":
      "Il server non è riuscito ad avviarsi: la porta {port} è già in uso.",
  "Play this V-Musik on an iPhone, iPad or Apple TV":
      "Riproduci questo V-Musik su iPhone, iPad o Apple TV",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "The V-Musik server signed this device out. Add it again in Media Hub with its new password.":
      "Il server V-Musik ha disconnesso questo dispositivo. Aggiungilo di nuovo nel Media Hub con la nuova password.",
  "The V-Musik server didn't answer. Check that it's on and reachable, then try again.":
      "Il server V-Musik non ha risposto. Controlla che sia acceso e raggiungibile, poi riprova.",
  "Turns loud songs down to the same level.":
      "Abbassa i brani più forti allo stesso livello.",
  "From your V-Musik server.":
      "Dal tuo server V-Musik.",
  "V-Musik downloads no songs: they play from your V-Musik server.":
      "V-Musik non scarica brani: vengono riprodotti dal tuo server V-Musik.",
  "Playlists from your account":
      "Playlist del tuo account",
  "Albums from your account":
      "Album del tuo account",
  "The V-Musik server didn't answer. Try again.":
      "Il server V-Musik non ha risposto. Riprova.",
  "This is a V-Musik server: V-Musik is already in this device's tabs.":
      "Questo è un server V-Musik: V-Musik è già tra le schede di questo dispositivo.",
  "Removes the V-Musik tab (music from your V-Musik server).":
      "Rimuove la scheda V-Musik (musica dal tuo server V-Musik).",
  "Sound, look and storage":
      "Audio, stile e archiviazione",
  // Settings > Interface > Search from the TV home screen (2026-12-07).
  "Search from the TV home screen": "Cerca dalla schermata home della TV",
  "The TV's own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners' apps.":
      "La ricerca della TV trova i tuoi canali, film e serie e li apre in VesperTV. Canali e gruppi nascosti, gruppi bloccati con il PIN e gruppi per adulti non vi compaiono mai. Solo schermate home Android TV: la ricerca di Google TV e Fire TV mostra solo le app dei loro partner.",
  // Moved out of the Streams map (2026-12-07): App Store builds never read it.
  // Dispatcharr DVR (2026-12-03)
  "Dispatcharr records it, even with this box off.":
      "Dispatcharr lo registra, anche con questo box spento.",
  "Record every episode on the server":
      "Registra ogni episodio sul server",
  "New episodes only":
      "Solo episodi nuovi",
  "Only the ones the guide marks as new":
      "Solo quelli che la guida segna come nuovi",
  "The server records every episode of {title}.":
      "Il server registrerà ogni episodio di {title}.",
  "The server records the new episodes of {title}.":
      "Il server registrerà gli episodi nuovi di {title}.",
  "Dispatcharr has no guide for this channel, so it can't find the episodes.":
      "Dispatcharr non ha una guida per questo canale, quindi non può trovare gli episodi.",
  "On the Dispatcharr server":
      "Sul server Dispatcharr",
  "Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.":
      "Ancora niente sul server Dispatcharr. Tieni premuto OK su un canale in diretta e scegli Registra sul server.",
  "A recording on the Dispatcharr server is ready.":
      "Una registrazione sul server Dispatcharr è pronta.",
  "A recording on the Dispatcharr server stopped early. What it recorded is in Recordings.":
      "Una registrazione sul server Dispatcharr si è fermata prima della fine. Quello che ha registrato è in Registrazioni.",
  "A recording on the Dispatcharr server failed.":
      "Una registrazione sul server Dispatcharr non è riuscita.",
  // Dispatcharr weekly recording + DVR Access (2026-12-03)
  "For 1 month":
      "Per 1 mese",
  "For 3 months":
      "Per 3 mesi",
  "For 6 months":
      "Per 6 mesi",
  "Until {date}":
      "Fino al {date}",
  "The server records {title} every {day} at {time} until {date}.":
      "Il server registrerà {title} ogni {day} alle {time} fino al {date}.",
  "The server's clock doesn't match this device's, so a weekly recording would start at the wrong time.":
      "L'orologio del server non corrisponde a quello di questo dispositivo, quindi una registrazione settimanale partirebbe all'ora sbagliata.",
  "Recording on the Dispatcharr server needs DVR Access: Manage. Ask your Dispatcharr admin.":
      "Registrare sul server Dispatcharr richiede «DVR Access: Manage». Chiedilo all'amministratore del tuo Dispatcharr.",
  // TV guide: Every hour + the Updating cue (2026-12-03).
  "Updating TV guide…": "Aggiornamento guida TV…",
  "Updating TV guide… {n} of {total}": "Aggiornamento guida TV… {n} di {total}",
  "Loading guide…": "Caricamento guida…",
  "Each update downloads and reads the whole guide again, so every hour uses more of the box. On a slow box, pick 3 hours or more. While VesperTV is closed, the guide updates every 3 hours at most.":
      "Ogni aggiornamento scarica e rilegge tutta la guida, quindi ogni ora impegna di più il dispositivo. Su un dispositivo lento, scegli 3 ore o più. Con VesperTV chiuso, la guida si aggiorna al massimo ogni 3 ore.",
  // Play on TV (2026-12-07).
  "Play on TV": "Riproduci sulla TV",
  "Looking for TVs…": "Ricerca delle TV…",
  "No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.":
      "Nessuna TV trovata. Apri VesperTV sulla TV, sullo stesso Wi-Fi o collegata con Sincronizzazione.",
  "Same Wi-Fi": "Stesso Wi-Fi",
  "Through Sync": "Tramite Sincronizzazione",
  "Not open now": "Non aperta ora",
  "Playing on {tv}": "In riproduzione su {tv}",
  "VesperTV isn't open on {tv}": "VesperTV non è aperto su {tv}",
  "{tv} doesn't have this": "{tv} non ha questo contenuto",
  "{tv} asks for the PIN": "{tv} chiede il PIN",
  "{tv} said no": "{tv} ha detto no",
  "Press OK on {tv} to allow this phone":
      "Premi OK su {tv} per consentire questo telefono",
  "Couldn't reach {tv}": "Impossibile raggiungere {tv}",
  "Couldn't play on {tv}": "Impossibile riprodurre su {tv}",
  "Allow {phone} to play on this TV?":
      "Consentire a {phone} di riprodurre su questa TV?",
  "Allow": "Consenti",
  "Don't allow": "Non consentire",
  "From {phone}: {title}": "Da {phone}: {title}",
  "{phone} sent {title}: not on this TV":
      "{phone} ha inviato {title}: non presente su questa TV",
  "Phones can send what to play here":
      "I telefoni possono inviare cosa riprodurre qui",
  "A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.":
      "Un telefono con VesperTV sullo stesso Wi-Fi lo chiede una volta sola: OK su questa schermata lo consente. I dispositivi collegati con Sincronizzazione funzionano da ovunque. Solo mentre VesperTV è aperto.",
  "Forget allowed phones": "Dimentica i telefoni consentiti",
  "Each phone asks again next time":
      "Ogni telefono lo chiederà di nuovo la prossima volta",
  // Multiview 9 screens (2026-12-07).
  "9 screens":
      "9 schermi",
  "9 screens means 9 video decoders and 9 connections to your providers at once: your playlists must allow that many (see Max connections in Playlist Manager).\n\nChannels in 720p or 1080p work best. A weaker box may not keep up: screens can stutter, and some take a moment to reconnect.":
      "9 schermi significano 9 decoder video e 9 connessioni ai tuoi provider insieme: le tue playlist devono consentirne altrettante (vedi Connessioni massime in Gestione playlist).\n\nI canali a 720p o 1080p funzionano meglio. Un box meno potente potrebbe non reggere: alcuni schermi possono scattare e altri impiegare un momento a riconnettersi.",
  "No video decoder left for this screen. Close a screen, or pick a 720p channel.":
      "Nessun decoder video libero per questo schermo. Chiudi uno schermo o scegli un canale a 720p.",
  "This screen couldn't play. Press OK for Reload or Change channel.":
      "Questo schermo non è riuscito a riprodurre. Premi OK per Ricarica o Cambia canale.",
  "Only 4 screens fit this layout: the others were closed.":
      "In questa disposizione entrano solo 4 schermi: gli altri sono stati chiusi.",
  // V-Musik server: Second address (Media Hub sources).
  "Second address": "Secondo indirizzo",
  "Used when the first address doesn't answer, like the box's Tailscale address away from home. The box adds it by itself when it can.": "Usato quando il primo indirizzo non risponde, come l'indirizzo Tailscale del box fuori casa. Il box lo aggiunge da solo quando può.",
  "That isn't a server address.": "Questo non è un indirizzo di server.",
  "{tv} can't play music": "{tv} non può riprodurre musica",
  "Can't play music": "Non può riprodurre musica",
  "Update VesperTV on this TV": "Aggiorna VesperTV su questa TV",
  'Pick a profile on the TV first, then try again.':
      'Scegli prima un profilo sulla TV, poi riprova.',
  '{phone} wants to play something. Pick a profile first.':
      '{phone} vuole riprodurre qualcosa. Scegli prima un profilo.',
  // Programme pictures from TMDB (2026-12-07).
  "Programme pictures from TMDB": "Immagini dei programmi da TMDB",
  "The preview box shows the programme's picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme's exact title.":
      "Il riquadro di anteprima mostra l'immagine del programma al posto del logo del canale quando non è in riproduzione nulla, e così le registrazioni sul server Dispatcharr. Trovate con la tua chiave TMDB, dal titolo esatto del programma.",
  'One row': 'Una riga',
  'Playlists and Media Hub apart': 'Playlist e Media Hub separati',
  "Your playlists' movies and shows and the Media Hub's together in one row, or in two rows you can move or hide on their own. Just for this profile.":
      'I film e le serie delle tue playlist e quelli del Media Hub insieme in una riga, o in due righe che puoi spostare o nascondere separatamente. Solo per questo profilo.',
  'Best match': 'Migliore corrispondenza',
  'Newest first': 'Più recenti',
  'Oldest first': 'Meno recenti',
  // V-Musik settings > App > Music only (2026-12-09).
  "Music only":
      "Solo musica",
  "VesperTV opens on V-Musik alone: no live TV, movies, shows or guide updates. Profiles, sync and the V-Musik server keep working.":
      "VesperTV si apre solo su V-Musik: niente TV in diretta, film, serie o aggiornamenti della guida. Profili, sincronizzazione e server V-Musik continuano a funzionare.",
  "Turn on Music only?":
      "Attivare Solo musica?",
  "Turn off Music only?":
      "Disattivare Solo musica?",
  "VesperTV restarts to apply it. Music playing now stops.":
      "VesperTV si riavvia per applicarlo. La musica in riproduzione si ferma.",
  "VesperTV settings":
      "Impostazioni di VesperTV",
  "Profiles, sync, backups and updates":
      "Profili, sincronizzazione, backup e aggiornamenti",
  // V-Musik server: keep running on Windows (2026-12-09).
  "V-Musik server: playing":
      "Server V-Musik: in riproduzione",
  "V-Musik server: on":
      "Server V-Musik: attivo",
  "Quit":
      "Esci",
  "On this PC":
      "Su questo PC",
  "Keep running when VesperTV is closed":
      "Continua quando VesperTV è chiuso",
  "Closing VesperTV leaves it in the notification area (beside the clock), so iPhones and Apple TVs can still play. Quit it from that icon.":
      "Chiudendo VesperTV resta nell'area di notifica (vicino all'orologio), così iPhone e Apple TV possono ancora riprodurre. Chiudilo da quell'icona.",
  "Start with Windows":
      "Avvia con Windows",
  "VesperTV starts in the notification area when you sign in to Windows, without a window.":
      "VesperTV si avvia nell'area di notifica quando accedi a Windows, senza finestra.",
  "While an iPhone or Apple TV plays, this PC doesn't go to sleep.":
      "Mentre un iPhone o una Apple TV riproduce, questo PC non va in sospensione.",
  "If Windows asks, allow VesperTV on private networks.":
      "Se Windows lo chiede, consenti VesperTV sulle reti private.",
  "Windows didn't allow it. Try again.":
      "Windows non l'ha consentito. Riprova.",
  // Remote assistance: the helper (Help someone).
  'Help someone': 'Aiuta qualcuno',
  'See their VesperTV and press its buttons for them': 'Vedi il suo VesperTV e premi i suoi tasti al posto suo',
  'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.': 'La persona apre Impostazioni > Aiuto > Assistenza remota e ti legge il codice. Poi vedi il suo VesperTV e premi i suoi tasti con il tuo telecomando, telefono o computer.',
  'Enter the code shown on their screen': 'Inserisci il codice mostrato sul suo schermo',
  'They open Settings > Help > Remote assistance on their box and read you the code.': 'La persona apre Impostazioni > Aiuto > Assistenza remota sul suo dispositivo e ti legge il codice.',
  'Read this number to them:': 'Leggigli questo numero:',
  'Waiting for them to press OK…': 'In attesa che prema OK…',
  "That code isn't open. Check it with them, or ask them for a new one.": 'Quel codice non è aperto. Controllalo con la persona o chiedine uno nuovo.',
  'They said no.': 'La persona ha rifiutato.',
  'They ended remote assistance.': "La persona ha terminato l'assistenza remota.",
  'Too many tries from this network. Try again later.': 'Troppi tentativi da questa rete. Riprova più tardi.',
  'Remote assistance is busy right now. Try again in a minute.': "L'assistenza remota è occupata. Riprova tra un minuto.",
  'Remote assistance timed out.': "L'assistenza remota è scaduta.",
  'You left.': 'Sei uscito.',
  'The connection was lost.': 'La connessione è stata persa.',
  'Waiting for their screen…': 'In attesa del suo schermo…',
  'Your remote presses their buttons · Hold Back for options': 'Il tuo telecomando preme i suoi tasti · Tieni premuto Indietro per le opzioni',
  'Helping {name}': 'Stai aiutando {name}',
  'Playing: {name}': 'In riproduzione: {name}',
  'Back to helping': 'Torna ad aiutare',
  'Type text': 'Scrivi testo',
  'Send their log': 'Invia il suo log',
  'Reload their channel': 'Ricarica il suo canale',
  'Their log was sent: {code}': 'Il suo log è stato inviato: {code}',
  "Their log couldn't be sent.": 'Impossibile inviare il suo log.',
  'Their channel is reloading.': 'Il suo canale si sta ricaricando.',
  "Their channel couldn't be reloaded.": 'Impossibile ricaricare il suo canale.',
  'Sending their log…': 'Invio del suo log…',
  'Reloading their channel…': 'Ricarico il suo canale…',
  'It goes into the field they have selected.': 'Va nel campo che ha selezionato.',
  'Left': 'Sinistra',
  'Right': 'Destra',
  'Send': 'Invia',
  // Remote assistance: Mom's side (Settings > Help > Remote assistance).
  "The helper left.": "La persona che ti aiutava è andata via.",
  "You said no. Nobody was connected.": "Hai detto di no. Nessuno era connesso.",
  "Nobody used the code in time.": "Nessuno ha usato il codice in tempo.",
  "Too many codes asked from here. Try again later.": "Troppi codici richiesti da qui. Riprova più tardi.",
  "Remote assistance is busy. Try again in a minute.": "L'assistenza remota è occupata. Riprova tra un minuto.",
  "The connection was lost. Check the internet connection.": "La connessione è stata persa. Controlla la connessione a internet.",
  "Remote assistance stopped when VesperTV was closed.": "L'assistenza remota si è interrotta alla chiusura di VesperTV.",
  "Remote assistance stopped.": "L'assistenza remota si è interrotta.",
  "Getting a code...": "Recupero di un codice...",
  "Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.": "Dai questo codice alla persona che ti aiuta. Apre VesperTV > Impostazioni > Aiuto > Assistenza remota > Aiuta qualcuno, oppure pair.vespertv.app/help su un telefono o un computer.",
  "Waiting for them to type it...": "In attesa che lo digiti...",
  "Someone": "Qualcuno",
  "Let {name} help you?": "Vuoi che {name} ti aiuti?",
  "They will see VesperTV's screen and press its buttons until you stop it. Only say yes if they read you this number:": "Vedrà lo schermo di VesperTV e premerà i suoi pulsanti finché non lo interrompi. Di' di sì solo se ti legge questo numero:",
  "Yes, let them help": "Sì, lascia che aiuti",
  "{name} is helping you": "{name} ti sta aiutando",
  "They see VesperTV's screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.": "Vede lo schermo di VesperTV e può premere i suoi pulsanti. Puoi continuare a usare anche il telecomando. Per interrompere: premi Interrompi qui, oppure tieni premuto Indietro per 3 secondi ovunque.",
  "Get a new code": "Ottieni un nuovo codice",
  "Remote assistance": "Assistenza remota",
  "Let someone you trust help from their phone or TV": "Lascia che una persona di fiducia ti aiuti dal suo telefono o dalla sua TV",
  "Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.": "Ricevi aiuto mostra un codice. La persona che ti aiuta lo digita in VesperTV (Impostazioni > Aiuto > Assistenza remota > Aiuta qualcuno) o su pair.vespertv.app/help, poi vede questa schermata e preme i suoi tasti. Prima dici di sì e puoi fermarlo in qualsiasi momento. Aiuta qualcuno è il contrario: vedi il suo VesperTV e premi i suoi tasti.",
  "{name} is helping you · Hold Back to stop": "{name} ti sta aiutando · Tieni premuto Indietro per interrompere",
  "{name} is helping you · Stop it in Settings > Help": "{name} ti sta aiutando · Interrompi in Impostazioni > Aiuto",
  // Settings > Appearance > Look > OLED black (2026-12-09).
  "OLED black": "Nero OLED",
  "A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.":
      "Uno sfondo nero puro, senza riquadri dietro le righe: solo l'icona e il testo, finché il telecomando non è su una riga. Solo per questo profilo.",
  // Sports Trak: open on All leagues instead of the favourite league.
  "Open on my favourite league": "Apri sul mio campionato preferito",
  "Off: Sports Trak opens on All leagues. Your favourite league keeps its star.":
      "Disattivato: Sports Trak si apre su Tutti i campionati. Il tuo campionato preferito mantiene la stella.",
  // Continue Watching: hold OK > Details (the title's page).
  "Details": "Dettagli",
  "An AI app wants to mark {title} as watched.":
      "Un'app di IA vuole segnare {title} come visto.",
  "An AI app wants to mark {title} as unwatched.":
      "Un'app di IA vuole segnare {title} come non visto.",
  // Playlist Manager: the pane's tabs.
  "Overview": "Panoramica",
  "Updates": "Aggiornamenti",
  "Connection": "Connessione",
  "Login": "Account",
  'This list has no movies or TV shows. They come with an Xtream Codes login (server, username and password).':
      "Questa lista non ha film né serie TV. Arrivano con un accesso Xtream Codes (server, nome utente e password).",
  'The link did not give a playlist: a web page or an empty list came back. Try again later.':
      "Il link non ha restituito una playlist: è arrivata una pagina web o una lista vuota. Riprova più tardi.",
  'Last update refused ({date}): the link gave {n} entries, the saved list has {m}. Update Content applies the new list anyway.':
      "Ultimo aggiornamento rifiutato ({date}): il link ha dato {n} voci, la lista salvata ne ha {m}. Agg. contenuti applica comunque la nuova lista.",
  'Last update refused ({date}): the link did not give a playlist (a web page or an empty list). The saved list stays.':
      "Ultimo aggiornamento rifiutato ({date}): il link non ha dato una playlist (una pagina web o una lista vuota). La lista salvata resta.",
  "By league": "Per lega",
  'Album art':
      "Copertina dell'album",
  // VesperTV's own on-screen keyboard (TvTextFieldGate).
  "On-screen keyboard":
      "Tastiera su schermo",
  "The keyboard that comes up when you press OK on a text field. VesperTV's keyboard: for a TV whose own keyboard doesn't move with the remote. This device only.":
      "La tastiera che si apre premendo OK su un campo di testo. Tastiera di VesperTV: per una TV la cui tastiera non si muove con il telecomando. Solo questo dispositivo.",
  "The keyboard that comes up when you click a text field. Apple's full-screen keyboard is the default. VesperTV's keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone's keyboard notification. This device only.":
      "La tastiera che compare quando fai clic su un campo di testo. La tastiera a schermo intero di Apple è quella predefinita. La tastiera di VesperTV scrive con il telecomando sopra la pagina, senza dettatura (Siri) né digitazione dalla notifica tastiera dell'iPhone. Solo questo dispositivo.",
  "TV keyboard":
      "Tastiera della TV",
  "VesperTV's keyboard":
      "Tastiera di VesperTV",
  "Letters, numbers and symbols; no voice typing":
      "Lettere, numeri e simboli; niente dettatura",
  "The TV's keyboard isn't taking the remote.":
      "La tastiera della TV non risponde al telecomando.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.":
      "La tastiera di VesperTV scrive con il telecomando: lettere, numeri e simboli. Puoi cambiarla in Impostazioni > Avanzate > Correzioni dispositivo.",
  "Use VesperTV's keyboard":
      "Usa la tastiera di VesperTV",
  "Keep the TV keyboard":
      "Tieni la tastiera della TV",
  "OK types · hold OK: capital · Back closes":
      "OK scrive · tieni premuto OK: maiuscola · Indietro chiude",
  "Go":
      "Vai",
  // Remote assistance: one row with a menu (Settings > Help).
  "Get help, or help someone from your phone or TV": "Ricevi aiuto, o aiuta qualcuno dal tuo telefono o dalla tua TV",
  "Get help": "Ricevi aiuto",
  "Shows a code for someone you trust to type in": "Mostra un codice che una persona di fiducia digita",
  "Keep playing on Home and Sports Trak":
      "Continua la riproduzione in Home e Sports Trak",
  "A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.":
      "Un canale live in riproduzione nella guida continua quando apri Home (nel suo mini player) o {tab}. Disattivato: si ferma quando esci dalla guida e riparte quando ci torni. Solo per questo profilo.",
  "Keep playing after leaving V-Musik":
      "Continua la riproduzione dopo aver lasciato V-Musik",
  "Off: the music pauses when you go back from V-Musik.":
      "Disattivato: la musica va in pausa quando esci da V-Musik.",
  // Movies / TV Shows: History group, Remove from watch history.
  "History in Movies and TV Shows":
      "Cronologia in Film e Serie TV",
  "A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.":
      "Un gruppo Cronologia in Film e Serie TV: i titoli che hai guardato, dal più recente. Ogni profilo ha la sua.",
  "Hide History in Movies and TV Shows":
      "Nascondi la Cronologia in Film e Serie TV",
  "Remove from watch history":
      "Rimuovi dalla cronologia di visione",
  "Removes this tab's titles from History and Continue Watching. Where you stopped in each is kept.":
      "Toglie i titoli di questa scheda dalla Cronologia e da Continua a guardare. Il punto in cui ti eri fermato in ognuno resta.",
  "Reminder position":
      "Posizione del promemoria",
  "Bottom middle":
      "In basso al centro",
  "Where the resume reminder sits on the screen.":
      "Dove compare sullo schermo il promemoria per riprendere.",
  // Setup walkthrough (2026-12-11).
  'If asked, allow VesperTV to find devices on your network.':
      'Se richiesto, consenti a VesperTV di trovare i dispositivi sulla tua rete.',
  'Yes, walk me through it': "Sì, guidami",
  'No, I know my way': "No, so come fare",
  'First time on VesperTV?': "Prima volta su VesperTV?",
  'A short walkthrough helps you add your playlist, tidy it up and set up the app the way you like. Every part can be skipped.':
      "Una breve guida ti aiuta ad aggiungere la tua lista, metterla in ordine e impostare l'app come preferisci. Ogni parte si può saltare.",
  'Back: return to the setup walkthrough':
      "Indietro: torna alla guida alla configurazione",
  'Welcome': "Benvenuto",
  'Groups': "Gruppi",
  'TV guide': "Guida TV",
  'Devices': "Dispositivi",
  'All set': "Tutto pronto",
  'Leave the walkthrough?': "Uscire dalla guida?",
  'You can run it again any time: Settings > Help > Setup walkthrough.':
      "Puoi rifarla quando vuoi: Impostazioni > Aiuto > Guida alla configurazione.",
  'Everything you set here is in Settings, to change any time.':
      "Tutto ciò che imposti qui si trova in Impostazioni, per cambiarlo quando vuoi.",
  'Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).':
      "Tutti i menu a pressione lunga e le scorciatoie del telecomando: Impostazioni > Aiuto > Trucchi telecomando (un codice da aprire sul telefono).",
  'Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.':
      "Chiedi a Vesper: di' o scrivi cosa vuoi, come «metti la partita di hockey» o «ingrandisci il testo». Vesper AI è accanto alle schede.",
  'Run this again: Settings > Help > Setup walkthrough.':
      "Per rifarla: Impostazioni > Aiuto > Guida alla configurazione.",
  "You're all set": "Tutto pronto",
  'Enjoy VesperTV.': "Buona visione con VesperTV.",
  'Tidy up your groups': "Metti in ordine i tuoi gruppi",
  'Most providers send hundreds of groups: countries, languages, sports, adult. Group Management hides the ones you never watch, so the guide is shorter, easier to browse and faster on small boxes. Nothing is deleted: you can show them again any time.\n\nA small playlist with a few groups? You can skip this.':
      "La maggior parte dei fornitori invia centinaia di gruppi: paesi, lingue, sport, adulti. Gestione gruppi nasconde quelli che non guardi mai, così la guida è più corta, più facile da sfogliare e più veloce sui box piccoli. Non viene eliminato nulla: puoi mostrarli di nuovo quando vuoi.\n\nUna lista piccola con pochi gruppi? Puoi saltare questo passaggio.",
  'Open Group Management': "Apri Gestione gruppi",
  'Skip this part': "Salta questa parte",
  'Want to use your phone? Go all the way right on the top bar and pick Use your phone. Done when you are finished.':
      "Vuoi usare il telefono? Vai tutto a destra nella barra in alto e scegli Usa il telefono. Fatto quando hai finito.",
  'Untick the groups you never watch, then Done.':
      "Togli la spunta ai gruppi che non guardi mai, poi Fatto.",
  'Hide the groups you never watch. Later: Settings > Playlist Manager > your playlist > Group Management.':
      "Nascondi i gruppi che non guardi mai. Più tardi: Impostazioni > Gestione liste > la tua lista > Gestione gruppi.",
  'Where do you want the tabs?': "Dove vuoi le schede?",
  'Live TV, Movies, TV Shows and the other tabs: in a column on the left, or in a pill along the top. The pill can also slide away while you browse (Up brings it back).':
      "TV in diretta, Film, Serie TV e le altre schede: in una colonna a sinistra o in una pillola in alto. La pillola può anche scomparire mentre sfogli (Su la riporta).",
  'How big should things be?': "Quanto grande?",
  'Compact fits more on screen. Large has bigger text and rows, easier to read from the couch.':
      "Compatto mostra di più sullo schermo. Grande ha testo e righe più grandi, più facili da leggere dal divano.",
  'Pick a colour': "Scegli un colore",
  'News': "Il telegiornale",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File. From phone lets you type it all on your phone.':
      "Scegli quello che ti ha dato il fornitore: Xtream Codes (server, nome utente, password), una M3U URL o un File. Dal telefono ti lascia scrivere tutto sul telefono.",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File.':
      "Scegli quello che ti ha dato il fornitore: Xtream Codes (server, nome utente, password), una M3U URL o un File.",
  'Add your playlist': "Aggiungi la tua lista",
  'A playlist is what your TV provider gave you: an Xtream login (server, username and password), an M3U link, or a file. VesperTV comes with no channels of its own: everything you watch comes from your playlist.':
      "Una lista è ciò che ti ha dato il tuo fornitore TV: un accesso Xtream (server, nome utente e password), un link M3U o un file. VesperTV non ha canali propri: tutto ciò che guardi viene dalla tua lista.",
  'Add another playlist': "Aggiungi un'altra lista",
  'Add a playlist': "Aggiungi una lista",
  'You already have 1 playlist.': "Hai già 1 lista.",
  'You already have {n} playlists.': "Hai già {n} liste.",
  'No playlist was added. Try again, or skip this part and add one later in Settings > Playlist Manager.':
      "Nessuna lista aggiunta. Riprova, oppure salta questa parte e aggiungine una più tardi in Impostazioni > Gestione liste.",
  "I'll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before.":
      "Ti guido ad aggiungere la tua lista, configurarla e impostare l'app. Ogni parte si può saltare e Indietro torna alla pagina precedente.",
  "Let's start": "Iniziamo",
  'Not now': "Non ora",
  'Setup walkthrough': "Guida alla configurazione",
  'Playlist, groups, the look and more, step by step':
      "Lista, gruppi, aspetto e altro, passo dopo passo",
  // First-setup walkthrough: profile, home and Sports Trak pages.
  "A kids profile only shows the groups you allow, and its settings ask for your PIN.":
      "Un profilo bambini mostra solo i gruppi che consenti e le sue impostazioni chiedono il tuo PIN.",
  "Add a kids profile":
      "Aggiungi un profilo bambini",
  "Add a team, then hold OK on a team in the standings to follow it. Back when you are done.":
      "Aggiungi una squadra, poi tieni premuto OK su una squadra in classifica per seguirla. Indietro quando hai finito.",
  "Add another kids profile":
      "Aggiungi un altro profilo bambini",
  "Add another profile":
      "Aggiungi un altro profilo",
  "Add leagues from the bank. OK shows or hides one of yours; hold OK to make it your favourite or send it back. Back when you are done.":
      "Aggiungi campionati dalla banca. OK mostra o nasconde uno dei tuoi; tieni premuto OK per renderlo preferito o rimandarlo indietro. Indietro quando hai finito.",
  "Choose a wallpaper":
      "Scegli uno sfondo",
  "Choose leagues":
      "Scegli i campionati",
  "Choose my teams":
      "Scegli le mie squadre",
  "Choose rows":
      "Scegli le righe",
  "Choose what you see when VesperTV opens.":
      "Scegli cosa vedi quando VesperTV si apre.",
  "Edit my profile":
      "Modifica il mio profilo",
  "Follow your teams to see their next games and scores first, and get a reminder when they play.":
      "Segui le tue squadre per vedere prima le loro prossime partite e i risultati, e ricevere un promemoria quando giocano.",
  "Give your profile a name and a picture. Each profile keeps its own favourites, history and settings.":
      "Dai al tuo profilo un nome e un'immagine. Ogni profilo conserva i propri preferiti, la cronologia e le impostazioni.",
  "Give yourself a name and a picture, and choose what VesperTV shows first when it opens.":
      "Dai a te stesso un nome e un'immagine e scegli cosa mostra per primo VesperTV all'apertura.",
  "Home shows rows: your recent channels, favourites, movies and more. Choose the ones you want to see.":
      "Home mostra delle righe: i canali recenti, i preferiti, i film e altro. Scegli quelle che vuoi vedere.",
  "How VesperTV starts":
      "Come si avvia VesperTV",
  "Is there a child watching?":
      "C'è un bambino che guarda?",
  "Live scores, schedules and standings for the leagues you follow, with the channel showing each game. Choose the leagues you want to see.":
      "Risultati in diretta, calendari e classifiche dei campionati che segui, con il canale che trasmette ogni partita. Scegli i campionati che vuoi vedere.",
  "Name the kids profile and pick a colour, then create it. Back when you are done.":
      "Dai un nome al profilo bambini e scegli un colore, poi crealo. Indietro quando hai finito.",
  "Name the new profile and create it. Back when you are done.":
      "Dai un nome al nuovo profilo e crealo. Indietro quando hai finito.",
  "Open Sports Trak on":
      "Apri Sports Trak su",
  "Open VesperTV on":
      "Apri VesperTV su",
  "Pick a picture, or send one from your phone. Back when you are done.":
      "Scegli un'immagine o inviane una dal telefono. Indietro quando hai finito.",
  "Put a picture of your own behind Home. You can send it from your phone. This is optional.":
      "Metti un'immagine tua dietro Home. Puoi inviarla dal telefono. È facoltativo.",
  "Set up a profile and a home screen?":
      "Configurare un profilo e una schermata Home?",
  "Set up my profile":
      "Configura il mio profilo",
  "Skip it":
      "Salta",
  "Skip the profile setup?":
      "Saltare la configurazione del profilo?",
  "Start on all your leagues, or on one favourite league. You can change this any time in Settings.":
      "Parti da tutti i tuoi campionati o da un campionato preferito. Puoi cambiarlo in qualsiasi momento nelle Impostazioni.",
  "Switch off the rows you do not want. Back when you are done.":
      "Disattiva le righe che non vuoi. Indietro quando hai finito.",
  "Type your name and save it, then pick a picture: send one from your phone or choose a photo. Back when you are done.":
      "Scrivi il tuo nome e salvalo, poi scegli un'immagine: inviane una dal telefono o scegli una foto. Indietro quando hai finito.",
  "You can do this later in Settings > Profiles.":
      "Potrai farlo più tardi in Impostazioni > Profili.",
  "Your profile":
      "Il tuo profilo",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Start a sync here, or join one with its link code. Press Back to go on.":
      "Avvia qui una sincronizzazione, o unisciti a una con il suo codice di collegamento. Premi Indietro per continuare.",
  "VesperTV on another device too?":
      "VesperTV anche su un altro dispositivo?",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Link one later with its code in Settings > Backup & devices > Sync.":
      "La sincronizzazione mantiene uguali playlist, preferiti, impostazioni e il punto in cui ti sei fermato su ogni dispositivo collegato. Collegane uno più tardi con il suo codice in Impostazioni > Backup e dispositivi > Sincronizzazione.",
  "Set up Sync":
      "Configura la sincronizzazione",
  "Skip devices":
      "Salta i dispositivi",
  "Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.":
      "Riproduci sulla TV: tieni premuto un canale, un film o un episodio su questo telefono e scegli Riproduci sulla TV per avviarlo su una TV con VesperTV.",
  "Your remote":
      "Il tuo telecomando",
  "A few things that make the remote nicer. All of them are optional and stay in Settings.":
      "Alcune cose che rendono il telecomando più comodo. Sono tutte facoltative e restano nelle Impostazioni.",
  "Scan the code with your phone for every remote move. Press Back to go on.":
      "Inquadra il codice con il telefono per vedere tutti i comandi del telecomando. Premi Indietro per continuare.",
  "Give a spare button on your remote a job. Press Back to go on.":
      "Assegna una funzione a un tasto libero del telecomando. Premi Indietro per continuare.",
  "How full the guide is shows here once your channels load.":
      "Qui vedrai quanto è completa la guida, quando i canali saranno caricati.",
  "{n} of {m} channels have a guide.":
      "{n} canali su {m} hanno una guida.",
  "Your playlist's own guide loads by itself and updates on its own. It shows what is on now and next on each channel.":
      "La guida della tua playlist si carica e si aggiorna da sola. Mostra cosa va in onda ora e dopo su ogni canale.",
  "Skip TV guide":
      "Salta la guida TV",
  "Tick the countries you want, pick Add, then press Back to go on.":
      "Spunta i paesi che vuoi, scegli Aggiungi e premi Indietro per continuare.",
  "Only {p} % of your channels have a guide. Free guides by country can fill many of the others: the countries your groups name are ticked already.":
      "Solo il {p} % dei tuoi canali ha una guida. Le guide gratuite per paese possono completarne molte altre: i paesi indicati dai tuoi gruppi sono già spuntati.",
  "Add free guides":
      "Aggiungi guide gratuite",
  "Guide updates":
      "Aggiornamenti della guida",
  "How often the guide downloads again. Every 12 hours suits most playlists; a slow box is happier with fewer updates.":
      "Ogni quanto la guida viene scaricata di nuovo. Ogni 12 ore va bene per la maggior parte delle playlist; un box lento preferisce meno aggiornamenti.",
  "The guide and your playlists stay fresh overnight, ready when you open the app.":
      "La guida e le tue playlist si aggiornano durante la notte, pronte quando apri l'app.",
  "Your own media server: Jellyfin, Emby, Plex or Silo.":
      "Il tuo server multimediale: Jellyfin, Emby, Plex o Silo.",
  "A V-Musik server: an Android box or computer with VesperTV shares its V-Musik. Add its address like a Jellyfin server.":
      "Un server V-Musik: un box Android o un computer con VesperTV condivide il suo V-Musik. Aggiungi il suo indirizzo come un server Jellyfin.",
  "Trakt or Simkl: your watch list and what you watched, as rows.":
      "Trakt o Simkl: la tua lista da guardare e ciò che hai visto, in righe.",
  "Media Hub plays films and shows from sources you add yourself. VesperTV comes with no content of its own. You can add them now or later in Settings > Media Hub sources.":
      "Media Hub riproduce film e serie da fonti che aggiungi tu. VesperTV non include contenuti propri. Puoi aggiungerle ora o più tardi in Impostazioni > Fonti Media Hub.",
  "Skip Media Hub":
      "Salta Media Hub",
  "Add a source, then press Back to go on.":
      "Aggiungi una fonte, poi premi Indietro per continuare.",
  "When you are done here, press Back to go on.":
      "Quando hai finito qui, premi Indietro per continuare.",
  "Skip V-Musik":
      "Salta V-Musik",
  "A longer swipe moves the selection: a light touch does nothing.":
      "Serve uno scorrimento più lungo per spostare la selezione: un tocco leggero non fa nulla.",
  "Right for most people. VesperTV starts on this one.":
      "Adatto alla maggior parte delle persone. VesperTV parte con questa impostazione.",
  "The lightest touch moves the selection.":
      "Il tocco più leggero sposta la selezione.",
  "Try a swipe after picking: it changes at once.":
      "Prova uno scorrimento dopo la scelta: cambia subito.",
  // Walkthrough: Basic or Advanced (2026-12-12).
  "How do you want to use VesperTV?":
      "Come vuoi usare VesperTV?",
  "Keep it simple, or have everything VesperTV can do. Both play your playlists the same way.":
      "Tienilo semplice, oppure avrai tutto ciò che VesperTV sa fare. Entrambi riproducono le tue playlist allo stesso modo.",
  "Basic":
      "Base",
  "Your typical basic IPTV player":
      "Il classico lettore IPTV di base",
  "The Universal Media Player":
      "Il lettore multimediale universale",
  "Live TV with the classic compact guide":
      "TV in diretta con la classica guida compatta",
  "Groups that fold away":
      "Gruppi che si richiudono",
  "Movies and TV Shows from your playlist":
      "Film e serie dalla tua playlist",
  "A plain look, without Refined finish":
      "Un aspetto semplice, senza Finitura raffinata",
  "No Home, profiles, {sports}, Media Hub or V-Musik":
      "Niente Home, profili, {sports}, Media Hub o V-Musik",
  "No Home, profiles, {sports} or Media Hub":
      "Niente Home, profili, {sports} o Media Hub",
  "Home with your own rows and profiles":
      "La Home con le tue file e i tuoi profili",
  "{sports}: live scores and the channel for each game":
      "{sports}: risultati in diretta e il canale di ogni partita",
  "The Media Hub: your own media servers and sources":
      "Il Media Hub: i tuoi server multimediali e le tue fonti",
  "Multiview: several channels at once":
      "Multiview: più canali insieme",
  "V-Musik: your music, in its own tab":
      "V-Musik: la tua musica, nella sua scheda",
  "You can switch any time in {place}.":
      "Puoi cambiare quando vuoi in {place}.",
  // Playback > Live TV (HVACMike, 2026-12-12).
  "Free the connection when you leave":
      "Libera la connessione quando esci",
  "With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.":
      "Con un canale in diretta, VesperTV libera la sua connessione al provider 2 minuti dopo che esci dall'app con il tasto Home, così un'altra TV o app può usare il tuo account. Al ritorno il canale riparte in diretta, un po' più lentamente del solito.",
  "With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.":
      "Con un canale in diretta in riproduzione, VesperTV libera la connessione al tuo provider appena esci dall'app (il tasto TV, un'altra app, il salvaschermo), così un'altra TV o app può usare il tuo account. Al ritorno il canale riparte in diretta.",
  // Apple parity: on-screen updates, network recordings on Home (2026-12-12).
  "Update while VesperTV is not in use":
      "Aggiorna quando VesperTV non è in uso",
  "While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Quando VesperTV resta sullo schermo senza che nessuno lo usi, la guida e le tue playlist si aggiornano secondo il solito programma, pronte al tuo ritorno. Mai mentre qualcosa è in riproduzione, in registrazione o suona V-Musik, né nei 30 minuti dopo il telecomando.",
  "The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.":
      "Le ultime registrazioni della tua cartella di rete, in una fila della Home. OK ne riproduce una. Solo per questo profilo.",
  // Posters > Make it your own (2026-12-12).
  "Posters":
      "Locandine",
  "Vertical":
      "Verticali",
  "Wide (16:9)":
      "Larghe (16:9)",
  "Make it your own…":
      "Personalizza…",
  "Card size, rounded corners, spacing and titles":
      "Dimensione delle schede, angoli arrotondati, spaziatura e titoli",
  "How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.":
      "Come si vedono film e serie nelle file e nelle griglie. Larghe: schede 16:9 più grandi con lo sfondo; un titolo senza sfondo mostra la locandina finché il fornitore non lo invia. Solo per questo profilo.",
  "Card size":
      "Dimensione schede",
  "Rounded corners":
      "Angoli arrotondati",
  "Card width":
      "Larghezza schede",
  "Card height":
      "Altezza schede",
  "Card spacing":
      "Spaziatura schede",
  "Show titles":
      "Mostra titoli",
  "Reset to default":
      "Ripristina predefiniti",
  "Apply":
      "Applica",
  "Discard":
      "Scarta",
  "Apply your changes?":
      "Applicare le modifiche?",
  "Title {n}":
      "Titolo {n}",
  "{count} per row · {gap} px between cards":
      "{count} per fila · {gap} px tra le schede",
  "Square":
      "Squadrati",
  "{n} px":
      "{n} px",
  "Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.":
      "Le modifiche si vedono prima qui. Applica le porta su ogni fila e griglia di film e serie, per questo profilo.",
  // V-Musik: Personalize (2026-12-12).
  "Personalize":
      "Personalizza",
  "Make V-Musik yours":
      "Rendi tuo V-Musik",
  "Step {n} of {total}":
      "Passo {n} di {total}",
  "Genres":
      "Generi",
  "Pick the kinds of music you like.":
      "Scegli i tipi di musica che ti piacciono.",
  "Optional: countries whose charts and artists you want to see.":
      "Facoltativo: i paesi di cui vuoi vedere classifiche e artisti.",
  "Pick artists you like: their songs and stations fill your Home.":
      "Scegli gli artisti che ti piacciono: i loro brani e le loro stazioni riempiono la tua Home.",
  "Search for an artist":
      "Cerca un artista",
  "{n} picked":
      "{n} scelti",
  "No artists found.":
      "Nessun artista trovato.",
  "Search for an artist you like.":
      "Cerca un artista che ti piace.",
  "Pick genres, artists and countries you like: Home starts from them.":
      "Scegli generi, artisti e paesi che ti piacciono: la Home parte da lì.",
  "Your artists":
      "I tuoi artisti",
  "From your picks":
      "Dalle tue scelte",
  "Based on your picks":
      "In base alle tue scelte",
  "Top in {country}":
      "Top in {country}",
  "Pick genres, artists and countries you like":
      "Scegli generi, artisti e paesi che ti piacciono",
  "Genres: {n}":
      "Generi: {n}",
  "Artists: {n}":
      "Artisti: {n}",
  "{range} (shown as SDR)": "{range} (mostrato in SDR)",
  // V-Musik Home chips switch (2026-12-12).
  "My genres":
      "I miei generi",
  // Stream sources: Same show (2026-12-12).
  "Also on":
      "Anche su",
  "Up/Down: browse · OK: watch · Left: sources":
      "Su/Giù: scorri · OK: guarda · Sinistra: fonti",
  "No other channel shows this now.":
      "Nessun altro canale lo trasmette ora.",
  "Load more ({n} more)":
      "Carica altri ({n} in più)",
  "Same episode":
      "Stesso episodio",
  // Movies / TV Shows: their own search (2026-12-12).
  'Show results in a grid': 'Mostra i risultati in griglia',
  'Show results in rows': 'Mostra i risultati in righe',
  "Search Movies":
      "Cerca film",
  "Search TV Shows":
      "Cerca serie TV",
  // Movies / TV Shows: search in the section (2026-12-12).
  "{n} movies":
      "{n} film",
  "{n} shows":
      "{n} serie",
  "No movies match this search.":
      "Nessun film corrisponde a questa ricerca.",
  "No shows match this search.":
      "Nessuna serie corrisponde a questa ricerca.",
  // TV PiP (2026-12-13)
  "PiP couldn't start on this box.":
      "Impossibile avviare il PiP su questo box.",
  "Back to VesperTV":
      "Torna a VesperTV",
  "Close PiP":
      "Chiudi PiP",
  "Move to another corner":
      "Sposta in un altro angolo",
  "Open the page":
      "Apri la pagina",
  "PiP closed: another app took the video decoder.":
      "PiP chiuso: un'altra app ha preso il decoder video.",
  "PiP keeps the picture in a corner over your other apps, which Android only allows once VesperTV has \"Display over other apps\": turn it on for VesperTV on the next page, then press PiP again.":
      "Il PiP tiene l'immagine in un angolo sopra le altre app, cosa che Android permette solo quando VesperTV ha \"Mostra sopra altre app\": attivalo per VesperTV nella pagina successiva, poi premi di nuovo PiP.",
  "PiP window":
      "Finestra PiP",
  "Playing in PiP":
      "In riproduzione nel PiP",
  "Press Home to leave VesperTV. OK on the channel brings it back to full screen.":
      "Premi Home per uscire da VesperTV. OK sul canale lo riporta a schermo intero.",
  "Size":
      "Dimensione",
  "Sound off":
      "Audio disattivato",
  "Sound on":
      "Audio attivato",
  "This box has no page to allow Display over other apps, so PiP can't work on it.":
      "Questo box non ha una pagina per consentire Mostra sopra altre app, quindi il PiP non può funzionare.",
  "VesperTV PiP":
      "VesperTV PiP",
  "Voice typing didn't work. Try again, or type.":
      "La dettatura non ha funzionato. Riprova, oppure scrivi.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols, and its microphone key types what you say. You can change it in Settings > Advanced > Device fixes.":
      "La tastiera di VesperTV scrive con il telecomando: lettere, numeri e simboli, e il suo tasto microfono scrive ciò che dici. Puoi cambiarla in Impostazioni > Avanzate > Correzioni dispositivo.",
  "Letters, numbers, symbols, and a microphone key where the box can type by voice":
      "Lettere, numeri, simboli e un tasto microfono se il dispositivo consente la dettatura",
  "Letters, numbers and symbols. Fire TV gives apps no voice typing: for the remote's microphone, keep the TV keyboard":
      "Lettere, numeri e simboli. Fire TV non dà la dettatura alle app: per il microfono del telecomando, tieni la tastiera della TV",
  // Frost theme (2026-12-14).
  "Frost theme": "Tema smerigliato",
  "Frosted glass panels over a soft glow in your theme colours, or over your Home wallpaper. Just for this profile.":
      "Pannelli in vetro smerigliato su un bagliore morbido nei colori del tuo tema, o sul tuo sfondo della Home. Solo per questo profilo.",
  "Remote: {phone}":
      "Telecomando: {phone}",
  "Allow {phone} to control VesperTV on this TV?":
      "Consentire a {phone} di controllare VesperTV su questa TV?",
  "Connecting to {tv}…":
      "Connessione a {tv}…",
  "{tv} didn't allow this phone":
      "{tv} non ha consentito questo telefono",
  "{tv} is asking about another phone. Try again.":
      "{tv} sta chiedendo per un altro telefono. Riprova.",
  "Pick a profile on {tv} first":
      "Scegli prima un profilo su {tv}",
  "Turn on Play on TV on {tv}":
      "Attiva «Riproduci sulla TV» su {tv}",
  "Not on the same Wi-Fi as {tv}":
      "Non sulla stessa Wi-Fi di {tv}",
  "Add to Home screen":
      "Aggiungi alla schermata Home",
  "This phone's home screen doesn't take shortcuts":
      "La schermata Home di questo telefono non accetta scorciatoie",
  "Choose a TV":
      "Scegli una TV",
  "No TV found on this Wi-Fi. Open VesperTV on your TV.":
      "Nessuna TV trovata su questa Wi-Fi. Apri VesperTV sulla TV.",
  "Sections":
      "Sezioni",
  "Edit order":
      "Modifica l'ordine",
  "Options":
      "Opzioni",
  "Recall":
      "Recenti",
  "Round trip":
      "Andata e ritorno",
  "Press to TV":
      "Pressione → TV",
  "Keep at least two tabs":
      "Lascia almeno due schede",
  "The same order as the tabs on the TV. Drag a tab under \"In More\" to put it in More.":
      "Lo stesso ordine delle schede sulla TV. Trascina una scheda sotto «In Altro» per metterla in Altro.",
  "In More":
      "In Altro",
  "Nothing is playing on the TV":
      "Niente in riproduzione sulla TV",
  "Arrows and OK":
      "Frecce e OK",
  "Type for the TV":
      "Scrivi per la TV",
  "Typing on the TV":
      "Scrittura sulla TV",
  "Drive VesperTV on your TV from this phone":
      "Controlla VesperTV sulla TV da questo telefono",
  "Enter the TV's address":
      "Inserisci l'indirizzo della TV",
  "Full screen on the TV":
      "Schermo intero sulla TV",
  "Add this page to your Home screen to keep the remote one tap away.":
      "Aggiungi questa pagina alla schermata Home per avere il telecomando a portata di tocco.",
  "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.":
      "Impossibile raggiungere la TV. VesperTV è aperto lì? Se il suo indirizzo è cambiato, scansiona di nuovo il suo codice QR.",
  "Scan the QR code on your TV: Settings > Backup & devices > Vesper Remote.":
      "Scansiona il codice QR sulla TV: Impostazioni > Backup e dispositivi > Vesper Remote.",
  "This TV no longer knows this phone. Scan the QR code on the TV again.":
      "Questa TV non riconosce più questo telefono. Scansiona di nuovo il codice QR sulla TV.",
  "This is another TV. Scan the QR code on the TV you want to use.":
      "È un'altra TV. Scansiona il codice QR sulla TV che vuoi usare.",
  "Vesper Remote uses the Play on TV switch, which is off on this TV.":
      "Vesper Remote usa l'interruttore Riproduci sulla TV, disattivato su questa TV.",
  "Turn on Play on TV":
      "Attiva Riproduci sulla TV",
  "Connect this TV to Wi-Fi to use Vesper Remote.":
      "Collega questa TV al Wi-Fi per usare Vesper Remote.",
  "Scan with your phone's camera: it becomes this TV's remote, no app needed.":
      "Scansiona con la fotocamera del telefono: diventa il telecomando di questa TV, senza app.",
  "Your phone and this TV on the same Wi-Fi. Add the page to the phone's Home screen to keep it.":
      "Il telefono e questa TV sulla stessa rete Wi-Fi. Aggiungi la pagina alla schermata Home del telefono per tenerla.",
  "Vesper Remote uses the Play on TV switch, which is off on this computer.":
      "Vesper Remote usa l'interruttore Riproduci sulla TV, disattivato su questo computer.",
  "Connect this computer to your home network to use Vesper Remote.":
      "Collega questo computer alla rete di casa per usare Vesper Remote.",
  "Scan with your phone's camera: it becomes this computer's remote, no app needed.":
      "Scansiona con la fotocamera del telefono: diventa il telecomando di questo computer, senza app.",
  "Your phone and this computer on the same home network. Add the page to the phone's Home screen to keep it.":
      "Il telefono e questo computer sulla stessa rete di casa. Aggiungi la pagina alla schermata Home del telefono per tenerla.",
  "Windows may ask the first time: allow VesperTV on private networks.":
      "La prima volta Windows potrebbe chiederlo: consenti VesperTV sulle reti private.",
  "Each code is new: every phone keeps its own. Play on TV > Forget allowed phones removes them.":
      "Ogni codice è nuovo: ogni telefono tiene il suo. Riproduci sulla TV > Dimentica i telefoni consentiti li rimuove.",
  "Your phone as the remote: scan a code, no app needed":
      "Il telefono come telecomando: scansiona un codice, senza app",
  // Setup through a phone (General).
  "A PIN for the TV (4 digits): it keeps the kids profile closed":
      "Un PIN per la TV (4 cifre): tiene chiuso il profilo bambini",
  "A child watches too: add a kids profile":
      "Guarda anche un bambino: aggiungi un profilo bambini",
  "Add a playlist first.":
      "Aggiungi prima una playlist.",
  "Add the playlist":
      "Aggiungi la playlist",
  "All set!":
      "Tutto pronto!",
  "Basic or Advanced":
      "Base o avanzata",
  "Checking the playlist…":
      "Controllo della playlist…",
  "Checking with your provider…":
      "Controllo con il tuo fornitore…",
  "Connect this TV to Wi-Fi first.":
      "Prima collega questa TV al Wi-Fi.",
  "Done with groups":
      "Gruppi completati",
  "EPG (XMLTV) URL (optional)":
      "URL EPG (XMLTV) (facoltativo)",
  "Each choice shows on the TV at once.":
      "Ogni scelta compare subito sulla TV.",
  "Enjoy VesperTV. Everything is in Settings on the TV.":
      "Buon divertimento con VesperTV. Tutto è nelle Impostazioni, sulla TV.",
  "Finish":
      "Fine",
  "Finish closes the setup on the TV. Everything stays in Settings there.":
      "Fine chiude la configurazione sulla TV. Tutto resta nelle Impostazioni.",
  "Hide the groups you never watch: a shorter guide, faster on small boxes. Nothing is deleted.":
      "Nascondi i gruppi che non guardi mai: una guida più corta, più veloce sui box piccoli. Non viene eliminato nulla.",
  "It opens in a new tab. Come back to this one when you are done.":
      "Si apre in una nuova scheda. Torna a questa quando hai finito.",
  "M3U playlist URL":
      "URL della playlist M3U",
  "Open the groups page":
      "Apri la pagina dei gruppi",
  "Pick at least one league.":
      "Scegli almeno un campionato.",
  "Scan the QR code on the TV: its setup walkthrough > Set up through my phone.":
      "Scansiona il codice QR sulla TV: la sua guida alla configurazione > Configura con il mio telefono.",
  "Scan with your phone's camera, on the same Wi-Fi. The whole setup is on the phone, and each step happens here at once.":
      "Scansiona con la fotocamera del telefono, sullo stesso Wi-Fi. Tutta la configurazione si fa sul telefono e ogni passaggio si applica qui subito.",
  "Set up through my phone":
      "Configura con il mio telefono",
  "Set up through your phone":
      "Configura con il tuo telefono",
  "Setup through your phone uses the Play on TV switch, which is off on this device.":
      "La configurazione con il tuo telefono usa l'interruttore Riproduci sulla TV, che è spento su questo dispositivo.",
  "Something went wrong. Try again.":
      "Qualcosa è andato storto. Riprova.",
  "The PIN is 4 digits.":
      "Il PIN è di 4 cifre.",
  "The TV and this page change at once.":
      "La TV e questa pagina cambiano insieme.",
  "The TV did not answer. Try again.":
      "La TV non ha risposto. Riprova.",
  "The TV's PIN":
      "Il PIN della TV",
  "The child's name":
      "Il nome del bambino",
  "The leagues you follow: live scores and the channel for each game.":
      "I campionati che segui: risultati in diretta e il canale di ogni partita.",
  "The setup is closed on {tv}. Pick Set up through my phone on its first setup page to go on.":
      "La configurazione è chiusa su {tv}. Scegli Configura con il mio telefono nella sua prima pagina di configurazione per continuare.",
  "Type a name.":
      "Scrivi un nome.",
  "Use the remote instead":
      "Usa invece il telecomando",
  "What VesperTV shows when it starts.":
      "Cosa mostra VesperTV all'avvio.",
  "What the kids profile can watch is picked on the TV: Settings > Profiles.":
      "Cosa può guardare il profilo bambini si sceglie sulla TV: Impostazioni > Profili.",
  "What your provider gave you: an Xtream Codes login or an M3U link. VesperTV comes with no channels.":
      "Quello che ti ha dato il tuo fornitore: un accesso Xtream Codes o un link M3U. VesperTV non include canali.",
  "Your name":
      "Il tuo nome",
  "Your phone":
      "Il tuo telefono",
  "skipped":
      "saltato",
  "{phone} is setting up this TV. Each step shows here.":
      "{phone} sta configurando questa TV. Ogni passaggio compare qui.",
  // News (lib/services/news/).
  "Adds a News tab: headlines from public news feeds for your country and region (Settings > News).":
      "Aggiunge una scheda Notizie: titoli dai feed di notizie pubblici del tuo paese e della tua regione (Impostazioni > Notizie).",
  "Adds a News tab: headlines, summaries and pictures from public news feeds (no full articles). OK on a story shows a code to read it on your phone and the live channels from your playlists that carry it.":
      "Aggiunge una scheda Notizie: titoli, sommari e immagini dai feed pubblici (nessun articolo completo). OK su una notizia mostra un codice per leggerla sul telefono e i canali in diretta delle tue playlist che la trasmettono.",
  "Adds your state, province or region's local news. A region with no outlet of its own reads Google News for that place.":
      "Aggiunge le notizie locali del tuo stato, provincia o regione. Una regione senza testate proprie usa Google News per quel luogo.",
  "BREAKING":
      "ULTIM'ORA",
  "Breaking news":
      "Ultim'ora",
  "Climate":
      "Clima",
  "Economy":
      "Economia",
  "Entertainment":
      "Spettacolo",
  "Gaming":
      "Videogiochi",
  "Headlines from public news feeds, by country and region.":
      "Titoli dai feed di notizie pubblici, per paese e regione.",
  "Health":
      "Salute",
  "Play/Pause: read it or watch it live":
      "Play/Pausa: leggila o guardala in diretta",
  "National":
      "Nazionale",
  "News tab":
      "Scheda Notizie",
  "No channel for this story in your playlists.":
      "Nessun canale per questa notizia nelle tue playlist.",
  "No stories here right now.":
      "Nessuna notizia qui al momento.",
  "Not on a Kids profile":
      "Non su un profilo Bambini",
  "OK: read the story · Hold OK: hide this outlet · Outlets and region: Settings > News":
      "OK: leggi la notizia · Tieni premuto OK: nascondi questa testata · Testate e regione: Impostazioni > Notizie",
  "Outlets":
      "Testate",
  "Politics":
      "Politica",
  "Region":
      "Regione",
  "Scan to read the whole story on your phone":
      "Scansiona per leggere la notizia completa sul telefono",
  "Science":
      "Scienza",
  "Tech":
      "Tecnologia",
  "This device's country":
      "Il paese di questo dispositivo",
  "Top stories":
      "In primo piano",
  "Topics":
      "Argomenti",
  "Where":
      "Dove",
  "While VesperTV is open, a small pop-up at the top left when three or more of your outlets put the same story at the top within half an hour. It never takes the remote.":
      "Mentre VesperTV è aperto, un piccolo avviso in alto a sinistra quando tre o più delle tue testate mettono la stessa notizia in cima entro mezz'ora. Non prende mai il telecomando.",
  "Whole country":
      "Tutto il paese",
  "just now":
      "adesso",
  "{n} h ago":
      "{n} h fa",
  "{n} min ago":
      "{n} min fa",
  "{outlet} hidden. Settings > News brings it back.":
      "{outlet} nascosta. Impostazioni > Notizie la riporta.",
  // The App Store subscription (lib/services/app_purchase.dart).
  "VesperTV subscription":
      "Abbonamento VesperTV",
  "Watch your own playlists, guide, Media Hub and Sports Trak on your iPhone, iPad and Apple TV.":
      "Guarda le tue playlist, la guida, Media Hub e Sports Trak su iPhone, iPad e Apple TV.",
  "Loading prices…":
      "Caricamento dei prezzi…",
  "The App Store didn't answer. Check the network and try again.":
      "L'App Store non ha risposto. Controlla la rete e riprova.",
  "Start the free trial":
      "Inizia la prova gratuita",
  "{trial}, then {renewal}.":
      "{trial}, poi {renewal}.",
  "Subscribe for {renewal}":
      "Abbonati a {renewal}",
  "Lifetime for {price}":
      "A vita per {price}",
  "Lifetime: pay once, no renewals.":
      "A vita: un solo pagamento, nessun rinnovo.",
  "Restore Purchases":
      "Ripristina acquisti",
  "Manage subscription":
      "Gestisci abbonamento",
  "Terms of Use":
      "Condizioni d'uso",
  "Privacy Policy":
      "Informativa sulla privacy",
  "Thank you! Enjoy VesperTV.":
      "Grazie! Buona visione con VesperTV.",
  "Waiting for approval. VesperTV opens up once it is approved.":
      "In attesa di approvazione. VesperTV si sblocca appena viene approvato.",
  "Nothing to restore on this Apple Account.":
      "Niente da ripristinare su questo Account Apple.",
  "On Apple TV: Settings > Users and Accounts > your account > Subscriptions.":
      "Su Apple TV: Impostazioni > Utenti e account > il tuo account > Abbonamenti.",
  "Scan to read it on your phone":
      "Scansiona per leggerlo sul telefono",
  "Payment is charged to your Apple Account. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the period. Manage or cancel it in your Apple Account settings.":
      "Il pagamento viene addebitato sul tuo Account Apple. L'abbonamento si rinnova automaticamente se non viene annullato almeno 24 ore prima della fine del periodo. Gestiscilo o annullalo nelle impostazioni del tuo Account Apple.",
  "{n}-day free trial":
      "Prova gratuita di {n} giorni",
  "{n}-week free trial":
      "Prova gratuita di {n} settimane",
  "{n}-month free trial":
      "Prova gratuita di {n} mesi",
  "{n}-year free trial":
      "Prova gratuita di {n} anni",
  "{price} a year":
      "{price} all'anno",
  "{price} a month":
      "{price} al mese",
  "{price} a week":
      "{price} a settimana",
  "Not subscribed":
      "Non abbonato",
  "Lifetime: thank you!":
      "A vita: grazie!",
  "Subscribed":
      "Abbonato",
  "Free trial until {date}":
      "Prova gratuita fino al {date}",
  "Subscribed until {date}":
      "Abbonato fino al {date}",
  "Videos play with the VesperTV subscription. Start the free trial with Subscription below, or later from Settings > Help.":
      "I video si guardano con l'abbonamento VesperTV. Inizia la prova gratuita con Abbonamento qui sotto, o più tardi da Impostazioni > Aiuto.",
  "Subscription":
      "Abbonamento",
  "Purchases are turned off on this device (Screen Time).":
      "Gli acquisti sono disattivati su questo dispositivo (Tempo di utilizzo).",
  "Open Settings > your name > Subscriptions.":
      "Apri Impostazioni > il tuo nome > Abbonamenti.",
  "Regions in {country}":
      "Regioni: {country}",
  "Adds this state, province or region's local news. Pick as many as you like. A region with no outlet of its own reads Google News for that place.":
      "Aggiunge le notizie locali di questo stato, provincia o regione. Scegline quante vuoi. Una regione senza testate proprie usa Google News per quel luogo.",
  "Regions in other countries":
      "Regioni di altri paesi",
  "Add a region from another country":
      "Aggiungi una regione di un altro paese",
  "For a region across a border: its local news joins your feed, your country stays the main one.":
      "Per una regione oltre un confine: le sue notizie locali si aggiungono, il tuo paese resta il principale.",
  "Read the full story":
      "Leggi la notizia completa",
  "This story can't be shown here, scan to read it on your phone.":
      "Questa notizia non si può mostrare qui, scansiona per leggerla sul telefono.",
  "Read on {outlet}":
      "Leggi su {outlet}",
  "PiP window style":
      "Stile della finestra PiP",
  "How the player's PiP plays over other apps. Automatic: VesperTV's own window when the box allows Display over other apps, else Android's picture in picture. Google TV's home screen hides VesperTV's window: pick Android's picture in picture there.":
      "Come il PiP del lettore viene riprodotto sopra le altre app. Automatica: la finestra di VesperTV quando il dispositivo consente Mostra sopra altre app, altrimenti il picture-in-picture di Android. La schermata Home di Google TV nasconde la finestra di VesperTV: lì scegli il picture-in-picture di Android.",
  "VesperTV's window":
      "La finestra di VesperTV",
  "Android's picture in picture":
      "Il picture-in-picture di Android",
  "This box doesn't offer it":
      "Questo dispositivo non lo offre",
  "On this box: {style}.":
      "Su questo dispositivo: {style}.",
  "No PiP":
      "Nessun PiP",
  "Profiles on this device":
      "Profili su questo dispositivo",
  "The profile in use stays on this device. Switch to another one first.":
      "Il profilo in uso resta su questo dispositivo. Passa prima a un altro.",
  "At least one profile stays on this device.":
      "Almeno un profilo resta su questo dispositivo.",
  "Choose the profiles this device offers in \"Who is watching?\" and on Home. The others stay in the sync: their favourites and watch history keep syncing, and they can be shown here again at any time. A profile made on another device shows here from the next start.":
      "Scegli i profili che questo dispositivo offre in «Chi sta guardando?» e nella Home. Gli altri restano nella sincronizzazione: preferiti e cronologia continuano a sincronizzarsi e puoi mostrarli di nuovo qui quando vuoi. Un profilo creato su un altro dispositivo compare qui al prossimo avvio.",
  "Not on this device":
      "Non su questo dispositivo",
  "Show here":
      "Mostra qui",
  "It is deleted on every device in sync, also where it is not shown.":
      "Viene eliminato su tutti i dispositivi sincronizzati, anche dove non è mostrato.",
  "Show \"{name}\" on this device?":
      "Mostrare «{name}» su questo dispositivo?",
  "This profile is not on this device. Show it here to switch to it.":
      "Questo profilo non è su questo dispositivo. Mostralo qui per passare a esso.",
  "Show on this device":
      "Mostra su questo dispositivo",
  "The profile in use stays on this device.":
      "Il profilo in uso resta su questo dispositivo.",
  "Off: not in \"Who is watching?\" or on Home here. It keeps syncing.":
      "Disattivato: non compare in «Chi sta guardando?» né nella Home qui. Continua a sincronizzarsi.",
  "Read it":
      "Leggi ad alta voce",
  "Stop reading":
      "Interrompi lettura",
  "Volume up":
      "Alza volume",
  "Volume down":
      "Abbassa volume",
  "Muted":
      "Muto",
  'Box volume':
      "Volume del box",
  'VesperTV volume':
      "Volume di VesperTV",
  "VesperTV's volume: {n}%":
      "Volume di VesperTV: {n}%",
  "VesperTV's sound is off":
      "L'audio di VesperTV è disattivato",
  'Show on its own row': 'Mostra in una riga tutta sua',
  'Its games of the next 7 days in {tab}, every competition':
      'Le sue partite dei prossimi 7 giorni in {tab}, tutte le competizioni',
  'Touch pad': 'Touchpad',
  'D-pad': 'Croce direzionale',
  'Swipe to move, tap for OK': 'Scorri per muoverti, tocca per OK',
  "This channel's protection (DRM) couldn't be opened on this device, so its picture can't play. Check that your playlist's keys for it are current; if another app plays it here, please report it with a photo of the technical details below.":
      "La protezione (DRM) di questo canale non si è potuta aprire su questo dispositivo, quindi la sua immagine non può essere riprodotta. Controlla che le chiavi della tua playlist per questo canale siano aggiornate; se un'altra app lo riproduce qui, segnalalo con una foto dei dettagli tecnici qui sotto.",
  'This event starts at {time}.': 'Questo evento inizia alle {time}.',
  'This event starts tomorrow at {time}.': 'Questo evento inizia domani alle {time}.',
  'This event starts on {date} at {time}.': 'Questo evento inizia il {date} alle {time}.',
  // Update content at a set time (ContentUpdateTime).
  'Update content at a set time': 'Aggiorna a un orario fisso',
  'Every playlist and the guide update at this time each day, on every device of your sync (a few minutes apart). Off: only on the schedule above.': 'Ogni playlist e la guida si aggiornano a quest\'ora ogni giorno, su tutti i dispositivi della tua sincronizzazione (a pochi minuti di distanza). Disattivato: solo secondo la pianificazione qui sopra.',
  'No set time': 'Nessun orario fisso',
  // Sync: what each device syncs, the mother ship.
  "Its profiles show here once it has synced with this version of VesperTV.": "I suoi profili compaiono qui quando si sarà sincronizzato con questa versione di VesperTV.",
  "Your playlists, their guides, channel links and content updates.": "Le tue playlist, le loro guide, i collegamenti dei canali e gli aggiornamenti dei contenuti.",
  "Favourites & groups": "Preferiti e gruppi",
  "Favourites, hidden and own groups, group colours and channel order.": "Preferiti, gruppi nascosti e personali, colori dei gruppi e ordine dei canali.",
  "Where you stopped, Continue Watching, the watch list and recent searches.": "Dove ti sei fermato, Continua a guardare, la lista da vedere e le ricerche recenti.",
  "The look, tabs, Home rows, the guide and every setting not listed here.": "L'aspetto, le schede, le righe della Home, la guida e ogni impostazione non elencata qui.",
  "Audio and subtitle choices, the player, Multiview and startup.": "Scelte di audio e sottotitoli, il lettore, Multiview e l'avvio.",
  "Media Hub sources, rows and favourites, and your TMDB key.": "Fonti, righe e preferiti del Media Hub, e la tua chiave TMDB.",
  "Leagues, My Teams, channel picks and alerts.": "Campionati, Le mie squadre, canali scelti e avvisi.",
  "Your music library and V-Musik settings.": "La tua libreria musicale e le impostazioni di V-Musik.",
  "Locked by the mother ship.": "Bloccato dalla nave madre.",
  "Locked by the mother ship ({name}).": "Bloccato dalla nave madre ({name}).",
  "Only the mother ship can change another device.": "Solo la nave madre può modificare un altro dispositivo.",
  "Sync {part} again": "Sincronizza di nuovo: {part}",
  "This device's own {part} will be replaced by the synced one.": "Ciò che questo dispositivo ha in «{part}» sarà sostituito dalla versione sincronizzata.",
  "The own {part} of {device} will be replaced by the synced one.": "Ciò che {device} ha in «{part}» sarà sostituito dalla versione sincronizzata.",
  "At least one profile stays on {device}.": "Almeno un profilo resta su {device}.",
  "Make this the mother ship": "Rendi questa la nave madre",
  "The mother ship can change what every device syncs and lock it. Each device can still change its own unless it is locked.": "La nave madre può modificare ciò che ogni dispositivo sincronizza e bloccarlo. Ogni dispositivo può ancora modificare il proprio, a meno che non sia bloccato.",
  "What this device syncs": "Cosa sincronizza questo dispositivo",
  "What {device} syncs": "Cosa sincronizza {device}",
  "A part that is off keeps the device's own copy: it isn't sent to your other devices and their changes don't arrive there. Profiles, the parental PIN and sync itself always sync.": "Una parte disattivata mantiene la copia propria del dispositivo: non viene inviata agli altri dispositivi e le loro modifiche non arrivano lì. I profili, il PIN parentale e la sincronizzazione stessa si sincronizzano sempre.",
  "This device is the mother ship": "Questo dispositivo è la nave madre",
  "Favourites, groups and history then only match playlists added the same way on each device.": "Preferiti, gruppi e cronologia corrispondono allora solo alle playlist aggiunte allo stesso modo su ogni dispositivo.",
  "Profiles on {device}": "Profili su {device}",
  "Lock this device's choices": "Blocca le scelte di questo dispositivo",
  "It can't change them itself.": "Non potrà modificarle da solo.",
  "Mother ship": "Nave madre",
  "Keeps its own: {parts}": "Tiene i propri: {parts}",
  // Settings > Sync, its own category (2026-12-17).
  "Sync is off":
      "La sincronizzazione è disattivata",
  "Sync is full":
      "La sincronizzazione è al completo",
  "Syncing…":
      "Sincronizzazione…",
  "The last sync didn't go through":
      "L'ultima sincronizzazione non è andata a buon fine",
  "Waiting for the internet":
      "In attesa di Internet",
  "In sync · {time}":
      "Sincronizzato · {time}",
  "Every device on this sync. Remove one you no longer use.":
      "Tutti i dispositivi di questa sincronizzazione. Rimuovi quello che non usi più.",
  "Who uses VesperTV on this device?":
      "Chi usa VesperTV su questo dispositivo?",
  "Send this device's changes and get the others' now.":
      "Invia ora le modifiche di questo dispositivo e ricevi quelle degli altri.",
  "Add a device":
      "Aggiungi un dispositivo",
  "Show a code to type or scan on the other device.":
      "Mostra un codice da digitare o scansionare sull'altro dispositivo.",
  "What this device syncs and which profiles it shows.":
      "Cosa sincronizza questo dispositivo e quali profili mostra.",
  "Where the sync is stored, the recovery code, reset and stop.":
      "Dove è conservata la sincronizzazione, il codice di recupero, reimpostare e interrompere.",
  "Answer one question to start syncing.":
      "Rispondi a una domanda per iniziare a sincronizzare.",
  "Just me":
      "Solo io",
  "Only you use VesperTV here. Your setup follows you to your other devices.":
      "Solo tu usi VesperTV qui. La tua configurazione ti segue sugli altri dispositivi.",
  "My household":
      "La mia famiglia",
  "Several people use VesperTV here. Everyone's profiles follow to your other devices.":
      "Più persone usano VesperTV qui. I profili di tutti passano sugli altri dispositivi.",
  "Turn off a part this device keeps to itself.":
      "Disattiva una parte che questo dispositivo tiene per sé.",
  "Which profiles this device shows.":
      "I profili mostrati da questo dispositivo.",
  "Where the sync is stored":
      "Dove è conservata la sincronizzazione",
  "The way back in if you lose all your devices. Keep it somewhere safe.":
      "Il modo per rientrare se perdi tutti i dispositivi. Conservalo in un posto sicuro.",
  "Every other device stops syncing until you add it again.":
      "Tutti gli altri dispositivi smettono di sincronizzare finché non li aggiungi di nuovo.",
  "I have a code from another device":
      "Ho un codice da un altro dispositivo",
  "Another device already syncs: join it with its code.":
      "Un altro dispositivo sincronizza già: unisciti con il suo codice.",
  "On the other device, open Settings > Sync > I have a code from another device.":
      "Sull'altro dispositivo, apri Impostazioni > Sincronizzazione > Ho un codice da un altro dispositivo.",
  "This code works for one device, once. Create a new code to add another device.":
      "Questo codice vale per un dispositivo, una volta. Crea un nuovo codice per aggiungere un altro dispositivo.",
  "Sync is on. Your recovery code is in Settings > Sync > Advanced.":
      "La sincronizzazione è attiva. Il codice di recupero è in Impostazioni > Sincronizzazione > Avanzate.",
  "This device can change what every device syncs.":
      "Questo dispositivo può cambiare cosa sincronizza ogni dispositivo.",
  "Keep your playlists, favourites, settings and where you stopped the same on every device. No account needed.":
      "Mantieni playlist, preferiti, impostazioni e il punto in cui ti sei fermato uguali su ogni dispositivo. Nessun account necessario.",
  "Press OK to sync now.":
      "Premi OK per sincronizzare ora.",
  "Both devices stay up to date. On the other device: Settings > Sync > Add a device, then enter its code here.":
      "Entrambi i dispositivi restano aggiornati. Sull'altro dispositivo: Impostazioni > Sincronizzazione > Aggiungi un dispositivo, poi inserisci qui il codice.",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Add one later with its code in Settings > Sync.":
      "La sincronizzazione mantiene playlist, preferiti, impostazioni e il punto in cui ti sei fermato uguali su ogni dispositivo collegato. Aggiungine uno più tardi con il suo codice in Impostazioni > Sincronizzazione.",
  // Settings > Sync > Profiles (2026-12-17).
  "a device":
      "un dispositivo",
  "Update VesperTV on {names} first":
      "Aggiorna prima VesperTV su {names}",
  "Syncs with the household":
      "Si sincronizza con la famiglia",
  "Its own sync · not synced yet on this device":
      "Sincronizzazione propria · non ancora sincronizzato su questo dispositivo",
  "Its own sync · {time}":
      "Sincronizzazione propria · {time}",
  "Its own sync":
      "Sincronizzazione propria",
  "Its own sync · on 1 device":
      "Sincronizzazione propria · su 1 dispositivo",
  "Its own sync · on {n} devices":
      "Sincronizzazione propria · su {n} dispositivi",
  "Each person's favourites, history and look, and the devices they use.":
      "Preferiti, cronologia e aspetto di ogni persona, e i dispositivi che usa.",
  "Sync {name} with the household again":
      "Sincronizza di nuovo {name} con la famiglia",
  "{name}'s favourites, history and look go back into the household's sync. Their own sync ends on every device.":
      "Preferiti, cronologia e aspetto di {name} tornano nella sincronizzazione della famiglia. La sua sincronizzazione propria termina su ogni dispositivo.",
  "Give {name} their own sync":
      "Dai a {name} una sincronizzazione propria",
  "{name}'s favourites, history and look will sync on their own. {name}'s devices join it by themselves.":
      "Preferiti, cronologia e aspetto di {name} si sincronizzeranno a parte. I dispositivi di {name} si uniscono da soli.",
  "The devices {name} uses, and what each one syncs for them.":
      "I dispositivi che usa {name} e cosa sincronizza ognuno per questa persona.",
  "Their settings go back into the household's sync.":
      "Le sue impostazioni tornano nella sincronizzazione della famiglia.",
  "Their favourites, history and look sync on their own.":
      "Preferiti, cronologia e aspetto si sincronizzano a parte.",
  "{name}'s devices":
      "Dispositivi di {name}",
  "The devices that show {name}. OK on one: what it syncs for {name}.":
      "I dispositivi che mostrano {name}. OK su uno: cosa sincronizza per {name}.",
  "this device":
      "questo dispositivo",
  "Off for everyone on this device":
      "Disattivato per tutti su questo dispositivo",
  "Change this on that device, or from the mother ship":
      "Modificalo su quel dispositivo o dalla nave madre",
  "{name}'s own {part} on {device} will be replaced by the synced one.":
      "{part} di {name} su {device} sarà sostituito da quello sincronizzato.",
  "Remove {name} from this device":
      "Rimuovi {name} da questo dispositivo",
  "Remove {name} from {device}":
      "Rimuovi {name} da {device}",
  "{name} no longer shows on {device}. Their settings stay in the sync and on their other devices.":
      "{name} non appare più su {device}. Le sue impostazioni restano nella sincronizzazione e sugli altri dispositivi.",
  "{name} on {device}":
      "{name} su {device}",
  "A part that is off keeps {name}'s own copy on {device}: it isn't sent to {name}'s other devices and their changes don't arrive there.":
      "Una parte disattivata mantiene la copia di {name} su {device}: non viene inviata agli altri dispositivi di {name} e le loro modifiche non arrivano lì.",
  // Settings > Sync > Profiles: sharing (2026-12-17).
  "Shared profile":
      "Profilo condiviso",
  "Shared from another home":
      "Condiviso da un'altra casa",
  "Change {name}'s key":
      "Cambia la chiave di {name}",
  "Every TV {name} was shared to stops getting {name}'s favourites and history. {name}'s own devices keep working.":
      "Ogni TV con cui {name} è stato condiviso smette di ricevere preferiti e cronologia di {name}. I dispositivi di {name} continuano a funzionare.",
  "Remove from this TV":
      "Rimuovi da questa TV",
  "{name} leaves this TV. Nothing changes in {name}'s own home.":
      "{name} lascia questa TV. Nella casa di {name} non cambia nulla.",
  "Its settings here go with it. Nothing changes in its own home.":
      "Le sue impostazioni qui se ne vanno con lui. Nella sua casa non cambia nulla.",
  "Share on another TV":
      "Condividi su un'altra TV",
  "Show a code for a TV in another home: only {name} goes there.":
      "Mostra un codice per una TV di un'altra casa: ci va solo {name}.",
  "Stops sharing with every other home's TV at once.":
      "Smette subito di condividere con le TV delle altre case.",
  "Remove {name} from that TV":
      "Rimuovi {name} da quella TV",
  "That TV stops getting {name}'s favourites and history. Sharing again needs a new code.":
      "Quella TV smette di ricevere preferiti e cronologia di {name}. Per condividere di nuovo serve un nuovo codice.",
  "Shared to another home":
      "Condiviso con un'altra casa",
  "Add a profile from another home":
      "Aggiungi un profilo da un'altra casa",
  "Someone shared their profile with this TV: type its code.":
      "Qualcuno ha condiviso il suo profilo con questa TV: digita il codice.",
  "On the other TV: Settings > Sync > Add a profile from another home, then type this code.":
      "Sull'altra TV: Impostazioni > Sincronizzazione > Aggiungi un profilo da un'altra casa, poi digita questo codice.",
  "Switch to {name}":
      "Passa a {name}",
  "{name} is on this TV now.":
      "{name} è ora su questa TV.",
  "That profile is already on {max} devices. Remove it from one of them first.":
      "Quel profilo è già su {max} dispositivi. Rimuovilo prima da uno di essi.",
  "Your sync is at its limit of {max} devices. Remove one in Devices to make room.":
      "La tua sincronizzazione ha raggiunto il limite di {max} dispositivi. Rimuovine uno in Dispositivi per fare spazio.",
  "That code is wrong or has expired. Ask for a new one on the other TV.":
      "Il codice è sbagliato o scaduto. Chiedine uno nuovo sull'altra TV.",
  "Add the profile":
      "Aggiungi il profilo",
  // Settings > Sync > Profiles: Kids PIN and guardians (2026-12-17).
  "Remove {name}'s PIN":
      "Rimuovi il PIN di {name}",
  "Leaving {name} then asks this home's PIN only.":
      "Per uscire da {name} servirà solo il PIN di questa casa.",
  "Give {name} a PIN first: that home doesn't know yours.":
      "Prima dai un PIN a {name}: quella casa non conosce il tuo.",
  "Change {name}'s PIN":
      "Cambia il PIN di {name}",
  "Give {name} their own PIN":
      "Dai a {name} un PIN proprio",
  "Asked when leaving {name}, on every TV. This home's PIN works too.":
      "Richiesto per uscire da {name}, su ogni TV. Anche il PIN di questa casa funziona.",
  "Guardians":
      "Tutori",
  "a profile":
      "un profilo",
  "None yet":
      "Nessuno per ora",
  "Remove {name} as a guardian":
      "Rimuovi {name} dai tutori",
  "{name} then needs the PIN to open {kid}'s page.":
      "{name} avrà poi bisogno del PIN per aprire la pagina di {kid}.",
  "A guardian can change what {name} may see, {name}'s PIN and key, on any TV, without the PIN.":
      "Un tutore può cambiare cosa può vedere {name}, il PIN e la chiave di {name}, su qualsiasi TV, senza il PIN.",
  "OK: remove":
      "OK: rimuovi",
  "Add a guardian":
      "Aggiungi un tutore",
  "Who looks after {name}?":
      "Chi si occupa di {name}?",
  // Settings > Sync > Profiles: an old device in the way (2026-12-17).
  "Open Sync > Devices":
      "Apri Sincronizzazione > Dispositivi",
  // A playlist that belongs to one profile (2026-12-17).
  "Everyone in this home":
      "Tutti in questa casa",
  "Just me ({name})":
      "Solo io ({name})",
  "Belongs to":
      "Appartiene a",
  "Who is this playlist for?":
      "Per chi è questa playlist?",
  "A playlist for one person shows only on their profile, and goes with them to their other devices.":
      "Una playlist per una sola persona compare solo sul suo profilo e la segue sugli altri dispositivi.",
  // Sync words for a person alone (2026-12-17).
  "Syncs with your devices":
      "Si sincronizza con i tuoi dispositivi",
  "Sync {name} with the others again":
      "Sincronizza di nuovo {name} con gli altri",
  "{name}'s favourites, history and look go back into the main sync. Their own sync ends on every device.":
      "Preferiti, cronologia e aspetto di {name} tornano nella sincronizzazione principale. La sua sincronizzazione propria termina su ogni dispositivo.",
  "Their settings go back into the main sync.":
      "Le sue impostazioni tornano nella sincronizzazione principale.",
  // AI apps add sources (add_source) and keep only some countries.
  'An AI app wants to add the playlist {name} ({host}).': 'Un\'app di IA vuole aggiungere la playlist {name} ({host}).',
  'An AI app wants to add the media server {host}.': 'Un\'app di IA vuole aggiungere il server multimediale {host}.',
  'An AI app wants to sign in to Plex on this TV.': 'Un\'app di IA vuole accedere a Plex su questa TV.',
  'An AI app wants to add {count} Media Hub add-ons.': 'Un\'app di IA vuole aggiungere {count} componenti aggiuntivi al Media Hub.',
  'An AI app wants to hide {count} groups of {playlist}.': 'Un\'app di IA vuole nascondere {count} gruppi di {playlist}.',
  // Settings > Appearance > Live TV > Search in hidden groups (2026-12-17).
  "Search in hidden groups": "Cerca nei gruppi nascosti",
  "Search also finds the channels, movies and shows of the groups you hid. Channels you hid one by one and groups locked with the PIN stay out. Never on a Kids profile. Saved for this viewer.":
      "La ricerca trova anche i canali, i film e le serie dei gruppi che hai nascosto. I canali nascosti uno per uno e i gruppi bloccati con il PIN restano esclusi. Mai su un profilo Bambini. Salvato per questo profilo.",
  // The Sync page: tabs and cards, How sync works (2026-12-18).
  "Five short slides, for someone new to sync.":
      "Cinque brevi slide, per chi non ha mai sincronizzato.",
  "Start syncing":
      "Inizia a sincronizzare",
  "New to sync? See how it works":
      "Nuovo? Scopri come funziona",
  "Your sync":
      "La tua sincronizzazione",
  "1 device":
      "1 dispositivo",
  "{n} devices":
      "{n} dispositivi",
  "1 profile":
      "1 profilo",
  "Computer":
      "Computer",
  "Device":
      "Dispositivo",
  "VesperTV {version}":
      "VesperTV {version}",
  "Needs the newer VesperTV for profile syncs":
      "Serve la nuova versione di VesperTV per sincronizzare i profili",
  "What it syncs":
      "Cosa sincronizza",
  "No device limit.":
      "Nessun limite di dispositivi.",
  "With your devices":
      "Con i tuoi dispositivi",
  "With the household":
      "Con la famiglia",
  "It syncs with the home that shared it.":
      "Si sincronizza con la casa che l'ha condiviso.",
  "Their favourites, history and look sync on their own, to the devices that show this profile.":
      "Preferiti, cronologia e aspetto si sincronizzano a parte, sui dispositivi che mostrano questo profilo.",
  "Their favourites, history and look sync to all your devices.":
      "Preferiti, cronologia e aspetto si sincronizzano su tutti i tuoi dispositivi.",
  "Their favourites, history and look sync with the rest of the household.":
      "Preferiti, cronologia e aspetto si sincronizzano con il resto della famiglia.",
  "On {devices}":
      "Su {devices}",
  "Change how {name} syncs":
      "Cambia come si sincronizza {name}",
  "Where it's kept":
      "Dove viene conservata",
  "Recovery":
      "Recupero",
  "How sync works":
      "Come funziona la sincronizzazione",
  "One setup on every device":
      "Una sola configurazione su ogni dispositivo",
  "Your playlists, favourites and where you stopped watching are the same on each of your devices.":
      "Le tue playlist, i preferiti e il punto in cui ti sei fermato sono uguali su ogni dispositivo.",
  "Adding a device":
      "Aggiungere un dispositivo",
  "On a device that already syncs, choose Add a device. On the new one, choose I have a code, then type it or scan it.":
      "Su un dispositivo che sincronizza già, scegli Aggiungi un dispositivo. Su quello nuovo, scegli Ho un codice, poi scrivilo o scansionalo.",
  "A device can keep parts to itself":
      "Un dispositivo può tenere alcune parti per sé",
  "For example, a phone can keep its own look and still get your playlists and favourites.":
      "Per esempio, un telefono può avere un aspetto suo e ricevere comunque le tue playlist e i preferiti.",
  "A profile syncs with the household, gets its own sync, or is shared with another home.":
      "Un profilo si sincronizza con la famiglia, ha una sincronizzazione propria o è condiviso con un'altra casa.",
  "Private":
      "Privato",
  "Everything is locked on your devices before it leaves, and the server only keeps it locked. No account. It is kept on VesperTV's server (up to {max} devices) or on your own Tuliprox or Dispatcharr.":
      "Tutto viene bloccato sui tuoi dispositivi prima di partire, e il server lo conserva solo bloccato. Nessun account. È conservato sul server di VesperTV (fino a {max} dispositivi) o sul tuo Tuliprox o Dispatcharr.",
  // Sync: the profile path in the Profiles tab, why sharing waits (2026-12-18).
  "Type the 16-digit code shown on the other home's TV (its Settings > Sync > the Profiles tab > Change how … syncs > Share on another TV).":
      "Digita il codice di 16 cifre mostrato sulla TV dell'altra casa (Impostazioni > Sincronizzazione > scheda Profili > Cambia come si sincronizza … > Condividi su un'altra TV).",
  "Sharing and their own sync wait for: {device} (needs the newer VesperTV). Update it or remove it in Devices.":
      "La condivisione e la sincronizzazione propria aspettano: {device} (serve la nuova versione di VesperTV). Aggiornalo o rimuovilo in Dispositivi.",
  "Sharing and their own sync wait for: {devices} (they need the newer VesperTV). Update them or remove them in Devices.":
      "La condivisione e la sincronizzazione propria aspettano: {devices} (serve loro la nuova versione di VesperTV). Aggiornali o rimuovili in Dispositivi.",
  // Settings > Backup & devices > Storage.
  "Clearing posters & pictures…":
      "Eliminazione di locandine e immagini…",
  "Posters & pictures cleared.":
      "Locandine e immagini eliminate.",
  "No turned-off playlist keeps a catalog here.":
      "Nessuna playlist disattivata tiene un catalogo qui.",
  "Free space from turned-off playlists?":
      "Liberare lo spazio delle playlist disattivate?",
  "The movies, shows and channel lists of playlists that are turned off (about {size}) are deleted. Turn one back on and it downloads them again at its next content update.":
      "Film, serie ed elenchi dei canali delle playlist disattivate (circa {size}) vengono eliminati. Riattivandone una, li scarica di nuovo al prossimo aggiornamento dei contenuti.",
  "Free space":
      "Libera spazio",
  "Freeing space…":
      "Liberazione dello spazio…",
  "Turned-off playlists cleared.":
      "Playlist disattivate svuotate.",
  "Compacting the databases…":
      "Compattazione dei database…",
  "Not enough free space to compact. Free some space first.":
      "Spazio libero insufficiente per compattare. Libera prima un po' di spazio.",
  "The catalog is too big to compact safely on this device. Free space from turned-off playlists instead.":
      "Il catalogo è troppo grande per compattarlo in sicurezza su questo dispositivo. Libera invece lo spazio delle playlist disattivate.",
  "The databases are already compact.":
      "I database sono già compatti.",
  "{size} saved.":
      "{size} liberati.",
  "This device is low on space. The options below can help.":
      "Questo dispositivo ha poco spazio. Le opzioni qui sotto possono aiutare.",
  "VesperTV uses {size}.":
      "VesperTV usa {size}.",
  "VesperTV uses {size}. Free on this device: {free}.":
      "VesperTV usa {size}. Libero su questo dispositivo: {free}.",
  "Movies & shows catalog":
      "Catalogo di film e serie",
  "Posters & pictures":
      "Locandine e immagini",
  "Channel lists":
      "Elenchi dei canali",
  "Live pause copy (while a channel plays)":
      "Copia della pausa in diretta (mentre un canale è in riproduzione)",
  "Clear posters & pictures":
      "Elimina locandine e immagini",
  "{size}. They download again as they show.":
      "{size}. Si scaricano di nuovo quando compaiono.",
  "Free space from turned-off playlists":
      "Libera lo spazio delle playlist disattivate",
  "About {size}. Asks first; their catalog downloads again if you turn one back on.":
      "Circa {size}. Chiede prima; il loro catalogo si scarica di nuovo se ne riattivi una.",
  "Compact the databases now":
      "Compatta i database ora",
  "Rebuilds the catalog and guide files without their free space ({size} free inside them). On a big catalog it can take a minute or two.":
      "Ricostruisce i file del catalogo e della guida senza il loro spazio libero ({size} liberi al loro interno). Con un catalogo grande può richiedere un minuto o due.",
  "For small devices (off unless you turn them on)":
      "Per dispositivi piccoli (disattivate finché non le attivi)",
  "Smaller picture cache (about 60 MB)":
      "Cache immagini più piccola (circa 60 MB)",
  "Saves up to {size}. Posters you haven't seen in a while download again when they show, so a row can show empty cards for a moment.":
      "Risparmia fino a {size}. Le locandine che non vedi da un po' si scaricano di nuovo quando compaiono, quindi una riga può mostrare schede vuote per un attimo.",
  "Compact automatically when idle":
      "Compatta automaticamente quando inattivo",
  "Keeps the catalog and guide files small. It runs only when VesperTV isn't in use, and only when it takes a few seconds; a longer one is left to Compact the databases now.":
      "Mantiene piccoli i file del catalogo e della guida. Si avvia solo quando VesperTV non è in uso, e solo se richiede pochi secondi; una compattazione più lunga è lasciata a Compatta i database ora.",
  "Shorter TV guide":
      "Guida TV più corta",
  "Catch-up channels keep only the last 2 hours of the guide. Their past programmes come back after the next guide update when you turn this off.":
      "I canali con catch-up tengono solo le ultime 2 ore della guida. I loro programmi passati tornano dopo il prossimo aggiornamento della guida quando disattivi questa opzione.",
  "Saves about {size}. Catch-up channels keep only the last 2 hours of the guide, so their past programmes show no names. For people who don't use catch-up.":
      "Risparmia circa {size}. I canali con catch-up tengono solo le ultime 2 ore della guida, quindi i programmi passati non mostrano il nome. Per chi non usa il catch-up.",
  "This device is low on space. {path} can help.":
      "Questo dispositivo ha poco spazio. {path} può aiutare.",
  "What VesperTV keeps on this device, and room to free":
      "Cosa conserva VesperTV su questo dispositivo, e lo spazio da liberare",
  // Own Movies / TV Shows groups, the streaming-service sort.
  "An AI app wants to add {count} titles to your group {group}.":
      "Un'app di IA vuole aggiungere {count} titoli al tuo gruppo {group}.",
  "An AI app wants to remove {count} titles from your group {group}.":
      "Un'app di IA vuole togliere {count} titoli dal tuo gruppo {group}.",
  "An AI app wants to sort {count} titles into groups by streaming service.":
      "Un'app di IA vuole ordinare {count} titoli in gruppi per servizio di streaming.",
  "An AI app wants to hide the provider's categories in {tab}.":
      "Un'app di IA vuole nascondere le categorie del provider in {tab}.",
  "Sorting titles · {n} of {total}":
      "Ordinamento titoli · {n} di {total}",
  "Other services":
      "Altri servizi",
  "Not on a streaming service":
      "Su nessun servizio di streaming",
  "Show the provider's categories again":
      "Mostra di nuovo le categorie del provider",
  "Stop sorting titles":
      "Interrompi l'ordinamento dei titoli",
  "{group} deleted. Its titles stay in their categories.":
      "{group} eliminato. I suoi titoli restano nelle loro categorie.",
  "Where-to-watch data by JustWatch (via TMDB), not affiliated with VesperTV.":
      "Dati su dove guardare di JustWatch (tramite TMDB), non affiliato a VesperTV.",
  // Settings > Help > Reset VesperTV (2026-12-18).
  "Your backups and your other devices on the sync stay.":
      "I tuoi backup e gli altri dispositivi sincronizzati restano.",
  "Reset VesperTV":
      "Ripristina VesperTV",
  "Erase this device and start like a fresh install":
      "Cancella questo dispositivo e riparti come una nuova installazione",
  "Reset VesperTV isn't available on a Kids profile.":
      "Il ripristino di VesperTV non è disponibile su un profilo Bambini.",
  "Reset VesperTV is off while someone helps you through Remote assistance.":
      "Il ripristino di VesperTV è disattivato mentre qualcuno ti aiuta con l'assistenza remota.",
  "Couldn't erase VesperTV. Nothing was changed.":
      "Impossibile cancellare VesperTV. Non è stato cambiato nulla.",
  "Settings, playlists, profiles and their photos":
      "Impostazioni, playlist, profili e le loro foto",
  "The TV guide and the movie and show catalogs":
      "La guida TV e i cataloghi di film e serie",
  "Media Hub sources and every sign-in: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard":
      "Le fonti del Media Hub e tutti gli accessi: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard",
  "Recordings and downloads on this device, also those in VesperTV's folder on a USB drive or SD card":
      "Le registrazioni e i download su questo dispositivo, anche quelli nella cartella di VesperTV su una chiavetta USB o scheda SD",
  "Recordings and downloads kept in VesperTV's own storage":
      "Le registrazioni e i download salvati nello spazio di VesperTV",
  "Saved pictures, caches and the log":
      "Le immagini salvate, le cache e il log",
  "Your backups ({place})":
      "I tuoi backup ({place})",
  "Files on a network folder":
      "I file in una cartella di rete",
  "Files on a USB drive or SD card":
      "I file su una chiavetta USB o scheda SD",
  "Your other devices on the sync":
      "Gli altri dispositivi sincronizzati",
  "Close VesperTV and open it again. It starts like a fresh install.":
      "Chiudi VesperTV e riaprilo. Parte come una nuova installazione.",
  "Erases everything VesperTV keeps on this device. It then starts like a fresh install.":
      "Cancella tutto ciò che VesperTV conserva su questo dispositivo. Poi parte come una nuova installazione.",
  "What goes":
      "Cosa viene cancellato",
  "What stays":
      "Cosa resta",
  "Make a backup first":
      "Fai prima un backup",
  "Opens Backup & restore":
      "Apre Backup e ripristino",
  "Also take this device off the sync":
      "Togli anche questo dispositivo dalla sincronizzazione",
  "Frees its place for another device. Your other devices keep everything.":
      "Libera il suo posto per un altro dispositivo. Gli altri dispositivi conservano tutto.",
  "Erasing...":
      "Cancellazione...",
  "Erase and start fresh":
      "Cancella e riparti da zero",
  "VesperTV starts again on its own.":
      "VesperTV si riavvia da solo.",
  "VesperTV closes. Open it again to start fresh.":
      "VesperTV si chiude. Riaprilo per ripartire da zero.",
  "Then close VesperTV and open it again.":
      "Poi chiudi VesperTV e riaprilo.",
  "Erase everything on this device?":
      "Cancellare tutto su questo dispositivo?",
  "This can't be undone.":
      "Non si può annullare.",
  "Erase":
      "Cancella",
  // Settings > Appearance > Look > Deep blue (2026-12-18).
  "Deep blue":
      "Blu notte",
  "The original look on a deep night-sky blue with golden stars, and now and then a shooting star. Turns Frost theme and OLED black off. Just for this profile.":
      "L'aspetto originale su un blu da cielo notturno con stelle dorate e, ogni tanto, una stella cadente. Disattiva Tema smerigliato e Nero OLED. Solo per questo profilo.",
  "ESPN refused the VPN helper too: in your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "ESPN ha rifiutato anche l’assistente VPN: nella tua app VPN, lascia VesperTV VPN helper fuori dalla VPN (split tunneling).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the VPN helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN ha rifiutato questa connessione. Le VPN sono spesso bloccate: prova un altro server VPN, spegni la VPN o aggiungi l’assistente VPN (Impostazioni > Sports Trak) e lascialo fuori dalla VPN.",
  "Your VPN's address is blocked by the scores service. Add the free VesperTV VPN helper: it asks for the scores on your own connection, while VesperTV and your channels stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Il servizio dei risultati blocca l’indirizzo della tua VPN. Aggiungi l’assistente VPN gratuito di VesperTV: chiede i risultati sulla tua connessione, mentre VesperTV e i tuoi canali restano nella VPN. Poi lascialo fuori dalla VPN nella tua app VPN.",
  "Your VPN's address is blocked by the music service. Add the free VesperTV VPN helper: it looks songs up on your own connection, while VesperTV and your music stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Il servizio musicale blocca l’indirizzo della tua VPN. Aggiungi l’assistente VPN gratuito di VesperTV: cerca le canzoni sulla tua connessione, mentre VesperTV e la tua musica restano nella VPN. Poi lascialo fuori dalla VPN nella tua app VPN.",
  "Your VPN helper only does scores. Update it so V-Musik can look songs up through it too.":
      "Il tuo assistente VPN fa solo i risultati. Aggiornalo perché V-Musik cerchi le canzoni anche tramite lui.",
  "The VPN helper is installed but still inside the VPN. In your VPN app, leave VesperTV VPN helper out of the VPN: look for split tunneling, apps to bypass or exclude apps.":
      "L’assistente VPN è installato ma ancora dentro la VPN. Nella tua app VPN, lascia VesperTV VPN helper fuori dalla VPN: cerca split tunneling, app da escludere o escludi app.",
  "Add the VPN helper":
      "Aggiungi l’assistente VPN",
  "Update the VPN helper":
      "Aggiorna l’assistente VPN",
  "Open VPN settings":
      "Apri impostazioni VPN",
  "Open your VPN app and look for split tunneling (apps to bypass).":
      "Apri la tua app VPN e cerca lo split tunneling (app da escludere).",
  "Music refused on this VPN":
      "Musica rifiutata su questa VPN",
  "VPN helper installed":
      "Assistente VPN installato",
  "ESPN, where Sports Trak gets its scores, and V-Musik's song lookups refuse most VPN servers. The free VesperTV VPN helper is a small separate app: leave it out of your VPN (split tunneling) and those requests skip the VPN, while VesperTV, your channels and your music stay in it. It only does that, only for VesperTV.":
      "ESPN, da cui Sports Trak prende i risultati, e le ricerche di canzoni di V-Musik rifiutano la maggior parte dei server VPN. L’assistente VPN gratuito di VesperTV è una piccola app a parte: lascialo fuori dalla VPN (split tunneling) e quelle richieste evitano la VPN, mentre VesperTV, i tuoi canali e la tua musica ci restano. Fa solo questo, solo per VesperTV.",
  "The VPN helper is installed. In your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "L’assistente VPN è installato. Nella tua app VPN, lascia VesperTV VPN helper fuori dalla VPN (split tunneling).",
  "A QR code for a phone on the same Wi-Fi: live charts of the stream playing on this TV (download speed against what it needs, buffer, freezes, reconnects, source switches), the last 5, 15 or 60 minutes. The player's Stream info shows the same code.":
      "Un codice QR per un telefono sulla stessa Wi-Fi: grafici in diretta dello stream in riproduzione su questa TV (velocità di download rispetto a quanto richiede, buffer, blocchi, riconnessioni, cambi di sorgente), degli ultimi 5, 15 o 60 minuti. Le informazioni sullo stream del lettore mostrano lo stesso codice.",
  "Channel":
      "Canale",
  "Connections in use":
      "Connessioni in uso",
  "Delivery vs real time":
      "Consegna rispetto al tempo reale",
  "Frozen picture":
      "Immagine bloccata",
  "Live charts of the stream playing here":
      "Grafici in diretta dello stream in riproduzione qui",
  "Live charts on your phone (same Wi-Fi)":
      "Grafici in diretta sul telefono (stessa Wi-Fi)",
  "Longest wait for data (60 s)":
      "Attesa dati più lunga (60 s)",
  "Nothing is playing on the TV.":
      "Niente in riproduzione sulla TV.",
  "Nothing yet.":
      "Ancora niente.",
  "Picture changed":
      "Immagine cambiata",
  "Rebuffer":
      "Buffering",
  "Reconnect":
      "Riconnessione",
  "Restart loop":
      "Ciclo di riavvio",
  "Scan the code with a phone on the same Wi-Fi: it shows the stream playing on this TV, live: download speed against what the stream needs, the buffer, waits, freezes, reconnects and source switches, over the last 5, 15 or 60 minutes. Nothing leaves your home network, and it stops by itself 15 minutes after the phone closes it.":
      "Scansiona il codice con un telefono sulla stessa Wi-Fi: mostra lo stream in riproduzione su questa TV, in diretta: la velocità di download rispetto a quanto richiede lo stream, il buffer, le attese, i blocchi, le riconnessioni e i cambi di sorgente, degli ultimi 5, 15 o 60 minuti. Niente esce dalla tua rete di casa, e si ferma da solo 15 minuti dopo che il telefono lo chiude.",
  "Screen":
      "Schermo",
  "Source switch":
      "Cambio di sorgente",
  "Source switch in the stream":
      "Cambio di sorgente nello stream",
  "Stop the dashboard":
      "Ferma il pannello",
  "Stream dashboard":
      "Pannello dello stream",
  "Stream dashboard on your phone":
      "Pannello dello stream sul telefono",
  "The TV stopped the dashboard. Open it again on the TV.":
      "La TV ha fermato il pannello. Riaprilo sulla TV.",
  "Time jump":
      "Salto temporale",
  "Waiting for the TV…":
      "In attesa della TV…",
  "What happened":
      "Cosa è successo",
  "Average":
      "Media",
  "Highest":
      "Massimo",
  "Lowest":
      "Minimo",
  "Compare":
      "Confronta",
  "Live charts":
      "Grafici in diretta",
  "Longest wait for data":
      "Attesa più lunga dei dati",
  "Played for {time}":
      "Riprodotto per {time}",
  "Switch to another source of this channel to compare them here.":
      "Passa a un’altra fonte di questo canale per confrontarle qui.",
  "Bits per pixel":
      "Bit per pixel",
  "Copy {n}":
      "Copia {n}",
  "Data per pixel per frame: higher = less compressed. Compare it between copies with the same frame rate, or read it with fps.":
      "Dati per pixel per fotogramma: più alto = meno compresso. Confrontalo tra copie con la stessa frequenza dei fotogrammi, o leggilo insieme agli fps.",
  "{n} min":
      "{n} min",
  "Add {name} to":
      "Aggiungi {name} a",
  "Added to {group}":
      "Aggiunto a {group}",
  "Already in {group}":
      "Già in {group}",
  "Your own groups are full: remove some titles first.":
      "I tuoi gruppi sono pieni: togli prima qualche titolo.",
  "{group} created. Hold OK on a movie or show > Add to group… to add titles.":
      "{group} creato. Tieni premuto OK su un film o una serie > Aggiungi a un gruppo… per aggiungere titoli.",
  "These channels can't be moved here.":
      "Questi canali non si possono spostare qui.",
  "Favourites are sorted A–Z: pick Revert to original order to move.":
      "I preferiti sono in ordine dalla A alla Z: scegli Ripristina l’ordine originale per spostarli.",
  "The ticked channels aren't in this group.":
      "I canali selezionati non sono in questo gruppo.",
  "Move {count} channels to":
      "Sposta {count} canali in",
  "{count} moved to {group}":
      "{count} spostati in {group}",
  "Hide these groups":
      "Nascondi questi gruppi",
  "{count} groups hidden":
      "{count} gruppi nascosti",
  "Groups are sorted A–Z: switch to Provider order to move.":
      "I gruppi sono in ordine dalla A alla Z: passa a Ordine del fornitore per spostarli.",
  "Switch {tv} to your profile first, then try again.":
      "Passa prima {tv} al tuo profilo, poi riprova.",
  "{phone} wants to play for {profile}. Switch to {profile} first.":
      "{phone} vuole riprodurre qualcosa per {profile}. Passa prima a {profile}.",
  "another profile":
      "un altro profilo",
};

/// The texts that name debrid, torrent, usenet or Stremio-style add-on
/// services: never in an App Store build (`kAppStoreBinary`, lib/l10n/l10n.dart;
/// App Review 2.5.19, 2026-12-03).
const Map<String, String> kItStreams = {
  "Catalogs from Cinemeta": "Cataloghi da Cinemeta",
  "Posters and episode details may still use Cinemeta when this is off.":
      "Locandine e dettagli degli episodi possono usare Cinemeta anche quando questa opzione è disattivata.",
  'The Media Hub tab shows films and series from sources you add here. Any source that follows the catalog/stream add-on format works; a source that only offers streams by IMDb id gets its posters and episodes from Cinemeta. Only direct video links are played; torrent links are ignored.':
      'La scheda Media Hub mostra film e serie dalle fonti che aggiungi qui. Funziona qualsiasi fonte che segua il formato add-on catalogo/flusso; una fonte che offre solo flussi per id IMDb prende locandine ed episodi da Cinemeta. Si riproducono solo link video diretti; i link torrent vengono ignorati.',
  "Debrid accounts": "Account debrid",
  "To watch with your Real-Debrid or TorBox account, add a Media Hub source that uses it, such as Torrentio or AIOStreams set up with your debrid key. Its movies and shows then appear in the Media Hub.":
      "Per guardare con il tuo account Real-Debrid o TorBox, aggiungi una fonte Media Hub che lo usi, come Torrentio o AIOStreams configurato con la tua chiave debrid. I suoi film e serie compariranno poi nel Media Hub.",
  "Optional. Some debrid sources answer Play with a short \"being downloaded\" video while your account fetches the title. With your key here, VesperTV asks your account directly and puts a \"Ready\" tag on the poster as soon as the title is there. Without a key it still works: VesperTV asks the source again every minute.":
      "Facoltativo. Alcune fonti debrid rispondono a Riproduci con un breve video «in download» mentre il tuo account recupera il titolo. Con la tua chiave qui, VesperTV chiede direttamente al tuo account e mette l'etichetta «Pronto» sulla locandina appena il titolo è disponibile. Senza chiave funziona lo stesso: VesperTV richiede alla fonte ogni minuto.",
  "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Kept in VesperTV and only used to read your downloads list.":
      "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (chiave API). Conservata in VesperTV e usata solo per leggere l'elenco dei tuoi download.",
  "Real-Debrid API token": "Token API Real-Debrid",
  "TorBox API key": "Chiave API TorBox",
  "Check your source or debrid account (plan limits, active downloads), or pick another stream.":
      "Controlla la sorgente o l'account debrid (limiti del piano, download attivi) oppure scegli un altro flusso.",
  "Import from Stremio": "Importa da Stremio",
  "Couldn't reach Stremio. Check your internet connection.":
      "Impossibile raggiungere Stremio. Controlla la connessione a Internet.",
  "Couldn't read your Stremio add-ons. Try again.":
      "Impossibile leggere i tuoi add-on di Stremio. Riprova.",
  "Copy the add-ons from your Stremio account. Nothing is changed on your Stremio account.":
      "Copia gli add-on dal tuo account Stremio. Sul tuo account Stremio non cambia nulla.",
  "Then sign in to Stremio there. This page continues on its own.":
      "Poi accedi a Stremio da lì. Questa pagina prosegue da sola.",
  "Your Stremio account has no add-ons VesperTV can copy.":
      "Il tuo account Stremio non ha add-on che VesperTV possa copiare.",
  "Your Stremio add-ons. Untick any you don't want.":
      "I tuoi add-on di Stremio. Togli la spunta a quelli che non vuoi.",
  "Show Cinemeta catalog": "Mostra il catalogo Cinemeta",
  "Show the default Popular, New and Featured rows and Cinemeta search results. Turn off to browse only your own catalogs. Posters and episode details may still use Cinemeta.":
      "Mostra le righe predefinite Popolari, Novità e In evidenza e i risultati di ricerca di Cinemeta. Disattiva per sfogliare solo i tuoi cataloghi. Le locandine e i dettagli degli episodi potrebbero ancora usare Cinemeta.",
  "A link, Stremio, a media server or Trakt / Simkl":
      "Un link, Stremio, un server o Trakt / Simkl",
  "By luckynumb3rs (stremio-perfect-setup). Its tiles show once your AIOMetadata has the same catalogs.":
      "Di luckynumb3rs (stremio-perfect-setup). I suoi riquadri appaiono quando il tuo AIOMetadata ha gli stessi cataloghi.",
  "Torrents only": "Solo torrent",
  "Only torrent links were found, and {app} can't play torrents. Turn on a debrid service (Real-Debrid, TorBox…) in the add-on's settings so it sends direct links.":
      "Sono stati trovati solo link torrent e {app} non riproduce i torrent. Attiva un servizio debrid (Real-Debrid, TorBox…) nelle impostazioni del componente aggiuntivo perché fornisca link diretti.",
  "Usenet only": "Solo usenet",
  "Only usenet streams were found, and {app} plays usenet on Android only for now. Here, set the add-on to a usenet service that sends links (TorBox, Easynews, NzbDAV…).":
      "Sono stati trovati solo flussi usenet e per ora {app} riproduce usenet solo su Android. Qui, imposta il componente aggiuntivo su un servizio usenet che fornisca link (TorBox, Easynews, NzbDAV…).",
  "Opening the usenet file…": "Apertura del file usenet…",
  "New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta's catalog.":
      "Le nuove uscite digitali di film e serie nel Media Hub, con qualsiasi add-on che riproduce titoli IMDb. Funziona con o senza il catalogo Cinemeta.",
  // V-Musik's account and import, and Android-only YouTube texts.
  "On Fire TV sticks, a trailer that needs YouTube's own player plays full screen.":
      "Sui Fire TV Stick, un trailer che richiede il lettore di YouTube viene riprodotto a schermo intero.",
  "On: {app} can learn buttons like TV, YouTube or Prime. They keep their usual job outside {app}.":
      "Attivo: {app} può imparare tasti come TV, YouTube o Prime. Fuori da {app} fanno il loro solito lavoro.",
  "Off: to use buttons like TV, YouTube or Prime, turn on \"{name}\" in Android's Accessibility settings.":
      "Disattivo: per usare tasti come TV, YouTube o Prime, attiva \"{name}\" nelle impostazioni di accessibilità di Android.",
  "To use buttons like TV, YouTube or Prime, add the free \"{name}\" add-on, a small separate app. Press OK to download and install it.":
      "Per usare tasti come TV, YouTube o Prime, aggiungi il componente gratuito “{name}”, una piccola app separata. Premi OK per scaricarlo e installarlo.",
  "YouTube won't play trailers on this connection: it asks to confirm you're not a bot. Using a VPN? Try another server, or turn it off.":
      "YouTube non riproduce i trailer su questa connessione: chiede di confermare che non sei un bot. Usi una VPN? Prova un altro server o disattivala.",
  "Import from Spotify":
      "Importa da Spotify",
  "A public Spotify playlist or album: its songs are found on YouTube Music and saved as your playlist.":
      "Una playlist o un album pubblico di Spotify: i brani vengono cercati su YouTube Music e salvati come tua playlist.",
  "Spotify link":
      "Link di Spotify",
  "Spotify playlist or album link":
      "Link di una playlist o di un album di Spotify",
  "That isn't a Spotify playlist or album link.":
      "Questo non è il link di una playlist o di un album di Spotify.",
  "Couldn't read that Spotify link. Is the playlist public?":
      "Impossibile leggere quel link di Spotify. La playlist è pubblica?",
  "Turns loud songs down to YouTube Music's level.":
      "Abbassa i brani troppo forti al livello di YouTube Music.",
  "From YouTube Music.":
      "Da YouTube Music.",
  "YouTube Music didn't answer. Check the connection and try again.":
      "YouTube Music non ha risposto. Controlla la connessione e riprova.",
  "YouTube Music didn't answer. Try again.":
      "YouTube Music non ha risposto. Riprova.",
  "The music service is refusing this network: it asks to confirm you're not a bot. Try another network, like your phone's hotspot or a VPN. Already on a VPN? Try another server.":
      "Il servizio musicale rifiuta questa rete: chiede di confermare che non sei un bot. Prova un'altra rete, come l'hotspot del telefono o una VPN. Usi già una VPN? Prova un altro server.",
  "Removes the V-Musik tab (music from YouTube Music).":
      "Rimuove la scheda V-Musik (musica da YouTube Music).",
  "Spotify shows a playlist's first 100 songs: the rest weren't imported.":
      "Spotify mostra solo i primi 100 brani di una playlist: gli altri non sono stati importati.",
  "Signed out of YouTube Music on this device.":
      "Disconnesso da YouTube Music su questo dispositivo.",
  "YouTube Music account":
      "Account YouTube Music",
  "Signed in to YouTube Music":
      "Accesso a YouTube Music effettuato",
  "Add songs played here to my YouTube history":
      "Aggiungi i brani riprodotti qui alla mia cronologia di YouTube",
  "YouTube Music's own Quick picks then learn from what you play in V-Musik.":
      "Le Scelte rapide di YouTube Music imparano così da ciò che riproduci in V-Musik.",
  "YouTube Music signed this device out. Sign in again to see your own music.":
      "YouTube Music ha disconnesso questo dispositivo. Accedi di nuovo per vedere la tua musica.",
  "Optional: sign in to see your own Quick picks and mixes, liked songs, playlists, albums and artists from YouTube Music.":
      "Facoltativo: accedi per vedere le tue Scelte rapide e i tuoi mix, i brani che ti piacciono, playlist, album e artisti di YouTube Music.",
  "Checking with YouTube Music…":
      "Verifica con YouTube Music…",
  "Sign in to YouTube Music for {tv}":
      "Accedi a YouTube Music per {tv}",
  "Link YouTube Music on {tv}":
      "Collega YouTube Music su {tv}",
  "Your YouTube Music playlists":
      "Le tue playlist di YouTube Music",
  "Your YouTube Music albums":
      "I tuoi album di YouTube Music",
  "Artists you follow on YouTube Music":
      "Artisti che segui su YouTube Music",
  "YouTube Music account, bars, sound":
      "Account YouTube Music, barre, audio",
  "Your whole library, one playlist, or through YouTube Music":
      "Tutta la tua libreria, una playlist o tramite YouTube Music",
  "Importing from Spotify: {n} of {total}":
      "Importazione da Spotify: {n} di {total}",
  "Your whole Spotify library":
      "Tutta la tua libreria Spotify",
  "Liked Songs, every playlist, saved albums and artists, from Spotify's own data download.":
      "Brani che ti piacciono, tutte le playlist, album salvati e artisti, dal download dei dati di Spotify.",
  "Through your YouTube Music account":
      "Tramite il tuo account YouTube Music",
  "A transfer service copies Spotify to YouTube Music; sign in here and it shows in Library.":
      "Un servizio di trasferimento copia Spotify su YouTube Music; accedi qui e compare nella Libreria.",
  "That isn't Spotify's data download. Pick the ZIP from Spotify's email.":
      "Questo non è il download dei dati di Spotify. Scegli lo ZIP dell'email di Spotify.",
  "V-Musik finds every song on YouTube Music and fills your Library: Liked Songs, playlists, saved albums and artists. Nothing is sent to VesperTV, and no Spotify sign-in is needed.":
      "V-Musik trova ogni brano su YouTube Music e riempie la tua Libreria: brani che ti piacciono, playlist, album salvati e artisti. Non viene inviato nulla a VesperTV e non serve accedere a Spotify.",
  "1. Ask Spotify for your data":
      "1. Chiedi i tuoi dati a Spotify",
  "On spotify.com: Account > Privacy > Download your data. Tick Account data and ask for it. Spotify emails you a link when it's ready; it can take a few days.":
      "Su spotify.com: Account > Privacy > Download your data. Spunta Account data e richiedili. Spotify ti invia un link via email quando sono pronti; possono servire alcuni giorni.",
  "Spotify's privacy page":
      "Pagina privacy di Spotify",
  "Scan this with your phone, on the same Wi-Fi, and pick the ZIP from Spotify's email.":
      "Inquadra questo con il telefono, sullo stesso Wi-Fi, e scegli lo ZIP dell'email di Spotify.",
  "The ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Lo ZIP dell'email di Spotify (my_spotify_data.zip), o i file JSON al suo interno.",
  "Start my Quick picks from what I played on Spotify":
      "Crea le mie Scelte rapide da ciò che ho ascoltato su Spotify",
  "Also add them to my YouTube Music account":
      "Aggiungili anche al mio account YouTube Music",
  "Liked Songs and playlists, so the YouTube Music app has them too.":
      "Brani che ti piacciono e playlist, così li ha anche l'app YouTube Music.",
  "Each song is looked up on YouTube Music, so a big library takes a while ({n} songs). You can leave this page: it carries on while VesperTV is open.":
      "Ogni brano viene cercato su YouTube Music, quindi una libreria grande richiede un po' ({n} brani). Puoi lasciare questa pagina: continua finché VesperTV è aperto.",
  "Finding your songs on YouTube Music: {n} of {total}":
      "Ricerca dei tuoi brani su YouTube Music: {n} di {total}",
  "Adding to your YouTube Music account: {n} of {total}":
      "Aggiunta al tuo account YouTube Music: {n} di {total}",
  "{found} of {total} songs found on YouTube Music.":
      "{found} brani su {total} trovati su YouTube Music.",
  "Your Quick picks start from what you played on Spotify.":
      "Le tue Scelte rapide partono da ciò che hai ascoltato su Spotify.",
  "On your YouTube Music account: {liked} liked songs, {playlists} playlists.":
      "Sul tuo account YouTube Music: {liked} brani che ti piacciono, {playlists} playlist.",
  "YouTube Music stopped answering part way. Import the same file again later: only what's missing is added.":
      "YouTube Music ha smesso di rispondere a metà. Importa di nuovo lo stesso file più tardi: viene aggiunto solo ciò che manca.",
  "Not found on YouTube Music ({n})":
      "Non trovati su YouTube Music ({n})",
  "1. Copy Spotify to YouTube Music":
      "1. Copia Spotify su YouTube Music",
  "A transfer service such as TuneMyMusic or Soundiiz copies your Spotify playlists and liked songs to your YouTube Music account. Do it on your phone or computer. Their free plans copy a limited number of songs.":
      "Un servizio di trasferimento come TuneMyMusic o Soundiiz copia le tue playlist e i brani che ti piacciono di Spotify sul tuo account YouTube Music. Fallo dal telefono o dal computer. I loro piani gratuiti copiano un numero limitato di brani.",
  "2. Sign in to YouTube Music here":
      "2. Accedi qui a YouTube Music",
  "Your YouTube Music playlists, albums and artists show in Library, with Liked Music among the playlists.":
      "Le tue playlist, album e artisti di YouTube Music compaiono nella Libreria, con i brani che ti piacciono tra le playlist.",
  "Send your Spotify data to {tv}":
      "Invia i tuoi dati Spotify a {tv}",
  "Pick the ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Scegli lo ZIP dell'email di Spotify (my_spotify_data.zip), o i file JSON al suo interno.",
  "Signed out by YouTube Music: sign in again":
      "YouTube Music ti ha disconnesso: accedi di nuovo",
  "V-Musik downloads no songs: they play from YouTube Music.":
      "V-Musik non scarica brani: vengono riprodotti da YouTube Music.",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Add-ons, by their link (it ends with manifest.json). Several links at once work too.":
      "Add-on, tramite il loro link (finisce con manifest.json). Funzionano anche più link insieme.",
  "Import from Stremio: sign in once, then pick your add-ons.":
      "Importa da Stremio: accedi una volta, poi scegli i tuoi add-on.",
  "V-Musik is the music tab. Sign in for your own quick picks, playlists and library, or bring your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik è la scheda musica. Accedi per i tuoi suggerimenti rapidi, playlist e libreria, oppure porta le tue playlist Spotify. Entrambe sono facoltative e restano nelle impostazioni di V-Musik.",
  "V-Musik is the music tab. Connect your YouTube Music account to bring in your quick picks, playlists, likes and library, or import your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik è la scheda musica. Collega il tuo account YouTube Music per portare qui i tuoi suggerimenti rapidi, playlist, brani che ti piacciono e libreria, oppure importa le tue playlist Spotify. Entrambe sono facoltative e restano nelle impostazioni di V-Musik.",
  "Connect YouTube Music":
      "Collega YouTube Music",
};
