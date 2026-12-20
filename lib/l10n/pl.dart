/// Polish UI strings, keyed by the English text in the code (see l10n.dart).
///
/// Machine-authored, not native-reviewed. Keep every `{placeholder}` exactly as in the key.
/// `{s}` is an English-style plural "s" filled in by the code; Polish plurals
/// don't work that way, so those strings are rephrased without it.
/// A key ending in `#few` is the form for 2-4 (22-24, ...) used by `trPlural`;
/// the plain "other" key is the form for 5 and more.
const Map<String, String> kPl = {
  'Channel link':
      'Link do kanału',
  'Copy link':
      'Kopiuj link',
  'Link copied':
      'Skopiowano link',
  'Channel not found for this link':
      'Nie znaleziono kanału dla tego linku',
  'Title not found for this link':
      'Nie znaleziono tytułu dla tego linku',
  "Titles opened from other apps":
      "Tytuły otwierane z innych aplikacji",
  "When another app (a launcher such as Vesper Home) opens a movie or show that both Media Hub and your playlists have: ask each time, or open its Media Hub page or its playlist page right away. A title only one of them has opens there.":
      "Gdy inna aplikacja (launcher, np. Vesper Home) otwiera film lub serial, który mają zarówno Media Hub, jak i Twoje playlisty: pytaj za każdym razem albo od razu otwieraj jego stronę w Media Hub lub stronę w playliście. Tytuł, który ma tylko jedno z nich, otwiera się tam.",
  "My playlists":
      "Moje playlisty",
  'Opening this link on an Android device with VesperTV plays this channel. Use it in a remote or automation app.':
      'Otwarcie tego linku na urządzeniu z Androidem i VesperTV włącza ten kanał. Użyj go w aplikacji pilota lub automatyzacji.',
  "New episodes": "Nowe odcinki",
  "Notify me": "Powiadom mnie",
  "NEW": "NOWE",
  "Airs today": "Emisja dziś",
  "Airs tomorrow": "Emisja jutro",
  "Airs in {count} days": "Emisja za {count} dni",
  "{code} is available": "{code} jest dostępny",
  "{count} new episodes - {code} is available":
      "Nowe odcinki: {count} - {code} jest dostępny",
  "You'll be told when a new episode is out":
      "Dostaniesz powiadomienie, gdy pojawi się nowy odcinek",
  "New episode alerts off for this show":
      "Powiadomienia o nowych odcinkach tego serialu są wyłączone",
  "This show's Media Hub source was removed.":
      "Źródło Media Hub tego serialu zostało usunięte.",
  "Discord": "Discord",
  "Direct support through Discord": "Bezpośrednie wsparcie przez Discord",
  "Questions, help with setup, feature ideas and release news: join the VesperTV community on Discord.":
      "Pytania, pomoc w konfiguracji, pomysły na funkcje i nowości o wydaniach: dołącz do społeczności VesperTV na Discordzie.",
  "VesperTV is free, with no ads. See how you can help keep it running.":
      "VesperTV jest darmowy i bez reklam. Zobacz, jak możesz pomóc w jego utrzymaniu.",
  "Show a test popup": "Pokaż testowe powiadomienie",
  "A sample goal alert for 8 seconds.":
      "Przykładowy alert o golu przez 8 sekund.",
  "Guide": "Przewodnik",
  "Live TV guide layout, full-screen video, compact rows":
      "Układ przewodnika Live TV, wideo na pełnym ekranie, kompaktowe wiersze",
  "{n} titles": "Tytuły: {n}",
  "No game at this time": "Brak meczu w tym czasie",
  "Wide cards": "Szerokie karty",
  "Movies and TV Shows rows show bigger 16:9 cards with the backdrop. A title without one shows its poster until the provider sends it.":
      "Wiersze Filmy i Seriale pokazują większe karty 16:9 z tłem. Tytuł bez tła pokazuje plakat, dopóki dostawca go nie przyśle.",
  "Open groups as expanded catalog": "Otwieraj grupy jako rozwinięty katalog",
  "Movies and TV Shows groups open the full poster grid instead of the rows.":
      "Grupy Filmów i Seriali otwierają pełną siatkę plakatów zamiast wierszy.",
  "Compact guide": "Kompaktowy przewodnik",
  "Shorter Timeline rows so more channels fit in the same space.":
      "Krótsze wiersze Timeline, aby w tym samym miejscu zmieściło się więcej kanałów.",
  "Preview on highlight": "Podgląd po zaznaczeniu",
  "The channel you stop on plays in the preview and in Home's mini player, without pressing OK. OK again opens it full screen.":
      "Kanał, na którym się zatrzymasz, odtwarza się w podglądzie i w miniodtwarzaczu na ekranie Start, bez naciskania OK. Ponowne OK otwiera go na pełnym ekranie.",
  "Transparent popups": "Przezroczyste powiadomienia",
  "Reminders and goal alerts lose their background and outline, keeping only the logo and text.":
      "Przypomnienia i alerty o golach tracą tło i obramowanie, zostaje tylko logo i tekst.",
  "Use with playlist": "Użyj z playlistą",
  "Save EPG URL": "Zapisz adres EPG",
  "Custom EPG URL saved.": "Własny adres EPG zapisany.",
  "Custom EPG URL cleared.": "Własny adres EPG usunięty.",
  "Pick a playlist, then paste a third-party XMLTV link. Leave it blank to use the guide of that playlist. A channel is only filled in when the ids in the feed match the playlist.":
      "Wybierz playlistę, a następnie wklej link XMLTV innego dostawcy. Zostaw puste, aby użyć przewodnika tej playlisty. Kanał jest uzupełniany tylko wtedy, gdy identyfikatory w źródle zgadzają się z playlistą.",
  "Prefer higher-quality channels among game matches":
      "Preferuj kanały wyższej jakości wśród dopasowań meczów",
  "On by default. Your saved channel choices still come first. Turn this off to keep the usual match order. Saved for this viewer.":
      "Domyślnie włączone. Zapisane wybory kanałów nadal mają pierwszeństwo. Wyłącz, aby zachować zwykłą kolejność dopasowań. Zapisywane dla tego profilu.",
  "Lock touch controls": "Zablokuj sterowanie dotykowe",
  "Unlock touch controls": "Odblokuj sterowanie dotykowe",
  "Touch controls locked": "Sterowanie dotykowe zablokowane",
  "Add {imdb_id} or {tmdb_id} where the title goes.":
      "Dodaj {imdb_id} lub {tmdb_id} tam, gdzie ma być tytuł.",
  "Custom posters": "Własne plakaty",
  "Custom posters off: Media Hub shows the sources' posters.":
      "Własne plakaty wyłączone: Media Hub pokazuje plakaty ze źródeł.",
  "Example: {url}": "Przykład: {url}",
  "Media Hub posters from a poster service":
      "Plakaty Media Hub z serwisu plakatów",
  "Poster address": "Adres plakatów",
  "Saved. Media Hub posters now come from this address.":
      "Zapisano. Plakaty Media Hub pochodzą teraz z tego adresu.",
  "Show Media Hub posters from a poster service of your choice, for example one that adds ratings. Paste its poster address with {imdb_id} (or {tmdb_id}) where the title goes; include your own key if the service needs one.":
      "Pokazuj plakaty Media Hub z wybranego serwisu plakatów, na przykład takiego, który dodaje oceny. Wklej jego adres plakatów z {imdb_id} (lub {tmdb_id}) tam, gdzie ma być tytuł; dodaj własny klucz, jeśli serwis go wymaga.",
  "Turn off": "Wyłącz",
  "When a title has no matching ID, its normal poster is shown. Leave empty to turn it off.":
      "Gdy tytuł nie ma pasującego identyfikatora, pokazywany jest jego zwykły plakat. Zostaw puste, aby wyłączyć.",
  "Add your TMDB key for collections and cast credits":
      "Dodaj klucz TMDB, aby zobaczyć kolekcje i obsadę",
  "Airs {date}": "Emisja {date}",
  "All sources": "Wszystkie źródła",
  "Any source": "Dowolne źródło",
  "Auto-play preferred stream": "Automatycznie odtwarzaj preferowany strumień",
  "Cast and credits": "Obsada i twórcy",
  "Collection": "Kolekcja",
  "Continue series": "Kontynuuj serial",
  "Could not load credits.": "Nie udało się wczytać obsady.",
  "Could not load this title. Try again.":
      "Nie udało się wczytać tego tytułu. Spróbuj ponownie.",
  "Customize": "Dostosuj",
  "Customize Media Hub": "Dostosuj Media Hub",
  "Customize rows": "Dostosuj wiersze",
  "Explore more": "Odkryj więcej",
  "Explore this genre": "Odkryj ten gatunek",
  "Hide a row without disabling its playback source.":
      "Ukryj wiersz bez wyłączania jego źródła odtwarzania.",
  "Hide row": "Ukryj wiersz",
  "If no stream matches, choose one manually. Format and language information comes from your sources.":
      "Jeśli żaden strumień nie pasuje, wybierz go ręcznie. Informacje o formacie i języku pochodzą z Twoich źródeł.",
  "Leave empty to reset": "Zostaw puste, aby zresetować",
  "Loading": "Wczytywanie",
  "Loading recommendations…": "Wczytywanie rekomendacji…",
  "Looking for streams…": "Szukanie strumieni…",
  "Maximum quality": "Maksymalna jakość",
  "Any language": "Dowolny język",
  "Any quality": "Dowolna jakość",
  "Media Hub audio language": "Język dźwięku w Media Hub",
  "More like this": "Podobne tytuły",
  "No compatible source for this title. Add a playback source in Media Hub settings.":
      "Brak zgodnego źródła dla tego tytułu. Dodaj źródło odtwarzania w ustawieniach Media Hub.",
  "No credits found.": "Nie znaleziono obsady.",
  "No results": "Brak wyników",
  "No streams": "Brak strumieni",
  "Pin row": "Przypnij wiersz",
  "Playback preferences": "Preferencje odtwarzania",
  "Prefer SDR": "Preferuj SDR",
  "Preferred source": "Preferowane źródło",
  "Rename row": "Zmień nazwę wiersza",
  "Results": "Wyniki",
  "Retry recommendations": "Ponów rekomendacje",
  "Search sources": "Szukaj w źródłach",
  "Show row": "Pokaż wiersz",
  "Sources": "Źródła",
  "Servers": "Serwery",
  "Sources · searching…": "Źródła · wyszukiwanie…",
  "Unavailable": "Niedostępne",
  "subtitles": "napisy",
  "Key stats": "Kluczowe statystyki",
  "Latest goal": "Ostatni gol",
  "Last play": "Ostatnia akcja",
  "Game situation": "Sytuacja w meczu",
  "OK: watch here  ·  Hold: pick the channel":
      "OK: oglądaj tutaj  ·  Przytrzymaj: wybierz kanał",
  "Click: watch here  ·  Hold: pick the channel":
      "Kliknij: oglądaj tutaj  ·  Przytrzymaj: wybierz kanał",
  "Open full Live TV": "Otwórz pełne Live TV",
  "Launch with profiles selector": "Uruchamiaj z wyborem profilu",
  "Also behind \"Who is watching?\"": "Także za ekranem „Kto ogląda?”",
  "Shows while your profile is highlighted. Needs Launch with profiles selector (Settings > Profiles & startup).":
      "Pokazuje się, gdy Twój profil jest zaznaczony. Wymaga opcji Uruchamiaj z wyborem profilu (Ustawienia > Profile i uruchamianie).",
  "Choose a profile after the splash, before the app opens. Applies from the next start.":
      "Wybór profilu po ekranie powitalnym, przed otwarciem aplikacji. Działa od następnego uruchomienia.",
  "Lock": "Blokada",
  "Lock with PIN": "Zablokuj PIN-em",
  "Opening this profile asks for the parental PIN. After VesperTV starts or was left for a while, it shows \"Who is watching?\" instead.":
      "Otwarcie tego profilu wymaga PIN-u rodzicielskiego. Po uruchomieniu VesperTV lub po dłuższej przerwie pojawia się zamiast tego „Kto ogląda?”.",
  "Lock profiles again": "Ponowne blokowanie profili",
  "For profiles with Lock with PIN on: how long VesperTV can be left before it shows \"Who is watching?\" again.":
      "Dla profili z włączonym „Zablokuj PIN-em”: jak długo VesperTV może być nieużywany, zanim znów pojawi się „Kto ogląda?”.",
  "Every time VesperTV is left": "Za każdym razem po wyjściu z VesperTV",
  "After 1 minute": "Po 1 minucie",
  "After {n} minutes": "Po {n} minutach",
  "After 1 hour": "Po 1 godzinie",
  "Who is watching?": "Kto ogląda?",
  "Choose your profile to get started.": "Wybierz profil, aby zacząć.",
  "Welcome, {name}": "Witaj, {name}",
  "Could not switch profile. Please try again.":
      "Nie udało się przełączyć profilu. Spróbuj ponownie.",
  "Sports Mode": "Tryb sportowy",
  "Make Sports Trak your home, with your top five leagues at the side.":
      "Ustaw Sports Trak jako ekran główny, z pięcioma ulubionymi ligami z boku.",
  "Could not change Sports Mode. Try again.":
      "Nie udało się zmienić trybu sportowego. Spróbuj ponownie.",
  "Enabled": "Włączone",
  "Media server": "Serwer multimediów",
  "Tracker lists": "Listy trackerów",
  "Catalogs only": "Tylko katalogi",
  "Streams only": "Tylko strumienie",
  "Catalogs + streams": "Katalogi + strumienie",
  "Provides video playback": "Zapewnia odtwarzanie wideo",
  "Refresh Media Hub after changing Other.":
      "Odśwież Media Hub po zmianie opcji Inne.",
  "Playback sources": "Źródła odtwarzania",
  "These sources provide the video when you press Play.":
      "Te źródła dostarczają wideo po naciśnięciu Odtwórz.",
  "No playback sources yet.": "Brak źródeł odtwarzania.",
  "Catalogs & lists": "Katalogi i listy",
  "Discover titles here; playback comes from your sources above.":
      "Odkrywaj tytuły tutaj; odtwarzanie pochodzi z Twoich źródeł powyżej.",
  "Popular · New · Featured": "Popularne · Nowe · Polecane",
  "Catalogs for stream-only sources":
      "Katalogi dla źródeł tylko ze strumieniami",
  "Hold OK on Enabled to remove a source.":
      "Przytrzymaj OK na opcji Włączone, aby usunąć źródło.",
  "Show under Other keeps a source behind the Other genre filter in Movies and TV Shows.":
      "„Pokaż w Inne” umieszcza źródło za filtrem gatunku Inne w Filmach i Serialach.",
  "Remove from history": "Usuń z historii",
  "Automatically play the largest file":
      "Automatycznie odtwarzaj największy plik",
  "Use the largest known file size when starting a title. Resume keeps your selected stream.":
      "Przy starcie tytułu używaj największego znanego rozmiaru pliku. Wznawianie zachowuje wybrany strumień.",
  "IPTV copies in Sources": "Kopie IPTV w źródłach",
  "Faster downloads for big files": "Szybsze pobieranie dużych plików",
  "Big movie files (4K remuxes) download over up to 3 connections at once when one connection is slower than the movie needs, so a slow server doesn't freeze the picture.":
      "Duże pliki filmów (remuksy 4K) pobierają się przez maksymalnie 3 połączenia naraz, gdy jedno jest wolniejsze, niż wymaga film, aby wolny serwer nie zamrażał obrazu.",
  "When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.":
      "Gdy uruchamiasz film lub odcinek z Media Hub, lista źródeł pokazuje też ten sam tytuł z twoich playlist IPTV (dopasowany po nazwie i roku albo po id TMDB). Domyślnie wyłączone.",
  "Prefer highest quality": "Preferuj najwyższą jakość",
  "Remind me for every game: {team}": "Przypominaj o każdym meczu: {team}",
  "Stop team reminders: {team}": "Zatrzymaj przypomnienia drużyny: {team}",
  "Remind me": "Przypomnij mi",
  "Cancel reminder": "Anuluj przypomnienie",
  "15 minutes before and at game time (while VesperTV is open)":
      "15 minut przed meczem i w czasie rozpoczęcia (gdy VesperTV jest otwarty)",
  "Reminder set": "Przypomnienie ustawione",
  "Reminder cancelled": "Przypomnienie anulowane",
  "Could not save reminder.": "Nie udało się zapisać przypomnienia.",
  "This game has already started.": "Ten mecz już się rozpoczął.",
  "Your team: {home} vs {away}": "Twoja drużyna: {home} vs {away}",
  "Starts in 15 minutes": "Początek za 15 minut",
  "Is about to start": "Zaraz się zacznie",
  "Display": "Ekran",
  "Match the TV to the video's frame rate and resolution":
      "Dopasuj telewizor do liczby klatek i rozdzielczości wideo",
  "Match frame rate": "Dopasuj liczbę klatek",
  "Switches the TV to the video's frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again. Leaving the app gives the TV its own setting back.":
      "Przełącza telewizor na liczbę klatek wideo kilka sekund po jego rozpoczęciu (50 Hz dla kanałów brytyjskich i europejskich, 24 Hz dla filmów), dla płynnego ruchu. Ekran gaśnie na sekundę lub dwie podczas przełączania; kanały o tej samej częstotliwości nie przełączają się ponownie. Po wyjściu z aplikacji telewizor wraca do własnego ustawienia.",
  "Only switch between 50 and 60 Hz": "Przełączaj tylko między 50 a 60 Hz",
  "Films at 24 frames per second keep the current rate, so fewer switches.":
      "Filmy w 24 klatkach na sekundę zachowują bieżącą częstotliwość, więc przełączeń jest mniej.",
  "Match resolution": "Dopasuj rozdzielczość",
  "Switches the TV to the video's resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.":
      "Przełącza telewizor na rozdzielczość wideo (1080p, 4K…), aby to telewizor wykonywał skalowanie. Wyłączone: to urządzenie skaluje każde wideo do swojej bieżącej rozdzielczości.",
  "Stream HDR": "HDR strumienia",
  "No (SDR)": "Nie (SDR)",
  "Home": "Start",
  "Today's games": "Dzisiejsze mecze",
  "Recent channels": "Ostatnie kanały",
  "Recent recordings": "Ostatnie nagrania",
  "Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.":
      "Twoje najnowsze nagrania w rzędzie na stronie głównej. OK odtwarza nagranie, przytrzymaj OK, aby je odtworzyć lub usunąć. Tylko dla tego profilu.",
  "Favourite channels": "Ulubione kanały",
  "New movies": "Nowe filmy",
  "New TV shows": "Nowe seriale",
  "Series": "Serial",
  "Series{tab}": "Seriale{tab}",
  "Open by default": "Otwieraj domyślnie",
  "Move": "Przenieś",
  "Move to More": "Przenieś do Więcej",
  "Move to tabs": "Przenieś do kart",
  "Open by default…": "Otwieraj domyślnie…",
  "Reset tab order": "Przywróć kolejność kart",
  "Tab order": "Kolejność kart",
  "Tab order (left column)": "Kolejność kart (lewa kolumna)",
  "On Demand": "Na żądanie",
  "On Demand opens on": "Na żądanie otwiera",
  "Movie": "Film",
  "Move row up": "Przesuń wiersz w górę",
  "Move row down": "Przesuń wiersz w dół",
  "Hide this row": "Ukryj ten wiersz",
  "Edit Home rows…": "Edytuj wiersze Start…",
  "Home rows": "Wiersze Start",
  "Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.":
      "Na razie nic tu nie ma. Obejrzyj kanał, film lub serial, a pojawi się na ekranie Start.",
  "Native video surface (beta)": "Natywna powierzchnia wideo (beta)",
  "Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.":
      "Wyświetla obraz tak, jak robią to natywne aplikacje TV – na wypadek HDR, który wygląda blado, lub zielonych błysków pod przewodnikiem (Fire TV Cube, NVIDIA Shield). Po zmianie uruchom aplikację ponownie. Jeśli obrazu brakuje, jest w złym miejscu lub menu wyglądają źle, wyłącz tę opcję i wyślij nam log.",
  "Close the app completely and open it again to apply this change.":
      "Zamknij aplikację całkowicie i otwórz ją ponownie, aby zastosować zmianę.",
  "Green flicker fix (test)": "Poprawka zielonego migotania (test)",
  "For green flashes on the picture while the guide or a menu is over it (NVIDIA Shield). Unlike Compatibility video it keeps HDR. Applies from the next channel. If the guide or menus disappear behind the video, turn it off.":
      "Na zielone błyski obrazu, gdy nad nim jest przewodnik lub menu (NVIDIA Shield). W odróżnieniu od opcji Wideo w trybie zgodności zachowuje HDR. Działa od następnego kanału. Jeśli przewodnik lub menu znikają za wideo, wyłącz tę opcję.",
  "Automatic: on for this device.":
      "Automatycznie: włączone dla tego urządzenia.",
  "1 hour": "1 godzina",
  "{h} hours": "{h} godz.",
  "Sort groups": "Sortuj grupy",
  "Provider order": "Kolejność dostawcy",
  "Name A–Z": "Nazwa A–Z",
  "Name Z–A": "Nazwa Z–A",
  "Starting...": "Uruchamianie...",
  "Content updated": "Zawartość zaktualizowana",
  "Startup failed:\n{bootstrapError}":
      "Uruchomienie nie powiodło się:\n{bootstrapError}",
  "Retry": "Ponów",
  "Your catalog has never been fully synced.":
      "Katalog nigdy nie był w pełni zsynchronizowany.",
  "Your catalog was last fully synced earlier today.":
      "Katalog został w pełni zsynchronizowany wcześniej dzisiaj.",
  "Your catalog was last fully synced {days} day{s} ago.":
      "Dni od ostatniej pełnej synchronizacji katalogu: {days}.",
  "Update content now?": "Zaktualizować zawartość teraz?",
  "This can take a few minutes on a large catalog. Skipping opens the app with what's already cached.":
      "Przy dużym katalogu może to potrwać kilka minut. Pominięcie otwiera aplikację z tym, co jest już w pamięci podręcznej.",
  "Skip for now": "Pomiń na razie",
  "Update": "Aktualizuj",
  "Loading movies & TV shows...": "Wczytywanie filmów i seriali...",
  "Connecting to server...": "Łączenie z serwerem...",
  "Updating Content": "Aktualizowanie zawartości",
  "{done} / {total} categories": "Kategorie: {done} / {total}",
  "This happens every few days to keep your catalog current — everyday launches open straight in.":
      "Dzieje się to co kilka dni, aby katalog był aktualny — codzienne uruchomienia otwierają się od razu.",
  "Re-checks every visible category for new content. This can take a few minutes on a large catalog.":
      "Ponownie sprawdza każdą widoczną kategorię pod kątem nowych treści. Przy dużym katalogu może to potrwać kilka minut.",
  "Cancel": "Anuluj",
  "Multiview": "Multiview",
  "Layout": "Układ",
  "2 channels": "2 kanały",
  "4 channels": "4 kanały",
  "= audio — click a channel to switch":
      "= dźwięk — kliknij kanał, aby przełączyć",
  "Reload": "Wczytaj ponownie",
  "Change channel": "Zmień kanał",
  "Remove": "Usuń",
  "Search channels...": "Szukaj kanałów...",
  "Before you start": "Zanim zaczniesz",
  "Every screen in Multiview is its own connection to your provider. Your playlist must allow at least as many connections as screens you open (see Max connections in Playlist Manager).\n\nIf two screens share an account that allows only one connection, they keep kicking each other off and will freeze or buffer. Tip: use channels from different playlists, one per account.\n\nA screen that freezes restarts on its own. If it doesn't, press OK on it and choose Reload.":
      "Każdy ekran w Multiview to osobne połączenie z dostawcą. Playlista musi dopuszczać co najmniej tyle połączeń, ile otwieranych ekranów (zobacz Maks. połączeń w Menedżerze playlist).\n\nJeśli dwa ekrany korzystają z jednego konta, które dopuszcza tylko jedno połączenie, nawzajem się rozłączają i będą się zawieszać lub buforować. Wskazówka: używaj kanałów z różnych playlist, po jednym na konto.\n\nEkran, który się zawiesi, uruchamia się ponownie sam. Jeśli tak się nie stanie, naciśnij na nim OK i wybierz Wczytaj ponownie.",
  "Don't show this again": "Nie pokazuj ponownie",
  "OK": "OK",
  "Couldn't start that channel": "Nie udało się uruchomić tego kanału",
  'This box can\'t decode this many full-HD screens at once. Close a screen, or pick an HD or SD version of a channel.':
      "To urządzenie nie dekoduje naraz tylu ekranów Full HD. Zamknij jeden ekran albo wybierz wersję HD lub SD kanału.",
  'For 3 or 4 screens, 720p channels play smoothest.':
      "Przy 3 lub 4 ekranach kanały 720p działają najpłynniej.",
  'Screen {n} now plays a 720p copy: {name}':
      "Ekran {n} gra teraz kopię 720p: {name}",
  'Multiview frame saver': "Oszczędzanie klatek w Multiview",
  'Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can\'t keep up.':
      "Ekrany Multiview bez dźwięku pomijają co drugą klatkę (kanał 50 kl./s gra w 25), dzięki czemu urządzenie dekoduje więcej ekranów naraz. Ekran z dźwiękiem zawsze pokazuje wszystkie klatki. Auto: tylko gdy urządzenie nie nadąża.",
  'Always': "Zawsze",
  'Auto (on)': "Auto (włączone)",
  'Frame saver': "Oszczędzanie klatek",
  'Frame saver on: silent screens skip every other frame so this box can keep up.':
      "Oszczędzanie klatek włączone: ekrany bez dźwięku pomijają co drugą klatkę, by urządzenie nadążało.",
  "Full screen": "Pełny ekran",
  "Windowed": "W oknie",
  "4 screens": "4 ekrany",
  "1 + 3 screens": "1 + 3 ekrany",
  "Move to the big screen": "Przenieś na duży ekran",
  "Swap mode": "Tryb zamiany",
  "SWAP": "ZAMIANA",
  "Arrows swap · OK or Back to finish":
      "Strzałki zamieniają · OK lub Wstecz, aby zakończyć",
  "2 screens": "2 ekrany",
  "= audio — Select to switch, hold Select for options":
      "= dźwięk — Wybierz, aby przełączyć, przytrzymaj Wybierz, aby zobaczyć opcje",
  "Pick a channel": "Wybierz kanał",
  "No channels found": "Nie znaleziono kanałów",
  "Open in Multiview": "Otwórz w Multiview",
  "Recall — recently watched": "Przywołaj — ostatnio oglądane",
  "No other live channels watched yet this session.":
      "W tej sesji nie oglądano jeszcze innych kanałów na żywo.",
  "Recall — go back to a recent channel":
      "Przywołaj — wróć do ostatniego kanału",
  "Remove from favorites": "Usuń z ulubionych",
  "Add to favorites": "Dodaj do ulubionych",
  "Reload channel": "Wczytaj kanał ponownie",
  "Previous episode": "Poprzedni odcinek",
  "Next episode": "Następny odcinek",
  "Ending now": "Kończy się",
  "{minutes} min left": "Zostało {minutes} min",
  "Back": "Wstecz",
  "Fit to screen": "Dopasuj do ekranu",
  "Fill screen": "Wypełnij ekran",
  "Closed captions (CC) — if the channel broadcasts them":
      "Napisy dla niesłyszących (CC) — jeśli kanał je nadaje",
  "Up Next": "Następne",
  "Playing in {countdown}s": "Odtwarzanie za {countdown} s",
  "Playing now...": "Odtwarzanie...",
  "Play now": "Odtwórz teraz",
  "Dismiss": "Zamknij",
  "Select a channel to start watching": "Wybierz kanał, aby zacząć oglądać",
  "Switch to {p}: {name}": "Przełącz na {p}: {name}",
  "Switch to {playlistName}: {name}": "Przełącz na {playlistName}: {name}",
  "Technical details": "Szczegóły techniczne",
  "This is a Dolby Vision video, and this device can't play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.":
      "To wideo Dolby Vision, a to urządzenie nie odtwarza tego rodzaju Dolby Vision. Wybierz wersję bez DV (HDR10 lub SDR), jeśli źródło ją ma.",
  "This channel is protected (DRM) and couldn't be unlocked. The keys in your playlist may be out of date, or this device can't play this kind of protection.":
      "Ten kanał jest zabezpieczony (DRM) i nie udało się go odblokować. Klucze w Twojej playliście mogą być nieaktualne albo to urządzenie nie obsługuje tego rodzaju zabezpieczeń.",
  "The server sent an empty answer instead of the video. This channel may only play in its own country.":
      "Serwer zamiast wideo wysłał pustą odpowiedź. Ten kanał może działać tylko w swoim kraju.",
  "This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.":
      "Ten strumień wielokrotnie się przerywał i restartował, więc odtwarzanie zatrzymano. Spróbuj ponownie za chwilę lub wybierz inny kanał.",
  "This device's video decoder couldn't play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.":
      "Dekoder wideo tego urządzenia nie odtworzył tego strumienia — prawdopodobnie 4K HDR (HEVC 10-bit). Jeśli dostawca oferuje wersję HD (nie 4K) tego kanału lub tytułu, spróbuj jej. Jeśli inna aplikacja odtwarza ten strumień na tym urządzeniu, zgłoś to, dołączając zdjęcie szczegółów technicznych poniżej.",
  "Playback error:\n{raw}": "Błąd odtwarzania:\n{raw}",
  "Server error {code}": "Błąd serwera {code}",
  "The provider's server had a problem. Try again in a moment.":
      "Serwer dostawcy miał problem. Spróbuj ponownie za chwilę.",
  "The provider refused the stream: check that your account is active and not already in use on another device.":
      "Dostawca odmówił strumienia: sprawdź, czy konto jest aktywne i nie jest już używane na innym urządzeniu.",
  "The provider has no stream at this address: the channel or title may have been removed.":
      "Dostawca nie ma strumienia pod tym adresem: kanał lub tytuł mógł zostać usunięty.",
  "The provider rejected the request.": "Dostawca odrzucił żądanie.",
  "Couldn't reach the provider's server. Check your internet connection, or the server may be down.":
      "Nie udało się połączyć z serwerem dostawcy. Sprawdź połączenie z internetem; serwer może też nie działać.",
  "Couldn't find the provider's server address. Check your internet connection or DNS settings, or try again later.":
      "Nie udało się znaleźć adresu serwera dostawcy. Sprawdź połączenie z internetem lub ustawienia DNS albo spróbuj ponownie później.",
  "Subtitles": "Napisy",
  "1 game": "1 mecz",
  "{live} live": "{live} na żywo",
  "Leagues with games": "Ligi z meczami",
  "All leagues": "Wszystkie ligi",
  "{n} games": "Mecze: {n}",
  "{n} games · {live} live": "Mecze: {n} · na żywo: {live}",
  "No games": "Brak meczów",
  "Favourite networks": "Ulubione stacje",
  "Favourite this network": "Dodaj tę stację do ulubionych",
  "Remove from favourite networks": "Usuń z ulubionych stacji",
  "Networks": "Stacje",
  "Other sports channels": "Inne kanały sportowe",
  "On now": "Teraz",
  "Programmes": "Programy",
  "No channel matches these filters.":
      "Żaden kanał nie pasuje do tych filtrów.",
  "No sports channels found in your playlists.":
      "Nie znaleziono kanałów sportowych w Twoich playlistach.",
  "Empty list: hold OK on any channel card to add it here.":
      "Pusta lista: przytrzymaj OK na dowolnej karcie kanału, aby dodać go tutaj.",
  "OK · Full screen   Hold OK · Pick a channel   Back · Stop":
      "OK · Pełny ekran   Przytrzymaj OK · Wybierz kanał   Wstecz · Stop",
  "OK · Preview   Hold OK · Pick a channel or add to a list":
      "OK · Podgląd   Przytrzymaj OK · Wybierz kanał lub dodaj do listy",
  "See all": "Zobacz wszystkie",
  "Update automatically": "Aktualizuj automatycznie",
  "Live stream format: HLS": "Format strumienia na żywo: HLS",
  "Off: MPEG-TS (default, fastest start). On: HLS, like the HLS option in TiviMate. Plays about 10 seconds further behind live, but hides servers that send live TV in bursts. Applies from the next channel.":
      "Wyłączone: MPEG-TS (domyślnie, najszybszy start). Włączone: HLS, jak opcja HLS w TiviMate. Odtwarza z około 10-sekundowym opóźnieniem względem transmisji na żywo, ale ukrywa serwery wysyłające telewizję na żywo w seriach. Działa od następnego kanału.",
  "On: when an update is due, it runs at launch without asking. Off: the app asks \"Update content now?\" first.":
      "Włączone: gdy aktualizacja jest wymagana, uruchamia się przy starcie bez pytania. Wyłączone: aplikacja najpierw pyta „Zaktualizować zawartość teraz?”.",
  "Open on": "Otwieraj na",
  "{section}. Where the app opens after starting. With \"Resume last channel in full screen\" on, the channel then plays in the background instead.":
      "{section}. Miejsce, w którym aplikacja otwiera się po uruchomieniu. Gdy włączone jest „Wznów ostatni kanał na pełnym ekranie”, kanał odtwarza się wtedy w tle.",
  "Subtitle size": "Rozmiar napisów",
  "Enter a name first": "Najpierw wpisz nazwę",
  "Dolby Vision (profile {p}, no HDR10 fallback)":
      "Dolby Vision (profil {p}, bez zapasowego HDR10)",
  "Dolby Vision (profile {p}, HDR10 compatible)":
      "Dolby Vision (profil {p}, zgodny z HDR10)",
  "Dolby Vision (profile {p}, HLG compatible)":
      "Dolby Vision (profil {p}, zgodny z HLG)",
  "Dolby Vision (profile {p})": "Dolby Vision (profil {p})",
  "Extra small": "Bardzo małe",
  "Small": "Małe",
  "Normal": "Normalne",
  "Large": "Duże",
  "Extra large": "Bardzo duże",
  "Off": "Wyłączone",
  "Forced": "Wymuszone",
  "Online": "Online",
  "Search online subtitles": "Szukaj napisów online",
  "From your add-ons (Settings > Playlists & sources > Online subtitles)":
      "Z Twoich dodatków (Ustawienia > Playlisty i źródła > Napisy online)",
  "Online subtitles": "Napisy online",
  "No subtitles found for this title.":
      "Nie znaleziono napisów do tego tytułu.",
  "Couldn't download that subtitle. Try another.":
      "Nie udało się pobrać tych napisów. Spróbuj innych.",
  "Add-ons": "Dodatki",
  "Online subtitles in more languages": "Napisy online w kolejnych językach",
  "Remove {name}?": "Usunąć {name}?",
  "That link isn't a subtitle add-on (only subtitle add-ons are supported).":
      "Ten link nie jest dodatkiem z napisami (obsługiwane są tylko dodatki z napisami).",
  "That add-on is already in the list.": "Ten dodatek jest już na liście.",
  "{name} added.": "Dodano {name}.",
  "Add-ons find subtitles online for movies and episodes, in many languages. They are free community services, separate from your provider — VesperTV only uses them for subtitles. Turn one on, then pick \"Search online subtitles\" in the player's Subtitles button.":
      "Dodatki wyszukują napisy online do filmów i odcinków, w wielu językach. To bezpłatne usługi społecznościowe, niezależne od dostawcy — VesperTV używa ich tylko do napisów. Włącz jeden, a potem wybierz „Szukaj napisów online” pod przyciskiem Napisy w odtwarzaczu.",
  "Subtitle add-ons": "Dodatki z napisami",
  "Subtitles in 60+ languages from OpenSubtitles.org":
      "Napisy w ponad 60 językach z OpenSubtitles.org",
  "Hold OK to remove": "Przytrzymaj OK, aby usunąć",
  "Add an add-on": "Dodaj dodatek",
  "Add-on link (ends with manifest.json)":
      "Link do dodatku (kończy się na manifest.json)",
  "Only subtitle add-ons work here. When one is on, the title and episode you are watching are sent to it to find subtitles; nothing else is shared.":
      "Tutaj działają tylko dodatki z napisami. Gdy jeden jest włączony, tytuł i odcinek, który oglądasz, są do niego wysyłane w celu znalezienia napisów; nic więcej nie jest udostępniane.",
  "Looking for {language} subtitles…": "Szukanie napisów: {language}…",
  "No {language} subtitles for this title.":
      "Brak napisów ({language}) do tego tytułu.",
  "No {language} subtitles online for this title.":
      "Brak napisów online ({language}) do tego tytułu.",
  "Track {id}": "Ścieżka {id}",
  "Audio {n}": "Dźwięk {n}",
  "Audio Track": "Ścieżka dźwiękowa",
  "Audio track": "Ścieżka dźwiękowa",
  "Sort": "Sortuj",
  "Default": "Domyślnie",
  "A to Z": "A do Z",
  "Z to A": "Z do A",
  "Rating (high to low)": "Ocena (od najwyższej)",
  "Date added/updated": "Data dodania/aktualizacji",
  "Fetching TMDB release dates... {done}/{total}":
      "Pobieranie dat premier z TMDB... {done}/{total}",
  "Added to Favorites": "Dodano do ulubionych",
  "Removed from Favorites": "Usunięto z ulubionych",
  "No items in this group.": "Brak elementów w tej grupie.",
  "Re-checks your M3U playlist URL(s) for new content.":
      "Ponownie sprawdza adresy URL playlist M3U pod kątem nowych treści.",
  "Set your playlist source in Settings first.":
      "Najpierw ustaw źródło playlisty w Ustawieniach.",
  "Continue Watching": "Kontynuuj oglądanie",
  "Search": "Szukaj",
  "Update content": "Aktualizuj zawartość",
  "Update EPG now": "Aktualizuj EPG teraz",
  "Settings": "Ustawienia",
  "No TV shows found. Pick a category on the left.":
      "Nie znaleziono seriali. Wybierz kategorię po lewej.",
  "No channels found.": "Nie znaleziono kanałów.",
  "Loading playlist...": "Wczytywanie playlisty...",
  "Failed to load playlist.": "Nie udało się wczytać playlisty.",
  "Open Settings": "Otwórz Ustawienia",
  "{p}% watched": "Obejrzano {p}%",
  "Resume": "Wznów",
  "Play": "Odtwórz",
  "Restart": "Od początku",
  "Failed to load episodes.": "Nie udało się wczytać odcinków.",
  "Your provider has no episodes for this show. If it is also in Movies, play it from there.":
      "Twój dostawca nie ma odcinków tego serialu. Jeśli jest też w Filmach, odtwórz go stamtąd.",
  "No episodes found.": "Nie znaleziono odcinków.",
  "Season {season}": "Sezon {season}",
  "Expand catalog": "Rozwiń katalog",
  "Expand collection": "Rozwiń kolekcję",
  "Draw the menus inside the app window": "Rysuj menu w oknie aplikacji",
  "On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.":
      "Domyślnie włączone. Wyłączone daje menu osobną warstwę, którą niektóre urządzenia rysują płynniej, ale inne pokazują wtedy w połowie narysowane klatki (czarny dół z poszarpaną krawędzią), gdy kanał gra w przewodniku lub na stronie głównej. Uruchom aplikację ponownie po zmianie.",
  "Keep groups open": "Grupy pozostają otwarte",
  "The TV tab's groups stay open beside the channels after you pick one.":
      "Grupy w karcie TV pozostają otwarte obok kanałów po wybraniu jednej z nich.",
  "Show channels while moving through groups":
      "Pokazuj kanały podczas przechodzenia przez grupy",
  "The channels of the group you move onto show right away, without pressing OK.":
      "Kanały grupy, na której się zatrzymasz, pojawiają się od razu, bez naciskania OK.",
  "Quality on the preview": "Jakość na podglądzie",
  "HD, FHD or 4K and the frame rate in a corner of the guide's preview.":
      "HD, FHD lub 4K i liczba klatek w rogu podglądu przewodnika.",
  "Keep the side panel open": "Panel boczny pozostaje otwarty",
  "Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.":
      "W lewo w odtwarzaczu pełnoekranowym otwiera panel boczny (Ostatnie kanały, Moje drużyny, Teraz na żywo). Włączone: pozostaje otwarty po wybraniu kanału. Wstecz go zamyka.",
  "Switch channels while moving in the side panel":
      "Przełączaj kanały podczas poruszania się w panelu bocznym",
  "The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.":
      "Kanał zmienia się, gdy zaznaczenie się na nim zatrzyma, bez naciskania OK. Panel boczny pozostaje otwarty.",
  "NFL RedZone button": "Przycisk NFL RedZone",
  "The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.":
      "Przycisk RedZone obok Tabel, widoczny, gdy playlista ma kanał NFL RedZone. Zapisywane dla tego profilu.",
  "Hide this button": "Ukryj ten przycisk",
  "Settings > {tab} brings it back.": "Ustawienia > {tab} przywracają go.",
  "Enter a full http(s):// link to an XMLTV file.":
      "Wpisz pełny link http(s):// do pliku XMLTV.",
  "This guide is already in the list.": "Ten przewodnik jest już na liście.",
  "Five extra guides at most.": "Najwyżej pięć dodatkowych przewodników.",
  "Guide added. Updating the guide…":
      "Dodano przewodnik. Aktualizowanie przewodnika…",
  "Guide removed.": "Usunięto przewodnik.",
  "More guides for this playlist": "Więcej przewodników dla tej playlisty",
  "They load after the guide of the playlist, in this order. A channel an earlier guide already fills keeps it, so these only fill the gaps. A channel is filled when the ids in the feed match it, or once you assign it a guide channel.":
      "Wczytują się po przewodniku playlisty, w tej kolejności. Kanał, który wypełnia już wcześniejszy przewodnik, zostaje przy nim, więc te uzupełniają tylko luki. Kanał zostaje wypełniony, gdy identyfikatory w pliku do niego pasują lub gdy przypiszesz mu kanał przewodnika.",
  "Another guide (XMLTV) URL": "URL innego przewodnika (XMLTV)",
  "Add guide": "Dodaj przewodnik",
  "Oldest": "Najstarsze",
  "Most popular": "Najpopularniejsze",
  "Filter": "Filtruj",
  "Catalog": "Katalog",
  "Decade": "Dekada",
  "Clear filters": "Wyczyść filtry",
  "Loading every title…": "Wczytywanie wszystkich tytułów…",
  "These titles carry nothing to filter by.":
      "Te tytuły nie mają nic do filtrowania.",
  "Finding years…": "Szukanie lat…",
  "No titles match these filters.": "Żaden tytuł nie pasuje do tych filtrów.",
  "{n}s": "Lata {n}.",
  "Year": "Rok",
  "All years": "Wszystkie lata",
  "Browse": "Przeglądaj",
  "Playlist": "Playlista",
  "Previous": "Poprzednie",
  "Next": "Następne",
  "Loading...": "Wczytywanie...",
  "Loading…": "Wczytywanie…",
  "No recently added movies yet": "Brak ostatnio dodanych filmów",
  "Loading movie categories...": "Wczytywanie kategorii filmów...",
  "No recently added shows yet": "Brak ostatnio dodanych seriali",
  "Loading TV show categories...": "Wczytywanie kategorii seriali...",
  "What's New": "Nowości",
  "Switch Profile": "Zmień profil",
  "Restricted": "Ograniczony",
  "Search everything...": "Szukaj wszędzie...",
  "Search everything... (press OK to type)":
      "Szukaj wszędzie... (naciśnij OK, aby pisać)",
  "Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.":
      "Pełny katalog jest nadal wczytywany w tle (kategorie: {warmCatalogDone}/{warmCatalogTotal}) — niektóre wyniki mogą jeszcze się nie pojawić.",
  "Search Live TV, Movies & TV Shows": "Szukaj w Live TV, Filmach i Serialach",
  "Recent searches": "Ostatnie wyszukiwania",
  "Clear": "Wyczyść",
  "Live TV": "Live TV",
  "Movies": "Filmy",
  "TV Shows": "Seriale",
  "Nothing found": "Nic nie znaleziono",
  "Sports": "Sport",
  "this team": "ta drużyna",
  "My Teams": "Moje drużyny",
  "Last channels": "Ostatnie kanały",
  "No other source found for this game.":
      "Nie znaleziono innego źródła dla tego meczu.",
  "◀ ▶ tabs  ·  OK to watch  ·  Back to close":
      "◀ ▶ karty  ·  OK, aby oglądać  ·  Wstecz, aby zamknąć",
  "None of your teams play today.": "Dziś nie gra żadna z Twoich drużyn.",
  "Follow teams from {tab} > Standings to see them here.":
      "Obserwuj drużyny w {tab} > Tabele, aby zobaczyć je tutaj.",
  "No games from your leagues are live right now.":
      "Żaden mecz z Twoich lig nie trwa teraz.",
  "Hold OK on a team to unfollow · on a game to pick the channel":
      "Przytrzymaj OK na drużynie, aby przestać ją obserwować · na meczu, aby wybrać kanał",
  "Add team": "Dodaj drużynę",
  "Follow one from Standings": "Obserwuj jedną z Tabel",
  "Could not load": "Nie udało się wczytać",
  "Follow your teams to see them here":
      "Obserwuj swoje drużyny, aby zobaczyć je tutaj",
  "Follow another team": "Obserwuj kolejną drużynę",
  "Add team opens Standings: hold OK on a team to follow it.":
      "„Dodaj drużynę” otwiera Tabele: przytrzymaj OK na drużynie, aby ją obserwować.",
  "This team could not be loaded. Check the connection.":
      "Nie udało się wczytać tej drużyny. Sprawdź połączenie.",
  "Next 2 weeks": "Najbliższe 2 tygodnie",
  "No games in the next two weeks.":
      "Brak meczów w najbliższych dwóch tygodniach.",
  "vs": "vs",
  "at": "@",
  "Today {time}": "Dziś {time}",
  "Tomorrow {time}": "Jutro {time}",
  "Last game: {opponent} · Final": "Ostatni mecz: {opponent} · Koniec",
  "Last game: {result} {mine}-{other} {opponent}":
      "Ostatni mecz: {result} {mine}-{other} {opponent}",
  "LIVE": "NA ŻYWO",
  "Looking…": "Szukanie…",
  "TEAM": "DRUŻYNA",
  "Later today": "Później dzisiaj",
  "Tomorrow": "Jutro",
  "Not played": "Nie rozegrano",
  "Scheduled": "Zaplanowany",
  "Live now": "Teraz na żywo",
  "Final": "Koniec",
  "All": "Wszystkie",
  "Edit leagues": "Edytuj ligi",
  "Scores hidden": "Wyniki ukryte",
  "Scores shown": "Wyniki widoczne",
  "Yesterday": "Wczoraj",
  "Today": "Dziś",
  "Day": "Dzień",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games":
      "OK: oglądaj  ·  OK ponownie: pełny ekran  ·  Przytrzymaj OK: statystyki  ·  ▼ wszystkie mecze",
  "OK again on a game: full screen  ·  ▶❚❚: stop":
      "OK ponownie na meczu: pełny ekran  ·  ▶❚❚: stop",
  "Standings": "Tabele",
  "{name} standings": "Tabela: {name}",
  "{name} championship": "Mistrzostwa: {name}",
  "No games on this day for your leagues":
      "Brak meczów tego dnia w Twoich ligach",
  "Try another day, or add leagues with Edit leagues.":
      "Spróbuj innego dnia lub dodaj ligi przez Edytuj ligi.",
  "Live now  {count}": "Teraz na żywo  {count}",
  "Live": "Na żywo",
  "Starts in {p}{p2}m": "Start za {p}{p2} min",
  "Looking for the channel…": "Szukanie kanału…",
  "No channel found — OK to pick one": "Nie znaleziono kanału — OK, aby wybrać",
  "Hold OK to pick or swap the channel":
      "Przytrzymaj OK, aby wybrać lub zmienić kanał",
  "Hold OK: pick the channel  ·  ▶❚❚: watch here":
      "Przytrzymaj OK: wybierz kanał  ·  ▶❚❚: oglądaj tutaj",
  "Tap the game again: full screen  ·  Back: stop":
      "Dotknij meczu ponownie: pełny ekran  ·  Wstecz: stop",
  "Tap: watch here  ·  Hold: pick the channel":
      "Dotknij: oglądaj tutaj  ·  Przytrzymaj: wybierz kanał",
  "Play here": "Odtwórz tutaj",
  "{channel} · plays at the top of {tab}":
      "{channel} · odtwarza się u góry w {tab}",
  "▶❚❚: watch this game  ·  Back: playing game":
      "▶❚❚: oglądaj ten mecz  ·  Wstecz: trwający mecz",
  "OK: full screen  ·  ▶❚❚ or Back: stop":
      "OK: pełny ekran  ·  ▶❚❚ lub Wstecz: stop",
  "Still looking for channels…": "Nadal szukam kanałów…",
  "No channel found for this game": "Nie znaleziono kanału dla tego meczu",
  "On {matches} channel{s}": "Kanały: {matches}",
  "Pick the channel": "Wybierz kanał",
  "Choose a different channel": "Wybierz inny kanał",
  "Search your channels — it can be remembered for this game or team":
      "Przeszukaj swoje kanały — wybór można zapamiętać dla tego meczu lub drużyny",
  "Forget my pick": "Zapomnij mój wybór",
  "Go back to the automatic match": "Wróć do automatycznego dopasowania",
  "Remember this channel?": "Zapamiętać ten kanał?",
  "Just this game": "Tylko ten mecz",
  "Best for channels named after one game":
      "Najlepsze dla kanałów nazwanych od jednego meczu",
  "Always for the {shortName}": "Zawsze dla: {shortName}",
  "Best for a regular channel, like a regional network":
      "Najlepsze dla zwykłego kanału, np. stacji regionalnej",
  "Leagues": "Ligi",
  "Save": "Zapisz",
  "Pick the channel for {title}": "Wybierz kanał dla: {title}",
  "Search channels": "Szukaj kanałów",
  "No channels match \"{query}\"": "Żaden kanał nie pasuje do „{query}”",
  "{results}{p} channels": "Kanały: {results}{p}",
  "{group} · Now: {now}": "{group} · Teraz: {now}",
  "Preseason": "Przed sezonem",
  "Pick a league above, then hold OK on a team to follow it. Back returns to My Teams.":
      "Wybierz ligę powyżej, a potem przytrzymaj OK na drużynie, aby ją obserwować. Wstecz wraca do Moich drużyn.",
  "Standings could not be loaded. Check the connection.":
      "Nie udało się wczytać tabel. Sprawdź połączenie.",
  "switch conference": "zmień konferencję",
  "switch table": "zmień tabelę",
  "Hold OK on a team to follow it (My Teams)":
      "Przytrzymaj OK na drużynie, aby ją obserwować (Moje drużyny)",
  "Your pick": "Twój wybór",
  "Found by its name": "Znaleziono po nazwie",
  "Found in the guide": "Znaleziono w przewodniku",
  "Team's channel, no guide listing": "Kanał drużyny, brak w przewodniku",
  "Broadcaster, no guide listing": "Nadawca, brak w przewodniku",
  "Only on a hidden channel": "Tylko na ukrytym kanale",
  "Not in your guide yet": "Jeszcze nie ma w Twoim przewodniku",
  "On a hidden channel — OK to pick one": "Na ukrytym kanale — OK, aby wybrać",
  "Not in your guide yet — OK to pick one":
      "Jeszcze nie ma w Twoim przewodniku — OK, aby wybrać",
  "Only found on {channel}, which is hidden in your lists.":
      "Znaleziono tylko na kanale {channel}, który jest ukryty na Twoich listach.",
  "Your guide doesn't cover this game's time yet. Update the guide closer to the game.":
      "Twój przewodnik nie obejmuje jeszcze czasu tego meczu. Zaktualizuj przewodnik bliżej meczu.",
  "No channel name or guide listing names this game.":
      "Żadna nazwa kanału ani pozycja w przewodniku nie wymienia tego meczu.",
  "Some scores could not be loaded. Check the connection.":
      "Nie udało się wczytać niektórych wyników. Sprawdź połączenie.",
  "Unfollow": "Nie obserwuj",
  "Follow": "Obserwuj",
  "Remove from My Teams": "Usuń z Moich drużyn",
  "Add to My Teams — their games show first in {tab}":
      "Dodaj do Moich drużyn — ich mecze pokazują się jako pierwsze w {tab}",
  "W": "W",
  "L": "P",
  "D": "R",
  "T": "R",
  "GP": "M",
  "GD": "RB",
  "PTS": "PKT",
  "OTL": "PD",
  "DIFF": "RÓŻ",
  "STRK": "SER",
  "L10": "O10",
  "REC": "BIL",
  "PF": "PZ",
  "PA": "PS",
  "HOME": "DOM",
  "AWAY": "WYJ",
  "PCT": "%",
  "GB": "STR",
  "TV": "TV",
  "Favorites": "Ulubione",
  "Favourites": "Ulubione",
  "Remove from Favourites": "Usuń z Ulubionych",
  "Add to Favourites": "Dodaj do Ulubionych",
  "Cancel Hide": "Anuluj ukrywanie",
  "Hide Group": "Ukryj grupę",
  "Move Up / Down": "Przesuń w górę / w dół",
  "Show": "Pokaż",
  "Hide": "Ukryj",
  "Hidden here · {n} groups": "Ukryte tutaj · grupy: {n}",
  "At least one playlist stays shown.":
      "Co najmniej jedna playlista pozostaje widoczna.",
  "{name} hidden in {tab}": "{name} ukryta w {tab}",
  "{name} shown in {tab}": "{name} widoczna w {tab}",
  "Playlists": "Playlisty",
  "Jump to playlist": "Przejdź do playlisty",
  "{n} groups": "Grupy: {n}",
  "Background video": "Wideo w tle",
  "Mute": "Wycisz",
  "Unmute": "Włącz dźwięk",
  "Show under Other": "Pokaż w Inne",
  "On: this source only appears behind the Other genre filter (Movies and TV Shows). Off: in the main rows. Press Refresh in Media Hub after changing this.":
      "Włączone: to źródło pojawia się tylko za filtrem gatunku Inne (Filmy i Seriale). Wyłączone: w głównych wierszach. Po zmianie naciśnij Odśwież w Media Hub.",
  "Use the Other filter in Media Hub > Movies / TV Shows > Genre to see this source.":
      "Użyj filtra Inne w Media Hub > Filmy / Seriale > Gatunek, aby zobaczyć to źródło.",
  "Back to main": "Wróć do głównego",
  "Compatibility video": "Wideo w trybie zgodności",
  "Turn this on if the picture shows twice, in the wrong size or as coloured stripes (older Fire TV sticks). Applies from the next channel. On by default on Android 7 and older.":
      "Włącz, jeśli obraz pokazuje się dwukrotnie, w złym rozmiarze lub jako kolorowe paski (starsze kije Fire TV). Działa od następnego kanału. Domyślnie włączone na Androidzie 7 i starszych.",
  "Hide the live picture behind other pages":
      "Ukryj obraz na żywo za innymi stronami",
  "A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device's software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.":
      "Kanał na żywo gra dalej za {tab}, Ustawieniami i Wyszukiwaniem. Niektóre kije Fire TV nadal pokazują jego obraz nad tymi stronami. Włącz tę opcję, jeśli tak się dzieje: dźwięk gra dalej, ukryty jest tylko obraz, dopóki nie wrócisz. Pomóc może też aktualizacja oprogramowania urządzenia (Fire TV: Ustawienia > Mój Fire TV > Informacje > Sprawdź dostępność aktualizacji).",
  "Go to row": "Przejdź do wiersza",
  "Typing a server address and password with a remote is painful. Scan this code with your phone camera and sign in there — the details appear here for you to check and connect.":
      "Wpisywanie adresu serwera i hasła pilotem jest uciążliwe. Zeskanuj ten kod aparatem telefonu i zaloguj się tam — dane pojawią się tutaj do sprawdzenia i połączenia.",
  "Check the details here, then press Connect.":
      "Sprawdź dane tutaj, a potem naciśnij Połącz.",
  "{n} other catalogs": "Inne katalogi: {n}",
  "Use the Other filter in Media Hub > Movies > Genre to see this content.":
      "Użyj filtra Inne w Media Hub > Filmy > Gatunek, aby zobaczyć tę zawartość.",
  "Backup & restore": "Kopia zapasowa i przywracanie",
  "Save everything to a file on this device":
      "Zapisz wszystko do pliku na tym urządzeniu",
  "Back up now": "Utwórz kopię teraz",
  "Playlists, favourites, profiles, progress and settings, saved to {path}":
      "Playlisty, ulubione, profile, postępy i ustawienia, zapisane w {path}",
  "Automatic backup": "Automatyczna kopia zapasowa",
  "When VesperTV starts. Keeps the last {n}.":
      "Przy uruchomieniu VesperTV. Zachowuje ostatnie: {n}.",
  "How often": "Jak często",
  "Every day": "Codziennie",
  "Every 3 days": "Co 3 dni",
  "Every week": "Co tydzień",
  "Every 2 weeks": "Co 2 tygodnie",
  "Every month": "Co miesiąc",
  "Restore from a file": "Przywróć z pliku",
  "Pick a backup file, e.g. after reinstalling VesperTV":
      "Wybierz plik kopii zapasowej, np. po ponownej instalacji VesperTV",
  "Backups": "Kopie zapasowe",
  "No backups yet.": "Brak kopii zapasowych.",
  "Backups include your playlist logins. Keep the files private.":
      "Kopie zawierają dane logowania do playlist. Nie udostępniaj tych plików.",
  "Manual": "Ręczna",
  "Restore this backup": "Przywróć tę kopię",
  "Restore": "Przywróć",
  "Restore backup?": "Przywrócić kopię zapasową?",
  "Everything on this device (playlists, favourites, profiles, settings) is replaced by the backup from {from}. Your current setup is saved as an automatic backup first. VesperTV closes afterwards.":
      "Wszystko na tym urządzeniu (playlisty, ulubione, profile, ustawienia) zostanie zastąpione kopią z: {from}. Twoja obecna konfiguracja zostanie najpierw zapisana jako automatyczna kopia zapasowa. Potem VesperTV się zamknie.",
  "the chosen file": "wybranego pliku",
  "Backup restored": "Kopia zapasowa przywrócona",
  "Backup saved to {path}": "Kopia zapasowa zapisana w {path}",
  "Backup failed: {error}": "Kopia zapasowa nie powiodła się: {error}",
  "VesperTV needs storage access to save backups.":
      "VesperTV potrzebuje dostępu do pamięci, aby zapisywać kopie zapasowe.",
  "Couldn't read the backup folder: {error}":
      "Nie udało się odczytać folderu kopii zapasowych: {error}",
  "Couldn't read this backup: {error}":
      "Nie udało się odczytać tej kopii: {error}",
  "Couldn't delete this backup.": "Nie udało się usunąć tej kopii.",
  "This device has no file picker. Copy the backup into {path} on this device instead.":
      "To urządzenie nie ma selektora plików. Skopiuj kopię zapasową do {path} na tym urządzeniu.",
  "This file is not a VesperTV backup.":
      "Ten plik nie jest kopią zapasową VesperTV.",
  "Up / Down moves {name}. OK when done.":
      "Góra / Dół przesuwa {name}. OK po zakończeniu.",
  "Mix playlists in Favourites": "Łącz playlisty w Ulubionych",
  "Mix playlists in groups": "Łącz playlisty w grupach",
  "The TV tab's groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.":
      "Grupy karty TV ze wszystkich playlist na jednej liście, którą układasz dowolnie (W górę / W dół, Sortuj grupy), zamiast bloku dla każdej playlisty. Każdy profil ma własną.",
  "All playlists": "Wszystkie playlisty",
  "TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.":
      "Ulubione z Live TV, Filmów i Seriali ze wszystkich playlist w jednej liście A-Z, zamiast osobnej listy dla każdej playlisty.",
  "Move to Top": "Przenieś na górę",
  "Unhide this channel": "Odkryj ten kanał",
  "Hide this channel": "Ukryj ten kanał",
  "Double": "Podwójne",
  "for groups": "dla grup",
  "Exit": "Wyjdź",
  "Exit {appName}?": "Wyjść z {appName}?",
  "Are you sure you want to exit {appName}?":
      "Na pewno chcesz wyjść z {appName}?",
  "Stay": "Zostań",
  "History": "Historia",
  "No channels watched yet.": "Nie oglądano jeszcze żadnych kanałów.",
  "Update Content": "Aktualizuj zawartość",
  "Minimize": "Minimalizuj",
  "Close": "Zamknij",
  "Exit {appName}": "Wyjdź z {appName}",
  "Long-press a group elsewhere to favorite the whole thing.":
      "Przytrzymaj grupę w innym miejscu, aby dodać całość do ulubionych.",
  "Nothing playing": "Nic nie jest odtwarzane",
  "Click to resume": "Kliknij, aby wznowić",
  "Filter channels in this group...": "Filtruj kanały w tej grupie...",
  "Close filter": "Zamknij filtr",
  "Hidden — find it again in Settings > Playlist Manager > Hidden Channels":
      "Ukryty — znajdziesz go ponownie w Ustawienia > Menedżer playlist > Ukryte kanały",
  "Unhidden": "Odkryty",
  "No favorited movies or TV shows yet.\nHold Select on a poster to add one.":
      "Brak ulubionych filmów i seriali.\nPrzytrzymaj Wybierz na plakacie, aby dodać.",
  "No favorited movies yet.": "Brak ulubionych filmów.",
  "No favorited TV shows yet.": "Brak ulubionych seriali.",
  "No favorite channels yet — press Down while watching one to add it.":
      "Brak ulubionych kanałów — naciśnij Dół podczas oglądania kanału, aby go dodać.",
  "Updating…": "Aktualizowanie…",
  "No program data": "Brak danych programu",
  "No program data available": "Brak dostępnych danych programu",
  "Next: {title} ({p})": "Dalej: {title} ({p})",
  "Focus a program to see details": "Zaznacz program, aby zobaczyć szczegóły",
  "Space": "Spacja",
  "Loading EPG…": "Wczytywanie EPG…",
  "Hey beautiful Human,": "Cześć, wspaniały Człowieku,",
  "Hey beautiful Human": "Cześć, wspaniały Człowieku",
  "Welcome to VesperTV": "Witaj w VesperTV",
  "Add your first playlist?": "Dodać pierwszą playlistę?",
  "Add a playlist to kick things off, or skip for now if you just want to browse and discover the app without content.":
      "Dodaj playlistę na początek lub pomiń, jeśli chcesz tylko przeglądać aplikację bez treści.",
  "Add Playlist": "Dodaj playlistę",
  "Paste some text first.": "Najpierw wklej jakiś tekst.",
  "Couldn't find anything usable in that text.":
      "Nie znaleziono w tym tekście nic użytecznego.",
  "Received from your phone — check the details, then press Add Playlist.":
      "Odebrano z telefonu — sprawdź dane, a potem naciśnij Dodaj playlistę.",
  "Scan the code with your phone and send the form first.":
      "Najpierw zeskanuj kod telefonem i wyślij formularz.",
  "Playlist name is required.": "Nazwa playlisty jest wymagana.",
  "Server, username, and password are all required.":
      "Serwer, nazwa użytkownika i hasło są wymagane.",
  "M3U playlist URL is required.": "Adres URL playlisty M3U jest wymagany.",
  "Playlist updated.": "Playlista zaktualizowana.",
  "Playlist added.": "Playlista dodana.",
  "Download content": "Pobierz zawartość",
  "This provider has a large catalog. Download everything in the background, or choose which groups to include first?":
      "Ten dostawca ma duży katalog. Pobrać wszystko w tle, czy najpierw wybrać grupy do uwzględnienia?",
  "Choose Groups First": "Najpierw wybierz grupy",
  "Download All": "Pobierz wszystko",
  "Edit Playlist": "Edytuj playlistę",
  "Playlist source": "Źródło playlisty",
  "M3U URL": "Adres M3U",
  "Xtream Codes": "Xtream Codes",
  "Smart Add": "Inteligentne dodawanie",
  "From phone": "Z telefonu",
  "Playlist name": "Nazwa playlisty",
  "Name": "Nazwa",
  "e.g. My Provider, or 8kStrong": "np. Mój dostawca lub 8kStrong",
  "M3U Playlist URL": "Adres URL playlisty M3U",
  "EPG (XMLTV) URL": "Adres URL EPG (XMLTV)",
  "Paste the message your provider sent you — we'll pull out the server, username, and password.":
      "Wklej wiadomość od dostawcy — wyodrębnimy z niej serwer, nazwę użytkownika i hasło.",
  "Paste provider message": "Wklej wiadomość od dostawcy",
  "Parse": "Analizuj",
  "Confirm the server": "Potwierdź serwer",
  "No server URL found in that text — enter it below.":
      "W tekście nie znaleziono adresu serwera — wpisz go poniżej.",
  "Server URL (e.g. http://host:port)": "Adres serwera (np. http://host:port)",
  "Username": "Nazwa użytkownika",
  "Password": "Hasło",
  "Custom EPG (XMLTV) URL — optional": "Własny adres EPG (XMLTV) — opcjonalnie",
  "Leave blank to use the panel's own xmltv.php. Set this if your provider's EPG is empty or unreliable (e.g. a third-party feed like EPGgenius) — it only fills in a channel if that feed's ids match this panel's.":
      "Zostaw puste, aby użyć własnego xmltv.php panelu. Ustaw, jeśli EPG dostawcy jest puste lub zawodne (np. zewnętrzne źródło, takie jak EPGgenius) — uzupełnia kanał tylko wtedy, gdy identyfikatory w tym źródle pasują do identyfikatorów panelu.",
  "Paste different text": "Wklej inny tekst",
  "Status": "Status",
  "Failed to add playlist: {p}": "Nie udało się dodać playlisty: {p}",
  "Save Changes": "Zapisz zmiany",
  "Fill in the form on the left, then press {p} above.":
      "Wypełnij formularz po lewej, a potem naciśnij {p} powyżej.",
  "Unexpected Xtream API response": "Nieoczekiwana odpowiedź API Xtream",
  "Invalid Xtream username/password":
      "Nieprawidłowa nazwa użytkownika lub hasło Xtream",
  "Xtream account is not active (status: {status})":
      "Konto Xtream nie jest aktywne (status: {status})",
  "Code expired": "Kod wygasł",
  "Add from your phone": "Dodaj z telefonu",
  "Typing a long password with a remote is painful. Scan this code with your phone camera and fill in the form there — it appears here for you to check and add.":
      "Wpisywanie długiego hasła pilotem jest uciążliwe. Zeskanuj ten kod aparatem telefonu i wypełnij tam formularz — pojawi się tutaj do sprawdzenia i dodania.",
  "Scan with your phone (mobile data is fine).":
      "Zeskanuj telefonem (dane mobilne wystarczą).",
  "Connect your phone to the same Wi-Fi as this TV, then scan.":
      "Połącz telefon z tą samą siecią Wi-Fi co telewizor, a potem zeskanuj.",
  "Fill in the form and tap Send to TV.":
      "Wypełnij formularz i dotknij Wyślij do TV.",
  "Check the details here, then press Add Playlist.":
      "Sprawdź dane tutaj, a potem naciśnij Dodaj playlistę.",
  "Waiting for your phone…": "Czekanie na telefon…",
  "Or open on the phone:": "Lub otwórz na telefonie:",
  "Your details are encrypted on the phone; the relay only passes along scrambled data and deletes it.":
      "Twoje dane są szyfrowane na telefonie; przekaźnik przesyła tylko zaszyfrowane dane i je usuwa.",
  "New code": "Nowy kod",
  "Phone on this Wi-Fi? Use the Wi-Fi code":
      "Telefon w tej sieci Wi-Fi? Użyj kodu Wi-Fi",
  "Phone not on this Wi-Fi? Use the other code":
      "Telefon poza tą siecią Wi-Fi? Użyj drugiego kodu",
  "Add and enable a second playlist first — a link connects a channel on one playlist to its equivalent on another.":
      "Najpierw dodaj i włącz drugą playlistę — link łączy kanał z jednej playlisty z jego odpowiednikiem w drugiej.",
  "Auto-Pair Channels": "Automatyczne parowanie kanałów",
  "Unpair Channels": "Rozparuj kanały",
  "Reviewing {reviewFilter} auto-paired channel{s} — type to search all instead":
      "Przegląd automatycznie sparowanych kanałów: {reviewFilter} — wpisz tekst, aby zamiast tego przeszukać wszystkie",
  "Search your channels": "Przeszukaj swoje kanały",
  "Not linked": "Niepowiązany",
  "Linked channel no longer available": "Powiązany kanał nie jest już dostępny",
  "Linked to {p}: {name}": "Powiązany z {p}: {name}",
  "Clear link": "Usuń powiązanie",
  "Link \"{name}\"": "Powiąż „{name}”",
  "Search other playlists' channels": "Szukaj w kanałach innych playlist",
  "No matches.": "Brak dopasowań.",
  "No EPG feed has been loaded yet this session — run \"Update EPG Now\" first so there's a channel directory to match against.":
      "W tej sesji nie wczytano jeszcze żadnego źródła EPG — najpierw uruchom „Aktualizuj EPG teraz”, aby powstał katalog kanałów do dopasowania.",
  "No EPG feed has been loaded yet this session — run \"Update EPG Now\" above first so there's a channel directory to search.":
      "W tej sesji nie wczytano jeszcze żadnego źródła EPG — najpierw uruchom powyżej „Aktualizuj EPG teraz”, aby powstał katalog kanałów do przeszukania.",
  "Assigned: {p}": "Przypisano: {p}",
  "Matched automatically": "Dopasowano automatycznie",
  "Clear assignment": "Usuń przypisanie",
  "Assign \"{channelName}\"": "Przypisz „{channelName}”",
  "Search the EPG feed's channels": "Przeszukaj kanały źródła EPG",
  "No EPG feed has been loaded yet this app session — go back and run \"Update EPG Now\" first.":
      "W tej sesji aplikacji nie wczytano jeszcze żadnego źródła EPG — wróć i najpierw uruchom „Aktualizuj EPG teraz”.",
  "Now: {title}": "Teraz: {title}",
  "No current program data": "Brak danych o bieżącym programie",
  "Channels are pairing, please wait…": "Kanały są parowane, proszę czekać…",
  "No new matches found — anything still unmatched needs a manual pick.":
      "Nie znaleziono nowych dopasowań — wszystko, co nadal niedopasowane, wymaga ręcznego wyboru.",
  "Paired {paired} channel{s} automatically.":
      "Automatycznie sparowane kanały: {paired}.",
  "Review": "Przejrzyj",
  "Continue": "Kontynuuj",
  "Nothing was auto-paired — there's nothing to undo.":
      "Nic nie zostało sparowane automatycznie — nie ma czego cofać.",
  "Undo {autoPairedCount} automatic pairing{s}? Anything you've set by hand is kept.":
      "Cofnąć automatyczne parowania ({autoPairedCount})? To, co ustawiono ręcznie, zostaje.",
  "Unpair": "Rozparuj",
  "Couldn't open the download link.":
      "Nie udało się otworzyć linku do pobrania.",
  "Allow installing updates": "Zezwól na instalowanie aktualizacji",
  "Android needs one-time permission for VesperTV to install an update it downloaded. The next screen is Android's own settings — turn the toggle on, then come back here and press Install again.":
      "Android wymaga jednorazowego zezwolenia, aby VesperTV mógł zainstalować pobraną aktualizację. Następny ekran to ustawienia Androida — włącz przełącznik, wróć tutaj i ponownie naciśnij Zainstaluj.",
  "Check for Updates": "Sprawdź aktualizacje",
  "Current version: —": "Obecna wersja: —",
  "Current version: {currentVersion}": "Obecna wersja: {currentVersion}",
  "Checking...": "Sprawdzanie...",
  "You're on the latest version.": "Masz najnowszą wersję.",
  "Check Again": "Sprawdź ponownie",
  "Version {version} is available": "Dostępna jest wersja {version}",
  "Open Download Page": "Otwórz stronę pobierania",
  "Opens in your browser — unzip the download and run VesperTV.exe to update, replacing the old folder.":
      "Otwiera się w przeglądarce — rozpakuj pobrany plik i uruchom VesperTV.exe, aby zaktualizować, zastępując stary folder.",
  "Opens in your browser — open the downloaded file and drag VesperTV into Applications, replacing the old one.":
      "Otwiera się w przeglądarce — otwórz pobrany plik i przeciągnij VesperTV do folderu Aplikacje, zastępując starą wersję.",
  "Download & Install": "Pobierz i zainstaluj",
  "Downloading update... {p}%": "Pobieranie aktualizacji... {p}%",
  "Download complete.": "Pobieranie zakończone.",
  "Install": "Zainstaluj",
  "Android will ask you to confirm the install — that's normal, not every app can skip it.":
      "Android poprosi o potwierdzenie instalacji — to normalne, nie każda aplikacja może to pominąć.",
  "Something went wrong: {p}": "Coś poszło nie tak: {p}",
  "unknown error": "nieznany błąd",
  "Try Again": "Spróbuj ponownie",
  "GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minute.":
      "GitHub tymczasowo ogranicza sprawdzanie aktualizacji z tej sieci — spróbuj ponownie za około {n} min.",
  "GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minutes.":
      "GitHub tymczasowo ogranicza sprawdzanie aktualizacji z tej sieci — spróbuj ponownie za około {n} min.",
  "GitHub is temporarily rate-limiting update checks from this network — try again shortly.":
      "GitHub tymczasowo ogranicza sprawdzanie aktualizacji z tej sieci — spróbuj ponownie za chwilę.",
  "No EPG URL set yet — add a playlist first.":
      "Nie ustawiono jeszcze adresu EPG — najpierw dodaj playlistę.",
  "Cache cleared.": "Pamięć podręczna wyczyszczona.",
  "EPG": "EPG",
  "General": "Ogólne",
  "EPG Matching": "Dopasowanie EPG",
  "Channel Pairing": "Parowanie kanałów",
  "Auto-refresh interval": "Interwał automatycznego odświeżania",
  "{p} hours": "{p} godz.",
  "EPG never updated": "EPG nigdy nie było aktualizowane",
  "EPG last updated: {p}": "Ostatnia aktualizacja EPG: {p}",
  "Update EPG Now": "Aktualizuj EPG teraz",
  "Clear Cache": "Wyczyść pamięć podręczną",
  "Clears the cached EPG and catalog data — playlist source, favorites, and group visibility are kept.":
      "Czyści zapisane dane EPG i katalogu — źródło playlisty, ulubione i widoczność grup zostają.",
  "Fixes a channel with no program data by manually assigning it to an entry in the loaded EPG feed — useful when a provider's own id doesn't match a third-party source.":
      "Naprawia kanał bez danych programu, ręcznie przypisując go do pozycji we wczytanym źródle EPG — przydatne, gdy własny identyfikator dostawcy nie pasuje do zewnętrznego źródła.",
  "Links a channel on one playlist to its equivalent on another. If a live channel fails to load, or you switch to it yourself from the player, playback can fall back to the paired channel on the other playlist instead.":
      "Łączy kanał z jednej playlisty z jego odpowiednikiem w innej. Jeśli kanał na żywo się nie wczyta lub przełączysz się na niego sam z odtwarzacza, odtwarzanie może przejść na sparowany kanał z innej playlisty.",
  "Clear search & channel history?":
      "Wyczyścić historię wyszukiwania i kanałów?",
  "Removes your recent searches and the History list of live channels.":
      "Usuwa ostatnie wyszukiwania i listę Historii kanałów na żywo.",
  "Search and channel history cleared.":
      "Historia wyszukiwania i kanałów wyczyszczona.",
  "Clear Movies & TV Shows history?": "Wyczyścić historię Filmów i Seriali?",
  "Removes Continue Watching and the saved progress of every movie and episode.":
      "Usuwa Kontynuuj oglądanie i zapisany postęp każdego filmu i odcinka.",
  "Movies & TV Shows history cleared.":
      "Historia Filmów i Seriali wyczyszczona.",
  "Language": "Język",
  "Follows the device language": "Zgodny z językiem urządzenia",
  "Automatic": "Automatycznie",
  "Startup": "Uruchamianie",
  "Resume last channel in full screen": "Wznów ostatni kanał na pełnym ekranie",
  "Opens the last live channel full screen after the splash.":
      "Otwiera ostatni kanał na żywo na pełnym ekranie po ekranie powitalnym.",
  "Resume last channel with the guide open":
      "Wznów ostatni kanał z otwartym przewodnikiem",
  "Plays the last live channel in the small preview, with the channel list.":
      "Odtwarza ostatni kanał na żywo w małym podglądzie, z listą kanałów.",
  "Both off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Obie wyłączone: nic nie odtwarza się przy uruchomieniu (zamiast tego przypomnienie „Przytrzymaj >, aby wznowić”).",
  "Tabs": "Karty",
  "Hide Movies and TV Shows": "Ukryj Filmy i Seriale",
  "Removes both tabs and their search results, e.g. if you watch movies and shows elsewhere.":
      "Usuwa obie karty i ich wyniki wyszukiwania, np. jeśli filmy i seriale oglądasz gdzie indziej.",
  "Favorite channels are in the TV tab, under Favourites.":
      "Ulubione kanały są na karcie TV, w Ulubionych.",
  "Show the Multiview tip": "Pokaż wskazówkę Multiview",
  "The connections reminder shown when opening Multiview.":
      "Przypomnienie o połączeniach pokazywane po otwarciu Multiview.",
  "Resume reminder": "Przypomnienie o wznowieniu",
  "Show the \"Hold > to resume\" reminder":
      "Pokaż przypomnienie „Przytrzymaj >, aby wznowić”",
  "The pill at the bottom while a channel plays in the background. Off: hidden.":
      "Plakietka u dołu, gdy kanał gra w tle. Wyłączone: ukryta.",
  "The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.":
      "Plakietka u dołu, gdy kanał gra w tle. Wyłączone: ukryta — przytrzymanie Prawo nadal wznawia.",
  "Clear search & channel history": "Wyczyść historię wyszukiwania i kanałów",
  "Recent searches and the live channel History":
      "Ostatnie wyszukiwania i Historia kanałów na żywo",
  "Clear Movies & TV Shows history": "Wyczyść historię Filmów i Seriali",
  "Continue Watching and saved progress":
      "Kontynuuj oglądanie i zapisany postęp",
  "Leave group selection?": "Opuścić wybór grup?",
  "Your show/hide choices are saved, and anything still visible will start downloading — same as pressing Done.":
      "Twoje wybory pokazywania/ukrywania zostały zapisane, a wszystko, co nadal widoczne, zacznie się pobierać — tak samo jak po naciśnięciu Gotowe.",
  "Leave": "Opuść",
  "Save playlist?": "Zapisać playlistę?",
  "Your playlist will be saved with the selected groups. You can always add or remove groups later in Settings > Group Management.":
      "Playlista zostanie zapisana z wybranymi grupami. Grupy można później dodać lub usunąć w Ustawienia > Zarządzanie grupami.",
  "Confirm": "Potwierdź",
  "Group Management": "Zarządzanie grupami",
  "Done": "Gotowe",
  "If you are done selecting your groups, press Confirm below.\n\nIf you are not done yet, press Left to go back to your categories.":
      "Jeśli skończono wybierać grupy, naciśnij Potwierdź poniżej.\n\nJeśli jeszcze nie, naciśnij Lewo, aby wrócić do kategorii.",
  "No categories yet — load a playlist first.":
      "Brak kategorii — najpierw wczytaj playlistę.",
  "Search groups": "Szukaj grup",
  "Countries": "Kraje",
  "Countries and prefixes": "Kraje i prefiksy",
  "{count} hidden": "{count} ukrytych",
  "Shown groups": "Widoczne grupy",
  "Hidden groups": "Ukryte grupy",
  "No groups here.": "Brak grup.",
  "Hide every group": "Ukryj wszystkie grupy",
  "Then select the countries to keep.": "Potem wybierz kraje do zachowania.",
  "All hidden. Select the countries to keep.":
      "Wszystko ukryte. Wybierz kraje do zachowania.",
  "Found at the start of the group names. Select one to show or hide all its groups at once.":
      "Znajdują się na początku nazw grup. Wybierz jeden, aby naraz pokazać lub ukryć wszystkie jego grupy.",
  "1 group": "1 grupa",
  "{count} groups": "Grupy: {count}",
  "{shown} of {total} shown": "Widoczne: {shown} z {total}",
  "Groups without a country": "Grupy bez kraju",
  "{shown} of {total} groups": "Grupy: {shown} z {total}",
  "Show results": "Pokaż wyniki",
  "Hide results": "Ukryj wyniki",
  "No groups start with \"{query}\".":
      "Żadna grupa nie zaczyna się od „{query}”.",
  "Show All": "Pokaż wszystkie",
  "Hide All": "Ukryj wszystkie",
  "Hidden channels": "Ukryte kanały",
  "No channels are individually hidden. Hide one from its row in the Live TV list.":
      "Żaden kanał nie jest ukryty osobno. Ukryj kanał w jego wierszu na liście Live TV.",
  "Unhide": "Odkryj",
  "Show group": "Pokaż grupę",
  "Hide group": "Ukryj grupę",
  "Playlist Manager": "Menedżer playlist",
  "Playlist Priority": "Priorytet playlist",
  "Which playlist's groups show first, per tab":
      "Grupy której playlisty pokazują się pierwsze, osobno dla każdej karty",
  "No playlists yet — tap \"Add Playlist\" above to get started.":
      "Brak playlist — dotknij „Dodaj playlistę” powyżej, aby zacząć.",
  "Delete playlist?": "Usunąć playlistę?",
  "This removes \"{name}\"'s login and cached catalog from this device. Its favorited channels/movies stay in your shared Favorites list, but will no longer play unless you add this playlist back.":
      "To usuwa dane logowania i zapisany katalog „{name}” z tego urządzenia. Jej ulubione kanały i filmy zostają we wspólnej liście Ulubionych, ale nie będą się odtwarzać, dopóki nie dodasz tej playlisty ponownie.",
  "Delete": "Usuń",
  "Add backup server": "Dodaj serwer zapasowy",
  "The full address, exactly like the main one — for example http://backup.example.com:8080":
      "Pełny adres, dokładnie jak głównego — na przykład http://backup.example.com:8080",
  "Server address": "Adres serwera",
  "Add": "Dodaj",
  "Edit login": "Edytuj dane logowania",
  "Delete playlist": "Usuń playlistę",
  "This Playlist": "Ta playlista",
  "Playlist enabled": "Playlista włączona",
  "Frees up this account's stream slot for another device — stops playback here immediately, keeps everything else intact.":
      "Zwalnia miejsce strumienia tego konta dla innego urządzenia — natychmiast zatrzymuje tu odtwarzanie, reszta pozostaje bez zmian.",
  "Login Details": "Dane logowania",
  "Server": "Serwer",
  "Expires": "Wygasa",
  "Max connections": "Maks. połączeń",
  "Backup Servers": "Serwery zapasowe",
  "None yet. If your provider gave you more than one server address for this same account, add them here and this playlist will try them in order whenever the main one can't be reached.":
      "Brak. Jeśli dostawca podał więcej niż jeden adres serwera dla tego samego konta, dodaj je tutaj, a ta playlista będzie próbować je po kolei, gdy główny będzie niedostępny.",
  "Same username and password as above — only the address differs. Tried in order, a few seconds apart, and whichever answers is used first next time.":
      "Taka sama nazwa użytkownika i hasło jak wyżej — różni się tylko adres. Próbowane po kolei, w odstępie kilku sekund; ten, który odpowie, będzie użyty jako pierwszy następnym razem.",
  "Content Overview": "Przegląd zawartości",
  "Not loaded yet.": "Jeszcze nie wczytano.",
  "{p} live channels · {p2} movie categories · {p3} TV show categories":
      "Kanały na żywo: {p} · kategorie filmów: {p2} · kategorie seriali: {p3}",
  "{p} live · {p2} movies · {p3} TV shows":
      "Na żywo: {p} · filmy: {p2} · seriale: {p3}",
  "Last updated: {p}": "Ostatnia aktualizacja: {p}",
  "Added: {p}": "Dodano: {p}",
  "Hidden Channels": "Ukryte kanały",
  "Hide a group here and it's excluded from the background download too, not just the browse tabs.":
      "Ukryta tutaj grupa jest też wyłączona z pobierania w tle, nie tylko z kart przeglądania.",
  "Full Catalog Sync": "Pełna synchronizacja katalogu",
  "Update content every": "Aktualizuj zawartość co",
  "1 day": "1 dzień",
  "{d} days": "{d} dni",
  "A stale sync prompts \"Update content now?\" on launch instead of running automatically.":
      "Nieaktualna synchronizacja wyświetla przy uruchomieniu pytanie „Zaktualizować zawartość teraz?” zamiast uruchamiać się automatycznie.",
  "in use": "używany",
  "Remove {server}": "Usuń {server}",
  "Which playlist's groups show first — set independently for each tab below.":
      "Grupy której playlisty pokazują się pierwsze — ustawiane niezależnie dla każdej karty poniżej.",
  "Add another enabled playlist to set a priority between them.":
      "Dodaj kolejną włączoną playlistę, aby ustawić priorytet między nimi.",
  "Live TV order": "Kolejność Live TV",
  "Movies order": "Kolejność Filmów",
  "TV Shows order": "Kolejność Seriali",
  "Move up": "Przesuń w górę",
  "Move down": "Przesuń w dół",
  "Move left": "Przesuń w lewo",
  "Move right": "Przesuń w prawo",
  "Playlist added": "Playlista dodana",
  "This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.":
      "Ta playlista jest wyłączona na tym urządzeniu — włącz ją w Ustawienia > Menedżer playlist, aby oglądać.",
  "Profiles": "Profile",
  "Add Profile": "Dodaj profil",
  "Rename profile": "Zmień nazwę profilu",
  "Delete \"{name}\"?": "Usunąć „{name}”?",
  "Their favorites, hidden groups, and watch history are deleted too. This can't be undone.":
      "Ulubione, ukryte grupy i historia oglądania tego profilu również zostaną usunięte. Tego nie można cofnąć.",
  "Switch to another profile before deleting this one":
      "Przełącz na inny profil przed usunięciem tego",
  "Delete profile": "Usuń profil",
  "This is the active profile": "To jest aktywny profil",
  "Switch to this profile": "Przełącz na ten profil",
  "Rename": "Zmień nazwę",
  "What this profile can see": "Co widzi ten profil",
  "Groups — {name}": "Grupy — {name}",
  "Hidden channels — {name}": "Ukryte kanały — {name}",
  "For a child — hides every group, including adult content, by default. A parent unhides specific categories per playlist afterward in Group Management. A PIN is required to switch away from this profile or to open Settings while it's active.":
      "Dla dziecka — domyślnie ukrywa wszystkie grupy, w tym treści dla dorosłych. Rodzic później odkrywa wybrane kategorie dla każdej playlisty w Zarządzaniu grupami. Do przełączenia z tego profilu lub otwarcia Ustawień, gdy jest aktywny, wymagany jest PIN.",
  "Create": "Utwórz",
  "Incorrect PIN": "Nieprawidłowy PIN",
  "PINs didn't match — try again": "PIN-y nie pasują — spróbuj ponownie",
  "Enter PIN": "Wpisz PIN",
  "Confirm PIN": "Potwierdź PIN",
  "Set a PIN": "Ustaw PIN",
  "Too many attempts — try again in {p}s":
      "Zbyt wiele prób — spróbuj ponownie za {p} s",
  "M3U URL or Xtream Codes login": "Adres URL M3U lub logowanie Xtream Codes",
  "Every playlist: login, groups, enable/disable":
      "Każda playlista: logowanie, grupy, włączanie/wyłączanie",
  "Separate favorites, history & hidden groups per viewer":
      "Osobne ulubione, historia i ukryte grupy dla każdego profilu",
  "Language and history": "Język i historia",
  "Language, startup, Multiview and history":
      "Język, uruchamianie, Multiview i historia",
  "Theme": "Motyw",
  "Clock, accent color, layout": "Zegar, kolor akcentu, układ",
  "Auto-refresh, channel matching & pairing, clear cache":
      "Automatyczne odświeżanie, dopasowanie i parowanie kanałów, czyszczenie pamięci podręcznej",
  "TMDB (Release Dates)": "TMDB (daty premier)",
  "Optional key for sorting by real release date":
      "Opcjonalny klucz do sortowania według rzeczywistej daty premiery",
  "Download and install the latest release":
      "Pobierz i zainstaluj najnowsze wydanie",
  "Version —": "Wersja —",
  "Version {version}": "Wersja {version}",
  "Report any bugs or glitches to noxqcx@gmail.com":
      "Błędy i usterki zgłaszaj na noxqcx@gmail.com",
  "Show clock": "Pokaż zegar",
  "Displays the current time in the top bar":
      "Wyświetla bieżącą godzinę na górnym pasku",
  "Clock in full screen": "Zegar na pełnym ekranie",
  "A small clock in the top-right corner of the full-screen player":
      "Mały zegar w prawym górnym rogu odtwarzacza na pełnym ekranie",
  "Theme color": "Kolor motywu",
  "Auto picks phone vs TV layout by screen size — force one if your box isn't detected correctly.":
      "Automatycznie wybiera układ telefonu lub TV według rozmiaru ekranu — wymuś jeden, jeśli przystawka nie jest wykrywana poprawnie.",
  "Live TV guide": "Przewodnik Live TV",
  "Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel's now/next at a time.":
      "Timeline pokazuje wszystkie kanały naraz, na przewijanej siatce programu, zamiast „teraz/następnie” jednego kanału.",
  "Full-screen video behind the guide":
      "Wideo na pełnym ekranie za przewodnikiem",
  "The live channel fills the screen behind a see-through guide showing 3 rows":
      "Kanał na żywo wypełnia ekran za przezroczystym przewodnikiem pokazującym 3 wiersze",
  "Auto": "Auto",
  "Phone": "Telefon",
  "Timeline": "Timeline",
  "Platinum": "Platynowy",
  "Rosé": "Róż",
  "Neon Purple": "Neonowy fiolet",
  "Neon Green": "Neonowa zieleń",
  "Aqua": "Aqua",
  "Red": "Czerwony",
  "Blue": "Niebieski",
  "Dark / Gold": "Ciemny / Złoty",
  "Graphite": "Grafit",
  "Focus style": "Styl zaznaczenia",
  "Standard": "Standardowy",
  "Quiet": "Stonowany",
  "How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.":
      "Jak wygląda zaznaczony element. Stonowany: lekkie uniesienie z cienkim obrysem i delikatnym odcieniem, bez poświaty i złotej ramki oraz bez Dopracowanego wykończenia. Tylko dla tego profilu.",
  "Cleared — TMDB sorting is now off":
      "Wyczyszczono — sortowanie TMDB jest wyłączone",
  "Saved — key verified with TMDB ✓": "Zapisano — klucz zweryfikowany w TMDB ✓",
  "Saved, but TMDB rejected this key — double-check it's correct":
      "Zapisano, ale TMDB odrzuciło ten klucz — sprawdź, czy jest poprawny",
  "What's New refreshed from TMDB": "Nowości odświeżone z TMDB",
  "TMDB (The Movie Database) is a free, independent movie and TV database — not your IPTV provider. Adding your own free TMDB key lets VesperTV look up a title's actual real-world release date, which powers two things: a \"TMDB\" sort option on any group's \"Expand catalog\" screen, and a more accurate \"What's New\" row (ordered by real release date instead of just when your provider added the title).":
      "TMDB (The Movie Database) to bezpłatna, niezależna baza filmów i seriali — nie Twój dostawca IPTV. Dodanie własnego, bezpłatnego klucza TMDB pozwala VesperTV sprawdzać rzeczywistą datę premiery tytułu, co napędza dwie rzeczy: opcję sortowania „TMDB” na ekranie „Rozwiń katalog” dowolnej grupy oraz dokładniejszy wiersz „Nowości” (uporządkowany według rzeczywistej daty premiery, a nie tylko daty dodania tytułu przez dostawcę).",
  "This is completely optional and free — VesperTV works 100% without it. Without a key, sorting just falls back to whenever your provider added or updated each title, which is still available and works fine on its own.":
      "To całkowicie opcjonalne i bezpłatne — VesperTV działa w 100% bez tego. Bez klucza sortowanie wraca do daty dodania lub aktualizacji tytułu przez dostawcę, co nadal jest dostępne i dobrze działa samo w sobie.",
  "To get one: create a free account at themoviedb.org, then generate an API key under Settings > API (choose \"Personal use\" when asked) and paste it below. VesperTV never collects or shares it — it's stored only on this device.":
      "Aby go zdobyć: załóż bezpłatne konto na themoviedb.org, następnie wygeneruj klucz API w Settings > API (na pytanie wybierz „Personal use”) i wklej go poniżej. VesperTV nigdy go nie zbiera ani nie udostępnia — jest przechowywany tylko na tym urządzeniu.",
  "TMDB API Key": "Klucz API TMDB",
  "What's New only re-checks TMDB about once a week on its own. Use this to force it right now instead of waiting — useful right after saving a key for the first time.":
      "Nowości sprawdzają TMDB samodzielnie tylko mniej więcej raz w tygodniu. Użyj tego, aby wymusić to od razu, zamiast czekać — przydatne zaraz po pierwszym zapisaniu klucza.",
  "Refresh What's New Now": "Odśwież Nowości teraz",
  "This product uses the TMDB API but is not endorsed or certified by TMDB.":
      "Ten produkt korzysta z API TMDB, ale nie jest popierany ani certyfikowany przez TMDB.",
  "No Title": "Bez tytułu",
  "Reconnecting...": "Ponowne łączenie...",
  "Trying to reconnect on backup servers ({p}/{candidates})...":
      "Próba połączenia z serwerami zapasowymi ({p}/{candidates})...",
  "Finding live channels... ({p} found)":
      "Wyszukiwanie kanałów na żywo... (znaleziono: {p})",
  "Finding movies... ({p} found)": "Wyszukiwanie filmów... (znaleziono: {p})",
  "Finding TV shows... ({p} found)":
      "Wyszukiwanie seriali... (znaleziono: {p})",
  "Connecting to {label} ({p}/{candidates})...":
      "Łączenie z {label} ({p}/{candidates})...",
  "Connected to {label}": "Połączono z {label}",
  "Connecting to {label} ({p}/{candidates})... failed":
      "Łączenie z {label} ({p}/{candidates})... nie powiodło się",
  "Finding live channels...": "Wyszukiwanie kanałów na żywo...",
  "Finding live channels... ({loadedLive} found)":
      "Wyszukiwanie kanałów na żywo... (znaleziono: {loadedLive})",
  "Finding movie categories...": "Wyszukiwanie kategorii filmów...",
  "Finding movies... ({vodCategories} categories found)":
      "Wyszukiwanie filmów... (znalezione kategorie: {vodCategories})",
  "Finding TV show categories...": "Wyszukiwanie kategorii seriali...",
  "Finding TV shows... ({seriesCategories} categories found)":
      "Wyszukiwanie seriali... (znalezione kategorie: {seriesCategories})",
  "Loading full catalog in the background — {p}":
      "Wczytywanie pełnego katalogu w tle — {p}",
  "Ready": "Gotowe",
  "{done}/{total} categories": "Kategorie: {done}/{total}",
  "Failed to load EPG (HTTP {code})": "Nie udało się wczytać EPG (HTTP {code})",
  "Failed to load playlist from {host} (HTTP {code})":
      "Nie udało się wczytać playlisty z {host} (HTTP {code})",
  "Xtream request to {server} failed: {action} (HTTP {code})":
      "Żądanie Xtream do {server} nie powiodło się: {action} (HTTP {code})",
  "Main": "Główny",
  "{h}h ": "{h} godz. ",
  "Unpin": "Odepnij",
  "Pin as favorite": "Przypnij jako ulubiony",
  "Next: {p}": "Dalej: {p}",
  "NOW: {title} ({p}-{p2})": "TERAZ: {title} ({p}-{p2})",
  "NEXT: {title} ({p})": "DALEJ: {title} ({p})",
  "Hold ": "Przytrzymaj ",
  " to resume": " aby wznowić",
  "Expand sidebar": "Rozwiń panel boczny",
  "Collapse sidebar": "Zwiń panel boczny",
  "Pinned channels": "Przypięte kanały",
  "League manager": "Menedżer lig",
  "Your leagues": "Twoje ligi",
  "League bank": "Bank lig",
  "Every league is added.": "Wszystkie ligi są dodane.",
  "Added · hold to send back": "Dodane · przytrzymaj, aby cofnąć",
  "{name} is back in the league bank": "{name} jest z powrotem w banku lig",
  "England": "Anglia",
  "Spain": "Hiszpania",
  "Germany": "Niemcy",
  "Italy": "Włochy",
  "France": "Francja",
  "Europe": "Europa",
  "Cups": "Puchary",
  "Americas": "Ameryki",
  "World": "Świat",
  "Women": "Kobiety",
  "Basketball": "Koszykówka",
  "Hockey": "Hokej",
  "Baseball": "Baseball",
  "Other": "Inne",
  "Golf": "Golf",
  "Tennis": "Tenis",
  "Rugby": "Rugby",
  "Cricket": "Krykiet",
  "Darts": "Darts",
  "Fighting": "Sporty walki",
  "Motorsport": "Sporty motorowe",
  "Always for {name}": "Zawsze dla: {name}",
  "Best for a channel that carries the whole series":
      "Najlepsze dla kanału, który nadaje całą serię",
  "Next game: {date}": "Następny mecz: {date}",
  "No upcoming games listed yet for this league.":
      "Brak zapowiedzianych meczów tej ligi.",
  "Transfer to another device": "Przenieś na inne urządzenie",
  "Copy all of your data to another device":
      "Skopiuj wszystkie dane na inne urządzenie",
  "Copies your playlists, favorites, hidden groups, profiles, watch progress, {tab} (leagues, favourite league, My Teams) and settings to another device. On the same Wi-Fi it goes straight across; anywhere else it goes through an encrypted upload only the code can open. Channels, movies and the guide download again on the new device.":
      "Kopiuje playlisty, ulubione, ukryte grupy, profile, postęp oglądania, {tab} (ligi, ulubioną ligę, Moje drużyny) i ustawienia na inne urządzenie. W tej samej sieci Wi-Fi dane trafiają bezpośrednio; w innych przypadkach przechodzą przez zaszyfrowane przesłanie, które otworzy tylko kod. Kanały, filmy i przewodnik pobiorą się ponownie na nowym urządzeniu.",
  "This setup is too big to upload. Use the same-Wi-Fi transfer instead.":
      "Ta konfiguracja jest zbyt duża do przesłania. Użyj transferu w tej samej sieci Wi-Fi.",
  "Couldn't reach the VesperTV transfer server. Check this device's internet connection and try again.":
      "Nie udało się połączyć z serwerem transferu VesperTV. Sprawdź połączenie tego urządzenia z internetem i spróbuj ponownie.",
  "{n} hour": "{n} godz.",
  "{n} hours": "{n} godz.",
  "{n} day": "{n} dzień",
  "{n} days": "{n} dni",
  "Your setup is encrypted on this device and uploaded. Any device that enters the code can copy it until it expires — even with this device turned off. How long should it stay available?":
      "Konfiguracja jest szyfrowana na tym urządzeniu i przesyłana. Każde urządzenie, które wpisze kod, może ją skopiować do czasu wygaśnięcia — nawet gdy to urządzenie jest wyłączone. Jak długo ma być dostępna?",
  "Encrypting and uploading…": "Szyfrowanie i przesyłanie…",
  "Works on any network until {time}": "Działa w każdej sieci do {time}",
  "Anyone with this code can copy your setup, playlist logins included. Changes made after this upload aren't in it — upload again to update it.":
      "Każdy, kto ma ten kod, może skopiować Twoją konfigurację, w tym dane logowania do playlist. Zmiany wprowadzone po tym przesłaniu w niej nie są — prześlij ponownie, aby ją zaktualizować.",
  "Upload again": "Prześlij ponownie",
  "Delete now": "Usuń teraz",
  "Nothing was found for that code. Check it — the upload may also have expired or been deleted.":
      "Dla tego kodu nic nie znaleziono. Sprawdź go — przesłane dane mogły też wygasnąć lub zostać usunięte.",
  "9 digits on the same Wi-Fi, 16 digits over the internet":
      "9 cyfr w tej samej sieci Wi-Fi, 16 cyfr przez internet",
  "24-hour clock": "Zegar 24-godzinny",
  "Times show as 21:30": "Godziny wyglądają jak 21:30",
  "Times show as 9:30 PM": "Godziny wyglądają jak 9:30 PM",
  "Welcome back, legend": "Witaj z powrotem, legendo",
  "No favourites yet. Hold Select on a poster or a group to add one.":
      "Brak ulubionych. Przytrzymaj Wybierz na plakacie lub grupie, aby dodać.",
  "Rotate": "Obróć",
  "You have great taste": "Masz świetny gust",
  "Looking sharp today": "Świetnie dziś wyglądasz",
  "You make this place better": "Dzięki Tobie jest tu lepiej",
  "Hey superstar": "Hej, gwiazdo",
  "You deserve this break": "Zasługujesz na tę przerwę",
  "You're doing amazing": "Świetnie Ci idzie",
  "Hello, wonderful you": "Witaj, cudowna osobo",
  "Smart choice, as always": "Mądry wybór, jak zawsze",
  "You light up the room": "Rozświetlasz to miejsce",
  "Keep shining, you've got this": "Świeć dalej, dasz radę",
  "You earned some fun today": "Należy Ci się dziś trochę zabawy",
  "The world is better with you in it":
      "Świat jest lepszy, gdy jesteś jego częścią",
  "Hey champ, welcome in": "Hej, wchodź śmiało",
  "Send from this device": "Wyślij z tego urządzenia",
  "Shows a code to enter on the other device":
      "Pokazuje kod do wpisania na drugim urządzeniu",
  "Both devices on the same Wi-Fi?": "Oba urządzenia w tej samej sieci Wi-Fi?",
  "Send directly, without uploading": "Wyślij bezpośrednio, bez przesyłania",
  "Receive on this device": "Odbierz na tym urządzeniu",
  "Replaces this device's setup with the other one's":
      "Zastępuje konfigurację tego urządzenia konfiguracją z drugiego",
  "This device isn't on a Wi-Fi or wired home network.":
      "To urządzenie nie jest w domowej sieci Wi-Fi ani przewodowej.",
  "Sent! Finish on the other device.": "Wysłano! Dokończ na drugim urządzeniu.",
  "This code has expired. Go back and start again.":
      "Ten kod wygasł. Wróć i zacznij od nowa.",
  "On the other device, open Settings > Backup & devices > Transfer to another device > Receive, and enter:":
      "Na drugim urządzeniu otwórz Ustawienia > Kopia zapasowa i urządzenia > Przenieś na inne urządzenie > Odbierz i wpisz:",
  "This device: {address} · the code works once, for 10 minutes":
      "To urządzenie: {address} · kod działa jednorazowo, przez 10 minut",
  "Couldn't find the other device. Check the code, and that both devices are on the same Wi-Fi with the code still showing.":
      "Nie udało się znaleźć drugiego urządzenia. Sprawdź kod oraz to, czy oba urządzenia są w tej samej sieci Wi-Fi i czy kod jest nadal wyświetlany.",
  "That code isn't right. Check it on the other device.":
      "Ten kod jest nieprawidłowy. Sprawdź go na drugim urządzeniu.",
  "That code has expired or was already used. Start again on the other device.":
      "Ten kod wygasł lub został już użyty. Zacznij od nowa na drugim urządzeniu.",
  "The transfer didn't go through. Try again.":
      "Transfer się nie powiódł. Spróbuj ponownie.",
  "Transfer complete": "Transfer zakończony",
  "{app} will close now. Open it again to load your playlists.":
      "{app} zamknie się teraz. Otwórz go ponownie, aby wczytać playlisty.",
  "Enter the code shown on the other device":
      "Wpisz kod wyświetlany na drugim urządzeniu",
  "Ready to copy": "Gotowe do kopiowania",
  "{playlists} playlists · {profiles} profiles · {favorites} favorites":
      "Playlisty: {playlists} · profile: {profiles} · ulubione: {favorites}",
  "This replaces the playlists, favorites and settings on this device.":
      "To zastępuje playlisty, ulubione i ustawienia na tym urządzeniu.",
  "Replace my data": "Zastąp moje dane",
  "Enter the address shown under the code on the other device (This device: …)":
      "Wpisz adres wyświetlany pod kodem na drugim urządzeniu (To urządzenie: …)",
  "Code: {code}": "Kod: {code}",
  "Type the address instead": "Wpisz adres ręcznie",
  "{n} playlist": "{n} playlista",
  "{n} playlists": "{n} playlist",
  "{n} profile": "{n} profil",
  "{n} profiles": "{n} profili",
  "{n} favorite": "{n} ulubione",
  "{n} favorites": "{n} ulubionych",
  "Clear favourites?": "Wyczyścić ulubione?",
  "Removes every starred item and favourite group from this tab's Favourites.":
      "Usuwa wszystkie oznaczone gwiazdką elementy i ulubione grupy z Ulubionych na tej karcie.",
  "Favourites cleared.": "Ulubione wyczyszczone.",
  "Delete watched history?": "Usunąć historię oglądania?",
  "Removes the History list of live channels.":
      "Usuwa listę Historii kanałów na żywo.",
  "Watched history deleted.": "Historia oglądania usunięta.",
  "NFL RedZone channel": "Kanał NFL RedZone",
  "Resume {code}": "Wznów {code}",
  "Play {code}": "Odtwórz {code}",
  "{n} seasons": "Sezony: {n}",
  "{n} episodes": "Odcinki: {n}",
  "1 episode": "1 odcinek",
  "{m} min": "{m} min",
  "{h} h {m} min": "{h} godz. {m} min",
  "Episode {n}": "Odcinek {n}",
  "Watched": "Obejrzane",
  "More": "Więcej",
  "Watching": "Oglądane",
  "Marked as watched": "Oznaczono jako obejrzane",
  "Marked as unwatched": "Oznaczono jako nieobejrzane",
  "Hold to mark as watched": "Przytrzymaj, aby oznaczyć jako obejrzane",
  "Hold to mark as unwatched": "Przytrzymaj, aby oznaczyć jako nieobejrzane",
  "Cast: {names}": "Obsada: {names}",
  "Director: {names}": "Reżyseria: {names}",
  "Specials": "Odcinki specjalne",
  "Movie and TV artwork and data may come from TMDB (The Movie Database).":
      "Grafiki i dane o filmach i serialach mogą pochodzić z TMDB (The Movie Database).",
  "{appName} {version} is available": "{appName} {version} jest dostępny",
  "What's new:": "Co nowego:",
  "A new version is ready to install.":
      "Nowa wersja jest gotowa do instalacji.",
  "Skip this version": "Pomiń tę wersję",
  "Later": "Później",
  "See all · stats": "Zobacz wszystkie · statystyki",
  "Live games": "Mecze na żywo",
  "Click a game for its stats": "Kliknij mecz, aby zobaczyć statystyki",
  "No games are live right now": "Żaden mecz nie trwa teraz",
  "RED ZONE": "RED ZONE",
  "No channel": "Brak kanału",
  "Watch on {channel}": "Oglądaj na {channel}",
  "No channel found. Hold OK on the game in {tab} to pick one.":
      "Nie znaleziono kanału. Przytrzymaj OK na meczu w {tab}, aby wybrać.",
  "▲▼ scroll · Back closes": "▲▼ przewijanie · Wstecz zamyka",
  "Passing": "Podania",
  "Rushing": "Biegi",
  "Receiving": "Odbiory",
  "Defense": "Obrona",
  "Kicking": "Kopnięcia",
  "Forwards": "Napastnicy",
  "Defensemen": "Obrońcy",
  "Goalies": "Bramkarze",
  "Batting": "Pałkarze",
  "Pitching": "Miotacze",
  "Players": "Zawodnicy",
  "No stats for this game yet.": "Brak statystyk dla tego meczu.",
  "No stats for tennis matches.": "Brak statystyk dla meczów tenisowych.",
  "Top performers": "Najlepsi zawodnicy",
  "Injuries": "Kontuzje",
  "Goals": "Gole",
  "pen.": "karny",
  "Team stats": "Statystyki drużyn",
  "OK = stats · hold OK = channels · ▶❚❚ = watch":
      "OK = statystyki · przytrzymaj OK = kanały · ▶❚❚ = oglądaj",
  "{channel} · full screen": "{channel} · pełny ekran",
  "Add a source": "Dodaj źródło",
  "Couldn't load the catalog: {error}":
      "Nie udało się wczytać katalogu: {error}",
  "Couldn't reach that link.": "Nie udało się połączyć z tym linkiem.",
  "This link failed at the provider. Choose another stream.":
      "Ten link zawiódł u dostawcy. Wybierz inny strumień.",
  "Menu": "Menu",
  "No playable stream for this title.":
      "Brak strumienia do odtworzenia dla tego tytułu.",
  "No sources yet.": "Brak źródeł.",
  "None of your sources has TV shows.": "Żadne z Twoich źródeł nie ma seriali.",
  "None of your sources has movies.": "Żadne z Twoich źródeł nie ma filmów.",
  "Nothing here yet.": "Na razie nic tu nie ma.",
  "Refresh": "Odśwież",
  "Source link (ends with manifest.json)":
      "Link do źródła (kończy się na manifest.json)",
  "That source is already in the list.": "To źródło jest już na liście.",
  "This source lists no episodes for this show.":
      "To źródło nie podaje odcinków tego serialu.",
  "VesperTV ships no sources. The titles you open are requested from the source you added; nothing else is shared.":
      "VesperTV nie zawiera żadnych źródeł. Otwierane tytuły są pobierane ze źródła, które dodasz; nic więcej nie jest udostępniane.",
  "Your sources": "Twoje źródła",
  "{n} TV show catalogs": "Katalogi seriali: {n}",
  "{n} movie catalogs": "Katalogi filmów: {n}",
  "Check the link here, then press Add.":
      "Sprawdź link tutaj, a potem naciśnij Dodaj.",
  "Hide Movies": "Ukryj Filmy",
  "Hide TV Shows": "Ukryj Seriale",
  "Hide What's New": "Ukryj Nowości",
  "Hide Recordings": "Ukryj Nagrania",
  "Typing a key with a remote is painful. Scan this code with your phone camera and paste the key there — it appears here for you to check and save.":
      "Wpisywanie klucza pilotem jest uciążliwe. Zeskanuj ten kod aparatem telefonu i wklej tam klucz — pojawi się tutaj do sprawdzenia i zapisania.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and save.":
      "Wpisywanie długiego linku pilotem jest uciążliwe. Zeskanuj ten kod aparatem telefonu i wklej tam link — pojawi się tutaj do sprawdzenia i zapisania.",
  "Paste the key and tap Send to TV.": "Wklej klucz i dotknij Wyślij do TV.",
  "Check it here, then press Save.": "Sprawdź tutaj, a potem naciśnij Zapisz.",
  "Paste the link and tap Send to TV.": "Wklej link i dotknij Wyślij do TV.",
  "Removes the Movies tab and movie search results.":
      "Usuwa kartę Filmy i wyniki wyszukiwania filmów.",
  "Removes the TV Shows tab and show search results.":
      "Usuwa kartę Seriale i wyniki wyszukiwania seriali.",
  "Removes What's New from Movies and TV Shows: they open on All.":
      "Usuwa Nowości z Filmów i Seriali: otwierają się na Wszystkie.",
  "Removes the Recordings tab.": "Usuwa kartę Nagrania.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and add.":
      "Wpisywanie długiego linku pilotem jest uciążliwe. Zeskanuj ten kod aparatem telefonu i wklej tam link — pojawi się tutaj do sprawdzenia i dodania.",
  "Popular": "Popularne",
  "New": "Nowe",
  "Featured": "Polecane",
  "Search movies": "Szukaj filmów",
  "Search TV shows": "Szukaj seriali",
  "Title": "Tytuł",
  "Searching…": "Wyszukiwanie…",
  "Clear search": "Wyczyść wyszukiwanie",
  "Results for \"{query}\"": "Wyniki dla „{query}”",
  "No results for \"{query}\"": "Brak wyników dla „{query}”",
  "Choose a stream": "Wybierz strumień",
  "Couldn't replay the stream you picked. Choose one to resume.":
      "Nie udało się ponownie odtworzyć wybranego strumienia. Wybierz jeden, aby wznowić.",
  "Stream {n}": "Strumień {n}",
  "Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.":
      "Śledzenie oglądania obsługują Trakt i Simkl; VesperTV nie jest powiązany z żadnym z nich ani przez nich popierany.",
  "Sports scores, schedules and standings come from ESPN's and TheSportsDB's public data; VesperTV is not affiliated with or endorsed by either.":
      "Wyniki, terminarze i tabele sportowe pochodzą z publicznych danych ESPN i TheSportsDB; VesperTV nie jest powiązany z żadnym z nich ani przez nich popierany.",
  "Powered by Trakt (trakt.tv) and Simkl (simkl.com).":
      "Obsługiwane przez Trakt (trakt.tv) i Simkl (simkl.com).",
  "VesperTV is not affiliated with or endorsed by Trakt or Simkl.":
      "VesperTV nie jest powiązany z Trakt ani Simkl, ani przez nie popierany.",
  "Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.":
      "Dane sportowe z ESPN i TheSportsDB, czasy pomijania intra z IntroDB. VesperTV nie jest z nimi powiązany ani przez nie popierany, podobnie jak przez żadną z pokazanych lig ani drużyn.",
  "The scores provider asked us to slow down. Scores will be back in a few minutes.":
      "Dostawca wyników poprosił o zwolnienie tempa. Wyniki wrócą za kilka minut.",
  'ESPN refused this connection. VPNs are often blocked: try another VPN server or turn the VPN off.':
      "ESPN odrzucił to połączenie. VPN-y są często blokowane: spróbuj innego serwera VPN lub wyłącz VPN.",
  "ESPN refused the Sports helper too: in your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "ESPN odrzucił też pomocnika sportowego: w aplikacji VPN wyklucz VesperTV Sports helper z VPN (split tunneling).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN odrzucił to połączenie. VPN-y są często blokowane: spróbuj innego serwera VPN, wyłącz VPN albo dodaj pomocnika sportowego (Ustawienia > Sports Trak) i wyklucz go z VPN.",
  "Scores with a VPN":
      "Wyniki przy VPN",
  "Sports helper installed":
      "Pomocnik sportowy zainstalowany",
  "Add the Sports helper":
      "Dodaj pomocnika sportowego",
  "ESPN, where Sports Trak gets its scores, refuses most VPN servers. The free Sports helper is a small separate app: leave it out of your VPN (split tunneling) and Sports Trak's score requests skip the VPN, while VesperTV and your channels stay in it. It only fetches scores, only for VesperTV.":
      "ESPN, skąd Sports Trak pobiera wyniki, odrzuca większość serwerów VPN. Darmowy pomocnik sportowy to mała osobna aplikacja: wyklucz ją z VPN (split tunneling), a zapytania Sports Trak o wyniki ominą VPN, podczas gdy VesperTV i twoje kanały zostaną w nim. Pobiera tylko wyniki, tylko dla VesperTV.",
  "Leave it out of your VPN":
      "Wyklucz go z VPN",
  "The Sports helper is installed. In your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "Pomocnik sportowy jest zainstalowany. W aplikacji VPN wyklucz VesperTV Sports helper z VPN (split tunneling).",
  "Trakt & Simkl": "Trakt i Simkl",
  "Track what you watch, lists in the Media Hub":
      "Śledź, co oglądasz; listy w Media Hub",
  "Connected as {name} — press OK to disconnect":
      "Połączono jako {name} — naciśnij OK, aby rozłączyć",
  "Not available in this build yet": "Jeszcze niedostępne w tej wersji",
  "Connect a watch tracker: what you watch in the Media Hub is marked as watched on your account, and your lists show up as Media Hub rows. Nothing is sent unless you connect an account.":
      "Połącz tracker oglądania: to, co oglądasz w Media Hub, jest oznaczane jako obejrzane na Twoim koncie, a Twoje listy pojawiają się jako wiersze Media Hub. Nic nie jest wysyłane, dopóki nie połączysz konta.",
  "Watchlist and trending rows, scrobbling":
      "Wiersze listy do obejrzenia i trendów, scrobbling",
  "Watching and plan-to-watch rows, scrobbling":
      "Wiersze oglądanych i planowanych, scrobbling",
  "Titles from your lists play through your stream add-ons (Media Hub sources), by IMDb id. Only titles with an IMDb id are reported.":
      "Tytuły z Twoich list odtwarzają się przez dodatki ze strumieniami (źródła Media Hub), według identyfikatora IMDb. Zgłaszane są tylko tytuły z identyfikatorem IMDb.",
  "{name} connected.": "Połączono z {name}.",
  "Disconnect {name}?": "Rozłączyć {name}?",
  "Its rows leave the Media Hub and plays are no longer reported. Your account itself is untouched.":
      "Jego wiersze znikają z Media Hub, a odtworzenia nie są już zgłaszane. Samo konto pozostaje nietknięte.",
  "Disconnect": "Rozłącz",
  "Couldn't reach {name}. Check the connection.":
      "Nie udało się połączyć z {name}. Sprawdź połączenie.",
  "The code expired. Try again.": "Kod wygasł. Spróbuj ponownie.",
  "Sign-in was not completed. Try again.":
      "Logowanie nie zostało ukończone. Spróbuj ponownie.",
  "Connect {name}": "Połącz {name}",
  "On your phone or computer, open": "Na telefonie lub komputerze otwórz",
  "and enter this code:": "i wpisz ten kod:",
  "Waiting for you to approve…": "Czekanie na zatwierdzenie…",
  "Try again": "Spróbuj ponownie",
  "Trakt watchlist": "Lista do obejrzenia w Trakt",
  "Trending on Trakt": "Na topie w Trakt",
  "Watching on Simkl": "Oglądane w Simkl",
  "Simkl plan to watch": "Planowane w Simkl",
  "{n} channels": "Kanały: {n}",
  "No live games on your channels right now":
      "Na Twoich kanałach nie ma teraz meczów na żywo",
  "Connect Jellyfin / Emby": "Połącz Jellyfin / Emby",
  "User name": "Nazwa użytkownika",
  "Connect": "Połącz",
  "Enter the server address and your user name.":
      "Wpisz adres serwera i nazwę użytkownika.",
  "Wrong user name or password.": "Nieprawidłowa nazwa użytkownika lub hasło.",
  "This account has no movie or TV library.":
      "To konto nie ma biblioteki filmów ani seriali.",
  "Couldn't find a Jellyfin or Emby server at that address.":
      "Nie znaleziono serwera Jellyfin ani Emby pod tym adresem.",
  "Sign in to your own Jellyfin or Emby server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server (no transcoding).":
      "Zaloguj się na własnym serwerze Jellyfin lub Emby: jego biblioteki filmów i seriali pojawią się w Media Hub. Pliki są odtwarzane tak, jak są zapisane na serwerze (bez transkodowania).",
  "Your password is only sent to your server. VesperTV keeps the sign-in token the server gives back, not the password.":
      "Hasło jest wysyłane wyłącznie do Twojego serwera. VesperTV zachowuje token logowania zwrócony przez serwer, a nie hasło.",
  "Media Hub": "Media Hub",
  "Media Hub sources": "Źródła Media Hub",
  "Add-on sources for the Media Hub tab": "Źródła dodatków dla karty Media Hub",
  "Clear Media Hub?": "Wyczyścić Media Hub?",
  "Clear Media Hub": "Wyczyść Media Hub",
  "Media Hub cleared.": "Media Hub wyczyszczony.",
  "Include Media Hub tab data": "Uwzględnij dane karty Media Hub",
  "Media Hub sources and their watch progress are sent too":
      "Źródła Media Hub i postęp oglądania też zostaną wysłane",
  "The other device keeps its own Media Hub sources":
      "Drugie urządzenie zachowa własne źródła Media Hub",
  "Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.":
      "Dodaj źródło, aby przeglądać filmy i seriale. Działa każde źródło zgodne z formatem dodatków katalog/strumień.",
  "That link isn't a Media Hub source (it needs movie or series streams).":
      "Ten link nie jest źródłem Media Hub (wymaga strumieni filmów lub seriali).",
  "Removes every Media Hub source and its saved catalog from this device.":
      "Usuwa z tego urządzenia wszystkie źródła Media Hub i ich zapisane katalogi.",
  "Hide Media Hub": "Ukryj Media Hub",
  "Removes the Media Hub tab.": "Usuwa kartę Media Hub.",
  "Hide Multiview": "Ukryj Multiview",
  "Removes the Multiview row and the player's Open in Multiview button.":
      "Usuwa wiersz Multiview i przycisk Otwórz w Multiview w odtwarzaczu.",
  "Genre": "Gatunek",
  "All genres": "Wszystkie gatunki",
  "genre.Action": "Akcja",
  "genre.Adventure": "Przygodowy",
  "genre.Animation": "Animacja",
  "genre.Biography": "Biograficzny",
  "genre.Comedy": "Komedia",
  "genre.Crime": "Kryminał",
  "genre.Documentary": "Dokumentalny",
  "genre.Drama": "Dramat",
  "genre.Family": "Familijny",
  "genre.Fantasy": "Fantasy",
  "genre.History": "Historyczny",
  "genre.Horror": "Horror",
  "genre.Mystery": "Tajemnica",
  "genre.Romance": "Romans",
  "genre.Sci-Fi": "Sci-Fi",
  "genre.Sport": "Sportowy",
  "genre.Thriller": "Thriller",
  "genre.War": "Wojenny",
  "genre.Western": "Western",
  "genre.Reality-TV": "Reality TV",
  "genre.Talk-Show": "Talk-show",
  "genre.Game-Show": "Teleturniej",
  "OK: show/hide or add · Hold OK: favourite league, or send an added league back to the bank":
      "OK: pokaż/ukryj lub dodaj · Przytrzymaj OK: ulubiona liga lub cofnij dodaną ligę do banku",
  "Make favourite league": "Ustaw jako ulubioną ligę",
  "Remove from favourite": "Usuń z ulubionych",
  "{tab} opens on it and its games come first in Live now":
      "{tab} otwiera się na niej, a jej mecze są pierwsze w Teraz na żywo",
  "Send back to the league bank": "Cofnij do banku lig",
  "Favourite league": "Ulubiona liga",
  "◀ ▶ tabs  ·  OK to watch  ·  Hold OK for stats  ·  Back to close":
      "◀ ▶ karty  ·  OK, aby oglądać  ·  Przytrzymaj OK, aby zobaczyć statystyki  ·  Wstecz, aby zamknąć",
  "Click the game again or Enter: full screen  ·  Esc: stop":
      "Kliknij mecz ponownie lub Enter: pełny ekran  ·  Esc: stop",
  "Click again: watch here  ·  Hold: pick the channel":
      "Kliknij ponownie: oglądaj tutaj  ·  Przytrzymaj: wybierz kanał",
  "Movie genres": "Gatunki filmów",
  "TV show genres": "Gatunki seriali",
  "Recently watched": "Ostatnio oglądane",
  "Clear recent searches": "Wyczyść ostatnie wyszukiwania",
  "Data pool": "Data pool",
  "Data pool display": "Wyświetlanie Data pool",
  "Press OK while a live channel plays to open a second card under the channel info with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Naciśnij OK podczas odtwarzania kanału na żywo, aby otworzyć drugą kartę pod informacjami o kanale ze szczegółami strumienia: rozdzielczość, liczba klatek, kodeki, przepływność, warianty jakości, ścieżki dźwiękowe, bufor i HDR. Wyłączone: OK pokazuje tylko informacje o kanale.",
  "Reading the stream…": "Odczytywanie strumienia…",
  "Video": "Wideo",
  "Video bitrate": "Przepływność wideo",
  "Picture": "Obraz",
  "Quality variants": "Warianty jakości",
  "One (not adaptive)": "Jeden (nieadaptacyjny)",
  "Audio": "Dźwięk",
  "Audio tracks": "Ścieżki dźwiękowe",
  "Stream": "Strumień",
  "Buffered": "W buforze",
  "{seconds} s": "{seconds} s",
  "State": "Stan",
  "Buffering…": "Buforowanie…",
  "Playing for {time}": "Odtwarzanie od {time}",
  "Paused": "Wstrzymano",
  "Device HDR": "HDR urządzenia",
  "Not reported by the stream": "Strumień tego nie podaje",
  "Mono": "Mono",
  "Stereo": "Stereo",
  "Direct stream": "Strumień bezpośredni",
  "Yes": "Tak",
  "No": "Nie",
  "Stream bitrate": "Przepływność strumienia",
  "Declared bitrate": "Deklarowana przepływność",
  "Dropped frames": "Pominięte klatki",
  "(measured)": "(zmierzone)",
  "Measuring…": "Pomiar…",
  "Playlists & guide": "Playlisty i przewodnik",
  "Your playlists and their logins, the TV guide (EPG) and the viewer profiles.":
      "Twoje playlisty i ich dane logowania, przewodnik TV (EPG) oraz profile widzów.",
  "Everything the Media Hub uses: its add-on sources, online subtitles, Trakt & Simkl watch tracking and the optional TMDB key.":
      "Wszystko, czego używa Media Hub: źródła dodatków, napisy online, śledzenie oglądania Trakt i Simkl oraz opcjonalny klucz TMDB.",
  "Interface": "Interfejs",
  "How the app looks and what it shows: theme, tabs, matching the TV's frame rate, the player's extras and reminders.":
      "Wygląd aplikacji i to, co pokazuje: motyw, karty, dopasowanie liczby klatek telewizora, dodatki odtwarzacza i przypomnienia.",
  "Hide Movies, TV Shows, Media Hub, Recordings or Multiview":
      "Ukryj Filmy, Seriale, Media Hub, Nagrania lub Multiview",
  "Fixes for the picture on some Fire TV sticks":
      "Poprawki obrazu na niektórych kijach Fire TV",
  "Dolby Atmos to your soundbar or receiver":
      "Dolby Atmos do soundbaru lub amplitunera",
  "Surround passthrough (Dolby Atmos)":
      "Przekazywanie dźwięku przestrzennego (Dolby Atmos)",
  "Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.":
      "Wysyła dźwięk Dolby Digital, Dolby Atmos i DTS do soundbaru lub amplitunera bez zmian (przekazywanie HDMI), aby mógł odtworzyć Atmos. Wyłączone: to urządzenie najpierw zamienia ten dźwięk na zwykłe stereo/5.1, więc Atmos jest tracony. Gdy włączone, głośność tego dźwięku ustawia się tylko na telewizorze lub amplitunerze, a jeśli na jakimś kanale nic nie słychać, wyłącz tę opcję. Multiview zawsze używa zwykłego dźwięku (przekazywanie powodowało tam odtwarzanie wyciszonych ekranów). Działa od następnego kanału.",
  "Stream details when you press OK on a channel":
      "Szczegóły strumienia po naciśnięciu OK na kanale",
  "One list for every playlist, or one per playlist":
      "Jedna lista dla wszystkich playlist lub osobna dla każdej",
  "The connections tip when opening Multiview":
      "Wskazówka o połączeniach przy otwieraniu Multiview",
  "The \"Hold > to resume\" pill": "Plakietka „Przytrzymaj >, aby wznowić”",
  "Language and clock, what plays when the app starts, Fast startup, and clearing your history.":
      "Język i zegar, co odtwarza się po uruchomieniu aplikacji, szybkie uruchamianie i czyszczenie historii.",
  "App language and 24-hour clock": "Język aplikacji i zegar 24-godzinny",
  "Resume the last channel, Fast startup":
      "Wznów ostatni kanał, szybkie uruchamianie",
  "Clear searches, channels, Continue Watching":
      "Wyczyść wyszukiwania, kanały, Kontynuuj oglądanie",
  "Device & data": "Urządzenie i dane",
  "Move your whole setup to another device, keep a backup of it, and update VesperTV.":
      "Przenieś całą konfigurację na inne urządzenie, zachowaj jej kopię zapasową i zaktualizuj VesperTV.",
  "Move to group…": "Przenieś do grupy…",
  "Move {name} to": "Przenieś {name} do",
  "New group…": "Nowa grupa…",
  "Back to {group}": "Wróć do {group}",
  "New group": "Nowa grupa",
  "Group name": "Nazwa grupy",
  "{name} is now in {group}": "{name} jest teraz w grupie {group}",
  "Delete this group": "Usuń tę grupę",
  "{group} deleted. Its channels are back in their groups.":
      "Usunięto {group}. Jej kanały wróciły do swoich grup.",
  "Press Back to use the app now. Movies and TV Shows keep updating behind it.":
      "Naciśnij Wstecz, aby od razu korzystać z aplikacji. Filmy i Seriale nadal aktualizują się w tle.",
  "Update while VesperTV is closed": "Aktualizuj, gdy VesperTV jest zamknięty",
  "The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Przewodnik i Twoje playlisty aktualizują się według zwykłego harmonogramu nawet przy zamkniętej aplikacji, więc są gotowe po jej otwarciu. Niektóre urządzenia wstrzymują to w trybie czuwania. Także gdy VesperTV zostaje na ekranie i nikt go nie używa: nigdy podczas odtwarzania, nagrywania lub grania V-Musik ani przez 30 minut po użyciu pilota.",
  "Update in the background": "Aktualizuj w tle",
  "When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.":
      "Gdy aktualizacja zawartości jest wymagana, od razu otwórz Live TV i zaktualizuj Filmy i Seriale w tle. Wypełnią się w ciągu kilku następnych minut, a do tego czasu pilot może działać wolniej. Działa od następnego uruchomienia.",
  "Fast startup": "Szybkie uruchamianie",
  "Ask before exiting": "Pytaj przed wyjściem",
  "Back on the first screen asks before leaving, so one Back too many doesn't close the app.":
      "Wstecz na pierwszym ekranie pyta przed wyjściem, więc jedno Wstecz za dużo nie zamyka aplikacji.",
  "Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn't close the app.":
      "Menu na pierwszym ekranie pokazuje podpowiedź, a drugie Menu przechodzi do ekranu głównego Apple TV, więc jedno Menu za dużo nie zamyka aplikacji.",
  "Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.":
      "Otwiera aplikację bez czekania na wczytanie Filmów i Seriali; wypełniają się kilka sekund później. Dla szybkich urządzeń — na starszej przystawce wyłącz, jeśli aplikacja zamyka się sama zaraz po uruchomieniu. Działa od następnego uruchomienia.",
  "{group} created. Hold OK on a channel > Move to group… to add channels.":
      "Utworzono {group}. Przytrzymaj OK na kanale > Przenieś do grupy…, aby dodać kanały.",
  "Remove from {group}": "Usuń z {group}",
  "Send log": "Wyślij log",
  "Send the app's log to the developer": "Wyślij log aplikacji deweloperowi",
  "Sending...": "Wysyłanie...",
  "Send again": "Wyślij ponownie",
  "Log sent. Your code:": "Log wysłany. Twój kod:",
  "Mention this code on Reddit or Discord with what happened, so the developer can find your log.":
      "Podaj ten kod na Reddicie lub Discordzie razem z opisem, co się stało, aby deweloper mógł znaleźć Twój log.",
  "Something not working? Send the app's log to the VesperTV developer. It holds what the app did recently (this session and the last one) and your device model, nothing else.":
      "Coś nie działa? Wyślij log aplikacji deweloperowi VesperTV. Zawiera to, co aplikacja robiła ostatnio (ta sesja i poprzednia) oraz model urządzenia, nic więcej.",
  "Server addresses, user names, passwords and other private details are removed before sending.":
      "Adresy serwerów, nazwy użytkowników, hasła i inne prywatne dane są usuwane przed wysłaniem.",
  "Too many logs sent from here. Try again in an hour.":
      "Z tego miejsca wysłano zbyt wiele logów. Spróbuj ponownie za godzinę.",
  "Couldn't send the log. Check the internet connection and try again.":
      "Nie udało się wysłać logu. Sprawdź połączenie z internetem i spróbuj ponownie.",
  "Watch live": "Oglądaj na żywo",
  "Play from the start": "Odtwórz od początku",
  "What has been recorded so far": "To, co dotąd nagrano",
  "Stop recording": "Zatrzymaj nagrywanie",
  "Keeps what has been recorded": "Zachowuje to, co nagrano",
  "Cancel recording": "Anuluj nagrywanie",
  "Delete recording": "Usuń nagranie",
  "Frees {size}": "Zwalnia {size}",
  "Removes it from the list": "Usuwa z listy",
  "Recordings": "Nagrania",
  "Recording every {team} game": "Nagrywanie każdego meczu: {team}",
  "Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.":
      "Nic jeszcze nie nagrano. Przytrzymaj OK na meczu w {tab} i wybierz Nagraj albo przytrzymaj OK na kanale na żywo.",
  "Recording now": "Nagrywanie w toku",
  "Recorded": "Nagrane",
  "{used} of {cap} GB used": "Użyto {used} z {cap} GB",
  "{size} in the network folder": "{size} w folderze sieciowym",
  "Copy to this device": "Kopiuj na to urządzenie",
  "{size}, to watch without the network": "{size}, do oglądania bez sieci",
  "Play from the network folder": "Odtwórz z folderu sieciowego",
  "Copying to this device. It shows under Downloading.":
      "Kopiowanie na to urządzenie. Widać je w sekcji Pobieranie.",
  "On the network folder": "W folderze sieciowym",
  "Looking in the network folder…": "Przeszukiwanie folderu sieciowego…",
  "The network folder can't be reached: {reason}":
      "Nie można połączyć się z folderem sieciowym: {reason}",
  "Nothing new there. Downloads and recordings that another device saves there show up here.":
      "Nic nowego. Pobrania i nagrania zapisane tam przez inne urządzenie pojawiają się tutaj.",
  "Save only": "Tylko zapis",
  "Saved. Its files show in Recordings; this device keeps saving to itself.":
      "Zapisano. Jego pliki widać w Nagraniach; to urządzenie nadal zapisuje na sobie.",
  "Taking a tablet on a trip? Set up the same folder on it with Save only, then copy what the TV saved there: Recordings > On the network folder.":
      "Jedziesz z tabletem w podróż? Ustaw na nim ten sam folder z opcją Tylko zapis, a potem skopiuj to, co zapisał tam telewizor: Nagrania > W folderze sieciowym.",
  "The file is no longer in the network folder":
      "Pliku nie ma już w folderze sieciowym",
  "REC · {size}": "REC · {size}",
  "Waiting for a channel": "Oczekiwanie na kanał",
  "Interrupted · {size}": "Przerwano · {size}",
  "Missed": "Pominięte",
  "Failed": "Nie powiodło się",
  "Live channel": "Kanał na żywo",
  "Start early: {min} min": "Start wcześniej: {min} min",
  "Before a show's or game's scheduled start":
      "Przed planowanym początkiem programu lub meczu",
  "Keep recording: {min} min": "Nagrywaj dalej: {min} min",
  "After a show's or game's scheduled end, for overtime and late programmes. Ends sooner when another recording needs the connection.":
      "Po planowanym końcu programu lub meczu, na dogrywki i opóźnienia. Kończy się wcześniej, gdy inne nagranie potrzebuje połączenia.",
  "Space for recordings: {gb} GB": "Miejsce na nagrania: {gb} GB",
  "{used} used. Recording stops when this is full or the storage has less than 1 GB left.":
      "Użyto {used}. Nagrywanie zatrzymuje się, gdy limit zostanie wypełniony lub w pamięci zostanie mniej niż 1 GB.",
  "Save recordings to": "Zapisuj nagrania na",
  "USB drive / SD card": "Dysk USB / karta SD",
  "This device": "To urządzenie",
  "{free} free of {total}": "Wolne: {free} z {total}",
  "Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.":
      "Podłącz dysk USB lub kartę SD, aby nagrywać na nich. Nagrania na tym urządzeniu są usuwane po odinstalowaniu VesperTV.",
  "Recording in progress": "Trwa nagrywanie",
  "{title} is recording on {channel}. Your playlist allows one connection, so playing another of its channels stops the recording.":
      "{title} jest nagrywane na kanale {channel}. Twoja playlista dopuszcza jedno połączenie, więc odtworzenie innego jej kanału zatrzyma nagrywanie.",
  "Recording cancelled": "Nagrywanie anulowane",
  "Not enough free space to record": "Za mało wolnego miejsca na nagrywanie",
  "Recording {title}": "Nagrywanie: {title}",
  "{title} will be recorded": "{title} zostanie nagrane",
  "No longer recording every {team} game":
      "Nie nagrywam już każdego meczu: {team}",
  "Every {team} game will be recorded": "Każdy mecz {team} zostanie nagrany",
  "Waiting for a channel in the guide": "Oczekiwanie na kanał w przewodniku",
  "Record": "Nagraj",
  "{channel} · starts now": "{channel} · zaczyna się teraz",
  "{channel} · from {time}": "{channel} · od {time}",
  "Stop recording every {team} game": "Przestań nagrywać każdy mecz: {team}",
  "Record every {team} game": "Nagrywaj każdy mecz: {team}",
  "Recordings already made are kept": "Już wykonane nagrania zostają",
  "One team at a time, on the channel {tab} picks":
      "Jedna drużyna naraz, na kanale wybranym przez {tab}",
  "Replaces {team}": "Zastępuje: {team}",
  "Recording stopped": "Nagrywanie zatrzymane",
  "Margins, space and where recordings are saved":
      "Zapasy czasu, miejsce i lokalizacja zapisu nagrań",
  "Record until the show ends": "Nagrywaj do końca programu",
  "Record until I stop it": "Nagrywaj, dopóki nie zatrzymam",
  "Keeps going across shows (4 hours at most)":
      "Trwa między programami (maksymalnie 4 godziny)",
  "{title} · stops at {time}": "{title} · kończy się o {time}",
  "No guide for this channel: stops after 2 hours":
      "Brak przewodnika dla tego kanału: zatrzymuje się po 2 godzinach",
  "Cleared": "Wyczyszczono",
  "Saved — key verified ✓": "Zapisano — klucz zweryfikowany ✓",
  "Saved, but {service} rejected the key — double-check it":
      "Zapisano, ale {service} odrzuciło klucz — sprawdź go jeszcze raz",
  "This page doesn't add movies or shows":
      "Ta strona nie dodaje filmów ani seriali",
  "Open Media Hub sources": "Otwórz źródła Media Hub",
  "What these keys do": "Do czego służą te klucze",
  "Only for the \"Ready\" tag. Add content in Media Hub sources":
      "Tylko dla znacznika „Gotowe”. Treści dodaje się w Źródłach Media Hub",
  "College": "Uczelniane",
  "Support VesperTV": "Wesprzyj VesperTV",
  "How you can help": "Jak możesz pomóc",
  "VesperTV is free and always will be: no ads, no tracking, no paid features. The support page shows how you can help pay for the server, the website and development.":
      "VesperTV jest darmowy i zawsze taki będzie: bez reklam, bez śledzenia, bez płatnych funkcji. Strona wsparcia pokazuje, jak możesz pomóc pokryć koszty serwera, strony internetowej i rozwoju.",
  "Supporting is a thank-you, never a paywall: everyone gets the same app.":
      "Wsparcie to podziękowanie, nigdy bariera płatności: każdy dostaje tę samą aplikację.",
  "Language and clock, what plays when the app starts, Fast startup, your Home wallpaper, clearing your history, and remote tips.":
      "Język i zegar, co odtwarza się po uruchomieniu aplikacji, szybkie uruchamianie, tapeta ekranu Start, czyszczenie historii i wskazówki dotyczące pilota.",
  "Remote tips": "Wskazówki dotyczące pilota",
  "Every hold menu and shortcut, on your phone":
      "Każde menu przytrzymania i skrót, na telefonie",
  "Every hold menu and remote shortcut, on one page: hold OK on channels, groups and posters, the side panel on ← in full screen, Multiview, Sports Trak and more.":
      "Każde menu przytrzymania i skrót pilota na jednej stronie: przytrzymanie OK na kanałach, grupach i plakatach, panel boczny pod ← na pełnym ekranie, Multiview, Sports Trak i więcej.",
  "Scan with your phone, or open": "Zeskanuj telefonem lub otwórz",
  "Open": "Otwórz",
  "The basics: hold OK (about half a second) opens a menu almost everywhere. Back always steps out one level. OK twice on a channel = full screen.":
      "Podstawy: przytrzymanie OK (około pół sekundy) otwiera menu prawie wszędzie. Wstecz zawsze cofa o jeden poziom. Dwukrotne OK na kanale = pełny ekran.",
  "Fetching…": "Pobieranie…",
  "Plays through your other sources": "Odtwarza przez Twoje inne źródła",
  "Search Live TV, Movies, TV Shows & the Media Hub":
      "Szukaj w Live TV, Filmach, Serialach i Media Hub",
  "This file's format can't be played here. Try another stream (an MKV or MP4 one).":
      "Formatu tego pliku nie można tu odtworzyć. Spróbuj innego strumienia (MKV lub MP4).",
  "Your source sent a message instead of the video:":
      "Źródło wysłało wiadomość zamiast wideo:",
  "Added to the Media Hub: {names}": "Dodano do Media Hub: {names}",
  "Added to subtitle add-ons: {names}":
      "Dodano do dodatków z napisami: {names}",
  "Already added: {names}": "Już dodano: {names}",
  "Not usable in VesperTV: {names}": "Nieużyteczne w VesperTV: {names}",
  "Couldn't reach: {names}": "Nie udało się połączyć z: {names}",
  "On your phone, scan the code or open":
      "Na telefonie zeskanuj kod lub otwórz",
  "Code": "Kod",
  "Add {n} add-ons": "Dodaj dodatki: {n}",
  "Already added": "Już dodano",
  "Can't play in VesperTV": "Nie można odtworzyć w VesperTV",
  "Several links at once work too.": "Można też wkleić kilka linków naraz.",
  "{n} links checked": "Sprawdzone linki: {n}",
  "Press OK while a channel, movie or episode plays to open a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Naciśnij OK podczas odtwarzania kanału, filmu lub odcinka, aby otworzyć kartę ze szczegółami strumienia: rozdzielczość, liczba klatek, kodeki, przepływność, warianty jakości, ścieżki dźwiękowe, bufor i HDR. Wyłączone: OK pokazuje tylko informacje o kanale.",
  "Stream details when you press OK while watching":
      "Szczegóły strumienia po naciśnięciu OK podczas oglądania",
  "East Division": "Dywizja Wschodnia",
  "West Division": "Dywizja Zachodnia",
  "Score unavailable": "Wynik niedostępny",
  "Passing yards": "Jardy podań",
  "Rushing yards": "Jardy biegowe",
  "Net offence": "Atak netto",
  "First downs": "First down",
  "Sacks": "Sacki",
  "2nd down conversions": "Konwersje na 2. próbie",
  "Turnovers": "Straty piłki",
  "Penalties (yards)": "Kary (jardy)",
  "Field goals": "Field goale",
  "Time of possession": "Czas posiadania piłki",
  "Punting": "Puntowanie",
  "Kickoffs": "Kickoffy",
  "Kickoff returns": "Powroty po kickoffie",
  "Punt returns": "Powroty po puncie",
  "Pick channels myself": "Wybierz kanały ręcznie",
  "All groups": "Wszystkie grupy",
  "{count} selected": "Wybrano: {count}",
  "Select results": "Wybierz wyniki",
  "Clear results": "Wyczyść wyniki",
  "Browse all channels": "Przeglądaj wszystkie kanały",
  "My sports channels": "Moje kanały sportowe",
  "List name": "Nazwa listy",
  "Add to list": "Dodaj do listy",
  "Create list": "Utwórz listę",
  "Edit list": "Edytuj listę",
  "Versions": "Wersje",
  "My lists": "Moje listy",
  "League networks": "Stacje ligowe",
  "Sports networks": "Stacje sportowe",
  "Regional channels": "Kanały regionalne",
  "Channels": "Kanały",
  "Games": "Mecze",
  "Use a playlist group": "Użyj grupy z playlisty",
  "Rename list": "Zmień nazwę listy",
  "Delete list": "Usuń listę",
  "Filters": "Filtry",
  "Edit tags": "Edytuj tagi",
  "Country": "Kraj",
  "Network": "Stacja",
  "Sport": "Dyscyplina",
  "League": "Liga",
  "Group": "Grupa",
  "Unknown": "Nieznane",
  "Clear all": "Wyczyść wszystko",
  "Keep this list updated": "Aktualizuj tę listę",
  "Comma-separated tags": "Tagi rozdzielone przecinkami",
  "Add sources": "Dodaj źródła",
  "More sources": "Więcej źródeł",
  "Your added source": "Twoje dodane źródło",
  "This game": "Ten mecz",
  "hockey": "hokej",
  "basketball": "koszykówka",
  "football": "futbol amerykański",
  "soccer": "piłka nożna",
  "baseball": "baseball",
  "tennis": "tenis",
  "golf": "golf",
  "racing": "wyścigi",
  "Trailer": "Zwiastun",
  "Cast": "Obsada",
  "Unable to open trailer": "Nie można otworzyć zwiastuna",
  "Next episode airs {date}": "Następny odcinek: {date}",
  "Next episode: {code} · {date}": "Następny odcinek: {code} · {date}",
  "YouTube playback needs Android System WebView or Microsoft Edge WebView2.":
      "Odtwarzanie YouTube wymaga Android System WebView lub Microsoft Edge WebView2.",
  "YouTube could not play this video ({code}).":
      "YouTube nie mógł odtworzyć tego wideo ({code}).",
  "Open in YouTube": "Otwórz w YouTube",
  "Back 10 seconds": "Wstecz o 10 sekund",
  "Forward 10 seconds": "Do przodu o 10 sekund",
  "Play / pause": "Odtwórz / wstrzymaj",
  "Mark season watched": "Oznacz sezon jako obejrzany",
  "Mark season unwatched": "Oznacz sezon jako nieobejrzany",
  "Season {season} marked as watched":
      "Sezon {season} oznaczony jako obejrzany",
  "Season {season} marked as unwatched":
      "Sezon {season} oznaczony jako nieobejrzany",
  "Colour": "Kolor",
  "Kids profile": "Profil dziecka",
  "Photo": "Zdjęcie",
  "Profile": "Profil",
  "Actions": "Działania",
  "Active": "Aktywny",
  "Kids & PIN": "Dzieci i PIN",
  "Scan with your phone to add a photo":
      "Zeskanuj telefonem, aby dodać zdjęcie",
  "Choose a photo": "Wybierz zdjęcie",
  "Remove photo": "Usuń zdjęcie",
  "Choose a photo and tap Send to TV.":
      "Wybierz zdjęcie i dotknij Wyślij do TV.",
  "Your photo appears here automatically.":
      "Twoje zdjęcie pojawi się tutaj automatycznie.",
  "Could not read photo. Choose a JPEG or PNG under 2 MB.":
      "Nie udało się odczytać zdjęcia. Wybierz plik JPEG lub PNG poniżej 2 MB.",
  "Could not save profile. Try again.":
      "Nie udało się zapisać profilu. Spróbuj ponownie.",
  "Watch history": "Historia oglądania",
  "Hidden groups and channels": "Ukryte grupy i kanały",
  "Home rows layout": "Układ wierszy ekranu Start",
  "What should this profile get from Main?":
      "Co ten profil ma dostać z profilu Główny?",
  "Copies are independent. Playlists, accounts and device settings stay shared.":
      "Kopie są niezależne. Playlisty, konta i ustawienia urządzenia pozostają wspólne.",
  "Everything": "Wszystko",
  "None": "Nic",
  "Save name": "Zapisz nazwę",
  "Saving…": "Zapisywanie…",
  "Profile restrictions are fixed when the profile is created.":
      "Ograniczenia profilu są ustalane przy jego tworzeniu.",
  "{n} groups allowed": "Dozwolone grupy: {n}",
  "{groups} groups hidden · {channels} channels hidden":
      "Ukryte grupy: {groups} · ukryte kanały: {channels}",
  "Main cannot be deleted": "Profilu Główny nie można usunąć",
  "Hold OK on a profile to edit it. Hold OK on a season to mark it watched or unwatched.":
      "Przytrzymaj OK na profilu, aby go edytować. Przytrzymaj OK na sezonie, aby oznaczyć go jako obejrzany lub nieobejrzany.",
  "Coming soon": "Wkrótce",
  "Expand": "Rozwiń",
  "Fill the screen with the Timeline guide":
      "Wypełnij ekran przewodnikiem Timeline",
  "Channel numbers": "Numery kanałów",
  "Show a number before each channel in the guide.":
      "Pokazuj numer przed każdym kanałem w przewodniku.",
  "Long channel names on two lines": "Długie nazwy kanałów w dwóch wierszach",
  "Channel names that don't fit go on a second line in the guide.":
      "Nazwy kanałów, które się nie mieszczą, przechodzą w przewodniku do drugiego wiersza.",
  "Programme details in the guide": "Szczegóły programu w przewodniku",
  "Stay on a programme for 1 second to see its description under it.":
      "Zatrzymaj się na programie przez 1 sekundę, aby zobaczyć jego opis pod nim.",
  "The live channel fills the screen behind a see-through guide":
      "Kanał na żywo wypełnia ekran za przezroczystym przewodnikiem",
  "Source: {source}": "Źródło: {source}",
  "File size: {size}": "Rozmiar pliku: {size}",
  "File size unavailable": "Rozmiar pliku niedostępny",
  "Automatic trailers": "Automatyczne zwiastuny",
  "Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.":
      "Automatycznie odtwarzaj dostępne zwiastuny z dźwiękiem na stronach filmów i seriali IPTV oraz Media Hub.",
  "Trailers": "Zwiastuny",
  "Play trailers automatically on movie and show pages":
      "Odtwarzaj zwiastuny automatycznie na stronach filmów i seriali",
  "Trailers on Media Hub cards": "Zwiastuny na kartach Media Hub",
  "Resting on a title in Media Hub's rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide).":
      "Gdy zatrzymasz się na tytule w rzędach i kolekcjach Media Hub, jego karta się poszerza i odtwarza zwiastun, z dźwiękiem (Rozwiń kolekcję: z Plakatami ustawionymi na Szerokie).",
  "Remove \"{title}\" from history?": "Usunąć „{title}” z historii?",
  "Import from storage": "Importuj z pamięci",
  "Add M3U playlists and Media Hub sources from USB or external storage":
      "Dodaj playlisty M3U i źródła Media Hub z USB lub pamięci zewnętrznej",
  "Choose a folder": "Wybierz folder",
  // Add Playlist > File (2026-12-05).
  "This file is empty.": "Ten plik jest pusty.",
  "This file is too big (over {mb} MB).":
      "Ten plik jest za duży (ponad {mb} MB).",
  "This file is one stream (HLS), not a list of channels.":
      "Ten plik to pojedynczy strumień (HLS), a nie lista kanałów.",
  "This is not a channel playlist. Choose an M3U file.":
      "To nie jest playlista kanałów. Wybierz plik M3U.",
  "All files": "Wszystkie pliki",
  "Send it from your phone": "Wyślij z telefonu",
  "Scan this code with your phone on the same Wi-Fi as this TV and pick the playlist file there (Downloads, Google Drive, iCloud…). It comes straight to this TV, not through the internet.":
      "Zeskanuj ten kod telefonem połączonym z tą samą siecią Wi-Fi co ten telewizor i wybierz tam plik playlisty (Pobrane, Google Drive, iCloud…). Trafia prosto do tego telewizora, bez internetu.",
  "No network address found. Connect this TV to your Wi-Fi or network, then try again.":
      "Nie znaleziono adresu sieciowego. Połącz ten telewizor z Wi-Fi lub siecią i spróbuj ponownie.",
  "Pick the playlist file and tap Send to TV.":
      "Wybierz plik playlisty i dotknij Send to TV.",
  "Check the name here, then press Add Playlist.":
      "Sprawdź tutaj nazwę, a potem naciśnij Dodaj playlistę.",
  "Receiving… {size}": "Odbieranie… {size}",
  "Received {name}. Send another file to replace it.":
      "Odebrano {name}. Wyślij inny plik, aby go zastąpić.",
  "This device has no file picker. Send the file from your phone instead.":
      "To urządzenie nie ma wyboru plików. Wyślij plik z telefonu.",
  "Could not read this file.": "Nie udało się odczytać tego pliku.",
  "Received {name} from your phone. Check the name, then press Add Playlist.":
      "Odebrano {name} z telefonu. Sprawdź nazwę, a potem naciśnij Dodaj playlistę.",
  "Playlist file": "Plik playlisty",
  "Copying the file…": "Kopiowanie pliku…",
  "Current file: {name}": "Bieżący plik: {name}",
  "No file chosen yet.": "Nie wybrano jeszcze pliku.",
  "Choose a file": "Wybierz plik",
  "Choose another file": "Wybierz inny plik",
  "The playlist stays on this device: Sync leaves it out, Transfer and backups take it along. Update Content reads this copy again; for a newer file, choose it again.":
      "Playlista zostaje na tym urządzeniu: Synchronizacja ją pomija, transfer i kopie zapasowe ją zabierają. Aktualizuj zawartość odczytuje tę kopię ponownie; aby użyć nowszego pliku, wybierz go jeszcze raz.",
  "Choose a playlist file first.": "Najpierw wybierz plik playlisty.",
  "The file is gone. Choose it again.":
      "Pliku już nie ma. Wybierz go jeszcze raz.",
  "File": "Plik",
  "On this device only: Sync leaves it out. Update Content reads this copy again; for a newer file, choose it again.":
      "Tylko na tym urządzeniu: Synchronizacja ją pomija. Aktualizuj zawartość odczytuje tę kopię ponownie; aby użyć nowszego pliku, wybierz go jeszcze raz.",
  "Choose the file again": "Wybierz plik jeszcze raz",
  "The playlist file is no longer on this device. Choose it again in Playlist Manager.":
      "Pliku playlisty nie ma już na tym urządzeniu. Wybierz go jeszcze raz w Menedżerze playlist.",
  "Page does not open on the phone? A VPN on this TV can block it: turn the VPN off while you send the file.":
      "Strona nie otwiera się na telefonie? VPN na tym telewizorze może ją blokować: wyłącz VPN na czas wysyłania pliku.",
  "Import from storage?": "Zaimportować z pamięci?",
  "Import": "Importuj",
  "Import \"{name}\"? M3U playlists and included Media Hub sources are added without replacing your current setup.":
      "Zaimportować „{name}”? Playlisty M3U i dołączone źródła Media Hub zostaną dodane bez zastępowania obecnej konfiguracji.",
  "Import M3U playlists and Media Hub source links from USB, SD card or external storage. Choose M3U/M3U8 playlists or TXT/JSON source files.":
      "Importuj playlisty M3U i linki do źródeł Media Hub z USB, karty SD lub pamięci zewnętrznej. Wybierz playlisty M3U/M3U8 lub pliki źródeł TXT/JSON.",
  "Could not read this storage location. Use Choose a folder to grant access.":
      "Nie udało się odczytać tej lokalizacji. Użyj opcji Wybierz folder, aby przyznać dostęp.",
  "No folder picker on this device. Browse the storage devices below instead.":
      "To urządzenie nie ma selektora folderów. Przeglądaj zamiast tego poniższe nośniki.",
  "No playlists or source files in this folder.":
      "W tym folderze nie ma playlist ani plików źródeł.",
  "Imported {items} playlist items and {sources} Media Hub sources. {existing} sources already existed; {failed} could not be reached.":
      "Zaimportowano elementy playlist: {items} i źródła Media Hub: {sources}. Źródła, które już istniały: {existing}; niedostępne: {failed}.",
  "Could not import this file. Choose an M3U channel playlist or a TXT/JSON file containing Media Hub manifest links.":
      "Nie udało się zaimportować tego pliku. Wybierz playlistę kanałów M3U lub plik TXT/JSON z linkami manifestów Media Hub.",
  "Hide profiles": "Ukryj profile",
  "Hides the profiles row on Home.": "Ukrywa wiersz profili na ekranie Start.",
  "Mini player on Home": "Miniodtwarzacz na ekranie Start",
  "OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.":
      "OK na karcie kanału na żywo odtwarza go w prawym górnym rogu ekranu Start, ponowne OK otwiera go na pełnym ekranie (przy włączonym Podglądzie po zaznaczeniu karta, na której się zatrzymasz, odtwarza się sama). Odtwórz/Pauza lub przytrzymanie OK wyłącza go.",
  "Stop mini player": "Zatrzymaj miniodtwarzacz",
  "Turn off the mini player": "Wyłącz miniodtwarzacz",
  "Turn on the mini player": "Włącz miniodtwarzacz",
  "Preferred audio language": "Preferowany język dźwięku",
  "Preferred subtitle language": "Preferowany język napisów",
  "Source default": "Domyślny ze źródła",
  "Movies and episodes use these languages when available. Your manual track choices take priority when resuming.":
      "Filmy i odcinki używają tych języków, gdy są dostępne. Ręczne wybory ścieżek mają pierwszeństwo przy wznawianiu.",
  "Playback": "Odtwarzanie",
  "Frame rate & resolution": "Liczba klatek i rozdzielczość",
  "Video, audio, subtitles, trailers and player behaviour.":
      "Wideo, dźwięk, napisy, zwiastuny i zachowanie odtwarzacza.",
  "Theme, tabs, favourites and how the app looks.":
      "Motyw, karty, ulubione i wygląd aplikacji.",
  "Audio languages, subtitles and surround sound":
      "Języki dźwięku, napisy i dźwięk przestrzenny",
  "Media Hub playback": "Odtwarzanie Media Hub",
  "Default stream selection for movies and episodes":
      "Domyślny wybór strumienia dla filmów i odcinków",
  "Boxing": "Boks",
  "Stream sources": "Źródła strumieni",
  "Up/Down: browse · OK: switch · Back: close":
      "Góra/Dół: przeglądaj · OK: przełącz · Wstecz: zamknij",
  "Could not load stream sources.": "Nie udało się wczytać źródeł strumieni.",
  "Could not switch stream. Try another source.":
      "Nie udało się przełączyć strumienia. Spróbuj innego źródła.",
  "Current stream": "Bieżący strumień",
  "Size unknown": "Rozmiar nieznany",
  "View source URL": "Pokaż adres źródła",
  "Source URL": "Adres źródła",
  "Copy URL": "Kopiuj adres",
  "URL copied": "Adres skopiowany",
  "Goals alert": "Alert o golach",
  "Score alerts for My Teams on any screen":
      "Alerty o wynikach Moich drużyn na każdym ekranie",
  "Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.":
      "Pokazuj powiadomienie w lewym górnym rogu, gdy drużyna z Moich drużyn zdobędzie gola. Alerty podążają za źródłem wyników i są wstrzymywane, gdy wyniki są ukryte.",
  "{team} scored!": "{team} punktuje!",
  "{first} {firstScore} – {secondScore} {second}":
      "{first} {firstScore} – {secondScore} {second}",
  "Catch-up is not available for this channel.":
      "Catch-up nie jest dostępny dla tego kanału.",
  "This programme is not available in catch-up.":
      "Ten program nie jest dostępny w catch-up.",
  "Hide Catch-up group": "Ukryj grupę Catch-up",
  "Removes the TV tab's Catch-up row (every channel you can replay).":
      "Usuwa wiersz Catch-up z karty TV (każdy kanał, który można odtworzyć wstecz).",
  "No channels with catch-up.": "Brak kanałów z catch-up.",
  "Catch-up playlists": "Playlisty z catch-up",
  "Hidden here · {n} channels": "Ukryte tutaj · kanały: {n}",
  "Catch-up": "Catch-up",
  "Previous programme": "Poprzedni program",
  "Next programme": "Następny program",
  "Watch from the start": "Oglądaj od początku",
  "{time} behind live": "{time} za transmisją na żywo",
  "Back to live": "Wróć do transmisji na żywo",
  "Catch-up {time}": "Catch-up {time}",
  "Now": "Teraz",
  "Refined finish": "Dopracowane wykończenie",
  "Glossy surfaces, reflections and blur. Uses more graphics resources.":
      "Błyszczące powierzchnie, odbicia i rozmycie. Zużywa więcej zasobów graficznych.",
  "Video HDR": "HDR wideo",
  "Decoder HDR": "HDR dekodera",
  "Unknown / not reported": "Nieznane / niepodane",
  "{format} (stream)": "{format} (strumień)",
  "{format} (decoder)": "{format} (dekoder)",
  "File size": "Rozmiar pliku",
  "Remove goals alert for {league}": "Usuń alert o golach dla: {league}",
  "Goals alert for all of {league}": "Alert o golach dla całej ligi: {league}",
  "Notify me of every goal in this league (while VesperTV is open). Hide scores pauses alerts.":
      "Powiadamiaj o każdym golu w tej lidze (gdy VesperTV jest otwarty). Ukrycie wyników wstrzymuje alerty.",
  "Watch game button": "Przycisk Oglądaj mecz",
  "A reminded game offers Watch game in the player at kickoff":
      "Mecz z przypomnieniem oferuje w odtwarzaczu Oglądaj mecz w chwili rozpoczęcia",
  "When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.":
      "Gdy mecz z przypomnieniem ma się zaraz zacząć, w odtwarzaczu przez 10 minut pokazuje się przycisk Oglądaj mecz. Naciśnij Górę na pasku odtwarzacza, aby do niego dotrzeć, a potem OK, aby przełączyć na mecz na jego najlepszym kanale. Przypomnienie ustawisz przytrzymaniem na meczu. {app} musi być otwarty. Zapisywane dla tego profilu.",
  "Watch game": "Oglądaj mecz",
  // The player's Game stats option and Sports Trak's game menu (2026-12-05).
  "Game stats": "Statystyki meczu",
  "When the next episode starts by itself":
      "Kiedy następny odcinek zaczyna się sam",
  "Play the next episode": "Odtwórz następny odcinek",
  "30 seconds before the end": "30 sekund przed końcem",
  "When the episode ends": "Gdy odcinek się kończy",
  "Never": "Nigdy",
  "{when}. On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "{when}. Przy odcinkach seriali karta Następne odlicza czas, a następny odcinek zaczyna się sam. Nigdy: bez odliczania; odcinek gra do końca.",
  "Set goals alert for this match": "Ustaw alert o golach dla tego meczu",
  "Remove goals alert for this match": "Usuń alert o golach dla tego meczu",
  "Notify me when either team scores (while VesperTV is open). Hide scores pauses alerts.":
      "Powiadom mnie, gdy któraś z drużyn zdobędzie gola (gdy VesperTV jest otwarty). Ukrycie wyników wstrzymuje alerty.",
  "Could not save score alert.": "Nie udało się zapisać alertu o wyniku.",
  "1 hour before": "1 godzinę wcześniej",
  "1 day before": "1 dzień wcześniej",
  "1 week before": "1 tydzień wcześniej",
  "At game time only": "Tylko w chwili rozpoczęcia",
  "15 minutes before": "15 minut wcześniej",
  "Reminder timing": "Czas przypomnienia",
  "Advance reminders also notify at game time. VesperTV must be open.":
      "Wcześniejsze przypomnienia powiadamiają też w chwili rozpoczęcia. VesperTV musi być otwarty.",
  "This reminder time has passed": "Ten czas przypomnienia już minął",
  "Choose when to be reminded (while VesperTV is open)":
      "Wybierz, kiedy przypomnieć (gdy VesperTV jest otwarty)",
  "Starts in 1 hour": "Początek za 1 godzinę",
  "Starts in 1 day": "Początek za 1 dzień",
  "Starts in 1 week": "Początek za 1 tydzień",
  "Schedule": "Terminarz",
  "Every game of the season, cups included": "Każdy mecz sezonu, w tym puchary",
  "Could not load the schedule.": "Nie udało się wczytać terminarza.",
  "OK: stats, watch or game menu · Hold OK: game menu · CH+/CH-: month":
      "OK: statystyki, oglądanie lub menu meczu · Przytrzymaj OK: menu meczu · CH+/CH-: miesiąc",
  "No game this day.": "Brak meczu tego dnia.",
  "Next game": "Następny mecz",
  "Newest": "Najnowsze",
  "What happens when a catch-up programme ends":
      "Co się dzieje po zakończeniu programu catch-up",
  "Keep playing after the programme": "Graj dalej po programie",
  "Off: catch-up pauses when the programme you picked ends, so the next one doesn't start on its own; press Play to carry on. On: it keeps going like the channel did.":
      "Wyłączone: catch-up wstrzymuje się, gdy wybrany program się kończy, więc następny nie zaczyna się sam; naciśnij Odtwórz, aby kontynuować. Włączone: gra dalej tak, jak robił to kanał.",
  "Channel schedule": "Program kanału",
  "▲ ▼ programmes  ·  OK to watch  ·  Back to close":
      "▲ ▼ programy  ·  OK, aby oglądać  ·  Wstecz, aby zamknąć",
  "On now  ·  OK to watch live": "Teraz  ·  OK, aby oglądać na żywo",
  "Catch-up  ·  OK to watch from the start":
      "Catch-up  ·  OK, aby oglądać od początku",
  "Upcoming": "Nadchodzące",
  "Show group counts": "Pokaż liczbę elementów w grupach",
  "How many channels, movies or shows each group holds, beside its name.":
      "Ile kanałów, filmów lub seriali zawiera każda grupa, obok jej nazwy.",
  "{m} min back": "{m} min wstecz",
  "Starts in 5 minutes": "Początek za 5 minut",
  "5 minutes before and at programme time (while VesperTV is open)":
      "5 minut przed programem i w chwili jego rozpoczęcia (gdy VesperTV jest otwarty)",
  "Overlaps {title}. Your playlist has no free recording connection.":
      "Nakłada się na: {title}. Twoja playlista nie ma wolnego połączenia do nagrywania.",
  "Records the programme start to end. Manage it in Recordings.":
      "Nagrywa program od początku do końca. Zarządzaj nim w Nagraniach.",
  "Could not schedule recording. Check recording storage and try again.":
      "Nie udało się zaplanować nagrywania. Sprawdź miejsce na nagrania i spróbuj ponownie.",
  "▲ ▼ programmes  ·  OK for options  ·  Back to close":
      "▲ ▼ programy  ·  OK, aby zobaczyć opcje  ·  Wstecz, aby zamknąć",
  "Upcoming  ·  OK to remind or record":
      "Nadchodzące  ·  OK, aby przypomnieć lub nagrać",
  "Recording scheduled. Android may delay the start without exact alarm access.":
      "Nagrywanie zaplanowane. Bez dostępu do dokładnych alarmów Android może opóźnić start.",
  "Connect Jellyfin / Emby / Plex": "Połącz Jellyfin / Emby / Plex",
  "Connect Plex": "Połącz Plex",
  "Sign in on your phone and choose a Plex server":
      "Zaloguj się na telefonie i wybierz serwer Plex",
  "Sign in with Plex on your phone, then choose a server. Your movie and TV libraries appear in the Media Hub. Files play directly, without transcoding.":
      "Zaloguj się w Plex na telefonie, a potem wybierz serwer. Twoje biblioteki filmów i seriali pojawią się w Media Hub. Pliki są odtwarzane bezpośrednio, bez transkodowania.",
  "Could not connect to Plex. Try again.":
      "Nie udało się połączyć z Plex. Spróbuj ponownie.",
  "Plex sign-in expired. Try again.":
      "Logowanie do Plex wygasło. Spróbuj ponownie.",
  "Plex access was denied. Sign in again.":
      "Odmówiono dostępu do Plex. Zaloguj się ponownie.",
  "Could not reach this Plex server. Check that it is online and accessible from this device.":
      "Nie udało się połączyć z tym serwerem Plex. Sprawdź, czy jest online i dostępny z tego urządzenia.",
  "Choose a Plex server": "Wybierz serwer Plex",
  "No Plex servers are available on this account.":
      "To konto nie ma dostępnych serwerów Plex.",
  "Sign in again": "Zaloguj się ponownie",
  "Scan the QR code or visit {url} and enter this code:":
      "Zeskanuj kod QR lub odwiedź {url} i wpisz ten kod:",
  "Customize title page": "Dostosuj stronę tytułu",
  "Choose the order of rows below title details. Saved for this viewer.":
      "Wybierz kolejność wierszy pod szczegółami tytułu. Zapisywane dla tego profilu.",
  "Set preferred channel": "Ustaw preferowany kanał",
  "Automatic channel": "Kanał automatyczny",
  "Preferred channel for {team}": "Preferowany kanał dla: {team}",
  "Saved channel is unavailable": "Zapisany kanał jest niedostępny",
  "Hold OK on a team for schedule, preferred channel or unfollow · on a game to pick the channel":
      "Przytrzymaj OK na drużynie, aby zobaczyć terminarz, preferowany kanał lub przestać obserwować · na meczu, aby wybrać kanał",
  "Channel preferences and settings for {tab}.":
      "Preferencje kanałów i ustawienia dla: {tab}.",
  "Preferred channel countries": "Preferowane kraje kanałów",
  "Prefer local channels while keeping other matches available":
      "Preferuj lokalne kanały, zachowując dostępność innych dopasowań",
  "Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.":
      "Preferuj te kraje wśród kanałów pasujących do meczu. Inne kraje pozostają dostępne. Twoje wybory kanałów dla meczów i drużyn nadal mają pierwszeństwo.",
  "Selected countries have equal priority. Match evidence comes before country, then video quality within each group. Saved for this viewer.":
      "Wybrane kraje mają równy priorytet. Dowody dopasowania są ważniejsze niż kraj, a w każdej grupie liczy się potem jakość wideo. Zapisywane dla tego profilu.",
  "No country preference": "Brak preferencji kraju",
  "Keep the current automatic ranking": "Zachowaj obecny automatyczny ranking",
  "Canada": "Kanada",
  "United States": "Stany Zjednoczone",
  "United Kingdom": "Wielka Brytania",
  "Portugal": "Portugalia",
  "Greece": "Grecja",
  "Ireland": "Irlandia",
  "Netherlands": "Holandia",
  "Belgium": "Belgia",
  "Switzerland": "Szwajcaria",
  "Austria": "Austria",
  "Denmark": "Dania",
  "Sweden": "Szwecja",
  "Norway": "Norwegia",
  "Finland": "Finlandia",
  "Poland": "Polska",
  "Czechia": "Czechy",
  "Slovakia": "Słowacja",
  "Hungary": "Węgry",
  "Romania": "Rumunia",
  "Bulgaria": "Bułgaria",
  "Croatia": "Chorwacja",
  "Serbia": "Serbia",
  "Slovenia": "Słowenia",
  "Bosnia and Herzegovina": "Bośnia i Hercegowina",
  "Albania": "Albania",
  "Türkiye": "Turcja",
  "Ukraine": "Ukraina",
  "Australia": "Australia",
  "New Zealand": "Nowa Zelandia",
  "Brazil": "Brazylia",
  "Mexico": "Meksyk",
  "Argentina": "Argentyna",
  "Cyprus": "Cypr",
  "Estonia": "Estonia",
  "Latvia": "Łotwa",
  "Lithuania": "Litwa",
  "Luxembourg": "Luksemburg",
  "Malta": "Malta",
  "Iceland": "Islandia",
  "Preferred playlist": "Preferowana playlista",
  "Try matching channels from this playlist first":
      "Najpierw próbuj dopasować kanały z tej playlisty",
  "Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.":
      "Wśród porównywalnych dopasowań meczów preferuj tę playlistę, potem preferowane kraje, potem jakość wideo. Twoje wybory kanałów dla meczów i drużyn nadal mają pierwszeństwo. Inne playlisty pozostają dostępne.",
  "Your preferred playlist is unavailable or disabled. Other matching playlists will be used.":
      "Preferowana playlista jest niedostępna lub wyłączona. Zostaną użyte inne pasujące playlisty.",
  "No playlist preference": "Brak preferencji playlisty",
  "Disabled": "Wyłączona",
  "No playlists yet": "Brak playlist",
  "Selected countries have equal priority. Match evidence comes first, then preferred playlist, country and video quality. Saved for this viewer.":
      "Wybrane kraje mają równy priorytet. Najpierw liczą się dowody dopasowania, potem preferowana playlista, kraj i jakość wideo. Zapisywane dla tego profilu.",
  "Rank countries equally": "Traktuj kraje równorzędnie",
  "Hide leagues with no games": "Ukryj ligi bez meczów",
  "Show only leagues with games on the selected day":
      "Pokazuj tylko ligi z meczami w wybranym dniu",
  "Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.":
      "Podąża za wybranym dniem w Sports Trak. Ligi pozostają widoczne, gdy terminarze się wczytują lub są niedostępne. Zapisane ligi i ich kolejność są zachowane w Edytuj ligi. Zapisywane dla tego profilu.",
  "Free about {mb} MB and try again.":
      "Zwolnij około {mb} MB i spróbuj ponownie.",
  "Could not check free storage. Restart VesperTV and try again.":
      "Nie udało się sprawdzić wolnego miejsca. Uruchom VesperTV ponownie i spróbuj jeszcze raz.",
  "Could not check the update size. Check for updates and try again.":
      "Nie udało się sprawdzić rozmiaru aktualizacji. Sprawdź aktualizacje i spróbuj ponownie.",
  "Download failed. Please try again.":
      "Pobieranie nie powiodło się. Spróbuj ponownie.",
  "Metadata provided by TMDB.": "Metadane dostarcza TMDB.",
  "No matching title found in your playlists.":
      "W Twoich playlistach nie znaleziono pasującego tytułu.",
  "Skip intro": "Pomiń intro",
  "Skip recap": "Pomiń streszczenie",
  "Skip credits": "Pomiń napisy końcowe",
  "Skip intro and credits button":
      "Przycisk pomijania intra i napisów końcowych",
  "Skip intros and credits on TV show episodes":
      "Pomijaj intra i napisy końcowe w odcinkach seriali",
  "On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show's IMDb id, season and episode number, nothing else.":
      "W odcinkach seriali przycisk pomija intro, streszczenie i napisy końcowe (lub odtwarza następny odcinek). Naciśnij OK, gdy jest widoczny. Czasy pochodzą z IntroDB (introdb.app), bezpłatnej bazy społecznościowej: jest ona odpytywana identyfikatorem IMDb serialu, numerem sezonu i odcinka, niczym więcej.",
  "Betting odds": "Kursy bukmacherskie",
  "Show betting odds": "Pokaż kursy bukmacherskie",
  "The line and over/under on game cards, more in the game stats":
      "Linia i over/under na kartach meczów, więcej w statystykach meczu",
  "Show the line and over/under on games":
      "Pokazuj linię i over/under przy meczach",
  "Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.":
      "Kursy przychodzą razem z wynikami (jeden bukmacher, głównie ligi północnoamerykańskie) i pokazują się przed meczem i w jego trakcie. Tylko do wyświetlania: {app} nigdy nie przyjmuje zakładów ani nie linkuje do bukmachera. Zapisywane dla tego profilu.",
  "Moneyline": "Moneyline",
  "Spread": "Spread",
  "Over": "Over",
  "Under": "Under",
  "Draw": "Remis",
  "Favourite": "Faworyt",
  "Total": "Suma",
  "Betting odds · {book}": "Kursy bukmacherskie · {book}",
  "Playlist editor": "Edytor playlist",
  "Rename, hide copies, fallbacks and stream test, from your phone or PC":
      "Zmiana nazw, ukrywanie kopii, kanały zapasowe i test strumieni, z telefonu lub komputera",
  "Rename, change logos, hide copies and dead streams, set fallback channels and clean up the guide, from your phone or PC. Your provider's playlist is never changed: edits are kept on this device and run again on every content update.":
      "Zmieniaj nazwy, logo, ukrywaj kopie i martwe strumienie, ustawiaj kanały zapasowe i porządkuj przewodnik, z telefonu lub komputera. Playlista dostawcy nigdy nie jest zmieniana: edycje są zapisywane na tym urządzeniu i stosowane ponownie przy każdej aktualizacji zawartości.",
  "Could not open the editor: {e}": "Nie udało się otworzyć edytora: {e}",
  "Phone: scan the code.": "Telefon: zeskanuj kod.",
  "PC: open this address in a browser":
      "Komputer: otwórz ten adres w przeglądarce",
  "and enter the code": "i wpisz kod",
  "Same Wi-Fi or network as this device. The editor closes when you leave this screen.":
      "Ta sama sieć Wi-Fi lub sieć co to urządzenie. Edytor zamyka się po opuszczeniu tego ekranu.",
  "Open in browser": "Otwórz w przeglądarce",
  "Saved from your phone or PC: {name}":
      "Zapisano z telefonu lub komputera: {name}",
  "Stream test {done}/{total}: {name}": "Test strumieni {done}/{total}: {name}",
  "Stream test: {done}/{total} tested.":
      "Test strumieni: przetestowano {done}/{total}.",
  "Switch to another copy when a channel fails":
      "Przełączaj na inną kopię, gdy kanał zawiedzie",
  "If a channel doesn't start or keeps dropping, play its next copy (FHD, then HD…) or your fallback channels, without an error screen.":
      "Jeśli kanał się nie uruchamia lub ciągle się przerywa, odtwórz jego następną kopię (FHD, potem HD…) lub kanały zapasowe, bez ekranu błędu.",
  "Hide lower-quality copies": "Ukryj kopie niższej jakości",
  "Only the best copy of each channel is listed; the others stay as automatic fallbacks.":
      "Wyświetlana jest tylko najlepsza kopia każdego kanału; pozostałe zostają jako automatyczne zapasowe.",
  "Hide separator rows": "Ukryj wiersze-separatory",
  "Rows like ##### SPORTS #####": "Wiersze takie jak ##### SPORTS #####",
  "{n} channels hidden by the editor": "Kanały ukryte przez edytor: {n}",
  "Rename channel": "Zmień nazwę kanału",
  "Channel name": "Nazwa kanału",
  "Rename…": "Zmień nazwę…",
  "Use the provider's name": "Użyj nazwy od dostawcy",
  "Trying another copy: {name}": "Próba innej kopii: {name}",
  "Previous month": "Poprzedni miesiąc",
  "Next month": "Następny miesiąc",
  "Pause": "Pauza",
  "No guide information": "Brak informacji z przewodnika",
  "Playing {name}": "Odtwarzanie: {name}",
  "Up": "Góra",
  "Down": "Dół",
  "Recently added": "Ostatnio dodane",
  "Recently added channels": "Ostatnio dodane kanały",
  "Adds a TV tab group with the channels your playlists added in the last 14 days.":
      "Dodaje do karty TV grupę z kanałami dodanymi do playlist w ciągu ostatnich 14 dni.",
  "No channels added in the last 14 days.":
      "Brak kanałów dodanych w ostatnich 14 dniach.",
  "Live buffer": "Bufor transmisji na żywo",
  "Buffer": "Bufor",
  "Gradual": "Stopniowy",
  "Hide short dropouts on live channels":
      "Ukrywaj krótkie przerwy na kanałach na żywo",
  "Small (1.5 seconds)": "Mały (1,5 sekundy)",
  "Gradual (starts fast, builds up)": "Stopniowy (szybki start, potem narasta)",
  "building at 96 % speed": "narasta z prędkością 96 %",
  "4 seconds": "4 sekundy",
  "8 seconds": "8 sekund",
  "12 seconds": "12 sekund",
  "{size}. Live channels store this much before playing, so short dropouts from the server don't show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.":
      "{size}. Kanały na żywo gromadzą tyle przed odtwarzaniem, więc krótkie przerwy z serwera nie są widoczne. Większy bufor ukrywa dłuższe przerwy, ale kanały startują później i grają z takim opóźnieniem względem transmisji na żywo. Działa od następnego kanału.",
  "Seasons": "Sezony",
  "Playlist editor (Test flight)": "Edytor playlist (wersja testowa)",
  "Add screen": "Dodaj ekran",
  "Enlarge screen": "Powiększ ekran",
  "Equal screens": "Równe ekrany",
  "Exit full screen": "Wyjdź z pełnego ekranu",
  "Remove screen": "Usuń ekran",
  "= audio follows the selected screen · OK for options · hold OK to enlarge":
      "= dźwięk podąża za wybranym ekranem · OK, aby zobaczyć opcje · przytrzymaj OK, aby powiększyć",
  "Search and add": "Szukaj i dodaj",
  "Hide league names": "Ukryj nazwy lig",
  "Show league names": "Pokaż nazwy lig",
  "Check up to 4 live games, then choose Open Multiview":
      "Zaznacz do 4 meczów na żywo, a potem wybierz Otwórz Multiview",
  "Only live games can be added": "Można dodać tylko mecze na żywo",
  "Multiview shows up to 4 screens": "Multiview pokazuje maksymalnie 4 ekrany",
  "Check at least one live game": "Zaznacz co najmniej jeden mecz na żywo",
  "Open Multiview ({n})": "Otwórz Multiview ({n})",
  "Play in Multiview": "Odtwórz w Multiview",
  "Check other live games to watch together":
      "Zaznacz inne mecze na żywo, aby oglądać je razem",
  "{n} sources": "Źródła: {n}",
  "Not listed yet": "Jeszcze nie ma na liście",
  "The newest episode may not be in the catalog yet. Press Play to ask your sources.":
      "Najnowszego odcinka może jeszcze nie być w katalogu. Naciśnij Odtwórz, aby zapytać swoje źródła.",
  "The channel stopped. Still trying to reconnect...":
      "Kanał się zatrzymał. Nadal próbuję połączyć ponownie...",
  "Software video": "Wideo programowe",
  "Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.":
      "Włącz, jeśli kanały lub filmy pozostają czarne, a dźwięk lub strumień gra. Rysuje wideo bez użycia ścieżki karty graficznej. Zużywa więcej procesora w 4K. Działa od następnego wideo.",
  "For PCs where video stays black":
      "Dla komputerów, na których wideo pozostaje czarne",
  "Sync": "Synchronizacja",
  "Keep your setup and watch progress together across devices":
      "Utrzymuj konfigurację i postęp oglądania zsynchronizowane na urządzeniach",
  "Keep your setup and watch progress together across devices. No account needed.":
      "Utrzymuj konfigurację i postęp oglądania zsynchronizowane na urządzeniach. Konto nie jest potrzebne.",
  "Restart now": "Uruchom ponownie teraz",
  "Your playlists and sources from your other devices are ready. Restart VesperTV to load them.":
      "Playlisty i źródła z Twoich innych urządzeń są gotowe. Uruchom VesperTV ponownie, aby je wczytać.",
  "Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.":
      "Niektóre zmiany pojawią się po ponownym uruchomieniu VesperTV. Zdjęcia profili zostają na każdym urządzeniu. Playlisty zaimportowane z pliku (dysk USB, karta SD lub folder) nie synchronizują się: zaimportuj plik na każdym urządzeniu. Playlisty dodane linkiem lub logowaniem Xtream synchronizują się normalnie.",
  "The sync code was reset on another device. Link this device again.":
      "Kod synchronizacji został zresetowany na innym urządzeniu. Połącz to urządzenie ponownie.",
  "Not synced yet": "Jeszcze nie zsynchronizowano",
  "Last sync: {time}": "Ostatnia synchronizacja: {time}",
  "Sync now": "Synchronizuj teraz",
  "Link a device": "Połącz urządzenie",
  "Show recovery code": "Pokaż kod odzyskiwania",
  "Reset sync code": "Zresetuj kod synchronizacji",
  "Stop syncing on this device": "Zatrzymaj synchronizację na tym urządzeniu",
  "Your data stays on this device. Other devices keep syncing.":
      "Dane zostają na tym urządzeniu. Pozostałe urządzenia nadal się synchronizują.",
  "Set up sync": "Skonfiguruj synchronizację",
  "I have a code": "Mam kod",
  "Recovery code": "Kod odzyskiwania",
  "Save this code. It's the only way back in if you lose all your devices. We can't recover it.":
      "Zapisz ten kod. To jedyny sposób powrotu, jeśli stracisz wszystkie urządzenia. Nie możemy go odzyskać.",
  "On the other device, open Settings > Backup & devices > Sync > I have a code.":
      "Na drugim urządzeniu otwórz Ustawienia > Kopia zapasowa i urządzenia > Synchronizacja > Mam kod.",
  "Expires in {time}": "Wygasa za {time}",
  "I saved my recovery code": "Kod odzyskiwania zapisany",
  "Enter your 26-character recovery code": "Wpisz 26-znakowy kod odzyskiwania",
  "Enter the 16-digit link code shown on the other device":
      "Wpisz 16-cyfrowy kod połączenia wyświetlany na drugim urządzeniu",
  "Use a link code": "Użyj kodu połączenia",
  "Use a recovery code": "Użyj kodu odzyskiwania",
  "Link code": "Kod połączenia",
  "Join sync": "Dołącz do synchronizacji",
  "This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.":
      "Ta synchronizacja ma już {max} urządzeń. Zatrzymaj synchronizację na jednym z nich i spróbuj ponownie. Urządzenie nieużywane przez 30 dni samo zwalnia miejsce.",
  "Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.":
      "Zresetowanie kodu synchronizacji usuwa wszystkie Twoje zaszyfrowane dane z serwera. Każde inne urządzenie przestaje się synchronizować i trzeba je połączyć ponownie nowym kodem. Zapisz nowy kod odzyskiwania.",
  "This code works for one device, once. Create a new code to link another device.":
      "Ten kod działa dla jednego urządzenia, jednorazowo. Utwórz nowy kod, aby połączyć kolejne urządzenie.",
  "Sync a phone? Scan the QR code": "Zsynchronizować telefon? Zeskanuj kod QR",
  "This device already syncs. To link it with the scanned code, stop syncing here first.":
      "To urządzenie jest już synchronizowane. Aby połączyć je ze zeskanowanym kodem, najpierw zatrzymaj tutaj synchronizację.",
  "Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.":
      "Dołączyć do synchronizacji urządzenia, które pokazało ten kod? Od tej chwili oba będą miały te same playlisty, ulubione i ustawienia.",
  "Guide transparency": "Przezroczystość przewodnika",
  "{percent}%": "{percent}%",
  "0% is solid; 100% is clear.":
      "0% to pełne krycie; 100% to pełna przezroczystość.",
  "Football 🏈": "Futbol amerykański 🏈",
  "Football ⚽": "Piłka nożna ⚽",
  "Hockey 🏒": "Hokej 🏒",
  "Basketball 🏀": "Koszykówka 🏀",
  "Baseball ⚾": "Baseball ⚾",
  "Golf ⛳": "Golf ⛳",
  "Fighting 🥊": "Sporty walki 🥊",
  "Motorsport 🏎️": "Sporty motorowe 🏎️",
  "Tennis 🎾": "Tenis 🎾",
  "Rugby 🏉": "Rugby 🏉",
  "Cricket 🏏": "Krykiet 🏏",
  "Darts 🎯": "Darts 🎯",
  "Volleyball 🏐": "Siatkówka 🏐",
  "Australian football 🏉": "Futbol australijski 🏉",
  "Hide Live TV": "Ukryj Live TV",
  "Removes the Live TV tab.": "Usuwa kartę Live TV.",
  "Hide Sports Trak": "Ukryj Sports Trak",
  "Removes Sports Trak from navigation and turns off Sports Mode.":
      "Usuwa Sports Trak z nawigacji i wyłącza Tryb sportowy.",
  "Choose which tabs to show.": "Wybierz karty do wyświetlania.",
  "Alerts over other apps (beta)": "Alerty nad innymi aplikacjami (beta)",
  "Checking overlay access…": "Sprawdzanie dostępu do nakładek…",
  "Overlay access granted": "Dostęp do nakładek przyznany",
  "Open settings to allow overlays":
      "Otwórz ustawienia, aby zezwolić na nakładki",
  "Overlay access not available": "Dostęp do nakładek niedostępny",
  "Open overlay settings": "Otwórz ustawienia nakładek",
  "Allow VesperTV to display over other apps, then return here.":
      "Zezwól VesperTV na wyświetlanie nad innymi aplikacjami, a potem wróć tutaj.",
  "Test popup over other apps": "Testowe powiadomienie nad innymi aplikacjami",
  "Overlay test running. Switch to another app.":
      "Test nakładki trwa. Przełącz się na inną aplikację.",
  "Waits 10 seconds, shows a test card for 6 seconds, then stops.":
      "Czeka 10 sekund, pokazuje kartę testową przez 6 sekund, po czym się kończy.",
  "Test popup in 10 seconds. Switch to another app.":
      "Testowe powiadomienie za 10 sekund. Przełącz się na inną aplikację.",
  "The overlay test could not start. Check overlay access and try again.":
      "Nie udało się uruchomić testu nakładki. Sprawdź dostęp do nakładek i spróbuj ponownie.",
  "Test finished. Check whether the popup appeared in the other app.":
      "Test zakończony. Sprawdź, czy powiadomienie pojawiło się w drugiej aplikacji.",
  "Overlay test cancelled.": "Test nakładki anulowany.",
  "The overlay test could not run on this device.":
      "Test nakładki nie mógł zostać uruchomiony na tym urządzeniu.",
  "VesperTV overlay test": "Test nakładki VesperTV",
  "This test closes after 6 seconds.": "Ten test zamknie się po 6 sekundach.",
  "Overlay tests": "Testy nakładek",
  "No delay": "Bez opóźnienia",
  "{value} · sound later": "{value} · dźwięk później",
  "{value} · sound earlier": "{value} · dźwięk wcześniej",
  "Audio sync": "Synchronizacja dźwięku",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. OK when it matches.":
      "Dźwięk wyprzedza obraz? Naciśnij Prawo. Dźwięk się spóźnia? Naciśnij Lewo. OK, gdy się zgadza.",
  "Reset": "Resetuj",
  "Audio delay": "Opóźnienie dźwięku",
  "For sound that is ahead of or behind the picture. Also in the player: Audio sync.":
      "Dla dźwięku, który wyprzedza lub spóźnia się względem obrazu. Także w odtwarzaczu: Synchronizacja dźwięku.",
  "Phone notifications": "Powiadomienia na telefonie",
  "Game reminders": "Przypomnienia o meczach",
  "Goal alerts": "Alerty o golach",
  "Following games": "Obserwowane mecze",
  "Following goals: {game}": "Obserwowanie goli: {game}",
  "Starting now": "Zaczyna się teraz",
  "Stop": "Stop",
  "Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.":
      "Powiadamiaj ten telefon o przypomnieniach o meczach i obserwowanych golach, nawet gdy aplikacja jest zamknięta. Zapisywane dla tego profilu.",
  "Game reminders and goal alerts while the app is closed":
      "Przypomnienia o meczach i alerty o golach przy zamkniętej aplikacji",
  "{home} vs {away}": "{home} vs {away}",
  "Channels list": "Lista kanałów",
  "Stream info": "Informacje o strumieniu",
  "TV add-on": "Dodatek TV",
  "TV add-on lists a source of live channels under Media Hub > Live TV (on by itself for TV-type add-ons).":
      "Dodatek TV wyświetla źródło kanałów na żywo w Media Hub > Live TV (włącza się sam dla dodatków typu TV).",
  "No live channels. In Media Hub sources, turn on TV add-on for a source of live channels.":
      "Brak kanałów na żywo. W źródłach Media Hub włącz Dodatek TV dla źródła kanałów na żywo.",
  "◀ Catch-up": "◀ Catch-up",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. Hold to go faster. OK when it matches.":
      "Dźwięk wyprzedza obraz? Naciśnij Prawo. Dźwięk się spóźnia? Naciśnij Lewo. Przytrzymaj, aby szybciej. OK, gdy się zgadza.",
  // Subtitle sync (player, per title).
  "Subtitle sync": "Synchronizacja napisów",
  "{value} · subtitles later": "{value} · napisy później",
  "{value} · subtitles earlier": "{value} · napisy wcześniej",
  "Subtitles too early? Press Right. Too late? Press Left. Hold to go faster. OK when they match.":
      "Napisy za wcześnie? Naciśnij Prawo. Za późno? Naciśnij Lewo. Przytrzymaj, aby szybciej. OK, gdy się zgadzają.",
  "Saved for this channel.": "Zapisano dla tego kanału.",
  "Saved for this title.": "Zapisano dla tego tytułu.",
  "Saved for every episode of this show.":
      "Zapisano dla wszystkich odcinków tego serialu.",
  "This removes it for every profile on this device. To hide it for this profile only, turn off Enabled instead.":
      "To usuwa je dla każdego profilu na tym urządzeniu. Aby ukryć je tylko dla tego profilu, wyłącz zamiast tego opcję Włączone.",
  "Enabled and Show under Other are your own for each profile; sources are shared on this device.":
      "Opcje Włączone i Pokaż w Inne są osobne dla każdego profilu; źródła są wspólne na tym urządzeniu.",
  "Downloading playlist... {mb} MB": "Pobieranie playlisty... {mb} MB",
  "The server stopped sending the playlist after {mb} MB. Try again later.":
      "Serwer przestał wysyłać playlistę po {mb} MB. Spróbuj ponownie później.",
  "The server did not answer within {s} seconds.":
      "Serwer nie odpowiedział w ciągu {s} s.",
  "The server closed the connection without answering.":
      "Serwer zamknął połączenie bez odpowiedzi.",
  "This is a VesperTV backup.": "To jest kopia zapasowa VesperTV.",
  "Only add its Media Hub sources": "Dodaj tylko jej źródła Media Hub",
  "Add M3U playlists, Media Hub sources or a backup from USB or external storage":
      "Dodaj playlisty M3U, źródła Media Hub lub kopię zapasową z USB albo pamięci zewnętrznej",
  "This device has no file picker. Copy the backup onto a USB drive and open it in Import from storage.":
      "To urządzenie nie ma selektora plików. Skopiuj kopię zapasową na dysk USB i otwórz ją w Importuj z pamięci.",
  "Preparing {name} for faster starts. This happens once... {p}%":
      "Przygotowywanie {name} do szybszego uruchamiania. Dzieje się to jednorazowo... {p}%",
  "Goal disallowed after review": "Gol anulowany po analizie",
  "Score overturned after review": "Wynik zmieniony po analizie",
  "I did not hear anything.": "Niczego nie usłyszano.",
  "Listening stopped because another screen opened. Press Talk to try again, or type instead.":
      "Słuchanie przerwano, bo otworzył się inny ekran. Naciśnij Mów, aby spróbować ponownie, lub wpisz tekst.",
  "I did not understand \"{text}\". Try \"play TSN 1\", \"what's on\" or \"open the movies\". Add your own AI in Settings > Vesper AI for anything else.":
      "Nie zrozumiano „{text}”. Spróbuj „play TSN 1”, „what's on” lub „open the movies” (po angielsku). Do wszystkiego innego dodaj własne AI w Ustawienia > Vesper AI.",
  "Opened {title}": "Otwarto {title}",
  "Playing {title}": "Odtwarzanie: {title}",
  "Playing {game} on {title}": "Odtwarzanie meczu {game} na kanale {title}",
  "Playing": "Odtwarzanie",
  "Stopped": "Zatrzymano",
  "Nothing is playing.": "Nic nie jest odtwarzane.",
  "now: {title}": "teraz: {title}",
  "next: {title} at {time}": "dalej: {title} o {time}",
  "No guide for {title}.": "Brak przewodnika dla: {title}.",
  "That is not in the guide.": "Tego nie ma w przewodniku.",
  "No favourites yet.": "Brak ulubionych.",
  "Added {title} to Favourites": "Dodano {title} do Ulubionych",
  "Removed {title} from Favourites": "Usunięto {title} z Ulubionych",
  "Nothing watched yet.": "Nic jeszcze nie oglądano.",
  "No games today.": "Dziś nie ma meczów.",
  "today": "dziś",
  "tomorrow": "jutro",
  "yesterday": "wczoraj",
  "I could not find \"{title}\" in your playlists.":
      "Nie znaleziono „{title}” w Twoich playlistach.",
  "I could not find \"{title}\" in Media Hub.":
      "Nie znaleziono „{title}” w Media Hub.",
  "No channel shows a {title} game today.":
      "Żaden kanał nie pokazuje dziś meczu: {title}.",
  "I could not find the channel \"{title}\".":
      "Nie znaleziono kanału „{title}”.",
  "That section is hidden.": "Ta sekcja jest ukryta.",
  "This channel cannot be rewound.": "Tego kanału nie można przewijać wstecz.",
  "Not available on Windows yet.": "Jeszcze niedostępne w systemie Windows.",
  "No next episode.": "Brak następnego odcinka.",
  "No previous episode.": "Brak poprzedniego odcinka.",
  "No subtitles in this file.": "Ten plik nie zawiera napisów.",
  "This stream has no audio tracks to choose from.":
      "Ten strumień nie ma ścieżek dźwiękowych do wyboru.",
  "That language is not in this stream.":
      "Tego języka nie ma w tym strumieniu.",
  "This channel has no closed captions.":
      "Ten kanał nie ma napisów dla niesłyszących.",
  "No subtitles in that language.": "Brak napisów w tym języku.",
  "That did not work.": "To się nie udało.",
  "Talk from my phone": "Mów z telefonu",
  "Scan with your phone. Works on any network, and the page has its own microphone button.":
      "Zeskanuj telefonem. Działa w każdej sieci, a strona ma własny przycisk mikrofonu.",
  "Scan with your phone on the same Wi-Fi as this TV, then type or tap the microphone on your phone's keyboard.":
      "Zeskanuj telefonem w tej samej sieci Wi-Fi co telewizor, a potem pisz lub dotknij mikrofonu na klawiaturze telefonu.",
  "This TV is not on a Wi-Fi or wired network.":
      "Ten telewizor nie jest w sieci Wi-Fi ani przewodowej.",
  "Same Wi-Fi instead": "Zamiast tego ta sama sieć Wi-Fi",
  "Phone not on this Wi-Fi?": "Telefon poza tą siecią Wi-Fi?",
  "AI app": "Aplikacja AI",
  "VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.":
      "VesperTV nie ma dostępu do mikrofonu. Zezwól w Ustawienia Androida > Aplikacje > VesperTV lub pisz zamiast tego.",
  "Voice needs the internet.": "Głos wymaga internetu.",
  "The microphone is busy. Try again.":
      "Mikrofon jest zajęty. Spróbuj ponownie.",
  "Voice is not available on this device. Type, or talk from your phone.":
      "Głos jest niedostępny na tym urządzeniu. Pisz lub mów z telefonu.",
  "Press Talk and say what you want to watch.":
      "Naciśnij Mów i powiedz, co chcesz obejrzeć.",
  "Type what you want, or talk from your phone.":
      "Wpisz, czego chcesz, lub mów z telefonu.",
  "Listening...": "Słucham...",
  "Thinking...": "Myślę...",
  "Built-in commands": "Wbudowane polecenia",
  "Or type here": "Albo wpisz tutaj",
  "Talk": "Mów",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\".":
      "Spróbuj (po angielsku): „play TSN 1”, „what's on”, „pause”, „go back 30 seconds”, „open the movies”, „put on the Habs game”.",
  "Learned: {key}": "Zapamiętano: {key}",
  "Vesper uses its built-in commands only.":
      "Vesper używa tylko wbudowanych poleceń.",
  "Saved. Add the model name (and the key for OpenAI).":
      "Zapisano. Dodaj nazwę modelu (oraz klucz dla OpenAI).",
  "Saved. Add your key to use it.":
      "Zapisano. Dodaj swój klucz, aby z tego korzystać.",
  "Saved — it answered: {text}": "Zapisano — odpowiedź: {text}",
  "Your AI key": "Twój klucz AI",
  "Tell VesperTV what you want: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"put on the Habs game\". Everyday commands work without any AI. Add your own AI below for anything else (\"make me a movie night list\", \"hide every Turkish group\"), or link the AI app you already use.":
      "Powiedz VesperTV, czego chcesz: „play TSN 1”, „what's on”, „pause”, „go back 30 seconds”, „put on the Habs game” (po angielsku, francusku, hiszpańsku, włosku, niemiecku lub grecku). Codzienne polecenia działają bez żadnego AI. Dodaj własne AI poniżej do wszystkiego innego („zrób mi listę na wieczór filmowy”, „ukryj wszystkie tureckie grupy”) lub połącz aplikację AI, której już używasz.",
  "Talk to Vesper now": "Rozmawiaj z Vesper teraz",
  "Opens the Vesper panel": "Otwiera panel Vesper",
  "Voice": "Głos",
  "Remote voice button opens Vesper": "Przycisk głosowy pilota otwiera Vesper",
  "The microphone / search button of your remote, while VesperTV is open. Off: it opens the device's own assistant.":
      "Przycisk mikrofonu / wyszukiwania na pilocie, gdy VesperTV jest otwarty. Wyłączone: otwiera własnego asystenta urządzenia.",
  "Press your remote's button now...": "Naciśnij teraz przycisk na pilocie...",
  "Teach it your remote's button": "Naucz przycisku pilota",
  "For a remote whose button is not found by itself":
      "Dla pilota, którego przycisk nie jest rozpoznawany automatycznie",
  "Forget the learned button": "Zapomnij zapamiętany przycisk",
  "If nothing happens, your TV keeps that button for its own assistant (Fire TV always does). Use Talk to Vesper, the mic in Search, or your phone.":
      "Jeśli nic się nie dzieje, telewizor zachowuje ten przycisk dla własnego asystenta (Fire TV zawsze to robi). Użyj opcji Rozmawiaj z Vesper teraz, mikrofonu w Wyszukiwaniu lub telefonu.",
  "Read replies aloud": "Czytaj odpowiedzi na głos",
  "A QR code for your phone: type or speak there":
      "Kod QR dla telefonu: pisz lub mów tam",
  "Make Vesper the TV's assistant (advanced)":
      "Ustaw Vesper jako asystenta telewizora (zaawansowane)",
  "On some Android TV boxes the remote's assistant button can open Vesper even outside VesperTV. From a computer with ADB connected to the box, run:":
      "Na niektórych przystawkach Android TV przycisk asystenta na pilocie może otwierać Vesper nawet poza VesperTV. Na komputerze z ADB połączonym z przystawką uruchom:",
  "To undo it, pick your assistant again in the TV's settings (Apps > Default apps > Assistant), or run: adb shell settings delete secure assistant. Google TV and Fire TV may ignore it.":
      "Aby to cofnąć, wybierz swojego asystenta ponownie w ustawieniach telewizora (Aplikacje > Aplikacje domyślne > Asystent) lub uruchom: adb shell settings delete secure assistant. Google TV i Fire TV mogą to ignorować.",
  "Your AI": "Twoje AI",
  "Bring your own AI key: VesperTV sends what you say and what it finds in your playlists straight to that AI, never through us. You pay the AI service for what you use.":
      "Użyj własnego klucza AI: VesperTV wysyła to, co mówisz, i to, co znajdzie w playlistach, prosto do tego AI, nigdy przez nas. Za wykorzystanie płacisz usłudze AI.",
  "OpenAI-compatible": "Zgodne z OpenAI",
  "Key from console.anthropic.com. Models: {list}.":
      "Klucz z console.anthropic.com. Modele: {list}.",
  "Key from aistudio.google.com.": "Klucz z aistudio.google.com.",
  "OpenAI, or any service with the same API (OpenRouter, Groq, Mistral, a local Ollama or LM Studio): its address, model name and key.":
      "OpenAI lub dowolna usługa z tym samym API (OpenRouter, Groq, Mistral, lokalny Ollama lub LM Studio): jej adres, nazwa modelu i klucz.",
  "Model": "Model",
  "Default: {model}": "Domyślny: {model}",
  "API key": "Klucz API",
  "Address": "Adres",
  "Save and test": "Zapisz i przetestuj",
  "Key from phone": "Klucz z telefonu",
  "AI apps": "Aplikacje AI",
  "Use VesperTV from the AI app you already have (Claude, ChatGPT or any app with MCP connectors), on your phone or computer, by voice or text, with your own subscription. Plays and changes are confirmed on the TV.":
      "Używaj VesperTV z aplikacji AI, którą już masz (Claude, ChatGPT lub dowolna aplikacja z konektorami MCP), na telefonie lub komputerze, głosem lub tekstem, z własną subskrypcją. Odtwarzanie i zmiany są potwierdzane na telewizorze.",
  "Let AI apps control VesperTV": "Pozwól aplikacjom AI sterować VesperTV",
  "Requests pass through the VesperTV relay to this TV while the app is open. The relay keeps nothing.":
      "Żądania przechodzą przez przekaźnik VesperTV do tego telewizora, gdy aplikacja jest otwarta. Przekaźnik niczego nie przechowuje.",
  "Scan with your phone to copy this connector address, then add it in your AI app:":
      "Zeskanuj telefonem, aby skopiować adres tego konektora, a potem dodaj go w aplikacji AI:",
  "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (developer mode, no authentication).":
      "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (tryb dewelopera, bez uwierzytelniania).",
  "Connecting to the relay...": "Łączenie z przekaźnikiem...",
  "Connected to the relay": "Połączono z przekaźnikiem",
  "Keep this address private: anyone with it can control VesperTV while it is open.":
      "Nie udostępniaj tego adresu: każdy, kto go ma, może sterować VesperTV, gdy jest otwarty.",
  "Ask on the TV first": "Najpierw pytaj na telewizorze",
  "Playing, hiding, changing settings or clearing history from an AI app waits for OK on the TV.":
      "Odtwarzanie, ukrywanie, zmiana ustawień lub czyszczenie historii z aplikacji AI czeka na OK na telewizorze.",
  "Reset the address": "Zresetuj adres",
  "The old address stops working; add the new one":
      "Stary adres przestaje działać; dodaj nowy",
  "Recent requests": "Ostatnie żądania",
  "Talk to VesperTV with your remote's microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.":
      "Rozmawiaj z VesperTV przez mikrofon pilota, telefon lub pisząc. Dodaj własne AI, aby zrobić więcej, albo połącz aplikację AI, której już używasz.",
  "Voice, your own AI, AI apps": "Głos, własne AI, aplikacje AI",
  "An AI app wants to play {title}.": "Aplikacja AI chce odtworzyć: {title}.",
  "An AI app wants to open {title}.": "Aplikacja AI chce otworzyć: {title}.",
  "An AI app wants to hide {count} groups ({words}).":
      "Aplikacja AI chce ukryć grupy: {count} ({words}).",
  "An AI app wants to delete your group {group}.":
      "Aplikacja AI chce usunąć Twoją grupę {group}.",
  "An AI app wants to show {count} groups ({words}).":
      "Aplikacja AI chce pokazać grupy: {count} ({words}).",
  "An AI app wants {game} to play on {channel} in {tab}.":
      "Aplikacja AI chce odtworzyć mecz {game} na kanale {channel} w {tab}.",
  "An AI app wants to set the channels of {count} games in {tab}.":
      "Aplikacja AI chce ustawić kanały dla meczów: {count} w {tab}.",
  "An AI app wants to switch to the profile {name}.":
      "Aplikacja AI chce przełączyć na profil {name}.",
  "An AI app wants to create the kids profile {name}.":
      "Aplikacja AI chce utworzyć profil dziecka {name}.",
  "An AI app wants to create the profile {name}.":
      "Aplikacja AI chce utworzyć profil {name}.",
  "An AI app wants to rename the profile {name} to {new}.":
      "Aplikacja AI chce zmienić nazwę profilu {name} na {new}.",
  "Delete the profile {name}? Its favourites and history are deleted too.":
      "Usunąć profil {name}? Jego ulubione i historia również zostaną usunięte.",
  "An AI app wants to let {name} see {count} groups ({words}).":
      "Aplikacja AI chce udostępnić profilowi {name} grupy: {count} ({words}).",
  "An AI app wants to block {count} groups ({words}) for {name}.":
      "Aplikacja AI chce zablokować grupy: {count} ({words}) dla profilu {name}.",
  "An AI app wants to change the parental PIN.":
      "Aplikacja AI chce zmienić PIN rodzicielski.",
  "An AI app wants to edit your playlist: {what}.":
      "Aplikacja AI chce edytować Twoją playlistę: {what}.",
  "An AI app wants to undo its playlist change: {what}.":
      "Aplikacja AI chce cofnąć swoją zmianę w playliście: {what}.",
  "{n} channels hidden": "Ukryte kanały: {n}",
  "{n} channels shown again": "Ponownie pokazane kanały: {n}",
  "{n} channels renamed": "Zmieniono nazwy kanałów: {n}",
  "fallback channels changed": "zmieniono kanały zapasowe",
  "rules changed": "zmieniono reguły",
  "settings changed": "zmieniono ustawienia",
  "Nothing found.": "Nic nie znaleziono.",
  "No channel in your playlists carries {game}.":
      "Żaden kanał w Twoich playlistach nie nadaje: {game}.",
  "Main guide": "Główny przewodnik",
  "Extra guide {number}": "Dodatkowy przewodnik {number}",
  "Use EPG logo": "Użyj logo z EPG",
  "Use provider logo": "Użyj logo od dostawcy",
  "All guide sources": "Wszystkie źródła przewodnika",
  "No EPG logo": "Brak logo z EPG",
  "Logo selected. Save changes to apply it.":
      "Logo wybrane. Zapisz zmiany, aby je zastosować.",
  "Provider logo selected. Save changes to apply it.":
      "Logo dostawcy wybrane. Zapisz zmiany, aby je zastosować.",
  "The viewer changed. Reopen the playlist editor.":
      "Profil się zmienił. Otwórz edytor playlist ponownie.",
  "Logo URLs must be HTTP(S) links of at most 1000 characters.":
      "Adresy logo muszą być linkami HTTP(S) o długości do 1000 znaków.",
  "Guide sources": "Źródła przewodnika",
  "Guide and logo": "Przewodnik i logo",
  "Using the channel's default guide match.":
      "Używane jest domyślne dopasowanie przewodnika kanału.",
  "The TV is loading the guide. Search again when it finishes.":
      "Telewizor wczytuje przewodnik. Wyszukaj ponownie po zakończeniu.",
  "No matching guide channels. Try fewer words or Update EPG Now.":
      "Brak pasujących kanałów przewodnika. Spróbuj użyć mniej słów lub Aktualizuj EPG teraz.",
  "Decoder": "Dekoder",
  "Software": "Programowy",
  "Hardware ({api})": "Sprzętowy ({api})",
  "Stream details from a button in the player bar":
      "Szczegóły strumienia z przycisku na pasku odtwarzacza",
  "Adds a Data pool button to the player bar (or press I) that opens a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.":
      "Dodaje do paska odtwarzacza przycisk Data pool (lub naciśnij I), który otwiera kartę ze szczegółami strumienia: rozdzielczość, liczba klatek, kodeki, przepływność, warianty jakości, ścieżki dźwiękowe, bufor, HDR i dekoder.",
  "Arrows or a click swap · Esc to finish":
      "Strzałki lub kliknięcie zamieniają · Esc, aby zakończyć",
  "Recent": "Ostatnie",
  "Start over": "Od początku",
  "Stretched": "Rozciągnięty",
  "Crop": "Przytnij",
  "Fit height": "Dopasuj do wysokości",
  "Fit width": "Dopasuj do szerokości",
  "Slight zoom": "Lekkie powiększenie",
  "Cinema zoom": "Powiększenie kinowe",
  "Fit": "Dopasuj",
  "Fill": "Wypełnij",
  "Your watch list is empty.": "Twoja lista do obejrzenia jest pusta.",
  "Added {title} to your watch list": "Dodano {title} do listy do obejrzenia",
  "{title} is already on your watch list":
      "{title} jest już na liście do obejrzenia",
  "Ask me anything about what's on: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".":
      "Zapytaj o cokolwiek, co leci: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Add your own AI in Settings > Vesper AI for anything else.":
      "Spróbuj (po angielsku): \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Do wszystkiego innego dodaj własne AI w Ustawienia > Vesper AI.",
  "Vesper shortcut": "Skrót Vesper",
  "A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).":
      "Wiersz ✨ Vesper 🎙️ w menu TV, pod Szukaj (mikrofon w nagłówku telefonu).",
  "Things to ask": "Co można zapytać",
  "Without any AI (remote, typing or phone):":
      "Bez żadnego AI (pilot, pisanie lub telefon):",
  "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"":
      "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"",
  "With your AI, or from Claude / ChatGPT:":
      "Z własnym AI lub z Claude / ChatGPT:",
  "\"make me a movie night list for Friday\" (it goes on your watch list on Home) · \"hide every Turkish group\" · \"what crime shows do I have?\" · \"is the Leafs game on, and on which channel?\" · \"play the newest episode of something like Severance\" · \"pause the TV\" · \"tell the TV dinner is ready\"":
      "„zrób mi listę na piątkowy wieczór filmowy” (trafia na Twoją listę do obejrzenia na ekranie Start) · „ukryj wszystkie tureckie grupy” · „jakie mam seriale kryminalne?” · „czy leci mecz Leafs i na którym kanale?” · „odtwórz najnowszy odcinek czegoś w stylu Severance” · „zatrzymaj telewizor” · „pokaż na telewizorze, że obiad gotowy”",
  "Added to watch list": "Dodano do listy do obejrzenia",
  "Removed from watch list": "Usunięto z listy do obejrzenia",
  "This title's Media Hub source is not available.":
      "Źródło Media Hub tego tytułu jest niedostępne.",
  "Nothing on your watch list yet. Open a movie or show and choose Watch list.":
      "Twoja lista do obejrzenia jest pusta. Otwórz film lub serial i wybierz Lista do obejrzenia.",
  "Hold OK on a title to take it off the list.":
      "Przytrzymaj OK na tytule, aby zdjąć go z listy.",
  "Continue Watching · Media Hub": "Kontynuuj oglądanie · Media Hub",
  "Mark as done": "Oznacz jako obejrzane",
  "Mark as not done": "Oznacz jako nieobejrzane",
  "Hold OK on a title to mark it done or take it off the list.":
      "Przytrzymaj OK na tytule, aby oznaczyć go jako obejrzany lub zdjąć z listy.",
  "Watch list": "Lista do obejrzenia",
  "Remove from watch list": "Usuń z listy do obejrzenia",
  "turn on": "włącz",
  "turn off": "wyłącz",
  "Hide scores": "Ukryj wyniki",
  "Clear Media Hub history": "Wyczyść historię Media Hub",
  "An AI app wants to change settings: {what}.":
      "Aplikacja AI chce zmienić ustawienia: {what}.",
  "An AI app wants to: {what}.": "Aplikacja AI chce: {what}.",
  "An AI app wants to clear your watch list.":
      "Aplikacja AI chce wyczyścić Twoją listę do obejrzenia.",
  "Game card size": "Rozmiar kart meczów",
  "Smaller cards for sitting closer to the TV":
      "Mniejsze karty dla siedzenia bliżej telewizora",
  "Medium": "Średnie",
  "The original size, for watching from across the room":
      "Oryginalny rozmiar, do oglądania z drugiego końca pokoju",
  "Smaller cards, more games on screen":
      "Mniejsze karty, więcej meczów na ekranie",
  "The most games on screen, for sitting close to the TV":
      "Najwięcej meczów na ekranie, do siedzenia blisko telewizora",
  "Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.":
      "Zmienia karty meczów w wierszach {tab}, w Zobacz wszystkie i Teraz na żywo. Duże to rozmiar oryginalny. Zapisywane dla tego profilu.",
  "This TV is on a VPN, so this code goes through the internet.":
      "Ten telewizor korzysta z VPN, więc ten kod działa przez internet.",
  "Page does not open? A VPN on this TV can block it: use \"Phone not on this Wi-Fi?\" below.":
      "Strona się nie otwiera? VPN na tym telewizorze może ją blokować: użyj poniżej opcji „Telefon poza tą siecią Wi-Fi?”.",
  "Games layout": "Układ meczów",
  "Game cards, or a TV guide-style list":
      "Karty meczów lub lista w stylu przewodnika TV",
  "Cards": "Karty",
  "Game cards in rows": "Karty meczów w wierszach",
  "A TV guide-style list, one game per row":
      "Lista w stylu przewodnika TV, jeden mecz w wierszu",
  "Guide lists the day's games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.":
      "Przewodnik wyświetla mecze dnia pod pojedynkiem, po jednym w wierszu, z ligą, wynikiem lub godziną rozpoczęcia i kanałem. Przechodzenie po ligach po lewej pokazuje ich mecze. OK ogląda, ponowne OK to pełny ekran, przytrzymanie OK otwiera menu meczu. Domyślnie pozostają Karty. Zapisywane dla tego profilu.",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: game menu":
      "OK: oglądaj  ·  OK ponownie: pełny ekran  ·  Przytrzymaj OK: menu meczu",
  "Sort favourites": "Sortuj ulubione",
  "Revert to original order": "Przywróć oryginalną kolejność",
  "the app's own storage": "własna pamięć aplikacji",
  "Export a backup": "Eksportuj kopię zapasową",
  "Save a backup file anywhere on this Mac":
      "Zapisz plik kopii zapasowej w dowolnym miejscu na tym Macu",
  "Backup exported.": "Kopia zapasowa wyeksportowana.",
  "TV home screen": "Ekran główny TV",
  "Show on the TV home screen": "Pokaż na ekranie głównym TV",
  "Continue watching and your Watch list in the launcher's Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy.":
      "Kontynuuj oglądanie i Twoja Lista do obejrzenia w wierszu „Watch Next” launchera oraz wiersz ulubionych kanałów. Dla launcherów Android TV, takich jak Projectivy.",
  "Continue watching and favourites on the TV launcher":
      "Kontynuuj oglądanie i ulubione w launcherze TV",
  "Like watching": "Jak przy oglądaniu",
  "No limit": "Bez limitu",
  "{n} Mbit/s": "{n} Mbit/s",
  "Tonight at {time}": "Dziś w nocy o {time}",
  "Today at {time}": "Dziś o {time}",
  "Tomorrow at {time}": "Jutro o {time}",
  "Download set for {when}. It shows in Recordings.":
      "Pobieranie zaplanowane: {when}. Widać je w Nagraniach.",
  "Downloading. It shows in Recordings.":
      "Trwa pobieranie. Widać je w Nagraniach.",
  "About {size}": "Około {size}",
  "about {time} at your speed limit ({speed})":
      "około {time} przy limicie prędkości ({speed})",
  "Network folder": "Folder sieciowy",
  "{free} free": "Wolne: {free}",
  "Download \"{title}\"": "Pobierz „{title}”",
  "Download {n} episodes": "Pobierz odcinki: {n}",
  "A download uses one connection to your provider. On an account with only one, it waits while you watch. It can slow your stream on Wi-Fi, and some providers don't allow downloads.":
      "Pobieranie zajmuje jedno połączenie z dostawcą. Na koncie z tylko jednym czeka, gdy oglądasz. Może spowolnić strumień w Wi-Fi, a niektórzy dostawcy nie zezwalają na pobieranie.",
  "It can slow what you watch on Wi-Fi while it runs.":
      "Podczas pobierania może to spowolnić oglądanie w Wi-Fi.",
  "Best: download overnight.": "Najlepiej: pobieraj w nocy.",
  "Saves to {where}": "Zapisuje w: {where}",
  "◀ ▶ change the time": "◀ ▶ zmień godzinę",
  "Tap the arrows to change the time": "Dotknij strzałek, aby zmienić godzinę",
  "Download now": "Pobierz teraz",
  "Waits while you watch, if your account has one connection":
      "Czeka, gdy oglądasz, jeśli konto ma jedno połączenie",
  "Download": "Pobierz",
  "Download at {time}": "Pobierz o {time}",
  "Waiting to download": "Oczekiwanie na pobieranie",
  "Downloading {pct}%": "Pobieranie {pct}%",
  "Downloading {size}": "Pobieranie {size}",
  "Downloaded": "Pobrane",
  "Download stopped": "Pobieranie zatrzymane",
  "Play what's downloaded": "Odtwórz pobrane",
  "{done} of {total}": "{done} z {total}",
  "Resume download": "Wznów pobieranie",
  "Instead of {time}": "Zamiast o {time}",
  "Cancel download": "Anuluj pobieranie",
  "Stop download": "Zatrzymaj pobieranie",
  "Keeps what has been downloaded": "Zachowuje to, co pobrano",
  "Delete download": "Usuń pobrane",
  "Not enough storage space": "Za mało miejsca w pamięci",
  "Bigger than the space left for recordings":
      "Większe niż miejsce pozostałe na nagrania",
  "The source sent a short clip, not the file. Try again later or pick another stream.":
      "Źródło wysłało krótki klip, a nie plik. Spróbuj ponownie później lub wybierz inny strumień.",
  "This stream is a playlist (HLS), not a file. It can't be downloaded.":
      "Ten strumień to playlista (HLS), a nie plik. Nie można go pobrać.",
  "Connecting…": "Łączenie…",
  "Connected. {free} free.": "Połączono. Wolne: {free}.",
  "Connected.": "Połączono.",
  "Couldn't use this folder: {reason}": "Nie można użyć tego folderu: {reason}",
  "Saved. Recordings and downloads go to the network folder.":
      "Zapisano. Nagrania i pobrane pliki trafiają do folderu sieciowego.",
  "Record and download to a shared folder on a computer or NAS on your network, instead of this device. On Windows: right-click a folder > Properties > Sharing.":
      "Nagrywaj i pobieraj do folderu udostępnionego na komputerze lub NAS w Twojej sieci zamiast na to urządzenie. W Windows: kliknij folder prawym przyciskiem > Właściwości > Udostępnianie.",
  "The user name and password stay on this device. Wi-Fi carries the video twice (in, then to the folder), so a wired connection or overnight downloads work best.":
      "Nazwa użytkownika i hasło zostają na tym urządzeniu. Wi-Fi przesyła wideo dwukrotnie (do urządzenia, a potem do folderu), więc najlepiej działa połączenie przewodowe lub pobieranie w nocy.",
  "Shared folder": "Folder udostępniony",
  "Folder inside it (made if missing)":
      "Folder w nim (tworzony, jeśli brakuje)",
  "User name (empty for a guest share)":
      "Nazwa użytkownika (puste dla udziału gościa)",
  "Test": "Testuj",
  "Save and use it": "Zapisz i używaj",
  "Network folders don't work on this device":
      "Foldery sieciowe nie działają na tym urządzeniu",
  "Wrong user name or password, or no access to this folder":
      "Nieprawidłowa nazwa użytkownika lub hasło albo brak dostępu do tego folderu",
  "No shared folder with that name": "Brak folderu udostępnionego o tej nazwie",
  "The computer didn't answer": "Komputer nie odpowiedział",
  "Address not found": "Nie znaleziono adresu",
  "Can't reach the computer (is it on, and sharing turned on?)":
      "Nie można połączyć się z komputerem (czy jest włączony i czy udostępnianie jest włączone?)",
  "Address and shared folder are needed":
      "Potrzebny jest adres i folder udostępniony",
  "About the video's own bitrate: to the provider it looks like someone watching. The safest choice.":
      "Około własnej przepływności wideo: dla dostawcy wygląda to jak oglądanie. Najbezpieczniejszy wybór.",
  "As fast as the source sends. Some providers don't allow this.":
      "Tak szybko, jak wysyła źródło. Niektórzy dostawcy tego nie zezwalają.",
  "At most this speed.": "Najwyżej z tą prędkością.",
  "Downloads": "Pobrane",
  "Speed limit: {speed}": "Limit prędkości: {speed}",
  "Always slower while you watch something.":
      "Zawsze wolniej, gdy coś oglądasz.",
  "Suggested start: {time}": "Sugerowany start: {time}",
  "What Download offers first: overnight, while nobody watches":
      "Co Pobierz proponuje na początku: noc, gdy nikt nie ogląda",
  "Save recordings and downloads to": "Zapisuj nagrania i pobrane pliki w",
  "Set up a network folder": "Skonfiguruj folder sieciowy",
  "Network folder settings": "Ustawienia folderu sieciowego",
  "A shared folder on a computer or NAS (SMB)":
      "Folder udostępniony na komputerze lub NAS (SMB)",
  "Downloads: the Download button on a movie or show page.":
      "Pobrane: przycisk Pobierz na stronie filmu lub serialu.",
  "Downloading": "Pobieranie",
  "Waiting": "Oczekiwanie",
  "Waits for a free connection": "Czeka na wolne połączenie",
  "Waiting its turn": "Czeka na swoją kolej",
  "Downloaded · {size}": "Pobrane · {size}",
  "Interrupted · {pct}": "Przerwane · {pct}",
  "Stopped · {pct}": "Zatrzymane · {pct}",
  "This episode: {code}": "Ten odcinek: {code}",
  "{season}: all {n} episodes": "{season}: wszystkie odcinki ({n})",
  "{season}: the {n} not downloaded yet":
      "{season}: jeszcze niepobrane odcinki ({n})",
  "{n} without a downloadable stream, left out.":
      "Pominięto odcinki bez strumienia do pobrania: {n}.",
  "Typing a folder address and password with a remote is painful. Scan this code with your phone camera and fill them in there — they appear here for you to check and save.":
      "Wpisywanie adresu folderu i hasła pilotem jest uciążliwe. Zeskanuj ten kod aparatem telefonu i uzupełnij je tam — pojawią się tutaj do sprawdzenia i zapisania.",
  "Check the details here, then press Save and use it.":
      "Sprawdź dane tutaj, a potem naciśnij Zapisz i używaj.",
  "Home wallpaper": "Tapeta ekranu Start",
  "Shows behind Home when the card you are on has no picture of its own, instead of the live channels' colours.":
      "Pokazuje się za ekranem Start, gdy karta, na której jesteś, nie ma własnego obrazu, zamiast kolorów kanałów na żywo.",
  "Could not read the picture. Choose a JPEG or PNG under 15 MB.":
      "Nie udało się odczytać obrazu. Wybierz plik JPEG lub PNG poniżej 15 MB.",
  "On: your picture shows behind Home.":
      "Włączone: Twój obraz pokazuje się za ekranem Start.",
  "A picture of your own behind Home.": "Własny obraz za ekranem Start.",
  "Hide Downloads": "Ukryj Pobrane",
  "Removes the Downloads tab.": "Usuwa kartę Pobrane.",
  "Speed, space and where downloads are saved":
      "Prędkość, miejsce i lokalizacja zapisu pobranych plików",
  "Space for downloads: {gb} GB": "Miejsce na pobrane: {gb} GB",
  "{used} used. Downloads stop when this is full or the drive has less than 1 GB left.":
      "Użyto {used}. Pobieranie zatrzymuje się, gdy limit zostanie wypełniony lub na dysku zostanie mniej niż 1 GB.",
  "Save downloads to": "Zapisuj pobrane pliki w",
  "This computer": "Ten komputer",
  "Download set for {when}. It shows in Downloads.":
      "Pobieranie zaplanowane: {when}. Widać je w Pobranych.",
  "Downloading. It shows in Downloads.":
      "Trwa pobieranie. Widać je w Pobranych.",
  "VesperTV has to be open then (minimized is fine).":
      "VesperTV musi być wtedy otwarty (zminimalizowany wystarczy).",
  "Record this show": "Nagraj ten program",
  "Record series…": "Nagraj serial…",
  "Record series": "Nagraj serial",
  "Every showing of {title} on this channel":
      "Każda emisja: {title} na tym kanale",
  "Every showing of {title} on {channel}":
      "Każda emisja: {title} na kanale {channel}",
  "Stop series recording": "Zatrzymaj nagrywanie serialu",
  "Series recording stopped. Recordings made stay.":
      "Nagrywanie serialu zatrzymane. Wykonane nagrania zostają.",
  "Recordings made stay.": "Wykonane nagrania zostają.",
  "Cancels {count} scheduled. Recordings made stay.":
      "Anuluje zaplanowane: {count}. Wykonane nagrania zostają.",
  "Every airing": "Każda emisja",
  "Skip repeats": "Pomijaj powtórki",
  "Not an episode it already has (same guide description)":
      "Nie odcinek, który już ma (ten sam opis w przewodniku)",
  "Series recording on. Airings are added as the guide lists them.":
      "Nagrywanie serialu włączone. Emisje są dodawane w miarę pojawiania się w przewodniku.",
  "Series recording on: {count} scheduled":
      "Nagrywanie serialu włączone: zaplanowane {count}",
  "{count} skipped (no free connection)":
      "Pominięte: {count} (brak wolnego połączenia)",
  "Series recordings": "Nagrywania seriali",
  "Waiting for the guide": "Oczekiwanie na przewodnik",
  "{count} scheduled": "Zaplanowane: {count}",
  "Next: {when}": "Następne: {when}",
  "No repeats": "Bez powtórek",
  "Compact UI": "Kompaktowy interfejs",
  "Smaller tabs, groups and channel rows so more fit on screen. Just for this profile.":
      "Mniejsze karty, grupy i wiersze kanałów, aby więcej mieściło się na ekranie. Tylko dla tego profilu.",
  "Playlists & sources": "Playlisty i źródła",
  "Where your channels, movies and shows come from.":
      "Skąd pochodzą Twoje kanały, filmy i seriale.",
  "TV guide (EPG)": "Przewodnik TV (EPG)",
  "Appearance": "Wygląd",
  "Colours, language, Home, tabs and how lists look.":
      "Kolory, język, ekran Start, karty i wygląd list.",
  "Look": "Styl",
  "The colour of the focus outline, the selected tab and badges. Each profile has its own.":
      "Kolor obramowania zaznaczenia, wybranej karty i plakietek. Każdy profil ma własny.",
  "Language and clock": "Język i zegar",
  "A picture of your own behind Home and Settings, just for this profile.":
      "Własny obraz za ekranem Start i Ustawieniami, tylko dla tego profilu.",
  "Profiles row on Home": "Wiersz profili na ekranie Start",
  "The profile cards at the top of Home.": "Karty profili u góry ekranu Start.",
  "Catch-up group": "Grupa Catch-up",
  "The TV tab's Catch-up row (every channel you can replay).":
      "Wiersz Catch-up na karcie TV (każdy kanał, który można odtworzyć wstecz).",
  "Movies & TV Shows": "Filmy i Seriale",
  "Audio & subtitles": "Dźwięk i napisy",
  "On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "Przy odcinkach seriali karta Następne odlicza czas, a następny odcinek zaczyna się sam. Nigdy: bez odliczania; odcinek gra do końca.",
  "Profiles & startup": "Profile i uruchamianie",
  "Who is watching, and what happens when the app opens.":
      "Kto ogląda i co dzieje się po otwarciu aplikacji.",
  "Resume last channel": "Wznów ostatni kanał",
  "What plays after the splash.": "Co odtwarza się po ekranie powitalnym.",
  "What plays after the splash. Off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Co odtwarza się po ekranie powitalnym. Wyłączone: nic nie odtwarza się przy uruchomieniu (zamiast tego przypomnienie „Przytrzymaj >, aby wznowić”).",
  "With the guide open": "Z otwartym przewodnikiem",
  "Recordings & downloads": "Nagrania i pobrane",
  "Backup & devices": "Kopia zapasowa i urządzenia",
  "Help": "Pomoc",
  "Tips, support and how to reach us.":
      "Wskazówki, wsparcie i jak się z nami skontaktować.",
  "Advanced": "Zaawansowane",
  "Fixes for some devices and extra tools. Most people never need these.":
      "Poprawki dla niektórych urządzeń i dodatkowe narzędzia. Większość osób ich nie potrzebuje.",
  "Device fixes": "Poprawki dla urządzeń",
  "Hide the picture behind other pages": "Ukryj obraz za innymi stronami",
  "Info and tips": "Informacje i wskazówki",
  "Keys and services": "Klucze i usługi",
  "Start here": "Zacznij tutaj",
  "An M3U link or an Xtream Codes login": "Link M3U lub logowanie Xtream Codes",
  "Start early": "Start wcześniej",
  "Keep recording": "Nagrywaj dalej",
  "Speed limit": "Limit prędkości",
  "Suggested start": "Sugerowany start",
  "Storage": "Pamięć",
  "Space for recordings": "Miejsce na nagrania",
  "Space for downloads": "Miejsce na pobrane",
  "{min} min": "{min} min",
  "Search settings": "Szukaj w ustawieniach",
  "Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.":
      "Wpisz słowo, np. napisy, zegar lub Atmos. OK na wyniku zmienia ustawienie od razu.",
  "No setting matches \"{query}\".":
      "Żadne ustawienie nie pasuje do „{query}”.",
  "{count} more settings match: keep typing.":
      "Pasuje jeszcze {count} ustawień: pisz dalej.",
  "Streams": "Strumienie",
  "Media servers": "Serwery multimediów",
  "Manage from phone": "Zarządzaj z telefonu",
  "{n} sources · {on} on": "Źródła: {n} · włączone: {on}",
  "No sources here yet. Add one with Add a source.":
      "Brak tu źródeł. Dodaj jedno przez Dodaj źródło.",
  "Add, remove, turn on or off and copy links from your phone.":
      "Dodawaj, usuwaj, włączaj lub wyłączaj i kopiuj linki z telefonu.",
  "Show the code": "Pokaż kod",
  "Scan it with your phone's camera": "Zeskanuj go aparatem telefonu",
  "Your phone gets this TV's list of sources: add, remove, turn on or off, copy a link. From any network.":
      "Telefon otrzymuje listę źródeł tego telewizora: dodawaj, usuwaj, włączaj lub wyłączaj, kopiuj link. Z dowolnej sieci.",
  "Not available right now. Try again in a moment.":
      "Chwilowo niedostępne. Spróbuj ponownie za moment.",
  "Scan with your phone's camera.": "Zeskanuj aparatem telefonu.",
  "Works from any network while VesperTV is open, for an hour after its last use. On and Under Other are for the profile in use here.":
      "Działa z dowolnej sieci, gdy VesperTV jest otwarty, przez godzinę po ostatnim użyciu. Opcje Włączone i W Inne dotyczą profilu używanego tutaj.",
  "Order, rename, pin or hide its rows":
      "Zmieniaj kolejność, nazwy, przypinaj lub ukrywaj jego wiersze",
  "The rows of the Media Hub tab. Hiding a row keeps its source.":
      "Wiersze karty Media Hub. Ukrycie wiersza zachowuje jego źródło.",
  "Refresh Media Hub": "Odśwież Media Hub",
  "Reads every add-on again: new catalogs, logos, versions":
      "Ponownie odczytuje każdy dodatek: nowe katalogi, logo, wersje",
  "Media Hub refreshed.": "Media Hub odświeżony.",
  "Catalogs": "Katalogi",
  'Discover': 'Odkrywaj',
  "More catalogs": "Więcej katalogów",
  "Lists": "Listy",
  "Built in": "Wbudowane",
  "Under Other": "W Inne",
  "On. OK turns it off, Right for its options.":
      "Włączone. OK wyłącza, Prawo otwiera opcje.",
  "Off. OK turns it on, Right for its options.":
      "Wyłączone. OK włącza, Prawo otwiera opcje.",
  "On for this profile. OK turns it off, Right for its options.":
      "Włączone dla tego profilu. OK wyłącza, Prawo otwiera opcje.",
  "Off for this profile. OK turns it on, Right for its options.":
      "Wyłączone dla tego profilu. OK włącza, Prawo otwiera opcje.",
  "Options for {name}: Show under Other, TV add-on, its link and Remove.":
      "Opcje dla {name}: Pokaż w Inne, Dodatek TV, jego link i Usuń.",
  "This removes it from this device.": "To usuwa je z tego urządzenia.",
  "On this device": "Na tym urządzeniu",
  "Just for this profile": "Tylko dla tego profilu",
  "Its channels in Media Hub > Live TV": "Jego kanały w Media Hub > Live TV",
  "See and copy its link": "Zobacz i skopiuj jego link",
  "From this device": "Z tego urządzenia",
  "For every profile on this device": "Dla każdego profilu na tym urządzeniu",
  "Scan, paste the link on your phone": "Zeskanuj, wklej link na telefonie",
  "Your whole list on your phone": "Cała lista na telefonie",
  "Sign in once, pick your add-ons": "Zaloguj się raz, wybierz dodatki",
  "Your own media server": "Własny serwer multimediów",
  "Your lists in the Media Hub": "Twoje listy w Media Hub",
  "OpenSubtitles, or any subtitle add-on":
      "OpenSubtitles lub dowolny dodatek z napisami",
  "An add-on link ends with manifest.json.":
      "Link do dodatku kończy się na manifest.json.",
  "Checks the link, then adds it": "Sprawdza link, a potem go dodaje",
  "Other ways": "Inne sposoby",
  "Show this row": "Pokaż ten wiersz",
  "Hidden": "Ukryte",
  "OK shows them": "OK je pokazuje",
  "Tap to show them": "Dotknij, aby je pokazać",
  "Collections": "Kolekcje",
  "Rows of tiles on the Media Hub tab, like Nuvio: each tile opens a page of catalogs from your add-ons.":
      "Wiersze kafelków na karcie Media Hub, jak w Nuvio: każdy kafelek otwiera stronę z katalogami z Twoich dodatków.",
  "Add from a link": "Dodaj z linku",
  "A Nuvio collections file (.json)": "Plik kolekcji Nuvio (.json)",
  "Tiles need their catalogs in your add-ons (AIOMetadata with the same catalogs). Missing ones are left out.":
      "Kafelki wymagają swoich katalogów w Twoich dodatkach (AIOMetadata z tymi samymi katalogami). Brakujące są pomijane.",
  "Send the file link from your phone": "Wyślij link do pliku z telefonu",
  "Community pack: Nuvio Perfect Collections":
      "Pakiet społeczności: Nuvio Perfect Collections",
  "Streaming, genres, studios, decades… made for the AIOMetadata catalogs of the same setup":
      "Streaming, gatunki, studia, dekady… stworzone dla katalogów AIOMetadata z tej samej konfiguracji",
  "Hide their catalogs from the rows": "Ukryj ich katalogi w wierszach",
  "A catalog in a collection shows only on its tile's page":
      "Katalog w kolekcji pokazuje się tylko na stronie swojego kafelka",
  "{found} of {n} tiles found in your add-ons":
      "Znaleziono w Twoich dodatkach kafelki: {found} z {n}",
  "None of its catalogs are in your add-ons: add the AIOMetadata setup it was made for.":
      "Żaden z jego katalogów nie jest w Twoich dodatkach: dodaj konfigurację AIOMetadata, dla której powstał.",
  "OK for its options: on or off, Home, order, update, remove.":
      "OK otwiera opcje: włącz lub wyłącz, Start, kolejność, aktualizuj, usuń.",
  "Turn on": "Włącz",
  "Update from its link": "Aktualizuj z jego linku",
  "{n} collections added. They show on the Media Hub tab.":
      "Dodano kolekcje: {n}. Pojawią się na karcie Media Hub.",
  "No collections in that file.": "W tym pliku nie ma kolekcji.",
  "Collections file link": "Link do pliku kolekcji",
  "Rows of tiles, like Nuvio": "Wiersze kafelków, jak w Nuvio",
  "This tile's catalogs aren't in your add-ons. Add the add-on its collection was made for (AIOMetadata) with the same catalogs.":
      "Katalogi tego kafelka nie są w Twoich dodatkach. Dodaj dodatek, dla którego powstała jego kolekcja (AIOMetadata), z tymi samymi katalogami.",
  "{n} catalogs": "Katalogi: {n}",
  "Show on Home": "Pokaż na ekranie Start",
  "Remove from Home": "Usuń z ekranu Start",
  "On Home": "Na ekranie Start",
  "Turn off this collection": "Wyłącz tę kolekcję",
  "{name} is off. Settings > Media Hub sources > Collections turns it back on.":
      "{name} jest wyłączona. Ustawienia > Źródła Media Hub > Kolekcje włączają ją z powrotem.",
  "Streaming is on. Turn on the other collections here when you want them.":
      "Streaming jest włączony. Pozostałe kolekcje włączysz tutaj, gdy będą potrzebne.",
  "Interface size": "Rozmiar interfejsu",
  "Compact": "Kompaktowy",
  "Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.":
      "Kompaktowy mieści więcej na ekranie. Duży ma większy tekst i wiersze, łatwiejsze do czytania. Tylko dla tego profilu.",
  "Play / Pause": "Odtwórz / Pauza",
  "Stop playback": "Zatrzymaj odtwarzanie",
  "Full screen on the playing channel": "Pełny ekran na odtwarzanym kanale",
  "Previous channel": "Poprzedni kanał",
  "Channel up": "Kanał w górę",
  "Channel down": "Kanał w dół",
  "Channel info": "Informacje o kanale",
  "Live guide": "Przewodnik na żywo",
  "Next audio track": "Następna ścieżka dźwiękowa",
  "Subtitles on / off": "Napisy włącz / wyłącz",
  "Picture mode": "Tryb obrazu",
  "Record this channel": "Nagraj ten kanał",
  "Player options": "Opcje odtwarzacza",
  "Side drawer": "Panel boczny",
  "Last channel": "Ostatni kanał",
  "Player bar": "Pasek odtwarzacza",
  "Back to the guide": "Powrót do przewodnika",
  "Nothing": "Nic",
  "Fast forward": "Przewiń do przodu",
  "Rewind": "Przewiń do tyłu",
  "Last": "Ostatni",
  "Info": "Info",
  "Bookmark": "Zakładka",
  "Assistant": "Asystent",
  "Green": "Zielony",
  "Yellow": "Żółty",
  "Input": "Wejście",
  "Not available here": "Niedostępne tutaj",
  "This stream has one audio track.":
      "Ten strumień ma jedną ścieżkę dźwiękową.",
  "Audio: {name}": "Dźwięk: {name}",
  "Subtitles off": "Napisy wyłączone",
  "Subtitles on": "Napisy włączone",
  "No subtitles in this stream": "Ten strumień nie ma napisów",
  "Subtitles: {name}": "Napisy: {name}",
  "No live channel is playing.": "Żaden kanał na żywo nie jest odtwarzany.",
  "Button {key}": "Przycisk {key}",
  "Nothing arrived. If you pressed a button, your device keeps it for itself.":
      "Nic nie dotarło. Jeśli naciśnięto przycisk, urządzenie zachowuje go dla siebie.",
  "Buttons your box keeps": "Przyciski zatrzymywane przez dekoder",
  "If Android says it is a restricted setting":
      "Jeśli Android mówi, że to ustawienie z ograniczeniami",
  "Open {app}'s App info, allow restricted settings, then turn it on again.":
      "Otwórz informacje o aplikacji {app}, zezwól na ustawienia z ograniczeniami, a potem włącz to ponownie.",
  "Nothing arrived. Your device keeps that button for itself: turn on Buttons your box keeps below, then try again.":
      "Nic nie dotarło. Urządzenie zatrzymuje ten przycisk dla siebie: włącz poniżej Przyciski zatrzymywane przez dekoder i spróbuj ponownie.",
  "{button}: short press": "{button}: krótkie naciśnięcie",
  "{button} set. Hold it too? Open the button below.":
      "Ustawiono {button}. Ustawić też przytrzymanie? Otwórz przycisk poniżej.",
  "{button}: hold": "{button}: przytrzymanie",
  "Short press: {action}": "Krótkie naciśnięcie: {action}",
  "Hold: {action}": "Przytrzymanie: {action}",
  "Forget this button": "Zapomnij ten przycisk",
  "Remote buttons": "Przyciski pilota",
  "Give your remote's spare buttons a job in {app}: a short press and a hold each. They work while {app} is open, for this profile on this device.":
      "Nadaj zapasowym przyciskom pilota zadania w {app}: krótkie naciśnięcie i przytrzymanie osobno. Działają, gdy {app} jest otwarty, dla tego profilu na tym urządzeniu.",
  "Press the button on your remote now...":
      "Naciśnij teraz przycisk na pilocie...",
  "Add a button": "Dodaj przycisk",
  "OK cancels": "OK anuluje",
  "Then choose what it does": "Potem wybierz, co robi",
  "Press: {action}": "Naciśnięcie: {action}",
  "OK, Back and the arrows keep their jobs. A button set here only does what you set: a hold you leave on Nothing does nothing.":
      "OK, Wstecz i strzałki zachowują swoje zadania. Przycisk ustawiony tutaj robi tylko to, co ustawiono: przytrzymanie pozostawione na Nic nie robi nic.",
  "Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.":
      "Przenieś całą konfigurację na inne urządzenie, zachowaj jej kopię zapasową, zaktualizuj VesperTV i skonfiguruj pilota.",
  "Remote": "Pilot",
  "Give spare buttons a job": "Nadaj zapasowym przyciskom zadania",
  "Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.":
      "Naciśnij przycisk na pilocie, a potem wybierz, co robi krótkie naciśnięcie i przytrzymanie: otwórz Ulubione lub przewodnik, zmień ścieżkę dźwiękową, nagrywaj... Dla tego profilu na tym urządzeniu.",
  "Left in the player": "Lewo w odtwarzaczu",
  "Right in the player": "Prawo w odtwarzaczu",
  "Up in the player": "Góra w odtwarzaczu",
  "Down in the player": "Dół w odtwarzaczu",
  "Hold Left in the player": "Lewo w odtwarzaczu (przytrzymane)",
  "Hold Right in the player": "Prawo w odtwarzaczu (przytrzymane)",
  "Hold Up in the player": "Góra w odtwarzaczu (przytrzymane)",
  "Hold Down in the player": "Dół w odtwarzaczu (przytrzymane)",
  "Held about half a second. With one set, the normal press waits until you let go.":
      "Przytrzymane około pół sekundy. Gdy wybrano akcję, zwykłe naciśnięcie czeka, aż puścisz.",
  "In the full-screen player on a live channel, with nothing on screen.":
      "W odtwarzaczu pełnoekranowym na kanale na żywo, gdy nic nie jest wyświetlane na ekranie.",
  "Reset remote buttons": "Zresetuj przyciski pilota",
  "Forget every button and put the arrows back":
      "Zapomnij wszystkie przyciski i przywróć strzałki",
  "Forget every button you set and put the player's arrows back as they were?":
      "Zapomnieć wszystkie ustawione przyciski i przywrócić strzałki odtwarzacza do pierwotnego stanu?",
  "{n} playlists#few": "{n} playlisty",
  "{n} profiles#few": "{n} profile",
  "{n} favorites#few": "{n} ulubione",
  // Vesper AI: TV guide (EPG) matching confirms.
  "An AI app wants to add a TV guide to {playlist}.":
      "Aplikacja AI chce dodać przewodnik TV do {playlist}.",
  "An AI app wants to remove a TV guide from {playlist}.":
      "Aplikacja AI chce usunąć przewodnik TV z {playlist}.",
  "An AI app wants to link {count} channels to the TV guide.":
      "Aplikacja AI chce połączyć kanały z przewodnikiem TV ({count}).",
  "An AI app wants to unlink {count} channels from the TV guide.":
      "Aplikacja AI chce odłączyć kanały od przewodnika TV ({count}).",
  "An AI app wants to undo its TV guide change.":
      "Aplikacja AI chce cofnąć swoją zmianę w przewodniku TV.",
  // iPhone build (claude/appstore-build): App Store error text,
  // picture-in-picture, microphone permission.
  "Check your source (plan limits, active downloads), or pick another stream.":
      "Sprawdź źródło (limity planu, aktywne pobierania) albo wybierz inny strumień.",
  "Picture-in-picture": "Obraz w obrazie",
  "Picture-in-picture isn't available for this stream. It works with live channels from Xtream playlists and MP4 files.":
      "Obraz w obrazie nie jest dostępny dla tego strumienia. Działa z kanałami na żywo z playlist Xtream i plikami MP4.",
  "Picture-in-picture couldn't open this stream.":
      "Obraz w obrazie nie mógł otworzyć tego strumienia.",
  "Opening picture-in-picture…": "Otwieranie obrazu w obrazie…",
  "Playing in picture-in-picture": "Odtwarzanie w obrazie w obrazie",
  "Watch here": "Oglądaj tutaj",
  "VesperTV may not use the microphone. Allow Microphone and Speech Recognition in Settings > VesperTV, or type instead.":
      "VesperTV nie ma dostępu do mikrofonu. Zezwól na Mikrofon i Rozpoznawanie mowy w Ustawienia > VesperTV lub pisz zamiast tego.",
  "Goals alert delay": "Opóźnienie alertu o golu",
  "Wait before showing a goal, so the popup doesn't come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.":
      "Poczekaj przed pokazaniem gola, aby powiadomienie nie pojawiło się, zanim go zobaczysz. Strumienie HLS często mają 20-30 sekund opóźnienia. Zapisane dla tego profilu.",
  "{n} seconds": "{n} sekund",
  // Hold menu on movie / show posters (2026-11-13).
  "Mark every episode watched": "Oznacz wszystkie odcinki jako obejrzane",
  "Mark every episode unwatched": "Oznacz wszystkie odcinki jako nieobejrzane",
  "Mark as watched": "Oznacz jako obejrzane",
  "Mark as unwatched": "Oznacz jako nieobejrzane",
  "Couldn't load the episodes": "Nie udało się wczytać odcinków",
  "{count} episodes marked as watched":
      "Odcinki oznaczone jako obejrzane: {count}",
  "{count} episodes marked as unwatched":
      "Odcinki oznaczone jako nieobejrzane: {count}",
  // Multiview: a recording beside live channels
  "Add a recording": "Dodaj nagranie",
  "Play a recording here": "Odtwórz tu nagranie",
  "Back 30 s": "30 s do tyłu",
  "Forward 30 s": "30 s do przodu",
  // Vesper AI on the iPhone / computer player
  "Closed captions are not available in this player.":
      "Napisy dla niesłyszących nie są dostępne w tym odtwarzaczu.",
  // App Store build (media servers and Trakt / Simkl only)
  "Reads your sources again": "Ponownie odczytuje Twoje źródła",
  "A media server or Trakt / Simkl": "Serwer multimediów lub Trakt / Simkl",
  "Your own media server, or your Trakt / Simkl lists.":
      "Twój własny serwer multimediów lub Twoje listy Trakt / Simkl.",
  "Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.":
      "Połącz swój serwer Jellyfin, Emby lub Plex albo listy Trakt / Simkl w Ustawienia > Źródła Media Hub.",
  "Your media server and Trakt / Simkl lists":
      "Twój serwer multimediów i listy Trakt / Simkl",
  "Give this code to the developer with what happened, so your log can be found.":
      "Przekaż ten kod deweloperowi razem z opisem, co się stało, aby mógł znaleźć Twój dziennik.",
  "From your media server": "Z Twojego serwera multimediów",
  // App Store build: collections for the viewer's server
  "Bring your own collections for your server":
      "Własne kolekcje dla Twojego serwera",
  "Bring your own collections for your server: rows of tiles on the Media Hub tab, each opening a page of your server's libraries.":
      "Własne kolekcje dla Twojego serwera: rzędy kafelków na karcie Media Hub, każdy otwiera stronę z bibliotekami Twojego serwera.",
  "A collections file (.json)": "Plik kolekcji (.json)",
  "Tiles need their catalogs as libraries on your server. Missing ones are left out.":
      "Kafelki potrzebują swoich katalogów jako bibliotek na Twoim serwerze. Brakujące są pomijane.",
  "{found} of {n} tiles found on your server":
      "Znaleziono {found} z {n} kafelków na Twoim serwerze",
  "None of its catalogs are libraries on your server yet.":
      "Żaden z jej katalogów nie jest jeszcze biblioteką na Twoim serwerze.",
  "This tile's catalogs aren't libraries on your server yet.":
      "Katalogi tego kafelka nie są jeszcze bibliotekami na Twoim serwerze.",
  // Minimalist (Settings > Appearance)
  "Minimalist": "Minimalistyczny",
  "A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.":
      "Prosty odtwarzacz IPTV: klasyczny kompaktowy przewodnik, zwijane grupy, bez Dopracowanego wykończenia i bez Startu, profili, Sports Trak ani Media Hub. Wyłącz, aby przywrócić wszystko jak było. Karty można też włączać ponownie pojedynczo.",
  "Removes the Home tab.": "Usuwa kartę Start.",
  "Press Menu again to go to the Apple TV Home screen.":
      "Naciśnij ponownie Menu, aby wrócić do ekranu głównego Apple TV.",
  // Vesper AI settings tool + guide order (2026-11-14).
  "Hide Home": "Ukryj Start",
  "An AI app wants to change the order of the TV guides of {playlist}.":
      "Aplikacja AI chce zmienić kolejność przewodników TV playlisty {playlist}.",
  "No other source for this channel.": "Brak innego źródła dla tego kanału.",
  "Add another source": "Dodaj inne źródło",
  "Any channel, any playlist: tried first if this one fails":
      "Dowolny kanał, dowolna playlista: próbowane jako pierwsze, gdy ten zawiedzie",
  "Another source for {channel}": "Inne źródło dla {channel}",
  "That source is already on the list.": "To źródło jest już na liście.",
  "Type a channel name.": "Wpisz nazwę kanału.",
  "Showing the first {n}. Type more to narrow it down.":
      "Tylko pierwsze {n}. Wpisz więcej, aby zawęzić.",
  // Stream badges (2026-11-16).
  "Stream badges": "Odznaki źródeł",
  "Picture badges on Media Hub sources (4K, HDR, Atmos…)":
      "Odznaki obrazkowe przy źródłach Media Hub (4K, HDR, Atmos…)",
  "Saved. Media Hub sources now show these badges.":
      "Zapisano. Źródła Media Hub pokazują teraz te odznaki.",
  "This address is not a badge pack.": "Ten adres nie jest pakietem odznak.",
  "Could not download the badge pack ({error}).":
      "Nie udało się pobrać pakietu odznak ({error}).",
  "Show picture badges such as 4K, Dolby Vision or Atmos on Media Hub sources. Paste the address of a badge pack made for Nuvio or Fusion (their badge URL).":
      "Pokazuj odznaki obrazkowe, np. 4K, Dolby Vision lub Atmos, przy źródłach Media Hub. Wklej adres pakietu odznak stworzonego dla Nuvio lub Fusion (ich adres URL odznak).",
  "Without a pack, sources show VesperTV's own tags. Leave empty to turn it off.":
      "Bez pakietu źródła pokazują własne tagi VesperTV. Zostaw puste, aby wyłączyć.",
  "Badge pack address": "Adres pakietu odznak",
  "{n} badges in this pack": "Odznaki w tym pakiecie: {n}",
  "{n} could not be read and are left out.":
      "Nie udało się odczytać: {n}, pominięto je.",
  "Stream badges saved: {n} badges. Turn them on or off under Stream badges.":
      "Zapisano odznaki źródeł: {n} odznak. Włącz lub wyłącz je w Odznakach źródeł.",
  "Badge pack removed: sources show VesperTV's own tags.":
      "Usunięto pakiet odznak: źródła pokazują własne etykiety VesperTV.",
  "Show stream badges": "Pokazuj odznaki źródeł",
  "Change badge pack": "Zmień pakiet odznak",
  "Add a badge pack": "Dodaj pakiet odznak",
  "Its address, typed or from your phone": "Jego adres, wpisany lub z telefonu",
  "Remove badge pack": "Usuń pakiet odznak",
  "Sources show VesperTV's own tags":
      "Źródła pokazują własne etykiety VesperTV",
  "Every stream of a channel in the player's Sources":
      "Wszystkie strumienie kanału w Źródłach odtwarzacza",
  "Dispatcharr switched the channel to {stream}.":
      "Dispatcharr przełączył kanał na {stream}.",
  "Dispatcharr refused the saved sign-in. Sign in again.":
      "Dispatcharr odrzucił zapisane logowanie. Zaloguj się ponownie.",
  "Dispatcharr doesn't answer right now.": "Dispatcharr teraz nie odpowiada.",
  "Couldn't find a Dispatcharr server at that address.":
      "Nie znaleziono serwera Dispatcharr pod tym adresem.",
  "Connected to {server} as {user}": "Połączono z {server} jako {user}",
  "No playlist loads from this server yet.":
      "Żadna playlista nie ładuje się jeszcze z tego serwera.",
  "Playlists on this server: {names}": "Playlisty na tym serwerze: {names}",
  "In the player, Sources lists every stream Dispatcharr has for the channel. Picking one plays it for you only: other viewers keep theirs.":
      "W odtwarzaczu Źródła pokazują wszystkie strumienie, które Dispatcharr ma dla kanału. Wybór działa tylko dla ciebie: inni widzowie zachowują swój.",
  "Add as a playlist": "Dodaj jako playlistę",
  "Sources in the player": "Źródła w odtwarzaczu",
  "Which streams Sources lists for a Dispatcharr channel":
      "Które strumienie Źródła pokazują dla kanału Dispatcharr",
  "Dispatcharr's first": "Najpierw te z Dispatcharr",
  "Then VesperTV's matches: quality copies, fallbacks, other playlists":
      "Potem znalezione przez VesperTV: kopie w innej jakości, zapasowe, inne listy",
  "Only Dispatcharr's": "Tylko te z Dispatcharr",
  "The channel and the streams you assigned to it in Dispatcharr":
      "Kanał i strumienie przypisane mu w Dispatcharr",
  "Only VesperTV's": "Tylko te z VesperTV",
  "Quality copies, fallbacks and other playlists, as without Dispatcharr":
      "Kopie w innej jakości, zapasowe i inne listy, jak bez Dispatcharr",
  "An AI app wants to save the network folder {folder}.":
      "Aplikacja AI chce zapisać folder sieciowy {folder}.",
  "An AI app wants to forget the network folder {folder}.":
      "Aplikacja AI chce zapomnieć folder sieciowy {folder}.",
  "Select…": "Zaznacz…",
  "Stop selecting": "Zakończ zaznaczanie",
  "{count} added to Favourites": "Dodano do Ulubionych: {count}",
  "{count} removed from Favourites": "Usunięto z Ulubionych: {count}",
  "Add to group…": "Dodaj do grupy…",
  "Add {count} channels to": "Dodaj kanały ({count}) do",
  "{count} added to {group}": "Dodano do {group}: {count}",
  "{count} selected · OK: tick · Hold OK: see options · Back: done":
      "Zaznaczono: {count} · OK: zaznacz · Przytrzymaj OK: opcje · Wstecz: gotowe",
  "Subscription ended": "Subskrypcja wygasła",
  "Subscription ends today": "Subskrypcja kończy się dziś",
  "Subscription ends tomorrow": "Subskrypcja kończy się jutro",
  "Subscription ends in {days} days": "Subskrypcja kończy się za {days} dni",
  "Renew with your provider so it keeps playing.":
      "Odnów u dostawcy, aby dalej oglądać.",
  "Add another playlist from it": "Dodaj z niego kolejną playlistę",
  "Dispatcharr merges several provider streams into each channel. Sign in to load its channels and to pick those streams from the player's Sources.":
      "Dispatcharr łączy kilka strumieni dostawców w każdym kanale. Zaloguj się, aby wczytać jego kanały i wybierać te strumienie w Źródłach odtwarzacza.",
  "Your password is only sent to your server, once. VesperTV keeps your Dispatcharr API key (an existing one is reused, never replaced), not the password.":
      "Hasło jest wysyłane tylko do twojego serwera, jeden raz. VesperTV przechowuje twój klucz API Dispatcharr (istniejący jest używany ponownie, nigdy nie zastępowany), a nie hasło.",
  "Too many tries. Wait a minute, then connect again.":
      "Za dużo prób. Poczekaj minutę i połącz się ponownie.",
  "This Dispatcharr user has no XC password, so it would be added as an M3U playlist. For an Xtream playlist (steadier, with catch-up, movies and shows), give the user an XC password in Dispatcharr (Users > Edit), then come back here.":
      "Ten użytkownik Dispatcharr nie ma hasła XC, więc zostałby dodany jako playlista M3U. Aby dodać playlistę Xtream (stabilniejszą, z catch-up, filmami i serialami), nadaj mu hasło XC w Dispatcharr (Users > Edit) i wróć tutaj.",
  "Enter the server address, then your user name and password or your API key.":
      "Wpisz adres serwera, a potem nazwę użytkownika i hasło albo klucz API.",
  "Dispatcharr refused this API key.": "Dispatcharr odrzucił ten klucz API.",
  "Or your API key": "Albo twój klucz API",
  "Instead of the user name and password": "Zamiast nazwy użytkownika i hasła",
  "Your Dispatcharr only allows the password sign-in from some networks. Use your API key instead.":
      "Twój Dispatcharr pozwala logować się hasłem tylko z niektórych sieci. Użyj zamiast tego klucza API.",
  "Dispatcharr refused the sign-in (HTTP {code}).":
      "Dispatcharr odrzucił logowanie (HTTP {code}).",
  "Your password works, but your server refused to hand over your API key (HTTP {code}). Paste your API key instead.":
      "Hasło działa, ale serwer odmówił wydania klucza API (HTTP {code}). Wklej zamiast tego klucz API.",
  // Tuliprox (2026-11-19)
  "Tuliprox refused the saved sign-in. Sign in again.":
      "Tuliprox odrzucił zapisane logowanie. Zaloguj się ponownie.",
  "Tuliprox doesn't answer right now.": "Tuliprox teraz nie odpowiada.",
  "This login can't see the server's streams. Sign in with an admin login to list a channel's sources.":
      "To konto nie widzi strumieni serwera. Zaloguj się kontem administratora, aby zobaczyć źródła kanału.",
  "Enter the Web UI address, your user name and password.":
      "Wpisz adres Web UI, nazwę użytkownika i hasło.",
  "Couldn't find a Tuliprox Web UI at that address. Add its path, for example /admin.":
      "Pod tym adresem nie ma Web UI Tuliprox. Dodaj jego ścieżkę, na przykład /admin.",
  "Tuliprox refused the sign-in (HTTP {code}).":
      "Tuliprox odrzucił logowanie (HTTP {code}).",
  "Watching now: {n}": "Teraz ogląda: {n}",
  "Provider connections in use": "Używane połączenia dostawców",
  "In the player, Sources lists the providers Tuliprox merged into the channel and the one on air. Picking one switches the stream on the server, for everyone watching that channel.":
      "W odtwarzaczu Źródła pokazują dostawców, których Tuliprox połączył w kanale, i ten nadający teraz. Wybranie jednego zmienia strumień na serwerze, dla wszystkich oglądających ten kanał.",
  "Tuliprox can merge the same channel from several providers into one and switch between them on the server. Sign in with your Tuliprox Web UI login to see and switch those sources from the player's Sources.":
      "Tuliprox może połączyć ten sam kanał od kilku dostawców w jeden i przełączać się między nimi na serwerze. Zaloguj się kontem Web UI Tuliprox, aby widzieć i zmieniać te źródła w Źródłach odtwarzacza.",
  "Web UI address": "Adres Web UI",
  "Your password is only sent to your server, once. VesperTV keeps a sign-in token, not the password.":
      "Hasło jest wysyłane tylko raz, do Twojego serwera. VesperTV przechowuje token logowania, nie hasło.",
  "Changing source to {stream}…": "Zmiana źródła na {stream}…",
  "Source changed to {stream}.": "Źródło zmienione: {stream}.",
  "Source {n}": "Źródło {n}",
  "Not working right now": "Teraz nie działa",
  "Someone else is watching this channel on the server, so its source can't be switched just for you.":
      "Ktoś inny ogląda ten kanał na serwerze, więc jego źródła nie można zmienić tylko dla ciebie.",
  "Tuliprox is already switching. Try again in a moment.":
      "Tuliprox już przełącza. Spróbuj ponownie za chwilę.",
  "Wait a moment before switching again.":
      "Odczekaj chwilę przed kolejną zmianą.",
  "That source didn't start. Still on the one before.":
      "To źródło nie wystartowało. Nadal działa poprzednie.",
  "Tuliprox couldn't start this channel from any of its sources. Try again later, or pick another channel.":
      "Tuliprox nie uruchomił tego kanału z żadnego ze swoich źródeł. Spróbuj później albo wybierz inny kanał.",
  "Your account is already watching on all the screens it allows. Stop one of them, or wait a moment and try again.":
      "Twoje konto ogląda już na wszystkich dozwolonych ekranach. Zatrzymaj jeden z nich albo chwilę poczekaj i spróbuj ponownie.",
  "All of the server's provider connections are in use. Try again later, or watch a channel that's already playing.":
      "Wszystkie połączenia dostawcy na serwerze są zajęte. Spróbuj później albo oglądaj kanał, który już jest odtwarzany.",
  "A stream or recording with a higher priority took this connection.":
      "Strumień lub nagranie o wyższym priorytecie zajęło to połączenie.",
  "Your account on this server has expired.":
      "Twoje konto na tym serwerze wygasło.",
  "The server is still setting up this account. Try again in a few minutes.":
      "Serwer wciąż konfiguruje to konto. Spróbuj ponownie za kilka minut.",
  "The stream session ended. Start the channel again.":
      "Sesja strumienia się skończyła. Uruchom kanał ponownie.",
  "This source is in maintenance. Try again later.":
      "To źródło jest w trakcie konserwacji. Spróbuj później.",
  "Playing now on the server, ready to join (in Sources): {channels}":
      "Odtwarzane teraz na serwerze, gotowe do dołączenia (w Źródłach): {channels}",
  "Playing now on the server": "Odtwarzane teraz na serwerze",
  "Tuliprox didn't switch the source.": "Tuliprox nie zmienił źródła.",
  "Switch a channel's providers from the player's Sources":
      "Zmiana dostawców kanału w Źródłach odtwarzacza",
  "Add a playlist from this server": "Dodaj playlistę z tego serwera",
  "Use an existing user": "Użyj istniejącego użytkownika",
  "Pick a user, then type its password":
      "Wybierz użytkownika, potem wpisz jego hasło",
  "Create a user for this TV": "Utwórz użytkownika dla tego telewizora",
  "A new user with 1 connection and a password VesperTV picks":
      "Nowy użytkownik z 1 połączeniem i hasłem wybranym przez VesperTV",
  "This login can't manage the server's users.":
      "To konto nie może zarządzać użytkownikami serwera.",
  "Pick a user": "Wybierz użytkownika",
  "Which playlist?": "Która playlista?",
  "Create {user} on {playlist}?": "Utworzyć {user} w {playlist}?",
  "1 connection, a password VesperTV picks. You can delete the user in the Tuliprox Web UI.":
      "1 połączenie, hasło wybrane przez VesperTV. Użytkownika możesz usunąć w Web UI Tuliprox.",
  "Tuliprox didn't create the user (HTTP {code}).":
      "Tuliprox nie utworzył użytkownika (HTTP {code}).",
  "Tuliprox's first": "Najpierw Tuliprox",
  "Only Tuliprox's": "Tylko Tuliprox",
  "The channel and the providers Tuliprox merged into it":
      "Kanał i dostawcy, których Tuliprox w nim połączył",
  "Quality copies, fallbacks and other playlists, as without Tuliprox":
      "Kopie jakości, zapasowe i inne playlisty, jak bez Tuliprox",
  "Which streams Sources lists for a Tuliprox channel":
      "Które strumienie Źródła pokazują dla kanału Tuliprox",
  "Fallback": "Zapasowe",
  // TV launcher "Live now in Sports" row (2026-11-21).
  "Live games on the TV home screen": "Mecze na żywo na ekranie głównym TV",
  "Live now in Sports": "Teraz na żywo w sporcie",
  "A \"Live now in Sports\" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game's channel.":
      "Wiersz „Teraz na żywo w sporcie” z meczami trwającymi teraz w Twoich ligach Sports Trak, które nadaje jeden z Twoich kanałów. Karta odtwarza kanał meczu.",
  // Update channel (2026-11-21).
  "Test build {version} is available": "Dostępna wersja testowa {version}",
  "Update channel": "Kanał aktualizacji",
  "Stable": "Stabilna",
  "Test builds": "Wersje testowe",
  "One tested update a week.": "Jedna przetestowana aktualizacja w tygodniu.",
  "Fixes as soon as they are made, before the weekly update. A test build can have new bugs: send a log if something breaks.":
      "Poprawki od razu, gdy są gotowe, przed cotygodniową aktualizacją. Wersja testowa może mieć nowe błędy: wyślij dziennik, jeśli coś nie działa.",
  "Player": "Odtwarzacz",
  "Player bar transparency": "Przezroczystość paska odtwarzacza",
  "Options row transparency": "Przezroczystość rzędu opcji",
  "The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear.":
      "Pasek informacji o kanale na dole i pasek filmów / odcinków. 0% to pełne krycie, 15% jak dotąd, 100% to pełna przezroczystość.",
  "The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear.":
      "Rząd przycisków otwierany strzałką w dół (Kanały, Napisy, Multiview...). 0% to pełne krycie, 15% jak dotąd, 100% to pełna przezroczystość.",
  // Silo connector (2026-11-21).
  "Connect a media server": "Połącz serwer multimediów",
  "Jellyfin, Emby or Plex": "Jellyfin, Emby lub Plex",
  "Connect Silo": "Połącz Silo",
  "Sign in with a code on this screen, then pick a profile":
      "Zaloguj się kodem z tego ekranu, a potem wybierz profil",
  "Sign in to your Silo server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server.":
      "Zaloguj się do swojego serwera Silo: jego biblioteki filmów i seriali pojawią się w Media Hub. Pliki są odtwarzane tak, jak są zapisane na serwerze.",
  "Couldn't find a Silo server at that address.":
      "Nie znaleziono serwera Silo pod tym adresem.",
  "On your phone, scan the QR code, or open {url} and enter this code:":
      "Na telefonie zeskanuj kod QR albo otwórz {url} i wpisz ten kod:",
  "Sign in with a password instead": "Zaloguj się hasłem",
  "Sign in with a code instead": "Zaloguj się kodem",
  "Sign-in was refused on the server.": "Serwer odrzucił logowanie.",
  "Could not connect to Silo. Try again.":
      "Nie udało się połączyć z Silo. Spróbuj ponownie.",
  "Too many tries. Try again in a few minutes.":
      "Zbyt wiele prób. Spróbuj ponownie za kilka minut.",
  "Choose a profile": "Wybierz profil",
  "PIN for {name}": "PIN dla {name}",
  "Wrong PIN.": "Błędny PIN.",
  "Sign in": "Zaloguj się",
  "The server sign-in has expired. Connect the server again in Settings.":
      "Logowanie do serwera wygasło. Połącz serwer ponownie w Ustawieniach.",
  "The server can't play this file: {reason}":
      "Serwer nie może odtworzyć tego pliku: {reason}",
  "The server can't play this file right now.":
      "Serwer nie może teraz odtworzyć tego pliku.",
  // Apple TV touch surface (2026-11-21).
  "Touch surface": "Powierzchnia dotykowa",
  "How lightly a swipe on the Siri Remote moves the selection. This device only.":
      "Jak lekkie przesunięcie na pilocie Siri Remote przesuwa zaznaczenie. Tylko to urządzenie.",
  "Less sensitive": "Mniej czuła",
  "Very sensitive": "Bardzo czuła",
  // First launch > From another device (2026-11-22).
  "From another device": "Z innego urządzenia",
  "Already use VesperTV on another device? Bring your playlists, favourites and settings here.":
      "Używasz już VesperTV na innym urządzeniu? Przenieś tutaj swoje playlisty, ulubione i ustawienia.",
  "Both devices stay up to date. On the other device: Settings > Backup & devices > Sync > Link a device, then enter its code here.":
      "Oba urządzenia pozostają aktualne. Na drugim urządzeniu: Ustawienia > Kopia zapasowa i urządzenia > Synchronizacja > Połącz urządzenie, a potem wpisz tutaj jego kod.",
  "Receive a transfer": "Odbierz transfer",
  "Copies everything once. On the other device: Settings > Backup & devices > Transfer to another device > Send from this device.":
      "Kopiuje wszystko jednorazowo. Na drugim urządzeniu: Ustawienia > Kopia zapasowa i urządzenia > Przenieś na inne urządzenie > Wyślij z tego urządzenia.",
  "Restore a backup": "Przywróć kopię zapasową",
  "From a backup file VesperTV saved":
      "Z pliku kopii zapasowej zapisanego przez VesperTV",
  // Backup folder (iPhone / iPad) + iCloud backups (2026-11-22).
  "this Apple TV": "tym Apple TV",
  "Sign in to iCloud in this device's Settings to keep backups in iCloud.":
      "Zaloguj się do iCloud w Ustawieniach tego urządzenia, aby trzymać kopie zapasowe w iCloud.",
  "iCloud is restricted on this device.":
      "iCloud jest ograniczony na tym urządzeniu.",
  "iCloud backups aren't available in this build yet.":
      "Kopie zapasowe w iCloud nie są jeszcze dostępne w tej wersji.",
  "iCloud can't be reached right now. Try again later.":
      "iCloud jest teraz niedostępny. Spróbuj ponownie później.",
  "Your iCloud storage is full.": "Twoje miejsce w iCloud jest pełne.",
  "Restore from iCloud": "Przywróć z iCloud",
  "Backups your iPhone, iPad or Apple TV saved to iCloud with this Apple ID. Each device keeps its newest one there.":
      "Kopie zapasowe, które Twój iPhone, iPad lub Apple TV zapisał w iCloud z tym Apple ID. Każde urządzenie trzyma tam swoją najnowszą.",
  "No backups in iCloud yet. On the other device: Settings > Backup & devices > Backup & restore > Also save to iCloud.":
      "Brak kopii zapasowych w iCloud. Na drugim urządzeniu: Ustawienia > Kopia zapasowa i urządzenia > Kopia zapasowa i przywracanie > Zapisuj też w iCloud.",
  "Backup saved to {path}, but not to iCloud: {error}":
      "Kopię zapisano w {path}, ale nie w iCloud: {error}",
  "Backup folder": "Folder kopii zapasowych",
  "Backups now go to {name}.": "Kopie zapasowe trafiają teraz do {name}.",
  "On this device. Choose iCloud Drive, OneDrive or a network share in Files instead.":
      "Na tym urządzeniu. Zamiast tego wybierz iCloud Drive, OneDrive lub udział sieciowy w aplikacji Pliki.",
  "Also save to iCloud": "Zapisuj też w iCloud",
  "Each backup also goes to your iCloud, so your other Apple devices (Apple TV too) can restore it. iCloud keeps the newest one from this device.":
      "Każda kopia trafia też do Twojego iCloud, aby inne urządzenia Apple (także Apple TV) mogły ją przywrócić. iCloud trzyma najnowszą z tego urządzenia.",
  "From a backup your iPhone, iPad or Apple TV saved to iCloud":
      "Z kopii zapasowej, którą Twój iPhone, iPad lub Apple TV zapisał w iCloud",
  "Switches the TV to the video's frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV's Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again.":
      "Przełącza telewizor na liczbę klatek filmu, gdy się zaczyna (50 Hz dla kanałów brytyjskich i europejskich, 24 Hz dla filmów), dla płynnego ruchu. Włącz też Dopasuj liczbę klatek w Ustawieniach Apple TV > Wideo i audio > Dopasuj zawartość (tvOS 17 lub nowszy). Ekran robi się czarny na sekundę lub dwie podczas przełączania; kanały o tej samej liczbie klatek nie przełączają się ponownie.",
  "Frame rate": "Liczba klatek",
  "Sound out": "Dźwięk wyjściowy",
  "Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV's home screen when VesperTV is in its top row (Top Shelf).":
      "Oglądaj dalej, nowe odcinki, Twoja lista do obejrzenia i ulubione kanały nad ekranem głównym Apple TV, gdy VesperTV jest w górnym rzędzie (Top Shelf).",
  "Rename group": "Zmień nazwę grupy",
  "You already have a group named {group}.": "Masz już grupę o nazwie {group}.",
  "{group} now holds both groups. Hold OK on it > Use the provider's name to split them.":
      "{group} zawiera teraz obie grupy. Przytrzymaj na niej OK > Użyj nazwy od dostawcy, aby je rozdzielić.",
  "{group} is now called {name}.": "{group} nazywa się teraz {name}.",
  "I could not find the group \"{title}\".": "Nie znalazłem grupy „{title}”.",
  "An AI app wants to rename your group {group} to {name}.":
      "Aplikacja AI chce zmienić nazwę Twojej grupy {group} na {name}.",
  "No profile": "Żaden profil",
  "Every profile": "Wszystkie profile",
  "Only this profile ({name})": "Tylko ten profil ({name})",
  "Which profiles get it?": "Które profile go dostaną?",
  "Only this profile": "Tylko ten profil",
  "This profile": "Ten profil",
  "Already added, now also on for the profiles you picked: {names}":
      "Już dodane, teraz włączone także dla wybranych profili: {names}",
  "Added, off for this profile": "Dodane, wyłączone dla tego profilu",
  "{name} was already added for other profiles. It is on for the profiles you picked now.":
      "{name} było już dodane dla innych profili. Teraz jest włączone dla wybranych profili.",
  "Always hidden on a Kids profile": "Zawsze ukryte w profilu dziecka",
  "Groups named XXX, Adult, Porn or 18+ are always hidden on a Kids profile.":
      "Grupy o nazwach XXX, Adult, Porn lub 18+ są zawsze ukryte w profilu dziecka.",
  "Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player's game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs.":
      "Wyłączone wyłącza wszystkie funkcje sportowe na tym urządzeniu: kartę, Tryb sportowy, mecze na stronie głównej i na ekranie głównym TV, powiadomienia o golach, przypomnienia o meczach i karty meczu w odtwarzaczu. Twoje ligi, drużyny i wybory zostają zachowane. Aby ukryć tylko kartę, użyj Ustawienia > Interfejs > Karty.",
  "Allow {app} to install apps on the next screen, then come back and press this again.":
      "Pozwól {app} instalować aplikacje na następnym ekranie, potem wróć i naciśnij tu ponownie.",
  "Downloading…": "Pobieranie…",
  "A recording on the Tuliprox server failed.":
      "Nagranie na serwerze Tuliprox nie powiodło się.",
  "A recording on the Tuliprox server is ready.":
      "Nagranie na serwerze Tuliprox jest gotowe.",
  "Another device on your account took over this stream.":
      "Inne urządzenie z Twojego konta przejęło ten strumień.",
  "Channel {id}": "Kanał {id}",
  "Delete from the server": "Usuń z serwera",
  "Every {day} at {time}": "W każdy {day} o {time}",
  "Not working right now · tried again in {n} s":
      "Teraz nie działa · kolejna próba za {n} s",
  "On the Tuliprox server": "Na serwerze Tuliprox",
  "On the Tuliprox server ({server})": "Na serwerze Tuliprox ({server})",
  "On your own connection now. Pick a source in Sources to switch just for you.":
      "Teraz masz własne połączenie. Wybierz źródło w Źródłach, aby przełączyć tylko u siebie.",
  "Only a .ts stream can get its own connection. This one plays as HLS.":
      "Tylko strumień .ts może dostać własne połączenie. Ten jest odtwarzany jako HLS.",
  "Record on the server": "Nagraj na serwerze",
  "Record weekly on the server": "Nagrywaj co tydzień na serwerze",
  "Recording is switched off on this server.":
      "Nagrywanie jest wyłączone na tym serwerze.",
  "Someone else is watching this channel on the server. Pick \"Your own connection\" in Sources first, then the source.":
      "Ktoś inny ogląda ten kanał na serwerze. Najpierw wybierz „Własne połączenie” w Źródłach, potem źródło.",
  "Stop it and cancel the ones coming up": "Zatrzymaj i anuluj nadchodzące",
  "Stop weekly recording": "Zatrzymaj cotygodniowe nagrywanie",
  "Stopping": "Zatrzymywanie",
  "The server didn't take the recording.": "Serwer nie przyjął nagrania.",
  "The server is already recording as many shows as you are allowed at that time.":
      "Serwer nagrywa już tyle programów, ile wolno Ci o tej porze.",
  "The server is already recording this show.":
      "Serwer już nagrywa ten program.",
  "The server records {title} every week.":
      "Serwer będzie nagrywał {title} co tydzień.",
  "The server records {title}.": "Serwer nagra {title}.",
  "The server's disk is full.": "Dysk serwera jest pełny.",
  "This Tuliprox version can only record weekly. A one-time recording needs a newer Tuliprox.":
      "Ta wersja Tuliprox nagrywa tylko co tydzień. Jednorazowe nagranie wymaga nowszego Tuliprox.",
  "This account may not record on the server.":
      "To konto nie może nagrywać na serwerze.",
  "This show has already ended or has no times in the guide.":
      "Ten program już się skończył albo nie ma godzin w przewodniku.",
  "Tuliprox couldn't give this channel its own connection.":
      "Tuliprox nie mógł dać temu kanałowi własnego połączenia.",
  "Tuliprox moved this channel to another of its sources.":
      "Tuliprox przełączył ten kanał na inne swoje źródło.",
  "Tuliprox records it, even with this box off.":
      "Tuliprox go nagra, nawet gdy to urządzenie jest wyłączone.",
  "Unstable": "Niestabilne",
  "Uses one more provider connection":
      "Używa jeszcze jednego połączenia dostawcy",
  "Waiting for a connection": "Czeka na połączenie",
  "Weekly": "Co tydzień",
  "You have as many weekly recordings on the server as you are allowed.":
      "Masz już tyle cotygodniowych nagrań na serwerze, ile wolno.",
  "You're the only one watching it on the server: pick the source you want directly.":
      "Tylko Ty go oglądasz na serwerze: wybierz od razu źródło, które chcesz.",
  "Your own connection": "Własne połączenie",
  "Your recording space on the server is full.":
      "Twoje miejsce na nagrania na serwerze jest pełne.",
  "{n} % reliable": "{n} % niezawodności",
  "{title} · every {day} at {time}": "{title} · w każdy {day} o {time}",
  "{used} of {cap} used on the server": "{used} z {cap} zajęte na serwerze",
  "{used} used on the server": "{used} zajęte na serwerze",
  "Delete from the network folder": "Usuń z folderu sieciowego",
  "Gone for every device that uses this folder.":
      "Zniknie ze wszystkich urządzeń korzystających z tego folderu.",
  "Delete {title} from the network folder?":
      "Usunąć {title} z folderu sieciowego?",
  "Keep it": "Zostaw",
  "Deleted from the network folder.": "Usunięto z folderu sieciowego.",
  "Couldn't delete it from the network folder.":
      "Nie udało się usunąć z folderu sieciowego.",
  // Hold OK on a group > Colour… (2026-11-25).
  "Orange": "Pomarańczowy",
  "Purple": "Fioletowy",
  "Pink": "Różowy",
  "No colour": "Bez koloru",
  "Colour…": "Kolor…",
  "Group colour": "Kolor grupy",
  // Sports Trak > Find games in hidden groups (2026-11-25).
  "Find games in hidden groups": "Szukaj meczów w ukrytych grupach",
  "Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.":
      "Kanały meczów mogą pochodzić też z ukrytych grup na żywo: grupa ukryta dla porządku w TV nadal daje swoje mecze. Kanały ukryte pojedynczo pozostają pominięte. Nigdy w profilu dziecięcym. Zapisane dla tego widza.",
  // Settings > Appearance > Column lines (2026-11-25).
  "White": "Biały",
  "Column lines": "Linie kolumn",
  // Column lines > Transparent (2026-11-29).
  "Transparent": "Przezroczysty",
  "The colour of the lines between the columns and in the guide. Just for this profile.":
      "Kolor linii między kolumnami i w przewodniku. Tylko dla tego profilu.",
  // Settings > Appearance > Guide text (2026-12-11).
  "Guide text": "Tekst przewodnika",
  "Theme match": "Jak motyw",
  "The colour of the programme titles and channel names in the Timeline guide. Just for this profile.":
      "Kolor tytułów programów i nazw kanałów w przewodniku Timeline. Tylko dla tego profilu.",
  // Settings > Appearance > Now playing tag (2026-12-11).
  "Now playing tag": "Etykieta „Teraz odtwarzane”",
  "The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.":
      "Kolor etykiety „Teraz odtwarzane” na programie odtwarzanego kanału w przewodniku Timeline. Tylko dla tego profilu.",
  "Back {seconds} s": "Wstecz {seconds} s",
  "Ahead {seconds} s": "Naprzód {seconds} s",
  "◀ Rewind": "◀ Cofnij",
  "Skip buttons": "Przyciski przeskoku",
  // Player > Speed (movies, episodes, recordings, catch-up).
  "Speed": "Prędkość",
  "Playback speed": "Prędkość odtwarzania",
  "Surround passthrough sends this sound to your receiver as it is, so the speed can't change. Turn it off in Settings > Playback to change speed.": "Passthrough surround przesyła ten dźwięk do amplitunera bez zmian, więc nie można zmienić prędkości. Wyłącz go w Ustawienia > Odtwarzanie, aby zmienić prędkość.",
  "How far one press of the back / ahead buttons and the remote's Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.":
      "Jak daleko przeskakuje jedno naciśnięcie przycisków wstecz / naprzód oraz Przewiń do tyłu / do przodu na pilocie, w filmach, odcinkach, catch-upie i wstrzymanej telewizji na żywo. Przytrzymanie przeskakuje coraz dalej.",
  "Pause & rewind live TV": "Pauza i cofanie telewizji na żywo",
  "Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don't have it. Applies from the next channel.":
      "Kanały na żywo zachowują ostatnie minuty na tym urządzeniu podczas oglądania, przez to samo połączenie: Pauza zatrzymuje obraz, nie strumień, a Odtwórz wznawia od miejsca pauzy. Przyciski wstecz / naprzód i Przewiń do tyłu poruszają się w nim (powtórka), NA ŻYWO wraca do teraz. Zajmuje pamięć podczas oglądania (około 2 GB na 30 minut kanału HD, usuwane przy zmianie kanału); przy małej ilości wolnego miejsca zachowuje około 30 sekund w pamięci RAM. Kanały w formacie HLS (.m3u8) tego nie mają. Działa od następnego kanału.",
  "The update to {version} didn't install: this device still has the version above. Try again; if it fails again, free some storage or install it with the Downloader app.":
      "Aktualizacja {version} się nie zainstalowała: to urządzenie ma nadal wersję powyżej. Spróbuj ponownie; jeśli znów się nie uda, zwolnij miejsce lub zainstaluj ją aplikacją Downloader.",
  "Episodes": "Odcinki",
  "Up/Down: browse · Left/Right: season · OK: play · Back: close":
      "Góra/Dół: przeglądaj · Lewo/Prawo: sezon · OK: odtwórz · Wstecz: zamknij",
  "Up/Down: browse · OK: play · Back: close":
      "Góra/Dół: przeglądaj · OK: odtwórz · Wstecz: zamknij",
  "Select more groups…": "Zaznacz więcej grup…",
  "Colour for {count} groups": "Kolor dla {count} grup",
  "Choose a colour ({count})": "Wybierz kolor ({count})",
  "OK: tick · Back: cancel · Right: choose the colour":
      "OK: zaznacz · Wstecz: anuluj · Prawo: wybierz kolor",
  "My groups": "Moje grupy",
  "Skip": "Skok",

  // Media Hub: a source that found torrent links only (no debrid service).

  // Trailers: YouTube's bot check refused this connection (a VPN).

  // Live group styles + the Favourites / History / Catch-up hold menu (2026-11-26).
  "Live styles…": "Style animowane…",
  "Live styles": "Style animowane",
  "Live style for {count} groups": "Styl animowany dla {count} grup",
  "Getting live styles…": "Pobieranie stylów animowanych…",
  "Couldn't get the live styles. Check the connection and try again.":
      "Nie udało się pobrać stylów animowanych. Sprawdź połączenie i spróbuj ponownie.",
  "Seasonal": "Sezonowe",
  "Fun": "Zabawne",
  "Clear favourites…": "Wyczyść ulubione…",
  "Delete watched history…": "Usuń historię oglądania…",

  // Your live styles (import your own, 2026-11-27).
  "Your live styles": "Twoje style animowane",
  "Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….":
      "Animowane tła grup zrobione przez Ciebie: dodaj je linkiem lub z telefonu, a potem wybierz w Kolor… > Style animowane….",
  "Scan this code with your phone camera and paste a link to your style file, or the style itself — it appears here for you to check and import.":
      "Zeskanuj ten kod aparatem telefonu i wklej link do pliku stylu albo sam styl — pojawi się tutaj do sprawdzenia i zaimportowania.",
  "1 style imported. Hold OK on a group > Colour… > Live styles… to use it.":
      "Zaimportowano 1 styl. Przytrzymaj OK na grupie > Kolor… > Style animowane…, aby go użyć.",
  "{n} styles imported. Hold OK on a group > Colour… > Live styles… to use them.":
      "Zaimportowano style: {n}. Przytrzymaj OK na grupie > Kolor… > Style animowane…, aby ich użyć.",
  "{n} left out: nothing this version can draw.":
      "Pominięte: {n}. Ta wersja nie umie ich narysować.",
  "Could not download the style file ({error}).":
      "Nie udało się pobrać pliku stylu ({error}).",
  "This is too big for a style file.": "To za dużo jak na plik stylu.",
  "No style in it can be drawn: check the shapes and motions it uses.":
      "Żadnego stylu nie da się narysować: sprawdź użyte kształty i ruchy.",
  "This is not a live style. Paste a link to a style file or the style itself.":
      "To nie jest styl animowany. Wklej link do pliku stylu albo sam styl.",
  "It came from a link with {n} styles: they all go (the link would bring it back).":
      "Pochodzi z linku z {n} stylami: znikną wszystkie (link przywróciłby go).",
  "Make your own moving backgrounds for groups and bring them in here: a link to a style file, or the style itself.":
      "Twórz własne animowane tła grup i dodawaj je tutaj: link do pliku stylu albo sam styl.",
  "How to make one, with a starter file: {address}. An AI app connected to VesperTV can also make one for you.":
      "Jak go zrobić, z plikiem startowym: {address}. Aplikacja AI połączona z VesperTV też może go dla Ciebie zrobić.",
  "Link or style": "Link lub styl",
  "No styles of your own yet.": "Nie masz jeszcze własnych stylów.",
  "Your styles": "Twoje style",
  "OK on a style removes it.": "OK na stylu usuwa go.",
  "Your own styles…": "Twoje własne style…",
  // Trakt & Simkl: an account per profile; the phone's Connect window.
  "Connected as {name} ({profiles}) — press OK for options":
      "Połączono jako {name} ({profiles}) — naciśnij OK, aby zobaczyć opcje",
  "Each profile can have its own account: connect it while that profile is in use.":
      "Każdy profil może mieć własne konto: połącz je, gdy ten profil jest używany.",
  "Use {name} ({profiles})": "Użyj {name} ({profiles})",
  "Sign in with another account": "Zaloguj się innym kontem",
  "Profiles: {profiles}": "Profile: {profiles}",
  "Use another account on this profile": "Użyj innego konta w tym profilu",
  "Every profile that uses it is disconnected: {profiles}.":
      "Zostaną rozłączone wszystkie profile, które go używają: {profiles}.",
  "Copied":
      "Skopiowano",
  "Copy code":
      "Kopiuj kod",
  "Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.":
      "Na serwerze Tuliprox jeszcze nic nie ma. Przytrzymaj OK na kanale na żywo i wybierz Nagraj na serwerze.",
  // Pause & rewind live TV on computers / iPhone / Apple TV (mpv).
  "Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.":
      "Kanały na żywo zachowują ostatnie minuty na tym urządzeniu podczas oglądania na pełnym ekranie, przez to samo połączenie: Pauza zatrzymuje obraz, nie strumień, a Odtwórz wznawia od miejsca pauzy. Przyciski wstecz / naprzód poruszają się w nim, NA ŻYWO wraca do teraz; z pilotem Góra z przycisków przechodzi do osi czasu (Lewo / Prawo, potem OK). Zajmuje pamięć podczas oglądania: kopia rośnie, dopóki kanał gra (około 3 GB na godzinę kanału HD), do {gb} GB na tym urządzeniu, potem kanał na chwilę otwiera się ponownie na żywo. Jest usuwana przy zmianie kanału lub zatrzymaniu. Działa od następnego kanału.",

  // Multiview presets (2026-11-28).
  "Presets": "Zestawy",
  "Multiview presets": "Zestawy Multiview",
  "Save these screens as a preset": "Zapisz te ekrany jako zestaw",
  "No presets yet. Save the screens on show to bring them back in one step.":
      "Brak zestawów. Zapisz widoczne ekrany, aby przywrócić je jednym krokiem.",
  "Hold a preset to rename, replace or delete it":
      "Przytrzymaj zestaw, aby zmienić nazwę, zastąpić go lub usunąć",
  "Replace with these screens": "Zastąp tymi ekranami",
  "Rename preset": "Zmień nazwę zestawu",
  "Preset name": "Nazwa zestawu",
  "Saved as a preset: {name}": "Zapisano jako zestaw: {name}",
  "Replace which preset?": "Który zestaw zastąpić?",
  "You can keep 5 presets. Pick the one these screens replace.":
      "Możesz mieć 5 zestawów. Wybierz ten, który zastąpią te ekrany.",
  "{n} of this preset's channels weren't found":
      "Nie znaleziono kanałów tego zestawu: {n}",
  "This preset's channels weren't found": "Nie znaleziono kanałów tego zestawu",
  "1 screen": "1 ekran",
  "{n} screens": "Ekrany: {n}",
  // Search: one result per movie / show, its copies in "Choose a source".
  "Choose a source · {n} available":
      "Wybierz źródło · dostępne: {n}",
  // Subtitle style (2026-11-29).
  "Subtitle style":
      "Styl napisów",
  "Subtitle background":
      "Tło napisów",
  "Subtitle colour":
      "Kolor napisów",
  "Subtitle font":
      "Czcionka napisów",
  "Black box":
      "Czarne pole",
  "Faded box":
      "Przygaszone pole",
  "Outline only":
      "Tylko obrys",
  "Shadow only":
      "Tylko cień",
  "Serif":
      "Szeryfowa",
  "Monospace":
      "O stałej szerokości",
  "Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player's Subtitles menu.":
      "Napisy tekstowe i napisy dla niesłyszących, na tym urządzeniu. Napisy obrazkowe (DVB, PGS) zachowują swój wygląd. Także w menu Napisy odtwarzacza.",
  // Media Hub: Search again (Discord, 2026-11-27).
  "Search again":
      "Szukaj ponownie",
  "Slow add-ons often answer the second time.":
      "Wolne dodatki często odpowiadają za drugim razem.",
  "OK: search again · Back: close":
      "OK: szukaj ponownie · Wstecz: zamknij",
  // Open by itself (Settings > Startup, 2026-11-27).
  "Open by itself":
      "Automatyczne otwieranie",
  "Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.":
      "Otwiera {app} po uruchomieniu dekodera albo także po wybudzeniu go z uśpienia. Otwiera się jak zwykle: Otwieraj na i Wznów ostatni kanał decydują, gdzie.",
  "When the box starts":
      "Po uruchomieniu dekodera",
  "After a restart or a power cut.":
      "Po ponownym uruchomieniu lub zaniku prądu.",
  "When the box starts or wakes up":
      "Po uruchomieniu lub wybudzeniu dekodera",
  "Waking up needs the free remote buttons add-on.":
      "Wybudzanie wymaga darmowego dodatku przycisków pilota.",
  "Done: {app} opens by itself when the box starts or wakes up.":
      "Gotowe: {app} otwiera się samo po uruchomieniu lub wybudzeniu dekodera.",
  "Done: {app} opens by itself when the box starts.":
      "Gotowe: {app} otwiera się samo po uruchomieniu dekodera.",
  "Waking up needs the add-on":
      "Wybudzanie wymaga dodatku",
  "Android doesn't tell a sleeping app that the box woke up. The free \"{name}\" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android's Accessibility settings.":
      "Android nie mówi uśpionej aplikacji, że dekoder się wybudził. Darmowy dodatek „{name}” to potrafi: otwiera {app}, gdy dekoder się wybudza lub uruchamia. Zainstaluj go, a potem włącz w ustawieniach ułatwień dostępu Androida.",
  "Install the add-on":
      "Zainstaluj dodatek",
  "Update the add-on":
      "Zaktualizuj dodatek",
  "This needs the newest \"{name}\" add-on: it opens {app} when the box wakes up or starts.":
      "Potrzebna jest najnowsza wersja dodatku „{name}”: otwiera {app}, gdy dekoder się wybudza lub uruchamia.",
  "Turn on the add-on":
      "Włącz dodatek",
  "Turn on \"{name}\" in Android's Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.":
      "Włącz „{name}” w ustawieniach ułatwień dostępu Androida. Jeśli Android mówi, że to ustawienie z ograniczeniami, najpierw zezwól na ustawienia z ograniczeniami w informacjach o aplikacji. Przyciski pilota mają oba.",
  "Open Remote buttons":
      "Otwórz Przyciski pilota",
  "Allow Display over other apps":
      "Zezwól na wyświetlanie nad innymi aplikacjami",
  "To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.":
      "Aby otwierać się samo po ponownym uruchomieniu, {app} musi mieć zgodę na wyświetlanie nad innymi aplikacjami: włącz to dla {app} na następnym ekranie. Darmowy dodatek przycisków pilota może je otworzyć zamiast tego.",
  "Open the setting":
      "Otwórz ustawienie",
  "One more step":
      "Jeszcze jeden krok",
  "This box hides Android's Display over other apps page. The free \"{name}\" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.":
      "Ten dekoder ukrywa stronę Androida „Wyświetlanie nad innymi aplikacjami”. Darmowy dodatek „{name}” otwiera {app} zamiast tego: Ustawienia > Kopia zapasowa i urządzenia > Przyciski pilota.",
  // Settings > Sync > Devices on this sync (2026-11-29).
  "Devices on this sync":
      "Urządzenia w tej synchronizacji",
  "{used} of {max} places used. A device unused for 30 days frees its place on its own.":
      "Zajęte miejsca: {used} z {max}. Urządzenie nieużywane przez 30 dni samo zwalnia swoje miejsce.",
  "Remove one to make room for this device.":
      "Usuń jedno, aby zrobić miejsce dla tego urządzenia.",
  "A device without a name":
      "Urządzenie bez nazwy",
  "Its name shows once it has VesperTV 1.0.74 or newer.":
      "Jego nazwa pojawi się, gdy będzie mieć VesperTV 1.0.74 lub nowszy.",
  "Remove {name}":
      "Usuń {name}",
  "It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.":
      "Przestaje synchronizować, a jego miejsce się zwalnia. To, co na nim jest, zostaje. Aby znów je synchronizować, połącz je nowym kodem.",
  "Another device removed this one from the sync. Link it again to sync.":
      "Inne urządzenie usunęło to z synchronizacji. Połącz je ponownie, aby synchronizować.",
  "Last synced: {time}":
      "Ostatnia synchronizacja: {time}",
  // Settings > Appearance > Look > Main tabs (2026-11-29).
  "Main tabs":
      "Główne karty",
  "Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile.":
      "Gdzie są główne karty: kolumna po lewej albo pigułka u góry (Ustawienia, Aktualizuj zawartość, Vesper AI i Wyjście są w jej Więcej). Pigułka może zostać widoczna albo chować się podczas przeglądania: strzałka w górę ją przywraca. Tylko dla tego profilu.",
  "Left column":
      "Kolumna po lewej",
  "Top pill":
      "Pigułka u góry",
  "Top pill, slides away":
      "Pigułka u góry, chowa się",
  // Group Management > Use your phone.
  "Use your phone":
      "Użyj telefonu",
  "Sort the groups on your phone":
      "Ułóż grupy w telefonie",
  "Choose on your phone":
      "Wybierz w telefonie",
  "Scan the code with your phone: the playlist editor opens on these groups (Live TV, Movies and TV Shows at the top). Hide, show and move them, then press Save groups there: they change here at once.":
      "Zeskanuj kod telefonem: edytor listy otworzy się na tych grupach (Live TV, Movies i TV Shows na górze). Ukryj, pokaż i przesuń je, a potem naciśnij tam Save groups: tutaj zmienią się od razu.",
  "When you are done, press Confirm here to save the playlist and download the groups you kept.":
      "Gdy skończysz, naciśnij tutaj Potwierdź, aby zapisać listę i pobrać zostawione grupy.",
  "Same Wi-Fi or network as this device. The phone stays connected until you leave Group Management.":
      "Ta sama sieć Wi-Fi lub sieć co to urządzenie. Telefon pozostaje połączony, dopóki nie opuścisz Zarządzania grupami.",
  // Settings > Faster downloads: any file that comes in slower than it plays (2026-11-29).
  "Unlimited": "Bez limitu",
  "Faster downloads: Media Hub":
      "Szybsze pobieranie: Media Hub",
  "Movies and episodes from your Media Hub sources load over up to 3 connections at once when one connection is slower than they play, so a slow server doesn't freeze the picture.":
      "Filmy i odcinki z Twoich źródeł Media Hub ładują się przez maksymalnie 3 połączenia naraz, gdy jedno jest wolniejsze niż odtwarzanie, aby wolny serwer nie zamrażał obrazu.",
  "Your provider allows 1 connection. A second one would cut the movie, so this stays off.":
      "Twój dostawca pozwala na 1 połączenie. Drugie przerwałoby film, więc to pozostaje wyłączone.",
  "A heavy movie can take up to {n} of your provider's connections at once. If someone else uses the same account, a stream can be cut.":
      "Duży film może zająć do {n} połączeń Twojego dostawcy naraz. Jeśli ktoś inny korzysta z tego samego konta, strumień może zostać przerwany.",
  "VesperTV can't see how many connections your provider allows. Only turn it on if it allows more than one.":
      "VesperTV nie widzi, na ile połączeń pozwala Twój dostawca. Włącz tylko, jeśli pozwala na więcej niż jedno.",
  "Stays on 1 connection: {names}.":
      "Pozostaje przy 1 połączeniu: {names}.",
  "Off for {names}: 1 connection":
      "Wyłączone dla {names}: 1 połączenie",
  "Faster downloads: IPTV":
      "Szybsze pobieranie: IPTV",
  "Big movies and episodes from your playlists load over up to 3 connections at once. Only turn it on if your provider allows more than one connection: with one, it cuts the movie.":
      "Duże filmy i odcinki z Twoich playlist ładują się przez maksymalnie 3 połączenia naraz. Włącz tylko, jeśli Twój dostawca pozwala na więcej niż jedno połączenie: przy jednym przerywa film.",
  // Data pool overlay (Settings > Advanced).
  "Data pool overlay":
      "Nakładka Data pool",
  "Download speed and stream numbers in a corner":
      "Prędkość pobierania i dane strumienia w rogu",
  "Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.":
      "Pokazuje zaznaczone niżej wiersze w rogu odtwarzacza, gdy gra kanał, film lub odcinek: jak szybko dostawca naprawdę wysyła strumień, ile strumień potrzebuje, zużyte dane i bufor. Gdy prędkość pobierania zostaje poniżej tego, czego potrzebuje strumień, robi się bursztynowa: dostawca lub połączenie są za wolne dla tego strumienia i będzie się on zatrzymywał na buforowanie.",
  "Overlay corner":
      "Róg nakładki",
  "Top left":
      "Lewy górny",
  "Top right":
      "Prawy górny",
  "Bottom left":
      "Lewy dolny",
  "Bottom right":
      "Prawy dolny",
  "Overlay transparency":
      "Przezroczystość nakładki",
  "How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.":
      "Ile obrazu widać przez tło nakładki. 100 %: tylko tekst, z cieniem.",
  "Download speed":
      "Prędkość pobierania",
  "How fast the provider sends it (last 5 s)":
      "Jak szybko wysyła go dostawca (ostatnie 5 s)",
  "Bitrate":
      "Przepływność",
  "The bitrate the stream plays at":
      "Bitrate, z jakim gra strumień",
  "Data used":
      "Zużyte dane",
  "Downloaded since the stream started":
      "Pobrane od startu strumienia",
  "Seconds of video ready ahead":
      "Sekundy wideo gotowe z wyprzedzeniem",
  "Resolution, frame rate and codec":
      "Rozdzielczość, liczba klatek i kodek",
  "Codec and channels":
      "Kodek i kanały",
  "Frames the device could not show in time":
      "Klatki, których urządzenie nie zdążyło pokazać",
  "Reconnects":
      "Ponowne połączenia",
  "Dropped connections the player opened again":
      "Zerwane połączenia, które odtwarzacz otworzył ponownie",
  "A line of the Data pool overlay.":
      "Wiersz nakładki Data pool.",
  "{count} connections":
      "{count} połączenia",
  "buffer full":
      "bufor pełny",
  "(file average)":
      "(średnia pliku)",
  "(declared)":
      "(deklarowany)",
  // Data pool overlay: the player's button + size.
  "Hide overlay":
      "Ukryj nakładkę",
  "Show overlay":
      "Pokaż nakładkę",
  "While it is on, the player has a Hide overlay / Show overlay button.":
      "Gdy jest włączona, odtwarzacz ma przycisk Ukryj / Pokaż nakładkę.",
  "Overlay size":
      "Rozmiar nakładki",
  "How big the overlay's text is: 100 % is the usual size.":
      "Jak duży jest tekst nakładki: 100 % to zwykły rozmiar.",
  "Show / hide the Data pool overlay":
      "Pokaż / ukryj nakładkę Data pool",
  // Media Hub > Movies > What's New (digital releases).
  "Movies out on digital in the last 30 days":
      "Filmy wydane cyfrowo w ostatnich 30 dniach",
  // What's New spotlight (Media Hub / Home).
  "TV Show":
      "Serial",
  "New series":
      "Nowy serial",
  "New season {n}":
      "Nowy sezon {n}",
  "More info":
      "Więcej informacji",
  "What's New on Home":
      "Nowości na stronie głównej",
  "A slideshow of new movies and shows":
      "Pokaz slajdów z nowymi filmami i serialami",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons.":
      "Pokaz slajdów Nowości z Media Hub na górze strony głównej: filmy właśnie wydane cyfrowo (wypożyczenie, kupno lub streaming) i seriale z nowym sezonem, najczęściej oglądane najpierw. Odtwórz lub Więcej informacji przy każdym; grają z Twoich dodatków ze strumieniami w Media Hub.",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.":
      "Pokaz slajdów Nowości z Media Hub na górze strony głównej: filmy właśnie wydane cyfrowo (wypożyczenie, kupno lub streaming) i seriale z nowym sezonem, najczęściej oglądane najpierw. Odtwórz lub Więcej informacji przy każdym; grają z Twojego własnego serwera multimediów.",
  // Select… > Hide + the History group switch.
  "History group":
      "Grupa Historia",
  "The TV tab's History row (the channels you watched last). Each profile has its own.":
      "Wiersz Historia w karcie TV (ostatnio oglądane kanały). Każdy profil ma własny.",
  "Hide History group":
      "Ukryj grupę Historia",
  "Hide these channels":
      "Ukryj te kanały",
  "{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels":
      "Ukryto: {count} — znajdziesz je ponownie w Ustawienia > Menedżer playlist > Ukryte kanały",
  // Catch-up picked again in the guide: where it was left.
  "Resumed at {time}": "Wznowiono od {time}",
  // Free guides by country (epgshare01).
  "Up to {count} extra guides per playlist.":
      "Do {count} dodatkowych przewodników na playlistę.",
  "Remove this guide from the playlist? The channels it filled go back to no guide.":
      "Usunąć ten przewodnik z playlisty? Kanały, które wypełniał, znowu nie będą miały przewodnika.",
  "Free guides by country":
      "Darmowe przewodniki według kraju",
  "The list of free guides did not answer. Try again later.":
      "Lista darmowych przewodników nie odpowiada. Spróbuj ponownie później.",
  "Reading the list of free guides…":
      "Wczytywanie listy darmowych przewodników…",
  "Added":
      "Dodano",
  "{count} channels without a guide":
      "Kanały bez przewodnika: {count}",
  "Fill the channels that have no guide with free guides from {site}, a free site run on donations. VesperTV links your channels to their channels by name. A guide only fills the channels no earlier guide fills.":
      "Uzupełnij kanały bez przewodnika darmowymi przewodnikami z {site}, darmowej strony utrzymywanej z darowizn. VesperTV łączy twoje kanały z ich kanałami po nazwie. Przewodnik wypełnia tylko kanały, których nie wypełnia żaden wcześniejszy przewodnik.",
  "Add the ticked guides ({count})":
      "Dodaj zaznaczone przewodniki ({count})",
  "Suggested for this playlist":
      "Sugerowane dla tej playlisty",
  "Added to this playlist":
      "Dodane do tej playlisty",
  "Networks and sports":
      "Sieci i sport",
  "Linking your channels…":
      "Łączenie twoich kanałów…",
  "Loading the programmes…":
      "Wczytywanie programów…",
  "Downloading the guides…":
      "Pobieranie przewodników…",
  "This can take a few minutes. You can leave this page: it carries on.":
      "To może potrwać kilka minut. Możesz opuścić tę stronę: proces trwa dalej.",
  "Adding the guides did not work: {error}":
      "Nie udało się dodać przewodników: {error}",
  "No channel was linked: the names in these guides did not match your channels.":
      "Nie połączono żadnego kanału: nazwy w tych przewodnikach nie pasują do twoich kanałów.",
  "{count} channels now have a guide.":
      "Kanały z przewodnikiem: {count}.",
  "{count} more might be a match: link them yourself in EPG Matching (the next tab).":
      "Mogą pasować jeszcze: {count}. Połącz je sam w Dopasowanie EPG (następna karta).",
  "Not downloaded: {names}. They are tried again at the next guide update.":
      "Nie pobrano: {names}. Kolejna próba przy następnej aktualizacji przewodnika.",
  "An AI app wants to add {count} free guides.":
      "Aplikacja AI chce dodać darmowe przewodniki ({count}).",
  "An AI app wants to remove {count} free guides.":
      "Aplikacja AI chce usunąć darmowe przewodniki ({count}).",
  "Your provider refused this channel: too many connections on this account. Still trying to reconnect...":
      "Twój dostawca odrzucił ten kanał: zbyt wiele połączeń na tym koncie. Nadal próbujemy połączyć ponownie...",
  "Your provider refused this channel (HTTP {code}). The account may be in use on another device, expired or blocked. Still trying to reconnect...":
      "Twój dostawca odrzucił ten kanał (HTTP {code}). Konto może być używane na innym urządzeniu, wygasło lub zostało zablokowane. Nadal próbujemy połączyć ponownie...",
  "Your provider doesn't have this channel any more (HTTP {code}). Still trying to reconnect...":
      "Twój dostawca nie ma już tego kanału (HTTP {code}). Nadal próbujemy połączyć ponownie...",
  // Speed test (2026-11-30).
  "Speed test":
      "Test prędkości",
  "How fast your internet and your provider are":
      "Jak szybki jest Twój internet i Twój dostawca",
  "Tests this device's internet, then your provider on one of your live channels. Whatever is playing stops during the test.":
      "Testuje internet tego urządzenia, a potem Twojego dostawcę na jednym z Twoich kanałów na żywo. To, co jest odtwarzane, zatrzyma się na czas testu.",
  "See how fast this device's internet is, and how fast your provider sends one of your channels.":
      "Sprawdź, jak szybki jest internet tego urządzenia i jak szybko Twój dostawca wysyła jeden z Twoich kanałów.",
  "Whatever is playing stops during the test. The internet part uses Cloudflare's free speed test: about 10 seconds, up to 300 MB on a fast line.":
      "To, co jest odtwarzane, zatrzyma się na czas testu. Część internetowa korzysta z darmowego testu prędkości Cloudflare: około 10 sekund, do 300 MB na szybkim łączu.",
  "Start the test":
      "Rozpocznij test",
  "Test again":
      "Testuj ponownie",
  "Channel: {name}":
      "Kanał: {name}",
  "Choose the channel to test":
      "Wybierz kanał do testu",
  "Play a live channel once to test your provider too.":
      "Odtwórz raz kanał na żywo, aby przetestować też swojego dostawcę.",
  "Testing the internet...":
      "Testowanie internetu...",
  "Testing {name}...":
      "Testowanie: {name}...",
  "Internet":
      "Internet",
  "Ping {n} ms":
      "Ping {n} ms",
  "Enough for 4K":
      "Wystarczy do 4K",
  "Enough for HD, not 4K":
      "Wystarczy do HD, nie do 4K",
  "Enough for SD only":
      "Wystarczy tylko do SD",
  "Too slow for most channels":
      "Za wolny dla większości kanałów",
  "Your provider":
      "Twój dostawca",
  "Keeps up: this channel comes in faster than it plays.":
      "Nadąża: ten kanał przychodzi szybciej, niż jest odtwarzany.",
  "Just keeps up: a busy moment could make it buffer.":
      "Ledwo nadąża: chwila większego obciążenia może spowodować buforowanie.",
  "Too slow: this channel comes in slower than it plays, so it will buffer.":
      "Za wolno: ten kanał przychodzi wolniej, niż jest odtwarzany, więc będzie się buforował.",
  "Needs {need} Mbit/s, came in at {got} Mbit/s":
      "Potrzebuje {need} Mbit/s, przyszedł z prędkością {got} Mbit/s",
  "Came in at {n} Mbit/s. VesperTV can't tell what this channel needs (not MPEG-TS or HLS).":
      "Przyszedł z prędkością {n} Mbit/s. VesperTV nie wie, czego potrzebuje ten kanał (to nie MPEG-TS ani HLS).",
  "Started in {s} s":
      "Start w {s} s",
  "The provider refused the channel (HTTP {code}). If your subscription allows one connection, make sure nothing else is playing on it.":
      "Dostawca odrzucił kanał (HTTP {code}). Jeśli Twoja subskrypcja pozwala na jedno połączenie, upewnij się, że nic innego na nim nie jest odtwarzane.",
  "The provider answered but sent no picture.":
      "Dostawca odpowiedział, ale nie wysłał obrazu.",
  "The provider didn't answer.":
      "Dostawca nie odpowiedział.",
  "Skipped: a recording is using your provider connection.":
      "Pominięto: nagrywanie korzysta z połączenia z Twoim dostawcą.",
  "Couldn't reach the speed test server. Check the internet connection.":
      "Nie można połączyć się z serwerem testu prędkości. Sprawdź połączenie z internetem.",
  "All good: your internet and your provider keep up with this channel.":
      "Wszystko w porządku: Twój internet i dostawca nadążają za tym kanałem.",
  "Your internet is fast enough: the slow part is your provider (or the way to its server).":
      "Twój internet jest wystarczająco szybki: wolny jest Twój dostawca (albo droga do jego serwera).",
  "Your internet is too slow for this channel.":
      "Twój internet jest za wolny dla tego kanału.",
  "Cloudflare's speed test is pausing this connection after too many tests. Try again in {n} min.":
      "Test prędkości Cloudflare wstrzymał to połączenie po zbyt wielu testach. Spróbuj ponownie za {n} min.",
  "Media Hub rows": "Rzędy Media Hub",
  "Your categories": "Twoje kategorie",
  "No trailer found for this title.":
      "Nie znaleziono zwiastuna dla tego tytułu.",
  "On digital {date}": "Cyfrowo od {date}",
  // What's New slideshow switch (Media Hub, phones too).
  "What's New slideshow":
      "Pokaz Nowości",
  "The slideshow of new movies and shows at the top of the Media Hub's Movies and TV Shows. Off: they open on their rows.":
      "Pokaz slajdów z nowymi filmami i serialami na górze Filmów i Seriali w Media Hub. Wyłączony: otwierają się na swoich rzędach.",
  // Sync on your own Tuliprox (Tuliprox 3.3.215+).
  "Couldn't reach your Tuliprox server ({host}). Check this device's internet connection and try again.":
      "Nie udało się połączyć z Twoim serwerem Tuliprox ({host}). Sprawdź połączenie tego urządzenia z internetem i spróbuj ponownie.",
  "Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV's server, or ask the server's owner to turn it on again.":
      "Twój serwer Tuliprox ({host}) wyłączył synchronizację Vesper dla tego użytkownika playlisty. Przenieś synchronizację z powrotem na serwer VesperTV albo poproś właściciela serwera o jej ponowne włączenie.",
  "Your Tuliprox server ({host}) refused the playlist's sign-in. Check the playlist's user name and password, or move the sync back to VesperTV's server.":
      "Twój serwer Tuliprox ({host}) odrzucił logowanie playlisty. Sprawdź nazwę użytkownika i hasło playlisty albo przenieś synchronizację z powrotem na serwer VesperTV.",
  "Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV's server.":
      "Na Twoim serwerze Tuliprox ({host}) zabrakło miejsca na synchronizację. Zwolnij na nim miejsce albo przenieś synchronizację z powrotem na serwer VesperTV.",
  "Kept on VesperTV's server (up to {max} devices).":
      "Przechowywana na serwerze VesperTV (do {max} urządzeń).",
  "Kept on your Tuliprox server ({host}), no device limit.":
      "Przechowywana na Twoim serwerze Tuliprox ({host}), bez limitu urządzeń.",
  "Move the sync back to VesperTV's server":
      "Przenieś synchronizację z powrotem na serwer VesperTV",
  "Move the sync to your Tuliprox server":
      "Przenieś synchronizację na swój serwer Tuliprox",
  "VesperTV's server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.":
      "Serwer VesperTV przyjmuje do {max} urządzeń. Twoje urządzenia przejdą przy następnej synchronizacji; powyżej {max} urządzenie przestaje się synchronizować, dopóki inne nie zostanie usunięte.",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can't read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they're updated.":
      "Twoje urządzenia przejdą przy następnej synchronizacji, bez limitu urządzeń. Wszystko nadal się synchronizuje: każda playlista, z Tuliprox czy nie. Twój Tuliprox ({host}) przechowuje tylko zapieczętowane dane: nie może ich odczytać. Urządzenia z VesperTV 1.0.74 lub starszym zostają przy starej kopii, dopóki nie zostaną zaktualizowane.",
  "Where should the sync live?":
      "Gdzie przechowywać synchronizację?",
  "Your Tuliprox server":
      "Twój serwer Tuliprox",
  "{host} · no device limit. It stores your data sealed: it can't read it.":
      "{host} · bez limitu urządzeń. Przechowuje Twoje dane zapieczętowane: nie może ich odczytać.",
  "VesperTV's server":
      "Serwer VesperTV",
  "Up to {max} devices.":
      "Do {max} urządzeń.",
  "{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.":
      "Urządzenia w tej synchronizacji: {used}. Twój serwer Tuliprox nie ma limitu urządzeń. Urządzenie nieużywane przez 30 dni samo wypada.",
  // Network folder on Apple TV / iPhone (2026-12-01).
  "Watch what another device records or downloads to a shared folder":
      "Oglądaj to, co inne urządzenie nagrywa lub pobiera do folderu udostępnionego",
  "No folder with that name in the shared folder":
      "Brak folderu o tej nazwie w folderze udostępnionym",
  "This computer only accepts SMB 3, which VesperTV can't use on this device yet":
      "Ten komputer przyjmuje tylko SMB 3, którego VesperTV nie może jeszcze używać na tym urządzeniu",
  "Saved. Its videos show in Recordings.":
      "Zapisano. Jego filmy są w Nagraniach.",
  "Watch what another VesperTV device (an Android box) records or downloads to a shared folder on a computer or NAS. Use the same folder, user name and password as on that device.":
      "Oglądaj to, co inne urządzenie VesperTV (przystawka z Androidem) nagrywa lub pobiera do folderu udostępnionego na komputerze lub serwerze NAS. Użyj tego samego folderu, nazwy użytkownika i hasła co na tamtym urządzeniu.",
  "The user name and password stay on this device. The videos show in Recordings > On the network folder.":
      "Nazwa użytkownika i hasło zostają na tym urządzeniu. Filmy są w Nagraniach > W folderze sieciowym.",
  "Folder inside it":
      "Folder w nim",

  // Media Hub usenet streams (UsenetStreams).
  // Data pool: Rebuffers (GitHub #32).
  "Rebuffers": "Przerwy na buforowanie",
  "Times the picture stopped to buffer on this channel, and for how long":
      "Ile razy obraz zatrzymał się na buforowanie na tym kanale i na jak długo",
  "On this profile only ({name}). Each profile has its own switch; off on every profile frees the account's stream slot.":
      "Tylko w tym profilu ({name}). Każdy profil ma własny przełącznik; wyłączona we wszystkich profilach zwalnia połączenie konta.",
  "This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.":
      "Ta playlista jest wyłączona dla tego profilu — włącz ją w Ustawienia > Menedżer playlist, aby oglądać.",
  // Settings > Appearance > Live TV > Your provider's channel numbers.
  "Your provider's channel numbers": "Numery kanałów od dostawcy",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote's number keys to change channel. A playlist without numbers counts its rows.":
      "Numery, które twój dostawca lub serwer (np. Tuliprox albo Dispatcharr) nadaje swoim kanałom, lub twoje własne z Edytora playlist, w przewodniku. Wpisz numer przyciskami numerycznymi pilota, aby zmienić kanał. Lista bez numerów liczy swoje wiersze.",
  "No channel {n}": "Brak kanału {n}",
  // Catch-up group: the day button beside the guide's search button.
  "Go to a day": "Przejdź do dnia",
  "{day}: pick a time": "{day}: wybierz godzinę",
  // Radio screen (a channel with sound and no picture).
  "Radio": "Radio",
  // Sync on a Dispatcharr (2026-12-02).
  "Couldn't reach your Dispatcharr server ({host}). Check this device's internet connection and try again.":
      "Nie udało się połączyć z Twoim serwerem Dispatcharr ({host}). Sprawdź połączenie tego urządzenia z internetem i spróbuj ponownie.",
  "Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV's server.":
      "Twój serwer Dispatcharr ({host}) nie ma miejsca na dane aplikacji: potrzebny jest Dispatcharr 0.33 lub nowszy. Zaktualizuj Dispatcharr albo zostaw synchronizację na serwerze VesperTV.",
  "Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV's server, then move it to Dispatcharr again.":
      "Twój serwer Dispatcharr ({host}) odrzucił logowanie, które VesperTV przechowuje dla synchronizacji. Przenieś synchronizację z powrotem na serwer VesperTV, a potem ponownie na Dispatcharr.",
  "Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app's data in Dispatcharr (Users, App Data), or keep the sync on VesperTV's server.":
      "Twój użytkownik Dispatcharr na {host} nie ma już miejsca na dane aplikacji (potrzeba {size}, wolne {limit}). Usuń dane innej aplikacji w Dispatcharr (Users, App Data) albo zostaw synchronizację na serwerze VesperTV.",
  "Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV's server. Dispatcharr's admin may be able to raise the limit.":
      "Twoja synchronizacja ma {size}, a Twój serwer Dispatcharr ({host}) przechowuje do {limit} na aplikację. Zostaje na serwerze VesperTV. Administrator Dispatcharr może być w stanie podnieść limit.",
  "Move the sync to your Dispatcharr server":
      "Przenieś synchronizację na swój serwer Dispatcharr",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can't read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV's server on its own. Devices on an older VesperTV stay on the old copy until they're updated.":
      "Twoje urządzenia podążą za nią przy następnej synchronizacji, bez limitu urządzeń. Wszystko nadal się synchronizuje: każda playlista. Twój Dispatcharr ({host}) przechowuje tylko zaszyfrowane dane w swoich danych aplikacji: nie może ich odczytać. Dispatcharr przechowuje ograniczoną ilość na aplikację (128 KB, chyba że administrator ją podniósł): jeśli synchronizacja ją przekroczy, sama wróci na serwer VesperTV. Urządzenia ze starszym VesperTV zostają na starej kopii, dopóki nie zostaną zaktualizowane.",
  "Kept on your Dispatcharr server ({host}), no device limit.":
      "Przechowywana na Twoim serwerze Dispatcharr ({host}), bez limitu urządzeń.",
  "The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV's server. Your devices follow at their next sync.":
      "Synchronizacja przekroczyła to, co Twój serwer Dispatcharr ({host}) przechowuje dla jednej aplikacji ({limit}), więc wróciła na serwer VesperTV. Twoje urządzenia podążą za nią przy następnej synchronizacji.",
  "{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.":
      "Urządzenia w tej synchronizacji: {used}. Twój serwer Dispatcharr nie ma limitu urządzeń. Każde urządzenie pokazuje, kiedy ostatnio wysłało zmianę.",
  "Your Dispatcharr server ({host}) doesn't let this device's network in (Dispatcharr's Network Access settings). Allow it there, or keep the sync on VesperTV's server.":
      "Twój serwer Dispatcharr ({host}) nie wpuszcza sieci tego urządzenia (ustawienia Network Access w Dispatcharr). Zezwól na nią tam albo zostaw synchronizację na serwerze VesperTV.",
  // Settings > Playback > Live TV > Connection check (2026-12-02).
  "Connection check":
      "Sprawdzanie połączeń",
  "Before a live channel opens, VesperTV asks your provider how many of the account's connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.":
      "Zanim kanał na żywo się otworzy, VesperTV pyta dostawcę, ile połączeń konta jest w użyciu. Gdy konto jest pełne (inny telewizor, ekran Multiview), ten sam kanał gra z innej z Twoich playlist zamiast przerywać drugi strumień. Tylko playlisty Xtream, dla kanałów, które ma też inna playlista. Te kanały mogą uruchamiać się chwilę dłużej.",
  "{full} is full ({active} of {max} in use): playing from {other}":
      "{full} jest pełne ({active} z {max} w użyciu): odtwarzanie z {other}",
  "In use now":
      "W użyciu teraz",
  "{active} of {max}":
      "{active} z {max}",
  "{active} (no limit)":
      "{active} (bez limitu)",
  // Playlist selector: connections in use (2026-12-02).
  "{active} of {max} connections in use":
      "{active} z {max} połączeń w użyciu",
  "{active} connections in use (no limit)":
      "{active} połączeń w użyciu (bez limitu)",
  // Search: Row / List per category (2026-12-02).
  "Row": "Rząd",
  "List": "Lista",
  "Grid": "Siatka",
  "Showing {shown} of {total}: type more to narrow it down": "Pokazano {shown} z {total}: wpisz więcej, aby zawęzić",
  // Apple TV / App Store builds: What's New + channel numbers help (2026-12-02).
  "New digital releases of movies and shows in the Media Hub. They play from your own media server.":
      "Nowe premiery cyfrowe filmów i seriali w Media Hub. Grają z Twojego własnego serwera multimediów.",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.":
      "Numery, które twój dostawca lub serwer (np. Tuliprox albo Dispatcharr) nadaje swoim kanałom, lub twoje własne z Edytora playlist, w przewodniku. Lista bez numerów liczy swoje wiersze.",
  // Settings > Playback > Player app, Open in external player (2026-12-03).
  "Player app": "Aplikacja odtwarzacza",
  "The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android's list. Once one is chosen, the player's options row has an External player button.":
      "Aplikacja, która otwiera strumienie przez Otwórz w zewnętrznym odtwarzaczu (przytrzymaj OK na kanale, filmie lub odcinku): taka na tym urządzeniu, która otwiera linki wideo (zainstaluj VLC, MX Player..., aby ją tu zobaczyć), albo Pytaj za każdym razem, by zobaczyć listę Androida. Gdy jakaś jest wybrana, rząd opcji odtwarzacza ma przycisk Zewnętrzny odtwarzacz.",
  "Ask each time": "Pytaj za każdym razem",
  "Not set": "Nie wybrano",
  "Open in the external player automatically":
      "Otwieraj automatycznie w zewnętrznym odtwarzaczu",
  "Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player's External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV's player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV's own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don't work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.":
      "Wyłączone: w aplikacji odtwarzacza otwierają się tylko wybrane przez ciebie strumienie (Otwórz w zewnętrznym odtwarzaczu po przytrzymaniu OK albo przycisk Zewnętrzny odtwarzacz w odtwarzaczu). Live TV, Filmy i odcinki albo Wszystko: te otwierają się tam same zamiast w odtwarzaczu VesperTV. Podgląd w przewodniku, miniodtwarzacz na ekranie Start, Multiview, zwiastuny, nagrania i chronione (DRM) kanały nadal grają tutaj. Funkcje VesperTV (pauza na żywo, sterowanie catch-up, Multiview, nagrywanie, Źródła, nakładka Data pool) nie działają w innej aplikacji. Filmy i odcinki wznawiają się tam, gdzie skończyłeś, gdy aplikacja przekaże to VesperTV.",
  "Movies & episodes": "Filmy i odcinki",
  "Open in external player": "Otwórz w zewnętrznym odtwarzaczu",
  "Open in {app}": "Otwórz w {app}",
  "Open in another player…": "Otwórz w innym odtwarzaczu…",
  "Play in external player": "Odtwórz w zewnętrznym odtwarzaczu",
  "VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC's Settings > Audio.":
      "VLC: aby zapamiętać miejsce, VLC potrzebuje dostępu do pamięci (Ustawienia Androida > Aplikacje > VLC > Uprawnienia). Brak dźwięku? Włącz cyfrowe wyjście audio (passthrough) w Ustawieniach VLC > Audio.",
  "VesperTV couldn't see where VLC stopped. To keep your place, allow VLC's storage access (Android Settings > Apps > VLC > Permissions).":
      "VesperTV nie widział, gdzie VLC się zatrzymał. Aby zapamiętać miejsce, zezwól VLC na dostęp do pamięci (Ustawienia Androida > Aplikacje > VLC > Uprawnienia).",
  "External player": "Zewnętrzny odtwarzacz",
  "This channel keeps starting over at your provider.":
      "Ten kanał u dostawcy ciągle zaczyna się od nowa.",
  "This channel keeps starting over at your provider. Try another source.":
      "Ten kanał u dostawcy ciągle zaczyna się od nowa. Spróbuj innego źródła.",
  "{app} is not installed any more. Playing in VesperTV.":
      "{app} nie jest już zainstalowana. Odtwarzanie w VesperTV.",
  "{app} can't open this link. Playing in VesperTV.":
      "{app} nie może otworzyć tego linku. Odtwarzanie w VesperTV.",
  "No other app can play this. Playing in VesperTV.":
      "Żadna inna aplikacja nie może tego odtworzyć. Odtwarzanie w VesperTV.",
  "Play with": "Odtwórz za pomocą",
  // Settings > Appearance > Look > Frosted tab bar (phones, 2026-12-03).
  "Frosted tab bar": "Matowy pasek kart",
  "The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.":
      "Paski kart na dole ekranu (główne karty, Media Hub) stają się przezroczystym matowym szkłem: strona przewija się pod nimi, rozmyta. Tylko dla tego profilu.",
  // Settings > Playback > Video player (AetherEngine, iOS / tvOS 18+).
  "Video player": "Odtwarzacz wideo",
  "Automatic: full screen goes on with mpv, on the preview's own stream, and uses AetherEngine (through Apple's own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can't open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie.":
      "Automatycznie: pełny ekran gra dalej w mpv, na tym samym strumieniu co podgląd, i używa AetherEngine (przez odtwarzacz wideo Apple) dla Dolby Vision i HDR, aby telewizor przełączył się w tryb HDR, oraz dla dźwięku Dolby Atmos lub TrueHD zapowiedzianego w tagach lub nazwie, aby Atmos z kanałami wysokości docierał do amplitunera. Kanał lub film, który raz tak grał, od razu otwiera się w AetherEngine. Strumień, którego AetherEngine nie może otworzyć, gra w mpv. AetherEngine: każdy pełny ekran, nigdy nie przełącza się na mpv (także Atmos, którego nic nie zapowiada). mpv: odtwarzacz, który VesperTV miał zawsze. Podgląd, miniodtwarzacz i Multiview zawsze używają mpv. Obowiązuje od następnego kanału lub filmu.",
  "Stream info in Multiview":
      "Informacje o strumieniu w Multiview",
  "Every Multiview screen shows the lines ticked below for its own stream. Multiview's top bar and each screen's OK menu have a Stream info button that turns it on and off.":
      "Każdy ekran Multiview pokazuje zaznaczone poniżej wiersze dla własnego strumienia. Górny pasek Multiview i menu OK każdego ekranu mają przycisk Informacje o strumieniu, który to włącza i wyłącza.",
  "Show stream info":
      "Pokaż informacje o strumieniu",
  "Hide stream info":
      "Ukryj informacje o strumieniu",
  // V-Musik (2026-12-04).
  "Play next":
      "Odtwórz jako następny",
  "Add to queue":
      "Dodaj do kolejki",
  "Start radio":
      "Włącz radio",
  "Remove from Liked songs":
      "Usuń z polubionych utworów",
  "Like":
      "Lubię to",
  "Add to playlist…":
      "Dodaj do playlisty…",
  "Go to album":
      "Przejdź do albumu",
  "Go to artist":
      "Przejdź do wykonawcy",
  "Remove from queue":
      "Usuń z kolejki",
  "Remove from this playlist":
      "Usuń z tej playlisty",
  "{title} plays next":
      "{title} zagra jako następny",
  "Added to the queue":
      "Dodano do kolejki",
  "{title} radio":
      "Radio: {title}",
  "Add to playlist":
      "Dodaj do playlisty",
  "New playlist…":
      "Nowa playlista…",
  "New playlist":
      "Nowa playlista",
  "Added to {name}":
      "Dodano do: {name}",
  "Send the link from your phone":
      "Wyślij link z telefonu",
  "Type the link":
      "Wpisz link",
  "Reading the playlist…":
      "Wczytywanie playlisty…",
  "Finding songs: {done} of {total}":
      "Szukanie utworów: {done} z {total}",
  "{name}: {found} of {total} songs found":
      "{name}: znaleziono {found} z {total} utworów",
  "Playing from":
      "Odtwarzanie z",
  "Shuffle":
      "Losowo",
  "Repeat":
      "Powtarzaj",
  "Repeat all":
      "Powtarzaj wszystko",
  "Repeat this song":
      "Powtarzaj ten utwór",
  "Now playing":
      "Teraz odtwarzane",
  "Lyrics":
      "Tekst",
  "Up next":
      "Następne",
  "Sound":
      "Dźwięk",
  "No lyrics for this song.":
      "Brak tekstu dla tego utworu.",
  "Stops in {minutes} min":
      "Zatrzyma się za {minutes} min",
  "Same loudness for every song":
      "Ta sama głośność każdego utworu",
  "Keep playing similar songs":
      "Odtwarzaj dalej podobne utwory",
  "When an album or playlist ends, a radio of its last song carries on.":
      "Gdy album lub playlista się skończy, grane jest radio z ostatniego utworu.",
  "Stops at the end of this song":
      "Zatrzyma się po tym utworze",
  "Stop the music":
      "Zatrzymaj muzykę",
  "{minutes} minutes":
      "{minutes} minut",
  "End of this song":
      "Koniec tego utworu",
  "Album":
      "Album",
  "Artist":
      "Wykonawca",
  "Length {time}":
      "Długość {time}",
  "Liked songs":
      "Polubione utwory",
  "{name} mix":
      "Mix: {name}",
  "Removed from your library":
      "Usunięto z Twojej biblioteki",
  "Saved to your library":
      "Zapisano w Twojej bibliotece",
  "Rename playlist":
      "Zmień nazwę playlisty",
  "Clear history?":
      "Wyczyścić historię?",
  "Quick picks start over from what you play next.":
      "Szybkie wybory zaczną się od nowa od tego, czego posłuchasz dalej.",
  "Clear history":
      "Wyczyść historię",
  "Songs you like show here. Hold OK on a song (or press and hold it) and pick Like.":
      "Polubione utwory pojawiają się tutaj. Przytrzymaj OK na utworze (lub przytrzymaj go palcem) i wybierz Lubię to.",
  "Songs you play show here.":
      "Słuchane utwory pojawiają się tutaj.",
  "Add songs with Add to playlist… in a song's menu (hold OK on it, or press and hold it).":
      "Dodawaj utwory przez Dodaj do playlisty… w menu utworu (przytrzymaj na nim OK lub przytrzymaj go palcem).",
  "{n} song": "{n} utwór",
  "{n} songs": "{n} utworów",
  "{n} songs#few": "{n} utwory",
  "Top songs":
      "Najpopularniejsze utwory",
  "Mix":
      "Mix",
  "All songs":
      "Wszystkie utwory",
  "Saved":
      "Zapisano",
  "Library":
      "Biblioteka",
  "Songs, albums, artists":
      "Utwory, albumy, wykonawcy",
  "Top results":
      "Najlepsze wyniki",
  "Top result":
      "Najlepszy wynik",
  "Songs":
      "Utwory",
  "Albums":
      "Albumy",
  "Artists":
      "Wykonawcy",
  "Videos":
      "Filmy",
  "Nothing found for \"{query}\".":
      "Nic nie znaleziono dla „{query}”.",
  "{artist} station":
      "Stacja: {artist}",
  "Starting {name}…":
      "Uruchamianie: {name}…",
  "Play a few songs: your quick picks are made from what you listen to.":
      "Posłuchaj kilku utworów: szybkie wybory powstają z tego, czego słuchasz.",
  "Quick picks":
      "Szybkie wybory",
  "Based on what you play":
      "Na podstawie tego, czego słuchasz",
  "Listen again":
      "Posłuchaj ponownie",
  "Your stations":
      "Twoje stacje",
  "Station":
      "Stacja",
  "Forgotten favourites":
      "Zapomniane ulubione",
  "Stations of the artists you play most show here. Or pick a mood below.":
      "Tutaj pojawią się stacje wykonawców, których słuchasz najczęściej. Albo wybierz nastrój poniżej.",
  "Song radios":
      "Radia utworów",
  "From songs you played":
      "Z utworów, których słuchasz",
  "Moods & genres":
      "Nastroje i gatunki",
  "Your music":
      "Twoja muzyka",
  "Your playlists":
      "Twoje playlisty",
  "Saved albums":
      "Zapisane albumy",
  "Saved playlists":
      "Zapisane playlisty",
  "Couldn't play {title}.":
      "Nie udało się odtworzyć: {title}.",
  "3 songs in a row couldn't play, so the music is paused. Check the connection, then press Play.":
      "Nie udało się odtworzyć 3 utworów z rzędu, więc muzyka jest wstrzymana. Sprawdź połączenie i naciśnij Odtwórz.",
  "Hide V-Musik":
      "Ukryj V-Musik",
  "Hides V-Musik (music).":
      "Ukrywa V-Musik (muzykę).",
  // V-Musik (2026-12-04).
  // V-Musik (2026-12-04).
  "About":
      "O artyście",
  "MORE":
      "WIĘCEJ",
  "LESS":
      "MNIEJ",
  "For you":
      "Dla ciebie",
  "Search your library":
      "Szukaj w bibliotece",
  "Artists you follow":
      "Obserwowani wykonawcy",
  // Player > Sleep timer; Settings > TV guide (EPG) > Guide times.
  "Sleep timer": "Wyłącznik czasowy",
  "Timer off": "Wyłączony",
  "{n} minutes": "{n} minut",
  "End of this programme ({time})": "Koniec tego programu ({time})",
  "Sleep": "Uśpienie",
  "Sleep · {n} min": "Uśpienie · {n} min",
  "Still watching?": "Nadal oglądasz?",
  "The sleep timer stops playback in a minute.":
      "Wyłącznik czasowy zatrzyma odtwarzanie za minutę.",
  "Keep watching ({n} more minutes)": "Oglądaj dalej (jeszcze {n} minut)",
  "Stop now": "Zatrzymaj teraz",
  "Guide time": "Czas przewodnika",
  "Guide times": "Czasy przewodnika",
  "If every programme of a guide starts too early or too late, move that guide's times here.":
      "Jeśli wszystkie programy z przewodnika zaczynają się za wcześnie lub za późno, przesuń tutaj jego godziny.",
  "Guide time saved. Updating the guide…":
      "Zapisano czas przewodnika. Aktualizacja przewodnika…",
  "Guide's own times": "Oryginalne godziny przewodnika",
  "{h} h": "{h} godz.",
  // Hold OK on a group > Lock with PIN (groups locked with the parental PIN).
  "Lock again now": "Zablokuj ponownie teraz",
  "Remove the PIN lock": "Usuń blokadę PIN-em",
  "The PIN lock is off for {group}.":
      "Blokada PIN-em dla {group} jest wyłączona.",
  "{group} is locked with the PIN. Its channels show again once the PIN opens it.":
      "{group} jest zablokowana PIN-em. Jej kanały pojawią się ponownie, gdy PIN ją otworzy.",
  "This group is locked with the PIN.": "Ta grupa jest zablokowana PIN-em.",
  "Select the group to enter the PIN.": "Wybierz grupę, aby wpisać PIN.",
  "Locked with the PIN": "Zablokowana PIN-em",
  "This channel is in a group locked with the PIN. Open the group with the PIN to watch it.":
      "Ten kanał należy do grupy zablokowanej PIN-em. Otwórz grupę PIN-em, aby go oglądać.",
  "Groups opened with the PIN lock again at the same time.":
      "Grupy otwarte PIN-em blokują się ponownie w tym samym czasie.",
  // Sports Trak > a finished game > Highlights.
  "Highlights": "Skróty",
  "Condensed game": "Skrócony mecz",
  "Recap": "Podsumowanie",
  "Goal": "Gol",
  "Looking for highlights…": "Szukanie skrótów…",
  "No highlights yet. The leagues usually post them within a few hours after the game.":
      "Jeszcze nie ma skrótów. Ligi zwykle publikują je w ciągu kilku godzin po meczu.",
  "This video could not be opened.": "Nie udało się otworzyć tego filmu.",
  // Settings > Playlist Manager > a playlist > DNS.
  "DNS": "DNS",
  "System": "System",
  "DNS for this provider": "DNS dla tego dostawcy",
  "System: your internet provider's DNS, and Cloudflare / Google when it can't find this provider. Cloudflare or Google: always theirs, for a provider your internet provider blocks. For this provider's lists, guides and channels, on this device only. Applies from the next channel.":
      "System: DNS twojego dostawcy internetu, a gdy nie znajdzie tego dostawcy, Cloudflare / Google. Cloudflare lub Google: zawsze ich DNS, dla dostawcy blokowanego przez twojego dostawcę internetu. Dla list, przewodników i kanałów tego dostawcy, tylko na tym urządzeniu. Działa od następnego kanału.",
  // Settings > Playlist Manager > a playlist > User agent (2026-12-07).
  "User agent": "Agent użytkownika",
  "User agent for this provider": "Agent użytkownika dla tego dostawcy",
  "Sends: {agent}": "Wysyła: {agent}",
  "Edit…": "Edytuj…",
  "What this playlist's list, guide and channels tell the provider they are. Some providers only play, or only play without ads, in apps they know. A channel's own user agent from the playlist still wins. Applies from the next channel.":
      "Za co lista, przewodnik i kanały tej playlisty podają się u dostawcy. Niektórzy dostawcy odtwarzają, lub odtwarzają bez reklam, tylko w aplikacjach, które znają. Własny agent użytkownika kanału z playlisty nadal ma pierwszeństwo. Działa od następnego kanału.",
  "Logos only": "Tylko logo",
  "The guide shows each channel's logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name.":
      "Przewodnik pokazuje logo każdego kanału bez jego nazwy, większe, w węższej kolumnie, która zostawia więcej miejsca na programy. Kanał bez logo zachowuje swoją nazwę.",
  // Settings > Appearance > Live TV > Channel name width; Release notes.
  "Channel name width": "Szerokość nazw kanałów",
  "How wide the Timeline's channel column is. Wider fits long channel names; the programmes get less room.":
      "Jak szeroka jest kolumna kanałów w Timeline. Szersza mieści długie nazwy kanałów; programy mają mniej miejsca.",
  "Wide": "Szeroka",
  "Wider": "Szersza",
  "Up: read all the notes": "W górę: przeczytaj wszystkie informacje",
  "Release notes": "Informacje o wersji",
  "What changed in each version": "Co zmieniło się w każdej wersji",
  "Test build {version}": "Wersja testowa {version}",
  "Installed": "Zainstalowana",
  "No release notes found.": "Nie znaleziono informacji o wersji.",
  // WireGuard per playlist (2026-12-04).
  "A key in the WireGuard file is not valid.":
      "Klucz w pliku WireGuard jest nieprawidłowy.",
  "A playlist through a WireGuard tunnel (VPN), on this device only":
      "Playlista przez tunel WireGuard (VPN), tylko na tym urządzeniu",
  "Connected: the WireGuard server answers.":
      "Połączono: serwer WireGuard odpowiada.",
  "Couldn't download the WireGuard file ({error}).":
      "Nie udało się pobrać pliku WireGuard ({error}).",
  "Couldn't find the WireGuard server's address.":
      "Nie udało się znaleźć adresu serwera WireGuard.",
  "Couldn't read this file.":
      "Nie udało się odczytać tego pliku.",
  "No WireGuard tunnels on this device yet.":
      "Na tym urządzeniu nie ma jeszcze tuneli WireGuard.",
  "No playlist uses it yet":
      "Żadna playlista go jeszcze nie używa",
  "OK on a tunnel: test, rename or remove it. A playlist picks its tunnel in Settings > Playlist Manager.":
      "OK na tunelu: przetestuj go, zmień nazwę lub usuń. Playlista wybiera swój tunel w Ustawienia > Menedżer playlist.",
  "Pick a file":
      "Wybierz plik",
  "Play without WireGuard":
      "Odtwórz bez WireGuard",
  "Play without WireGuard?":
      "Odtworzyć bez WireGuard?",
  "Keep the V-Musik server reachable":
      "Utrzymaj dostępność serwera V-Musik",
  "This box turns its network off in standby, so phones and Apple TVs can't reach the V-Musik server then. To keep it on, choose Increased energy in the box's energy modes.":
      "Ten box wyłącza sieć w trybie czuwania, więc telefony i Apple TV nie mają wtedy dostępu do serwera V-Musik. Aby sieć została włączona, wybierz „Zwiększona energia” w trybach energii boxa.",
  "A Fire TV can stop answering while it sleeps, so phones and Apple TVs may lose the V-Musik server until it wakes up.":
      "Fire TV może przestać odpowiadać podczas uśpienia, więc telefony i Apple TV mogą utracić serwer V-Musik do czasu jego wybudzenia.",
  "Open energy modes":
      "Otwórz tryby energii",
  "Send a playlist's lists, guides and channels through a WireGuard tunnel: the .conf file from your VPN provider or your own WireGuard server. Nothing else on this device goes through it, and no VPN permission is asked. Kept on this device only: import it on each device.":
      "Przepuść ładowanie, przewodniki i kanały playlisty przez tunel WireGuard: plik .conf od twojego dostawcy VPN albo z twojego własnego serwera WireGuard. Nic innego na tym urządzeniu przez niego nie przechodzi i nie jest potrzebne uprawnienie VPN. Zapisany tylko na tym urządzeniu: zaimportuj go na każdym urządzeniu.",
  "Test the tunnel":
      "Przetestuj tunel",
  "The WireGuard file has no Address.":
      "Plik WireGuard nie ma Address.",
  "The WireGuard file has no AllowedIPs.":
      "Plik WireGuard nie ma AllowedIPs.",
  "The WireGuard file has no [Peer] with an Endpoint.":
      "Plik WireGuard nie ma [Peer] z Endpoint.",
  "The WireGuard file's Endpoint should look like server:51820.":
      "Endpoint w pliku WireGuard powinien wyglądać jak serwer:51820.",
  "The WireGuard server didn't answer: check the file and this device's internet.":
      "Serwer WireGuard nie odpowiedział: sprawdź plik i internet tego urządzenia.",
  "The WireGuard tunnel didn't start: {reason}":
      "Tunel WireGuard się nie uruchomił: {reason}",
  "The WireGuard tunnel stopped.":
      "Tunel WireGuard się zatrzymał.",
  "The tunnel is up, but this playlist's server didn't answer through it.":
      "Tunel działa, ale serwer tej playlisty nie odpowiedział przez niego.",
  "This is not a WireGuard file: it has no [Interface] with a PrivateKey.":
      "To nie jest plik WireGuard: nie ma [Interface] z PrivateKey.",
  "This playlist's lists, guides and channels go through the tunnel, on this device only; its DNS is the tunnel's. Applies from the next channel.":
      "Ładowanie, przewodniki i kanały tej playlisty idą przez tunel, tylko na tym urządzeniu; jej DNS to DNS tunelu. Działa od następnego kanału.",
  "Used by {names}":
      "Używany przez: {names}",
  "WireGuard":
      "WireGuard",
  "WireGuard file or a link to it":
      "Plik WireGuard lub link do niego",
  "WireGuard isn't in this build of VesperTV.":
      "WireGuard nie jest dostępny w tej wersji VesperTV.",
  "WireGuard tunnel":
      "Tunel WireGuard",
  "WireGuard tunnels…":
      "Tunele WireGuard…",
  "Without it, this channel connects straight to the provider and your internet provider can see it. VesperTV asks again once the tunnel answers.":
      "Bez niego ten kanał łączy się bezpośrednio z dostawcą, a twój dostawca internetu może to zobaczyć. VesperTV zapyta ponownie, gdy tunel odpowie.",
  "Your tunnels":
      "Twoje tunele",
  "{name} imported. Pick it for a playlist in Playlist Manager.":
      "Zaimportowano {name}. Wybierz go dla playlisty w Menedżerze playlist.",
  "{n} playlists use it: they go back to their usual connection.":
      "Używa go playlist: {n}. Wracają do zwykłego połączenia.",
  "No tunnel":
      "Bez tunelu",
  "Scan this code with your phone camera on the same Wi-Fi, then paste or pick the WireGuard file there. It comes straight to this TV over your Wi-Fi, for you to check and import.":
      "Zeskanuj ten kod aparatem telefonu w tej samej sieci Wi-Fi, a potem wklej lub wybierz tam plik WireGuard. Trafi on przez twoje Wi-Fi prosto na ten telewizor, żebyś mógł go sprawdzić i zaimportować.",
  // V-Musik settings: the YouTube Music account, merged bars (2026-12-05).
  "Google didn't sign you in. Try again.":
      "Google cię nie zalogowało. Spróbuj ponownie.",
  "Signed in as {name}.":
      "Zalogowano jako {name}.",
  "This device has no Wi-Fi address, so a phone can't reach it.":
      "To urządzenie nie ma adresu Wi-Fi, więc telefon nie może się z nim połączyć.",
  "V-Musik settings":
      "Ustawienia V-Musik",
  "Merge the bars when scrolling":
      "Łącz paski podczas przewijania",
  "Like Square: scrolled down, the player and the tabs become one bar. Its Home button brings the tabs back; the top of the page shows both again.":
      "Jak w Square: po przewinięciu w dół odtwarzacz i karty stają się jednym paskiem. Jego przycisk Start przywraca karty; na górze strony znów widać oba.",
  "Scan this with an Android phone that has VesperTV, on the same Wi-Fi as this TV. Sign in to Google there: the sign-in comes straight here.":
      "Zeskanuj to telefonem Android, na którym jest VesperTV, w tym samym Wi-Fi co ten TV. Zaloguj się tam do Google: logowanie trafi prosto tutaj.",
  "On an iPhone, use Sign in on this TV.":
      "Na iPhonie użyj Zaloguj się na tym TV.",
  "The sign-in stays on this device, for this profile only. It never goes into sync, backups, Transfer or Send log, and never to VesperTV.":
      "Logowanie zostaje na tym urządzeniu, tylko dla tego profilu. Nigdy nie trafia do synchronizacji, kopii zapasowych, Przenoszenia ani Wyślij log i nigdy do VesperTV.",
  "Sign out":
      "Wyloguj się",
  "Sign in on this TV":
      "Zaloguj się na tym TV",
  "Sign in with Google":
      "Zaloguj się przez Google",
  "The TV didn't take it. Open Use your phone on the TV again and scan its new QR.":
      "TV tego nie przyjął. Otwórz ponownie Użyj telefonu na TV i zeskanuj jego nowy QR.",
  "Couldn't reach {tv}. Is this phone on the same Wi-Fi?":
      "Nie można połączyć się z {tv}. Czy ten telefon jest w tym samym Wi-Fi?",
  "Done: {name} is signed in on {tv}.":
      "Gotowe: zalogowano {name} na {tv}.",
  "Your Google sign-in goes straight to the TV over your Wi-Fi. This phone keeps nothing.":
      "Twoje logowanie do Google trafia prosto do TV przez Twoje Wi-Fi. Ten telefon niczego nie zachowuje.",
  "This device can't show Google's sign-in page.":
      "To urządzenie nie może wyświetlić strony logowania Google.",
  "Sending to {tv}…":
      "Wysyłanie do {tv}…",
  "Open VesperTV on this phone and sign in with Google there. The sign-in goes straight to the TV over your Wi-Fi.":
      "Otwórz VesperTV na tym telefonie i zaloguj się tam do Google. Logowanie trafia prosto do TV przez Twoje Wi-Fi.",
  "Open VesperTV":
      "Otwórz VesperTV",
  "VesperTV isn't on this phone. Install it, or use Sign in on this TV.":
      "VesperTV nie ma na tym telefonie. Zainstaluj go albo użyj Zaloguj się na tym TV.",
  // Startup > Open on: V-Musik (2026-12-05).
  "No channel plays at start: music and live TV never play together.":
      "Przy starcie nie gra żaden kanał: muzyka i Live TV nigdy nie grają jednocześnie.",
  // V-Musik: Import from Spotify, Open VesperTV on V-Musik (2026-12-05).
  "Open VesperTV on V-Musik":
      "Otwórz VesperTV w V-Musik",
  "This device only (never synced). No channel plays at start.":
      "Tylko to urządzenie (nigdy nie jest synchronizowane). Przy uruchomieniu nie gra żaden kanał.",
  "One playlist or album":
      "Jedna playlista lub album",
  "A public playlist's or album's link.":
      "Link do publicznej playlisty lub albumu.",
  "This device can't open a file picker.":
      "To urządzenie nie może otworzyć selektora plików.",
  "2. Bring the file here":
      "2. Przynieś plik tutaj",
  "Send it from my phone":
      "Wyślij z mojego telefonu",
  "Choose the file":
      "Wybierz plik",
  "In the file:":
      "W pliku:",
  "Liked Songs ({n})":
      "Polubione utwory ({n})",
  "Playlists ({n})":
      "Playlisty ({n})",
  "Saved albums ({n})":
      "Zapisane albumy ({n})",
  "Artists you follow ({n})":
      "Obserwowani wykonawcy ({n})",
  "Finding your albums and artists: {n} of {total}":
      "Szukanie Twoich albumów i wykonawców: {n} z {total}",
  "Saving to your library…":
      "Zapisywanie w Twojej bibliotece…",
  "You can leave this page: it carries on while VesperTV is open.":
      "Możesz opuścić tę stronę: import trwa, dopóki VesperTV jest otwarty.",
  "Stop (nothing is added)":
      "Stop (nic nie zostanie dodane)",
  "Added: {liked} liked songs, {playlists} playlists, {saved} albums and artists.":
      "Dodano: {liked} polubionych utworów, {playlists} playlist, {saved} albumów i wykonawców.",
  "Import another file":
      "Importuj inny plik",
  "…and {n} more.":
      "…i {n} więcej.",
  "3. Open Library":
      "3. Otwórz Bibliotekę",
  "Sending…":
      "Wysyłanie…",
  "Sent. Carry on on the TV.":
      "Wysłano. Kontynuuj na telewizorze.",
  "It didn't arrive. Is this phone on the same Wi-Fi?":
      "Nie dotarło. Czy ten telefon jest w tej samej sieci Wi-Fi?",
  // Settings > Appearance > Tabs > Favourites (2026-12-05).
  "Adds a tab with your favourite movies and shows.":
      "Dodaje kartę z ulubionymi filmami i serialami.",
  "Favourites tab": "Karta Ulubione",
  // Sports Trak > Highlights page (2026-12-05).
  "Last 3 days": "Ostatnie 3 dni",
  "Last 7 days": "Ostatnie 7 dni",
  "Last 30 days": "Ostatnie 30 dni",
  "This season": "Ten sezon",
  "Team": "Drużyna",
  "All teams": "Wszystkie drużyny",
  "No finished games on these days.": "Brak zakończonych meczów w tych dniach.",
  "1 video": "1 film",
  "{n} videos": "Filmy: {n}",
  "No videos yet": "Jeszcze nie ma filmów",
  "OK: the videos": "OK: filmy",
  "OK: the videos · Hold OK: the game menu": "OK: filmy · Przytrzymaj OK: menu meczu",
  "An AI app wants to make the V-Musik playlist \"{name}\" with {count} songs.":
      "Aplikacja AI chce utworzyć playlistę V-Musik „{name}” z {count} utworami.",
  "An AI app wants to add {count} songs to the V-Musik playlist \"{name}\".":
      "Aplikacja AI chce dodać {count} utworów do playlisty V-Musik „{name}”.",
  "An AI app wants to save {count} albums and artists to your V-Musik library.":
      "Aplikacja AI chce zapisać {count} albumów i wykonawców w Twojej Bibliotece V-Musik.",
  "An AI app wants to remove {count} albums and artists from your V-Musik library.":
      "Aplikacja AI chce usunąć {count} albumów i wykonawców z Twojej Biblioteki V-Musik.",
  "Optional: your own Quick picks, playlists and library":
      "Opcjonalnie: Twoje Szybkie wybory, playlisty i biblioteka",
  "Sound, equalizer and what plays next":
      "Dźwięk, korektor i co zagra dalej",
  "Glass, the bars and Now playing":
      "Szkło, paski i Teraz odtwarzane",
  "What V-Musik keeps, and cleaning up":
      "Co V-Musik przechowuje i porządkowanie",
  "App":
      "Aplikacja",
  "Startup and language":
      "Uruchamianie i język",
  "Equalizer, output and quality":
      "Korektor, wyjście i jakość",
  "Listening":
      "Słuchanie",
  "What plays when a list ends":
      "Co gra, gdy lista się skończy",
  "What VesperTV opens on":
      "Od czego zaczyna VesperTV",
  "V-Musik speaks VesperTV's language ({language}). Change it in VesperTV's Settings.":
      "V-Musik używa języka VesperTV ({language}). Zmienisz go w ustawieniach VesperTV.",
  "Glass":
      "Szkło",
  "The mini player and the tab bar":
      "Miniodtwarzacz i pasek kart",
  "Frost":
      "Mrożenie",
  "See-through: the page shows through, blurred. Off: solid glass, lighter on the phone.":
      "Przezroczyste: strona prześwituje, rozmyta. Wyłączone: pełne szkło, lżejsze dla telefonu.",
  "Frost amount":
      "Siła mrożenia",
  "Tint":
      "Odcień",
  "Light along the edge":
      "Światło na krawędzi",
  "A bright rim and a sheen on the glass.":
      "Jasna obwódka i połysk na szkle.",
  "Back to the first look":
      "Wróć do pierwotnego stylu",
  "Bars":
      "Paski",
  "The mini player and the tabs while scrolling":
      "Miniodtwarzacz i karty podczas przewijania",
  "The background behind the song":
      "Tło za utworem",
  "Background":
      "Tło",
  "The cover's colours":
      "Kolory okładki",
  "Lighter":
      "Jaśniejsze",
  "Black":
      "Czarne",
  "Covers cleared. They download again when they show.":
      "Okładki usunięte. Pobiorą się ponownie, gdy będą potrzebne.",
  "Clear listening history?":
      "Wyczyścić historię słuchania?",
  "Quick picks start over from what you play next. Your liked songs and playlists stay.":
      "Szybkie wybory zaczną się od nowa od tego, czego posłuchasz dalej. Polubione utwory i playlisty zostają.",
  "Listening history cleared.":
      "Historia słuchania wyczyszczona.",
  "Covers":
      "Okładki",
  "Library: {liked} liked songs, {playlists} playlists":
      "Biblioteka: {liked} polubionych utworów, {playlists} playlist",
  "Listening history: {n} plays":
      "Historia słuchania: {n} odtworzeń",
  "Queue":
      "Kolejka",
  "Cleaning up":
      "Porządkowanie",
  "Covers and listening history":
      "Okładki i historia słuchania",
  "Clear covers":
      "Wyczyść okładki",
  "They download again when they show.":
      "Pobiorą się ponownie, gdy będą potrzebne.",
  "Clear listening history":
      "Wyczyść historię słuchania",
  "Quick picks start over. Your library stays.":
      "Szybkie wybory zaczną się od nowa. Biblioteka zostaje.",
  "One per line: English":
      "pl",
  "Equalizer":
      "Korektor",
  "Turned off":
      "Wyłączony",
  "Custom":
      "Niestandardowy",
  "Preamp":
      "Przedwzm.",
  "Reset to flat":
      "Wyzeruj wszystko",
  "Save as preset":
      "Zapisz jako zestaw",
  "Saved as {name}":
      "Zapisano jako {name}",
  "Delete preset":
      "Usuń zestaw",
  "Delete the preset {name}?":
      "Usunąć zestaw {name}?",
  "Touch and drag the bands":
      "Dotknij i przeciągnij pasma",
  "Left / Right picks a band, Up / Down moves it":
      "W lewo / w prawo wybiera pasmo, w górę / w dół je zmienia",
  "Flat":
      "Płaski",
  "Bass boost":
      "Wzmocnienie basów",
  "Bass reducer":
      "Redukcja basów",
  "Treble boost":
      "Wzmocnienie sopranów",
  "Treble reducer":
      "Redukcja sopranów",
  "Vocal":
      "Wokal",
  "Spoken word":
      "Mowa",
  "Loudness":
      "Loudness",
  "Rock":
      "Rock",
  "Pop":
      "Pop",
  "Hip-hop":
      "Hip-hop",
  "Electronic":
      "Elektroniczna",
  "Classical":
      "Klasyczna",
  "Jazz":
      "Jazz",
  "Acoustic":
      "Akustyczna",
  "Output":
      "Wyjście",
  "The system's choice":
      "Wybór systemu",
  "Not connected":
      "Niepołączone",
  "Not connected: the system's choice plays until it's back":
      "Niepołączone: do jego powrotu gra wybór systemu",
  "Phone speaker":
      "Głośnik telefonu",
  "Built-in speaker":
      "Wbudowany głośnik",
  "Wired headphones":
      "Słuchawki przewodowe",
  "Bluetooth":
      "Bluetooth",
  "Hearing aid":
      "Aparat słuchowy",
  "USB audio":
      "Dźwięk USB",
  "HDMI":
      "HDMI",
  "HDMI ARC (soundbar or receiver)":
      "HDMI ARC (soundbar lub amplituner)",
  "Optical / digital out":
      "Wyjście optyczne / cyfrowe",
  "Line out":
      "Wyjście liniowe",
  "Dock":
      "Stacja dokująca",
  "High":
      "Wysoka",
  "Data saver":
      "Oszczędzanie danych",
  "AAC, about 130 kbit/s":
      "AAC, około 130 kbit/s",
  "HE-AAC, about 50 kbit/s: less than half the data":
      "HE-AAC, około 50 kbit/s: mniej niż połowa danych",
  "Sound quality":
      "Jakość dźwięku",
  "Watch the video":
      "Oglądaj teledysk",
  "Couldn't play the video.":
      "Nie udało się odtworzyć teledysku.",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "V-Musik server is on":
      "Serwer V-Musik jest włączony",
  "Phones and Apple TVs can play V-Musik from this device.":
      "Telefony i Apple TV mogą odtwarzać V-Musik z tego urządzenia.",
  "V-Musik server":
      "Serwer V-Musik",
  "Devices signed in with the old password have to sign in again.":
      "Urządzenia zalogowane starym hasłem muszą zalogować się ponownie.",
  "Share V-Musik":
      "Udostępnij V-Musik",
  "On":
      "Włączone",
  "Use this device as a V-Musik server":
      "Użyj tego urządzenia jako serwera V-Musik",
  "VesperTV on an iPhone, iPad or Apple TV plays V-Musik from this device.":
      "VesperTV na iPhonie, iPadzie lub Apple TV odtwarza V-Musik z tego urządzenia.",
  "Keep this device on and VesperTV open: Back keeps the server running, Exit VesperTV stops it.":
      "Zostaw to urządzenie włączone, a VesperTV otwarte: Wstecz zostawia serwer uruchomiony, a Wyjdź z VesperTV go zatrzymuje.",
  "Your login":
      "Twój login",
  "For the profile in use. Each profile has its own.":
      "Dla używanego profilu. Każdy profil ma własny.",
  "Away from home (Tailscale)":
      "Poza domem (Tailscale)",
  "User":
      "Użytkownik",
  "Signed in":
      "Zalogowane urządzenia",
  "A device":
      "Urządzenie",
  "New password":
      "Nowe hasło",
  "How to":
      "Jak to zrobić",
  "On the iPhone, iPad or Apple TV":
      "Na iPhonie, iPadzie lub Apple TV",
  "On the iPhone, iPad or Apple TV: VesperTV > Settings > Media Hub sources > Media servers > Jellyfin, Emby or Plex. Type the address, your profile name and this password. The V-Musik tab then appears.":
      "Na iPhonie, iPadzie lub Apple TV: VesperTV > Ustawienia > Źródła Media Hub > Serwery multimediów > Jellyfin, Emby lub Plex. Wpisz adres, nazwę swojego profilu i to hasło. Wtedy pojawi się karta V-Musik.",
  "Away from home (the car, the gym): install Tailscale on this device and on the iPhone, sign in to the same account, then use the Tailscale address.":
      "Poza domem (w samochodzie, na siłowni): zainstaluj Tailscale na tym urządzeniu i na iPhonie, zaloguj się na to samo konto, a potem użyj adresu Tailscale.",
  "The server couldn't start: port {port} is in use.":
      "Nie udało się uruchomić serwera: port {port} jest zajęty.",
  "Play this V-Musik on an iPhone, iPad or Apple TV":
      "Odtwarzaj ten V-Musik na iPhonie, iPadzie lub Apple TV",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "The V-Musik server signed this device out. Add it again in Media Hub with its new password.":
      "Serwer V-Musik wylogował to urządzenie. Dodaj je ponownie w Media Hub z nowym hasłem.",
  "The V-Musik server didn't answer. Check that it's on and reachable, then try again.":
      "Serwer V-Musik nie odpowiedział. Sprawdź, czy jest włączony i dostępny, a następnie spróbuj ponownie.",
  "Turns loud songs down to the same level.":
      "Ścisza głośne utwory do tego samego poziomu.",
  "From your V-Musik server.":
      "Z Twojego serwera V-Musik.",
  "V-Musik downloads no songs: they play from your V-Musik server.":
      "V-Musik nie pobiera utworów: odtwarzają się z Twojego serwera V-Musik.",
  "Playlists from your account":
      "Playlisty z Twojego konta",
  "Albums from your account":
      "Albumy z Twojego konta",
  "The V-Musik server didn't answer. Try again.":
      "Serwer V-Musik nie odpowiedział. Spróbuj ponownie.",
  "This is a V-Musik server: V-Musik is already in this device's tabs.":
      "To jest serwer V-Musik: V-Musik jest już w kartach tego urządzenia.",
  "Removes the V-Musik tab (music from your V-Musik server).":
      "Usuwa kartę V-Musik (muzyka z Twojego serwera V-Musik).",
  "Sound, look and storage":
      "Dźwięk, wygląd i pamięć",
  // Settings > Interface > Search from the TV home screen (2026-12-07).
  "Search from the TV home screen": "Szukaj z ekranu głównego TV",
  "The TV's own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners' apps.":
      "Wyszukiwarka telewizora znajduje Twoje kanały, filmy i seriale i otwiera je w VesperTV. Ukryte kanały i grupy, grupy zablokowane PIN-em i grupy dla dorosłych nigdy się tam nie pojawiają. Tylko ekrany główne Android TV: wyszukiwarka Google TV i Fire TV pokazuje tylko aplikacje ich partnerów.",
  // Moved out of the Streams map (2026-12-07): App Store builds never read it.
  // Dispatcharr DVR (2026-12-03)
  "Dispatcharr records it, even with this box off.":
      "Dispatcharr go nagra, nawet gdy to urządzenie jest wyłączone.",
  "Record every episode on the server":
      "Nagrywaj każdy odcinek na serwerze",
  "New episodes only":
      "Tylko nowe odcinki",
  "Only the ones the guide marks as new":
      "Tylko te, które przewodnik oznacza jako nowe",
  "The server records every episode of {title}.":
      "Serwer nagra każdy odcinek {title}.",
  "The server records the new episodes of {title}.":
      "Serwer nagra nowe odcinki {title}.",
  "Dispatcharr has no guide for this channel, so it can't find the episodes.":
      "Dispatcharr nie ma przewodnika dla tego kanału, więc nie może znaleźć odcinków.",
  "On the Dispatcharr server":
      "Na serwerze Dispatcharr",
  "Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.":
      "Na serwerze Dispatcharr jeszcze nic nie ma. Przytrzymaj OK na kanale na żywo i wybierz Nagraj na serwerze.",
  "A recording on the Dispatcharr server is ready.":
      "Nagranie na serwerze Dispatcharr jest gotowe.",
  "A recording on the Dispatcharr server stopped early. What it recorded is in Recordings.":
      "Nagranie na serwerze Dispatcharr zatrzymało się przed końcem. To, co nagrało, jest w Nagraniach.",
  "A recording on the Dispatcharr server failed.":
      "Nagranie na serwerze Dispatcharr nie powiodło się.",
  // Dispatcharr weekly recording + DVR Access (2026-12-03)
  "For 1 month":
      "Przez 1 miesiąc",
  "For 3 months":
      "Przez 3 miesiące",
  "For 6 months":
      "Przez 6 miesięcy",
  "Until {date}":
      "Do {date}",
  "The server records {title} every {day} at {time} until {date}.":
      "Serwer będzie nagrywał {title} w każdy {day} o {time} do {date}.",
  "The server's clock doesn't match this device's, so a weekly recording would start at the wrong time.":
      "Zegar serwera nie zgadza się z zegarem tego urządzenia, więc cotygodniowe nagranie zaczęłoby się o złej godzinie.",
  "Recording on the Dispatcharr server needs DVR Access: Manage. Ask your Dispatcharr admin.":
      "Nagrywanie na serwerze Dispatcharr wymaga „DVR Access: Manage”. Poproś administratora swojego Dispatcharr.",
  // TV guide: Every hour + the Updating cue (2026-12-03).
  "Updating TV guide…": "Aktualizowanie przewodnika TV…",
  "Updating TV guide… {n} of {total}":
      "Aktualizowanie przewodnika TV… {n} z {total}",
  "Loading guide…": "Wczytywanie przewodnika…",
  "Each update downloads and reads the whole guide again, so every hour uses more of the box. On a slow box, pick 3 hours or more. While VesperTV is closed, the guide updates every 3 hours at most.":
      "Każda aktualizacja pobiera i wczytuje cały przewodnik od nowa, więc co godzinę bardziej obciąża urządzenie. Na wolnym urządzeniu wybierz 3 godziny lub więcej. Gdy VesperTV jest zamknięty, przewodnik aktualizuje się najwyżej co 3 godziny.",
  // Play on TV (2026-12-07).
  "Play on TV": "Odtwórz na telewizorze",
  "Looking for TVs…": "Szukanie telewizorów…",
  "No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.":
      "Nie znaleziono telewizora. Otwórz VesperTV na telewizorze, w tej samej sieci Wi-Fi lub połączonym przez Synchronizację.",
  "Same Wi-Fi": "Ta sama sieć Wi-Fi",
  "Through Sync": "Przez Synchronizację",
  "Not open now": "Teraz nie jest otwarty",
  "Playing on {tv}": "Odtwarzanie na: {tv}",
  "VesperTV isn't open on {tv}": "VesperTV nie jest otwarty na: {tv}",
  "{tv} doesn't have this": "{tv} tego nie ma",
  "{tv} asks for the PIN": "{tv} prosi o PIN",
  "{tv} said no": "{tv} odmówił",
  "Press OK on {tv} to allow this phone":
      "Naciśnij OK na: {tv}, aby zezwolić temu telefonowi",
  "Couldn't reach {tv}": "Nie można połączyć z: {tv}",
  "Couldn't play on {tv}": "Nie można odtworzyć na: {tv}",
  "Allow {phone} to play on this TV?":
      "Zezwolić telefonowi {phone} na odtwarzanie na tym telewizorze?",
  "Allow": "Zezwól",
  "Don't allow": "Nie zezwalaj",
  "From {phone}: {title}": "Od {phone}: {title}",
  "{phone} sent {title}: not on this TV":
      "{phone} wysłał: {title} – brak na tym telewizorze",
  "Phones can send what to play here": "Telefony mogą wysyłać, co tu odtworzyć",
  "A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.":
      "Telefon z VesperTV w tej samej sieci Wi-Fi pyta raz: OK na tym ekranie zezwala. Twoje urządzenia połączone przez Synchronizację działają z każdego miejsca. Tylko gdy VesperTV jest otwarty.",
  "Forget allowed phones": "Zapomnij dozwolone telefony",
  "Each phone asks again next time":
      "Każdy telefon zapyta ponownie następnym razem",
  // Multiview 9 screens (2026-12-07).
  "9 screens":
      "9 ekranów",
  "9 screens means 9 video decoders and 9 connections to your providers at once: your playlists must allow that many (see Max connections in Playlist Manager).\n\nChannels in 720p or 1080p work best. A weaker box may not keep up: screens can stutter, and some take a moment to reconnect.":
      "9 ekranów to 9 dekoderów wideo i 9 połączeń z dostawcami naraz: twoje playlisty muszą na tyle pozwalać (zobacz Maks. połączeń w Menedżerze playlist).\n\nNajlepiej działają kanały 720p lub 1080p. Słabsze urządzenie może nie nadążać: ekrany mogą się zacinać, a niektóre chwilę łączą się ponownie.",
  "No video decoder left for this screen. Close a screen, or pick a 720p channel.":
      "Brak wolnego dekodera wideo dla tego ekranu. Zamknij jeden ekran lub wybierz kanał 720p.",
  "This screen couldn't play. Press OK for Reload or Change channel.":
      "Ten ekran nie mógł odtworzyć. Naciśnij OK, aby Odświeżyć lub Zmienić kanał.",
  "Only 4 screens fit this layout: the others were closed.":
      "W tym układzie mieszczą się tylko 4 ekrany: pozostałe zostały zamknięte.",
  // V-Musik server: Second address (Media Hub sources).
  "Second address": "Drugi adres",
  "Used when the first address doesn't answer, like the box's Tailscale address away from home. The box adds it by itself when it can.": "Używany, gdy pierwszy adres nie odpowiada, np. adres Tailscale dekodera poza domem. Dekoder dodaje go sam, gdy może.",
  "That isn't a server address.": "To nie jest adres serwera.",
  "{tv} can't play music": "{tv} nie odtwarza muzyki",
  "Can't play music": "Nie odtwarza muzyki",
  "Update VesperTV on this TV": "Zaktualizuj VesperTV na tym telewizorze",
  'Pick a profile on the TV first, then try again.':
      'Najpierw wybierz profil na telewizorze, potem spróbuj ponownie.',
  '{phone} wants to play something. Pick a profile first.':
      '{phone} chce coś odtworzyć. Najpierw wybierz profil.',
  // Programme pictures from TMDB (2026-12-07).
  "Programme pictures from TMDB": "Obrazy programów z TMDB",
  "The preview box shows the programme's picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme's exact title.":
      "Okno podglądu pokazuje obraz programu zamiast logo kanału, gdy nic nie jest odtwarzane, podobnie nagrania na serwerze Dispatcharr. Wyszukiwane twoim kluczem TMDB, po dokładnym tytule programu.",
  'One row': 'Jeden rząd',
  'Playlists and Media Hub apart': 'Playlisty i Media Hub osobno',
  "Your playlists' movies and shows and the Media Hub's together in one row, or in two rows you can move or hide on their own. Just for this profile.":
      'Filmy i seriale z Twoich playlist i z Media Hub razem w jednym rzędzie albo w dwóch rzędach, które możesz osobno przenosić lub ukrywać. Tylko dla tego profilu.',
  'Best match': 'Najlepsze dopasowanie',
  'Newest first': 'Najnowsze',
  'Oldest first': 'Najstarsze',
  // V-Musik settings > App > Music only (2026-12-09).
  "Music only":
      "Tylko muzyka",
  "VesperTV opens on V-Musik alone: no live TV, movies, shows or guide updates. Profiles, sync and the V-Musik server keep working.":
      "VesperTV otwiera się tylko na V-Musik: bez telewizji na żywo, filmów, seriali i aktualizacji przewodnika. Profile, synchronizacja i serwer V-Musik nadal działają.",
  "Turn on Music only?":
      "Włączyć „Tylko muzyka”?",
  "Turn off Music only?":
      "Wyłączyć „Tylko muzyka”?",
  "VesperTV restarts to apply it. Music playing now stops.":
      "VesperTV uruchomi się ponownie, aby to zastosować. Odtwarzana muzyka zatrzyma się.",
  "VesperTV settings":
      "Ustawienia VesperTV",
  "Profiles, sync, backups and updates":
      "Profile, synchronizacja, kopie zapasowe i aktualizacje",
  // V-Musik server: keep running on Windows (2026-12-09).
  "V-Musik server: playing":
      "Serwer V-Musik: odtwarza",
  "V-Musik server: on":
      "Serwer V-Musik: włączony",
  "Quit":
      "Zakończ",
  "On this PC":
      "Na tym komputerze",
  "Keep running when VesperTV is closed":
      "Działaj po zamknięciu VesperTV",
  "Closing VesperTV leaves it in the notification area (beside the clock), so iPhones and Apple TVs can still play. Quit it from that icon.":
      "Zamknięcie VesperTV zostawia go w obszarze powiadomień (obok zegara), więc iPhone'y i Apple TV mogą dalej odtwarzać. Zakończ go z tej ikony.",
  "Start with Windows":
      "Uruchamiaj z systemem Windows",
  "VesperTV starts in the notification area when you sign in to Windows, without a window.":
      "VesperTV uruchamia się w obszarze powiadomień po zalogowaniu do Windows, bez okna.",
  "While an iPhone or Apple TV plays, this PC doesn't go to sleep.":
      "Gdy iPhone lub Apple TV odtwarza, ten komputer nie przechodzi w uśpienie.",
  "If Windows asks, allow VesperTV on private networks.":
      "Jeśli Windows zapyta, zezwól VesperTV w sieciach prywatnych.",
  "Windows didn't allow it. Try again.":
      "Windows na to nie pozwolił. Spróbuj ponownie.",
  // Remote assistance: the helper (Help someone).
  'Help someone': 'Pomóż komuś',
  'See their VesperTV and press its buttons for them': 'Zobacz jego VesperTV i naciskaj za niego przyciski',
  'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.': 'Ta osoba otwiera Ustawienia > Pomoc > Zdalna pomoc i czyta ci kod. Potem widzisz jej VesperTV i naciskasz przyciski pilotem, telefonem lub komputerem.',
  'Enter the code shown on their screen': 'Wpisz kod widoczny na jej ekranie',
  'They open Settings > Help > Remote assistance on their box and read you the code.': 'Ta osoba otwiera Ustawienia > Pomoc > Zdalna pomoc na swoim urządzeniu i czyta ci kod.',
  'Read this number to them:': 'Przeczytaj jej ten numer:',
  'Waiting for them to press OK…': 'Czekam, aż naciśnie OK…',
  "That code isn't open. Check it with them, or ask them for a new one.": 'Ten kod nie jest otwarty. Sprawdź go z tą osobą albo poproś o nowy.',
  'They said no.': 'Odmówiła.',
  'They ended remote assistance.': 'Zakończyła zdalną pomoc.',
  'Too many tries from this network. Try again later.': 'Zbyt wiele prób z tej sieci. Spróbuj później.',
  'Remote assistance is busy right now. Try again in a minute.': 'Zdalna pomoc jest teraz zajęta. Spróbuj za minutę.',
  'Remote assistance timed out.': 'Czas zdalnej pomocy minął.',
  'You left.': 'Wyszedłeś.',
  'The connection was lost.': 'Połączenie zostało utracone.',
  'Waiting for their screen…': 'Czekam na jej ekran…',
  'Your remote presses their buttons · Hold Back for options': 'Twój pilot naciska jej przyciski · Przytrzymaj Wstecz, aby zobaczyć opcje',
  'Helping {name}': 'Pomagasz: {name}',
  'Playing: {name}': 'Odtwarzane: {name}',
  'Back to helping': 'Wróć do pomagania',
  'Type text': 'Wpisz tekst',
  'Send their log': 'Wyślij jej log',
  'Reload their channel': 'Przeładuj jej kanał',
  'Their log was sent: {code}': 'Jej log został wysłany: {code}',
  "Their log couldn't be sent.": 'Nie udało się wysłać jej logu.',
  'Their channel is reloading.': 'Jej kanał się przeładowuje.',
  "Their channel couldn't be reloaded.": 'Nie udało się przeładować jej kanału.',
  'Sending their log…': 'Wysyłanie jej logu…',
  'Reloading their channel…': 'Przeładowywanie jej kanału…',
  'It goes into the field they have selected.': 'Tekst trafi do pola, które ma zaznaczone.',
  'Left': 'W lewo',
  'Right': 'W prawo',
  'Send': 'Wyślij',
  // Remote assistance: Mom's side (Settings > Help > Remote assistance).
  "The helper left.": "Osoba pomagająca wyszła.",
  "You said no. Nobody was connected.": "Odmówiono. Nikt nie był połączony.",
  "Nobody used the code in time.": "Nikt nie użył kodu na czas.",
  "Too many codes asked from here. Try again later.": "Z tego miejsca poproszono o zbyt wiele kodów. Spróbuj później.",
  "Remote assistance is busy. Try again in a minute.": "Zdalna pomoc jest zajęta. Spróbuj za minutę.",
  "The connection was lost. Check the internet connection.": "Połączenie zostało utracone. Sprawdź połączenie z internetem.",
  "Remote assistance stopped when VesperTV was closed.": "Zdalna pomoc zakończyła się po zamknięciu VesperTV.",
  "Remote assistance stopped.": "Zdalna pomoc została zatrzymana.",
  "Getting a code...": "Pobieranie kodu...",
  "Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.": "Podaj ten kod osobie, która ci pomaga. Otwiera ona VesperTV > Ustawienia > Pomoc > Zdalna pomoc > Pomóż komuś albo pair.vespertv.app/help na telefonie lub komputerze.",
  "Waiting for them to type it...": "Czekam, aż go wpisze...",
  "Someone": "Ktoś",
  "Let {name} help you?": "Czy {name} może ci pomóc?",
  "They will see VesperTV's screen and press its buttons until you stop it. Only say yes if they read you this number:": "Zobaczy ekran VesperTV i będzie naciskać jego przyciski, dopóki tego nie zatrzymasz. Powiedz tak tylko wtedy, gdy przeczyta ci ten numer:",
  "Yes, let them help": "Tak, niech pomaga",
  "{name} is helping you": "{name} ci pomaga",
  "They see VesperTV's screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.": "Widzi ekran VesperTV i może naciskać jego przyciski. Ty też możesz dalej używać pilota. Aby zatrzymać: naciśnij tutaj Stop albo przytrzymaj Wstecz przez 3 sekundy w dowolnym miejscu.",
  "Get a new code": "Pobierz nowy kod",
  "Remote assistance": "Zdalna pomoc",
  "Let someone you trust help from their phone or TV": "Pozwól zaufanej osobie pomóc z jej telefonu lub telewizora",
  "Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.": "„Uzyskaj pomoc” pokazuje kod. Osoba, która ci pomaga, wpisuje go w VesperTV (Ustawienia > Pomoc > Zdalna pomoc > Pomóż komuś) lub na pair.vespertv.app/help, potem widzi ten ekran i naciska jego przyciski. Najpierw mówisz tak i możesz to przerwać w każdej chwili. „Pomóż komuś” działa odwrotnie: widzisz jego VesperTV i naciskasz jego przyciski.",
  "{name} is helping you · Hold Back to stop": "{name} ci pomaga · Przytrzymaj Wstecz, aby zatrzymać",
  "{name} is helping you · Stop it in Settings > Help": "{name} ci pomaga · Zatrzymaj w Ustawienia > Pomoc",
  // Settings > Appearance > Look > OLED black (2026-12-09).
  "OLED black": "Czerń OLED",
  "A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.":
      "Czysto czarne tło, bez ramek za wierszami: tylko ikona i tekst, dopóki pilot nie znajdzie się na wierszu. Tylko dla tego profilu.",
  // Sports Trak: open on All leagues instead of the favourite league.
  "Open on my favourite league": "Otwieraj na mojej ulubionej lidze",
  "Off: Sports Trak opens on All leagues. Your favourite league keeps its star.":
      "Wyłączone: Sports Trak otwiera się na Wszystkich ligach. Twoja ulubiona liga zachowuje gwiazdkę.",
  // Continue Watching: hold OK > Details (the title's page).
  "Details": "Szczegóły",
  "An AI app wants to mark {title} as watched.":
      "Aplikacja AI chce oznaczyć {title} jako obejrzane.",
  "An AI app wants to mark {title} as unwatched.":
      "Aplikacja AI chce oznaczyć {title} jako nieobejrzane.",
  // Playlist Manager: the pane's tabs.
  "Overview": "Przegląd",
  "Updates": "Aktualizacje",
  "Connection": "Połączenie",
  "Login": "Logowanie",
  'This list has no movies or TV shows. They come with an Xtream Codes login (server, username and password).':
      "Ta lista nie ma filmów ani seriali. Są dostępne z logowaniem Xtream Codes (serwer, nazwa użytkownika i hasło).",
  'The link did not give a playlist: a web page or an empty list came back. Try again later.':
      "Link nie zwrócił playlisty: wróciła strona internetowa lub pusta lista. Spróbuj ponownie później.",
  'Last update refused ({date}): the link gave {n} entries, the saved list has {m}. Update Content applies the new list anyway.':
      "Ostatnia aktualizacja odrzucona ({date}): link dał {n} pozycji, zapisana lista ma {m}. Aktualizuj zawartość i tak zastosuje nową listę.",
  'Last update refused ({date}): the link did not give a playlist (a web page or an empty list). The saved list stays.':
      "Ostatnia aktualizacja odrzucona ({date}): link nie dał playlisty (strona internetowa lub pusta lista). Zapisana lista zostaje.",
  "By league": "Według ligi",
  'Album art':
      "Okładka albumu",
  // VesperTV's own on-screen keyboard (TvTextFieldGate).
  "On-screen keyboard":
      "Klawiatura ekranowa",
  "The keyboard that comes up when you press OK on a text field. VesperTV's keyboard: for a TV whose own keyboard doesn't move with the remote. This device only.":
      "Klawiatura, która pojawia się po naciśnięciu OK w polu tekstowym. Klawiatura VesperTV: dla telewizora, którego klawiatura nie reaguje na pilota. Tylko to urządzenie.",
  "The keyboard that comes up when you click a text field. Apple's full-screen keyboard is the default. VesperTV's keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone's keyboard notification. This device only.":
      "Klawiatura, która pojawia się po kliknięciu pola tekstowego. Domyślna jest pełnoekranowa klawiatura Apple. Klawiatura VesperTV pisze pilotem nad stroną, bez dyktowania (Siri) i bez pisania z powiadomienia klawiatury na iPhonie. Tylko to urządzenie.",
  "TV keyboard":
      "Klawiatura telewizora",
  "VesperTV's keyboard":
      "Klawiatura VesperTV",
  "Letters, numbers and symbols; no voice typing":
      "Litery, cyfry i symbole; bez pisania głosem",
  "The TV's keyboard isn't taking the remote.":
      "Klawiatura telewizora nie reaguje na pilota.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.":
      "Klawiatura VesperTV pisze pilotem: litery, cyfry i symbole. Możesz to zmienić w Ustawienia > Zaawansowane > Poprawki dla urządzeń.",
  "Use VesperTV's keyboard":
      "Użyj klawiatury VesperTV",
  "Keep the TV keyboard":
      "Zostaw klawiaturę telewizora",
  "OK types · hold OK: capital · Back closes":
      "OK pisze · przytrzymaj OK: wielka litera · Wstecz zamyka",
  "Go":
      "Przejdź",
  // Remote assistance: one row with a menu (Settings > Help).
  "Get help, or help someone from your phone or TV": "Uzyskaj pomoc lub pomóż komuś z telefonu albo telewizora",
  "Get help": "Uzyskaj pomoc",
  "Shows a code for someone you trust to type in": "Pokazuje kod, który wpisuje zaufana osoba",
  "Keep playing on Home and Sports Trak":
      "Odtwarzaj dalej na Start i w Sports Trak",
  "A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.":
      "Kanał na żywo odtwarzany w przewodniku gra dalej, gdy otworzysz Start (w jego miniodtwarzaczu) lub {tab}. Wyłączone: zatrzymuje się, gdy opuścisz przewodnik, i gra znowu, gdy do niego wrócisz. Tylko dla tego profilu.",
  "Keep playing after leaving V-Musik":
      "Odtwarzaj dalej po wyjściu z V-Musik",
  "Off: the music pauses when you go back from V-Musik.":
      "Wyłączone: muzyka zatrzymuje się, gdy wychodzisz z V-Musik.",
  // Movies / TV Shows: History group, Remove from watch history.
  "History in Movies and TV Shows":
      "Historia w Filmach i Serialach",
  "A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.":
      "Grupa Historia w Filmach i Serialach: tytuły, które oglądałeś, od najnowszych. Każdy profil ma własną.",
  "Hide History in Movies and TV Shows":
      "Ukryj Historię w Filmach i Serialach",
  "Remove from watch history":
      "Usuń z historii oglądania",
  "Removes this tab's titles from History and Continue Watching. Where you stopped in each is kept.":
      "Usuwa tytuły tej karty z Historii i z Kontynuuj oglądanie. Miejsce, w którym skończyłeś każdy z nich, zostaje zapamiętane.",
  "Reminder position":
      "Położenie przypomnienia",
  "Bottom middle":
      "Środek dołu",
  "Where the resume reminder sits on the screen.":
      "Gdzie na ekranie pojawia się przypomnienie o wznowieniu.",
  // Setup walkthrough (2026-12-11).
  'If asked, allow VesperTV to find devices on your network.':
      'Jeśli pojawi się pytanie, zezwól VesperTV na znajdowanie urządzeń w Twojej sieci.',
  'Yes, walk me through it': "Tak, przeprowadź mnie",
  'No, I know my way': "Nie, poradzę sobie",
  'First time on VesperTV?': "Pierwszy raz w VesperTV?",
  'A short walkthrough helps you add your playlist, tidy it up and set up the app the way you like. Every part can be skipped.':
      "Krótki przewodnik pomoże Ci dodać playlistę, uporządkować ją i ustawić aplikację po swojemu. Każdą część można pominąć.",
  'Back: return to the setup walkthrough':
      "Wstecz: wróć do kreatora konfiguracji",
  'Welcome': "Witaj",
  'Groups': "Grupy",
  'TV guide': "Program TV",
  'Devices': "Urządzenia",
  'All set': "Wszystko gotowe",
  'Leave the walkthrough?': "Opuścić kreator?",
  'You can run it again any time: Settings > Help > Setup walkthrough.':
      "Możesz uruchomić go ponownie w dowolnej chwili: Ustawienia > Pomoc > Kreator konfiguracji.",
  'Everything you set here is in Settings, to change any time.':
      "Wszystko, co tu ustawisz, znajdziesz w Ustawieniach i zmienisz w dowolnej chwili.",
  'Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).':
      "Wszystkie menu przytrzymania i skróty pilota: Ustawienia > Pomoc > Wskazówki dotyczące pilota (kod do otwarcia na telefonie).",
  'Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.':
      "Zapytaj Vesper: powiedz lub wpisz, czego chcesz, np. „włącz mecz hokeja” albo „powiększ tekst”. Vesper AI jest przy zakładkach.",
  'Run this again: Settings > Help > Setup walkthrough.':
      "Aby uruchomić ponownie: Ustawienia > Pomoc > Kreator konfiguracji.",
  "You're all set": "Wszystko gotowe",
  'Enjoy VesperTV.': "Miłego oglądania z VesperTV.",
  'Tidy up your groups': "Uporządkuj swoje grupy",
  'Most providers send hundreds of groups: countries, languages, sports, adult. Group Management hides the ones you never watch, so the guide is shorter, easier to browse and faster on small boxes. Nothing is deleted: you can show them again any time.\n\nA small playlist with a few groups? You can skip this.':
      "Większość dostawców wysyła setki grup: kraje, języki, sport, dla dorosłych. Zarządzanie grupami ukrywa te, których nigdy nie oglądasz, dzięki czemu program jest krótszy, łatwiejszy do przeglądania i szybszy na małych odtwarzaczach. Nic nie jest usuwane: możesz je pokazać ponownie w dowolnej chwili.\n\nMała playlista z kilkoma grupami? Możesz to pominąć.",
  'Open Group Management': "Otwórz Zarządzanie grupami",
  'Skip this part': "Pomiń tę część",
  'Want to use your phone? Go all the way right on the top bar and pick Use your phone. Done when you are finished.':
      "Chcesz użyć telefonu? Przejdź na pasku u góry do samego końca w prawo i wybierz Użyj telefonu. Gotowe, gdy skończysz.",
  'Untick the groups you never watch, then Done.':
      "Odznacz grupy, których nigdy nie oglądasz, potem Gotowe.",
  'Hide the groups you never watch. Later: Settings > Playlist Manager > your playlist > Group Management.':
      "Ukryj grupy, których nigdy nie oglądasz. Później: Ustawienia > Menedżer playlist > Twoja playlista > Zarządzanie grupami.",
  'Where do you want the tabs?': "Gdzie mają być zakładki?",
  'Live TV, Movies, TV Shows and the other tabs: in a column on the left, or in a pill along the top. The pill can also slide away while you browse (Up brings it back).':
      "Live TV, Filmy, Seriale i pozostałe zakładki: w kolumnie po lewej albo w pigułce u góry. Pigułka może też się chować podczas przeglądania (Góra ją przywraca).",
  'How big should things be?': "Jak duże mają być elementy?",
  'Compact fits more on screen. Large has bigger text and rows, easier to read from the couch.':
      "Kompaktowy mieści więcej na ekranie. Duży ma większy tekst i wiersze, łatwiejsze do czytania z kanapy.",
  'Pick a colour': "Wybierz kolor",
  'News': "Wiadomości",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File. From phone lets you type it all on your phone.':
      "Wybierz to, co dał Ci dostawca: Xtream Codes (serwer, nazwa użytkownika, hasło), M3U URL lub Plik. Z telefonu pozwala wpisać wszystko na telefonie.",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File.':
      "Wybierz to, co dał Ci dostawca: Xtream Codes (serwer, nazwa użytkownika, hasło), M3U URL lub Plik.",
  'Add your playlist': "Dodaj swoją playlistę",
  'A playlist is what your TV provider gave you: an Xtream login (server, username and password), an M3U link, or a file. VesperTV comes with no channels of its own: everything you watch comes from your playlist.':
      "Playlista to to, co dał Ci dostawca telewizji: login Xtream (serwer, nazwa użytkownika i hasło), link M3U lub plik. VesperTV nie ma własnych kanałów: wszystko, co oglądasz, pochodzi z Twojej playlisty.",
  'Add another playlist': "Dodaj kolejną playlistę",
  'Add a playlist': "Dodaj playlistę",
  'You already have 1 playlist.': "Masz już 1 playlistę.",
  'You already have {n} playlists.': "Masz już {n} playlist.",
  'No playlist was added. Try again, or skip this part and add one later in Settings > Playlist Manager.':
      "Nie dodano żadnej playlisty. Spróbuj ponownie albo pomiń tę część i dodaj ją później w Ustawienia > Menedżer playlist.",
  "I'll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before.":
      "Przeprowadzę Cię przez dodanie playlisty, jej ustawienie i konfigurację aplikacji. Każdą część można pominąć, a Wstecz wraca do poprzedniej strony.",
  "Let's start": "Zaczynamy",
  'Not now': "Nie teraz",
  'Setup walkthrough': "Kreator konfiguracji",
  'Playlist, groups, the look and more, step by step':
      "Playlista, grupy, wygląd i więcej, krok po kroku",
  // First-setup walkthrough: profile, home and Sports Trak pages.
  "A kids profile only shows the groups you allow, and its settings ask for your PIN.":
      "Profil dziecięcy pokazuje tylko grupy, na które pozwolisz, a jego ustawienia wymagają Twojego PIN-u.",
  "Add a kids profile":
      "Dodaj profil dziecięcy",
  "Add a team, then hold OK on a team in the standings to follow it. Back when you are done.":
      "Dodaj drużynę, potem przytrzymaj OK na drużynie w tabeli, aby ją obserwować. Wstecz, gdy skończysz.",
  "Add another kids profile":
      "Dodaj kolejny profil dziecięcy",
  "Add another profile":
      "Dodaj kolejny profil",
  "Add leagues from the bank. OK shows or hides one of yours; hold OK to make it your favourite or send it back. Back when you are done.":
      "Dodaj ligi z banku. OK pokazuje lub ukrywa jedną z Twoich; przytrzymaj OK, aby uczynić ją ulubioną lub odesłać z powrotem. Wstecz, gdy skończysz.",
  "Choose a wallpaper":
      "Wybierz tapetę",
  "Choose leagues":
      "Wybierz ligi",
  "Choose my teams":
      "Wybierz moje drużyny",
  "Choose rows":
      "Wybierz rzędy",
  "Choose what you see when VesperTV opens.":
      "Wybierz, co widzisz po otwarciu VesperTV.",
  "Edit my profile":
      "Edytuj mój profil",
  "Follow your teams to see their next games and scores first, and get a reminder when they play.":
      "Obserwuj swoje drużyny, aby najpierw widzieć ich następne mecze i wyniki oraz dostawać przypomnienie, gdy grają.",
  "Give your profile a name and a picture. Each profile keeps its own favourites, history and settings.":
      "Nadaj swojemu profilowi nazwę i obraz. Każdy profil ma własne ulubione, historię i ustawienia.",
  "Give yourself a name and a picture, and choose what VesperTV shows first when it opens.":
      "Nadaj sobie nazwę i obraz oraz wybierz, co VesperTV pokazuje jako pierwsze po otwarciu.",
  "Home shows rows: your recent channels, favourites, movies and more. Choose the ones you want to see.":
      "Ekran główny pokazuje rzędy: ostatnie kanały, ulubione, filmy i więcej. Wybierz te, które chcesz widzieć.",
  "How VesperTV starts":
      "Jak startuje VesperTV",
  "Is there a child watching?":
      "Czy ogląda też dziecko?",
  "Live scores, schedules and standings for the leagues you follow, with the channel showing each game. Choose the leagues you want to see.":
      "Wyniki na żywo, terminarze i tabele lig, które obserwujesz, wraz z kanałem pokazującym każdy mecz. Wybierz ligi, które chcesz widzieć.",
  "Name the kids profile and pick a colour, then create it. Back when you are done.":
      "Nazwij profil dziecięcy i wybierz kolor, a potem go utwórz. Wstecz, gdy skończysz.",
  "Name the new profile and create it. Back when you are done.":
      "Nazwij nowy profil i utwórz go. Wstecz, gdy skończysz.",
  "Open Sports Trak on":
      "Otwórz Sports Trak na",
  "Open VesperTV on":
      "Otwórz VesperTV na",
  "Pick a picture, or send one from your phone. Back when you are done.":
      "Wybierz obraz lub wyślij go z telefonu. Wstecz, gdy skończysz.",
  "Put a picture of your own behind Home. You can send it from your phone. This is optional.":
      "Ustaw własny obraz za ekranem głównym. Możesz go wysłać z telefonu. To opcjonalne.",
  "Set up a profile and a home screen?":
      "Skonfigurować profil i ekran główny?",
  "Set up my profile":
      "Skonfiguruj mój profil",
  "Skip it":
      "Pomiń",
  "Skip the profile setup?":
      "Pominąć konfigurację profilu?",
  "Start on all your leagues, or on one favourite league. You can change this any time in Settings.":
      "Zacznij od wszystkich swoich lig lub od jednej ulubionej. Możesz to zmienić w dowolnej chwili w Ustawieniach.",
  "Switch off the rows you do not want. Back when you are done.":
      "Wyłącz rzędy, których nie chcesz. Wstecz, gdy skończysz.",
  "Type your name and save it, then pick a picture: send one from your phone or choose a photo. Back when you are done.":
      "Wpisz swoją nazwę i zapisz ją, potem wybierz obraz: wyślij go z telefonu lub wybierz zdjęcie. Wstecz, gdy skończysz.",
  "You can do this later in Settings > Profiles.":
      "Możesz to zrobić później w Ustawienia > Profile.",
  "Your profile":
      "Twój profil",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Start a sync here, or join one with its link code. Press Back to go on.":
      "Rozpocznij tutaj synchronizację lub dołącz do niej za pomocą kodu powiązania. Naciśnij Wstecz, aby przejść dalej.",
  "VesperTV on another device too?":
      "VesperTV także na innym urządzeniu?",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Link one later with its code in Settings > Backup & devices > Sync.":
      "Synchronizacja utrzymuje te same playlisty, ulubione, ustawienia i miejsce, w którym skończyłeś oglądać, na każdym powiązanym urządzeniu. Powiąż kolejne później za pomocą jego kodu w Ustawienia > Kopia zapasowa i urządzenia > Synchronizacja.",
  "Set up Sync":
      "Skonfiguruj synchronizację",
  "Skip devices":
      "Pomiń urządzenia",
  "Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.":
      "Odtwórz na telewizorze: przytrzymaj kanał, film lub odcinek na tym telefonie i wybierz Odtwórz na telewizorze, aby uruchomić go na telewizorze z VesperTV.",
  "Your remote":
      "Twój pilot",
  "A few things that make the remote nicer. All of them are optional and stay in Settings.":
      "Kilka rzeczy, które ułatwiają korzystanie z pilota. Wszystkie są opcjonalne i zostają w Ustawieniach.",
  "Scan the code with your phone for every remote move. Press Back to go on.":
      "Zeskanuj kod telefonem, aby zobaczyć wszystkie ruchy pilota. Naciśnij Wstecz, aby przejść dalej.",
  "Give a spare button on your remote a job. Press Back to go on.":
      "Przypisz funkcję wolnemu przyciskowi pilota. Naciśnij Wstecz, aby przejść dalej.",
  "How full the guide is shows here once your channels load.":
      "Tutaj zobaczysz, jak pełny jest przewodnik, gdy kanały się wczytają.",
  "{n} of {m} channels have a guide.":
      "{n} z {m} kanałów ma przewodnik.",
  "Your playlist's own guide loads by itself and updates on its own. It shows what is on now and next on each channel.":
      "Przewodnik Twojej playlisty wczytuje się i aktualizuje sam. Pokazuje, co jest teraz i co będzie dalej na każdym kanale.",
  "Skip TV guide":
      "Pomiń przewodnik TV",
  "Tick the countries you want, pick Add, then press Back to go on.":
      "Zaznacz wybrane kraje, wybierz Dodaj, a potem naciśnij Wstecz, aby przejść dalej.",
  "Only {p} % of your channels have a guide. Free guides by country can fill many of the others: the countries your groups name are ticked already.":
      "Tylko {p} % Twoich kanałów ma przewodnik. Darmowe przewodniki według kraju mogą uzupełnić wiele kolejnych: kraje wymienione w Twoich grupach są już zaznaczone.",
  "Add free guides":
      "Dodaj darmowe przewodniki",
  "Guide updates":
      "Aktualizacje przewodnika",
  "How often the guide downloads again. Every 12 hours suits most playlists; a slow box is happier with fewer updates.":
      "Jak często przewodnik jest pobierany ponownie. Co 12 godzin pasuje do większości playlist; wolniejszy dekoder woli rzadsze aktualizacje.",
  "The guide and your playlists stay fresh overnight, ready when you open the app.":
      "Przewodnik i playlisty odświeżają się w nocy, gotowe, gdy otworzysz aplikację.",
  "Your own media server: Jellyfin, Emby, Plex or Silo.":
      "Twój własny serwer multimediów: Jellyfin, Emby, Plex lub Silo.",
  "A V-Musik server: an Android box or computer with VesperTV shares its V-Musik. Add its address like a Jellyfin server.":
      "Serwer V-Musik: dekoder z Androidem lub komputer z VesperTV udostępnia swoje V-Musik. Dodaj jego adres jak serwer Jellyfin.",
  "Trakt or Simkl: your watch list and what you watched, as rows.":
      "Trakt lub Simkl: Twoja lista do obejrzenia i to, co obejrzałeś, w rzędach.",
  "Media Hub plays films and shows from sources you add yourself. VesperTV comes with no content of its own. You can add them now or later in Settings > Media Hub sources.":
      "Media Hub odtwarza filmy i seriale ze źródeł, które sam dodajesz. VesperTV nie ma własnych treści. Możesz je dodać teraz lub później w Ustawienia > Źródła Media Hub.",
  "Skip Media Hub":
      "Pomiń Media Hub",
  "Add a source, then press Back to go on.":
      "Dodaj źródło, a potem naciśnij Wstecz, aby przejść dalej.",
  "When you are done here, press Back to go on.":
      "Gdy skończysz tutaj, naciśnij Wstecz, aby przejść dalej.",
  "Skip V-Musik":
      "Pomiń V-Musik",
  "A longer swipe moves the selection: a light touch does nothing.":
      "Zaznaczenie przesuwa dopiero dłuższe przeciągnięcie: lekkie dotknięcie nic nie robi.",
  "Right for most people. VesperTV starts on this one.":
      "Odpowiednie dla większości osób. VesperTV zaczyna z tym ustawieniem.",
  "The lightest touch moves the selection.":
      "Najlżejsze dotknięcie przesuwa zaznaczenie.",
  "Try a swipe after picking: it changes at once.":
      "Po wyborze spróbuj przeciągnąć: zmiana działa od razu.",
  // Walkthrough: Basic or Advanced (2026-12-12).
  "How do you want to use VesperTV?":
      "Jak chcesz używać VesperTV?",
  "Keep it simple, or have everything VesperTV can do. Both play your playlists the same way.":
      "Zostań przy prostocie albo miej wszystko, co potrafi VesperTV. Oba odtwarzają Twoje playlisty tak samo.",
  "Basic":
      "Podstawowy",
  "Your typical basic IPTV player":
      "Typowy, prosty odtwarzacz IPTV",
  "The Universal Media Player":
      "Uniwersalny odtwarzacz multimediów",
  "Live TV with the classic compact guide":
      "Telewizja na żywo z klasycznym kompaktowym przewodnikiem",
  "Groups that fold away":
      "Grupy, które się zwijają",
  "Movies and TV Shows from your playlist":
      "Filmy i seriale z Twojej playlisty",
  "A plain look, without Refined finish":
      "Prosty wygląd, bez Wyrafinowanego wykończenia",
  "No Home, profiles, {sports}, Media Hub or V-Musik":
      "Bez Strony głównej, profili, {sports}, Media Hub i V-Musik",
  "No Home, profiles, {sports} or Media Hub":
      "Bez Strony głównej, profili, {sports} i Media Hub",
  "Home with your own rows and profiles":
      "Strona główna z Twoimi rzędami i profilami",
  "{sports}: live scores and the channel for each game":
      "{sports}: wyniki na żywo i kanał każdego meczu",
  "The Media Hub: your own media servers and sources":
      "Media Hub: Twoje serwery multimediów i źródła",
  "Multiview: several channels at once":
      "Multiview: kilka kanałów naraz",
  "V-Musik: your music, in its own tab":
      "V-Musik: Twoja muzyka, we własnej karcie",
  "You can switch any time in {place}.":
      "Możesz to zmienić w każdej chwili w {place}.",
  // Playback > Live TV (HVACMike, 2026-12-12).
  "Free the connection when you leave":
      "Zwolnij połączenie po wyjściu",
  "With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.":
      "Gdy leci kanał na żywo, VesperTV zwalnia połączenie z dostawcą 2 minuty po wyjściu z aplikacji przyciskiem Home, aby inny telewizor lub aplikacja mogły korzystać z Twojego konta. Po powrocie kanał znów gra na żywo, chwilę wolniej niż zwykle.",
  "With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.":
      "Gdy gra kanał na żywo, VesperTV zwalnia połączenie z dostawcą, gdy tylko wyjdziesz z aplikacji (przycisk TV, inna aplikacja, wygaszacz ekranu), aby inny telewizor lub aplikacja mogły użyć Twojego konta. Po powrocie kanał znów gra na żywo.",
  // Apple parity: on-screen updates, network recordings on Home (2026-12-12).
  "Update while VesperTV is not in use":
      "Aktualizuj, gdy VesperTV nie jest używany",
  "While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Gdy VesperTV zostaje na ekranie i nikt go nie używa, przewodnik i Twoje playlisty aktualizują się według zwykłego harmonogramu, gotowe na Twój powrót. Nigdy podczas odtwarzania, nagrywania lub grania V-Musik ani przez 30 minut po użyciu pilota.",
  "The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.":
      "Najnowsze nagrania z folderu sieciowego, w rzędzie na ekranie głównym. OK odtwarza jedno. Tylko dla tego profilu.",
  // Posters > Make it your own (2026-12-12).
  "Posters":
      "Plakaty",
  "Vertical":
      "Pionowe",
  "Wide (16:9)":
      "Szerokie (16:9)",
  "Make it your own…":
      "Dostosuj…",
  "Card size, rounded corners, spacing and titles":
      "Rozmiar kart, zaokrąglone rogi, odstępy i tytuły",
  "How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.":
      "Jak wyglądają filmy i seriale w rzędach i siatkach. Szerokie: większe karty 16:9 z tłem; tytuł bez tła pokazuje plakat, dopóki dostawca go nie wyśle. Tylko dla tego profilu.",
  "Card size":
      "Rozmiar kart",
  "Rounded corners":
      "Zaokrąglone rogi",
  "Card width":
      "Szerokość kart",
  "Card height":
      "Wysokość kart",
  "Card spacing":
      "Odstęp między kartami",
  "Show titles":
      "Pokazuj tytuły",
  "Reset to default":
      "Przywróć domyślne",
  "Apply":
      "Zastosuj",
  "Discard":
      "Odrzuć",
  "Apply your changes?":
      "Zastosować zmiany?",
  "Title {n}":
      "Tytuł {n}",
  "{count} per row · {gap} px between cards":
      "{count} w rzędzie · {gap} px między kartami",
  "Square":
      "Kwadratowe",
  "{n} px":
      "{n} px",
  "Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.":
      "Zmiany widać najpierw tutaj. Zastosuj przenosi je na każdy rząd i siatkę filmów i seriali, dla tego profilu.",
  // V-Musik: Personalize (2026-12-12).
  "Personalize":
      "Personalizuj",
  "Make V-Musik yours":
      "Dopasuj V-Musik do siebie",
  "Step {n} of {total}":
      "Krok {n} z {total}",
  "Genres":
      "Gatunki",
  "Pick the kinds of music you like.":
      "Wybierz rodzaje muzyki, które lubisz.",
  "Optional: countries whose charts and artists you want to see.":
      "Opcjonalnie: kraje, których listy przebojów i artystów chcesz widzieć.",
  "Pick artists you like: their songs and stations fill your Home.":
      "Wybierz artystów, których lubisz: ich utwory i stacje wypełnią Twój ekran główny.",
  "Search for an artist":
      "Szukaj artysty",
  "{n} picked":
      "Wybrano: {n}",
  "No artists found.":
      "Nie znaleziono artystów.",
  "Search for an artist you like.":
      "Wyszukaj artystę, którego lubisz.",
  "Pick genres, artists and countries you like: Home starts from them.":
      "Wybierz gatunki, artystów i kraje, które lubisz: od nich zaczyna się ekran główny.",
  "Your artists":
      "Twoi artyści",
  "From your picks":
      "Z Twoich wyborów",
  "Based on your picks":
      "Na podstawie Twoich wyborów",
  "Top in {country}":
      "Top: {country}",
  "Pick genres, artists and countries you like":
      "Wybierz gatunki, artystów i kraje, które lubisz",
  "Genres: {n}":
      "Gatunki: {n}",
  "Artists: {n}":
      "Artyści: {n}",
  "{range} (shown as SDR)": "{range} (wyświetlane jako SDR)",
  // V-Musik Home chips switch (2026-12-12).
  "My genres":
      "Moje gatunki",
  // Stream sources: Same show (2026-12-12).
  "Also on":
      "Również na",
  "Up/Down: browse · OK: watch · Left: sources":
      "Góra/Dół: przeglądaj · OK: oglądaj · W lewo: źródła",
  "No other channel shows this now.":
      "Żaden inny kanał tego teraz nie pokazuje.",
  "Load more ({n} more)":
      "Pokaż więcej (jeszcze {n})",
  "Same episode":
      "Ten sam odcinek",
  // Movies / TV Shows: their own search (2026-12-12).
  'Show results in a grid': 'Pokaż wyniki w siatce',
  'Show results in rows': 'Pokaż wyniki w rzędach',
  "Search Movies":
      "Szukaj filmów",
  "Search TV Shows":
      "Szukaj seriali",
  // Movies / TV Shows: search in the section (2026-12-12).
  "{n} movies":
      "Filmy: {n}",
  "{n} shows":
      "Seriale: {n}",
  "No movies match this search.":
      "Żaden film nie pasuje do tego wyszukiwania.",
  "No shows match this search.":
      "Żaden serial nie pasuje do tego wyszukiwania.",
  // TV PiP (2026-12-13)
  "PiP couldn't start on this box.":
      "Nie udało się uruchomić PiP na tym urządzeniu.",
  "Back to VesperTV":
      "Wróć do VesperTV",
  "Close PiP":
      "Zamknij PiP",
  "Move to another corner":
      "Przenieś do innego rogu",
  "Open the page":
      "Otwórz stronę",
  "PiP closed: another app took the video decoder.":
      "PiP zamknięty: inna aplikacja zajęła dekoder wideo.",
  "PiP keeps the picture in a corner over your other apps, which Android only allows once VesperTV has \"Display over other apps\": turn it on for VesperTV on the next page, then press PiP again.":
      "PiP trzyma obraz w rogu nad innymi aplikacjami, na co Android pozwala tylko wtedy, gdy VesperTV ma zgodę na \"wyświetlanie nad innymi aplikacjami\": włącz ją dla VesperTV na następnej stronie, a potem naciśnij PiP jeszcze raz.",
  "PiP window":
      "Okno PiP",
  "Playing in PiP":
      "Odtwarzanie w PiP",
  "Press Home to leave VesperTV. OK on the channel brings it back to full screen.":
      "Naciśnij Home, aby wyjść z VesperTV. OK na kanale przywraca pełny ekran.",
  "Size":
      "Rozmiar",
  "Sound off":
      "Dźwięk wyłączony",
  "Sound on":
      "Dźwięk włączony",
  "This box has no page to allow Display over other apps, so PiP can't work on it.":
      "To urządzenie nie ma strony, na której można zezwolić na wyświetlanie nad innymi aplikacjami, więc PiP nie może na nim działać.",
  "VesperTV PiP":
      "VesperTV PiP",
  "Voice typing didn't work. Try again, or type.":
      "Pisanie głosem nie zadziałało. Spróbuj ponownie albo wpisz.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols, and its microphone key types what you say. You can change it in Settings > Advanced > Device fixes.":
      "Klawiatura VesperTV pisze pilotem: litery, cyfry i symbole, a jej klawisz mikrofonu wpisuje to, co mówisz. Możesz to zmienić w Ustawienia > Zaawansowane > Poprawki dla urządzeń.",
  "Letters, numbers, symbols, and a microphone key where the box can type by voice":
      "Litery, cyfry, symbole i klawisz mikrofonu, jeśli urządzenie obsługuje pisanie głosem",
  "Letters, numbers and symbols. Fire TV gives apps no voice typing: for the remote's microphone, keep the TV keyboard":
      "Litery, cyfry i symbole. Fire TV nie daje aplikacjom pisania głosem: do mikrofonu pilota zostaw klawiaturę telewizora",
  // Frost theme (2026-12-14).
  "Frost theme": "Motyw szronu",
  "Frosted glass panels over a soft glow in your theme colours, or over your Home wallpaper. Just for this profile.":
      "Panele z matowego szkła na łagodnej poświacie w kolorach motywu albo na tapecie ekranu Start. Tylko dla tego profilu.",
  "Remote: {phone}":
      "Pilot: {phone}",
  "Allow {phone} to control VesperTV on this TV?":
      "Pozwolić urządzeniu {phone} sterować VesperTV na tym telewizorze?",
  "Connecting to {tv}…":
      "Łączenie z {tv}…",
  "{tv} didn't allow this phone":
      "{tv} nie zezwolił na ten telefon",
  "{tv} is asking about another phone. Try again.":
      "{tv} pyta już o inny telefon. Spróbuj ponownie.",
  "Pick a profile on {tv} first":
      "Najpierw wybierz profil na {tv}",
  "Turn on Play on TV on {tv}":
      "Włącz „Odtwórz na telewizorze” na {tv}",
  "Not on the same Wi-Fi as {tv}":
      "Nie w tej samej sieci Wi-Fi co {tv}",
  "Add to Home screen":
      "Dodaj do ekranu głównego",
  "This phone's home screen doesn't take shortcuts":
      "Ekran główny tego telefonu nie przyjmuje skrótów",
  "Choose a TV":
      "Wybierz telewizor",
  "No TV found on this Wi-Fi. Open VesperTV on your TV.":
      "Nie znaleziono telewizora w tej sieci Wi-Fi. Otwórz VesperTV na telewizorze.",
  "Sections":
      "Sekcje",
  "Edit order":
      "Zmień kolejność",
  "Options":
      "Opcje",
  "Recall":
      "Ostatnie",
  "Round trip":
      "W obie strony",
  "Press to TV":
      "Naciśnięcie → TV",
  "Keep at least two tabs":
      "Zostaw co najmniej dwie karty",
  "The same order as the tabs on the TV. Drag a tab under \"In More\" to put it in More.":
      "Ta sama kolejność co karty na telewizorze. Przeciągnij kartę pod „W Więcej”, aby przenieść ją do Więcej.",
  "In More":
      "W Więcej",
  "Nothing is playing on the TV":
      "Na telewizorze nic nie jest odtwarzane",
  "Arrows and OK":
      "Strzałki i OK",
  "Type for the TV":
      "Pisz dla telewizora",
  "Typing on the TV":
      "Pisanie na telewizorze",
  "Drive VesperTV on your TV from this phone":
      "Steruj VesperTV na telewizorze z tego telefonu",
  "Enter the TV's address":
      "Wpisz adres telewizora",
  "Full screen on the TV":
      "Pełny ekran na telewizorze",
  "Add this page to your Home screen to keep the remote one tap away.":
      "Dodaj tę stronę do ekranu głównego, aby mieć pilota pod ręką.",
  "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.":
      "Nie można połączyć się z telewizorem. Czy VesperTV jest na nim otwarty? Jeśli jego adres się zmienił, zeskanuj ponownie jego kod QR.",
  "Scan the QR code on your TV: Settings > Backup & devices > Vesper Remote.":
      "Zeskanuj kod QR na telewizorze: Ustawienia > Kopia zapasowa i urządzenia > Vesper Remote.",
  "This TV no longer knows this phone. Scan the QR code on the TV again.":
      "Ten telewizor nie rozpoznaje już tego telefonu. Zeskanuj ponownie kod QR na telewizorze.",
  "This is another TV. Scan the QR code on the TV you want to use.":
      "To inny telewizor. Zeskanuj kod QR na telewizorze, którego chcesz używać.",
  "Vesper Remote uses the Play on TV switch, which is off on this TV.":
      "Vesper Remote używa przełącznika Odtwórz na telewizorze, który jest wyłączony na tym telewizorze.",
  "Turn on Play on TV":
      "Włącz Odtwórz na telewizorze",
  "Connect this TV to Wi-Fi to use Vesper Remote.":
      "Połącz ten telewizor z Wi-Fi, aby używać Vesper Remote.",
  "Scan with your phone's camera: it becomes this TV's remote, no app needed.":
      "Zeskanuj aparatem telefonu: stanie się pilotem tego telewizora, bez aplikacji.",
  "Your phone and this TV on the same Wi-Fi. Add the page to the phone's Home screen to keep it.":
      "Telefon i ten telewizor w tej samej sieci Wi-Fi. Dodaj stronę do ekranu głównego telefonu, aby ją zachować.",
  "Vesper Remote uses the Play on TV switch, which is off on this computer.":
      "Vesper Remote używa przełącznika Odtwórz na telewizorze, który jest wyłączony na tym komputerze.",
  "Connect this computer to your home network to use Vesper Remote.":
      "Połącz ten komputer z siecią domową, aby używać Vesper Remote.",
  "Scan with your phone's camera: it becomes this computer's remote, no app needed.":
      "Zeskanuj aparatem telefonu: stanie się pilotem tego komputera, bez aplikacji.",
  "Your phone and this computer on the same home network. Add the page to the phone's Home screen to keep it.":
      "Telefon i ten komputer w tej samej sieci domowej. Dodaj stronę do ekranu głównego telefonu, aby ją zachować.",
  "Windows may ask the first time: allow VesperTV on private networks.":
      "Za pierwszym razem Windows może zapytać: zezwól VesperTV na dostęp w sieciach prywatnych.",
  "Each code is new: every phone keeps its own. Play on TV > Forget allowed phones removes them.":
      "Każdy kod jest nowy: każdy telefon zachowuje własny. Odtwórz na telewizorze > Zapomnij dozwolone telefony je usuwa.",
  "Your phone as the remote: scan a code, no app needed":
      "Telefon jako pilot: zeskanuj kod, bez aplikacji",
  // Setup through a phone (General).
  "A PIN for the TV (4 digits): it keeps the kids profile closed":
      "PIN do telewizora (4 cyfry): zamyka profil dziecka",
  "A child watches too: add a kids profile":
      "Telewizję ogląda też dziecko: dodaj profil dziecka",
  "Add a playlist first.":
      "Najpierw dodaj playlistę.",
  "Add the playlist":
      "Dodaj playlistę",
  "All set!":
      "Gotowe!",
  "Basic or Advanced":
      "Podstawowy czy zaawansowany",
  "Checking the playlist…":
      "Sprawdzanie playlisty…",
  "Checking with your provider…":
      "Sprawdzanie u dostawcy…",
  "Connect this TV to Wi-Fi first.":
      "Najpierw połącz ten telewizor z Wi-Fi.",
  "Done with groups":
      "Grupy gotowe",
  "EPG (XMLTV) URL (optional)":
      "Adres URL EPG (XMLTV) (opcjonalnie)",
  "Each choice shows on the TV at once.":
      "Każdy wybór od razu pojawia się na telewizorze.",
  "Enjoy VesperTV. Everything is in Settings on the TV.":
      "Miłego oglądania z VesperTV. Wszystko jest w Ustawieniach na telewizorze.",
  "Finish":
      "Zakończ",
  "Finish closes the setup on the TV. Everything stays in Settings there.":
      "Zakończ zamyka konfigurację na telewizorze. Wszystko zostaje tam w Ustawieniach.",
  "Hide the groups you never watch: a shorter guide, faster on small boxes. Nothing is deleted.":
      "Ukryj grupy, których nigdy nie oglądasz: krótszy przewodnik, szybszy na małych dekoderach. Nic nie jest usuwane.",
  "It opens in a new tab. Come back to this one when you are done.":
      "Otwiera się w nowej karcie. Wróć do tej, gdy skończysz.",
  "M3U playlist URL":
      "Adres URL playlisty M3U",
  "Open the groups page":
      "Otwórz stronę grup",
  "Pick at least one league.":
      "Wybierz co najmniej jedną ligę.",
  "Scan the QR code on the TV: its setup walkthrough > Set up through my phone.":
      "Zeskanuj kod QR na telewizorze: jego kreator konfiguracji > Skonfiguruj przez mój telefon.",
  "Scan with your phone's camera, on the same Wi-Fi. The whole setup is on the phone, and each step happens here at once.":
      "Zeskanuj aparatem telefonu, w tej samej sieci Wi-Fi. Cała konfiguracja odbywa się na telefonie, a każdy krok od razu działa tutaj.",
  "Set up through my phone":
      "Skonfiguruj przez mój telefon",
  "Set up through your phone":
      "Skonfiguruj przez swój telefon",
  "Setup through your phone uses the Play on TV switch, which is off on this device.":
      "Konfiguracja przez telefon korzysta z przełącznika Odtwórz na telewizorze, który jest wyłączony na tym urządzeniu.",
  "Something went wrong. Try again.":
      "Coś poszło nie tak. Spróbuj ponownie.",
  "The PIN is 4 digits.":
      "PIN ma 4 cyfry.",
  "The TV and this page change at once.":
      "Telewizor i ta strona zmieniają się jednocześnie.",
  "The TV did not answer. Try again.":
      "Telewizor nie odpowiedział. Spróbuj ponownie.",
  "The TV's PIN":
      "PIN telewizora",
  "The child's name":
      "Imię dziecka",
  "The leagues you follow: live scores and the channel for each game.":
      "Ligi, które śledzisz: wyniki na żywo i kanał dla każdego meczu.",
  "The setup is closed on {tv}. Pick Set up through my phone on its first setup page to go on.":
      "Konfiguracja jest zamknięta na {tv}. Wybierz Skonfiguruj przez mój telefon na jej pierwszej stronie konfiguracji, aby kontynuować.",
  "Type a name.":
      "Wpisz imię.",
  "Use the remote instead":
      "Użyj zamiast tego pilota",
  "What VesperTV shows when it starts.":
      "Co VesperTV pokazuje po uruchomieniu.",
  "What the kids profile can watch is picked on the TV: Settings > Profiles.":
      "To, co może oglądać profil dziecka, wybiera się na telewizorze: Ustawienia > Profile.",
  "What your provider gave you: an Xtream Codes login or an M3U link. VesperTV comes with no channels.":
      "To, co dał Ci dostawca: dane logowania Xtream Codes lub link M3U. VesperTV nie zawiera kanałów.",
  "Your name":
      "Twoje imię",
  "Your phone":
      "Twój telefon",
  "skipped":
      "pominięto",
  "{phone} is setting up this TV. Each step shows here.":
      "{phone} konfiguruje ten telewizor. Każdy krok pojawia się tutaj.",
  // News (lib/services/news/).
  "Adds a News tab: headlines from public news feeds for your country and region (Settings > News).":
      "Dodaje kartę Wiadomości: nagłówki z publicznych kanałów wiadomości Twojego kraju i regionu (Ustawienia > Wiadomości).",
  "Adds a News tab: headlines, summaries and pictures from public news feeds (no full articles). OK on a story shows a code to read it on your phone and the live channels from your playlists that carry it.":
      "Dodaje kartę Wiadomości: nagłówki, streszczenia i zdjęcia z publicznych kanałów (bez całych artykułów). OK na wiadomości pokazuje kod do czytania na telefonie i kanały na żywo z Twoich playlist, które o niej mówią.",
  "Adds your state, province or region's local news. A region with no outlet of its own reads Google News for that place.":
      "Dodaje lokalne wiadomości Twojego stanu, prowincji lub regionu. Region bez własnego medium czyta Google News dla tego miejsca.",
  "BREAKING":
      "PILNE",
  "Breaking news":
      "Pilne wiadomości",
  "Climate":
      "Klimat",
  "Economy":
      "Gospodarka",
  "Entertainment":
      "Rozrywka",
  "Gaming":
      "Gry",
  "Headlines from public news feeds, by country and region.":
      "Nagłówki z publicznych kanałów wiadomości, według kraju i regionu.",
  "Health":
      "Zdrowie",
  "Play/Pause: read it or watch it live":
      "Odtwórz/Pauza: przeczytaj lub oglądaj na żywo",
  "National":
      "Kraj",
  "News tab":
      "Karta Wiadomości",
  "No channel for this story in your playlists.":
      "Brak kanału dla tej wiadomości w Twoich playlistach.",
  "No stories here right now.":
      "Na razie brak wiadomości.",
  "Not on a Kids profile":
      "Nie w profilu Dziecka",
  "OK: read the story · Hold OK: hide this outlet · Outlets and region: Settings > News":
      "OK: czytaj · Przytrzymaj OK: ukryj to medium · Media i region: Ustawienia > Wiadomości",
  "Outlets":
      "Media",
  "Politics":
      "Polityka",
  "Region":
      "Region",
  "Scan to read the whole story on your phone":
      "Zeskanuj, aby przeczytać całą wiadomość na telefonie",
  "Science":
      "Nauka",
  "Tech":
      "Technologia",
  "This device's country":
      "Kraj tego urządzenia",
  "Top stories":
      "Najważniejsze",
  "Topics":
      "Tematy",
  "Where":
      "Gdzie",
  "While VesperTV is open, a small pop-up at the top left when three or more of your outlets put the same story at the top within half an hour. It never takes the remote.":
      "Gdy VesperTV jest otwarty, małe okienko w lewym górnym rogu, gdy trzy lub więcej Twoich mediów umieści tę samą wiadomość na górze w ciągu pół godziny. Nigdy nie przejmuje pilota.",
  "Whole country":
      "Cały kraj",
  "just now":
      "przed chwilą",
  "{n} h ago":
      "{n} godz. temu",
  "{n} min ago":
      "{n} min temu",
  "{outlet} hidden. Settings > News brings it back.":
      "Ukryto {outlet}. Ustawienia > Wiadomości przywracają.",
  // The App Store subscription (lib/services/app_purchase.dart).
  "VesperTV subscription":
      "Subskrypcja VesperTV",
  "Watch your own playlists, guide, Media Hub and Sports Trak on your iPhone, iPad and Apple TV.":
      "Oglądaj własne playlisty, przewodnik, Media Hub i Sports Trak na iPhonie, iPadzie i Apple TV.",
  "Loading prices…":
      "Wczytywanie cen…",
  "The App Store didn't answer. Check the network and try again.":
      "App Store nie odpowiedział. Sprawdź sieć i spróbuj ponownie.",
  "Start the free trial":
      "Rozpocznij bezpłatny okres próbny",
  "{trial}, then {renewal}.":
      "{trial}, potem {renewal}.",
  "Subscribe for {renewal}":
      "Subskrybuj za {renewal}",
  "Lifetime for {price}":
      "Dożywotnio za {price}",
  "Lifetime: pay once, no renewals.":
      "Dożywotnio: jedna płatność, bez odnowień.",
  "Restore Purchases":
      "Przywróć zakupy",
  "Manage subscription":
      "Zarządzaj subskrypcją",
  "Terms of Use":
      "Warunki korzystania",
  "Privacy Policy":
      "Polityka prywatności",
  "Thank you! Enjoy VesperTV.":
      "Dziękujemy! Miłego oglądania z VesperTV.",
  "Waiting for approval. VesperTV opens up once it is approved.":
      "Czeka na zatwierdzenie. VesperTV otworzy się po zatwierdzeniu.",
  "Nothing to restore on this Apple Account.":
      "Na tym koncie Apple nie ma nic do przywrócenia.",
  "On Apple TV: Settings > Users and Accounts > your account > Subscriptions.":
      "Na Apple TV: Ustawienia > Użytkownicy i konta > Twoje konto > Subskrypcje.",
  "Scan to read it on your phone":
      "Zeskanuj, aby przeczytać na telefonie",
  "Payment is charged to your Apple Account. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the period. Manage or cancel it in your Apple Account settings.":
      "Płatność jest pobierana z konta Apple. Subskrypcja odnawia się automatycznie, jeśli nie zostanie anulowana co najmniej 24 godziny przed końcem okresu. Zarządzaj nią lub anuluj ją w ustawieniach konta Apple.",
  "{n}-day free trial":
      "Bezpłatny okres próbny: {n} dni",
  "{n}-week free trial":
      "Bezpłatny okres próbny: {n} tyg.",
  "{n}-month free trial":
      "Bezpłatny okres próbny: {n} mies.",
  "{n}-year free trial":
      "Bezpłatny okres próbny: {n} lat",
  "{price} a year":
      "{price} rocznie",
  "{price} a month":
      "{price} miesięcznie",
  "{price} a week":
      "{price} tygodniowo",
  "Not subscribed":
      "Brak subskrypcji",
  "Lifetime: thank you!":
      "Dożywotnio: dziękujemy!",
  "Subscribed":
      "Subskrypcja aktywna",
  "Free trial until {date}":
      "Okres próbny do {date}",
  "Subscribed until {date}":
      "Subskrypcja do {date}",
  "Videos play with the VesperTV subscription. Start the free trial with Subscription below, or later from Settings > Help.":
      "Filmy odtwarzają się z subskrypcją VesperTV. Rozpocznij bezpłatny okres próbny przyciskiem Subskrypcja poniżej lub później w Ustawienia > Pomoc.",
  "Subscription":
      "Subskrypcja",
  "Purchases are turned off on this device (Screen Time).":
      "Zakupy są wyłączone na tym urządzeniu (Czas przed ekranem).",
  "Open Settings > your name > Subscriptions.":
      "Otwórz Ustawienia > Twoje imię i nazwisko > Subskrypcje.",
  "Regions in {country}":
      "Regiony: {country}",
  "Adds this state, province or region's local news. Pick as many as you like. A region with no outlet of its own reads Google News for that place.":
      "Dodaje lokalne wiadomości tego stanu, prowincji lub regionu. Wybierz dowolnie wiele. Region bez własnego medium czyta Google News dla tego miejsca.",
  "Regions in other countries":
      "Regiony w innych krajach",
  "Add a region from another country":
      "Dodaj region z innego kraju",
  "For a region across a border: its local news joins your feed, your country stays the main one.":
      "Dla regionu za granicą: jego lokalne wiadomości dołączają, Twój kraj pozostaje główny.",
  "Read the full story":
      "Czytaj całą wiadomość",
  "This story can't be shown here, scan to read it on your phone.":
      "Tej wiadomości nie da się tu pokazać, zeskanuj, aby przeczytać ją na telefonie.",
  "Read on {outlet}":
      "Czytaj w {outlet}",
  "PiP window style":
      "Styl okna PiP",
  "How the player's PiP plays over other apps. Automatic: VesperTV's own window when the box allows Display over other apps, else Android's picture in picture. Google TV's home screen hides VesperTV's window: pick Android's picture in picture there.":
      "Jak PiP odtwarzacza gra nad innymi aplikacjami. Automatycznie: okno VesperTV, gdy urządzenie pozwala na Wyświetlanie nad innymi aplikacjami, w przeciwnym razie obraz w obrazie Androida. Ekran główny Google TV ukrywa okno VesperTV: wybierz tam obraz w obrazie Androida.",
  "VesperTV's window":
      "Okno VesperTV",
  "Android's picture in picture":
      "Obraz w obrazie Androida",
  "This box doesn't offer it":
      "To urządzenie tego nie oferuje",
  "On this box: {style}.":
      "Na tym urządzeniu: {style}.",
  "No PiP":
      "Brak PiP",
  "Profiles on this device":
      "Profile na tym urządzeniu",
  "The profile in use stays on this device. Switch to another one first.":
      "Używany profil zostaje na tym urządzeniu. Najpierw przełącz się na inny.",
  "At least one profile stays on this device.":
      "Co najmniej jeden profil zostaje na tym urządzeniu.",
  "Choose the profiles this device offers in \"Who is watching?\" and on Home. The others stay in the sync: their favourites and watch history keep syncing, and they can be shown here again at any time. A profile made on another device shows here from the next start.":
      "Wybierz profile, które to urządzenie pokazuje w „Kto ogląda?” i na ekranie głównym. Pozostałe zostają w synchronizacji: ich ulubione i historia dalej się synchronizują i w każdej chwili można je tu znowu pokazać. Profil utworzony na innym urządzeniu pojawi się tu przy następnym uruchomieniu.",
  "Not on this device":
      "Nie na tym urządzeniu",
  "Show here":
      "Pokaż tutaj",
  "It is deleted on every device in sync, also where it is not shown.":
      "Zostanie usunięty na wszystkich zsynchronizowanych urządzeniach, także tam, gdzie nie jest pokazywany.",
  "Show \"{name}\" on this device?":
      "Pokazać „{name}” na tym urządzeniu?",
  "This profile is not on this device. Show it here to switch to it.":
      "Tego profilu nie ma na tym urządzeniu. Pokaż go tutaj, aby się na niego przełączyć.",
  "Show on this device":
      "Pokaż na tym urządzeniu",
  "The profile in use stays on this device.":
      "Używany profil zostaje na tym urządzeniu.",
  "Off: not in \"Who is watching?\" or on Home here. It keeps syncing.":
      "Wyłączone: nie ma go w „Kto ogląda?” ani na ekranie głównym tutaj. Dalej się synchronizuje.",
  "Read it":
      "Przeczytaj na głos",
  "Stop reading":
      "Zatrzymaj czytanie",
  "Volume up":
      "Głośniej",
  "Volume down":
      "Ciszej",
  "Muted":
      "Wyciszony",
  'Box volume':
      "Głośność urządzenia",
  'VesperTV volume':
      "Głośność VesperTV",
  "VesperTV's volume: {n}%":
      "Głośność VesperTV: {n}%",
  "VesperTV's sound is off":
      "Dźwięk VesperTV jest wyłączony",
  'Show on its own row': 'Pokaż we własnym rzędzie',
  'Its games of the next 7 days in {tab}, every competition':
      'Jej mecze z najbliższych 7 dni w {tab}, wszystkie rozgrywki',
  'Touch pad': 'Panel dotykowy',
  'D-pad': 'Krzyżak',
  'Swipe to move, tap for OK': 'Przesuń, aby się poruszać, dotknij, aby OK',
  "This channel's protection (DRM) couldn't be opened on this device, so its picture can't play. Check that your playlist's keys for it are current; if another app plays it here, please report it with a photo of the technical details below.":
      "Nie udało się otworzyć zabezpieczenia (DRM) tego kanału na tym urządzeniu, więc jego obraz nie może być odtworzony. Sprawdź, czy klucze tego kanału w Twojej playliście są aktualne; jeśli inna aplikacja odtwarza go tutaj, zgłoś to ze zdjęciem szczegółów technicznych poniżej.",
  'This event starts at {time}.': 'To wydarzenie zaczyna się o {time}.',
  'This event starts tomorrow at {time}.': 'To wydarzenie zaczyna się jutro o {time}.',
  'This event starts on {date} at {time}.': 'To wydarzenie zaczyna się {date} o {time}.',
  // Update content at a set time (ContentUpdateTime).
  'Update content at a set time': 'Aktualizuj o stałej godzinie',
  'Every playlist and the guide update at this time each day, on every device of your sync (a few minutes apart). Off: only on the schedule above.': 'Każda playlista i przewodnik aktualizują się codziennie o tej godzinie, na każdym urządzeniu Twojej synchronizacji (w odstępie kilku minut). Wyłączone: tylko według harmonogramu powyżej.',
  'No set time': 'Bez stałej godziny',
  // Sync: what each device syncs, the mother ship.
  "Its profiles show here once it has synced with this version of VesperTV.": "Jego profile pojawią się tu, gdy zsynchronizuje się z tą wersją VesperTV.",
  "Your playlists, their guides, channel links and content updates.": "Twoje playlisty, ich przewodniki, powiązania kanałów i aktualizacje treści.",
  "Favourites & groups": "Ulubione i grupy",
  "Favourites, hidden and own groups, group colours and channel order.": "Ulubione, ukryte i własne grupy, kolory grup i kolejność kanałów.",
  "Where you stopped, Continue Watching, the watch list and recent searches.": "Miejsce, w którym skończono, Oglądaj dalej, lista do obejrzenia i ostatnie wyszukiwania.",
  "The look, tabs, Home rows, the guide and every setting not listed here.": "Wygląd, karty, rzędy ekranu głównego, przewodnik i każde ustawienie, którego tu nie ma.",
  "Audio and subtitle choices, the player, Multiview and startup.": "Wybór dźwięku i napisów, odtwarzacz, Multiview i uruchamianie.",
  "Media Hub sources, rows and favourites, and your TMDB key.": "Źródła, rzędy i ulubione Media Hub oraz Twój klucz TMDB.",
  "Leagues, My Teams, channel picks and alerts.": "Ligi, Moje drużyny, wybrane kanały i alerty.",
  "Your music library and V-Musik settings.": "Twoja biblioteka muzyczna i ustawienia V-Musik.",
  "Locked by the mother ship.": "Zablokowane przez statek matkę.",
  "Locked by the mother ship ({name}).": "Zablokowane przez statek matkę ({name}).",
  "Only the mother ship can change another device.": "Tylko statek matka może zmienić inne urządzenie.",
  "Sync {part} again": "Synchronizuj ponownie: {part}",
  "This device's own {part} will be replaced by the synced one.": "To, co to urządzenie ma w „{part}”, zostanie zastąpione wersją zsynchronizowaną.",
  "The own {part} of {device} will be replaced by the synced one.": "To, co {device} ma w „{part}”, zostanie zastąpione wersją zsynchronizowaną.",
  "At least one profile stays on {device}.": "Co najmniej jeden profil zostaje na {device}.",
  "Make this the mother ship": "Ustaw jako statek matkę",
  "The mother ship can change what every device syncs and lock it. Each device can still change its own unless it is locked.": "Statek matka może zmieniać, co synchronizuje każde urządzenie, i to blokować. Każde urządzenie nadal może zmieniać swoje, chyba że jest zablokowane.",
  "What this device syncs": "Co synchronizuje to urządzenie",
  "What {device} syncs": "Co synchronizuje {device}",
  "A part that is off keeps the device's own copy: it isn't sent to your other devices and their changes don't arrive there. Profiles, the parental PIN and sync itself always sync.": "Wyłączona część zachowuje własną kopię urządzenia: nie jest wysyłana do innych urządzeń, a ich zmiany tam nie trafiają. Profile, PIN rodzicielski i sama synchronizacja synchronizują się zawsze.",
  "This device is the mother ship": "To urządzenie jest statkiem matką",
  "Favourites, groups and history then only match playlists added the same way on each device.": "Ulubione, grupy i historia pasują wtedy tylko do playlist dodanych w ten sam sposób na każdym urządzeniu.",
  "Profiles on {device}": "Profile na {device}",
  "Lock this device's choices": "Zablokuj wybory tego urządzenia",
  "It can't change them itself.": "Nie może ich zmienić samo.",
  "Mother ship": "Statek matka",
  "Keeps its own: {parts}": "Zachowuje własne: {parts}",
  // Settings > Sync, its own category (2026-12-17).
  "Sync is off":
      "Synchronizacja jest wyłączona",
  "Sync is full":
      "Synchronizacja jest pełna",
  "Syncing…":
      "Synchronizowanie…",
  "The last sync didn't go through":
      "Ostatnia synchronizacja się nie udała",
  "Waiting for the internet":
      "Czekam na internet",
  "In sync · {time}":
      "Zsynchronizowano · {time}",
  "Every device on this sync. Remove one you no longer use.":
      "Wszystkie urządzenia tej synchronizacji. Usuń to, którego już nie używasz.",
  "Who uses VesperTV on this device?":
      "Kto korzysta z VesperTV na tym urządzeniu?",
  "Send this device's changes and get the others' now.":
      "Wyślij teraz zmiany z tego urządzenia i pobierz zmiany z pozostałych.",
  "Add a device":
      "Dodaj urządzenie",
  "Show a code to type or scan on the other device.":
      "Pokaż kod do wpisania lub zeskanowania na drugim urządzeniu.",
  "What this device syncs and which profiles it shows.":
      "Co synchronizuje to urządzenie i które profile pokazuje.",
  "Where the sync is stored, the recovery code, reset and stop.":
      "Gdzie jest przechowywana synchronizacja, kod odzyskiwania, reset i zatrzymanie.",
  "Answer one question to start syncing.":
      "Odpowiedz na jedno pytanie, aby zacząć synchronizację.",
  "Just me":
      "Tylko ja",
  "Only you use VesperTV here. Your setup follows you to your other devices.":
      "Tylko ty korzystasz tu z VesperTV. Twoje ustawienia pójdą za tobą na inne urządzenia.",
  "My household":
      "Mój dom",
  "Several people use VesperTV here. Everyone's profiles follow to your other devices.":
      "Kilka osób korzysta tu z VesperTV. Profile wszystkich trafią na twoje inne urządzenia.",
  "Turn off a part this device keeps to itself.":
      "Wyłącz część, którą to urządzenie zachowa dla siebie.",
  "Which profiles this device shows.":
      "Które profile pokazuje to urządzenie.",
  "Where the sync is stored":
      "Gdzie jest przechowywana synchronizacja",
  "The way back in if you lose all your devices. Keep it somewhere safe.":
      "Sposób powrotu, jeśli stracisz wszystkie urządzenia. Przechowuj go w bezpiecznym miejscu.",
  "Every other device stops syncing until you add it again.":
      "Wszystkie inne urządzenia przestaną się synchronizować, dopóki nie dodasz ich ponownie.",
  "I have a code from another device":
      "Mam kod z innego urządzenia",
  "Another device already syncs: join it with its code.":
      "Inne urządzenie już się synchronizuje: dołącz do niego jego kodem.",
  "On the other device, open Settings > Sync > I have a code from another device.":
      "Na drugim urządzeniu otwórz Ustawienia > Synchronizacja > Mam kod z innego urządzenia.",
  "This code works for one device, once. Create a new code to add another device.":
      "Ten kod działa dla jednego urządzenia, jeden raz. Utwórz nowy kod, aby dodać kolejne urządzenie.",
  "Sync is on. Your recovery code is in Settings > Sync > Advanced.":
      "Synchronizacja jest włączona. Kod odzyskiwania znajdziesz w Ustawienia > Synchronizacja > Zaawansowane.",
  "This device can change what every device syncs.":
      "To urządzenie może zmieniać, co synchronizuje każde urządzenie.",
  "Keep your playlists, favourites, settings and where you stopped the same on every device. No account needed.":
      "Utrzymuj listy, ulubione, ustawienia i miejsce, w którym skończyłeś, takie same na każdym urządzeniu. Bez konta.",
  "Press OK to sync now.":
      "Naciśnij OK, aby zsynchronizować teraz.",
  "Both devices stay up to date. On the other device: Settings > Sync > Add a device, then enter its code here.":
      "Oba urządzenia pozostają aktualne. Na drugim urządzeniu: Ustawienia > Synchronizacja > Dodaj urządzenie, a potem wpisz tutaj jego kod.",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Add one later with its code in Settings > Sync.":
      "Synchronizacja utrzymuje listy, ulubione, ustawienia i miejsce, w którym skończyłeś, takie same na każdym połączonym urządzeniu. Dodaj urządzenie później jego kodem w Ustawienia > Synchronizacja.",
  // Settings > Sync > Profiles (2026-12-17).
  "a device":
      "urządzenie",
  "Update VesperTV on {names} first":
      "Najpierw zaktualizuj VesperTV na: {names}",
  "Syncs with the household":
      "Synchronizuje się z domem",
  "Its own sync · not synced yet on this device":
      "Własna synchronizacja · jeszcze nie zsynchronizowano na tym urządzeniu",
  "Its own sync · {time}":
      "Własna synchronizacja · {time}",
  "Its own sync":
      "Własna synchronizacja",
  "Its own sync · on 1 device":
      "Własna synchronizacja · na 1 urządzeniu",
  "Its own sync · on {n} devices":
      "Własna synchronizacja · na {n} urządzeniach",
  "Each person's favourites, history and look, and the devices they use.":
      "Ulubione, historia i wygląd każdej osoby oraz urządzenia, z których korzysta.",
  "Sync {name} with the household again":
      "Synchronizuj ponownie {name} z domem",
  "{name}'s favourites, history and look go back into the household's sync. Their own sync ends on every device.":
      "Ulubione, historia i wygląd {name} wracają do synchronizacji domu. Własna synchronizacja kończy się na każdym urządzeniu.",
  "Give {name} their own sync":
      "Daj {name} własną synchronizację",
  "{name}'s favourites, history and look will sync on their own. {name}'s devices join it by themselves.":
      "Ulubione, historia i wygląd {name} będą synchronizowane osobno. Urządzenia {name} dołączą same.",
  "The devices {name} uses, and what each one syncs for them.":
      "Urządzenia, z których korzysta {name}, i co każde z nich synchronizuje dla tej osoby.",
  "Their settings go back into the household's sync.":
      "Ustawienia wracają do synchronizacji domu.",
  "Their favourites, history and look sync on their own.":
      "Ulubione, historia i wygląd synchronizują się osobno.",
  "{name}'s devices":
      "Urządzenia {name}",
  "The devices that show {name}. OK on one: what it syncs for {name}.":
      "Urządzenia, które pokazują {name}. OK na jednym: co synchronizuje dla {name}.",
  "this device":
      "tym urządzeniu",
  "Off for everyone on this device":
      "Wyłączone dla wszystkich na tym urządzeniu",
  "Change this on that device, or from the mother ship":
      "Zmień to na tamtym urządzeniu albo ze statku matki",
  "{name}'s own {part} on {device} will be replaced by the synced one.":
      "Własne {part} użytkownika {name} na {device} zostanie zastąpione zsynchronizowanym.",
  "Remove {name} from this device":
      "Usuń {name} z tego urządzenia",
  "Remove {name} from {device}":
      "Usuń {name} z {device}",
  "{name} no longer shows on {device}. Their settings stay in the sync and on their other devices.":
      "{name} nie będzie już widoczny na {device}. Ustawienia zostają w synchronizacji i na innych urządzeniach.",
  "{name} on {device}":
      "{name} na {device}",
  "A part that is off keeps {name}'s own copy on {device}: it isn't sent to {name}'s other devices and their changes don't arrive there.":
      "Wyłączona część zachowuje własną kopię {name} na {device}: nie trafia na inne urządzenia {name}, a ich zmiany tam nie docierają.",
  // Settings > Sync > Profiles: sharing (2026-12-17).
  "Shared profile":
      "Udostępniony profil",
  "Shared from another home":
      "Udostępniony z innego domu",
  "Change {name}'s key":
      "Zmień klucz {name}",
  "Every TV {name} was shared to stops getting {name}'s favourites and history. {name}'s own devices keep working.":
      "Każdy telewizor, któremu udostępniono {name}, przestaje dostawać ulubione i historię {name}. Urządzenia {name} działają dalej.",
  "Remove from this TV":
      "Usuń z tego telewizora",
  "{name} leaves this TV. Nothing changes in {name}'s own home.":
      "{name} znika z tego telewizora. W domu {name} nic się nie zmienia.",
  "Its settings here go with it. Nothing changes in its own home.":
      "Jego ustawienia tutaj znikają razem z nim. W jego domu nic się nie zmienia.",
  "Share on another TV":
      "Udostępnij na innym telewizorze",
  "Show a code for a TV in another home: only {name} goes there.":
      "Pokaż kod dla telewizora w innym domu: trafi tam tylko {name}.",
  "Stops sharing with every other home's TV at once.":
      "Od razu kończy udostępnianie telewizorom innych domów.",
  "Remove {name} from that TV":
      "Usuń {name} z tamtego telewizora",
  "That TV stops getting {name}'s favourites and history. Sharing again needs a new code.":
      "Tamten telewizor przestaje dostawać ulubione i historię {name}. Ponowne udostępnienie wymaga nowego kodu.",
  "Shared to another home":
      "Udostępniony innemu domowi",
  "Add a profile from another home":
      "Dodaj profil z innego domu",
  "Someone shared their profile with this TV: type its code.":
      "Ktoś udostępnił swój profil temu telewizorowi: wpisz jego kod.",
  "On the other TV: Settings > Sync > Add a profile from another home, then type this code.":
      "Na drugim telewizorze: Ustawienia > Synchronizacja > Dodaj profil z innego domu, a potem wpisz ten kod.",
  "Switch to {name}":
      "Przełącz na {name}",
  "{name} is on this TV now.":
      "{name} jest teraz na tym telewizorze.",
  "That profile is already on {max} devices. Remove it from one of them first.":
      "Ten profil jest już na {max} urządzeniach. Najpierw usuń go z jednego z nich.",
  "Your sync is at its limit of {max} devices. Remove one in Devices to make room.":
      "Twoja synchronizacja osiągnęła limit {max} urządzeń. Usuń jedno w sekcji Urządzenia, aby zrobić miejsce.",
  "That code is wrong or has expired. Ask for a new one on the other TV.":
      "Ten kod jest błędny lub wygasł. Poproś o nowy na drugim telewizorze.",
  "Add the profile":
      "Dodaj profil",
  // Settings > Sync > Profiles: Kids PIN and guardians (2026-12-17).
  "Remove {name}'s PIN":
      "Usuń PIN {name}",
  "Leaving {name} then asks this home's PIN only.":
      "Wyjście z {name} będzie wtedy wymagać tylko PIN-u tego domu.",
  "Give {name} a PIN first: that home doesn't know yours.":
      "Najpierw nadaj {name} PIN: tamten dom nie zna twojego.",
  "Change {name}'s PIN":
      "Zmień PIN {name}",
  "Give {name} their own PIN":
      "Daj {name} własny PIN",
  "Asked when leaving {name}, on every TV. This home's PIN works too.":
      "Wymagany przy wyjściu z {name}, na każdym telewizorze. PIN tego domu też działa.",
  "Guardians":
      "Opiekunowie",
  "a profile":
      "profil",
  "None yet":
      "Jeszcze nikt",
  "Remove {name} as a guardian":
      "Usuń {name} z opiekunów",
  "{name} then needs the PIN to open {kid}'s page.":
      "{name} będzie wtedy potrzebować PIN-u, by otworzyć stronę {kid}.",
  "A guardian can change what {name} may see, {name}'s PIN and key, on any TV, without the PIN.":
      "Opiekun może zmieniać, co {name} może oglądać, PIN i klucz {name}, na każdym telewizorze, bez PIN-u.",
  "OK: remove":
      "OK: usuń",
  "Add a guardian":
      "Dodaj opiekuna",
  "Who looks after {name}?":
      "Kto opiekuje się {name}?",
  // Settings > Sync > Profiles: an old device in the way (2026-12-17).
  "Open Sync > Devices":
      "Otwórz Synchronizacja > Urządzenia",
  // A playlist that belongs to one profile (2026-12-17).
  "Everyone in this home":
      "Wszyscy w tym domu",
  "Just me ({name})":
      "Tylko ja ({name})",
  "Belongs to":
      "Należy do",
  "Who is this playlist for?":
      "Dla kogo jest ta lista?",
  "A playlist for one person shows only on their profile, and goes with them to their other devices.":
      "Lista dla jednej osoby pokazuje się tylko w jej profilu i idzie z nią na inne urządzenia.",
  // Sync words for a person alone (2026-12-17).
  "Syncs with your devices":
      "Synchronizuje się z twoimi urządzeniami",
  "Sync {name} with the others again":
      "Synchronizuj ponownie {name} z resztą",
  "{name}'s favourites, history and look go back into the main sync. Their own sync ends on every device.":
      "Ulubione, historia i wygląd {name} wracają do głównej synchronizacji. Własna synchronizacja kończy się na każdym urządzeniu.",
  "Their settings go back into the main sync.":
      "Ustawienia wracają do głównej synchronizacji.",
  // AI apps add sources (add_source) and keep only some countries.
  'An AI app wants to add the playlist {name} ({host}).': 'Aplikacja AI chce dodać playlistę {name} ({host}).',
  'An AI app wants to add the media server {host}.': 'Aplikacja AI chce dodać serwer multimediów {host}.',
  'An AI app wants to sign in to Plex on this TV.': 'Aplikacja AI chce zalogować się do Plex na tym telewizorze.',
  'An AI app wants to add {count} Media Hub add-ons.': 'Aplikacja AI chce dodać {count} dodatków do Media Hub.',
  'An AI app wants to hide {count} groups of {playlist}.': 'Aplikacja AI chce ukryć {count} grup z {playlist}.',
  // Settings > Appearance > Live TV > Search in hidden groups (2026-12-17).
  "Search in hidden groups": "Szukaj w ukrytych grupach",
  "Search also finds the channels, movies and shows of the groups you hid. Channels you hid one by one and groups locked with the PIN stay out. Never on a Kids profile. Saved for this viewer.":
      "Wyszukiwanie znajduje też kanały, filmy i seriale z grup, które ukryłeś. Kanały ukryte pojedynczo i grupy zablokowane kodem PIN pozostają poza wynikami. Nigdy w profilu dziecięcym. Zapisywane dla tego profilu.",
  // The Sync page: tabs and cards, How sync works (2026-12-18).
  "Five short slides, for someone new to sync.":
      "Pięć krótkich slajdów dla osób, które nie znają synchronizacji.",
  "Start syncing":
      "Zacznij synchronizację",
  "New to sync? See how it works":
      "Nowy? Zobacz, jak to działa",
  "Your sync":
      "Twoja synchronizacja",
  "1 device":
      "1 urządzenie",
  "{n} devices":
      "Urządzenia: {n}",
  "1 profile":
      "1 profil",
  "Computer":
      "Komputer",
  "Device":
      "Urządzenie",
  "VesperTV {version}":
      "VesperTV {version}",
  "Needs the newer VesperTV for profile syncs":
      "Potrzebna nowsza wersja VesperTV do synchronizacji profili",
  "What it syncs":
      "Co synchronizuje",
  "No device limit.":
      "Bez limitu urządzeń.",
  "With your devices":
      "Z twoimi urządzeniami",
  "With the household":
      "Z domem",
  "It syncs with the home that shared it.":
      "Synchronizuje się z domem, który go udostępnił.",
  "Their favourites, history and look sync on their own, to the devices that show this profile.":
      "Ulubione, historia i wygląd synchronizują się osobno, na urządzenia, które pokazują ten profil.",
  "Their favourites, history and look sync to all your devices.":
      "Ulubione, historia i wygląd synchronizują się na wszystkie twoje urządzenia.",
  "Their favourites, history and look sync with the rest of the household.":
      "Ulubione, historia i wygląd synchronizują się z resztą domu.",
  "On {devices}":
      "Na: {devices}",
  "Change how {name} syncs":
      "Zmień synchronizację: {name}",
  "Where it's kept":
      "Gdzie jest przechowywana",
  "Recovery":
      "Odzyskiwanie",
  "How sync works":
      "Jak działa synchronizacja",
  "One setup on every device":
      "Jedna konfiguracja na każdym urządzeniu",
  "Your playlists, favourites and where you stopped watching are the same on each of your devices.":
      "Twoje listy, ulubione i miejsce, w którym skończyłeś, są takie same na każdym urządzeniu.",
  "Adding a device":
      "Dodawanie urządzenia",
  "On a device that already syncs, choose Add a device. On the new one, choose I have a code, then type it or scan it.":
      "Na urządzeniu, które już synchronizuje, wybierz Dodaj urządzenie. Na nowym wybierz Mam kod, potem wpisz go lub zeskanuj.",
  "A device can keep parts to itself":
      "Urządzenie może zachować część dla siebie",
  "For example, a phone can keep its own look and still get your playlists and favourites.":
      "Na przykład telefon może mieć własny wygląd i nadal dostawać twoje listy i ulubione.",
  "A profile syncs with the household, gets its own sync, or is shared with another home.":
      "Profil synchronizuje się z domem, ma własną synchronizację albo jest udostępniony innemu domowi.",
  "Private":
      "Prywatnie",
  "Everything is locked on your devices before it leaves, and the server only keeps it locked. No account. It is kept on VesperTV's server (up to {max} devices) or on your own Tuliprox or Dispatcharr.":
      "Wszystko jest zamykane na twoich urządzeniach, zanim je opuści, a serwer przechowuje to tylko zamknięte. Bez konta. Jest na serwerze VesperTV (do {max} urządzeń) albo na twoim własnym Tuliprox lub Dispatcharr.",
  // Sync: the profile path in the Profiles tab, why sharing waits (2026-12-18).
  "Type the 16-digit code shown on the other home's TV (its Settings > Sync > the Profiles tab > Change how … syncs > Share on another TV).":
      "Wpisz 16-cyfrowy kod pokazany na telewizorze w innym domu (Ustawienia > Synchronizacja > karta Profile > Zmień synchronizację: … > Udostępnij na innym telewizorze).",
  "Sharing and their own sync wait for: {device} (needs the newer VesperTV). Update it or remove it in Devices.":
      "Udostępnianie i własna synchronizacja czekają na: {device} (potrzebuje nowszego VesperTV). Zaktualizuj je albo usuń w Urządzeniach.",
  "Sharing and their own sync wait for: {devices} (they need the newer VesperTV). Update them or remove them in Devices.":
      "Udostępnianie i własna synchronizacja czekają na: {devices} (potrzebują nowszego VesperTV). Zaktualizuj je albo usuń w Urządzeniach.",
  // Settings > Backup & devices > Storage.
  "Clearing posters & pictures…":
      "Usuwanie plakatów i obrazów…",
  "Posters & pictures cleared.":
      "Plakaty i obrazy usunięte.",
  "No turned-off playlist keeps a catalog here.":
      "Żadna wyłączona playlista nie trzyma tu katalogu.",
  "Free space from turned-off playlists?":
      "Zwolnić miejsce po wyłączonych playlistach?",
  "The movies, shows and channel lists of playlists that are turned off (about {size}) are deleted. Turn one back on and it downloads them again at its next content update.":
      "Filmy, seriale i listy kanałów wyłączonych playlist (około {size}) zostaną usunięte. Po ponownym włączeniu playlista pobierze je znowu przy następnej aktualizacji treści.",
  "Free space":
      "Zwolnij miejsce",
  "Freeing space…":
      "Zwalnianie miejsca…",
  "Turned-off playlists cleared.":
      "Wyłączone playlisty wyczyszczone.",
  "Compacting the databases…":
      "Kompaktowanie baz danych…",
  "Not enough free space to compact. Free some space first.":
      "Za mało wolnego miejsca na kompaktowanie. Najpierw zwolnij trochę miejsca.",
  "The catalog is too big to compact safely on this device. Free space from turned-off playlists instead.":
      "Katalog jest za duży, by bezpiecznie go skompaktować na tym urządzeniu. Zamiast tego zwolnij miejsce po wyłączonych playlistach.",
  "The databases are already compact.":
      "Bazy danych są już skompaktowane.",
  "{size} saved.":
      "Zaoszczędzono {size}.",
  "This device is low on space. The options below can help.":
      "Na tym urządzeniu brakuje miejsca. Opcje poniżej mogą pomóc.",
  "VesperTV uses {size}.":
      "VesperTV zajmuje {size}.",
  "VesperTV uses {size}. Free on this device: {free}.":
      "VesperTV zajmuje {size}. Wolne na tym urządzeniu: {free}.",
  "Movies & shows catalog":
      "Katalog filmów i seriali",
  "Posters & pictures":
      "Plakaty i obrazy",
  "Channel lists":
      "Listy kanałów",
  "Live pause copy (while a channel plays)":
      "Kopia pauzy na żywo (gdy kanał gra)",
  "Clear posters & pictures":
      "Usuń plakaty i obrazy",
  "{size}. They download again as they show.":
      "{size}. Pobiorą się znowu, gdy się pojawią.",
  "Free space from turned-off playlists":
      "Zwolnij miejsce po wyłączonych playlistach",
  "About {size}. Asks first; their catalog downloads again if you turn one back on.":
      "Około {size}. Najpierw pyta; ich katalog pobierze się znowu, jeśli włączysz jedną z nich.",
  "Compact the databases now":
      "Skompaktuj bazy danych teraz",
  "Rebuilds the catalog and guide files without their free space ({size} free inside them). On a big catalog it can take a minute or two.":
      "Odbudowuje pliki katalogu i przewodnika bez ich wolnego miejsca ({size} wolnego w środku). Przy dużym katalogu może to potrwać minutę lub dwie.",
  "For small devices (off unless you turn them on)":
      "Dla małych urządzeń (wyłączone, dopóki ich nie włączysz)",
  "Smaller picture cache (about 60 MB)":
      "Mniejsza pamięć obrazów (około 60 MB)",
  "Saves up to {size}. Posters you haven't seen in a while download again when they show, so a row can show empty cards for a moment.":
      "Oszczędza do {size}. Plakaty, których dawno nie widziałeś, pobiorą się znowu, gdy się pojawią, więc rząd może przez chwilę pokazać puste karty.",
  "Compact automatically when idle":
      "Kompaktuj automatycznie w bezczynności",
  "Keeps the catalog and guide files small. It runs only when VesperTV isn't in use, and only when it takes a few seconds; a longer one is left to Compact the databases now.":
      "Utrzymuje małe pliki katalogu i przewodnika. Działa tylko, gdy VesperTV nie jest używany, i tylko gdy zajmie kilka sekund; dłuższe kompaktowanie zostaje dla Skompaktuj bazy danych teraz.",
  "Shorter TV guide":
      "Krótszy przewodnik TV",
  "Catch-up channels keep only the last 2 hours of the guide. Their past programmes come back after the next guide update when you turn this off.":
      "Kanały z catch-up zachowują tylko ostatnie 2 godziny przewodnika. Ich minione programy wrócą po następnej aktualizacji przewodnika, gdy to wyłączysz.",
  "Saves about {size}. Catch-up channels keep only the last 2 hours of the guide, so their past programmes show no names. For people who don't use catch-up.":
      "Oszczędza około {size}. Kanały z catch-up zachowują tylko ostatnie 2 godziny przewodnika, więc ich minione programy nie mają nazw. Dla osób, które nie korzystają z catch-up.",
  "This device is low on space. {path} can help.":
      "Na tym urządzeniu brakuje miejsca. {path} może pomóc.",
  "What VesperTV keeps on this device, and room to free":
      "Co VesperTV trzyma na tym urządzeniu i ile miejsca można zwolnić",
  // Own Movies / TV Shows groups, the streaming-service sort.
  "An AI app wants to add {count} titles to your group {group}.":
      "Aplikacja AI chce dodać {count} tytułów do Twojej grupy {group}.",
  "An AI app wants to remove {count} titles from your group {group}.":
      "Aplikacja AI chce usunąć {count} tytułów z Twojej grupy {group}.",
  "An AI app wants to sort {count} titles into groups by streaming service.":
      "Aplikacja AI chce posortować {count} tytułów w grupy według serwisu streamingowego.",
  "An AI app wants to hide the provider's categories in {tab}.":
      "Aplikacja AI chce ukryć kategorie dostawcy w {tab}.",
  "Sorting titles · {n} of {total}":
      "Sortowanie tytułów · {n} z {total}",
  "Other services":
      "Inne serwisy",
  "Not on a streaming service":
      "W żadnym serwisie streamingowym",
  "Show the provider's categories again":
      "Pokaż ponownie kategorie dostawcy",
  "Stop sorting titles":
      "Zatrzymaj sortowanie tytułów",
  "{group} deleted. Its titles stay in their categories.":
      "Usunięto {group}. Jej tytuły zostają w swoich kategoriach.",
  "Where-to-watch data by JustWatch (via TMDB), not affiliated with VesperTV.":
      "Dane o tym, gdzie obejrzeć, z JustWatch (przez TMDB), niepowiązanego z VesperTV.",
  // Settings > Help > Reset VesperTV (2026-12-18).
  "Your backups and your other devices on the sync stay.":
      "Twoje kopie zapasowe i inne zsynchronizowane urządzenia zostają.",
  "Reset VesperTV":
      "Zresetuj VesperTV",
  "Erase this device and start like a fresh install":
      "Wyczyść to urządzenie i zacznij jak po świeżej instalacji",
  "Reset VesperTV isn't available on a Kids profile.":
      "Resetowanie VesperTV nie jest dostępne w profilu dziecka.",
  "Reset VesperTV is off while someone helps you through Remote assistance.":
      "Resetowanie VesperTV jest wyłączone, gdy ktoś pomaga ci przez zdalną pomoc.",
  "Couldn't erase VesperTV. Nothing was changed.":
      "Nie udało się wyczyścić VesperTV. Nic nie zmieniono.",
  "Settings, playlists, profiles and their photos":
      "Ustawienia, listy, profile i ich zdjęcia",
  "The TV guide and the movie and show catalogs":
      "Przewodnik TV oraz katalogi filmów i seriali",
  "Media Hub sources and every sign-in: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard":
      "Źródła Media Hub i każde logowanie: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard",
  "Recordings and downloads on this device, also those in VesperTV's folder on a USB drive or SD card":
      "Nagrania i pobrane pliki na tym urządzeniu, także te w folderze VesperTV na dysku USB lub karcie SD",
  "Recordings and downloads kept in VesperTV's own storage":
      "Nagrania i pobrane pliki w pamięci VesperTV",
  "Saved pictures, caches and the log":
      "Zapisane obrazy, pamięć podręczna i dziennik",
  "Your backups ({place})":
      "Twoje kopie zapasowe ({place})",
  "Files on a network folder":
      "Pliki w folderze sieciowym",
  "Files on a USB drive or SD card":
      "Pliki na dysku USB lub karcie SD",
  "Your other devices on the sync":
      "Twoje inne zsynchronizowane urządzenia",
  "Close VesperTV and open it again. It starts like a fresh install.":
      "Zamknij VesperTV i otwórz go ponownie. Uruchomi się jak po świeżej instalacji.",
  "Erases everything VesperTV keeps on this device. It then starts like a fresh install.":
      "Usuwa wszystko, co VesperTV trzyma na tym urządzeniu. Potem uruchamia się jak po świeżej instalacji.",
  "What goes":
      "Co zostanie usunięte",
  "What stays":
      "Co zostaje",
  "Make a backup first":
      "Najpierw zrób kopię zapasową",
  "Opens Backup & restore":
      "Otwiera Kopia zapasowa i przywracanie",
  "Also take this device off the sync":
      "Usuń też to urządzenie z synchronizacji",
  "Frees its place for another device. Your other devices keep everything.":
      "Zwalnia jego miejsce dla innego urządzenia. Inne urządzenia zachowują wszystko.",
  "Erasing...":
      "Czyszczenie...",
  "Erase and start fresh":
      "Wyczyść i zacznij od nowa",
  "VesperTV starts again on its own.":
      "VesperTV uruchomi się ponownie sam.",
  "VesperTV closes. Open it again to start fresh.":
      "VesperTV się zamknie. Otwórz go ponownie, aby zacząć od nowa.",
  "Then close VesperTV and open it again.":
      "Potem zamknij VesperTV i otwórz go ponownie.",
  "Erase everything on this device?":
      "Wyczyścić wszystko na tym urządzeniu?",
  "This can't be undone.":
      "Tego nie można cofnąć.",
  "Erase":
      "Wyczyść",
  // Settings > Appearance > Look > Deep blue (2026-12-18).
  "Deep blue":
      "Głęboki błękit",
  "The original look on a deep night-sky blue with golden stars, and now and then a shooting star. Turns Frost theme and OLED black off. Just for this profile.":
      "Oryginalny wygląd na głębokim błękicie nocnego nieba ze złotymi gwiazdami i od czasu do czasu spadającą gwiazdą. Wyłącza Motyw szronu i Czerń OLED. Tylko dla tego profilu.",
  "ESPN refused the VPN helper too: in your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "ESPN odrzucił też pomocnika VPN: w aplikacji VPN wyłącz VesperTV VPN helper z VPN (tunelowanie dzielone).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the VPN helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN odrzucił to połączenie. VPN-y są często blokowane: spróbuj innego serwera VPN, wyłącz VPN albo dodaj pomocnika VPN (Ustawienia > Sports Trak) i wyłącz go z VPN.",
  "Your VPN's address is blocked by the scores service. Add the free VesperTV VPN helper: it asks for the scores on your own connection, while VesperTV and your channels stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Serwis wyników blokuje adres Twojego VPN. Dodaj darmowego pomocnika VPN VesperTV: pobiera wyniki przez Twoje własne połączenie, a VesperTV i kanały zostają w VPN. Potem wyłącz go z VPN w aplikacji VPN.",
  "Your VPN's address is blocked by the music service. Add the free VesperTV VPN helper: it looks songs up on your own connection, while VesperTV and your music stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Serwis muzyczny blokuje adres Twojego VPN. Dodaj darmowego pomocnika VPN VesperTV: wyszukuje utwory przez Twoje własne połączenie, a VesperTV i muzyka zostają w VPN. Potem wyłącz go z VPN w aplikacji VPN.",
  "Your VPN helper only does scores. Update it so V-Musik can look songs up through it too.":
      "Twój pomocnik VPN obsługuje tylko wyniki. Zaktualizuj go, by V-Musik też wyszukiwał przez niego utwory.",
  "The VPN helper is installed but still inside the VPN. In your VPN app, leave VesperTV VPN helper out of the VPN: look for split tunneling, apps to bypass or exclude apps.":
      "Pomocnik VPN jest zainstalowany, ale wciąż w VPN. W aplikacji VPN wyłącz VesperTV VPN helper z VPN: szukaj tunelowania dzielonego, omijania aplikacji lub wykluczania aplikacji.",
  "Add the VPN helper":
      "Dodaj pomocnika VPN",
  "Update the VPN helper":
      "Zaktualizuj pomocnika VPN",
  "Open VPN settings":
      "Otwórz ustawienia VPN",
  "Open your VPN app and look for split tunneling (apps to bypass).":
      "Otwórz aplikację VPN i znajdź tunelowanie dzielone (omijanie aplikacji).",
  "Music refused on this VPN":
      "Muzyka odrzucona w tym VPN",
  "VPN helper installed":
      "Pomocnik VPN zainstalowany",
  "ESPN, where Sports Trak gets its scores, and V-Musik's song lookups refuse most VPN servers. The free VesperTV VPN helper is a small separate app: leave it out of your VPN (split tunneling) and those requests skip the VPN, while VesperTV, your channels and your music stay in it. It only does that, only for VesperTV.":
      "ESPN, skąd Sports Trak bierze wyniki, i wyszukiwanie utworów V-Musik odrzucają większość serwerów VPN. Darmowy pomocnik VPN VesperTV to mała osobna aplikacja: wyłącz go z VPN (tunelowanie dzielone), a te zapytania ominą VPN, podczas gdy VesperTV, kanały i muzyka w nim zostaną. Robi tylko to, tylko dla VesperTV.",
  "The VPN helper is installed. In your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "Pomocnik VPN jest zainstalowany. W aplikacji VPN wyłącz VesperTV VPN helper z VPN (tunelowanie dzielone).",
  "A QR code for a phone on the same Wi-Fi: live charts of the stream playing on this TV (download speed against what it needs, buffer, freezes, reconnects, source switches), the last 5, 15 or 60 minutes. The player's Stream info shows the same code.":
      "Kod QR dla telefonu w tej samej sieci Wi-Fi: wykresy na żywo strumienia odtwarzanego na tym telewizorze (prędkość pobierania wobec tego, czego potrzebuje, bufor, zamrożenia, ponowne połączenia, zmiany źródła), z ostatnich 5, 15 lub 60 minut. Informacje o strumieniu w odtwarzaczu pokazują ten sam kod.",
  "Channel":
      "Kanał",
  "Connections in use":
      "Używane połączenia",
  "Delivery vs real time":
      "Dostarczanie a czas rzeczywisty",
  "Frozen picture":
      "Zamrożony obraz",
  "Live charts of the stream playing here":
      "Wykresy na żywo strumienia odtwarzanego tutaj",
  "Live charts on your phone (same Wi-Fi)":
      "Wykresy na żywo na telefonie (ta sama sieć Wi-Fi)",
  "Longest wait for data (60 s)":
      "Najdłuższe czekanie na dane (60 s)",
  "Nothing is playing on the TV.":
      "Na telewizorze nic nie gra.",
  "Nothing yet.":
      "Jeszcze nic.",
  "Picture changed":
      "Obraz się zmienił",
  "Rebuffer":
      "Buforowanie",
  "Reconnect":
      "Ponowne połączenie",
  "Restart loop":
      "Pętla restartów",
  "Scan the code with a phone on the same Wi-Fi: it shows the stream playing on this TV, live: download speed against what the stream needs, the buffer, waits, freezes, reconnects and source switches, over the last 5, 15 or 60 minutes. Nothing leaves your home network, and it stops by itself 15 minutes after the phone closes it.":
      "Zeskanuj kod telefonem w tej samej sieci Wi-Fi: pokazuje na żywo strumień odtwarzany na tym telewizorze: prędkość pobierania wobec tego, czego potrzebuje strumień, bufor, czekanie, zamrożenia, ponowne połączenia i zmiany źródła, z ostatnich 5, 15 lub 60 minut. Nic nie opuszcza Twojej sieci domowej, a panel zatrzymuje się sam 15 minut po zamknięciu go na telefonie.",
  "Screen":
      "Ekran",
  "Source switch":
      "Zmiana źródła",
  "Source switch in the stream":
      "Zmiana źródła w strumieniu",
  "Stop the dashboard":
      "Zatrzymaj panel",
  "Stream dashboard":
      "Panel strumienia",
  "Stream dashboard on your phone":
      "Panel strumienia na telefonie",
  "The TV stopped the dashboard. Open it again on the TV.":
      "Telewizor zatrzymał panel. Otwórz go ponownie na telewizorze.",
  "Time jump":
      "Skok czasu",
  "Waiting for the TV…":
      "Czekam na telewizor…",
  "What happened":
      "Co się stało",
  "Average":
      "Średnio",
  "Highest":
      "Maksimum",
  "Lowest":
      "Minimum",
  "Compare":
      "Porównaj",
  "Live charts":
      "Wykresy na żywo",
  "Longest wait for data":
      "Najdłuższe oczekiwanie na dane",
  "Played for {time}":
      "Odtwarzano przez {time}",
  "Switch to another source of this channel to compare them here.":
      "Przełącz na inne źródło tego kanału, aby je tu porównać.",
  "Bits per pixel":
      "Bity na piksel",
  "Copy {n}":
      "Kopia {n}",
  "Data per pixel per frame: higher = less compressed. Compare it between copies with the same frame rate, or read it with fps.":
      "Dane na piksel na klatkę: więcej = mniejsza kompresja. Porównuj między kopiami o tej samej liczbie klatek albo czytaj razem z fps.",
  "{n} min":
      "{n} min",
  "Add {name} to":
      "Dodaj {name} do",
  "Added to {group}":
      "Dodano do {group}",
  "Already in {group}":
      "Już w {group}",
  "Your own groups are full: remove some titles first.":
      "Twoje grupy są pełne: najpierw usuń kilka tytułów.",
  "{group} created. Hold OK on a movie or show > Add to group… to add titles.":
      "Utworzono {group}. Przytrzymaj OK na filmie lub serialu > Dodaj do grupy…, aby dodać tytuły.",
  "These channels can't be moved here.":
      "Tych kanałów nie można tu przenieść.",
  "Favourites are sorted A–Z: pick Revert to original order to move.":
      "Ulubione są posortowane od A do Z: wybierz Przywróć oryginalną kolejność, aby je przenosić.",
  "The ticked channels aren't in this group.":
      "Zaznaczonych kanałów nie ma w tej grupie.",
  "Move {count} channels to":
      "Przenieś {count} kanałów do",
  "{count} moved to {group}":
      "Przeniesiono {count} do {group}",
  "Hide these groups":
      "Ukryj te grupy",
  "{count} groups hidden":
      "Ukryto {count} grup",
  "Groups are sorted A–Z: switch to Provider order to move.":
      "Grupy są posortowane od A do Z: przełącz na Kolejność dostawcy, aby je przenosić.",
  "Switch {tv} to your profile first, then try again.":
      "Najpierw przełącz {tv} na swój profil, potem spróbuj ponownie.",
  "{phone} wants to play for {profile}. Switch to {profile} first.":
      "{phone} chce odtworzyć coś dla profilu {profile}. Najpierw przełącz na {profile}.",
  "another profile":
      "inny profil",
};

/// The texts that name debrid, torrent, usenet or Stremio-style add-on
/// services: never in an App Store build (`kAppStoreBinary`, lib/l10n/l10n.dart;
/// App Review 2.5.19, 2026-12-03).
const Map<String, String> kPlStreams = {
  "Catalogs from Cinemeta": "Katalogi z Cinemeta",
  "Posters and episode details may still use Cinemeta when this is off.":
      "Plakaty i szczegóły odcinków mogą nadal korzystać z Cinemeta, gdy ta opcja jest wyłączona.",
  "The Media Hub tab shows films and series from sources you add here. Any source that follows the catalog/stream add-on format works; a source that only offers streams by IMDb id gets its posters and episodes from Cinemeta. Only direct video links are played; torrent links are ignored.":
      "Karta Media Hub pokazuje filmy i seriale ze źródeł dodanych tutaj. Działa każde źródło zgodne z formatem dodatków katalog/strumień; źródło oferujące tylko strumienie według identyfikatora IMDb pobiera plakaty i odcinki z Cinemeta. Odtwarzane są tylko bezpośrednie linki wideo; linki torrent są ignorowane.",
  "Debrid accounts": "Konta debrid",
  "To watch with your Real-Debrid or TorBox account, add a Media Hub source that uses it, such as Torrentio or AIOStreams set up with your debrid key. Its movies and shows then appear in the Media Hub.":
      "Aby oglądać z kontem Real-Debrid lub TorBox, dodaj źródło Media Hub, które z niego korzysta, np. Torrentio lub AIOStreams skonfigurowane z Twoim kluczem debrid. Jego filmy i seriale pojawią się wtedy w Media Hub.",
  "Optional. Some debrid sources answer Play with a short \"being downloaded\" video while your account fetches the title. With your key here, VesperTV asks your account directly and puts a \"Ready\" tag on the poster as soon as the title is there. Without a key it still works: VesperTV asks the source again every minute.":
      "Opcjonalne. Niektóre źródła debrid odpowiadają na Odtwórz krótkim wideo „pobieranie w toku”, gdy Twoje konto pobiera tytuł. Z Twoim kluczem tutaj VesperTV pyta bezpośrednio Twoje konto i dodaje znacznik „Gotowe” na plakacie, gdy tylko tytuł jest dostępny. Bez klucza też działa: VesperTV pyta źródło ponownie co minutę.",
  "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Kept in VesperTV and only used to read your downloads list.":
      "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (klucz API). Przechowywane w VesperTV i używane tylko do odczytu listy pobrań.",
  "Real-Debrid API token": "Token API Real-Debrid",
  "TorBox API key": "Klucz API TorBox",
  "Check your source or debrid account (plan limits, active downloads), or pick another stream.":
      "Sprawdź źródło lub konto debrid (limity planu, aktywne pobierania) albo wybierz inny strumień.",
  "Import from Stremio": "Importuj ze Stremio",
  "Couldn't reach Stremio. Check your internet connection.":
      "Nie udało się połączyć ze Stremio. Sprawdź połączenie z internetem.",
  "Couldn't read your Stremio add-ons. Try again.":
      "Nie udało się odczytać Twoich dodatków Stremio. Spróbuj ponownie.",
  "Copy the add-ons from your Stremio account. Nothing is changed on your Stremio account.":
      "Skopiuj dodatki ze swojego konta Stremio. Na koncie Stremio nic się nie zmienia.",
  "Then sign in to Stremio there. This page continues on its own.":
      "Następnie zaloguj się tam do Stremio. Ta strona przechodzi dalej sama.",
  "Your Stremio account has no add-ons VesperTV can copy.":
      "Twoje konto Stremio nie ma dodatków, które VesperTV może skopiować.",
  "Your Stremio add-ons. Untick any you don't want.":
      "Twoje dodatki Stremio. Odznacz te, których nie chcesz.",
  "Show Cinemeta catalog": "Pokaż katalog Cinemeta",
  "Show the default Popular, New and Featured rows and Cinemeta search results. Turn off to browse only your own catalogs. Posters and episode details may still use Cinemeta.":
      "Pokazuj domyślne wiersze Popularne, Nowe i Polecane oraz wyniki wyszukiwania Cinemeta. Wyłącz, aby przeglądać tylko własne katalogi. Plakaty i szczegóły odcinków mogą nadal korzystać z Cinemeta.",
  "A link, Stremio, a media server or Trakt / Simkl":
      "Link, Stremio, serwer multimediów lub Trakt / Simkl",
  "By luckynumb3rs (stremio-perfect-setup). Its tiles show once your AIOMetadata has the same catalogs.":
      "Autor: luckynumb3rs (stremio-perfect-setup). Jego kafelki pojawią się, gdy Twoje AIOMetadata będzie miało te same katalogi.",
  "Torrents only": "Tylko torrenty",
  "Only torrent links were found, and {app} can't play torrents. Turn on a debrid service (Real-Debrid, TorBox…) in the add-on's settings so it sends direct links.":
      "Znaleziono tylko linki torrent, a {app} nie odtwarza torrentów. Włącz usługę debrid (Real-Debrid, TorBox…) w ustawieniach dodatku, aby podawał bezpośrednie linki.",
  "Usenet only": "Tylko usenet",
  "Only usenet streams were found, and {app} plays usenet on Android only for now. Here, set the add-on to a usenet service that sends links (TorBox, Easynews, NzbDAV…).":
      "Znaleziono tylko strumienie usenet, a {app} na razie odtwarza usenet tylko na Androidzie. Tutaj ustaw w dodatku usługę usenet, która wysyła linki (TorBox, Easynews, NzbDAV…).",
  "Opening the usenet file…": "Otwieranie pliku usenet…",
  "New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta's catalog.":
      "Nowe premiery cyfrowe filmów i seriali w Media Hub, z każdym dodatkiem, który odtwarza tytuły z IMDb. Działa z katalogiem Cinemeta lub bez niego.",
  // V-Musik's account and import, and Android-only YouTube texts.
  "On Fire TV sticks, a trailer that needs YouTube's own player plays full screen.":
      "Na kijach Fire TV zwiastun, który wymaga odtwarzacza YouTube, odtwarza się na pełnym ekranie.",
  "On: {app} can learn buttons like TV, YouTube or Prime. They keep their usual job outside {app}.":
      "Włączone: {app} może nauczyć się przycisków takich jak TV, YouTube czy Prime. Poza {app} działają jak zwykle.",
  "Off: to use buttons like TV, YouTube or Prime, turn on \"{name}\" in Android's Accessibility settings.":
      "Wyłączone: aby używać przycisków takich jak TV, YouTube czy Prime, włącz „{name}” w ustawieniach ułatwień dostępu Androida.",
  "To use buttons like TV, YouTube or Prime, add the free \"{name}\" add-on, a small separate app. Press OK to download and install it.":
      "Aby używać przycisków takich jak TV, YouTube czy Prime, dodaj darmowy dodatek „{name}”, małą osobną aplikację. Naciśnij OK, aby go pobrać i zainstalować.",
  "YouTube won't play trailers on this connection: it asks to confirm you're not a bot. Using a VPN? Try another server, or turn it off.":
      "YouTube nie odtwarza zwiastunów na tym połączeniu: prosi o potwierdzenie, że nie jesteś botem. Używasz VPN? Spróbuj innego serwera albo go wyłącz.",
  "Import from Spotify":
      "Importuj ze Spotify",
  "A public Spotify playlist or album: its songs are found on YouTube Music and saved as your playlist.":
      "Publiczna playlista lub album ze Spotify: utwory zostaną znalezione w YouTube Music i zapisane jako Twoja playlista.",
  "Spotify link":
      "Link do Spotify",
  "Spotify playlist or album link":
      "Link do playlisty lub albumu ze Spotify",
  "That isn't a Spotify playlist or album link.":
      "To nie jest link do playlisty ani albumu ze Spotify.",
  "Couldn't read that Spotify link. Is the playlist public?":
      "Nie udało się odczytać tego linku ze Spotify. Czy playlista jest publiczna?",
  "Turns loud songs down to YouTube Music's level.":
      "Ścisza głośne utwory do poziomu YouTube Music.",
  "From YouTube Music.":
      "Z YouTube Music.",
  "YouTube Music didn't answer. Check the connection and try again.":
      "YouTube Music nie odpowiada. Sprawdź połączenie i spróbuj ponownie.",
  "YouTube Music didn't answer. Try again.":
      "YouTube Music nie odpowiada. Spróbuj ponownie.",
  "The music service is refusing this network: it asks to confirm you're not a bot. Try another network, like your phone's hotspot or a VPN. Already on a VPN? Try another server.":
      "Serwis muzyczny odrzuca tę sieć: prosi o potwierdzenie, że nie jesteś botem. Spróbuj innej sieci, na przykład hotspotu z telefonu albo VPN. Już używasz VPN? Spróbuj innego serwera.",
  "Removes the V-Musik tab (music from YouTube Music).":
      "Usuwa kartę V-Musik (muzyka z YouTube Music).",
  "Spotify shows a playlist's first 100 songs: the rest weren't imported.":
      "Spotify pokazuje tylko pierwsze 100 utworów playlisty: reszta nie została zaimportowana.",
  "Signed out of YouTube Music on this device.":
      "Wylogowano z YouTube Music na tym urządzeniu.",
  "YouTube Music account":
      "Konto YouTube Music",
  "Signed in to YouTube Music":
      "Zalogowano w YouTube Music",
  "Add songs played here to my YouTube history":
      "Dodawaj utwory odtwarzane tutaj do mojej historii YouTube",
  "YouTube Music's own Quick picks then learn from what you play in V-Musik.":
      "Szybkie wybory w YouTube Music uczą się wtedy z tego, co odtwarzasz w V-Musik.",
  "YouTube Music signed this device out. Sign in again to see your own music.":
      "YouTube Music wylogowało to urządzenie. Zaloguj się ponownie, aby zobaczyć własną muzykę.",
  "Optional: sign in to see your own Quick picks and mixes, liked songs, playlists, albums and artists from YouTube Music.":
      "Opcjonalnie: zaloguj się, aby zobaczyć własne Szybkie wybory i miksy, polubione utwory, playlisty, albumy i wykonawców z YouTube Music.",
  "Checking with YouTube Music…":
      "Sprawdzanie w YouTube Music…",
  "Sign in to YouTube Music for {tv}":
      "Zaloguj się do YouTube Music dla {tv}",
  "Link YouTube Music on {tv}":
      "Połącz YouTube Music na {tv}",
  "Your YouTube Music playlists":
      "Twoje playlisty YouTube Music",
  "Your YouTube Music albums":
      "Twoje albumy YouTube Music",
  "Artists you follow on YouTube Music":
      "Wykonawcy, których obserwujesz w YouTube Music",
  "YouTube Music account, bars, sound":
      "Konto YouTube Music, paski, dźwięk",
  "Your whole library, one playlist, or through YouTube Music":
      "Cała Twoja biblioteka, jedna playlista lub przez YouTube Music",
  "Importing from Spotify: {n} of {total}":
      "Importowanie ze Spotify: {n} z {total}",
  "Your whole Spotify library":
      "Cała Twoja biblioteka Spotify",
  "Liked Songs, every playlist, saved albums and artists, from Spotify's own data download.":
      "Polubione utwory, wszystkie playlisty, zapisane albumy i wykonawcy, z własnego pobrania danych ze Spotify.",
  "Through your YouTube Music account":
      "Przez Twoje konto YouTube Music",
  "A transfer service copies Spotify to YouTube Music; sign in here and it shows in Library.":
      "Usługa transferu kopiuje Spotify do YouTube Music; zaloguj się tutaj, a zobaczysz to w Bibliotece.",
  "That isn't Spotify's data download. Pick the ZIP from Spotify's email.":
      "To nie są dane pobrane ze Spotify. Wybierz plik ZIP z e-maila od Spotify.",
  "V-Musik finds every song on YouTube Music and fills your Library: Liked Songs, playlists, saved albums and artists. Nothing is sent to VesperTV, and no Spotify sign-in is needed.":
      "V-Musik znajduje każdy utwór w YouTube Music i wypełnia Twoją Bibliotekę: polubione utwory, playlisty, zapisane albumy i wykonawców. Nic nie jest wysyłane do VesperTV, a logowanie do Spotify nie jest potrzebne.",
  "1. Ask Spotify for your data":
      "1. Poproś Spotify o swoje dane",
  "On spotify.com: Account > Privacy > Download your data. Tick Account data and ask for it. Spotify emails you a link when it's ready; it can take a few days.":
      "Na spotify.com: Account > Privacy > Download your data. Zaznacz Account data i złóż prośbę. Spotify wyśle Ci e-mailem link, gdy dane będą gotowe; może to potrwać kilka dni.",
  "Spotify's privacy page":
      "Strona prywatności Spotify",
  "Scan this with your phone, on the same Wi-Fi, and pick the ZIP from Spotify's email.":
      "Zeskanuj to telefonem, w tej samej sieci Wi-Fi, i wybierz plik ZIP z e-maila od Spotify.",
  "The ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Plik ZIP z e-maila od Spotify (my_spotify_data.zip) lub pliki JSON z jego wnętrza.",
  "Start my Quick picks from what I played on Spotify":
      "Oprzyj moje Szybkie wybory na utworach odtwarzanych na Spotify",
  "Also add them to my YouTube Music account":
      "Dodaj je też do mojego konta YouTube Music",
  "Liked Songs and playlists, so the YouTube Music app has them too.":
      "Polubione utwory i playlisty, aby miała je też aplikacja YouTube Music.",
  "Each song is looked up on YouTube Music, so a big library takes a while ({n} songs). You can leave this page: it carries on while VesperTV is open.":
      "Każdy utwór jest wyszukiwany w YouTube Music, więc duża biblioteka zajmuje trochę czasu ({n} utworów). Możesz opuścić tę stronę: import trwa, dopóki VesperTV jest otwarty.",
  "Finding your songs on YouTube Music: {n} of {total}":
      "Szukanie Twoich utworów w YouTube Music: {n} z {total}",
  "Adding to your YouTube Music account: {n} of {total}":
      "Dodawanie do Twojego konta YouTube Music: {n} z {total}",
  "{found} of {total} songs found on YouTube Music.":
      "Znaleziono {found} z {total} utworów w YouTube Music.",
  "Your Quick picks start from what you played on Spotify.":
      "Twoje Szybkie wybory opierają się na utworach, które odtwarzasz na Spotify.",
  "On your YouTube Music account: {liked} liked songs, {playlists} playlists.":
      "Na Twoim koncie YouTube Music: {liked} polubionych utworów, {playlists} playlist.",
  "YouTube Music stopped answering part way. Import the same file again later: only what's missing is added.":
      "YouTube Music przestał odpowiadać w połowie. Zaimportuj ten sam plik ponownie później: dodawane jest tylko to, czego brakuje.",
  "Not found on YouTube Music ({n})":
      "Nie znaleziono w YouTube Music ({n})",
  "1. Copy Spotify to YouTube Music":
      "1. Skopiuj Spotify do YouTube Music",
  "A transfer service such as TuneMyMusic or Soundiiz copies your Spotify playlists and liked songs to your YouTube Music account. Do it on your phone or computer. Their free plans copy a limited number of songs.":
      "Usługa transferu, taka jak TuneMyMusic lub Soundiiz, kopiuje Twoje playlisty i polubione utwory ze Spotify na Twoje konto YouTube Music. Zrób to na telefonie lub komputerze. Ich darmowe plany kopiują ograniczoną liczbę utworów.",
  "2. Sign in to YouTube Music here":
      "2. Zaloguj się tutaj w YouTube Music",
  "Your YouTube Music playlists, albums and artists show in Library, with Liked Music among the playlists.":
      "Twoje playlisty, albumy i wykonawcy z YouTube Music pojawią się w Bibliotece, a wśród playlist także polubione utwory.",
  "Send your Spotify data to {tv}":
      "Wyślij swoje dane ze Spotify do {tv}",
  "Pick the ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Wybierz plik ZIP z e-maila od Spotify (my_spotify_data.zip) lub pliki JSON z jego wnętrza.",
  "Signed out by YouTube Music: sign in again":
      "YouTube Music wylogował Cię: zaloguj się ponownie",
  "V-Musik downloads no songs: they play from YouTube Music.":
      "V-Musik nie pobiera utworów: odtwarzane są z YouTube Music.",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Add-ons, by their link (it ends with manifest.json). Several links at once work too.":
      "Dodatki przez ich link (kończy się na manifest.json). Kilka linków naraz też działa.",
  "Import from Stremio: sign in once, then pick your add-ons.":
      "Importuj ze Stremio: zaloguj się raz, potem wybierz swoje dodatki.",
  "V-Musik is the music tab. Sign in for your own quick picks, playlists and library, or bring your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik to karta z muzyką. Zaloguj się, by mieć własne szybkie wybory, playlisty i bibliotekę, albo przenieś swoje playlisty ze Spotify. Obie rzeczy są opcjonalne i zostają w ustawieniach V-Musik.",
  "V-Musik is the music tab. Connect your YouTube Music account to bring in your quick picks, playlists, likes and library, or import your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik to karta z muzyką. Połącz swoje konto YouTube Music, by przenieść szybkie wybory, playlisty, polubione utwory i bibliotekę, albo zaimportuj swoje playlisty ze Spotify. Obie rzeczy są opcjonalne i zostają w ustawieniach V-Musik.",
  "Connect YouTube Music":
      "Połącz YouTube Music",
};
