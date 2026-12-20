/// Ukrainian UI strings, keyed by the English text in the code (see l10n.dart).
///
/// Machine-authored, not native-reviewed. Keep every `{placeholder}` exactly as in the key.
/// `{s}` is an English-style plural "s" filled in by the code; Ukrainian plurals
/// don't work that way, so those strings are rephrased without it (often "Label: {n}").
/// A key ending in `#few` is the form for 2-4 (22-24, ...) and `#one` the form for
/// 21, 31, ... (not 11), both used by `trPlural`; the plain "other" key is for 5 and more.
const Map<String, String> kUk = {
  'Channel link':
      'Посилання на канал',
  'Copy link':
      'Копіювати посилання',
  'Link copied':
      'Посилання скопійовано',
  'Channel not found for this link':
      'Канал за цим посиланням не знайдено',
  'Title not found for this link':
      'За цим посиланням не знайдено фільм чи серіал',
  "Titles opened from other apps":
      "Фільми й серіали з інших застосунків",
  "When another app (a launcher such as Vesper Home) opens a movie or show that both Media Hub and your playlists have: ask each time, or open its Media Hub page or its playlist page right away. A title only one of them has opens there.":
      "Коли інший застосунок (лаунчер, як-от Vesper Home) відкриває фільм чи серіал, який є і в Media Hub, і у ваших плейлистах: питати щоразу або одразу відкривати його сторінку в Media Hub чи сторінку в плейлисті. Те, що є лише в одному з них, відкривається там.",
  "My playlists":
      "Мої плейлисти",
  'Opening this link on an Android device with VesperTV plays this channel. Use it in a remote or automation app.':
      'Якщо відкрити це посилання на пристрої Android з VesperTV, увімкнеться цей канал. Використовуйте його в застосунку пульта або автоматизації.',
  "New episodes": "Нові епізоди",
  "Notify me": "Сповістити мене",
  "NEW": "НОВЕ",
  "Airs today": "Виходить сьогодні",
  "Airs tomorrow": "Виходить завтра",
  "Airs in {count} days": "Виходить через {count} дн.",
  "{code} is available": "Доступна версія {code}",
  "{count} new episodes - {code} is available":
      "Нових епізодів: {count} - доступна версія {code}",
  "You'll be told when a new episode is out":
      "Ви отримаєте сповіщення, коли вийде новий епізод",
  "New episode alerts off for this show":
      "Сповіщення про нові епізоди цього серіалу вимкнено",
  "This show's Media Hub source was removed.":
      "Джерело Media Hub для цього серіалу видалено.",
  "Discord": "Discord",
  "Direct support through Discord": "Пряма підтримка через Discord",
  "Questions, help with setup, feature ideas and release news: join the VesperTV community on Discord.":
      "Запитання, допомога з налаштуванням, ідеї та новини про випуски: приєднуйтеся до спільноти VesperTV у Discord.",
  "VesperTV is free, with no ads. See how you can help keep it running.":
      "VesperTV безкоштовний і без реклами. Дізнайтеся, як допомогти йому працювати далі.",
  "Show a test popup": "Показати тестове сповіщення",
  "A sample goal alert for 8 seconds.":
      "Приклад сповіщення про гол на 8 секунд.",
  "Guide": "Телегід",
  "Live TV guide layout, full-screen video, compact rows":
      "Вигляд телегіда, відео на весь екран, компактні рядки",
  "{n} titles": "Назв: {n}",
  "No game at this time": "Зараз немає гри",
  "Wide cards": "Широкі картки",
  "Movies and TV Shows rows show bigger 16:9 cards with the backdrop. A title without one shows its poster until the provider sends it.":
      "Рядки «Фільми» та «Серіали» показують більші картки 16:9 з фоновим зображенням. Назва без нього показує постер, доки провайдер його не надішле.",
  "Open groups as expanded catalog": "Відкривати групи як розгорнутий каталог",
  "Movies and TV Shows groups open the full poster grid instead of the rows.":
      "Групи фільмів і серіалів відкривають повну сітку постерів замість рядків.",
  "Compact guide": "Компактний телегід",
  "Shorter Timeline rows so more channels fit in the same space.":
      "Нижчі рядки шкали часу, щоб у тому ж місці вміщалося більше каналів.",
  "Preview on highlight": "Перегляд при виділенні",
  "The channel you stop on plays in the preview and in Home's mini player, without pressing OK. OK again opens it full screen.":
      "Канал, на якому ви зупинилися, грає в попередньому перегляді та в міні-плеєрі на головній без натискання OK. Ще одне OK відкриває його на весь екран.",
  "Transparent popups": "Прозорі сповіщення",
  "Reminders and goal alerts lose their background and outline, keeping only the logo and text.":
      "Нагадування та сповіщення про голи втрачають фон і рамку, залишаються лише логотип і текст.",
  "Use with playlist": "Використати з плейлистом",
  "Save EPG URL": "Зберегти URL EPG",
  "Custom EPG URL saved.": "Власний URL EPG збережено.",
  "Custom EPG URL cleared.": "Власний URL EPG очищено.",
  "Pick a playlist, then paste a third-party XMLTV link. Leave it blank to use the guide of that playlist. A channel is only filled in when the ids in the feed match the playlist.":
      "Виберіть плейлист, а потім вставте посилання XMLTV від стороннього джерела. Залиште порожнім, щоб використовувати телегід цього плейлиста. Канал заповнюється лише тоді, коли ідентифікатори у джерелі збігаються з плейлистом.",
  "Prefer higher-quality channels among game matches":
      "Віддавати перевагу якіснішим каналам серед збігів гри",
  "On by default. Your saved channel choices still come first. Turn this off to keep the usual match order. Saved for this viewer.":
      "Увімкнено за замовчуванням. Ваш збережений вибір каналів усе одно йде першим. Вимкніть, щоб залишити звичайний порядок збігів. Зберігається для цього глядача.",
  "Lock touch controls": "Заблокувати сенсорне керування",
  "Unlock touch controls": "Розблокувати сенсорне керування",
  "Touch controls locked": "Сенсорне керування заблоковано",
  "Add {imdb_id} or {tmdb_id} where the title goes.":
      "Додайте {imdb_id} або {tmdb_id} там, де має бути назва.",
  "Custom posters": "Власні постери",
  "Custom posters off: Media Hub shows the sources' posters.":
      "Власні постери вимкнено: Media Hub показує постери джерел.",
  "Example: {url}": "Приклад: {url}",
  "Media Hub posters from a poster service":
      "Постери Media Hub із сервісу постерів",
  "Poster address": "Адреса постерів",
  "Saved. Media Hub posters now come from this address.":
      "Збережено. Постери Media Hub тепер беруться з цієї адреси.",
  "Show Media Hub posters from a poster service of your choice, for example one that adds ratings. Paste its poster address with {imdb_id} (or {tmdb_id}) where the title goes; include your own key if the service needs one.":
      "Показуйте постери Media Hub із сервісу постерів на ваш вибір, наприклад такого, що додає рейтинги. Вставте його адресу постерів із {imdb_id} (або {tmdb_id}) там, де має бути назва; додайте власний ключ, якщо сервіс його потребує.",
  "Turn off": "Вимкнути",
  "When a title has no matching ID, its normal poster is shown. Leave empty to turn it off.":
      "Якщо для назви немає відповідного ID, показується її звичайний постер. Залиште порожнім, щоб вимкнути.",
  "Add your TMDB key for collections and cast credits":
      "Додайте ключ TMDB для колекцій і акторського складу",
  "Airs {date}": "Виходить {date}",
  "All sources": "Усі джерела",
  "Any source": "Будь-яке джерело",
  "Auto-play preferred stream": "Автоматично відтворювати бажаний потік",
  "Cast and credits": "Актори та знімальна група",
  "Collection": "Колекція",
  "Continue series": "Продовжити серіал",
  "Could not load credits.": "Не вдалося завантажити акторський склад.",
  "Could not load this title. Try again.":
      "Не вдалося завантажити цю назву. Спробуйте ще раз.",
  "Customize": "Налаштувати",
  "Customize Media Hub": "Налаштувати Media Hub",
  "Customize rows": "Налаштувати рядки",
  "Explore more": "Більше",
  "Explore this genre": "Більше в цьому жанрі",
  "Hide a row without disabling its playback source.":
      "Приховати рядок, не вимикаючи його джерело відтворення.",
  "Hide row": "Приховати рядок",
  "If no stream matches, choose one manually. Format and language information comes from your sources.":
      "Якщо жоден потік не підходить, виберіть його вручну. Дані про формат і мову надходять із ваших джерел.",
  "Leave empty to reset": "Залиште порожнім, щоб скинути",
  "Loading": "Завантаження",
  "Loading recommendations…": "Завантаження рекомендацій…",
  "Looking for streams…": "Пошук потоків…",
  "Maximum quality": "Максимальна якість",
  "Any language": "Будь-яка мова",
  "Any quality": "Будь-яка якість",
  "Media Hub audio language": "Мова звуку Media Hub",
  "More like this": "Схоже",
  "No compatible source for this title. Add a playback source in Media Hub settings.":
      "Немає сумісного джерела для цієї назви. Додайте джерело відтворення в налаштуваннях Media Hub.",
  "No credits found.": "Акторський склад не знайдено.",
  "No results": "Немає результатів",
  "No streams": "Немає потоків",
  "Pin row": "Закріпити рядок",
  "Playback preferences": "Налаштування відтворення",
  "Prefer SDR": "Віддавати перевагу SDR",
  "Preferred source": "Бажане джерело",
  "Rename row": "Перейменувати рядок",
  "Results": "Результати",
  "Retry recommendations": "Повторити рекомендації",
  "Search sources": "Шукати в джерелах",
  "Show row": "Показати рядок",
  "Sources": "Джерела",
  "Servers": "Сервери",
  "Sources · searching…": "Джерела · пошук…",
  "Unavailable": "Недоступно",
  "subtitles": "субтитри",
  "Key stats": "Ключова статистика",
  "Latest goal": "Останній гол",
  "Last play": "Остання дія",
  "Game situation": "Ситуація в грі",
  "OK: watch here  ·  Hold: pick the channel":
      "OK: дивитися тут  ·  Утримувати: вибрати канал",
  "Click: watch here  ·  Hold: pick the channel":
      "Клік: дивитися тут  ·  Утримувати: вибрати канал",
  "Open full Live TV": "Відкрити весь «Ефір»",
  "Launch with profiles selector": "Запуск із вибором профілю",
  "Also behind \"Who is watching?\"": "Також за «Хто дивиться?»",
  "Shows while your profile is highlighted. Needs Launch with profiles selector (Settings > Profiles & startup).":
      "Показується, поки виділено ваш профіль. Потрібен «Запуск із вибором профілю» (Налаштування > Профілі та запуск).",
  "Choose a profile after the splash, before the app opens. Applies from the next start.":
      "Вибір профілю після заставки, перед відкриттям застосунку. Діє з наступного запуску.",
  "Lock": "Блокування",
  "Lock with PIN": "Блокувати PIN-кодом",
  "Opening this profile asks for the parental PIN. After VesperTV starts or was left for a while, it shows \"Who is watching?\" instead.":
      "Відкриття цього профілю запитує батьківський PIN. Після запуску VesperTV або коли його залишили на деякий час, натомість з'являється «Хто дивиться?».",
  "Lock profiles again": "Знову блокувати профілі",
  "For profiles with Lock with PIN on: how long VesperTV can be left before it shows \"Who is watching?\" again.":
      "Для профілів з увімкненим «Блокувати PIN-кодом»: скільки часу VesperTV може бути залишеним, перш ніж знову з'явиться «Хто дивиться?».",
  "Every time VesperTV is left": "Щоразу, коли виходять з VesperTV",
  "After 1 minute": "Через 1 хвилину",
  "After {n} minutes": "Через {n} хвилин",
  "After 1 hour": "Через 1 годину",
  "Who is watching?": "Хто дивиться?",
  "Choose your profile to get started.": "Виберіть профіль, щоб почати.",
  "Welcome, {name}": "Вітаємо, {name}",
  "Could not switch profile. Please try again.":
      "Не вдалося змінити профіль. Спробуйте ще раз.",
  "Sports Mode": "Спортивний режим",
  "Make Sports Trak your home, with your top five leagues at the side.":
      "Зробіть Sports Trak своєю головною сторінкою з п'ятьма головними лігами збоку.",
  "Could not change Sports Mode. Try again.":
      "Не вдалося змінити спортивний режим. Спробуйте ще раз.",
  "Enabled": "Увімкнено",
  "Media server": "Медіасервер",
  "Tracker lists": "Списки трекерів",
  "Catalogs only": "Лише каталоги",
  "Streams only": "Лише потоки",
  "Catalogs + streams": "Каталоги + потоки",
  "Provides video playback": "Надає відтворення відео",
  "Refresh Media Hub after changing Other.":
      "Оновіть Media Hub після зміни «Інше».",
  "Playback sources": "Джерела відтворення",
  "These sources provide the video when you press Play.":
      "Ці джерела надають відео, коли ви натискаєте «Відтворити».",
  "No playback sources yet.": "Ще немає джерел відтворення.",
  "Catalogs & lists": "Каталоги та списки",
  "Discover titles here; playback comes from your sources above.":
      "Знаходьте назви тут; відтворення надходить із ваших джерел вище.",
  "Popular · New · Featured": "Популярне · Нове · Рекомендоване",
  "Catalogs for stream-only sources": "Каталоги для джерел лише з потоками",
  "Hold OK on Enabled to remove a source.":
      "Утримуйте OK на «Увімкнено», щоб видалити джерело.",
  "Show under Other keeps a source behind the Other genre filter in Movies and TV Shows.":
      "«Показувати в Інше» тримає джерело за фільтром жанру «Інше» у фільмах і серіалах.",
  "Remove from history": "Видалити з історії",
  "Automatically play the largest file":
      "Автоматично відтворювати найбільший файл",
  "Use the largest known file size when starting a title. Resume keeps your selected stream.":
      "Під час запуску назви використовувати найбільший відомий розмір файлу. Продовження зберігає вибраний потік.",
  "IPTV copies in Sources": "Копії IPTV у джерелах",
  "Faster downloads for big files": "Швидше завантаження великих файлів",
  "Big movie files (4K remuxes) download over up to 3 connections at once when one connection is slower than the movie needs, so a slow server doesn't freeze the picture.":
      "Великі файли фільмів (4K-ремукси) завантажуються через до 3 з'єднань одночасно, коли одне повільніше, ніж потрібно фільму, щоб повільний сервер не заморожував зображення.",
  "When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.":
      "Коли ви запускаєте фільм або епізод із Media Hub, список джерел також пропонує той самий заголовок із ваших IPTV-плейлистів (за назвою й роком або за id TMDB). Типово вимкнено.",
  "Prefer highest quality": "Віддавати перевагу найвищій якості",
  "Remind me for every game: {team}": "Нагадувати про кожну гру: {team}",
  "Stop team reminders: {team}": "Зупинити нагадування команди: {team}",
  "Remind me": "Нагадати",
  "Cancel reminder": "Скасувати нагадування",
  "15 minutes before and at game time (while VesperTV is open)":
      "За 15 хвилин до гри та на її початку (поки VesperTV відкрито)",
  "Reminder set": "Нагадування встановлено",
  "Reminder cancelled": "Нагадування скасовано",
  "Could not save reminder.": "Не вдалося зберегти нагадування.",
  "This game has already started.": "Ця гра вже почалася.",
  "Your team: {home} vs {away}": "Ваша команда: {home} – {away}",
  "Starts in 15 minutes": "Початок через 15 хвилин",
  "Is about to start": "Ось-ось почнеться",
  "Display": "Екран",
  "Match the TV to the video's frame rate and resolution":
      "Підлаштовувати телевізор під частоту кадрів і роздільність відео",
  "Match frame rate": "Підлаштовувати частоту кадрів",
  "Switches the TV to the video's frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again. Leaving the app gives the TV its own setting back.":
      "Перемикає телевізор на частоту кадрів відео через кілька секунд після початку (50 Гц для британських і європейських каналів, 24 Гц для фільмів) для плавного руху. Екран на секунду-дві темніє, поки телевізор перемикається; канали з тією ж частотою більше не перемикаються. Після виходу із застосунку телевізор повертається до власних налаштувань.",
  "Only switch between 50 and 60 Hz": "Перемикати лише між 50 і 60 Гц",
  "Films at 24 frames per second keep the current rate, so fewer switches.":
      "Фільми з 24 кадрами на секунду зберігають поточну частоту, тож перемикань менше.",
  "Match resolution": "Підлаштовувати роздільність",
  "Switches the TV to the video's resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.":
      "Перемикає телевізор на роздільність відео (1080p, 4K…), щоб масштабував телевізор. Вимкнено: цей пристрій масштабує кожне відео до своєї поточної роздільності.",
  "Stream HDR": "HDR потоку",
  "No (SDR)": "Ні (SDR)",
  "Home": "Головна",
  "Today's games": "Сьогоднішні ігри",
  "Recent channels": "Нещодавні канали",
  "Recent recordings": "Нещодавні записи",
  "Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.":
      "Ваші останні записи в рядку на Головній. OK відтворює запис, утримуйте OK, щоб відтворити або видалити його. Лише для цього профілю.",
  "Favourite channels": "Улюблені канали",
  "New movies": "Нові фільми",
  "New TV shows": "Нові серіали",
  "Series": "Серіал",
  "Series{tab}": "Серіали{tab}",
  "Open by default": "Відкривати за замовчуванням",
  "Move": "Перемістити",
  "Move to More": "Перемістити в Більше",
  "Move to tabs": "Перемістити до вкладок",
  "Open by default…": "Відкривати за замовчуванням…",
  "Reset tab order": "Скинути порядок вкладок",
  "Tab order": "Порядок вкладок",
  "Tab order (left column)": "Порядок вкладок (ліва колонка)",
  "On Demand": "За запитом",
  "On Demand opens on": "За запитом відкриває",
  "Movie": "Фільм",
  "Move row up": "Перемістити рядок вище",
  "Move row down": "Перемістити рядок нижче",
  "Hide this row": "Приховати цей рядок",
  "Edit Home rows…": "Змінити рядки головної…",
  "Home rows": "Рядки головної",
  "Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.":
      "Тут поки нічого немає. Подивіться канал, фільм або серіал, і він з'явиться на головній.",
  "Native video surface (beta)": "Нативна відеоповерхня (бета)",
  "Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.":
      "Показує зображення так, як це роблять нативні ТВ-застосунки, — для HDR, що виглядає блідим, або зелених спалахів під телегідом (Fire TV Cube, NVIDIA Shield). Перезапустіть застосунок після зміни. Якщо зображення немає, воно не на місці або меню виглядають неправильно, вимкніть це й надішліть нам журнал.",
  "Close the app completely and open it again to apply this change.":
      "Повністю закрийте застосунок і відкрийте знову, щоб застосувати цю зміну.",
  "Green flicker fix (test)": "Виправлення зеленого мерехтіння (тест)",
  "For green flashes on the picture while the guide or a menu is over it (NVIDIA Shield). Unlike Compatibility video it keeps HDR. Applies from the next channel. If the guide or menus disappear behind the video, turn it off.":
      "Для зелених спалахів на зображенні, коли поверх нього телегід або меню (NVIDIA Shield). На відміну від «Сумісного відео» зберігає HDR. Діє з наступного каналу. Якщо телегід або меню зникають за відео, вимкніть це.",
  "Automatic: on for this device.":
      "Автоматично: увімкнено для цього пристрою.",
  "1 hour": "1 година",
  "{h} hours": "Годин: {h}",
  "Sort groups": "Сортувати групи",
  "Provider order": "Порядок провайдера",
  "Name A–Z": "Назва А–Я",
  "Name Z–A": "Назва Я–А",
  "Starting...": "Запуск...",
  "Content updated": "Вміст оновлено",
  "Startup failed:\n{bootstrapError}": "Помилка запуску:\n{bootstrapError}",
  "Retry": "Повторити",
  "Your catalog has never been fully synced.":
      "Ваш каталог ще ніколи не синхронізувався повністю.",
  "Your catalog was last fully synced earlier today.":
      "Останню повну синхронізацію каталогу виконано сьогодні.",
  "Your catalog was last fully synced {days} day{s} ago.":
      "Останню повну синхронізацію каталогу виконано {days} дн. тому.",
  "Update content now?": "Оновити вміст зараз?",
  "This can take a few minutes on a large catalog. Skipping opens the app with what's already cached.":
      "На великому каталозі це може зайняти кілька хвилин. «Пропустити» відкриває застосунок із тим, що вже збережено.",
  "Skip for now": "Пропустити",
  "Update": "Оновити",
  "Loading movies & TV shows...": "Завантаження фільмів і серіалів...",
  "Connecting to server...": "Підключення до сервера...",
  "Updating Content": "Оновлення вмісту",
  "{done} / {total} categories": "{done} / {total} категорій",
  "This happens every few days to keep your catalog current — everyday launches open straight in.":
      "Це відбувається раз на кілька днів, щоб каталог був актуальним, — щоденні запуски відкриваються одразу.",
  "Re-checks every visible category for new content. This can take a few minutes on a large catalog.":
      "Повторно перевіряє кожну видиму категорію на новий вміст. На великому каталозі це може зайняти кілька хвилин.",
  "Cancel": "Скасувати",
  "Multiview": "Мультиперегляд",
  "Layout": "Макет",
  "2 channels": "2 канали",
  "4 channels": "4 канали",
  "= audio — click a channel to switch":
      "= звук · клацніть канал, щоб перемкнути",
  "Reload": "Перезавантажити",
  "Change channel": "Змінити канал",
  "Remove": "Видалити",
  "Search channels...": "Пошук каналів...",
  "Before you start": "Перед початком",
  "Every screen in Multiview is its own connection to your provider. Your playlist must allow at least as many connections as screens you open (see Max connections in Playlist Manager).\n\nIf two screens share an account that allows only one connection, they keep kicking each other off and will freeze or buffer. Tip: use channels from different playlists, one per account.\n\nA screen that freezes restarts on its own. If it doesn't, press OK on it and choose Reload.":
      "Кожен екран у мультиперегляді — окреме підключення до вашого провайдера. Ваш плейлист має дозволяти щонайменше стільки підключень, скільки екранів ви відкриваєте (див. «Макс. підключень» у Менеджері плейлистів).\n\nЯкщо два екрани використовують обліковий запис, який дозволяє лише одне підключення, вони постійно вибиватимуть один одного й зависатимуть або буферизуватимуть. Порада: використовуйте канали з різних плейлистів, по одному на обліковий запис.\n\nЕкран, що завис, перезапускається сам. Якщо ні, натисніть на ньому OK і виберіть «Перезавантажити».",
  "Don't show this again": "Більше не показувати",
  "OK": "OK",
  "Couldn't start that channel": "Не вдалося запустити цей канал",
  "This box can't decode this many full-HD screens at once. Close a screen, or pick an HD or SD version of a channel.":
      "Цей пристрій не може декодувати стільки екранів Full HD одночасно. Закрийте екран або виберіть HD чи SD версію каналу.",
  "For 3 or 4 screens, 720p channels play smoothest.":
      "Для 3 або 4 екранів найплавніше грають канали 720p.",
  "Screen {n} now plays a 720p copy: {name}":
      "Екран {n} тепер відтворює копію 720p: {name}",
  "Multiview frame saver": "Економія кадрів у мультиперегляді",
  "Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can't keep up.":
      "Екрани мультиперегляду без звуку пропускають кожен другий кадр (канал 50 кадр/с грає з 25), тож пристрій може декодувати більше екранів одночасно. Екран зі звуком завжди показує всі кадри. Авто: лише коли пристрій не встигає.",
  "Always": "Завжди",
  "Auto (on)": "Авто (увімк.)",
  "Frame saver": "Економія кадрів",
  "Frame saver on: silent screens skip every other frame so this box can keep up.":
      "Економію кадрів увімкнено: екрани без звуку пропускають кожен другий кадр, щоб цей пристрій встигав.",
  "Full screen": "На весь екран",
  "Windowed": "У вікні",
  "4 screens": "4 екрани",
  "1 + 3 screens": "1 + 3 екрани",
  "Move to the big screen": "Перемістити на великий екран",
  "Swap mode": "Режим обміну",
  "SWAP": "ОБМІН",
  "Arrows swap · OK or Back to finish":
      "Стрілки — обмін · OK або «Назад» — завершити",
  "2 screens": "2 екрани",
  "= audio — Select to switch, hold Select for options":
      "= звук — Select, щоб перемкнути, утримуйте Select для параметрів",
  "Pick a channel": "Виберіть канал",
  "No channels found": "Каналів не знайдено",
  "Open in Multiview": "Відкрити в мультиперегляді",
  "Recall — recently watched": "Повернення · нещодавно переглянуті",
  "No other live channels watched yet this session.":
      "У цьому сеансі ще не переглядали інших каналів.",
  "Recall — go back to a recent channel":
      "Повернення · назад до нещодавнього каналу",
  "Remove from favorites": "Видалити з улюбленого",
  "Add to favorites": "Додати до улюбленого",
  "Reload channel": "Перезавантажити канал",
  "Previous episode": "Попередній епізод",
  "Next episode": "Наступний епізод",
  "Ending now": "Закінчується",
  "{minutes} min left": "Залишилось {minutes} хв",
  "Back": "Назад",
  "Fit to screen": "Вписати в екран",
  "Fill screen": "Заповнити екран",
  "Closed captions (CC) — if the channel broadcasts them":
      "Субтитри (CC) — якщо канал їх транслює",
  "Up Next": "Далі",
  "Playing in {countdown}s": "Відтворення через {countdown} с",
  "Playing now...": "Відтворюється...",
  "Play now": "Відтворити зараз",
  "Dismiss": "Закрити",
  "Select a channel to start watching": "Виберіть канал, щоб почати перегляд",
  "Switch to {p}: {name}": "Перемкнути на {p}: {name}",
  "Switch to {playlistName}: {name}": "Перемкнути на {playlistName}: {name}",
  "Technical details": "Технічні подробиці",
  "This is a Dolby Vision video, and this device can't play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.":
      "Це відео Dolby Vision, а цей пристрій не може відтворити такий тип Dolby Vision. Виберіть версію без DV (HDR10 або SDR), якщо вона є у вашому джерелі.",
  "This channel is protected (DRM) and couldn't be unlocked. The keys in your playlist may be out of date, or this device can't play this kind of protection.":
      "Цей канал захищений (DRM), і його не вдалося розблокувати. Ключі у вашому плейлисті можуть бути застарілими, або цей пристрій не підтримує такий тип захисту.",
  "The server sent an empty answer instead of the video. This channel may only play in its own country.":
      "Сервер надіслав порожню відповідь замість відео. Можливо, цей канал працює лише у своїй країні.",
  "This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.":
      "Цей потік постійно обривався й перезапускався, тому відтворення зупинено. Спробуйте канал ще раз трохи згодом або виберіть інший.",
  "This device's video decoder couldn't play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.":
      "Відеодекодер цього пристрою не зміг відтворити цей потік — імовірно, 4K HDR (HEVC 10-біт). Якщо ваш провайдер пропонує HD-версію (не 4K) цього каналу чи назви, спробуйте її. Якщо інший застосунок відтворює цей потік на цьому пристрої, повідомте нам із фото технічних подробиць нижче.",
  "Playback error:\n{raw}": "Помилка відтворення:\n{raw}",
  "Server error {code}": "Помилка сервера {code}",
  "The provider's server had a problem. Try again in a moment.":
      "На сервері провайдера сталася проблема. Спробуйте ще раз трохи згодом.",
  "The provider refused the stream: check that your account is active and not already in use on another device.":
      "Провайдер відхилив потік: перевірте, що ваш обліковий запис активний і не використовується на іншому пристрої.",
  "The provider has no stream at this address: the channel or title may have been removed.":
      "У провайдера немає потоку за цією адресою: канал або назву могли видалити.",
  "The provider rejected the request.": "Провайдер відхилив запит.",
  "Couldn't reach the provider's server. Check your internet connection, or the server may be down.":
      "Не вдалося зв'язатися із сервером провайдера. Перевірте інтернет-з'єднання, або сервер може не працювати.",
  "Couldn't find the provider's server address. Check your internet connection or DNS settings, or try again later.":
      "Не вдалося знайти адресу сервера провайдера. Перевірте інтернет-з'єднання чи налаштування DNS або спробуйте пізніше.",
  "Subtitles": "Субтитри",
  "1 game": "1 гра",
  "{live} live": "У прямому ефірі: {live}",
  "Leagues with games": "Ліги з іграми",
  "All leagues": "Усі ліги",
  "{n} games": "Ігор: {n}",
  "{n} games · {live} live": "Ігор: {n} · в ефірі: {live}",
  "No games": "Немає ігор",
  "Favourite networks": "Улюблені телемережі",
  "Favourite this network": "Додати телемережу до улюбленого",
  "Remove from favourite networks": "Видалити з улюблених телемереж",
  "Networks": "Телемережі",
  "Other sports channels": "Інші спортивні канали",
  "On now": "Зараз в ефірі",
  "Programmes": "Передачі",
  "No channel matches these filters.":
      "Жоден канал не відповідає цим фільтрам.",
  "No sports channels found in your playlists.":
      "У ваших плейлистах не знайдено спортивних каналів.",
  "Empty list: hold OK on any channel card to add it here.":
      "Список порожній: утримуйте OK на будь-якій картці каналу, щоб додати її сюди.",
  "OK · Full screen   Hold OK · Pick a channel   Back · Stop":
      "OK · На весь екран   Утримувати OK · Вибрати канал   Назад · Стоп",
  "OK · Preview   Hold OK · Pick a channel or add to a list":
      "OK · Перегляд   Утримувати OK · Вибрати канал або додати до списку",
  "See all": "Усі",
  "Update automatically": "Оновлювати автоматично",
  "Live stream format: HLS": "Формат прямого потоку: HLS",
  "Off: MPEG-TS (default, fastest start). On: HLS, like the HLS option in TiviMate. Plays about 10 seconds further behind live, but hides servers that send live TV in bursts. Applies from the next channel.":
      "Вимк.: MPEG-TS (за замовчуванням, найшвидший старт). Увімк.: HLS, як параметр HLS у TiviMate. Відстає від прямого ефіру приблизно на 10 секунд, але приховує сервери, що надсилають ефір ривками. Діє з наступного каналу.",
  "On: when an update is due, it runs at launch without asking. Off: the app asks \"Update content now?\" first.":
      "Увімк.: коли настає час оновлення, воно запускається під час старту без запитання. Вимк.: застосунок спершу питає «Оновити вміст зараз?».",
  "Open on": "Відкривати на",
  "{section}. Where the app opens after starting. With \"Resume last channel in full screen\" on, the channel then plays in the background instead.":
      "{section}. Де відкривається застосунок після запуску. Якщо ввімкнено «Продовжувати останній канал на весь екран», канал тоді грає у фоні.",
  "Subtitle size": "Розмір субтитрів",
  "Enter a name first": "Спершу введіть назву",
  "Dolby Vision (profile {p}, no HDR10 fallback)":
      "Dolby Vision (профіль {p}, без резерву HDR10)",
  "Dolby Vision (profile {p}, HDR10 compatible)":
      "Dolby Vision (профіль {p}, сумісний з HDR10)",
  "Dolby Vision (profile {p}, HLG compatible)":
      "Dolby Vision (профіль {p}, сумісний з HLG)",
  "Dolby Vision (profile {p})": "Dolby Vision (профіль {p})",
  "Extra small": "Дуже малий",
  "Small": "Малий",
  "Normal": "Звичайний",
  "Large": "Великий",
  "Extra large": "Дуже великий",
  "Off": "Вимк.",
  "Forced": "Примусові",
  "Online": "Онлайн",
  "Search online subtitles": "Шукати субтитри онлайн",
  "From your add-ons (Settings > Playlists & sources > Online subtitles)":
      "З ваших додатків (Налаштування > Плейлисти та джерела > Онлайн-субтитри)",
  "Online subtitles": "Онлайн-субтитри",
  "No subtitles found for this title.": "Для цієї назви субтитрів не знайдено.",
  "Couldn't download that subtitle. Try another.":
      "Не вдалося завантажити ці субтитри. Спробуйте інші.",
  "Add-ons": "Додатки",
  "Online subtitles in more languages": "Онлайн-субтитри більшою кількістю мов",
  "Remove {name}?": "Видалити {name}?",
  "That link isn't a subtitle add-on (only subtitle add-ons are supported).":
      "Це посилання не є додатком субтитрів (підтримуються лише додатки субтитрів).",
  "That add-on is already in the list.": "Цей додаток уже є у списку.",
  "{name} added.": "{name} додано.",
  "Add-ons find subtitles online for movies and episodes, in many languages. They are free community services, separate from your provider — VesperTV only uses them for subtitles. Turn one on, then pick \"Search online subtitles\" in the player's Subtitles button.":
      "Додатки знаходять субтитри онлайн для фільмів і епізодів багатьма мовами. Це безкоштовні спільнотні сервіси, окремі від вашого провайдера, — VesperTV використовує їх лише для субтитрів. Увімкніть один, а потім виберіть «Шукати субтитри онлайн» на кнопці «Субтитри» в плеєрі.",
  "Subtitle add-ons": "Додатки субтитрів",
  "Subtitles in 60+ languages from OpenSubtitles.org":
      "Субтитри понад 60 мовами з OpenSubtitles.org",
  "Hold OK to remove": "Утримуйте OK, щоб видалити",
  "Add an add-on": "Додати додаток",
  "Add-on link (ends with manifest.json)":
      "Посилання на додаток (закінчується на manifest.json)",
  "Only subtitle add-ons work here. When one is on, the title and episode you are watching are sent to it to find subtitles; nothing else is shared.":
      "Тут працюють лише додатки субтитрів. Коли такий увімкнено, йому надсилається назва та епізод, які ви дивитеся, щоб знайти субтитри; нічого іншого не передається.",
  "Looking for {language} subtitles…": "Пошук субтитрів ({language})…",
  "No {language} subtitles for this title.":
      "Немає субтитрів ({language}) для цієї назви.",
  "No {language} subtitles online for this title.":
      "Немає онлайн-субтитрів ({language}) для цієї назви.",
  "Track {id}": "Доріжка {id}",
  "Audio {n}": "Звук {n}",
  "Audio Track": "Звукова доріжка",
  "Audio track": "Звукова доріжка",
  "Sort": "Сортування",
  "Default": "За замовчуванням",
  "A to Z": "А–Я",
  "Z to A": "Я–А",
  "Rating (high to low)": "Рейтинг (від високого)",
  "Date added/updated": "Дата додавання/оновлення",
  "Fetching TMDB release dates... {done}/{total}":
      "Отримання дат виходу з TMDB... {done}/{total}",
  "Added to Favorites": "Додано до улюбленого",
  "Removed from Favorites": "Видалено з улюбленого",
  "No items in this group.": "У цій групі нічого немає.",
  "Re-checks your M3U playlist URL(s) for new content.":
      "Повторно перевіряє URL ваших M3U-плейлистів на новий вміст.",
  "Set your playlist source in Settings first.":
      "Спершу вкажіть джерело плейлиста в налаштуваннях.",
  "Continue Watching": "Продовжити перегляд",
  "Search": "Пошук",
  "Update content": "Оновити вміст",
  "Update EPG now": "Оновити EPG зараз",
  "Settings": "Налаштування",
  "No TV shows found. Pick a category on the left.":
      "Серіалів не знайдено. Виберіть категорію ліворуч.",
  "No channels found.": "Каналів не знайдено.",
  "Loading playlist...": "Завантаження плейлиста...",
  "Failed to load playlist.": "Не вдалося завантажити плейлист.",
  "Open Settings": "Відкрити налаштування",
  "{p}% watched": "Переглянуто {p}%",
  "Resume": "Продовжити",
  "Play": "Відтворити",
  "Restart": "Спочатку",
  "Failed to load episodes.": "Не вдалося завантажити епізоди.",
  "Your provider has no episodes for this show. If it is also in Movies, play it from there.":
      "Ваш провайдер не має епізодів цього серіалу. Якщо він є також у Фільмах, відтворіть його звідти.",
  "No episodes found.": "Епізодів не знайдено.",
  "Season {season}": "Сезон {season}",
  "Expand catalog": "Розгорнути каталог",
  "Expand collection": "Розгорнути колекцію",
  "Draw the menus inside the app window": "Малювати меню у вікні застосунку",
  "On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.":
      "Увімкнено за замовчуванням. Вимкнення дає меню окремий шар, який деякі пристрої малюють плавніше, але інші тоді показують недомальовані кадри (чорна нижня частина з нерівним краєм), коли канал грає в телегіді чи на головній. Перезапустіть застосунок після зміни.",
  "Keep groups open": "Тримати групи відкритими",
  "The TV tab's groups stay open beside the channels after you pick one.":
      "Групи вкладки «ТБ» залишаються відкритими біля каналів після вибору.",
  "Show channels while moving through groups":
      "Показувати канали під час переходу між групами",
  "The channels of the group you move onto show right away, without pressing OK.":
      "Канали групи, на яку ви переходите, показуються одразу, без натискання OK.",
  "Quality on the preview": "Якість у попередньому перегляді",
  "HD, FHD or 4K and the frame rate in a corner of the guide's preview.":
      "HD, FHD або 4K і частота кадрів у куті попереднього перегляду телегіда.",
  "Keep the side panel open": "Тримати бічну панель відкритою",
  "Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.":
      "Ліворуч у повноекранному плеєрі відкриває бічну панель (Останні канали, Мої команди, Зараз в ефірі). Увімк.: вона залишається відкритою після вибору каналу. «Назад» закриває її.",
  "Switch channels while moving in the side panel":
      "Перемикати канали під час руху бічною панеллю",
  "The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.":
      "Канал змінюється, коли виділення зупиняється на ньому, без натискання OK. Бічна панель залишається відкритою.",
  "NFL RedZone button": "Кнопка NFL RedZone",
  "The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.":
      "Кнопка RedZone біля «Турнірної таблиці», показується, коли в плейлисті є канал NFL RedZone. Зберігається для цього глядача.",
  "Hide this button": "Приховати цю кнопку",
  "Settings > {tab} brings it back.": "Налаштування > {tab} повертає її.",
  "Enter a full http(s):// link to an XMLTV file.":
      "Введіть повне посилання http(s):// на файл XMLTV.",
  "This guide is already in the list.": "Цей телегід уже є у списку.",
  "Five extra guides at most.": "Не більше п'яти додаткових телегідів.",
  "Guide added. Updating the guide…": "Телегід додано. Оновлення телегіда…",
  "Guide removed.": "Телегід видалено.",
  "More guides for this playlist": "Більше телегідів для цього плейлиста",
  "They load after the guide of the playlist, in this order. A channel an earlier guide already fills keeps it, so these only fill the gaps. A channel is filled when the ids in the feed match it, or once you assign it a guide channel.":
      "Вони завантажуються після телегіда плейлиста в цьому порядку. Канал, який уже заповнив попередній телегід, зберігає його, тож ці лише заповнюють прогалини. Канал заповнюється, коли ідентифікатори в джерелі збігаються з ним або коли ви призначите йому канал телегіда.",
  "Another guide (XMLTV) URL": "URL іншого телегіда (XMLTV)",
  "Add guide": "Додати телегід",
  "Oldest": "Найстаріші",
  "Most popular": "Найпопулярніші",
  "Filter": "Фільтр",
  "Catalog": "Каталог",
  "Decade": "Десятиліття",
  "Clear filters": "Очистити фільтри",
  "Loading every title…": "Завантаження всіх назв…",
  "These titles carry nothing to filter by.":
      "У цих назв немає даних для фільтрування.",
  "Finding years…": "Пошук років…",
  "No titles match these filters.": "Жодна назва не відповідає цим фільтрам.",
  "{n}s": "{n}-ті",
  "Year": "Рік",
  "All years": "Усі роки",
  "Browse": "Огляд",
  "Playlist": "Плейлист",
  "Previous": "Попередній",
  "Next": "Наступний",
  "Loading...": "Завантаження...",
  "Loading…": "Завантаження…",
  "No recently added movies yet": "Ще немає нещодавно доданих фільмів",
  "Loading movie categories...": "Завантаження категорій фільмів...",
  "No recently added shows yet": "Ще немає нещодавно доданих серіалів",
  "Loading TV show categories...": "Завантаження категорій серіалів...",
  "What's New": "Що нового",
  "Switch Profile": "Змінити профіль",
  "Restricted": "Обмежено",
  "Search everything...": "Шукати все...",
  "Search everything... (press OK to type)":
      "Шукати все... (натисніть OK, щоб ввести)",
  "Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.":
      "Повний каталог ще завантажується у фоні ({warmCatalogDone}/{warmCatalogTotal} категорій) — деякі результати можуть ще не показуватися.",
  "Search Live TV, Movies & TV Shows": "Пошук в ефірі, фільмах і серіалах",
  "Recent searches": "Нещодавні пошуки",
  "Clear": "Очистити",
  "Live TV": "Ефір",
  "Movies": "Фільми",
  "TV Shows": "Серіали",
  "Nothing found": "Нічого не знайдено",
  "Sports": "Спорт",
  "this team": "ця команда",
  "My Teams": "Мої команди",
  "Last channels": "Останні канали",
  "No other source found for this game.":
      "Для цієї гри не знайдено іншого джерела.",
  "◀ ▶ tabs  ·  OK to watch  ·  Back to close":
      "◀ ▶ вкладки  ·  OK — дивитися  ·  «Назад» — закрити",
  "None of your teams play today.": "Жодна з ваших команд сьогодні не грає.",
  "Follow teams from {tab} > Standings to see them here.":
      "Стежте за командами з {tab} > Турнірна таблиця, щоб бачити їх тут.",
  "No games from your leagues are live right now.":
      "Зараз немає ігор ваших ліг у прямому ефірі.",
  "Hold OK on a team to unfollow · on a game to pick the channel":
      "Утримуйте OK на команді, щоб не стежити · на грі, щоб вибрати канал",
  "Add team": "Додати команду",
  "Follow one from Standings": "Додайте з турнірної таблиці",
  "Could not load": "Не вдалося завантажити",
  "Follow your teams to see them here":
      "Стежте за своїми командами, щоб бачити їх тут",
  "Follow another team": "Стежити за іншою командою",
  "Add team opens Standings: hold OK on a team to follow it.":
      "«Додати команду» відкриває турнірну таблицю: утримуйте OK на команді, щоб стежити за нею.",
  "This team could not be loaded. Check the connection.":
      "Не вдалося завантажити цю команду. Перевірте з'єднання.",
  "Next 2 weeks": "Наступні 2 тижні",
  "No games in the next two weeks.": "Немає ігор у найближчі два тижні.",
  "vs": "проти",
  "at": "у гостях у",
  "Today {time}": "Сьогодні {time}",
  "Tomorrow {time}": "Завтра {time}",
  "Last game: {opponent} · Final": "Остання гра: {opponent} · Завершено",
  "Last game: {result} {mine}-{other} {opponent}":
      "Остання гра: {result} {mine}-{other} {opponent}",
  "LIVE": "НАЖИВО",
  "Looking…": "Пошук…",
  "TEAM": "КОМАНДА",
  "Later today": "Пізніше сьогодні",
  "Tomorrow": "Завтра",
  "Not played": "Не зіграно",
  "Scheduled": "Заплановано",
  "Live now": "Зараз в ефірі",
  "Final": "Завершено",
  "All": "Усі",
  "Edit leagues": "Змінити ліги",
  "Scores hidden": "Рахунки приховано",
  "Scores shown": "Рахунки показано",
  "Yesterday": "Учора",
  "Today": "Сьогодні",
  "Day": "День",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games":
      "OK: дивитися  ·  Ще OK: на весь екран  ·  Утримувати OK: статистика  ·  ▼ усі ігри",
  "OK again on a game: full screen  ·  ▶❚❚: stop":
      "Ще OK на грі: на весь екран  ·  ▶❚❚: стоп",
  "Standings": "Турнірна таблиця",
  "{name} standings": "Турнірна таблиця: {name}",
  "{name} championship": "Чемпіонат: {name}",
  "No games on this day for your leagues": "У цей день немає ігор ваших ліг",
  "Try another day, or add leagues with Edit leagues.":
      "Спробуйте інший день або додайте ліги через «Змінити ліги».",
  "Live now  {count}": "Зараз в ефірі  {count}",
  "Live": "Наживо",
  "Starts in {p}{p2}m": "Початок через {p}{p2} хв",
  "Looking for the channel…": "Пошук каналу…",
  "No channel found — OK to pick one": "Канал не знайдено — OK, щоб вибрати",
  "Hold OK to pick or swap the channel":
      "Утримуйте OK, щоб вибрати або змінити канал",
  "Hold OK: pick the channel  ·  ▶❚❚: watch here":
      "Утримувати OK: вибрати канал  ·  ▶❚❚: дивитися тут",
  "Tap the game again: full screen  ·  Back: stop":
      "Торкніться гри ще раз: на весь екран  ·  «Назад»: стоп",
  "Tap: watch here  ·  Hold: pick the channel":
      "Торкання: дивитися тут  ·  Утримання: вибрати канал",
  "Play here": "Грати тут",
  "{channel} · plays at the top of {tab}": "{channel} · грає вгорі {tab}",
  "▶❚❚: watch this game  ·  Back: playing game":
      "▶❚❚: дивитися цю гру  ·  «Назад»: поточна гра",
  "OK: full screen  ·  ▶❚❚ or Back: stop":
      "OK: на весь екран  ·  ▶❚❚ або «Назад»: стоп",
  "Still looking for channels…": "Пошук каналів триває…",
  "No channel found for this game": "Для цієї гри канал не знайдено",
  "On {matches} channel{s}": "Каналів: {matches}",
  "Pick the channel": "Вибрати канал",
  "Choose a different channel": "Вибрати інший канал",
  "Search your channels — it can be remembered for this game or team":
      "Пошук у ваших каналах — вибір можна запам'ятати для цієї гри чи команди",
  "Forget my pick": "Забути мій вибір",
  "Go back to the automatic match": "Повернутися до автоматичного збігу",
  "Remember this channel?": "Запам'ятати цей канал?",
  "Just this game": "Лише для цієї гри",
  "Best for channels named after one game":
      "Найкраще для каналів, названих на честь однієї гри",
  "Always for the {shortName}": "Завжди для {shortName}",
  "Best for a regular channel, like a regional network":
      "Найкраще для звичайного каналу, як-от регіональної мережі",
  "Leagues": "Ліги",
  "Save": "Зберегти",
  "Pick the channel for {title}": "Виберіть канал для {title}",
  "Search channels": "Пошук каналів",
  "No channels match \"{query}\"": "Жоден канал не відповідає «{query}»",
  "{results}{p} channels": "Каналів: {results}{p}",
  "{group} · Now: {now}": "{group} · Зараз: {now}",
  "Preseason": "Передсезоння",
  "Pick a league above, then hold OK on a team to follow it. Back returns to My Teams.":
      "Виберіть лігу вгорі, а потім утримуйте OK на команді, щоб стежити за нею. «Назад» повертає до «Моїх команд».",
  "Standings could not be loaded. Check the connection.":
      "Не вдалося завантажити турнірну таблицю. Перевірте з'єднання.",
  "switch conference": "змінити конференцію",
  "switch table": "змінити таблицю",
  "Hold OK on a team to follow it (My Teams)":
      "Утримуйте OK на команді, щоб стежити за нею (Мої команди)",
  "Your pick": "Ваш вибір",
  "Found by its name": "Знайдено за назвою",
  "Found in the guide": "Знайдено в телегіді",
  "Team's channel, no guide listing": "Канал команди, немає в телегіді",
  "Broadcaster, no guide listing": "Мовник, немає в телегіді",
  "Only on a hidden channel": "Лише на прихованому каналі",
  "Not in your guide yet": "Ще немає у вашому телегіді",
  "On a hidden channel — OK to pick one":
      "На прихованому каналі — OK, щоб вибрати",
  "Not in your guide yet — OK to pick one":
      "Ще немає у вашому телегіді — OK, щоб вибрати",
  "Only found on {channel}, which is hidden in your lists.":
      "Знайдено лише на {channel}, який приховано у ваших списках.",
  "Your guide doesn't cover this game's time yet. Update the guide closer to the game.":
      "Ваш телегід ще не охоплює час цієї гри. Оновіть телегід ближче до гри.",
  "No channel name or guide listing names this game.":
      "Жодна назва каналу чи запис у телегіді не згадує цю гру.",
  "Some scores could not be loaded. Check the connection.":
      "Не вдалося завантажити деякі рахунки. Перевірте з'єднання.",
  "Unfollow": "Не стежити",
  "Follow": "Стежити",
  "Remove from My Teams": "Видалити з «Моїх команд»",
  "Add to My Teams — their games show first in {tab}":
      "Додати до «Моїх команд» — їхні ігри показуються першими в {tab}",
  "W": "В",
  "L": "П",
  "D": "Н",
  "T": "Н",
  "GP": "І",
  "GD": "РМ",
  "PTS": "О",
  "OTL": "ПО",
  "DIFF": "РІЗН",
  "STRK": "СЕР",
  "L10": "О10",
  "REC": "БАЛ",
  "PF": "ЗАБ",
  "PA": "ПРОП",
  "HOME": "ВДОМА",
  "AWAY": "ВИЇЗД",
  "PCT": "%",
  "GB": "ВІДСТ",
  "TV": "ТБ",
  "Favorites": "Улюблене",
  "Favourites": "Улюблене",
  "Remove from Favourites": "Видалити з улюбленого",
  "Add to Favourites": "Додати до улюбленого",
  "Cancel Hide": "Скасувати приховування",
  "Hide Group": "Приховати групу",
  "Move Up / Down": "Перемістити вгору / вниз",
  "Show": "Показати",
  "Hide": "Приховати",
  "Hidden here · {n} groups": "Приховано тут · груп: {n}",
  "At least one playlist stays shown.":
      "Принаймні один плейлист залишається показаним.",
  "{name} hidden in {tab}": "{name} приховано в {tab}",
  "{name} shown in {tab}": "{name} показано в {tab}",
  "Playlists": "Плейлисти",
  "Jump to playlist": "Перейти до плейлиста",
  "{n} groups": "Груп: {n}",
  "Background video": "Фонове відео",
  "Mute": "Вимкнути звук",
  "Unmute": "Увімкнути звук",
  "Show under Other": "Показувати в «Інше»",
  "On: this source only appears behind the Other genre filter (Movies and TV Shows). Off: in the main rows. Press Refresh in Media Hub after changing this.":
      "Увімк.: це джерело з'являється лише за фільтром жанру «Інше» (фільми та серіали). Вимк.: в основних рядках. Натисніть «Оновити» в Media Hub після зміни.",
  "Use the Other filter in Media Hub > Movies / TV Shows > Genre to see this source.":
      "Використовуйте фільтр «Інше» в Media Hub > Фільми / Серіали > Жанр, щоб бачити це джерело.",
  "Back to main": "Назад до основного",
  "Compatibility video": "Сумісне відео",
  "Turn this on if the picture shows twice, in the wrong size or as coloured stripes (older Fire TV sticks). Applies from the next channel. On by default on Android 7 and older.":
      "Увімкніть, якщо зображення показується двічі, не того розміру або як кольорові смуги (старіші Fire TV Stick). Діє з наступного каналу. Увімкнено за замовчуванням на Android 7 і старіших.",
  "Hide the live picture behind other pages":
      "Ховати зображення ефіру за іншими сторінками",
  "A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device's software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.":
      "Канал в ефірі продовжує грати за {tab}, налаштуваннями та пошуком. Деякі Fire TV Stick продовжують показувати його зображення поверх цих сторінок. Увімкніть це, якщо так стається: звук триває, лише зображення приховано, доки ви не повернетеся. Оновлення ПЗ пристрою (Fire TV: Налаштування > My Fire TV > About > Check for Updates) також може це виправити.",
  "Go to row": "Перейти до рядка",
  "Typing a server address and password with a remote is painful. Scan this code with your phone camera and sign in there — the details appear here for you to check and connect.":
      "Вводити адресу сервера й пароль пультом незручно. Скануйте цей код камерою телефона й увійдіть там — дані з'являться тут для перевірки та підключення.",
  "Check the details here, then press Connect.":
      "Перевірте дані тут, а потім натисніть «Підключити».",
  "{n} other catalogs": "Інших каталогів: {n}",
  "Use the Other filter in Media Hub > Movies > Genre to see this content.":
      "Використовуйте фільтр «Інше» в Media Hub > Фільми > Жанр, щоб бачити цей вміст.",
  "Backup & restore": "Резервне копіювання та відновлення",
  "Save everything to a file on this device":
      "Зберегти все у файл на цьому пристрої",
  "Back up now": "Створити копію зараз",
  "Playlists, favourites, profiles, progress and settings, saved to {path}":
      "Плейлисти, улюблене, профілі, прогрес і налаштування, збережено в {path}",
  "Automatic backup": "Автоматичне резервне копіювання",
  "When VesperTV starts. Keeps the last {n}.":
      "Під час запуску VesperTV. Зберігає останні {n}.",
  "How often": "Як часто",
  "Every day": "Щодня",
  "Every 3 days": "Кожні 3 дні",
  "Every week": "Щотижня",
  "Every 2 weeks": "Кожні 2 тижні",
  "Every month": "Щомісяця",
  "Restore from a file": "Відновити з файлу",
  "Pick a backup file, e.g. after reinstalling VesperTV":
      "Виберіть файл резервної копії, наприклад після перевстановлення VesperTV",
  "Backups": "Резервні копії",
  "No backups yet.": "Резервних копій ще немає.",
  "Backups include your playlist logins. Keep the files private.":
      "Резервні копії містять дані входу до ваших плейлистів. Зберігайте файли в таємниці.",
  "Manual": "Вручну",
  "Restore this backup": "Відновити цю копію",
  "Restore": "Відновити",
  "Restore backup?": "Відновити резервну копію?",
  "Everything on this device (playlists, favourites, profiles, settings) is replaced by the backup from {from}. Your current setup is saved as an automatic backup first. VesperTV closes afterwards.":
      "Усе на цьому пристрої (плейлисти, улюблене, профілі, налаштування) буде замінено резервною копією від {from}. Поточні налаштування спершу зберігаються як автоматична копія. Після цього VesperTV закриється.",
  "the chosen file": "вибраний файл",
  "Backup restored": "Резервну копію відновлено",
  "Backup saved to {path}": "Резервну копію збережено в {path}",
  "Backup failed: {error}": "Помилка резервного копіювання: {error}",
  "VesperTV needs storage access to save backups.":
      "VesperTV потребує доступу до сховища, щоб зберігати резервні копії.",
  "Couldn't read the backup folder: {error}":
      "Не вдалося прочитати папку резервних копій: {error}",
  "Couldn't read this backup: {error}":
      "Не вдалося прочитати цю резервну копію: {error}",
  "Couldn't delete this backup.": "Не вдалося видалити цю резервну копію.",
  "This device has no file picker. Copy the backup into {path} on this device instead.":
      "На цьому пристрої немає вибору файлів. Натомість скопіюйте резервну копію в {path} на цьому пристрої.",
  "This file is not a VesperTV backup.":
      "Цей файл не є резервною копією VesperTV.",
  "Up / Down moves {name}. OK when done.":
      "Вгору / вниз переміщує {name}. OK — готово.",
  "Mix playlists in Favourites": "Змішувати плейлисти в улюбленому",
  "Mix playlists in groups": "Змішувати плейлисти в групах",
  "The TV tab's groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.":
      "Групи вкладки TV з усіх плейлистів в одному списку, який ви впорядковуєте як завгодно (Вгору / Вниз, Сортувати групи), замість блоку для кожного плейлиста. Кожен профіль має свій.",
  "All playlists": "Усі плейлисти",
  "TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.":
      "Улюблені канали, фільми й серіали з усіх плейлистів в одному списку А–Я замість окремого списку для кожного плейлиста.",
  "Move to Top": "Перемістити нагору",
  "Unhide this channel": "Показати цей канал",
  "Hide this channel": "Приховати цей канал",
  "Double": "Подвійний",
  "for groups": "для груп",
  "Exit": "Вийти",
  "Exit {appName}?": "Вийти з {appName}?",
  "Are you sure you want to exit {appName}?":
      "Ви впевнені, що хочете вийти з {appName}?",
  "Stay": "Залишитися",
  "History": "Історія",
  "No channels watched yet.": "Ще не переглянуто жодного каналу.",
  "Update Content": "Оновити вміст",
  "Minimize": "Згорнути",
  "Close": "Закрити",
  "Exit {appName}": "Вийти з {appName}",
  "Long-press a group elsewhere to favorite the whole thing.":
      "Утримуйте групу в іншому місці, щоб додати її цілком до улюбленого.",
  "Nothing playing": "Нічого не грає",
  "Click to resume": "Клацніть, щоб продовжити",
  "Filter channels in this group...": "Фільтр каналів у цій групі...",
  "Close filter": "Закрити фільтр",
  "Hidden — find it again in Settings > Playlist Manager > Hidden Channels":
      "Приховано — знайдіть знову в Налаштування > Менеджер плейлистів > Приховані канали",
  "Unhidden": "Показано",
  "No favorited movies or TV shows yet.\nHold Select on a poster to add one.":
      "Ще немає улюблених фільмів чи серіалів.\nУтримуйте Select на постері, щоб додати.",
  "No favorited movies yet.": "Ще немає улюблених фільмів.",
  "No favorited TV shows yet.": "Ще немає улюблених серіалів.",
  "No favorite channels yet — press Down while watching one to add it.":
      "Ще немає улюблених каналів — натисніть «Вниз» під час перегляду, щоб додати.",
  "Updating…": "Оновлення…",
  "No program data": "Немає даних програми",
  "No program data available": "Дані програми недоступні",
  "Next: {title} ({p})": "Далі: {title} ({p})",
  "Focus a program to see details":
      "Наведіть на програму, щоб побачити подробиці",
  "Space": "Пробіл",
  "Loading EPG…": "Завантаження EPG…",
  "Hey beautiful Human,": "Привіт, чудова людино,",
  "Hey beautiful Human": "Привіт, чудова людино",
  "Welcome to VesperTV": "Ласкаво просимо до VesperTV",
  "Add your first playlist?": "Додати перший плейлист?",
  "Add a playlist to kick things off, or skip for now if you just want to browse and discover the app without content.":
      "Додайте плейлист, щоб почати, або пропустіть, якщо хочете просто ознайомитися із застосунком без вмісту.",
  "Add Playlist": "Додати плейлист",
  "Paste some text first.": "Спершу вставте текст.",
  "Couldn't find anything usable in that text.":
      "У цьому тексті не знайдено нічого придатного.",
  "Received from your phone — check the details, then press Add Playlist.":
      "Отримано з вашого телефона — перевірте дані й натисніть «Додати плейлист».",
  "Scan the code with your phone and send the form first.":
      "Спершу скануйте код телефоном і надішліть форму.",
  "Playlist name is required.": "Потрібна назва плейлиста.",
  "Server, username, and password are all required.":
      "Потрібні сервер, ім'я користувача та пароль.",
  "M3U playlist URL is required.": "Потрібен URL M3U-плейлиста.",
  "Playlist updated.": "Плейлист оновлено.",
  "Playlist added.": "Плейлист додано.",
  "Download content": "Завантажити вміст",
  "This provider has a large catalog. Download everything in the background, or choose which groups to include first?":
      "У цього провайдера великий каталог. Завантажити все у фоні чи спершу вибрати, які групи включити?",
  "Choose Groups First": "Спершу вибрати групи",
  "Download All": "Завантажити все",
  "Edit Playlist": "Редагувати плейлист",
  "Playlist source": "Джерело плейлиста",
  "M3U URL": "URL M3U",
  "Xtream Codes": "Xtream Codes",
  "Smart Add": "Розумне додавання",
  "From phone": "З телефона",
  "Playlist name": "Назва плейлиста",
  "Name": "Назва",
  "e.g. My Provider, or 8kStrong": "напр. Мій провайдер або 8kStrong",
  "M3U Playlist URL": "URL M3U-плейлиста",
  "EPG (XMLTV) URL": "URL EPG (XMLTV)",
  "Paste the message your provider sent you — we'll pull out the server, username, and password.":
      "Вставте повідомлення, яке надіслав провайдер, — ми витягнемо сервер, ім'я користувача та пароль.",
  "Paste provider message": "Вставити повідомлення провайдера",
  "Parse": "Розібрати",
  "Confirm the server": "Підтвердіть сервер",
  "No server URL found in that text — enter it below.":
      "У цьому тексті не знайдено URL сервера — введіть його нижче.",
  "Server URL (e.g. http://host:port)": "URL сервера (напр. http://host:port)",
  "Username": "Ім'я користувача",
  "Password": "Пароль",
  "Custom EPG (XMLTV) URL — optional":
      "Власний URL EPG (XMLTV) — необов'язково",
  "Leave blank to use the panel's own xmltv.php. Set this if your provider's EPG is empty or unreliable (e.g. a third-party feed like EPGgenius) — it only fills in a channel if that feed's ids match this panel's.":
      "Залиште порожнім, щоб використовувати xmltv.php самої панелі. Вкажіть, якщо EPG вашого провайдера порожній або ненадійний (напр. стороннє джерело на кшталт EPGgenius) — канал заповнюється, лише якщо ідентифікатори джерела збігаються з ідентифікаторами панелі.",
  "Paste different text": "Вставити інший текст",
  "Status": "Стан",
  "Failed to add playlist: {p}": "Не вдалося додати плейлист: {p}",
  "Save Changes": "Зберегти зміни",
  "Fill in the form on the left, then press {p} above.":
      "Заповніть форму ліворуч, а потім натисніть {p} вгорі.",
  "Unexpected Xtream API response": "Неочікувана відповідь Xtream API",
  "Invalid Xtream username/password":
      "Неправильне ім'я користувача або пароль Xtream",
  "Xtream account is not active (status: {status})":
      "Обліковий запис Xtream не активний (стан: {status})",
  "Code expired": "Код застарів",
  "Add from your phone": "Додати з телефона",
  "Typing a long password with a remote is painful. Scan this code with your phone camera and fill in the form there — it appears here for you to check and add.":
      "Вводити довгий пароль пультом незручно. Скануйте цей код камерою телефона й заповніть форму там — дані з'являться тут для перевірки та додавання.",
  "Scan with your phone (mobile data is fine).":
      "Скануйте телефоном (мобільний інтернет підходить).",
  "Connect your phone to the same Wi-Fi as this TV, then scan.":
      "Підключіть телефон до тієї ж мережі Wi-Fi, що й цей телевізор, і скануйте.",
  "Fill in the form and tap Send to TV.":
      "Заповніть форму й натисніть «Надіслати на ТВ».",
  "Check the details here, then press Add Playlist.":
      "Перевірте дані тут, а потім натисніть «Додати плейлист».",
  "Waiting for your phone…": "Очікування телефона…",
  "Or open on the phone:": "Або відкрийте на телефоні:",
  "Your details are encrypted on the phone; the relay only passes along scrambled data and deletes it.":
      "Ваші дані шифруються на телефоні; ретранслятор лише передає зашифровані дані й видаляє їх.",
  "New code": "Новий код",
  "Phone on this Wi-Fi? Use the Wi-Fi code":
      "Телефон у цій мережі Wi-Fi? Використайте код Wi-Fi",
  "Phone not on this Wi-Fi? Use the other code":
      "Телефон не в цій мережі Wi-Fi? Використайте інший код",
  "Add and enable a second playlist first — a link connects a channel on one playlist to its equivalent on another.":
      "Спершу додайте та ввімкніть другий плейлист — зв'язок поєднує канал одного плейлиста з його відповідником в іншому.",
  "Auto-Pair Channels": "Автоз'єднання каналів",
  "Unpair Channels": "Роз'єднати канали",
  "Reviewing {reviewFilter} auto-paired channel{s} — type to search all instead":
      "Перегляд автоз'єднаних каналів: {reviewFilter} — введіть текст, щоб шукати серед усіх",
  "Search your channels": "Пошук у ваших каналах",
  "Not linked": "Не пов'язано",
  "Linked channel no longer available": "Пов'язаний канал більше недоступний",
  "Linked to {p}: {name}": "Пов'язано з {p}: {name}",
  "Clear link": "Очистити зв'язок",
  "Link \"{name}\"": "Пов'язати «{name}»",
  "Search other playlists' channels": "Пошук каналів інших плейлистів",
  "No matches.": "Немає збігів.",
  "No EPG feed has been loaded yet this session — run \"Update EPG Now\" first so there's a channel directory to match against.":
      "У цьому сеансі ще не завантажено жодного джерела EPG — спершу виконайте «Оновити EPG зараз», щоб був довідник каналів для зіставлення.",
  "No EPG feed has been loaded yet this session — run \"Update EPG Now\" above first so there's a channel directory to search.":
      "У цьому сеансі ще не завантажено жодного джерела EPG — спершу виконайте «Оновити EPG зараз» вище, щоб був довідник каналів для пошуку.",
  "Assigned: {p}": "Призначено: {p}",
  "Matched automatically": "Зіставлено автоматично",
  "Clear assignment": "Очистити призначення",
  "Assign \"{channelName}\"": "Призначити «{channelName}»",
  "Search the EPG feed's channels": "Пошук каналів джерела EPG",
  "No EPG feed has been loaded yet this app session — go back and run \"Update EPG Now\" first.":
      "У цьому сеансі застосунку ще не завантажено жодного джерела EPG — поверніться й спершу виконайте «Оновити EPG зараз».",
  "Now: {title}": "Зараз: {title}",
  "No current program data": "Немає даних поточної програми",
  "Channels are pairing, please wait…": "Канали з'єднуються, зачекайте…",
  "No new matches found — anything still unmatched needs a manual pick.":
      "Нових збігів не знайдено — для решти потрібен ручний вибір.",
  "Paired {paired} channel{s} automatically.":
      "Автоматично з'єднано каналів: {paired}.",
  "Review": "Переглянути",
  "Continue": "Продовжити",
  "Nothing was auto-paired — there's nothing to undo.":
      "Нічого не було з'єднано автоматично — нічого скасовувати.",
  "Undo {autoPairedCount} automatic pairing{s}? Anything you've set by hand is kept.":
      "Скасувати автоматичні з'єднання ({autoPairedCount})? Усе, що ви встановили вручну, збережеться.",
  "Unpair": "Роз'єднати",
  "Couldn't open the download link.":
      "Не вдалося відкрити посилання для завантаження.",
  "Allow installing updates": "Дозволити встановлення оновлень",
  "Android needs one-time permission for VesperTV to install an update it downloaded. The next screen is Android's own settings — turn the toggle on, then come back here and press Install again.":
      "Android потребує одноразового дозволу, щоб VesperTV міг встановити завантажене оновлення. Наступний екран — налаштування самого Android: увімкніть перемикач, поверніться сюди й знову натисніть «Встановити».",
  "Check for Updates": "Перевірити оновлення",
  "Current version: —": "Поточна версія: —",
  "Current version: {currentVersion}": "Поточна версія: {currentVersion}",
  "Checking...": "Перевірка...",
  "You're on the latest version.": "У вас найновіша версія.",
  "Check Again": "Перевірити ще раз",
  "Version {version} is available": "Доступна версія {version}",
  "Open Download Page": "Відкрити сторінку завантаження",
  "Opens in your browser — unzip the download and run VesperTV.exe to update, replacing the old folder.":
      "Відкривається в браузері — розпакуйте завантаження й запустіть VesperTV.exe, щоб оновити, замінивши стару папку.",
  "Opens in your browser — open the downloaded file and drag VesperTV into Applications, replacing the old one.":
      "Відкривається в браузері — відкрийте завантажений файл і перетягніть VesperTV до «Програм», замінивши стару версію.",
  "Download & Install": "Завантажити та встановити",
  "Downloading update... {p}%": "Завантаження оновлення... {p}%",
  "Download complete.": "Завантаження завершено.",
  "Install": "Встановити",
  "Android will ask you to confirm the install — that's normal, not every app can skip it.":
      "Android попросить підтвердити встановлення — це нормально, не кожен застосунок може це пропустити.",
  "Something went wrong: {p}": "Щось пішло не так: {p}",
  "unknown error": "невідома помилка",
  "Try Again": "Спробувати ще раз",
  "GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minute.":
      "GitHub тимчасово обмежує перевірки оновлень із цієї мережі — спробуйте приблизно через {n} хв.",
  "GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minutes.":
      "GitHub тимчасово обмежує перевірки оновлень із цієї мережі — спробуйте приблизно через {n} хв.",
  "GitHub is temporarily rate-limiting update checks from this network — try again shortly.":
      "GitHub тимчасово обмежує перевірки оновлень із цієї мережі — спробуйте трохи згодом.",
  "No EPG URL set yet — add a playlist first.":
      "URL EPG ще не вказано — спершу додайте плейлист.",
  "Cache cleared.": "Кеш очищено.",
  "EPG": "EPG",
  "General": "Загальні",
  "EPG Matching": "Зіставлення EPG",
  "Channel Pairing": "З'єднання каналів",
  "Auto-refresh interval": "Інтервал автооновлення",
  "{p} hours": "Годин: {p}",
  "EPG never updated": "EPG ще не оновлювався",
  "EPG last updated: {p}": "Останнє оновлення EPG: {p}",
  "Update EPG Now": "Оновити EPG зараз",
  "Clear Cache": "Очистити кеш",
  "Clears the cached EPG and catalog data — playlist source, favorites, and group visibility are kept.":
      "Очищає збережені дані EPG і каталогу — джерело плейлиста, улюблене та видимість груп зберігаються.",
  "Fixes a channel with no program data by manually assigning it to an entry in the loaded EPG feed — useful when a provider's own id doesn't match a third-party source.":
      "Виправляє канал без даних програми, вручну призначаючи його запису в завантаженому джерелі EPG, — корисно, коли ідентифікатор провайдера не збігається зі стороннім джерелом.",
  "Links a channel on one playlist to its equivalent on another. If a live channel fails to load, or you switch to it yourself from the player, playback can fall back to the paired channel on the other playlist instead.":
      "Пов'язує канал одного плейлиста з його відповідником в іншому. Якщо канал в ефірі не завантажується або ви самі перемикаєтеся на нього з плеєра, відтворення може перейти на з'єднаний канал іншого плейлиста.",
  "Clear search & channel history?": "Очистити історію пошуку та каналів?",
  "Removes your recent searches and the History list of live channels.":
      "Видаляє нещодавні пошуки та список «Історія» каналів в ефірі.",
  "Search and channel history cleared.": "Історію пошуку та каналів очищено.",
  "Clear Movies & TV Shows history?": "Очистити історію фільмів і серіалів?",
  "Removes Continue Watching and the saved progress of every movie and episode.":
      "Видаляє «Продовжити перегляд» і збережений прогрес кожного фільму та епізоду.",
  "Movies & TV Shows history cleared.": "Історію фільмів і серіалів очищено.",
  "Language": "Мова",
  "Follows the device language": "Як мова пристрою",
  "Automatic": "Автоматично",
  "Fallback": "Резерв",
  "Startup": "Запуск",
  "Resume last channel in full screen":
      "Продовжувати останній канал на весь екран",
  "Opens the last live channel full screen after the splash.":
      "Відкриває останній канал в ефірі на весь екран після заставки.",
  "Resume last channel with the guide open":
      "Продовжувати останній канал із відкритим телегідом",
  "Plays the last live channel in the small preview, with the channel list.":
      "Відтворює останній канал у малому попередньому перегляді разом зі списком каналів.",
  "Both off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Обидва вимкнено: під час запуску нічого не грає (натомість нагадування «Утримуйте >, щоб продовжити»).",
  "Tabs": "Вкладки",
  "Hide Movies and TV Shows": "Приховати фільми та серіали",
  "Removes both tabs and their search results, e.g. if you watch movies and shows elsewhere.":
      "Прибирає обидві вкладки та їхні результати пошуку, напр. якщо ви дивитеся фільми й серіали деінде.",
  "Favorite channels are in the TV tab, under Favourites.":
      "Улюблені канали — у вкладці «ТБ», у розділі «Улюблене».",
  "Show the Multiview tip": "Показувати пораду щодо мультиперегляду",
  "The connections reminder shown when opening Multiview.":
      "Нагадування про підключення, що показується під час відкриття мультиперегляду.",
  "Resume reminder": "Нагадування про продовження",
  "Show the \"Hold > to resume\" reminder":
      "Показувати нагадування «Утримуйте >, щоб продовжити»",
  "The pill at the bottom while a channel plays in the background. Off: hidden.":
      "Плашка внизу, поки канал грає у фоні. Вимк.: приховано.",
  "The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.":
      "Плашка внизу, поки канал грає у фоні. Вимк.: приховано — утримання «Праворуч» усе одно продовжує.",
  "Clear search & channel history": "Очистити історію пошуку та каналів",
  "Recent searches and the live channel History":
      "Нещодавні пошуки та історія каналів в ефірі",
  "Clear Movies & TV Shows history": "Очистити історію фільмів і серіалів",
  "Continue Watching and saved progress":
      "«Продовжити перегляд» і збережений прогрес",
  "Leave group selection?": "Вийти з вибору груп?",
  "Your show/hide choices are saved, and anything still visible will start downloading — same as pressing Done.":
      "Ваш вибір показу/приховування збережено, а все, що ще видиме, почне завантажуватися — так само, як натискання «Готово».",
  "Leave": "Вийти",
  "Save playlist?": "Зберегти плейлист?",
  "Your playlist will be saved with the selected groups. You can always add or remove groups later in Settings > Group Management.":
      "Плейлист буде збережено з вибраними групами. Ви завжди можете додати або прибрати групи пізніше в Налаштування > Керування групами.",
  "Confirm": "Підтвердити",
  "Group Management": "Керування групами",
  "Done": "Готово",
  "If you are done selecting your groups, press Confirm below.\n\nIf you are not done yet, press Left to go back to your categories.":
      "Якщо ви закінчили вибирати групи, натисніть «Підтвердити» нижче.\n\nЯкщо ще ні, натисніть «Ліворуч», щоб повернутися до категорій.",
  "No categories yet — load a playlist first.":
      "Категорій ще немає — спершу завантажте плейлист.",
  "Search groups": "Пошук груп",
  "Countries": "Країни",
  "Countries and prefixes": "Країни та префікси",
  "{count} hidden": "Приховано: {count}",
  "Shown groups": "Показані групи",
  "Hidden groups": "Приховані групи",
  "No groups here.": "Тут немає груп.",
  "Hide every group": "Приховати всі групи",
  "Then select the countries to keep.": "Потім виберіть країни, які залишити.",
  "All hidden. Select the countries to keep.":
      "Усе приховано. Виберіть країни, які залишити.",
  "Found at the start of the group names. Select one to show or hide all its groups at once.":
      "Знайдено на початку назв груп. Виберіть одну, щоб показати чи приховати всі її групи одразу.",
  "1 group": "1 група",
  "{count} groups": "Груп: {count}",
  "{shown} of {total} shown": "Показано {shown} з {total}",
  "Groups without a country": "Групи без країни",
  "{shown} of {total} groups": "{shown} з {total} груп",
  "Show results": "Показати результати",
  "Hide results": "Приховати результати",
  "No groups start with \"{query}\".":
      "Жодна група не починається з «{query}».",
  "Show All": "Показати всі",
  "Hide All": "Приховати всі",
  "Hidden channels": "Приховані канали",
  "No channels are individually hidden. Hide one from its row in the Live TV list.":
      "Окремо прихованих каналів немає. Приховайте канал у його рядку в списку «Ефір».",
  "Unhide": "Показати",
  "Show group": "Показати групу",
  "Hide group": "Приховати групу",
  "Playlist Manager": "Менеджер плейлистів",
  "Playlist Priority": "Пріоритет плейлистів",
  "Which playlist's groups show first, per tab":
      "Групи якого плейлиста показуються першими, для кожної вкладки",
  "No playlists yet — tap \"Add Playlist\" above to get started.":
      "Плейлистів ще немає — торкніться «Додати плейлист» вгорі, щоб почати.",
  "Delete playlist?": "Видалити плейлист?",
  "This removes \"{name}\"'s login and cached catalog from this device. Its favorited channels/movies stay in your shared Favorites list, but will no longer play unless you add this playlist back.":
      "Це видаляє дані входу та збережений каталог «{name}» з цього пристрою. Його улюблені канали/фільми залишаються у спільному списку «Улюблене», але більше не відтворюватимуться, доки ви не додасте цей плейлист знову.",
  "Delete": "Видалити",
  "Add backup server": "Додати резервний сервер",
  "The full address, exactly like the main one — for example http://backup.example.com:8080":
      "Повна адреса, точно як основна — наприклад http://backup.example.com:8080",
  "Server address": "Адреса сервера",
  "Add": "Додати",
  "Edit login": "Змінити дані входу",
  "Delete playlist": "Видалити плейлист",
  "This Playlist": "Цей плейлист",
  "Playlist enabled": "Плейлист увімкнено",
  "Frees up this account's stream slot for another device — stops playback here immediately, keeps everything else intact.":
      "Звільняє слот потоку цього облікового запису для іншого пристрою — одразу зупиняє відтворення тут, усе інше залишається без змін.",
  "Login Details": "Дані входу",
  "Server": "Сервер",
  "Expires": "Закінчується",
  "Max connections": "Макс. підключень",
  "Backup Servers": "Резервні сервери",
  "None yet. If your provider gave you more than one server address for this same account, add them here and this playlist will try them in order whenever the main one can't be reached.":
      "Поки немає. Якщо провайдер дав вам кілька адрес серверів для цього ж облікового запису, додайте їх тут, і цей плейлист пробуватиме їх по черзі, коли основний недоступний.",
  "Same username and password as above — only the address differs. Tried in order, a few seconds apart, and whichever answers is used first next time.":
      "Те саме ім'я користувача та пароль, що вище, — відрізняється лише адреса. Пробуються по черзі з інтервалом у кілька секунд, і той, що відповів, використовується першим наступного разу.",
  "Content Overview": "Огляд вмісту",
  "Not loaded yet.": "Ще не завантажено.",
  "{p} live channels · {p2} movie categories · {p3} TV show categories":
      "Каналів в ефірі: {p} · категорій фільмів: {p2} · категорій серіалів: {p3}",
  "{p} live · {p2} movies · {p3} TV shows":
      "Ефір: {p} · фільми: {p2} · серіали: {p3}",
  "Last updated: {p}": "Останнє оновлення: {p}",
  "Added: {p}": "Додано: {p}",
  "Hidden Channels": "Приховані канали",
  "Hide a group here and it's excluded from the background download too, not just the browse tabs.":
      "Група, прихована тут, виключається й з фонового завантаження, а не лише з вкладок огляду.",
  "Full Catalog Sync": "Повна синхронізація каталогу",
  "Update content every": "Оновлювати вміст кожні",
  "1 day": "1 день",
  "{d} days": "Днів: {d}",
  "A stale sync prompts \"Update content now?\" on launch instead of running automatically.":
      "Застаріла синхронізація під час запуску питає «Оновити вміст зараз?» замість автоматичного запуску.",
  "in use": "використовується",
  "Remove {server}": "Видалити {server}",
  "Which playlist's groups show first — set independently for each tab below.":
      "Групи якого плейлиста показуються першими — налаштовується окремо для кожної вкладки нижче.",
  "Add another enabled playlist to set a priority between them.":
      "Додайте ще один увімкнений плейлист, щоб задати пріоритет між ними.",
  "Live TV order": "Порядок ефіру",
  "Movies order": "Порядок фільмів",
  "TV Shows order": "Порядок серіалів",
  "Move up": "Перемістити вгору",
  "Move down": "Перемістити вниз",
  "Move left": "Перемістити ліворуч",
  "Move right": "Перемістити праворуч",
  "Playlist added": "Плейлист додано",
  "This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.":
      "Цей плейлист вимкнено на цьому пристрої — увімкніть його в Налаштування > Менеджер плейлистів, щоб дивитися.",
  "Profiles": "Профілі",
  "Add Profile": "Додати профіль",
  "Rename profile": "Перейменувати профіль",
  "Delete \"{name}\"?": "Видалити «{name}»?",
  "Their favorites, hidden groups, and watch history are deleted too. This can't be undone.":
      "Його улюблене, приховані групи та історія переглядів теж видаляються. Це неможливо скасувати.",
  "Switch to another profile before deleting this one":
      "Перейдіть на інший профіль, перш ніж видаляти цей",
  "Delete profile": "Видалити профіль",
  "This is the active profile": "Це активний профіль",
  "Switch to this profile": "Перейти на цей профіль",
  "Rename": "Перейменувати",
  "What this profile can see": "Що може бачити цей профіль",
  "Groups — {name}": "Групи — {name}",
  "Hidden channels — {name}": "Приховані канали — {name}",
  "For a child — hides every group, including adult content, by default. A parent unhides specific categories per playlist afterward in Group Management. A PIN is required to switch away from this profile or to open Settings while it's active.":
      "Для дитини — за замовчуванням приховує всі групи, включно з вмістом для дорослих. Потім батьки відкривають окремі категорії для кожного плейлиста в «Керуванні групами». PIN потрібен, щоб вийти з цього профілю або відкрити налаштування, поки він активний.",
  "Create": "Створити",
  "Incorrect PIN": "Неправильний PIN",
  "PINs didn't match — try again": "PIN-коди не збіглися — спробуйте ще раз",
  "Enter PIN": "Введіть PIN",
  "Confirm PIN": "Підтвердіть PIN",
  "Set a PIN": "Встановіть PIN",
  "Too many attempts — try again in {p}s":
      "Забагато спроб — спробуйте через {p} с",
  "M3U URL or Xtream Codes login": "URL M3U або вхід Xtream Codes",
  "Every playlist: login, groups, enable/disable":
      "Кожен плейлист: вхід, групи, увімкнення/вимкнення",
  "Separate favorites, history & hidden groups per viewer":
      "Окремі улюблене, історія та приховані групи для кожного глядача",
  "Language and history": "Мова та історія",
  "Language, startup, Multiview and history":
      "Мова, запуск, мультиперегляд та історія",
  "Theme": "Тема",
  "Clock, accent color, layout": "Годинник, колір акценту, макет",
  "Auto-refresh, channel matching & pairing, clear cache":
      "Автооновлення, зіставлення та з'єднання каналів, очищення кешу",
  "TMDB (Release Dates)": "TMDB (дати виходу)",
  "Optional key for sorting by real release date":
      "Необов'язковий ключ для сортування за справжньою датою виходу",
  "Download and install the latest release":
      "Завантажити та встановити найновішу версію",
  "Version —": "Версія —",
  "Version {version}": "Версія {version}",
  "Report any bugs or glitches to noxqcx@gmail.com":
      "Повідомляйте про помилки та збої на noxqcx@gmail.com",
  "Show clock": "Показувати годинник",
  "Displays the current time in the top bar":
      "Показує поточний час на верхній панелі",
  "Clock in full screen": "Годинник на весь екран",
  "A small clock in the top-right corner of the full-screen player":
      "Невеликий годинник у правому верхньому куті повноекранного плеєра",
  "Theme color": "Колір теми",
  "Auto picks phone vs TV layout by screen size — force one if your box isn't detected correctly.":
      "«Авто» вибирає макет телефона чи ТВ за розміром екрана — задайте вручну, якщо ваш пристрій визначається неправильно.",
  "Live TV guide": "Телегід ефіру",
  "Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel's now/next at a time.":
      "Шкала часу показує всі канали одночасно на сітці розкладу, яку можна прокручувати, замість «зараз/далі» одного каналу.",
  "Full-screen video behind the guide": "Відео на весь екран за телегідом",
  "The live channel fills the screen behind a see-through guide showing 3 rows":
      "Канал в ефірі заповнює екран за прозорим телегідом із 3 рядками",
  "Auto": "Авто",
  "Phone": "Телефон",
  "Timeline": "Шкала часу",
  "Platinum": "Платина",
  "Rosé": "Розе",
  "Neon Purple": "Неоновий фіолетовий",
  "Neon Green": "Неоновий зелений",
  "Aqua": "Аква",
  "Red": "Червоний",
  "Blue": "Синій",
  "Dark / Gold": "Темний / Золотий",
  "Graphite": "Графіт",
  "Focus style": "Стиль фокуса",
  "Standard": "Стандартний",
  "Quiet": "Стриманий",
  "How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.":
      "Як виглядає вибраний елемент. Стриманий: легке підняття з тонким контуром і світлим відтінком, без сяйва й золотої рамки, без Вишуканого оформлення. Лише для цього профілю.",
  "Cleared — TMDB sorting is now off": "Очищено — сортування TMDB вимкнено",
  "Saved — key verified with TMDB ✓": "Збережено — ключ перевірено в TMDB ✓",
  "Saved, but TMDB rejected this key — double-check it's correct":
      "Збережено, але TMDB відхилив цей ключ — перевірте, чи він правильний",
  "What's New refreshed from TMDB": "«Що нового» оновлено з TMDB",
  "TMDB (The Movie Database) is a free, independent movie and TV database — not your IPTV provider. Adding your own free TMDB key lets VesperTV look up a title's actual real-world release date, which powers two things: a \"TMDB\" sort option on any group's \"Expand catalog\" screen, and a more accurate \"What's New\" row (ordered by real release date instead of just when your provider added the title).":
      "TMDB (The Movie Database) — безкоштовна незалежна база фільмів і серіалів, а не ваш IPTV-провайдер. Власний безкоштовний ключ TMDB дозволяє VesperTV дізнаватися справжню дату виходу назви, що дає дві речі: сортування «TMDB» на екрані «Розгорнути каталог» будь-якої групи та точніший рядок «Що нового» (упорядкований за справжньою датою виходу, а не за тим, коли провайдер додав назву).",
  "This is completely optional and free — VesperTV works 100% without it. Without a key, sorting just falls back to whenever your provider added or updated each title, which is still available and works fine on its own.":
      "Це повністю необов'язково й безкоштовно — VesperTV працює на 100% без нього. Без ключа сортування просто використовує час, коли провайдер додав або оновив кожну назву, і це теж добре працює.",
  "To get one: create a free account at themoviedb.org, then generate an API key under Settings > API (choose \"Personal use\" when asked) and paste it below. VesperTV never collects or shares it — it's stored only on this device.":
      "Як отримати: створіть безкоштовний обліковий запис на themoviedb.org, потім згенеруйте ключ API в Settings > API (виберіть «Personal use», коли спитають) і вставте його нижче. VesperTV ніколи його не збирає й не передає — він зберігається лише на цьому пристрої.",
  "TMDB API Key": "Ключ API TMDB",
  "What's New only re-checks TMDB about once a week on its own. Use this to force it right now instead of waiting — useful right after saving a key for the first time.":
      "«Що нового» саме перевіряє TMDB приблизно раз на тиждень. Використайте це, щоб примусово оновити зараз, — корисно одразу після першого збереження ключа.",
  "Refresh What's New Now": "Оновити «Що нового» зараз",
  "This product uses the TMDB API but is not endorsed or certified by TMDB.":
      "Цей продукт використовує API TMDB, але не схвалений і не сертифікований TMDB.",
  "No Title": "Без назви",
  "Reconnecting...": "Перепідключення...",
  "Trying another copy: {name}": "Пробуємо іншу копію: {name}",
  "Trying to reconnect on backup servers ({p}/{candidates})...":
      "Спроба перепідключитися до резервних серверів ({p}/{candidates})...",
  "Finding live channels... ({p} found)":
      "Пошук каналів в ефірі... (знайдено {p})",
  "Finding movies... ({p} found)": "Пошук фільмів... (знайдено {p})",
  "Finding TV shows... ({p} found)": "Пошук серіалів... (знайдено {p})",
  "Connecting to {label} ({p}/{candidates})...":
      "Підключення до {label} ({p}/{candidates})...",
  "Connected to {label}": "Підключено до {label}",
  "Connecting to {label} ({p}/{candidates})... failed":
      "Підключення до {label} ({p}/{candidates})... помилка",
  "Finding live channels...": "Пошук каналів в ефірі...",
  "Finding live channels... ({loadedLive} found)":
      "Пошук каналів в ефірі... (знайдено {loadedLive})",
  "Finding movie categories...": "Пошук категорій фільмів...",
  "Finding movies... ({vodCategories} categories found)":
      "Пошук фільмів... (знайдено категорій: {vodCategories})",
  "Finding TV show categories...": "Пошук категорій серіалів...",
  "Finding TV shows... ({seriesCategories} categories found)":
      "Пошук серіалів... (знайдено категорій: {seriesCategories})",
  "Loading full catalog in the background — {p}":
      "Повний каталог завантажується у фоні — {p}",
  "Ready": "Готово",
  "{done}/{total} categories": "{done}/{total} категорій",
  "Failed to load EPG (HTTP {code})":
      "Не вдалося завантажити EPG (HTTP {code})",
  "Failed to load playlist from {host} (HTTP {code})":
      "Не вдалося завантажити плейлист з {host} (HTTP {code})",
  "Xtream request to {server} failed: {action} (HTTP {code})":
      "Запит Xtream до {server} не вдався: {action} (HTTP {code})",
  "Main": "Основний",
  "{h}h ": "{h} год ",
  "Unpin": "Відкріпити",
  "Pin as favorite": "Закріпити як улюблене",
  "Next: {p}": "Далі: {p}",
  "NOW: {title} ({p}-{p2})": "ЗАРАЗ: {title} ({p}-{p2})",
  "NEXT: {title} ({p})": "ДАЛІ: {title} ({p})",
  "Hold ": "Утримуйте ",
  " to resume": ", щоб продовжити",
  "Expand sidebar": "Розгорнути бічну панель",
  "Collapse sidebar": "Згорнути бічну панель",
  "Pinned channels": "Закріплені канали",
  "League manager": "Менеджер ліг",
  "Your leagues": "Ваші ліги",
  "League bank": "Банк ліг",
  "Every league is added.": "Усі ліги додано.",
  "Added · hold to send back": "Додано · утримуйте, щоб повернути",
  "{name} is back in the league bank": "{name} повернуто до банку ліг",
  "England": "Англія",
  "Spain": "Іспанія",
  "Germany": "Німеччина",
  "Italy": "Італія",
  "France": "Франція",
  "Europe": "Європа",
  "Cups": "Кубки",
  "Americas": "Америка",
  "World": "Світ",
  "Women": "Жінки",
  "Basketball": "Баскетбол",
  "Hockey": "Хокей",
  "Baseball": "Бейсбол",
  "Other": "Інше",
  "Golf": "Гольф",
  "Tennis": "Теніс",
  "Rugby": "Регбі",
  "Cricket": "Крикет",
  "Darts": "Дартс",
  "Fighting": "Єдиноборства",
  "Motorsport": "Автоспорт",
  "Always for {name}": "Завжди для {name}",
  "Best for a channel that carries the whole series":
      "Найкраще для каналу, що транслює всю серію",
  "Next game: {date}": "Наступна гра: {date}",
  "No upcoming games listed yet for this league.":
      "Для цієї ліги ще немає запланованих ігор.",
  "Transfer to another device": "Перенесення на інший пристрій",
  "Copy all of your data to another device":
      "Скопіювати всі ваші дані на інший пристрій",
  "Copies your playlists, favorites, hidden groups, profiles, watch progress, {tab} (leagues, favourite league, My Teams) and settings to another device. On the same Wi-Fi it goes straight across; anywhere else it goes through an encrypted upload only the code can open. Channels, movies and the guide download again on the new device.":
      "Копіює ваші плейлисти, улюблене, приховані групи, профілі, прогрес перегляду, {tab} (ліги, улюблену лігу, Мої команди) і налаштування на інший пристрій. В одній мережі Wi-Fi дані передаються напряму; в інших випадках — через зашифроване завантаження, яке може відкрити лише код. Канали, фільми й телегід завантажуються на новому пристрої заново.",
  "This setup is too big to upload. Use the same-Wi-Fi transfer instead.":
      "Ці налаштування завеликі для завантаження. Використайте перенесення в одній мережі Wi-Fi.",
  "Couldn't reach the VesperTV transfer server. Check this device's internet connection and try again.":
      "Не вдалося зв'язатися із сервером перенесення VesperTV. Перевірте інтернет-з'єднання цього пристрою й спробуйте ще раз.",
  "{n} hour": "{n} год",
  "{n} hours": "{n} год",
  "{n} day": "{n} дн.",
  "{n} days": "{n} дн.",
  "Your setup is encrypted on this device and uploaded. Any device that enters the code can copy it until it expires — even with this device turned off. How long should it stay available?":
      "Ваші налаштування шифруються на цьому пристрої й завантажуються. Будь-який пристрій, що введе код, може скопіювати їх, доки не мине термін, — навіть коли цей пристрій вимкнено. Скільки часу вони мають бути доступні?",
  "Encrypting and uploading…": "Шифрування та завантаження…",
  "Works on any network until {time}": "Працює в будь-якій мережі до {time}",
  "Anyone with this code can copy your setup, playlist logins included. Changes made after this upload aren't in it — upload again to update it.":
      "Будь-хто з цим кодом може скопіювати ваші налаштування, включно з даними входу до плейлистів. Зміни після цього завантаження до нього не входять — завантажте знову, щоб оновити.",
  "Upload again": "Завантажити знову",
  "Delete now": "Видалити зараз",
  "Nothing was found for that code. Check it — the upload may also have expired or been deleted.":
      "За цим кодом нічого не знайдено. Перевірте його — термін завантаження також міг минути або його видалили.",
  "9 digits on the same Wi-Fi, 16 digits over the internet":
      "9 цифр в одній мережі Wi-Fi, 16 цифр через інтернет",
  "24-hour clock": "24-годинний формат",
  "Times show as 21:30": "Час показується як 21:30",
  "Times show as 9:30 PM": "Час показується як 9:30 PM",
  "Welcome back, legend": "З поверненням, легендо",
  "No favourites yet. Hold Select on a poster or a group to add one.":
      "Улюбленого ще немає. Утримуйте Select на постері чи групі, щоб додати.",
  "Rotate": "Обертати",
  "You have great taste": "У вас чудовий смак",
  "Looking sharp today": "Сьогодні ви неперевершені",
  "You make this place better": "З вами тут краще",
  "Hey superstar": "Привіт, суперзірко",
  "You deserve this break": "Ви заслужили цю перерву",
  "You're doing amazing": "У вас усе чудово виходить",
  "Hello, wonderful you": "Привіт, чудова людино",
  "Smart choice, as always": "Розумний вибір, як завжди",
  "You light up the room": "Ви освітлюєте кімнату",
  "Keep shining, you've got this": "Сяйте далі, у вас усе вийде",
  "You earned some fun today": "Сьогодні ви заслужили трохи розваг",
  "The world is better with you in it": "Світ кращий, бо в ньому є ви",
  "Hey champ, welcome in": "Привіт, чемпіоне, заходьте",
  "Send from this device": "Надіслати з цього пристрою",
  "Shows a code to enter on the other device":
      "Показує код, який треба ввести на іншому пристрої",
  "Both devices on the same Wi-Fi?": "Обидва пристрої в одній мережі Wi-Fi?",
  "Send directly, without uploading": "Надіслати напряму, без завантаження",
  "Receive on this device": "Отримати на цей пристрій",
  "Replaces this device's setup with the other one's":
      "Замінює налаштування цього пристрою налаштуваннями іншого",
  "This device isn't on a Wi-Fi or wired home network.":
      "Цей пристрій не підключено до Wi-Fi чи дротової домашньої мережі.",
  "Sent! Finish on the other device.":
      "Надіслано! Завершіть на іншому пристрої.",
  "This code has expired. Go back and start again.":
      "Термін дії коду минув. Поверніться й почніть знову.",
  "On the other device, open Settings > Backup & devices > Transfer to another device > Receive, and enter:":
      "На іншому пристрої відкрийте Налаштування > Резервні копії та пристрої > Перенесення на інший пристрій > Отримати й введіть:",
  "This device: {address} · the code works once, for 10 minutes":
      "Цей пристрій: {address} · код працює один раз протягом 10 хвилин",
  "Couldn't find the other device. Check the code, and that both devices are on the same Wi-Fi with the code still showing.":
      "Не вдалося знайти інший пристрій. Перевірте код і чи обидва пристрої в одній мережі Wi-Fi, а код досі показується.",
  "That code isn't right. Check it on the other device.":
      "Код неправильний. Перевірте його на іншому пристрої.",
  "That code has expired or was already used. Start again on the other device.":
      "Термін дії коду минув або його вже використано. Почніть знову на іншому пристрої.",
  "The transfer didn't go through. Try again.":
      "Перенесення не вдалося. Спробуйте ще раз.",
  "Transfer complete": "Перенесення завершено",
  "{app} will close now. Open it again to load your playlists.":
      "{app} зараз закриється. Відкрийте його знову, щоб завантажити плейлисти.",
  "Enter the code shown on the other device":
      "Введіть код, показаний на іншому пристрої",
  "Ready to copy": "Готово до копіювання",
  "{playlists} playlists · {profiles} profiles · {favorites} favorites":
      "Плейлистів: {playlists} · профілів: {profiles} · улюблених: {favorites}",
  "This replaces the playlists, favorites and settings on this device.":
      "Це замінить плейлисти, улюблене й налаштування на цьому пристрої.",
  "Replace my data": "Замінити мої дані",
  "Enter the address shown under the code on the other device (This device: …)":
      "Введіть адресу, показану під кодом на іншому пристрої (Цей пристрій: …)",
  "Code: {code}": "Код: {code}",
  "Type the address instead": "Ввести адресу натомість",
  "{n} playlist": "{n} плейлист",
  "{n} playlists": "{n} плейлистів",
  "{n} profile": "{n} профіль",
  "{n} profiles": "{n} профілів",
  "{n} favorite": "{n} улюблений",
  "{n} favorites": "{n} улюблених",
  "Clear favourites?": "Очистити улюблене?",
  "Removes every starred item and favourite group from this tab's Favourites.":
      "Видаляє всі позначені зірочкою елементи та улюблені групи з «Улюбленого» цієї вкладки.",
  "Favourites cleared.": "Улюблене очищено.",
  "Delete watched history?": "Видалити історію переглядів?",
  "Removes the History list of live channels.":
      "Видаляє список «Історія» каналів в ефірі.",
  "Watched history deleted.": "Історію переглядів видалено.",
  "NFL RedZone channel": "Канал NFL RedZone",
  "Resume {code}": "Продовжити {code}",
  "Play {code}": "Відтворити {code}",
  "{n} seasons": "Сезонів: {n}",
  "{n} episodes": "Епізодів: {n}",
  "1 episode": "1 епізод",
  "{m} min": "{m} хв",
  "{h} h {m} min": "{h} год {m} хв",
  "Episode {n}": "Епізод {n}",
  "Watched": "Переглянуто",
  "More": "Більше",
  "Watching": "Переглядаю",
  "Marked as watched": "Позначено як переглянуте",
  "Marked as unwatched": "Позначено як непереглянуте",
  "Hold to mark as watched": "Утримуйте, щоб позначити як переглянуте",
  "Hold to mark as unwatched": "Утримуйте, щоб позначити як непереглянуте",
  "Cast: {names}": "У ролях: {names}",
  "Director: {names}": "Режисер: {names}",
  "Specials": "Спецвипуски",
  "Movie and TV artwork and data may come from TMDB (The Movie Database).":
      "Зображення та дані фільмів і серіалів можуть надходити з TMDB (The Movie Database).",
  "{appName} {version} is available": "Доступна версія {appName} {version}",
  "What's new:": "Що нового:",
  "A new version is ready to install.": "Нова версія готова до встановлення.",
  "Skip this version": "Пропустити цю версію",
  "Later": "Пізніше",
  "See all · stats": "Усі · статистика",
  "Live games": "Ігри наживо",
  "Click a game for its stats": "Клацніть гру, щоб побачити статистику",
  "No games are live right now": "Зараз немає ігор наживо",
  "RED ZONE": "RED ZONE",
  "No channel": "Немає каналу",
  "Watch on {channel}": "Дивитися на {channel}",
  "No channel found. Hold OK on the game in {tab} to pick one.":
      "Канал не знайдено. Утримуйте OK на грі в {tab}, щоб вибрати.",
  "▲▼ scroll · Back closes": "▲▼ прокрутка · «Назад» закриває",
  "Passing": "Паси",
  "Rushing": "Вибігання",
  "Receiving": "Прийом",
  "Defense": "Захист",
  "Kicking": "Удари",
  "Forwards": "Нападники",
  "Defensemen": "Захисники",
  "Goalies": "Воротарі",
  "Batting": "Відбивання",
  "Pitching": "Подачі",
  "Players": "Гравці",
  "No stats for this game yet.": "Для цієї гри ще немає статистики.",
  "No stats for tennis matches.": "Немає статистики для тенісних матчів.",
  "Top performers": "Найкращі гравці",
  "Injuries": "Травми",
  "Goals": "Голи",
  "pen.": "пен.",
  "Team stats": "Статистика команд",
  "OK = stats · hold OK = channels · ▶❚❚ = watch":
      "OK = статистика · утримувати OK = канали · ▶❚❚ = дивитися",
  "{channel} · full screen": "{channel} · на весь екран",
  "Add a source": "Додати джерело",
  "Couldn't load the catalog: {error}":
      "Не вдалося завантажити каталог: {error}",
  "Couldn't reach that link.": "Не вдалося відкрити це посилання.",
  "This link failed at the provider. Choose another stream.":
      "Це посилання не спрацювало в провайдера. Виберіть інший потік.",
  "Menu": "Меню",
  "No playable stream for this title.":
      "Немає потоку для відтворення цієї назви.",
  "No sources yet.": "Ще немає джерел.",
  "None of your sources has TV shows.": "Жодне з ваших джерел не має серіалів.",
  "None of your sources has movies.": "Жодне з ваших джерел не має фільмів.",
  "Nothing here yet.": "Тут поки нічого немає.",
  "Refresh": "Оновити",
  "Source link (ends with manifest.json)":
      "Посилання на джерело (закінчується на manifest.json)",
  "That source is already in the list.": "Це джерело вже є у списку.",
  "This source lists no episodes for this show.":
      "Це джерело не містить епізодів цього серіалу.",
  "VesperTV ships no sources. The titles you open are requested from the source you added; nothing else is shared.":
      "VesperTV не постачає жодних джерел. Назви, які ви відкриваєте, запитуються з доданого вами джерела; нічого іншого не передається.",
  "Your sources": "Ваші джерела",
  "{n} TV show catalogs": "Каталогів серіалів: {n}",
  "{n} movie catalogs": "Каталогів фільмів: {n}",
  "Check the link here, then press Add.":
      "Перевірте посилання тут, а потім натисніть «Додати».",
  "Hide Movies": "Приховати фільми",
  "Hide TV Shows": "Приховати серіали",
  "Hide What's New": "Приховати «Що нового»",
  "Hide Recordings": "Приховати записи",
  "Typing a key with a remote is painful. Scan this code with your phone camera and paste the key there — it appears here for you to check and save.":
      "Вводити ключ пультом незручно. Скануйте цей код камерою телефона й вставте ключ там — він з'явиться тут для перевірки та збереження.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and save.":
      "Вводити довге посилання пультом незручно. Скануйте цей код камерою телефона й вставте посилання там — воно з'явиться тут для перевірки та збереження.",
  "Paste the key and tap Send to TV.":
      "Вставте ключ і натисніть «Надіслати на ТВ».",
  "Check it here, then press Save.":
      "Перевірте тут, а потім натисніть «Зберегти».",
  "Paste the link and tap Send to TV.":
      "Вставте посилання й натисніть «Надіслати на ТВ».",
  "Removes the Movies tab and movie search results.":
      "Прибирає вкладку «Фільми» та фільми з результатів пошуку.",
  "Removes the TV Shows tab and show search results.":
      "Прибирає вкладку «Серіали» та серіали з результатів пошуку.",
  "Removes What's New from Movies and TV Shows: they open on All.":
      "Прибирає «Що нового» з фільмів і серіалів: вони відкриваються на «Усі».",
  "Removes the Recordings tab.": "Прибирає вкладку «Записи».",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and add.":
      "Вводити довге посилання пультом незручно. Скануйте цей код камерою телефона й вставте посилання там — воно з'явиться тут для перевірки та додавання.",
  "Popular": "Популярне",
  "New": "Нове",
  "Featured": "Рекомендоване",
  "Search movies": "Пошук фільмів",
  "Search TV shows": "Пошук серіалів",
  "Title": "Назва",
  "Searching…": "Пошук…",
  "Clear search": "Очистити пошук",
  "Results for \"{query}\"": "Результати для «{query}»",
  "No results for \"{query}\"": "Немає результатів для «{query}»",
  "Choose a stream": "Виберіть потік",
  "Couldn't replay the stream you picked. Choose one to resume.":
      "Не вдалося повторно відтворити вибраний потік. Виберіть потік, щоб продовжити.",
  "Stream {n}": "Потік {n}",
  "Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.":
      "Відстеження переглядів працює на Trakt і Simkl; VesperTV не пов'язаний із жодним із них і не схвалений ними.",
  "Sports scores, schedules and standings come from ESPN's and TheSportsDB's public data; VesperTV is not affiliated with or endorsed by either.":
      "Спортивні рахунки, розклади й таблиці надходять із відкритих даних ESPN і TheSportsDB; VesperTV не пов'язаний із жодним із них і не схвалений ними.",
  "Powered by Trakt (trakt.tv) and Simkl (simkl.com).":
      "Працює на Trakt (trakt.tv) і Simkl (simkl.com).",
  "VesperTV is not affiliated with or endorsed by Trakt or Simkl.":
      "VesperTV не пов'язаний із Trakt чи Simkl і не схвалений ними.",
  "Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.":
      "Спортивні дані з ESPN і TheSportsDB, час пропуску заставок з IntroDB. VesperTV не пов'язаний із ними й не схвалений ними чи будь-якою показаною лігою або командою.",
  "The scores provider asked us to slow down. Scores will be back in a few minutes.":
      "Постачальник рахунків попросив нас пригальмувати. Рахунки повернуться за кілька хвилин.",
  'ESPN refused this connection. VPNs are often blocked: try another VPN server or turn the VPN off.':
      "ESPN відхилив це з'єднання. VPN часто блокують: спробуйте інший сервер VPN або вимкніть VPN.",
  "ESPN refused the Sports helper too: in your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "ESPN відхилив і спортивного помічника: у застосунку VPN виключіть VesperTV Sports helper з VPN (роздільне тунелювання).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN відхилив це з'єднання. VPN часто блокують: спробуйте інший сервер VPN, вимкніть VPN або додайте спортивного помічника (Налаштування > Sports Trak) і виключіть його з VPN.",
  "Scores with a VPN":
      "Рахунки з VPN",
  "Sports helper installed":
      "Спортивного помічника встановлено",
  "Add the Sports helper":
      "Додати спортивного помічника",
  "ESPN, where Sports Trak gets its scores, refuses most VPN servers. The free Sports helper is a small separate app: leave it out of your VPN (split tunneling) and Sports Trak's score requests skip the VPN, while VesperTV and your channels stay in it. It only fetches scores, only for VesperTV.":
      "ESPN, звідки Sports Trak бере рахунки, відхиляє більшість серверів VPN. Безкоштовний спортивний помічник — це невеликий окремий застосунок: виключіть його з VPN (роздільне тунелювання), і запити рахунків Sports Trak обходитимуть VPN, а VesperTV і ваші канали залишаться в ньому. Він отримує лише рахунки, лише для VesperTV.",
  "Leave it out of your VPN":
      "Виключіть його з VPN",
  "The Sports helper is installed. In your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "Спортивного помічника встановлено. У застосунку VPN виключіть VesperTV Sports helper з VPN (роздільне тунелювання).",
  "Trakt & Simkl": "Trakt і Simkl",
  "Track what you watch, lists in the Media Hub":
      "Відстежуйте переглянуте, списки в Media Hub",
  "Connected as {name} — press OK to disconnect":
      "Підключено як {name} — натисніть OK, щоб відключити",
  "Not available in this build yet": "У цій збірці ще недоступно",
  "Connect a watch tracker: what you watch in the Media Hub is marked as watched on your account, and your lists show up as Media Hub rows. Nothing is sent unless you connect an account.":
      "Підключіть трекер переглядів: те, що ви дивитеся в Media Hub, позначається як переглянуте у вашому обліковому записі, а ваші списки з'являються як рядки Media Hub. Нічого не надсилається, доки ви не підключите обліковий запис.",
  "Watchlist and trending rows, scrobbling":
      "Рядки списку перегляду та трендів, скроблінг",
  "Watching and plan-to-watch rows, scrobbling":
      "Рядки «Дивлюся» та «Планую», скроблінг",
  "Titles from your lists play through your stream add-ons (Media Hub sources), by IMDb id. Only titles with an IMDb id are reported.":
      "Назви з ваших списків відтворюються через ваші додатки потоків (джерела Media Hub) за ID IMDb. Повідомляються лише назви з ID IMDb.",
  "{name} connected.": "{name} підключено.",
  "Disconnect {name}?": "Відключити {name}?",
  "Its rows leave the Media Hub and plays are no longer reported. Your account itself is untouched.":
      "Його рядки зникнуть із Media Hub, а перегляди більше не повідомлятимуться. Сам обліковий запис не змінюється.",
  "Disconnect": "Відключити",
  "Couldn't reach {name}. Check the connection.":
      "Не вдалося зв'язатися з {name}. Перевірте з'єднання.",
  "The code expired. Try again.": "Термін дії коду минув. Спробуйте ще раз.",
  "Sign-in was not completed. Try again.":
      "Вхід не завершено. Спробуйте ще раз.",
  "Connect {name}": "Підключити {name}",
  "On your phone or computer, open": "На телефоні чи комп'ютері відкрийте",
  "and enter this code:": "і введіть цей код:",
  "Waiting for you to approve…": "Очікування вашого підтвердження…",
  "Try again": "Спробувати ще раз",
  "Trakt watchlist": "Список перегляду Trakt",
  "Trending on Trakt": "У тренді на Trakt",
  "Watching on Simkl": "Дивлюся на Simkl",
  "Simkl plan to watch": "Simkl: планую подивитися",
  "{n} channels": "Каналів: {n}",
  "No live games on your channels right now":
      "Зараз на ваших каналах немає ігор наживо",
  "Connect Jellyfin / Emby": "Підключити Jellyfin / Emby",
  "User name": "Ім'я користувача",
  "Connect": "Підключити",
  "Enter the server address and your user name.":
      "Введіть адресу сервера та ім'я користувача.",
  "Wrong user name or password.": "Неправильне ім'я користувача або пароль.",
  "This account has no movie or TV library.":
      "У цьому обліковому записі немає бібліотеки фільмів чи серіалів.",
  "Couldn't find a Jellyfin or Emby server at that address.":
      "За цією адресою не знайдено сервер Jellyfin або Emby.",
  "Sign in to your own Jellyfin or Emby server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server (no transcoding).":
      "Увійдіть на власний сервер Jellyfin або Emby: його бібліотеки фільмів і серіалів з'являться в Media Hub. Файли відтворюються так, як вони зберігаються на сервері (без перекодування).",
  "Your password is only sent to your server. VesperTV keeps the sign-in token the server gives back, not the password.":
      "Ваш пароль надсилається лише на ваш сервер. VesperTV зберігає токен входу, який повертає сервер, а не пароль.",
  "Media Hub": "Media Hub",
  "Media Hub sources": "Джерела Media Hub",
  "Add-on sources for the Media Hub tab":
      "Джерела-додатки для вкладки Media Hub",
  "Clear Media Hub?": "Очистити Media Hub?",
  "Clear Media Hub": "Очистити Media Hub",
  "Media Hub cleared.": "Media Hub очищено.",
  "Include Media Hub tab data": "Включити дані вкладки Media Hub",
  "Media Hub sources and their watch progress are sent too":
      "Джерела Media Hub і їхній прогрес перегляду теж надсилаються",
  "The other device keeps its own Media Hub sources":
      "Інший пристрій зберігає власні джерела Media Hub",
  "Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.":
      "Додайте джерело, щоб переглядати фільми й серіали. Підійде будь-яке джерело у форматі додатків catalog/stream.",
  "That link isn't a Media Hub source (it needs movie or series streams).":
      "Це посилання не є джерелом Media Hub (потрібні потоки фільмів або серіалів).",
  "Removes every Media Hub source and its saved catalog from this device.":
      "Видаляє всі джерела Media Hub та їхні збережені каталоги з цього пристрою.",
  "Hide Media Hub": "Приховати Media Hub",
  "Removes the Media Hub tab.": "Прибирає вкладку Media Hub.",
  "Hide Multiview": "Приховати мультиперегляд",
  "Removes the Multiview row and the player's Open in Multiview button.":
      "Прибирає рядок мультиперегляду та кнопку «Відкрити в мультиперегляді» в плеєрі.",
  "Genre": "Жанр",
  "All genres": "Усі жанри",
  "genre.Action": "Бойовик",
  "genre.Adventure": "Пригоди",
  "genre.Animation": "Анімація",
  "genre.Biography": "Біографія",
  "genre.Comedy": "Комедія",
  "genre.Crime": "Кримінал",
  "genre.Documentary": "Документальний",
  "genre.Drama": "Драма",
  "genre.Family": "Сімейний",
  "genre.Fantasy": "Фентезі",
  "genre.History": "Історичний",
  "genre.Horror": "Жахи",
  "genre.Mystery": "Детектив",
  "genre.Romance": "Мелодрама",
  "genre.Sci-Fi": "Фантастика",
  "genre.Sport": "Спорт",
  "genre.Thriller": "Трилер",
  "genre.War": "Воєнний",
  "genre.Western": "Вестерн",
  "genre.Reality-TV": "Реаліті-шоу",
  "genre.Talk-Show": "Ток-шоу",
  "genre.Game-Show": "Ігрове шоу",
  "OK: show/hide or add · Hold OK: favourite league, or send an added league back to the bank":
      "OK: показати/приховати або додати · Утримувати OK: улюблена ліга або повернути додану лігу до банку",
  "Make favourite league": "Зробити улюбленою лігою",
  "Remove from favourite": "Прибрати з улюбленого",
  "{tab} opens on it and its games come first in Live now":
      "{tab} відкривається на ній, а її ігри йдуть першими в «Зараз в ефірі»",
  "Send back to the league bank": "Повернути до банку ліг",
  "Favourite league": "Улюблена ліга",
  "◀ ▶ tabs  ·  OK to watch  ·  Hold OK for stats  ·  Back to close":
      "◀ ▶ вкладки  ·  OK — дивитися  ·  Утримувати OK — статистика  ·  «Назад» — закрити",
  "Click the game again or Enter: full screen  ·  Esc: stop":
      "Ще раз клацніть гру або Enter: на весь екран  ·  Esc: стоп",
  "Click again: watch here  ·  Hold: pick the channel":
      "Клацніть ще раз: дивитися тут  ·  Утримання: вибрати канал",
  "Movie genres": "Жанри фільмів",
  "TV show genres": "Жанри серіалів",
  "Recently watched": "Нещодавно переглянуте",
  "Clear recent searches": "Очистити нещодавні пошуки",
  "Data pool": "Дані потоку",
  "Data pool display": "Показ даних потоку",
  "Press OK while a live channel plays to open a second card under the channel info with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Натисніть OK, поки грає канал в ефірі, щоб відкрити другу картку під інформацією про канал із даними потоку: роздільність, частота кадрів, кодеки, бітрейт, варіанти якості, звукові доріжки, буфер і HDR. Вимк.: OK показує лише інформацію про канал.",
  "Reading the stream…": "Читання потоку…",
  "Video": "Відео",
  "Video bitrate": "Бітрейт відео",
  "Picture": "Зображення",
  "Quality variants": "Варіанти якості",
  "One (not adaptive)": "Один (не адаптивний)",
  "Audio": "Звук",
  "Audio tracks": "Звукові доріжки",
  "Stream": "Потік",
  "Buffered": "У буфері",
  "{seconds} s": "{seconds} с",
  "State": "Стан",
  "Buffering…": "Буферизація…",
  "Playing for {time}": "Відтворюється {time}",
  "Paused": "Призупинено",
  "Device HDR": "HDR пристрою",
  "Not reported by the stream": "Потік не повідомляє",
  "Mono": "Моно",
  "Stereo": "Стерео",
  "Direct stream": "Прямий потік",
  "Yes": "Так",
  "No": "Ні",
  "Stream bitrate": "Бітрейт потоку",
  "Declared bitrate": "Заявлений бітрейт",
  "Dropped frames": "Пропущені кадри",
  "(measured)": "(виміряно)",
  "Measuring…": "Вимірювання…",
  "Playlists & guide": "Плейлисти та телегід",
  "Your playlists and their logins, the TV guide (EPG) and the viewer profiles.":
      "Ваші плейлисти та дані входу, телегід (EPG) і профілі глядачів.",
  "Everything the Media Hub uses: its add-on sources, online subtitles, Trakt & Simkl watch tracking and the optional TMDB key.":
      "Усе, що використовує Media Hub: джерела-додатки, онлайн-субтитри, відстеження переглядів Trakt і Simkl та необов'язковий ключ TMDB.",
  "Interface": "Інтерфейс",
  "How the app looks and what it shows: theme, tabs, matching the TV's frame rate, the player's extras and reminders.":
      "Як виглядає застосунок і що він показує: тема, вкладки, підлаштування частоти кадрів телевізора, додаткові функції плеєра та нагадування.",
  "Hide Movies, TV Shows, Media Hub, Recordings or Multiview":
      "Приховати фільми, серіали, Media Hub, записи чи мультиперегляд",
  "Fixes for the picture on some Fire TV sticks":
      "Виправлення зображення на деяких Fire TV Stick",
  "Dolby Atmos to your soundbar or receiver":
      "Dolby Atmos на ваш саундбар чи ресивер",
  "Surround passthrough (Dolby Atmos)":
      "Пряма передача об'ємного звуку (Dolby Atmos)",
  "Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.":
      "Надсилає звук Dolby Digital, Dolby Atmos і DTS на ваш саундбар чи ресивер без змін (HDMI passthrough), щоб він міг відтворити Atmos. Вимк.: цей пристрій спершу перетворює такий звук на звичайне стерео/5.1, тож Atmos втрачається. Коли ввімкнено, гучність цього звуку регулюється лише на телевізорі чи ресивері, а якщо на каналі немає звуку, вимкніть це. Мультиперегляд завжди використовує звичайний звук (пряма передача там залишала вимкнені екрани відтворюватися). Діє з наступного каналу.",
  "Stream details when you press OK on a channel":
      "Дані потоку при натисканні OK на каналі",
  "One list for every playlist, or one per playlist":
      "Один список для всіх плейлистів або окремий для кожного",
  "The connections tip when opening Multiview":
      "Порада щодо підключень під час відкриття мультиперегляду",
  "The \"Hold > to resume\" pill": "Плашка «Утримуйте >, щоб продовжити»",
  "Language and clock, what plays when the app starts, Fast startup, and clearing your history.":
      "Мова й годинник, що грає під час запуску застосунку, швидкий запуск і очищення історії.",
  "App language and 24-hour clock": "Мова застосунку та 24-годинний формат",
  "Resume the last channel, Fast startup":
      "Продовження останнього каналу, швидкий запуск",
  "Clear searches, channels, Continue Watching":
      "Очистити пошуки, канали, «Продовжити перегляд»",
  "Device & data": "Пристрій і дані",
  "Move your whole setup to another device, keep a backup of it, and update VesperTV.":
      "Перенесіть усі налаштування на інший пристрій, зберігайте їхню резервну копію та оновлюйте VesperTV.",
  "Move to group…": "Перемістити до групи…",
  "Move {name} to": "Перемістити {name} до",
  "New group…": "Нова група…",
  "Back to {group}": "Назад до {group}",
  "New group": "Нова група",
  "Group name": "Назва групи",
  "{name} is now in {group}": "{name} тепер у {group}",
  "Delete this group": "Видалити цю групу",
  "{group} deleted. Its channels are back in their groups.":
      "Групу {group} видалено. Її канали повернулися до своїх груп.",
  "Press Back to use the app now. Movies and TV Shows keep updating behind it.":
      "Натисніть «Назад», щоб користуватися застосунком зараз. Фільми й серіали оновлюються далі у фоні.",
  "Update while VesperTV is closed": "Оновлювати, коли VesperTV закрито",
  "The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Телегід і ваші плейлисти оновлюються за звичайним розкладом навіть із закритим застосунком, тож вони готові, коли ви його відкриваєте. Деякі пристрої призупиняють це в режимі очікування. Також коли VesperTV лишається на екрані й ним ніхто не користується: ніколи під час відтворення, запису чи V-Musik і не протягом 30 хвилин після пульта.",
  "Update in the background": "Оновлювати у фоні",
  "When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.":
      "Коли настає час оновлення вмісту, одразу відкривати «Ефір», а фільми й серіали оновлювати у фоні. Вони заповнюються протягом кількох хвилин, і пульт може реагувати повільніше, доки не завершиться. Діє з наступного запуску.",
  "Fast startup": "Швидкий запуск",
  "Ask before exiting": "Питати перед виходом",
  "Back on the first screen asks before leaving, so one Back too many doesn't close the app.":
      "«Назад» на першому екрані питає перед виходом, тож зайве натискання «Назад» не закриває застосунок.",
  "Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn't close the app.":
      "Menu на першому екрані показує підказку, а друге Menu переходить на головний екран Apple TV, тож зайве Menu не закриває застосунок.",
  "Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.":
      "Відкриває застосунок, не чекаючи завантаження фільмів і серіалів; вони з'являються за кілька секунд. Для швидких пристроїв — залиште вимкненим на старішому пристрої, якщо застосунок закривається сам одразу після запуску. Діє з наступного запуску.",
  "{group} created. Hold OK on a channel > Move to group… to add channels.":
      "Групу {group} створено. Утримуйте OK на каналі > «Перемістити до групи…», щоб додати канали.",
  "Remove from {group}": "Прибрати з {group}",
  "Send log": "Надіслати журнал",
  "Send the app's log to the developer":
      "Надіслати журнал застосунку розробнику",
  "Sending...": "Надсилання...",
  "Send again": "Надіслати знову",
  "Log sent. Your code:": "Журнал надіслано. Ваш код:",
  "Mention this code on Reddit or Discord with what happened, so the developer can find your log.":
      "Вкажіть цей код на Reddit чи в Discord разом з описом того, що сталося, щоб розробник міг знайти ваш журнал.",
  "Something not working? Send the app's log to the VesperTV developer. It holds what the app did recently (this session and the last one) and your device model, nothing else.":
      "Щось не працює? Надішліть журнал застосунку розробнику VesperTV. Він містить те, що застосунок робив нещодавно (у цьому й попередньому сеансі), та модель пристрою, і нічого більше.",
  "Server addresses, user names, passwords and other private details are removed before sending.":
      "Адреси серверів, імена користувачів, паролі та інші приватні дані видаляються перед надсиланням.",
  "Too many logs sent from here. Try again in an hour.":
      "Звідси надіслано забагато журналів. Спробуйте через годину.",
  "Couldn't send the log. Check the internet connection and try again.":
      "Не вдалося надіслати журнал. Перевірте інтернет-з'єднання й спробуйте ще раз.",
  "Watch live": "Дивитися наживо",
  "Play from the start": "Відтворити з початку",
  "What has been recorded so far": "Те, що вже записано",
  "Stop recording": "Зупинити запис",
  "Keeps what has been recorded": "Зберігає вже записане",
  "Cancel recording": "Скасувати запис",
  "Delete recording": "Видалити запис",
  "Frees {size}": "Звільнить {size}",
  "Removes it from the list": "Прибирає його зі списку",
  "Recordings": "Записи",
  "Recording every {team} game": "Запис кожної гри {team}",
  "Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.":
      "Ще нічого не записано. Утримуйте OK на грі в {tab} і виберіть «Записати» або утримуйте OK на каналі в ефірі.",
  "Recording now": "Йде запис",
  "Recorded": "Записано",
  "{used} of {cap} GB used": "Використано {used} з {cap} ГБ",
  "{size} in the network folder": "{size} у мережевій папці",
  "Copy to this device": "Скопіювати на цей пристрій",
  "{size}, to watch without the network": "{size}, щоб дивитися без мережі",
  "Play from the network folder": "Відтворити з мережевої папки",
  "Copying to this device. It shows under Downloading.":
      "Копіювання на цей пристрій. Показується в розділі «Завантаження».",
  "On the network folder": "У мережевій папці",
  "Looking in the network folder…": "Пошук у мережевій папці…",
  "The network folder can't be reached: {reason}":
      "Мережева папка недоступна: {reason}",
  "Nothing new there. Downloads and recordings that another device saves there show up here.":
      "Там нічого нового. Завантаження та записи, які зберігає туди інший пристрій, з'являються тут.",
  "Save only": "Лише зберігати",
  "Saved. Its files show in Recordings; this device keeps saving to itself.":
      "Збережено. Її файли показуються в «Записах»; цей пристрій і далі зберігає у себе.",
  "Taking a tablet on a trip? Set up the same folder on it with Save only, then copy what the TV saved there: Recordings > On the network folder.":
      "Берете планшет у поїздку? Налаштуйте на ньому ту ж папку з «Лише зберігати», а потім скопіюйте те, що туди зберіг телевізор: Записи > У мережевій папці.",
  "The file is no longer in the network folder":
      "Файлу більше немає в мережевій папці",
  "REC · {size}": "ЗАП · {size}",
  "Waiting for a channel": "Очікування каналу",
  "Interrupted · {size}": "Перервано · {size}",
  "Missed": "Пропущено",
  "Failed": "Помилка",
  "Live channel": "Канал в ефірі",
  "Start early: {min} min": "Почати раніше: {min} хв",
  "Before a show's or game's scheduled start":
      "До запланованого початку передачі або гри",
  "Keep recording: {min} min": "Продовжувати запис: {min} хв",
  "After a show's or game's scheduled end, for overtime and late programmes. Ends sooner when another recording needs the connection.":
      "Після запланованого кінця передачі або гри, на овертайми та затримки. Закінчується раніше, якщо з'єднання потрібне іншому запису.",
  "Space for recordings: {gb} GB": "Місце для записів: {gb} ГБ",
  "{used} used. Recording stops when this is full or the storage has less than 1 GB left.":
      "Використано {used}. Запис зупиняється, коли місце заповнено або в сховищі залишилося менше 1 ГБ.",
  "Save recordings to": "Зберігати записи в",
  "USB drive / SD card": "USB-накопичувач / SD-карта",
  "This device": "Цей пристрій",
  "{free} free of {total}": "Вільно {free} з {total}",
  "Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.":
      "Підключіть USB-накопичувач або SD-карту, щоб записувати на них. Записи на цьому пристрої видаляються, якщо VesperTV видалити.",
  "Recording in progress": "Триває запис",
  "{title} is recording on {channel}. Your playlist allows one connection, so playing another of its channels stops the recording.":
      "{title} записується на {channel}. Ваш плейлист дозволяє одне підключення, тож відтворення іншого його каналу зупинить запис.",
  "Recording cancelled": "Запис скасовано",
  "Not enough free space to record": "Недостатньо вільного місця для запису",
  "Recording {title}": "Запис {title}",
  "{title} will be recorded": "{title} буде записано",
  "No longer recording every {team} game":
      "Більше не записуються всі ігри {team}",
  "Every {team} game will be recorded": "Усі ігри {team} буде записано",
  "Waiting for a channel in the guide": "Очікування каналу в телегіді",
  "Record": "Записати",
  "{channel} · starts now": "{channel} · починається зараз",
  "{channel} · from {time}": "{channel} · з {time}",
  "Stop recording every {team} game": "Зупинити запис усіх ігор {team}",
  "Record every {team} game": "Записувати всі ігри {team}",
  "Recordings already made are kept": "Уже зроблені записи зберігаються",
  "One team at a time, on the channel {tab} picks":
      "Одна команда за раз, на каналі, який вибирає {tab}",
  "Replaces {team}": "Замінює {team}",
  "Recording stopped": "Запис зупинено",
  "Margins, space and where recordings are saved":
      "Запас часу, місце та куди зберігаються записи",
  "Record until the show ends": "Записувати до кінця передачі",
  "Record until I stop it": "Записувати, доки я не зупиню",
  "Keeps going across shows (4 hours at most)":
      "Продовжується через кілька передач (не більше 4 годин)",
  "{title} · stops at {time}": "{title} · зупиняється о {time}",
  "No guide for this channel: stops after 2 hours":
      "Для цього каналу немає телегіда: зупиниться через 2 години",
  "Cleared": "Очищено",
  "Saved — key verified ✓": "Збережено — ключ перевірено ✓",
  "Saved, but {service} rejected the key — double-check it":
      "Збережено, але {service} відхилив ключ — перевірте його",
  "This page doesn't add movies or shows":
      "Ця сторінка не додає фільми чи серіали",
  "Open Media Hub sources": "Відкрити джерела Media Hub",
  "What these keys do": "Для чого ці ключі",
  "Only for the \"Ready\" tag. Add content in Media Hub sources":
      "Лише для позначки «Готово». Вміст додається в Джерелах Media Hub",
  "College": "Коледж",
  "Support VesperTV": "Підтримати VesperTV",
  "How you can help": "Як ви можете допомогти",
  "VesperTV is free and always will be: no ads, no tracking, no paid features. The support page shows how you can help pay for the server, the website and development.":
      "VesperTV безкоштовний і завжди таким буде: без реклами, без стеження, без платних функцій. Сторінка підтримки показує, як допомогти оплатити сервер, вебсайт і розробку.",
  "Supporting is a thank-you, never a paywall: everyone gets the same app.":
      "Підтримка — це подяка, а не платний доступ: усі отримують той самий застосунок.",
  "Language and clock, what plays when the app starts, Fast startup, your Home wallpaper, clearing your history, and remote tips.":
      "Мова й годинник, що грає під час запуску застосунку, швидкий запуск, шпалери головної, очищення історії та поради щодо пульта.",
  "Remote tips": "Поради щодо пульта",
  "Every hold menu and shortcut, on your phone":
      "Усі меню утримання та комбінації — на вашому телефоні",
  "Every hold menu and remote shortcut, on one page: hold OK on channels, groups and posters, the side panel on ← in full screen, Multiview, Sports Trak and more.":
      "Усі меню утримання та комбінації пульта на одній сторінці: утримання OK на каналах, групах і постерах, бічна панель на ← у повноекранному режимі, мультиперегляд, Sports Trak та інше.",
  "Scan with your phone, or open": "Скануйте телефоном або відкрийте",
  "Open": "Відкрити",
  "The basics: hold OK (about half a second) opens a menu almost everywhere. Back always steps out one level. OK twice on a channel = full screen.":
      "Основне: утримання OK (близько пів секунди) відкриває меню майже всюди. «Назад» завжди виходить на один рівень. Двічі OK на каналі = на весь екран.",
  "Fetching…": "Отримання…",
  "Plays through your other sources": "Відтворюється через інші ваші джерела",
  "Search Live TV, Movies, TV Shows & the Media Hub":
      "Пошук в ефірі, фільмах, серіалах і Media Hub",
  "This file's format can't be played here. Try another stream (an MKV or MP4 one).":
      "Формат цього файлу тут не відтворюється. Спробуйте інший потік (MKV або MP4).",
  "Your source sent a message instead of the video:":
      "Ваше джерело надіслало повідомлення замість відео:",
  "Check your source (plan limits, active downloads), or pick another stream.":
      "Перевірте джерело (ліміти тарифу, активні завантаження) або виберіть інший потік.",
  "Added to the Media Hub: {names}": "Додано до Media Hub: {names}",
  "Added to subtitle add-ons: {names}": "Додано до додатків субтитрів: {names}",
  "Already added: {names}": "Уже додано: {names}",
  "Not usable in VesperTV: {names}": "Не підходять для VesperTV: {names}",
  "Couldn't reach: {names}": "Не вдалося зв'язатися: {names}",
  "On your phone, scan the code or open":
      "На телефоні скануйте код або відкрийте",
  "Code": "Код",
  "Add {n} add-ons": "Додати додатки ({n})",
  "Already added": "Уже додано",
  "Can't play in VesperTV": "Не відтворюється у VesperTV",
  "Several links at once work too.": "Можна й кілька посилань одразу.",
  "{n} links checked": "Перевірено посилань: {n}",
  "Press OK while a channel, movie or episode plays to open a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Натисніть OK, поки грає канал, фільм чи епізод, щоб відкрити картку з даними потоку: роздільність, частота кадрів, кодеки, бітрейт, варіанти якості, звукові доріжки, буфер і HDR. Вимк.: OK показує лише інформацію про канал.",
  "Stream details when you press OK while watching":
      "Дані потоку при натисканні OK під час перегляду",
  "East Division": "Східний дивізіон",
  "West Division": "Західний дивізіон",
  "Score unavailable": "Рахунок недоступний",
  "Passing yards": "Ярди пасом",
  "Rushing yards": "Ярди вибіганням",
  "Net offence": "Чистий напад",
  "First downs": "Перші дауни",
  "Sacks": "Секи",
  "2nd down conversions": "Реалізація других даунів",
  "Turnovers": "Втрати м'яча",
  "Penalties (yards)": "Штрафи (ярди)",
  "Field goals": "Філд-голи",
  "Time of possession": "Час володіння",
  "Punting": "Панти",
  "Kickoffs": "Кікофи",
  "Kickoff returns": "Повернення кікофів",
  "Punt returns": "Повернення пантів",
  "Pick channels myself": "Вибрати канали самому",
  "All groups": "Усі групи",
  "{count} selected": "Вибрано: {count}",
  "Select results": "Вибрати результати",
  "Clear results": "Очистити результати",
  "Browse all channels": "Переглянути всі канали",
  "My sports channels": "Мої спортивні канали",
  "List name": "Назва списку",
  "Add to list": "Додати до списку",
  "Create list": "Створити список",
  "Edit list": "Змінити список",
  "Versions": "Версії",
  "My lists": "Мої списки",
  "League networks": "Мережі ліг",
  "Sports networks": "Спортивні мережі",
  "Regional channels": "Регіональні канали",
  "Channels": "Канали",
  "Games": "Ігри",
  "Use a playlist group": "Використати групу плейлиста",
  "Rename list": "Перейменувати список",
  "Delete list": "Видалити список",
  "Filters": "Фільтри",
  "Edit tags": "Змінити теги",
  "Country": "Країна",
  "Network": "Мережа",
  "Sport": "Спорт",
  "League": "Ліга",
  "Group": "Група",
  "Unknown": "Невідомо",
  "Clear all": "Очистити все",
  "Keep this list updated": "Тримати цей список оновленим",
  "Comma-separated tags": "Теги через кому",
  "Add sources": "Додати джерела",
  "More sources": "Більше джерел",
  "Your added source": "Додане вами джерело",
  "This game": "Ця гра",
  "hockey": "хокей",
  "basketball": "баскетбол",
  "football": "американський футбол",
  "soccer": "футбол",
  "baseball": "бейсбол",
  "tennis": "теніс",
  "golf": "гольф",
  "racing": "перегони",
  "Trailer": "Трейлер",
  "Cast": "Актори",
  "Unable to open trailer": "Не вдалося відкрити трейлер",
  "Next episode airs {date}": "Наступний епізод виходить {date}",
  "Next episode: {code} · {date}": "Наступний епізод: {code} · {date}",
  "YouTube playback needs Android System WebView or Microsoft Edge WebView2.":
      "Для відтворення YouTube потрібен Android System WebView або Microsoft Edge WebView2.",
  "YouTube could not play this video ({code}).":
      "YouTube не зміг відтворити це відео ({code}).",
  "Open in YouTube": "Відкрити в YouTube",
  "Back 10 seconds": "Назад на 10 секунд",
  "Forward 10 seconds": "Вперед на 10 секунд",
  "Play / pause": "Відтворити / пауза",
  "Mark season watched": "Позначити сезон як переглянутий",
  "Mark season unwatched": "Позначити сезон як непереглянутий",
  "Season {season} marked as watched":
      "Сезон {season} позначено як переглянутий",
  "Season {season} marked as unwatched":
      "Сезон {season} позначено як непереглянутий",
  "Colour": "Колір",
  "Kids profile": "Дитячий профіль",
  "Photo": "Фото",
  "Profile": "Профіль",
  "Actions": "Дії",
  "Active": "Активний",
  "Kids & PIN": "Діти та PIN",
  "Scan with your phone to add a photo": "Скануйте телефоном, щоб додати фото",
  "Choose a photo": "Вибрати фото",
  "Remove photo": "Видалити фото",
  "Choose a photo and tap Send to TV.":
      "Виберіть фото й натисніть «Надіслати на ТВ».",
  "Your photo appears here automatically.":
      "Ваше фото з'явиться тут автоматично.",
  "Could not read photo. Choose a JPEG or PNG under 2 MB.":
      "Не вдалося прочитати фото. Виберіть JPEG або PNG до 2 МБ.",
  "Could not save profile. Try again.":
      "Не вдалося зберегти профіль. Спробуйте ще раз.",
  "Watch history": "Історія переглядів",
  "Hidden groups and channels": "Приховані групи та канали",
  "Home rows layout": "Макет рядків головної",
  "What should this profile get from Main?":
      "Що цей профіль має отримати з «Основного»?",
  "Copies are independent. Playlists, accounts and device settings stay shared.":
      "Копії незалежні. Плейлисти, облікові записи та налаштування пристрою залишаються спільними.",
  "Everything": "Усе",
  "None": "Нічого",
  "Save name": "Зберегти ім'я",
  "Saving…": "Збереження…",
  "Profile restrictions are fixed when the profile is created.":
      "Обмеження профілю фіксуються під час його створення.",
  "{n} groups allowed": "Дозволено груп: {n}",
  "{groups} groups hidden · {channels} channels hidden":
      "Приховано груп: {groups} · каналів: {channels}",
  "Main cannot be deleted": "«Основний» не можна видалити",
  "Hold OK on a profile to edit it. Hold OK on a season to mark it watched or unwatched.":
      "Утримуйте OK на профілі, щоб змінити його. Утримуйте OK на сезоні, щоб позначити його переглянутим чи непереглянутим.",
  "Coming soon": "Незабаром",
  "Expand": "Розгорнути",
  "Fill the screen with the Timeline guide":
      "Заповнити екран телегідом «Шкала часу»",
  "Channel numbers": "Номери каналів",
  "Show a number before each channel in the guide.":
      "Показувати номер перед кожним каналом у телегіді.",
  "Long channel names on two lines": "Довгі назви каналів у два рядки",
  "Channel names that don't fit go on a second line in the guide.":
      "Назви каналів, що не вміщаються, переносяться в програмі на другий рядок.",
  "Programme details in the guide": "Подробиці програми в телегіді",
  "Stay on a programme for 1 second to see its description under it.":
      "Затримайтеся на програмі 1 секунду, щоб побачити її опис під нею.",
  "The live channel fills the screen behind a see-through guide":
      "Канал в ефірі заповнює екран за прозорим телегідом",
  "Source: {source}": "Джерело: {source}",
  "File size: {size}": "Розмір файлу: {size}",
  "File size unavailable": "Розмір файлу недоступний",
  "Automatic trailers": "Автоматичні трейлери",
  "Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.":
      "Автоматично відтворювати доступні трейлери зі звуком на сторінках фільмів і серіалів IPTV та Media Hub.",
  "Trailers": "Трейлери",
  "Play trailers automatically on movie and show pages":
      "Автоматично відтворювати трейлери на сторінках фільмів і серіалів",
  "Trailers on Media Hub cards": "Трейлери на картках Media Hub",
  "Resting on a title in Media Hub's rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide).":
      "Коли ви зупиняєтеся на назві в рядах і колекціях Media Hub, її картка розширюється і відтворює трейлер зі звуком (Розгорнути колекцію: коли Постери на Широкі).",
  "Remove \"{title}\" from history?": "Видалити «{title}» з історії?",
  "Import from storage": "Імпорт зі сховища",
  "Add M3U playlists and Media Hub sources from USB or external storage":
      "Додайте M3U-плейлисти та джерела Media Hub з USB чи зовнішнього сховища",
  "Choose a folder": "Вибрати папку",
  // Add Playlist > File (2026-12-05).
  "This file is empty.": "Цей файл порожній.",
  "This file is too big (over {mb} MB).": "Цей файл завеликий (понад {mb} МБ).",
  "This file is one stream (HLS), not a list of channels.":
      "Цей файл — один потік (HLS), а не список каналів.",
  "This is not a channel playlist. Choose an M3U file.":
      "Це не плейлист каналів. Виберіть файл M3U.",
  "All files": "Усі файли",
  "Send it from your phone": "Надішліть з телефона",
  "Scan this code with your phone on the same Wi-Fi as this TV and pick the playlist file there (Downloads, Google Drive, iCloud…). It comes straight to this TV, not through the internet.":
      "Скануйте цей код телефоном у тій самій мережі Wi-Fi, що й цей телевізор, і виберіть там файл плейлиста (Завантаження, Google Drive, iCloud…). Він надходить прямо на цей телевізор, без інтернету.",
  "No network address found. Connect this TV to your Wi-Fi or network, then try again.":
      "Мережеву адресу не знайдено. Підключіть цей телевізор до Wi-Fi або мережі й спробуйте ще раз.",
  "Pick the playlist file and tap Send to TV.":
      "Виберіть файл плейлиста й торкніться Send to TV.",
  "Check the name here, then press Add Playlist.":
      "Перевірте назву тут, потім натисніть Додати плейлист.",
  "Receiving… {size}": "Отримання… {size}",
  "Received {name}. Send another file to replace it.":
      "Отримано {name}. Надішліть інший файл, щоб замінити його.",
  "This device has no file picker. Send the file from your phone instead.":
      "На цьому пристрої немає вибору файлів. Надішліть файл зі свого телефона.",
  "Could not read this file.": "Не вдалося прочитати цей файл.",
  "Received {name} from your phone. Check the name, then press Add Playlist.":
      "Отримано {name} з вашого телефона. Перевірте назву, потім натисніть Додати плейлист.",
  "Playlist file": "Файл плейлиста",
  "Copying the file…": "Копіювання файлу…",
  "Current file: {name}": "Поточний файл: {name}",
  "No file chosen yet.": "Файл ще не вибрано.",
  "Choose a file": "Вибрати файл",
  "Choose another file": "Вибрати інший файл",
  "The playlist stays on this device: Sync leaves it out, Transfer and backups take it along. Update Content reads this copy again; for a newer file, choose it again.":
      "Плейлист залишається на цьому пристрої: Синхронізація його пропускає, перенесення та резервні копії забирають його з собою. Оновити вміст знову читає цю копію; для новішого файлу виберіть його ще раз.",
  "Choose a playlist file first.": "Спершу виберіть файл плейлиста.",
  "The file is gone. Choose it again.":
      "Файлу вже немає. Виберіть його ще раз.",
  "File": "Файл",
  "On this device only: Sync leaves it out. Update Content reads this copy again; for a newer file, choose it again.":
      "Лише на цьому пристрої: Синхронізація його пропускає. Оновити вміст знову читає цю копію; для новішого файлу виберіть його ще раз.",
  "Choose the file again": "Вибрати файл ще раз",
  "The playlist file is no longer on this device. Choose it again in Playlist Manager.":
      "Файлу плейлиста вже немає на цьому пристрої. Виберіть його ще раз у Менеджері плейлистів.",
  "Page does not open on the phone? A VPN on this TV can block it: turn the VPN off while you send the file.":
      "Сторінка не відкривається на телефоні? VPN на цьому телевізорі може її блокувати: вимкніть VPN, поки надсилаєте файл.",
  "Import from storage?": "Імпортувати зі сховища?",
  "Import": "Імпортувати",
  "Import \"{name}\"? M3U playlists and included Media Hub sources are added without replacing your current setup.":
      "Імпортувати «{name}»? M3U-плейлисти та включені джерела Media Hub додаються без заміни поточних налаштувань.",
  "Import M3U playlists and Media Hub source links from USB, SD card or external storage. Choose M3U/M3U8 playlists or TXT/JSON source files.":
      "Імпортуйте M3U-плейлисти та посилання на джерела Media Hub з USB, SD-карти чи зовнішнього сховища. Виберіть M3U/M3U8-плейлисти або файли джерел TXT/JSON.",
  "Could not read this storage location. Use Choose a folder to grant access.":
      "Не вдалося прочитати це місце сховища. Використайте «Вибрати папку», щоб надати доступ.",
  "No folder picker on this device. Browse the storage devices below instead.":
      "На цьому пристрої немає вибору папок. Натомість перегляньте пристрої зберігання нижче.",
  "No playlists or source files in this folder.":
      "У цій папці немає плейлистів чи файлів джерел.",
  "Imported {items} playlist items and {sources} Media Hub sources. {existing} sources already existed; {failed} could not be reached.":
      "Імпортовано елементів плейлистів: {items}, джерел Media Hub: {sources}. Уже існувало джерел: {existing}; недоступних: {failed}.",
  "Could not import this file. Choose an M3U channel playlist or a TXT/JSON file containing Media Hub manifest links.":
      "Не вдалося імпортувати цей файл. Виберіть M3U-плейлист каналів або файл TXT/JSON із посиланнями на маніфести Media Hub.",
  "Hide profiles": "Приховати профілі",
  "Hides the profiles row on Home.": "Приховує рядок профілів на головній.",
  "Mini player on Home": "Міні-плеєр на головній",
  "OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.":
      "OK на картці ефіру відтворює її у правому верхньому куті головної, ще одне OK відкриває на весь екран (з увімкненим «Перегляд при виділенні» картка, на якій ви зупинилися, грає сама). «Відтворити/Пауза» або утримання OK вимикає його.",
  "Stop mini player": "Зупинити міні-плеєр",
  "Turn off the mini player": "Вимкнути міні-плеєр",
  "Turn on the mini player": "Увімкнути міні-плеєр",
  "Preferred audio language": "Бажана мова звуку",
  "Preferred subtitle language": "Бажана мова субтитрів",
  "Source default": "Як у джерелі",
  "Movies and episodes use these languages when available. Your manual track choices take priority when resuming.":
      "Фільми та епізоди використовують ці мови, коли вони доступні. Ваш ручний вибір доріжок має пріоритет під час продовження.",
  "Playback": "Відтворення",
  "Frame rate & resolution": "Частота кадрів і роздільність",
  "Video, audio, subtitles, trailers and player behaviour.":
      "Відео, звук, субтитри, трейлери та поведінка плеєра.",
  "Theme, tabs, favourites and how the app looks.":
      "Тема, вкладки, улюблене та вигляд застосунку.",
  "Audio languages, subtitles and surround sound":
      "Мови звуку, субтитри та об'ємний звук",
  "Media Hub playback": "Відтворення Media Hub",
  "Default stream selection for movies and episodes":
      "Вибір потоку за замовчуванням для фільмів і епізодів",
  "Boxing": "Бокс",
  "Stream sources": "Джерела потоків",
  "Up/Down: browse · OK: switch · Back: close":
      "Вгору/вниз: перегляд · OK: перемкнути · «Назад»: закрити",
  "Could not load stream sources.": "Не вдалося завантажити джерела потоків.",
  "Could not switch stream. Try another source.":
      "Не вдалося перемкнути потік. Спробуйте інше джерело.",
  "Current stream": "Поточний потік",
  "Size unknown": "Розмір невідомий",
  "View source URL": "Переглянути URL джерела",
  "Source URL": "URL джерела",
  "Copy URL": "Копіювати URL",
  "URL copied": "URL скопійовано",
  "Goals alert": "Сповіщення про голи",
  "Score alerts for My Teams on any screen":
      "Сповіщення про рахунок «Моїх команд» на будь-якому екрані",
  "Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.":
      "Показувати сповіщення вгорі ліворуч, коли команда з «Моїх команд» забиває. Сповіщення йдуть за потоком рахунків і призупиняються, коли рахунки приховано.",
  "{team} scored!": "{team} забиває!",
  "{first} {firstScore} – {secondScore} {second}":
      "{first} {firstScore} – {secondScore} {second}",
  "Catch-up is not available for this channel.":
      "Архів недоступний для цього каналу.",
  "This programme is not available in catch-up.":
      "Ця програма недоступна в архіві.",
  "Hide Catch-up group": "Приховати групу «Архів»",
  "Removes the TV tab's Catch-up row (every channel you can replay).":
      "Прибирає рядок «Архів» на вкладці «ТБ» (усі канали, які можна переглянути повторно).",
  "No channels with catch-up.": "Немає каналів з архівом.",
  "Catch-up playlists": "Плейлисти з архівом",
  "Hidden here · {n} channels": "Приховано тут · каналів: {n}",
  "Catch-up": "Архів",
  "Previous programme": "Попередня програма",
  "Next programme": "Наступна програма",
  "Watch from the start": "Дивитися з початку",
  "{time} behind live": "Відставання від ефіру: {time}",
  "Back to live": "Назад до ефіру",
  "Catch-up {time}": "Архів {time}",
  "Now": "Зараз",
  "Refined finish": "Вишукане оформлення",
  "Glossy surfaces, reflections and blur. Uses more graphics resources.":
      "Глянцеві поверхні, відблиски та розмиття. Використовує більше графічних ресурсів.",
  "Video HDR": "HDR відео",
  "Decoder HDR": "HDR декодера",
  "Unknown / not reported": "Невідомо / не повідомлено",
  "{format} (stream)": "{format} (потік)",
  "{format} (decoder)": "{format} (декодер)",
  "File size": "Розмір файлу",
  "Remove goals alert for {league}":
      "Прибрати сповіщення про голи для {league}",
  "Goals alert for all of {league}": "Сповіщення про голи для всієї {league}",
  "Notify me of every goal in this league (while VesperTV is open). Hide scores pauses alerts.":
      "Сповіщати про кожен гол у цій лізі (поки VesperTV відкрито). Приховування рахунків призупиняє сповіщення.",
  "Watch game button": "Кнопка «Дивитися гру»",
  "A reminded game offers Watch game in the player at kickoff":
      "Гра з нагадуванням пропонує «Дивитися гру» в плеєрі на початку",
  "When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.":
      "Коли гра з нагадуванням ось-ось почнеться, у плеєрі на 10 хвилин з'являється кнопка «Дивитися гру». Натисніть «Вгору» з панелі плеєра, щоб дістатися до неї, а потім OK, щоб перемкнутися на гру на її найкращому каналі. Встановіть нагадування утриманням на грі. {app} має бути відкритий. Зберігається для цього глядача.",
  "Watch game": "Дивитися гру",
  // The player's Game stats option and Sports Trak's game menu (2026-12-05).
  "Game stats": "Статистика гри",
  "When the next episode starts by itself":
      "Коли наступний епізод запускається сам",
  "Play the next episode": "Відтворити наступний епізод",
  "30 seconds before the end": "За 30 секунд до кінця",
  "When the episode ends": "Коли епізод закінчується",
  "Never": "Ніколи",
  "{when}. On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "{when}. В епізодах серіалів картка «Далі» веде зворотний відлік, і наступний епізод запускається сам. «Ніколи»: без відліку; епізод грає до кінця.",
  "Set goals alert for this match": "Сповіщати про голи в цьому матчі",
  "Remove goals alert for this match":
      "Прибрати сповіщення про голи в цьому матчі",
  "Notify me when either team scores (while VesperTV is open). Hide scores pauses alerts.":
      "Сповіщати, коли будь-яка з команд забиває (поки VesperTV відкрито). Приховування рахунків призупиняє сповіщення.",
  "Could not save score alert.": "Не вдалося зберегти сповіщення про рахунок.",
  "1 hour before": "За 1 годину",
  "1 day before": "За 1 день",
  "1 week before": "За 1 тиждень",
  "At game time only": "Лише на початку гри",
  "15 minutes before": "За 15 хвилин",
  "Reminder timing": "Час нагадування",
  "Advance reminders also notify at game time. VesperTV must be open.":
      "Завчасні нагадування також сповіщають на початку гри. VesperTV має бути відкритий.",
  "This reminder time has passed": "Цей час нагадування вже минув",
  "Choose when to be reminded (while VesperTV is open)":
      "Виберіть, коли нагадати (поки VesperTV відкрито)",
  "Starts in 1 hour": "Початок через 1 годину",
  "Starts in 1 day": "Початок через 1 день",
  "Starts in 1 week": "Початок через 1 тиждень",
  "Schedule": "Розклад",
  "Every game of the season, cups included":
      "Усі ігри сезону, включно з кубками",
  "Could not load the schedule.": "Не вдалося завантажити розклад.",
  "OK: stats, watch or game menu · Hold OK: game menu · CH+/CH-: month":
      "OK: статистика, перегляд або меню гри · Утримувати OK: меню гри · CH+/CH-: місяць",
  "No game this day.": "Цього дня немає гри.",
  "Next game": "Наступна гра",
  "Newest": "Найновіші",
  "What happens when a catch-up programme ends":
      "Що відбувається, коли програма з архіву закінчується",
  "Keep playing after the programme": "Продовжувати відтворення після програми",
  "Off: catch-up pauses when the programme you picked ends, so the next one doesn't start on its own; press Play to carry on. On: it keeps going like the channel did.":
      "Вимк.: архів призупиняється, коли вибрана програма закінчується, тож наступна не запускається сама; натисніть «Відтворити», щоб продовжити. Увімк.: відтворення триває, як на каналі.",
  "Channel schedule": "Розклад каналу",
  "▲ ▼ programmes  ·  OK to watch  ·  Back to close":
      "▲ ▼ програми  ·  OK — дивитися  ·  «Назад» — закрити",
  "On now  ·  OK to watch live": "Зараз в ефірі  ·  OK — дивитися наживо",
  "Catch-up  ·  OK to watch from the start":
      "Архів  ·  OK — дивитися з початку",
  "Upcoming": "Найближчі",
  "Show group counts": "Показувати кількість у групах",
  "How many channels, movies or shows each group holds, beside its name.":
      "Скільки каналів, фільмів чи серіалів містить кожна група, поруч із її назвою.",
  "{m} min back": "{m} хв тому",
  "Starts in 5 minutes": "Початок через 5 хвилин",
  "5 minutes before and at programme time (while VesperTV is open)":
      "За 5 хвилин до програми та на її початку (поки VesperTV відкрито)",
  "Overlaps {title}. Your playlist has no free recording connection.":
      "Перетинається з {title}. У вашому плейлисті немає вільного підключення для запису.",
  "Records the programme start to end. Manage it in Recordings.":
      "Записує програму від початку до кінця. Керуйте нею в «Записах».",
  "Could not schedule recording. Check recording storage and try again.":
      "Не вдалося запланувати запис. Перевірте сховище для записів і спробуйте ще раз.",
  "▲ ▼ programmes  ·  OK for options  ·  Back to close":
      "▲ ▼ програми  ·  OK — параметри  ·  «Назад» — закрити",
  "Upcoming  ·  OK to remind or record":
      "Найближчі  ·  OK — нагадати або записати",
  "Recording scheduled. Android may delay the start without exact alarm access.":
      "Запис заплановано. Android може відкласти початок без доступу до точних будильників.",
  "Connect Jellyfin / Emby / Plex": "Підключити Jellyfin / Emby / Plex",
  "Connect Plex": "Підключити Plex",
  "Sign in on your phone and choose a Plex server":
      "Увійдіть на телефоні та виберіть сервер Plex",
  "Sign in with Plex on your phone, then choose a server. Your movie and TV libraries appear in the Media Hub. Files play directly, without transcoding.":
      "Увійдіть через Plex на телефоні, а потім виберіть сервер. Ваші бібліотеки фільмів і серіалів з'являться в Media Hub. Файли відтворюються напряму, без перекодування.",
  "Could not connect to Plex. Try again.":
      "Не вдалося підключитися до Plex. Спробуйте ще раз.",
  "Plex sign-in expired. Try again.":
      "Термін входу в Plex минув. Спробуйте ще раз.",
  "Plex access was denied. Sign in again.":
      "У доступі до Plex відмовлено. Увійдіть знову.",
  "Could not reach this Plex server. Check that it is online and accessible from this device.":
      "Не вдалося зв'язатися із цим сервером Plex. Перевірте, що він увімкнений і доступний з цього пристрою.",
  "Choose a Plex server": "Виберіть сервер Plex",
  "No Plex servers are available on this account.":
      "У цьому обліковому записі немає доступних серверів Plex.",
  "Sign in again": "Увійти знову",
  "Scan the QR code or visit {url} and enter this code:":
      "Скануйте QR-код або відвідайте {url} і введіть цей код:",
  "Customize title page": "Налаштувати сторінку назви",
  "Choose the order of rows below title details. Saved for this viewer.":
      "Виберіть порядок рядків під даними назви. Зберігається для цього глядача.",
  "Set preferred channel": "Задати бажаний канал",
  "Automatic channel": "Автоматичний канал",
  "Preferred channel for {team}": "Бажаний канал для {team}",
  "Saved channel is unavailable": "Збережений канал недоступний",
  "Hold OK on a team for schedule, preferred channel or unfollow · on a game to pick the channel":
      "Утримуйте OK на команді для розкладу, бажаного каналу чи відписки · на грі, щоб вибрати канал",
  "Channel preferences and settings for {tab}.":
      "Налаштування каналів і параметри для {tab}.",
  "Preferred channel countries": "Бажані країни каналів",
  "Prefer local channels while keeping other matches available":
      "Віддавати перевагу місцевим каналам, зберігаючи інші збіги",
  "Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.":
      "Віддавати перевагу цим країнам серед каналів, що відповідають грі. Інші країни залишаються доступними. Ваш вибір каналів для гри та команди все одно йде першим.",
  "Selected countries have equal priority. Match evidence comes before country, then video quality within each group. Saved for this viewer.":
      "Вибрані країни мають однаковий пріоритет. Ознаки збігу йдуть перед країною, потім якість відео в кожній групі. Зберігається для цього глядача.",
  "No country preference": "Без переваги країни",
  "Keep the current automatic ranking":
      "Залишити поточне автоматичне впорядкування",
  "Canada": "Канада",
  "United States": "США",
  "United Kingdom": "Велика Британія",
  "Portugal": "Португалія",
  "Greece": "Греція",
  "Ireland": "Ірландія",
  "Netherlands": "Нідерланди",
  "Belgium": "Бельгія",
  "Switzerland": "Швейцарія",
  "Austria": "Австрія",
  "Denmark": "Данія",
  "Sweden": "Швеція",
  "Norway": "Норвегія",
  "Finland": "Фінляндія",
  "Poland": "Польща",
  "Czechia": "Чехія",
  "Slovakia": "Словаччина",
  "Hungary": "Угорщина",
  "Romania": "Румунія",
  "Bulgaria": "Болгарія",
  "Croatia": "Хорватія",
  "Serbia": "Сербія",
  "Slovenia": "Словенія",
  "Bosnia and Herzegovina": "Боснія і Герцеговина",
  "Albania": "Албанія",
  "Türkiye": "Туреччина",
  "Ukraine": "Україна",
  "Australia": "Австралія",
  "New Zealand": "Нова Зеландія",
  "Brazil": "Бразилія",
  "Mexico": "Мексика",
  "Argentina": "Аргентина",
  "Cyprus": "Кіпр",
  "Estonia": "Естонія",
  "Latvia": "Латвія",
  "Lithuania": "Литва",
  "Luxembourg": "Люксембург",
  "Malta": "Мальта",
  "Iceland": "Ісландія",
  "Preferred playlist": "Бажаний плейлист",
  "Try matching channels from this playlist first":
      "Спершу пробувати канали з цього плейлиста",
  "Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.":
      "Серед порівнянних збігів гри віддавати перевагу цьому плейлисту, потім бажаним країнам, потім якості відео. Ваш вибір каналів для гри та команди все одно йде першим. Інші плейлисти залишаються доступними.",
  "Your preferred playlist is unavailable or disabled. Other matching playlists will be used.":
      "Бажаний плейлист недоступний або вимкнений. Буде використано інші відповідні плейлисти.",
  "No playlist preference": "Без переваги плейлиста",
  "Disabled": "Вимкнено",
  "No playlists yet": "Плейлистів ще немає",
  "Selected countries have equal priority. Match evidence comes first, then preferred playlist, country and video quality. Saved for this viewer.":
      "Вибрані країни мають однаковий пріоритет. Спершу ознаки збігу, потім бажаний плейлист, країна та якість відео. Зберігається для цього глядача.",
  "Rank countries equally": "Однаковий пріоритет країн",
  "Hide leagues with no games": "Приховувати ліги без ігор",
  "Show only leagues with games on the selected day":
      "Показувати лише ліги з іграми у вибраний день",
  "Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.":
      "Іде за вибраним днем у Sports Trak. Ліги залишаються видимими, поки розклади завантажуються або недоступні. Ваші збережені ліги та їхній порядок зберігаються в «Змінити ліги». Зберігається для цього глядача.",
  "Free about {mb} MB and try again.":
      "Звільніть приблизно {mb} МБ і спробуйте ще раз.",
  "Could not check free storage. Restart VesperTV and try again.":
      "Не вдалося перевірити вільне місце. Перезапустіть VesperTV і спробуйте ще раз.",
  "Could not check the update size. Check for updates and try again.":
      "Не вдалося перевірити розмір оновлення. Перевірте оновлення й спробуйте ще раз.",
  "Download failed. Please try again.":
      "Помилка завантаження. Спробуйте ще раз.",
  "Metadata provided by TMDB.": "Метадані надано TMDB.",
  "No matching title found in your playlists.":
      "У ваших плейлистах не знайдено відповідної назви.",
  "Skip intro": "Пропустити заставку",
  "Skip recap": "Пропустити переказ",
  "Skip credits": "Пропустити титри",
  "Skip intro and credits button": "Кнопка пропуску заставки та титрів",
  "Skip intros and credits on TV show episodes":
      "Пропускати заставки й титри в епізодах серіалів",
  "On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show's IMDb id, season and episode number, nothing else.":
      "В епізодах серіалів кнопка пропускає заставку, переказ попередніх подій і титри (або вмикає наступний епізод). Натисніть OK, поки вона показується. Час береться з IntroDB (introdb.app), безкоштовної спільнотної бази: їй передаються лише ID серіалу в IMDb, номер сезону та епізоду.",
  "Betting odds": "Коефіцієнти ставок",
  "Show betting odds": "Показувати коефіцієнти ставок",
  "The line and over/under on game cards, more in the game stats":
      "Фора й тотал на картках ігор, більше в статистиці гри",
  "Show the line and over/under on games": "Показувати фору й тотал в іграх",
  "Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.":
      "Коефіцієнти надходять разом із рахунками (одна букмекерська контора, переважно північноамериканські ліги) і показуються до та під час гри. Лише відображення: {app} ніколи не приймає ставок і не веде до букмекерів. Зберігається для цього глядача.",
  "Moneyline": "Перемога",
  "Spread": "Фора",
  "Over": "Більше",
  "Under": "Менше",
  "Draw": "Нічия",
  "Favourite": "Фаворит",
  "Total": "Тотал",
  "Betting odds · {book}": "Коефіцієнти · {book}",
  "Playlist editor": "Редактор плейлиста",
  "Rename, hide copies, fallbacks and stream test, from your phone or PC":
      "Перейменування, приховування копій, резерви та перевірка потоків з телефона чи ПК",
  "Rename, change logos, hide copies and dead streams, set fallback channels and clean up the guide, from your phone or PC. Your provider's playlist is never changed: edits are kept on this device and run again on every content update.":
      "Перейменовуйте, змінюйте логотипи, приховуйте копії та мертві потоки, задавайте резервні канали й упорядковуйте телегід з телефона чи ПК. Плейлист провайдера ніколи не змінюється: правки зберігаються на цьому пристрої й застосовуються знову під час кожного оновлення вмісту.",
  "Could not open the editor: {e}": "Не вдалося відкрити редактор: {e}",
  "Phone: scan the code.": "Телефон: скануйте код.",
  "PC: open this address in a browser": "ПК: відкрийте цю адресу в браузері",
  "and enter the code": "і введіть код",
  "Same Wi-Fi or network as this device. The editor closes when you leave this screen.":
      "Та сама мережа Wi-Fi чи мережа, що й цей пристрій. Редактор закривається, коли ви залишаєте цей екран.",
  "Open in browser": "Відкрити в браузері",
  "Saved from your phone or PC: {name}": "Збережено з телефона чи ПК: {name}",
  "Stream test {done}/{total}: {name}":
      "Перевірка потоків {done}/{total}: {name}",
  "Stream test: {done}/{total} tested.":
      "Перевірка потоків: перевірено {done}/{total}.",
  "Switch to another copy when a channel fails":
      "Перемикатися на іншу копію, коли канал не працює",
  "If a channel doesn't start or keeps dropping, play its next copy (FHD, then HD…) or your fallback channels, without an error screen.":
      "Якщо канал не запускається або постійно обривається, відтворювати його наступну копію (FHD, потім HD…) або ваші резервні канали без екрана помилки.",
  "Hide lower-quality copies": "Приховувати копії нижчої якості",
  "Only the best copy of each channel is listed; the others stay as automatic fallbacks.":
      "У списку лише найкраща копія кожного каналу; інші залишаються автоматичними резервами.",
  "Hide separator rows": "Приховувати рядки-роздільники",
  "Rows like ##### SPORTS #####": "Рядки на кшталт ##### SPORTS #####",
  "{n} channels hidden by the editor": "Каналів приховано редактором: {n}",
  "Rename channel": "Перейменувати канал",
  "Channel name": "Назва каналу",
  "Rename…": "Перейменувати…",
  "Use the provider's name": "Використовувати назву провайдера",
  "Previous month": "Попередній місяць",
  "Next month": "Наступний місяць",
  "Pause": "Пауза",
  "No guide information": "Немає даних телегіда",
  "Playing {name}": "Відтворюється {name}",
  "Up": "Вгору",
  "Down": "Вниз",
  "Recently added": "Нещодавно додане",
  "Recently added channels": "Нещодавно додані канали",
  "Adds a TV tab group with the channels your playlists added in the last 14 days.":
      "Додає на вкладку «ТБ» групу з каналами, які ваші плейлисти додали за останні 14 днів.",
  "No channels added in the last 14 days.":
      "За останні 14 днів канали не додавалися.",
  "Live buffer": "Буфер ефіру",
  "Buffer": "Буфер",
  "Gradual": "Поступовий",
  "Hide short dropouts on live channels":
      "Приховувати короткі обриви на каналах в ефірі",
  "Small (1.5 seconds)": "Малий (1,5 секунди)",
  "Gradual (starts fast, builds up)":
      "Поступовий (швидкий старт, потім зростає)",
  "building at 96 % speed": "наповнюється на 96 % швидкості",
  "4 seconds": "4 секунди",
  "8 seconds": "8 секунд",
  "12 seconds": "12 секунд",
  "{size}. Live channels store this much before playing, so short dropouts from the server don't show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.":
      "{size}. Канали в ефірі накопичують стільки перед відтворенням, щоб короткі обриви сервера не були помітні. Більший буфер приховує довші обриви, але канали запускаються пізніше й відстають від ефіру на стільки ж. Діє з наступного каналу.",
  "Seasons": "Сезони",
  "Playlist editor (Test flight)": "Редактор плейлиста (тестовий)",
  "Add screen": "Додати екран",
  "Enlarge screen": "Збільшити екран",
  "Equal screens": "Однакові екрани",
  "Exit full screen": "Вийти з повноекранного режиму",
  "Remove screen": "Прибрати екран",
  "= audio follows the selected screen · OK for options · hold OK to enlarge":
      "= звук іде за вибраним екраном · OK — параметри · утримувати OK — збільшити",
  "Search and add": "Знайти й додати",
  "Hide league names": "Приховати назви ліг",
  "Show league names": "Показати назви ліг",
  "Check up to 4 live games, then choose Open Multiview":
      "Позначте до 4 ігор наживо, а потім виберіть «Відкрити мультиперегляд»",
  "Only live games can be added": "Можна додати лише ігри наживо",
  "Multiview shows up to 4 screens": "Мультиперегляд показує до 4 екранів",
  "Check at least one live game": "Позначте принаймні одну гру наживо",
  "Open Multiview ({n})": "Відкрити мультиперегляд ({n})",
  "Play in Multiview": "Грати в мультиперегляді",
  "Check other live games to watch together":
      "Позначте інші ігри наживо, щоб дивитися разом",
  "{n} sources": "Джерел: {n}",
  "Not listed yet": "Ще немає в списку",
  "The newest episode may not be in the catalog yet. Press Play to ask your sources.":
      "Найновішого епізоду може ще не бути в каталозі. Натисніть «Відтворити», щоб запитати ваші джерела.",
  "The channel stopped. Still trying to reconnect...":
      "Канал зупинився. Спроби перепідключитися тривають...",
  "Software video": "Програмне відео",
  "Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.":
      "Увімкніть, якщо канали чи фільми залишаються чорними, хоча звук чи потік грає. Малює відео без участі відеокарти. Більше навантажує процесор на 4K. Діє з наступного відео.",
  "For PCs where video stays black": "Для ПК, де відео залишається чорним",
  "Sync": "Синхронізація",
  "Keep your setup and watch progress together across devices":
      "Тримайте налаштування та прогрес перегляду однаковими на всіх пристроях",
  "Keep your setup and watch progress together across devices. No account needed.":
      "Тримайте налаштування та прогрес перегляду однаковими на всіх пристроях. Обліковий запис не потрібен.",
  "Restart now": "Перезапустити зараз",
  "Your playlists and sources from your other devices are ready. Restart VesperTV to load them.":
      "Ваші плейлисти та джерела з інших пристроїв готові. Перезапустіть VesperTV, щоб завантажити їх.",
  "Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.":
      "Деякі зміни з'являються після перезапуску VesperTV. Фото профілів залишаються на кожному пристрої. Плейлисти, імпортовані з файлу (USB-накопичувач, SD-карта чи папка), не синхронізуються: імпортуйте файл на кожному пристрої. Плейлисти, додані за посиланням чи через вхід Xtream, синхронізуються звичайно.",
  "The sync code was reset on another device. Link this device again.":
      "Код синхронізації скинуто на іншому пристрої. Пов'яжіть цей пристрій знову.",
  "Not synced yet": "Ще не синхронізовано",
  "Last sync: {time}": "Остання синхронізація: {time}",
  "Sync now": "Синхронізувати зараз",
  "Link a device": "Пов'язати пристрій",
  "Show recovery code": "Показати код відновлення",
  "Reset sync code": "Скинути код синхронізації",
  "Stop syncing on this device": "Припинити синхронізацію на цьому пристрої",
  "Your data stays on this device. Other devices keep syncing.":
      "Ваші дані залишаються на цьому пристрої. Інші пристрої продовжують синхронізацію.",
  "Set up sync": "Налаштувати синхронізацію",
  "I have a code": "У мене є код",
  "Recovery code": "Код відновлення",
  "Save this code. It's the only way back in if you lose all your devices. We can't recover it.":
      "Збережіть цей код. Це єдиний спосіб повернутися, якщо ви втратите всі пристрої. Ми не можемо його відновити.",
  "On the other device, open Settings > Backup & devices > Sync > I have a code.":
      "На іншому пристрої відкрийте Налаштування > Резервні копії та пристрої > Синхронізація > У мене є код.",
  "Expires in {time}": "Спливає через {time}",
  "I saved my recovery code": "Я зберіг код відновлення",
  "Enter your 26-character recovery code":
      "Введіть 26-символьний код відновлення",
  "Enter the 16-digit link code shown on the other device":
      "Введіть 16-значний код зв'язку, показаний на іншому пристрої",
  "Use a link code": "Використати код зв'язку",
  "Use a recovery code": "Використати код відновлення",
  "Link code": "Код зв'язку",
  "Join sync": "Приєднатися до синхронізації",
  "This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.":
      "У цій синхронізації вже {max} пристроїв. Припиніть синхронізацію на одному з них і спробуйте ще раз. Пристрій, не використовуваний 30 днів, звільняє місце сам.",
  "Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.":
      "Скидання коду синхронізації видаляє всі ваші зашифровані дані із сервера. Усі інші пристрої припиняють синхронізацію, і їх треба пов'язати знову новим кодом. Збережіть новий код відновлення.",
  "This code works for one device, once. Create a new code to link another device.":
      "Цей код працює для одного пристрою, один раз. Створіть новий код, щоб пов'язати інший пристрій.",
  "Press Menu again to go to the Apple TV Home screen.":
      "Натисніть Menu ще раз, щоб перейти на головний екран Apple TV.",
  "Sync a phone? Scan the QR code":
      "Синхронізувати телефон? Відскануйте QR-код",
  "This device already syncs. To link it with the scanned code, stop syncing here first.":
      "Цей пристрій уже синхронізується. Щоб під'єднати його за відсканованим кодом, спершу зупиніть тут синхронізацію.",
  "Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.":
      "Приєднатися до синхронізації пристрою, що показав цей код? Відтоді обидва матимуть однакові плейлисти, обране та налаштування.",
  "Guide transparency": "Прозорість телегіда",
  "{percent}%": "{percent}%",
  "0% is solid; 100% is clear.": "0% — суцільний; 100% — прозорий.",
  "Football 🏈": "Американський футбол 🏈",
  "Football ⚽": "Футбол ⚽",
  "Hockey 🏒": "Хокей 🏒",
  "Basketball 🏀": "Баскетбол 🏀",
  "Baseball ⚾": "Бейсбол ⚾",
  "Golf ⛳": "Гольф ⛳",
  "Fighting 🥊": "Єдиноборства 🥊",
  "Motorsport 🏎️": "Автоспорт 🏎️",
  "Tennis 🎾": "Теніс 🎾",
  "Rugby 🏉": "Регбі 🏉",
  "Cricket 🏏": "Крикет 🏏",
  "Darts 🎯": "Дартс 🎯",
  "Volleyball 🏐": "Волейбол 🏐",
  "Australian football 🏉": "Австралійський футбол 🏉",
  "Hide Live TV": "Приховати «Ефір»",
  "Removes the Live TV tab.": "Прибирає вкладку «Ефір».",
  "Hide Sports Trak": "Приховати Sports Trak",
  "Removes Sports Trak from navigation and turns off Sports Mode.":
      "Прибирає Sports Trak з навігації та вимикає спортивний режим.",
  "Choose which tabs to show.": "Виберіть, які вкладки показувати.",
  "Alerts over other apps (beta)": "Сповіщення поверх інших застосунків (бета)",
  "Checking overlay access…": "Перевірка доступу до накладання…",
  "Overlay access granted": "Доступ до накладання надано",
  "Open settings to allow overlays":
      "Відкрийте налаштування, щоб дозволити накладання",
  "Overlay access not available": "Доступ до накладання недоступний",
  "Open overlay settings": "Відкрити налаштування накладання",
  "Allow VesperTV to display over other apps, then return here.":
      "Дозвольте VesperTV показуватися поверх інших застосунків, а потім поверніться сюди.",
  "Test popup over other apps": "Тестове сповіщення поверх інших застосунків",
  "Overlay test running. Switch to another app.":
      "Тест накладання триває. Перейдіть в інший застосунок.",
  "Waits 10 seconds, shows a test card for 6 seconds, then stops.":
      "Чекає 10 секунд, показує тестову картку на 6 секунд, а потім зупиняється.",
  "Test popup in 10 seconds. Switch to another app.":
      "Тестове сповіщення через 10 секунд. Перейдіть в інший застосунок.",
  "The overlay test could not start. Check overlay access and try again.":
      "Не вдалося запустити тест накладання. Перевірте доступ до накладання й спробуйте ще раз.",
  "Test finished. Check whether the popup appeared in the other app.":
      "Тест завершено. Перевірте, чи з'явилося сповіщення в іншому застосунку.",
  "Overlay test cancelled.": "Тест накладання скасовано.",
  "The overlay test could not run on this device.":
      "Тест накладання не вдалося виконати на цьому пристрої.",
  "VesperTV overlay test": "Тест накладання VesperTV",
  "This test closes after 6 seconds.": "Цей тест закривається через 6 секунд.",
  "Overlay tests": "Тести накладання",
  "No delay": "Без затримки",
  "{value} · sound later": "{value} · звук пізніше",
  "{value} · sound earlier": "{value} · звук раніше",
  "Audio sync": "Синхронізація звуку",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. OK when it matches.":
      "Звук випереджає зображення? Натисніть «Праворуч». Звук запізнюється? Натисніть «Ліворуч». OK, коли збігається.",
  "Reset": "Скинути",
  "Audio delay": "Затримка звуку",
  "For sound that is ahead of or behind the picture. Also in the player: Audio sync.":
      "Для звуку, що випереджає зображення або відстає від нього. Також у плеєрі: «Синхронізація звуку».",
  "Phone notifications": "Сповіщення на телефоні",
  "Game reminders": "Нагадування про ігри",
  "Goal alerts": "Сповіщення про голи",
  "Following games": "Відстеження ігор",
  "Following goals: {game}": "Відстеження голів: {game}",
  "Starting now": "Починається",
  "Stop": "Стоп",
  "Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.":
      "Сповіщати цей телефон про нагадування ігор і підписані голи навіть із закритим застосунком. Зберігається для цього глядача.",
  "Game reminders and goal alerts while the app is closed":
      "Нагадування про ігри та сповіщення про голи, коли застосунок закрито",
  "{home} vs {away}": "{home} – {away}",
  "Channels list": "Список каналів",
  "Stream info": "Дані потоку",
  "TV add-on": "ТВ-додаток",
  "TV add-on lists a source of live channels under Media Hub > Live TV (on by itself for TV-type add-ons).":
      "«ТВ-додаток» показує джерело каналів в ефірі в Media Hub > Ефір (увімкнено саме для додатків типу TV).",
  "No live channels. In Media Hub sources, turn on TV add-on for a source of live channels.":
      "Немає каналів в ефірі. У джерелах Media Hub увімкніть «ТВ-додаток» для джерела каналів в ефірі.",
  "◀ Catch-up": "◀ Архів",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. Hold to go faster. OK when it matches.":
      "Звук випереджає зображення? Натисніть «Праворуч». Звук запізнюється? Натисніть «Ліворуч». Утримуйте, щоб швидше. OK, коли збігається.",
  // Subtitle sync (player, per title).
  "Subtitle sync": "Синхронізація субтитрів",
  "{value} · subtitles later": "{value} · субтитри пізніше",
  "{value} · subtitles earlier": "{value} · субтитри раніше",
  "Subtitles too early? Press Right. Too late? Press Left. Hold to go faster. OK when they match.":
      "Субтитри випереджають? Натисніть «Праворуч». Запізнюються? Натисніть «Ліворуч». Утримуйте, щоб швидше. OK, коли збігаються.",
  "Saved for this channel.": "Збережено для цього каналу.",
  "Saved for this title.": "Збережено для цієї назви.",
  "Saved for every episode of this show.":
      "Збережено для всіх серій цього серіалу.",
  "This removes it for every profile on this device. To hide it for this profile only, turn off Enabled instead.":
      "Це видаляє його для всіх профілів на цьому пристрої. Щоб приховати лише для цього профілю, натомість вимкніть «Увімкнено».",
  "Enabled and Show under Other are your own for each profile; sources are shared on this device.":
      "«Увімкнено» та «Показувати в Інше» у кожного профілю свої; джерела спільні на цьому пристрої.",
  "Downloading playlist... {mb} MB": "Завантаження плейлиста... {mb} МБ",
  "The server stopped sending the playlist after {mb} MB. Try again later.":
      "Сервер припинив надсилати плейлист після {mb} МБ. Спробуйте пізніше.",
  "The server did not answer within {s} seconds.":
      "Сервер не відповів протягом {s} секунд.",
  "The server closed the connection without answering.":
      "Сервер закрив з'єднання, не відповівши.",
  "This is a VesperTV backup.": "Це резервна копія VesperTV.",
  "Only add its Media Hub sources": "Додати лише її джерела Media Hub",
  "Add M3U playlists, Media Hub sources or a backup from USB or external storage":
      "Додайте M3U-плейлисти, джерела Media Hub або резервну копію з USB чи зовнішнього сховища",
  "This device has no file picker. Copy the backup onto a USB drive and open it in Import from storage.":
      "На цьому пристрої немає вибору файлів. Скопіюйте резервну копію на USB-накопичувач і відкрийте її в «Імпорт зі сховища».",
  "Preparing {name} for faster starts. This happens once... {p}%":
      "Підготовка {name} для швидшого запуску. Це відбувається один раз... {p}%",
  "Goal disallowed after review": "Гол скасовано після перегляду",
  "Score overturned after review": "Рахунок змінено після перегляду",
  "I did not hear anything.": "Я нічого не почув.",
  "Listening stopped because another screen opened. Press Talk to try again, or type instead.":
      "Прослуховування зупинено, бо відкрився інший екран. Натисніть «Говорити», щоб спробувати ще раз, або введіть текст.",
  "I did not understand \"{text}\". Try \"play TSN 1\", \"what's on\" or \"open the movies\". Add your own AI in Settings > Vesper AI for anything else.":
      "Я не зрозумів «{text}». Спробуйте \"play TSN 1\", \"what's on\" або \"open the movies\". Для всього іншого додайте власний ШІ в Налаштування > Vesper AI.",
  "Opened {title}": "Відкрито {title}",
  "Playing {title}": "Відтворюється {title}",
  "Playing {game} on {title}": "Відтворюється {game} на {title}",
  "Playing": "Відтворюється",
  "Stopped": "Зупинено",
  "Nothing is playing.": "Нічого не грає.",
  "now: {title}": "зараз: {title}",
  "next: {title} at {time}": "далі: {title} о {time}",
  "No guide for {title}.": "Немає телегіда для {title}.",
  "That is not in the guide.": "Цього немає в телегіді.",
  "No favourites yet.": "Улюбленого ще немає.",
  "Added {title} to Favourites": "{title} додано до улюбленого",
  "Removed {title} from Favourites": "{title} видалено з улюбленого",
  "Nothing watched yet.": "Ще нічого не переглянуто.",
  "No games today.": "Сьогодні немає ігор.",
  "today": "сьогодні",
  "tomorrow": "завтра",
  "yesterday": "учора",
  "I could not find \"{title}\" in your playlists.":
      "Не вдалося знайти «{title}» у ваших плейлистах.",
  "I could not find \"{title}\" in Media Hub.":
      "Не вдалося знайти «{title}» у Media Hub.",
  "No channel shows a {title} game today.":
      "Сьогодні жоден канал не показує гру {title}.",
  "I could not find the channel \"{title}\".":
      "Не вдалося знайти канал «{title}».",
  "That section is hidden.": "Цей розділ приховано.",
  "This channel cannot be rewound.": "Цей канал не можна перемотати назад.",
  "Not available on Windows yet.": "Ще недоступно у Windows.",
  "No next episode.": "Немає наступного епізоду.",
  "No previous episode.": "Немає попереднього епізоду.",
  "No subtitles in this file.": "У цьому файлі немає субтитрів.",
  "This stream has no audio tracks to choose from.":
      "У цьому потоці немає звукових доріжок для вибору.",
  "That language is not in this stream.": "Цієї мови немає в цьому потоці.",
  "This channel has no closed captions.": "На цьому каналі немає субтитрів CC.",
  "No subtitles in that language.": "Немає субтитрів цією мовою.",
  "That did not work.": "Не вийшло.",
  "Talk from my phone": "Говорити з телефона",
  "Scan with your phone. Works on any network, and the page has its own microphone button.":
      "Скануйте телефоном. Працює в будь-якій мережі, а сторінка має власну кнопку мікрофона.",
  "Scan with your phone on the same Wi-Fi as this TV, then type or tap the microphone on your phone's keyboard.":
      "Скануйте телефоном у тій самій мережі Wi-Fi, що й цей телевізор, а потім друкуйте або торкніться мікрофона на клавіатурі телефона.",
  "This TV is not on a Wi-Fi or wired network.":
      "Цей телевізор не підключено до Wi-Fi чи дротової мережі.",
  "Same Wi-Fi instead": "Натомість та сама мережа Wi-Fi",
  "Phone not on this Wi-Fi?": "Телефон не в цій мережі Wi-Fi?",
  "AI app": "ШІ-застосунок",
  "VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.":
      "VesperTV може не мати доступу до мікрофона. Дозвольте його в Налаштування Android > Застосунки > VesperTV або друкуйте.",
  "Voice needs the internet.": "Для голосу потрібен інтернет.",
  "The microphone is busy. Try again.": "Мікрофон зайнятий. Спробуйте ще раз.",
  "Voice is not available on this device. Type, or talk from your phone.":
      "Голос недоступний на цьому пристрої. Друкуйте або говоріть з телефона.",
  "Press Talk and say what you want to watch.":
      "Натисніть «Говорити» й скажіть, що хочете подивитися.",
  "Type what you want, or talk from your phone.":
      "Надрукуйте, що хочете, або говоріть з телефона.",
  "Listening...": "Слухаю...",
  "Thinking...": "Думаю...",
  "Built-in commands": "Вбудовані команди",
  "Or type here": "Або друкуйте тут",
  "Talk": "Говорити",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\".":
      "Спробуйте: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\".",
  "Learned: {key}": "Вивчено: {key}",
  "Vesper uses its built-in commands only.":
      "Vesper використовує лише вбудовані команди.",
  "Saved. Add the model name (and the key for OpenAI).":
      "Збережено. Додайте назву моделі (і ключ для OpenAI).",
  "Saved. Add your key to use it.":
      "Збережено. Додайте ключ, щоб користуватися.",
  "Saved — it answered: {text}": "Збережено — відповідь: {text}",
  "Your AI key": "Ваш ключ ШІ",
  "Tell VesperTV what you want: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"put on the Habs game\". Everyday commands work without any AI. Add your own AI below for anything else (\"make me a movie night list\", \"hide every Turkish group\"), or link the AI app you already use.":
      "Скажіть VesperTV, що хочете: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"put on the Habs game\". Повсякденні команди працюють без ШІ. Для всього іншого (\"make me a movie night list\", \"hide every Turkish group\") додайте нижче власний ШІ або пов'яжіть ШІ-застосунок, яким уже користуєтеся.",
  "Talk to Vesper now": "Поговорити з Vesper зараз",
  "Opens the Vesper panel": "Відкриває панель Vesper",
  "Voice": "Голос",
  "Remote voice button opens Vesper": "Голосова кнопка пульта відкриває Vesper",
  "The microphone / search button of your remote, while VesperTV is open. Off: it opens the device's own assistant.":
      "Кнопка мікрофона / пошуку на пульті, поки VesperTV відкрито. Вимк.: вона відкриває власного помічника пристрою.",
  "Press your remote's button now...": "Натисніть кнопку пульта зараз...",
  "Teach it your remote's button": "Навчити кнопку пульта",
  "For a remote whose button is not found by itself":
      "Для пульта, кнопка якого не знаходиться сама",
  "Forget the learned button": "Забути вивчену кнопку",
  "If nothing happens, your TV keeps that button for its own assistant (Fire TV always does). Use Talk to Vesper, the mic in Search, or your phone.":
      "Якщо нічого не відбувається, телевізор залишає цю кнопку для власного помічника (Fire TV — завжди). Використовуйте «Поговорити з Vesper», мікрофон у пошуку або телефон.",
  "Read replies aloud": "Читати відповіді вголос",
  "A QR code for your phone: type or speak there":
      "QR-код для телефона: друкуйте або говоріть там",
  "Make Vesper the TV's assistant (advanced)":
      "Зробити Vesper помічником телевізора (для досвідчених)",
  "On some Android TV boxes the remote's assistant button can open Vesper even outside VesperTV. From a computer with ADB connected to the box, run:":
      "На деяких Android TV пристроях кнопка помічника на пульті може відкривати Vesper навіть поза VesperTV. З комп'ютера з ADB, підключеним до пристрою, виконайте:",
  "To undo it, pick your assistant again in the TV's settings (Apps > Default apps > Assistant), or run: adb shell settings delete secure assistant. Google TV and Fire TV may ignore it.":
      "Щоб скасувати, знову виберіть свого помічника в налаштуваннях телевізора (Застосунки > Застосунки за замовчуванням > Помічник) або виконайте: adb shell settings delete secure assistant. Google TV і Fire TV можуть це ігнорувати.",
  "Your AI": "Ваш ШІ",
  "Bring your own AI key: VesperTV sends what you say and what it finds in your playlists straight to that AI, never through us. You pay the AI service for what you use.":
      "Власний ключ ШІ: VesperTV надсилає те, що ви кажете, і те, що знаходить у ваших плейлистах, напряму цьому ШІ, ніколи через нас. Ви платите сервісу ШІ за використане.",
  "OpenAI-compatible": "Сумісний з OpenAI",
  "Key from console.anthropic.com. Models: {list}.":
      "Ключ з console.anthropic.com. Моделі: {list}.",
  "Key from aistudio.google.com.": "Ключ з aistudio.google.com.",
  "OpenAI, or any service with the same API (OpenRouter, Groq, Mistral, a local Ollama or LM Studio): its address, model name and key.":
      "OpenAI або будь-який сервіс із тим самим API (OpenRouter, Groq, Mistral, локальний Ollama чи LM Studio): його адреса, назва моделі та ключ.",
  "Model": "Модель",
  "Default: {model}": "За замовчуванням: {model}",
  "API key": "Ключ API",
  "Address": "Адреса",
  "Save and test": "Зберегти й перевірити",
  "Key from phone": "Ключ з телефона",
  "AI apps": "ШІ-застосунки",
  "Use VesperTV from the AI app you already have (Claude, ChatGPT or any app with MCP connectors), on your phone or computer, by voice or text, with your own subscription. Plays and changes are confirmed on the TV.":
      "Користуйтеся VesperTV з ШІ-застосунку, який у вас уже є (Claude, ChatGPT чи будь-який застосунок з конекторами MCP), на телефоні чи комп'ютері, голосом або текстом, із власною підпискою. Відтворення та зміни підтверджуються на телевізорі.",
  "Let AI apps control VesperTV": "Дозволити ШІ-застосункам керувати VesperTV",
  "Requests pass through the VesperTV relay to this TV while the app is open. The relay keeps nothing.":
      "Запити проходять через ретранслятор VesperTV до цього телевізора, поки застосунок відкрито. Ретранслятор нічого не зберігає.",
  "Scan with your phone to copy this connector address, then add it in your AI app:":
      "Скануйте телефоном, щоб скопіювати адресу цього конектора, а потім додайте її у своєму ШІ-застосунку:",
  "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (developer mode, no authentication).":
      "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (режим розробника, без автентифікації).",
  "Connecting to the relay...": "Підключення до ретранслятора...",
  "Connected to the relay": "Підключено до ретранслятора",
  "Keep this address private: anyone with it can control VesperTV while it is open.":
      "Тримайте цю адресу в таємниці: будь-хто з нею може керувати VesperTV, поки він відкритий.",
  "Ask on the TV first": "Спершу питати на телевізорі",
  "Playing, hiding, changing settings or clearing history from an AI app waits for OK on the TV.":
      "Відтворення, приховування, зміна налаштувань чи очищення історії з ШІ-застосунку чекає OK на телевізорі.",
  "Reset the address": "Скинути адресу",
  "The old address stops working; add the new one":
      "Стара адреса перестає працювати; додайте нову",
  "Recent requests": "Нещодавні запити",
  "Talk to VesperTV with your remote's microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.":
      "Говоріть з VesperTV мікрофоном пульта, телефоном або друкуйте. Додайте власний ШІ для більшого чи пов'яжіть ШІ-застосунок, яким уже користуєтеся.",
  "Voice, your own AI, AI apps": "Голос, власний ШІ, ШІ-застосунки",
  "An AI app wants to play {title}.": "ШІ-застосунок хоче відтворити {title}.",
  "An AI app wants to open {title}.": "ШІ-застосунок хоче відкрити {title}.",
  "An AI app wants to hide {count} groups ({words}).":
      "ШІ-застосунок хоче приховати групи ({count}): {words}.",
  "An AI app wants to delete your group {group}.":
      "ШІ-застосунок хоче видалити вашу групу {group}.",
  "An AI app wants to show {count} groups ({words}).":
      "ШІ-застосунок хоче показати групи ({count}): {words}.",
  "An AI app wants {game} to play on {channel} in {tab}.":
      "ШІ-застосунок хоче, щоб {game} грала на {channel} у {tab}.",
  "An AI app wants to set the channels of {count} games in {tab}.":
      "ШІ-застосунок хоче задати канали для ігор ({count}) у {tab}.",
  "An AI app wants to switch to the profile {name}.":
      "ШІ-застосунок хоче перейти на профіль {name}.",
  "An AI app wants to create the kids profile {name}.":
      "ШІ-застосунок хоче створити дитячий профіль {name}.",
  "An AI app wants to create the profile {name}.":
      "ШІ-застосунок хоче створити профіль {name}.",
  "An AI app wants to rename the profile {name} to {new}.":
      "ШІ-застосунок хоче перейменувати профіль {name} на {new}.",
  "Delete the profile {name}? Its favourites and history are deleted too.":
      "Видалити профіль {name}? Його улюблене та історія теж видаляться.",
  "An AI app wants to let {name} see {count} groups ({words}).":
      "ШІ-застосунок хоче дозволити {name} бачити групи ({count}): {words}.",
  "An AI app wants to block {count} groups ({words}) for {name}.":
      "ШІ-застосунок хоче заблокувати групи ({count}): {words} для {name}.",
  "An AI app wants to change the parental PIN.":
      "ШІ-застосунок хоче змінити батьківський PIN.",
  "An AI app wants to edit your playlist: {what}.":
      "ШІ-застосунок хоче змінити ваш плейлист: {what}.",
  "An AI app wants to undo its playlist change: {what}.":
      "ШІ-застосунок хоче скасувати свою зміну плейлиста: {what}.",
  "{n} channels hidden": "Каналів приховано: {n}",
  "{n} channels shown again": "Каналів знову показано: {n}",
  "{n} channels renamed": "Каналів перейменовано: {n}",
  "fallback channels changed": "резервні канали змінено",
  "rules changed": "правила змінено",
  "settings changed": "налаштування змінено",
  "Nothing found.": "Нічого не знайдено.",
  "No channel in your playlists carries {game}.":
      "Жоден канал у ваших плейлистах не транслює {game}.",
  "Main guide": "Основний телегід",
  "Extra guide {number}": "Додатковий телегід {number}",
  "Use EPG logo": "Використати логотип EPG",
  "Use provider logo": "Використати логотип провайдера",
  "All guide sources": "Усі джерела телегіда",
  "No EPG logo": "Немає логотипа EPG",
  "Logo selected. Save changes to apply it.":
      "Логотип вибрано. Збережіть зміни, щоб застосувати.",
  "Provider logo selected. Save changes to apply it.":
      "Вибрано логотип провайдера. Збережіть зміни, щоб застосувати.",
  "The viewer changed. Reopen the playlist editor.":
      "Глядач змінився. Відкрийте редактор плейлиста знову.",
  "Logo URLs must be HTTP(S) links of at most 1000 characters.":
      "URL логотипів мають бути посиланнями HTTP(S) довжиною до 1000 символів.",
  "Guide sources": "Джерела телегіда",
  "Guide and logo": "Телегід і логотип",
  "Using the channel's default guide match.":
      "Використовується стандартний збіг телегіда для каналу.",
  "The TV is loading the guide. Search again when it finishes.":
      "Телевізор завантажує телегід. Шукайте знову, коли завершиться.",
  "No matching guide channels. Try fewer words or Update EPG Now.":
      "Немає відповідних каналів телегіда. Спробуйте менше слів або «Оновити EPG зараз».",
  "Decoder": "Декодер",
  "Software": "Програмний",
  "Hardware ({api})": "Апаратний ({api})",
  "Stream details from a button in the player bar":
      "Дані потоку з кнопки на панелі плеєра",
  "Adds a Data pool button to the player bar (or press I) that opens a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.":
      "Додає на панель плеєра кнопку «Дані потоку» (або натисніть I), що відкриває картку з даними потоку: роздільність, частота кадрів, кодеки, бітрейт, варіанти якості, звукові доріжки, буфер, HDR і декодер.",
  "Arrows or a click swap · Esc to finish":
      "Стрілки або клацання — обмін · Esc — завершити",
  "Recent": "Нещодавні",
  "Start over": "Почати спочатку",
  "Stretched": "Розтягнути",
  "Crop": "Обрізати",
  "Fit height": "За висотою",
  "Fit width": "За шириною",
  "Slight zoom": "Легке збільшення",
  "Cinema zoom": "Кінозбільшення",
  "Fit": "Вписати",
  "Fill": "Заповнити",
  "Your watch list is empty.": "Ваш список перегляду порожній.",
  "Added {title} to your watch list": "{title} додано до списку перегляду",
  "{title} is already on your watch list":
      "{title} уже є у вашому списку перегляду",
  "Ask me anything about what's on: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".":
      "Питайте що завгодно про те, що йде: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Add your own AI in Settings > Vesper AI for anything else.":
      "Спробуйте: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Для всього іншого додайте власний ШІ в Налаштування > Vesper AI.",
  "Vesper shortcut": "Ярлик Vesper",
  "A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).":
      "Рядок ✨ Vesper 🎙️ у меню ТБ під «Пошуком» (мікрофон у заголовку на телефоні).",
  "Things to ask": "Що можна спитати",
  "Without any AI (remote, typing or phone):":
      "Без ШІ (пульт, друк або телефон):",
  "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"":
      "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"",
  "With your AI, or from Claude / ChatGPT:":
      "З вашим ШІ або з Claude / ChatGPT:",
  "\"make me a movie night list for Friday\" (it goes on your watch list on Home) · \"hide every Turkish group\" · \"what crime shows do I have?\" · \"is the Leafs game on, and on which channel?\" · \"play the newest episode of something like Severance\" · \"pause the TV\" · \"tell the TV dinner is ready\"":
      "\"make me a movie night list for Friday\" (з'явиться у списку перегляду на головній) · \"hide every Turkish group\" · \"what crime shows do I have?\" · \"is the Leafs game on, and on which channel?\" · \"play the newest episode of something like Severance\" · \"pause the TV\" · \"tell the TV dinner is ready\"",
  "Added to watch list": "Додано до списку перегляду",
  "Removed from watch list": "Видалено зі списку перегляду",
  "This title's Media Hub source is not available.":
      "Джерело Media Hub цієї назви недоступне.",
  "Nothing on your watch list yet. Open a movie or show and choose Watch list.":
      "У списку перегляду ще нічого немає. Відкрийте фільм чи серіал і виберіть «Список перегляду».",
  "Hold OK on a title to take it off the list.":
      "Утримуйте OK на назві, щоб прибрати її зі списку.",
  "Continue Watching · Media Hub": "Продовжити перегляд · Media Hub",
  "Mark as done": "Позначити як переглянуте",
  "Mark as not done": "Позначити як непереглянуте",
  "Hold OK on a title to mark it done or take it off the list.":
      "Утримуйте OK на назві, щоб позначити її як переглянуту або прибрати зі списку.",
  "Watch list": "Список перегляду",
  "Remove from watch list": "Видалити зі списку перегляду",
  "turn on": "увімкнути",
  "turn off": "вимкнути",
  "Hide scores": "Приховати рахунки",
  "Clear Media Hub history": "Очистити історію Media Hub",
  "An AI app wants to change settings: {what}.":
      "ШІ-застосунок хоче змінити налаштування: {what}.",
  "An AI app wants to: {what}.": "ШІ-застосунок хоче: {what}.",
  "An AI app wants to clear your watch list.":
      "ШІ-застосунок хоче очистити ваш список перегляду.",
  "Game card size": "Розмір карток ігор",
  "Smaller cards for sitting closer to the TV":
      "Менші картки, щоб сидіти ближче до телевізора",
  "Medium": "Середній",
  "The original size, for watching from across the room":
      "Початковий розмір, для перегляду з іншого кінця кімнати",
  "Smaller cards, more games on screen": "Менші картки, більше ігор на екрані",
  "The most games on screen, for sitting close to the TV":
      "Найбільше ігор на екрані, щоб сидіти близько до телевізора",
  "Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.":
      "Змінює картки ігор у рядках {tab}, «Усі» та «Зараз в ефірі». «Великий» — початковий розмір. Зберігається для цього глядача.",
  "This TV is on a VPN, so this code goes through the internet.":
      "Цей телевізор використовує VPN, тож цей код іде через інтернет.",
  "Page does not open? A VPN on this TV can block it: use \"Phone not on this Wi-Fi?\" below.":
      "Сторінка не відкривається? VPN на цьому телевізорі може її блокувати: використайте «Телефон не в цій мережі Wi-Fi?» нижче.",
  "Games layout": "Макет ігор",
  "Game cards, or a TV guide-style list":
      "Картки ігор або список у стилі телегіда",
  "Cards": "Картки",
  "Game cards in rows": "Картки ігор у рядках",
  "A TV guide-style list, one game per row":
      "Список у стилі телегіда, одна гра в рядку",
  "Guide lists the day's games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.":
      "«Телегід» показує ігри дня під матчем, по одній у рядку, з лігою, рахунком чи часом початку та каналом. Рух по лігах ліворуч показує їхні ігри. OK — дивитися, ще OK — на весь екран, утримання OK відкриває меню гри. «Картки» залишаються за замовчуванням. Зберігається для цього глядача.",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: game menu":
      "OK: дивитися  ·  Ще OK: на весь екран  ·  Утримувати OK: меню гри",
  "Sort favourites": "Сортувати улюблене",
  "Revert to original order": "Повернути початковий порядок",
  "the app's own storage": "власне сховище застосунку",
  "Export a backup": "Експортувати резервну копію",
  "Save a backup file anywhere on this Mac":
      "Зберегти файл резервної копії будь-де на цьому Mac",
  "Backup exported.": "Резервну копію експортовано.",
  "TV home screen": "Головний екран ТБ",
  "Show on the TV home screen": "Показувати на головному екрані ТБ",
  "Continue watching and your Watch list in the launcher's Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy.":
      "«Продовжити перегляд» і ваш список перегляду в рядку Watch Next лаунчера, а також рядок ваших улюблених каналів. Для лаунчерів Android TV, як-от Projectivy.",
  "Continue watching and favourites on the TV launcher":
      "«Продовжити перегляд» і улюблене в лаунчері ТБ",
  "Picture-in-picture": "Картинка в картинці",
  "Picture-in-picture isn't available for this stream. It works with live channels from Xtream playlists and MP4 files.":
      "«Картинка в картинці» недоступна для цього потоку. Вона працює з каналами в ефірі з плейлистів Xtream і файлами MP4.",
  "Picture-in-picture couldn't open this stream.":
      "«Картинка в картинці» не змогла відкрити цей потік.",
  "Opening picture-in-picture…": "Відкриття «картинки в картинці»…",
  "Playing in picture-in-picture":
      "Відтворюється в режимі «картинка в картинці»",
  "Watch here": "Дивитися тут",
  "VesperTV may not use the microphone. Allow Microphone and Speech Recognition in Settings > VesperTV, or type instead.":
      "VesperTV може не мати доступу до мікрофона. Дозвольте «Мікрофон» і «Розпізнавання мовлення» в Налаштування > VesperTV або друкуйте.",
  "Like watching": "Як під час перегляду",
  "No limit": "Без обмежень",
  "{n} Mbit/s": "{n} Мбіт/с",
  "Tonight at {time}": "Сьогодні ввечері о {time}",
  "Today at {time}": "Сьогодні о {time}",
  "Tomorrow at {time}": "Завтра о {time}",
  "Download set for {when}. It shows in Recordings.":
      "Завантаження заплановано на {when}. Воно показується в «Записах».",
  "Downloading. It shows in Recordings.":
      "Завантаження. Воно показується в «Записах».",
  "About {size}": "Близько {size}",
  "about {time} at your speed limit ({speed})":
      "близько {time} з вашим обмеженням швидкості ({speed})",
  "Network folder": "Мережева папка",
  "{free} free": "Вільно {free}",
  "Download \"{title}\"": "Завантажити «{title}»",
  "Download {n} episodes": "Завантажити епізоди ({n})",
  "A download uses one connection to your provider. On an account with only one, it waits while you watch. It can slow your stream on Wi-Fi, and some providers don't allow downloads.":
      "Завантаження використовує одне підключення до провайдера. В обліковому записі лише з одним воно чекає, поки ви дивитеся. Воно може сповільнювати потік через Wi-Fi, а деякі провайдери не дозволяють завантажень.",
  "It can slow what you watch on Wi-Fi while it runs.":
      "Поки триває, воно може сповільнювати перегляд через Wi-Fi.",
  "Best: download overnight.": "Найкраще: завантажувати вночі.",
  "Saves to {where}": "Зберігається в {where}",
  "◀ ▶ change the time": "◀ ▶ змінити час",
  "Tap the arrows to change the time": "Торкніться стрілок, щоб змінити час",
  "Download now": "Завантажити зараз",
  "Waits while you watch, if your account has one connection":
      "Чекає, поки ви дивитеся, якщо у вашому обліковому записі одне підключення",
  "Download": "Завантажити",
  "Download at {time}": "Завантажити о {time}",
  "Waiting to download": "Очікування завантаження",
  "Downloading {pct}%": "Завантаження {pct}%",
  "Downloading {size}": "Завантаження {size}",
  "Downloaded": "Завантажено",
  "Download stopped": "Завантаження зупинено",
  "Play what's downloaded": "Відтворити завантажене",
  "{done} of {total}": "{done} з {total}",
  "Resume download": "Продовжити завантаження",
  "Instead of {time}": "Замість {time}",
  "Cancel download": "Скасувати завантаження",
  "Stop download": "Зупинити завантаження",
  "Keeps what has been downloaded": "Зберігає вже завантажене",
  "Delete download": "Видалити завантаження",
  "Not enough storage space": "Недостатньо місця у сховищі",
  "Bigger than the space left for recordings":
      "Більше за місце, що залишилося для записів",
  "The source sent a short clip, not the file. Try again later or pick another stream.":
      "Джерело надіслало короткий кліп, а не файл. Спробуйте пізніше або виберіть інший потік.",
  "This stream is a playlist (HLS), not a file. It can't be downloaded.":
      "Цей потік — плейлист (HLS), а не файл. Його не можна завантажити.",
  "Connecting…": "Підключення…",
  "Connected. {free} free.": "Підключено. Вільно {free}.",
  "Connected.": "Підключено.",
  "Couldn't use this folder: {reason}":
      "Не вдалося використати цю папку: {reason}",
  "Saved. Recordings and downloads go to the network folder.":
      "Збережено. Записи та завантаження йдуть у мережеву папку.",
  "Record and download to a shared folder on a computer or NAS on your network, instead of this device. On Windows: right-click a folder > Properties > Sharing.":
      "Записуйте й завантажуйте у спільну папку на комп'ютері чи NAS у вашій мережі замість цього пристрою. У Windows: клацніть папку правою кнопкою > Властивості > Спільний доступ.",
  "The user name and password stay on this device. Wi-Fi carries the video twice (in, then to the folder), so a wired connection or overnight downloads work best.":
      "Ім'я користувача та пароль залишаються на цьому пристрої. Wi-Fi передає відео двічі (вхід, потім у папку), тож найкраще працює дротове з'єднання або нічні завантаження.",
  "Shared folder": "Спільна папка",
  "Folder inside it (made if missing)":
      "Папка всередині (створюється, якщо немає)",
  "User name (empty for a guest share)":
      "Ім'я користувача (порожньо для гостьового доступу)",
  "Test": "Перевірити",
  "Save and use it": "Зберегти й використовувати",
  "Network folders don't work on this device":
      "Мережеві папки не працюють на цьому пристрої",
  "Wrong user name or password, or no access to this folder":
      "Неправильне ім'я користувача або пароль чи немає доступу до цієї папки",
  "No shared folder with that name": "Немає спільної папки з такою назвою",
  "The computer didn't answer": "Комп'ютер не відповів",
  "Address not found": "Адресу не знайдено",
  "Can't reach the computer (is it on, and sharing turned on?)":
      "Не вдалося зв'язатися з комп'ютером (чи він увімкнений і чи ввімкнено спільний доступ?)",
  "Address and shared folder are needed": "Потрібні адреса та спільна папка",
  "About the video's own bitrate: to the provider it looks like someone watching. The safest choice.":
      "Приблизно власний бітрейт відео: для провайдера це виглядає як звичайний перегляд. Найбезпечніший вибір.",
  "As fast as the source sends. Some providers don't allow this.":
      "Так швидко, як надсилає джерело. Деякі провайдери цього не дозволяють.",
  "At most this speed.": "Не більше цієї швидкості.",
  "Downloads": "Завантаження",
  "Speed limit: {speed}": "Обмеження швидкості: {speed}",
  "Always slower while you watch something.":
      "Завжди повільніше, поки ви щось дивитеся.",
  "Suggested start: {time}": "Рекомендований початок: {time}",
  "What Download offers first: overnight, while nobody watches":
      "Що «Завантажити» пропонує спершу: вночі, коли ніхто не дивиться",
  "Save recordings and downloads to": "Зберігати записи та завантаження в",
  "Set up a network folder": "Налаштувати мережеву папку",
  "Network folder settings": "Налаштування мережевої папки",
  "A shared folder on a computer or NAS (SMB)":
      "Спільна папка на комп'ютері чи NAS (SMB)",
  "Downloads: the Download button on a movie or show page.":
      "Завантаження: кнопка «Завантажити» на сторінці фільму чи серіалу.",
  "Downloading": "Завантаження",
  "Waiting": "Очікування",
  "Waits for a free connection": "Чекає на вільне підключення",
  "Waiting its turn": "Чекає своєї черги",
  "Downloaded · {size}": "Завантажено · {size}",
  "Interrupted · {pct}": "Перервано · {pct}",
  "Stopped · {pct}": "Зупинено · {pct}",
  "This episode: {code}": "Цей епізод: {code}",
  "{season}: all {n} episodes": "{season}: усі епізоди ({n})",
  "{season}: the {n} not downloaded yet": "{season}: ще не завантажені ({n})",
  "{n} without a downloadable stream, left out.":
      "Без потоку для завантаження, пропущено: {n}.",
  "Typing a folder address and password with a remote is painful. Scan this code with your phone camera and fill them in there — they appear here for you to check and save.":
      "Вводити адресу папки й пароль пультом незручно. Скануйте цей код камерою телефона й заповніть їх там — вони з'являться тут для перевірки та збереження.",
  "Check the details here, then press Save and use it.":
      "Перевірте дані тут, а потім натисніть «Зберегти й використовувати».",
  "Home wallpaper": "Шпалери головної",
  "Shows behind Home when the card you are on has no picture of its own, instead of the live channels' colours.":
      "Показуються за головною, коли картка, на якій ви, не має власного зображення, замість кольорів каналів в ефірі.",
  "Could not read the picture. Choose a JPEG or PNG under 15 MB.":
      "Не вдалося прочитати зображення. Виберіть JPEG або PNG до 15 МБ.",
  "On: your picture shows behind Home.":
      "Увімк.: ваше зображення показується за головною.",
  "A picture of your own behind Home.": "Власне зображення за головною.",
  "Hide Downloads": "Приховати завантаження",
  "Removes the Downloads tab.": "Прибирає вкладку «Завантаження».",
  "Speed, space and where downloads are saved":
      "Швидкість, місце та куди зберігаються завантаження",
  "Space for downloads: {gb} GB": "Місце для завантажень: {gb} ГБ",
  "{used} used. Downloads stop when this is full or the drive has less than 1 GB left.":
      "Використано {used}. Завантаження зупиняються, коли місце заповнено або на диску залишилося менше 1 ГБ.",
  "Save downloads to": "Зберігати завантаження в",
  "This computer": "Цей комп'ютер",
  "Download set for {when}. It shows in Downloads.":
      "Завантаження заплановано на {when}. Воно показується в «Завантаженнях».",
  "Downloading. It shows in Downloads.":
      "Завантаження. Воно показується в «Завантаженнях».",
  "VesperTV has to be open then (minimized is fine).":
      "VesperTV має бути тоді відкритий (згорнутий — теж добре).",
  "Record this show": "Записати цю передачу",
  "Record series…": "Записати серіал…",
  "Record series": "Записати серіал",
  "Every showing of {title} on this channel":
      "Усі покази {title} на цьому каналі",
  "Every showing of {title} on {channel}": "Усі покази {title} на {channel}",
  "Stop series recording": "Зупинити запис серіалу",
  "Series recording stopped. Recordings made stay.":
      "Запис серіалу зупинено. Зроблені записи залишаються.",
  "Recordings made stay.": "Зроблені записи залишаються.",
  "Cancels {count} scheduled. Recordings made stay.":
      "Скасовує заплановані ({count}). Зроблені записи залишаються.",
  "Every airing": "Усі покази",
  "Skip repeats": "Пропускати повтори",
  "Not an episode it already has (same guide description)":
      "Не епізод, який уже є (той самий опис у телегіді)",
  "Series recording on. Airings are added as the guide lists them.":
      "Запис серіалу ввімкнено. Покази додаються, коли з'являються в телегіді.",
  "Series recording on: {count} scheduled":
      "Запис серіалу ввімкнено: заплановано {count}",
  "{count} skipped (no free connection)":
      "Пропущено {count} (немає вільного підключення)",
  "Series recordings": "Записи серіалів",
  "Waiting for the guide": "Очікування телегіда",
  "{count} scheduled": "Заплановано: {count}",
  "Next: {when}": "Далі: {when}",
  "No repeats": "Без повторів",
  "Compact UI": "Компактний інтерфейс",
  "Smaller tabs, groups and channel rows so more fit on screen. Just for this profile.":
      "Менші вкладки, групи та рядки каналів, щоб на екрані вміщалося більше. Лише для цього профілю.",
  "Playlists & sources": "Плейлисти та джерела",
  "Where your channels, movies and shows come from.":
      "Звідки беруться ваші канали, фільми й серіали.",
  "TV guide (EPG)": "Телегід (EPG)",
  "Appearance": "Вигляд",
  "Colours, language, Home, tabs and how lists look.":
      "Кольори, мова, головна, вкладки та вигляд списків.",
  "Look": "Оформлення",
  "The colour of the focus outline, the selected tab and badges. Each profile has its own.":
      "Колір рамки фокуса, вибраної вкладки та позначок. У кожного профілю свій.",
  "Language and clock": "Мова та годинник",
  "A picture of your own behind Home and Settings, just for this profile.":
      "Власне зображення за головною та налаштуваннями, лише для цього профілю.",
  "Profiles row on Home": "Рядок профілів на головній",
  "The profile cards at the top of Home.": "Картки профілів угорі головної.",
  "Catch-up group": "Група «Архів»",
  "The TV tab's Catch-up row (every channel you can replay).":
      "Рядок «Архів» на вкладці «ТБ» (усі канали, які можна переглянути повторно).",
  "Movies & TV Shows": "Фільми та серіали",
  "Audio & subtitles": "Звук і субтитри",
  "On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "В епізодах серіалів картка «Далі» веде зворотний відлік, і наступний епізод запускається сам. «Ніколи»: без відліку; епізод грає до кінця.",
  "Profiles & startup": "Профілі та запуск",
  "Who is watching, and what happens when the app opens.":
      "Хто дивиться і що відбувається, коли застосунок відкривається.",
  "Resume last channel": "Продовжувати останній канал",
  "What plays after the splash.": "Що грає після заставки.",
  "What plays after the splash. Off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Що грає після заставки. Вимк.: під час запуску нічого не грає (натомість нагадування «Утримуйте >, щоб продовжити»).",
  "With the guide open": "З відкритим телегідом",
  "Recordings & downloads": "Записи та завантаження",
  "Backup & devices": "Резервні копії та пристрої",
  "Help": "Довідка",
  "Tips, support and how to reach us.":
      "Поради, підтримка та як з нами зв'язатися.",
  "Advanced": "Додатково",
  "Fixes for some devices and extra tools. Most people never need these.":
      "Виправлення для деяких пристроїв і додаткові інструменти. Більшості людей вони не знадобляться.",
  "Device fixes": "Виправлення для пристроїв",
  "Hide the picture behind other pages":
      "Ховати зображення за іншими сторінками",
  "Info and tips": "Інформація та поради",
  "Keys and services": "Ключі та сервіси",
  "Start here": "Почніть тут",
  "An M3U link or an Xtream Codes login": "Посилання M3U або вхід Xtream Codes",
  "Start early": "Почати раніше",
  "Keep recording": "Продовжувати запис",
  "Speed limit": "Обмеження швидкості",
  "Suggested start": "Рекомендований початок",
  "Storage": "Сховище",
  "Space for recordings": "Місце для записів",
  "Space for downloads": "Місце для завантажень",
  "{min} min": "{min} хв",
  "Search settings": "Пошук у налаштуваннях",
  "Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.":
      "Введіть слово, наприклад «субтитри», «годинник» чи Atmos. OK на результаті змінює його просто там.",
  "No setting matches \"{query}\".":
      "Жодне налаштування не відповідає «{query}».",
  "{count} more settings match: keep typing.":
      "Підходить ще {count} налаштувань: пишіть далі.",
  "Streams": "Потоки",
  "Media servers": "Медіасервери",
  "Manage from phone": "Керувати з телефона",
  "{n} sources · {on} on": "Джерел: {n} · увімкнено: {on}",
  "No sources here yet. Add one with Add a source.":
      "Тут ще немає джерел. Додайте через «Додати джерело».",
  "Add, remove, turn on or off and copy links from your phone.":
      "Додавайте, видаляйте, вмикайте чи вимикайте й копіюйте посилання з телефона.",
  "Show the code": "Показати код",
  "Scan it with your phone's camera": "Скануйте його камерою телефона",
  "Your phone gets this TV's list of sources: add, remove, turn on or off, copy a link. From any network.":
      "Ваш телефон отримує список джерел цього телевізора: додати, видалити, увімкнути чи вимкнути, скопіювати посилання. З будь-якої мережі.",
  "Not available right now. Try again in a moment.":
      "Зараз недоступно. Спробуйте трохи згодом.",
  "Scan with your phone's camera.": "Скануйте камерою телефона.",
  "Works from any network while VesperTV is open, for an hour after its last use. On and Under Other are for the profile in use here.":
      "Працює з будь-якої мережі, поки VesperTV відкрито, протягом години після останнього використання. «Увімкнено» та «В Інше» стосуються профілю, що використовується тут.",
  "Order, rename, pin or hide its rows":
      "Порядок, перейменування, закріплення чи приховування рядків",
  "The rows of the Media Hub tab. Hiding a row keeps its source.":
      "Рядки вкладки Media Hub. Приховування рядка зберігає його джерело.",
  "Refresh Media Hub": "Оновити Media Hub",
  "Reads every add-on again: new catalogs, logos, versions":
      "Повторно читає всі додатки: нові каталоги, логотипи, версії",
  "Media Hub refreshed.": "Media Hub оновлено.",
  "Catalogs": "Каталоги",
  "Discover": "Огляд",
  "More catalogs": "Більше каталогів",
  "Lists": "Списки",
  "Built in": "Вбудовані",
  "Under Other": "В «Інше»",
  "On. OK turns it off, Right for its options.":
      "Увімкнено. OK вимикає, «Праворуч» — параметри.",
  "Off. OK turns it on, Right for its options.":
      "Вимкнено. OK вмикає, «Праворуч» — параметри.",
  "On for this profile. OK turns it off, Right for its options.":
      "Увімкнено для цього профілю. OK вимикає, «Праворуч» — параметри.",
  "Off for this profile. OK turns it on, Right for its options.":
      "Вимкнено для цього профілю. OK вмикає, «Праворуч» — параметри.",
  "Options for {name}: Show under Other, TV add-on, its link and Remove.":
      "Параметри для {name}: «Показувати в Інше», «ТВ-додаток», посилання та «Видалити».",
  "This removes it from this device.": "Це видаляє його з цього пристрою.",
  "On this device": "На цьому пристрої",
  "Just for this profile": "Лише для цього профілю",
  "Its channels in Media Hub > Live TV": "Його канали в Media Hub > Ефір",
  "See and copy its link": "Переглянути та скопіювати посилання",
  "From this device": "З цього пристрою",
  "For every profile on this device": "Для всіх профілів на цьому пристрої",
  "Scan, paste the link on your phone":
      "Скануйте, вставте посилання на телефоні",
  "Your whole list on your phone": "Весь список на вашому телефоні",
  "Sign in once, pick your add-ons": "Увійдіть один раз, виберіть додатки",
  "Your own media server": "Ваш власний медіасервер",
  "Your lists in the Media Hub": "Ваші списки в Media Hub",
  "OpenSubtitles, or any subtitle add-on":
      "OpenSubtitles чи будь-який додаток субтитрів",
  "An add-on link ends with manifest.json.":
      "Посилання на додаток закінчується на manifest.json.",
  "Checks the link, then adds it": "Перевіряє посилання, а потім додає",
  "Other ways": "Інші способи",
  "Show this row": "Показувати цей рядок",
  "Hidden": "Приховано",
  "OK shows them": "OK показує їх",
  "Tap to show them": "Торкніться, щоб показати",
  "Collections": "Колекції",
  "Rows of tiles on the Media Hub tab, like Nuvio: each tile opens a page of catalogs from your add-ons.":
      "Рядки плиток на вкладці Media Hub, як у Nuvio: кожна плитка відкриває сторінку каталогів з ваших додатків.",
  "Add from a link": "Додати за посиланням",
  "A Nuvio collections file (.json)": "Файл колекцій Nuvio (.json)",
  "Tiles need their catalogs in your add-ons (AIOMetadata with the same catalogs). Missing ones are left out.":
      "Плиткам потрібні їхні каталоги у ваших додатках (AIOMetadata з тими ж каталогами). Відсутні пропускаються.",
  "Send the file link from your phone":
      "Надіслати посилання на файл з телефона",
  "Community pack: Nuvio Perfect Collections":
      "Пакет спільноти: Nuvio Perfect Collections",
  "Streaming, genres, studios, decades… made for the AIOMetadata catalogs of the same setup":
      "Стримінг, жанри, студії, десятиліття… створено для каталогів AIOMetadata того ж налаштування",
  "Hide their catalogs from the rows": "Приховувати їхні каталоги з рядків",
  "A catalog in a collection shows only on its tile's page":
      "Каталог у колекції показується лише на сторінці своєї плитки",
  "{found} of {n} tiles found in your add-ons":
      "Знайдено {found} з {n} плиток у ваших додатках",
  "None of its catalogs are in your add-ons: add the AIOMetadata setup it was made for.":
      "Жодного з його каталогів немає у ваших додатках: додайте налаштування AIOMetadata, для якого його створено.",
  "OK for its options: on or off, Home, order, update, remove.":
      "OK — параметри: увімк./вимк., головна, порядок, оновлення, видалення.",
  "Turn on": "Увімкнути",
  "Update from its link": "Оновити за посиланням",
  "{n} collections added. They show on the Media Hub tab.":
      "Додано колекцій: {n}. Вони показуються на вкладці Media Hub.",
  "No collections in that file.": "У цьому файлі немає колекцій.",
  "Collections file link": "Посилання на файл колекцій",
  "Rows of tiles, like Nuvio": "Рядки плиток, як у Nuvio",
  "This tile's catalogs aren't in your add-ons. Add the add-on its collection was made for (AIOMetadata) with the same catalogs.":
      "Каталогів цієї плитки немає у ваших додатках. Додайте додаток, для якого створено її колекцію (AIOMetadata), з тими ж каталогами.",
  "{n} catalogs": "Каталогів: {n}",
  "Show on Home": "Показувати на головній",
  "Remove from Home": "Прибрати з головної",
  "On Home": "На головній",
  "Turn off this collection": "Вимкнути цю колекцію",
  "{name} is off. Settings > Media Hub sources > Collections turns it back on.":
      "{name} вимкнено. Налаштування > Джерела Media Hub > Колекції вмикає її знову.",
  "Streaming is on. Turn on the other collections here when you want them.":
      "Стримінг увімкнено. Вмикайте інші колекції тут, коли захочете.",
  "Interface size": "Розмір інтерфейсу",
  "Compact": "Компактний",
  "Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.":
      "«Компактний» вміщує більше на екрані. «Великий» має більший текст і рядки, легше читати. Лише для цього профілю.",
  "Play / Pause": "Відтворити / Пауза",
  "Stop playback": "Зупинити відтворення",
  "Full screen on the playing channel": "На весь екран на поточному каналі",
  "Previous channel": "Попередній канал",
  "Channel up": "Канал вгору",
  "Channel down": "Канал вниз",
  "Channel info": "Інформація про канал",
  "Live guide": "Телегід ефіру",
  "Next audio track": "Наступна звукова доріжка",
  "Subtitles on / off": "Субтитри увімк. / вимк.",
  "Picture mode": "Режим зображення",
  "Record this channel": "Записати цей канал",
  "Player options": "Параметри плеєра",
  "Side drawer": "Бічна панель",
  "Last channel": "Останній канал",
  "Player bar": "Панель плеєра",
  "Back to the guide": "Назад до телегіду",
  "Nothing": "Нічого",
  "Fast forward": "Перемотати вперед",
  "Rewind": "Перемотати назад",
  "Last": "Останній",
  "Info": "Інформація",
  "Bookmark": "Закладка",
  "Assistant": "Помічник",
  "Green": "Зелена",
  "Yellow": "Жовта",
  "Input": "Вхід",
  "Not available here": "Тут недоступно",
  "This stream has one audio track.": "У цьому потоці одна звукова доріжка.",
  "Audio: {name}": "Звук: {name}",
  "Subtitles off": "Субтитри вимкнено",
  "Subtitles on": "Субтитри увімкнено",
  "No subtitles in this stream": "У цьому потоці немає субтитрів",
  "Subtitles: {name}": "Субтитри: {name}",
  "No live channel is playing.": "Жоден канал в ефірі не грає.",
  "Button {key}": "Кнопка {key}",
  "Nothing arrived. If you pressed a button, your device keeps it for itself.":
      "Нічого не надійшло. Якщо ви натиснули кнопку, ваш пристрій залишає її собі.",
  "Buttons your box keeps": "Кнопки, які пристрій залишає собі",
  "If Android says it is a restricted setting":
      "Якщо Android каже, що це обмежене налаштування",
  "Open {app}'s App info, allow restricted settings, then turn it on again.":
      "Відкрийте «Про застосунок» {app}, дозвольте обмежені налаштування, а потім увімкніть знову.",
  "Nothing arrived. Your device keeps that button for itself: turn on Buttons your box keeps below, then try again.":
      "Нічого не надійшло. Ваш пристрій залишає цю кнопку собі: увімкніть «Кнопки, які пристрій залишає собі» нижче й спробуйте ще раз.",
  "{button}: short press": "{button}: коротке натискання",
  "{button} set. Hold it too? Open the button below.":
      "{button} налаштовано. Також утримання? Відкрийте кнопку нижче.",
  "{button}: hold": "{button}: утримання",
  "Short press: {action}": "Коротке натискання: {action}",
  "Hold: {action}": "Утримання: {action}",
  "Forget this button": "Забути цю кнопку",
  "Remote buttons": "Кнопки пульта",
  "Give your remote's spare buttons a job in {app}: a short press and a hold each. They work while {app} is open, for this profile on this device.":
      "Дайте вільним кнопкам пульта завдання в {app}: по одному для короткого натискання й утримання. Вони працюють, поки {app} відкрито, для цього профілю на цьому пристрої.",
  "Press the button on your remote now...":
      "Натисніть кнопку на пульті зараз...",
  "Add a button": "Додати кнопку",
  "OK cancels": "OK — скасувати",
  "Then choose what it does": "Потім виберіть, що вона робить",
  "Press: {action}": "Натискання: {action}",
  "OK, Back and the arrows keep their jobs. A button set here only does what you set: a hold you leave on Nothing does nothing.":
      "OK, «Назад» і стрілки зберігають свої ролі. Кнопка, налаштована тут, робить лише те, що ви задали: утримання, залишене на «Нічого», нічого не робить.",
  "Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.":
      "Перенесіть усі налаштування на інший пристрій, зберігайте їхню резервну копію, оновлюйте VesperTV і налаштовуйте пульт.",
  "Remote": "Пульт",
  "Give spare buttons a job": "Дати вільним кнопкам завдання",
  "Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.":
      "Натисніть кнопку на пульті, а потім виберіть, що роблять коротке натискання й утримання: відкрити «Улюблене» чи телегід, змінити звукову доріжку, записати... Для цього профілю на цьому пристрої.",
  "Left in the player": "Ліворуч у плеєрі",
  "Right in the player": "Праворуч у плеєрі",
  "Up in the player": "Вгору в плеєрі",
  "Down in the player": "Вниз у плеєрі",
  "Hold Left in the player": "Ліворуч у плеєрі (утримання)",
  "Hold Right in the player": "Праворуч у плеєрі (утримання)",
  "Hold Up in the player": "Вгору в плеєрі (утримання)",
  "Hold Down in the player": "Вниз у плеєрі (утримання)",
  "Held about half a second. With one set, the normal press waits until you let go.":
      "Утримання близько пів секунди. Якщо вибрано дію, звичайне натискання чекає, доки ви відпустите.",
  "In the full-screen player on a live channel, with nothing on screen.":
      "У повноекранному плеєрі на каналі в ефірі, коли на екрані нічого немає.",
  "Reset remote buttons": "Скинути кнопки пульта",
  "Forget every button and put the arrows back":
      "Забути всі кнопки й повернути стрілки",
  "Forget every button you set and put the player's arrows back as they were?":
      "Забути всі налаштовані кнопки й повернути стрілки плеєра як було?",
  "An AI app wants to add a TV guide to {playlist}.":
      "ШІ-застосунок хоче додати телегід до {playlist}.",
  "An AI app wants to remove a TV guide from {playlist}.":
      "ШІ-застосунок хоче видалити телегід з {playlist}.",
  "An AI app wants to link {count} channels to the TV guide.":
      "ШІ-застосунок хоче пов'язати канали ({count}) з телегідом.",
  "An AI app wants to unlink {count} channels from the TV guide.":
      "ШІ-застосунок хоче відв'язати канали ({count}) від телегіда.",
  "An AI app wants to undo its TV guide change.":
      "ШІ-застосунок хоче скасувати свою зміну телегіда.",
  "Goals alert delay": "Затримка сповіщень про голи",
  "Wait before showing a goal, so the popup doesn't come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.":
      "Чекати перед показом гола, щоб сповіщення не з'явилося раніше, ніж ви його побачите. Потоки HLS часто відстають на 20–30 секунд. Зберігається для цього глядача.",
  "{n} seconds": "{n} с",
  "Mark every episode watched": "Позначити всі епізоди переглянутими",
  "Mark every episode unwatched": "Позначити всі епізоди непереглянутими",
  "Mark as watched": "Позначити як переглянуте",
  "Mark as unwatched": "Позначити як непереглянуте",
  "Couldn't load the episodes": "Не вдалося завантажити епізоди",
  "{count} episodes marked as watched":
      "Епізодів позначено переглянутими: {count}",
  "{count} episodes marked as unwatched":
      "Епізодів позначено непереглянутими: {count}",
  "Add a recording": "Додати запис",
  "Play a recording here": "Відтворити запис тут",
  "Back 30 s": "Назад 30 с",
  "Forward 30 s": "Вперед 30 с",
  "Closed captions are not available in this player.":
      "Субтитри CC недоступні в цьому плеєрі.",
  "Reads your sources again": "Повторно читає ваші джерела",
  "A media server or Trakt / Simkl": "Медіасервер або Trakt / Simkl",
  "Your own media server, or your Trakt / Simkl lists.":
      "Ваш власний медіасервер або ваші списки Trakt / Simkl.",
  "Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.":
      "Підключіть сервер Jellyfin, Emby чи Plex або списки Trakt / Simkl у Налаштування > Джерела Media Hub.",
  "Your media server and Trakt / Simkl lists":
      "Ваш медіасервер і списки Trakt / Simkl",
  "Give this code to the developer with what happened, so your log can be found.":
      "Передайте цей код розробнику разом з описом того, що сталося, щоб ваш журнал можна було знайти.",
  "From your media server": "З вашого медіасервера",
  "Bring your own collections for your server":
      "Власні колекції для вашого сервера",
  "Bring your own collections for your server: rows of tiles on the Media Hub tab, each opening a page of your server's libraries.":
      "Власні колекції для вашого сервера: рядки плиток на вкладці Media Hub, кожна відкриває сторінку бібліотек вашого сервера.",
  "A collections file (.json)": "Файл колекцій (.json)",
  "Tiles need their catalogs as libraries on your server. Missing ones are left out.":
      "Плиткам потрібні їхні каталоги як бібліотеки на вашому сервері. Відсутні пропускаються.",
  "{found} of {n} tiles found on your server":
      "Знайдено {found} з {n} плиток на вашому сервері",
  "None of its catalogs are libraries on your server yet.":
      "Жоден з його каталогів ще не є бібліотекою на вашому сервері.",
  "This tile's catalogs aren't libraries on your server yet.":
      "Каталоги цієї плитки ще не є бібліотеками на вашому сервері.",
  "Minimalist": "Мінімалізм",
  "A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.":
      "Простий IPTV-плеєр: класичний компактний телегід, групи, що згортаються, без «Вишуканого оформлення» та без головної, профілів, Sports Trak чи Media Hub. Вимкніть, щоб повернути все як було. Вкладки також можна вмикати по одній.",
  "Removes the Home tab.": "Прибирає вкладку «Головна».",
  "Hide Home": "Приховати головну",
  "An AI app wants to change the order of the TV guides of {playlist}.":
      "ШІ-застосунок хоче змінити порядок телегідів {playlist}.",
  "No other source for this channel.": "Немає іншого джерела для цього каналу.",
  "Add another source": "Додати інше джерело",
  "Any channel, any playlist: tried first if this one fails":
      "Будь-який канал, будь-який плейлист: пробується першим, якщо цей не працює",
  "Another source for {channel}": "Інше джерело для {channel}",
  "That source is already on the list.": "Це джерело вже є у списку.",
  "Type a channel name.": "Введіть назву каналу.",
  "Showing the first {n}. Type more to narrow it down.":
      "Показано перші {n}. Введіть більше, щоб звузити.",
  "Stream badges": "Позначки потоків",
  "Picture badges on Media Hub sources (4K, HDR, Atmos…)":
      "Графічні позначки на джерелах Media Hub (4K, HDR, Atmos…)",
  "Saved. Media Hub sources now show these badges.":
      "Збережено. Джерела Media Hub тепер показують ці позначки.",
  "This address is not a badge pack.": "Ця адреса не є пакетом позначок.",
  "Could not download the badge pack ({error}).":
      "Не вдалося завантажити пакет позначок ({error}).",
  "Show picture badges such as 4K, Dolby Vision or Atmos on Media Hub sources. Paste the address of a badge pack made for Nuvio or Fusion (their badge URL).":
      "Показувати графічні позначки на кшталт 4K, Dolby Vision чи Atmos на джерелах Media Hub. Вставте адресу пакета позначок, створеного для Nuvio чи Fusion (їхній URL позначок).",
  "Without a pack, sources show VesperTV's own tags. Leave empty to turn it off.":
      "Без пакета джерела показують власні мітки VesperTV. Залиште порожнім, щоб вимкнути.",
  "Badge pack address": "Адреса пакета позначок",
  "{n} badges in this pack": "Позначок у цьому пакеті: {n}",
  "{n} could not be read and are left out.":
      "Не вдалося прочитати {n}, їх пропущено.",
  "Stream badges saved: {n} badges. Turn them on or off under Stream badges.":
      "Позначки потоків збережено: {n}. Вмикайте чи вимикайте їх у «Позначки потоків».",
  "Badge pack removed: sources show VesperTV's own tags.":
      "Пакет позначок видалено: джерела показують власні мітки VesperTV.",
  "Show stream badges": "Показувати позначки потоків",
  "Change badge pack": "Змінити пакет позначок",
  "Add a badge pack": "Додати пакет позначок",
  "Its address, typed or from your phone":
      "Його адреса, введена або з телефона",
  "Remove badge pack": "Видалити пакет позначок",
  "Sources show VesperTV's own tags": "Джерела показують власні мітки VesperTV",
  "Every stream of a channel in the player's Sources":
      "Усі потоки каналу в «Джерелах» плеєра",
  "Dispatcharr switched the channel to {stream}.":
      "Dispatcharr перемкнув канал на {stream}.",
  "Dispatcharr refused the saved sign-in. Sign in again.":
      "Dispatcharr відхилив збережений вхід. Увійдіть знову.",
  "Dispatcharr doesn't answer right now.": "Dispatcharr зараз не відповідає.",
  "Couldn't find a Dispatcharr server at that address.":
      "За цією адресою не знайдено сервер Dispatcharr.",
  "Connected to {server} as {user}": "Підключено до {server} як {user}",
  "No playlist loads from this server yet.":
      "З цього сервера ще не завантажується жоден плейлист.",
  "Playlists on this server: {names}": "Плейлисти на цьому сервері: {names}",
  "In the player, Sources lists every stream Dispatcharr has for the channel. Picking one plays it for you only: other viewers keep theirs.":
      "У плеєрі «Джерела» показують усі потоки, які Dispatcharr має для каналу. Вибраний потік відтворюється лише для вас: інші глядачі залишаються на своїх.",
  "Add as a playlist": "Додати як плейлист",
  "Sources in the player": "Джерела в плеєрі",
  "Which streams Sources lists for a Dispatcharr channel":
      "Які потоки «Джерела» показують для каналу Dispatcharr",
  "Dispatcharr's first": "Спершу Dispatcharr",
  "Then VesperTV's matches: quality copies, fallbacks, other playlists":
      "Потім збіги VesperTV: копії якості, резерви, інші плейлисти",
  "Only Dispatcharr's": "Лише Dispatcharr",
  "The channel and the streams you assigned to it in Dispatcharr":
      "Канал і потоки, які ви призначили йому в Dispatcharr",
  "Only VesperTV's": "Лише VesperTV",
  "Quality copies, fallbacks and other playlists, as without Dispatcharr":
      "Копії якості, резерви та інші плейлисти, як без Dispatcharr",
  "An AI app wants to save the network folder {folder}.":
      "ШІ-застосунок хоче зберегти мережеву папку {folder}.",
  "An AI app wants to forget the network folder {folder}.":
      "ШІ-застосунок хоче забути мережеву папку {folder}.",
  "Select…": "Вибрати…",
  "Stop selecting": "Завершити вибір",
  "{count} added to Favourites": "Додано до улюбленого: {count}",
  "{count} removed from Favourites": "Видалено з улюбленого: {count}",
  "Add to group…": "Додати до групи…",
  "Add {count} channels to": "Додати канали ({count}) до",
  "{count} added to {group}": "Додано до {group}: {count}",
  "{count} selected · OK: tick · Hold OK: see options · Back: done":
      "Вибрано: {count} · OK: позначити · Утримувати OK: параметри · «Назад»: готово",
  "Subscription ended": "Підписка закінчилася",
  "Subscription ends today": "Підписка закінчується сьогодні",
  "Subscription ends tomorrow": "Підписка закінчується завтра",
  "Subscription ends in {days} days": "Підписка закінчується через {days} дн.",
  "Renew with your provider so it keeps playing.":
      "Продовжте підписку в провайдера, щоб відтворення не зупинилося.",
  "Add another playlist from it": "Додати з нього ще один плейлист",
  "Dispatcharr merges several provider streams into each channel. Sign in to load its channels and to pick those streams from the player's Sources.":
      "Dispatcharr об'єднує кілька потоків провайдерів у кожен канал. Увійдіть, щоб завантажити його канали й вибирати ці потоки в «Джерелах» плеєра.",
  "Your password is only sent to your server, once. VesperTV keeps your Dispatcharr API key (an existing one is reused, never replaced), not the password.":
      "Ваш пароль надсилається лише на ваш сервер, один раз. VesperTV зберігає ваш ключ API Dispatcharr (наявний використовується повторно, ніколи не замінюється), а не пароль.",
  "Too many tries. Wait a minute, then connect again.":
      "Забагато спроб. Зачекайте хвилину, а потім підключіться знову.",
  "This Dispatcharr user has no XC password, so it would be added as an M3U playlist. For an Xtream playlist (steadier, with catch-up, movies and shows), give the user an XC password in Dispatcharr (Users > Edit), then come back here.":
      "У цього користувача Dispatcharr немає пароля XC, тож його буде додано як M3U-плейлист. Для плейлиста Xtream (стабільніший, з архівом, фільмами та серіалами) задайте користувачу пароль XC у Dispatcharr (Users > Edit), а потім поверніться сюди.",
  "Enter the server address, then your user name and password or your API key.":
      "Введіть адресу сервера, а потім ім'я користувача й пароль або ключ API.",
  "Dispatcharr refused this API key.": "Dispatcharr відхилив цей ключ API.",
  "Or your API key": "Або ваш ключ API",
  "Instead of the user name and password": "Замість імені користувача й пароля",
  "Your Dispatcharr only allows the password sign-in from some networks. Use your API key instead.":
      "Ваш Dispatcharr дозволяє вхід паролем лише з деяких мереж. Натомість використайте ключ API.",
  "Dispatcharr refused the sign-in (HTTP {code}).":
      "Dispatcharr відхилив вхід (HTTP {code}).",
  "Your password works, but your server refused to hand over your API key (HTTP {code}). Paste your API key instead.":
      "Ваш пароль працює, але сервер відмовився видати ваш ключ API (HTTP {code}). Натомість вставте ключ API.",
  "Tuliprox refused the saved sign-in. Sign in again.":
      "Tuliprox відхилив збережений вхід. Увійдіть знову.",
  "Tuliprox doesn't answer right now.": "Tuliprox зараз не відповідає.",
  "This login can't see the server's streams. Sign in with an admin login to list a channel's sources.":
      "Цей обліковий запис не бачить потоків сервера. Увійдіть з обліковим записом адміністратора, щоб бачити джерела каналу.",
  "Enter the Web UI address, your user name and password.":
      "Введіть адресу Web UI, ім'я користувача та пароль.",
  "Couldn't find a Tuliprox Web UI at that address. Add its path, for example /admin.":
      "За цією адресою не знайдено Web UI Tuliprox. Додайте шлях, наприклад /admin.",
  "Tuliprox refused the sign-in (HTTP {code}).":
      "Tuliprox відхилив вхід (HTTP {code}).",
  "Watching now: {n}": "Зараз дивляться: {n}",
  "Provider connections in use":
      "Підключення до провайдерів, що використовуються",
  "In the player, Sources lists the providers Tuliprox merged into the channel and the one on air. Picking one switches the stream on the server, for everyone watching that channel.":
      "У плеєрі «Джерела» показують провайдерів, яких Tuliprox об'єднав у канал, і того, що в ефірі. Вибір одного перемикає потік на сервері для всіх, хто дивиться цей канал.",
  "Tuliprox can merge the same channel from several providers into one and switch between them on the server. Sign in with your Tuliprox Web UI login to see and switch those sources from the player's Sources.":
      "Tuliprox може об'єднувати той самий канал від кількох провайдерів в один і перемикати між ними на сервері. Увійдіть з даними Web UI Tuliprox, щоб бачити й перемикати ці джерела в «Джерелах» плеєра.",
  "Web UI address": "Адреса Web UI",
  "Your password is only sent to your server, once. VesperTV keeps a sign-in token, not the password.":
      "Ваш пароль надсилається лише на ваш сервер, один раз. VesperTV зберігає токен входу, а не пароль.",
  "Changing source to {stream}…": "Зміна джерела на {stream}…",
  "Source changed to {stream}.": "Джерело змінено на {stream}.",
  "Source {n}": "Джерело {n}",
  "Not working right now": "Зараз не працює",
  "Someone else is watching this channel on the server, so its source can't be switched just for you.":
      "Цей канал на сервері дивиться ще хтось, тому його джерело не можна змінити лише для вас.",
  "Tuliprox is already switching. Try again in a moment.":
      "Tuliprox уже перемикає. Спробуйте ще раз за мить.",
  "Wait a moment before switching again.":
      "Зачекайте трохи, перш ніж перемикати знову.",
  "That source didn't start. Still on the one before.":
      "Це джерело не запустилося. Лишається попереднє.",
  "Tuliprox couldn't start this channel from any of its sources. Try again later, or pick another channel.":
      "Tuliprox не зміг запустити цей канал із жодного джерела. Спробуйте пізніше або виберіть інший канал.",
  "Your account is already watching on all the screens it allows. Stop one of them, or wait a moment and try again.":
      "Ваш обліковий запис уже відтворює на всіх дозволених екранах. Зупиніть один із них або зачекайте й спробуйте знову.",
  "All of the server's provider connections are in use. Try again later, or watch a channel that's already playing.":
      "Усі з'єднання провайдера на сервері зайняті. Спробуйте пізніше або дивіться канал, який уже відтворюється.",
  "A stream or recording with a higher priority took this connection.":
      "Потік або запис із вищим пріоритетом зайняв це з'єднання.",
  "Your account on this server has expired.":
      "Термін дії вашого облікового запису на цьому сервері закінчився.",
  "The server is still setting up this account. Try again in a few minutes.":
      "Сервер ще налаштовує цей обліковий запис. Спробуйте за кілька хвилин.",
  "The stream session ended. Start the channel again.":
      "Сеанс потоку завершився. Запустіть канал знову.",
  "This source is in maintenance. Try again later.":
      "Це джерело на обслуговуванні. Спробуйте пізніше.",
  "Playing now on the server, ready to join (in Sources): {channels}":
      "Зараз відтворюються на сервері, можна приєднатися (у Джерелах): {channels}",
  "Playing now on the server": "Зараз відтворюється на сервері",
  "Tuliprox didn't switch the source.": "Tuliprox не перемкнув джерело.",
  "Switch a channel's providers from the player's Sources":
      "Перемикайте провайдерів каналу в «Джерелах» плеєра",
  "Add a playlist from this server": "Додати плейлист із цього сервера",
  "Use an existing user": "Використати наявного користувача",
  "Pick a user, then type its password":
      "Виберіть користувача, а потім введіть його пароль",
  "Create a user for this TV": "Створити користувача для цього телевізора",
  "A new user with 1 connection and a password VesperTV picks":
      "Новий користувач з 1 підключенням і паролем, який вибирає VesperTV",
  "This login can't manage the server's users.":
      "Цей обліковий запис не може керувати користувачами сервера.",
  "Pick a user": "Виберіть користувача",
  "Which playlist?": "Який плейлист?",
  "Create {user} on {playlist}?": "Створити {user} на {playlist}?",
  "1 connection, a password VesperTV picks. You can delete the user in the Tuliprox Web UI.":
      "1 підключення, пароль вибирає VesperTV. Ви можете видалити користувача у Web UI Tuliprox.",
  "Tuliprox didn't create the user (HTTP {code}).":
      "Tuliprox не створив користувача (HTTP {code}).",
  "Tuliprox's first": "Спершу Tuliprox",
  "Only Tuliprox's": "Лише Tuliprox",
  "The channel and the providers Tuliprox merged into it":
      "Канал і провайдери, яких Tuliprox у нього об'єднав",
  "Quality copies, fallbacks and other playlists, as without Tuliprox":
      "Копії якості, резерви та інші плейлисти, як без Tuliprox",
  "Which streams Sources lists for a Tuliprox channel":
      "Які потоки «Джерела» показують для каналу Tuliprox",
  "{n} playlists#few": "{n} плейлисти",
  "{n} profiles#few": "{n} профілі",
  "{n} favorites#few": "{n} улюблені",
  "{n} playlists#one": "{n} плейлист",
  "{n} profiles#one": "{n} профіль",
  "{n} favorites#one": "{n} улюблений",
  // TV launcher "Live now in Sports" row (2026-11-21).
  "Live games on the TV home screen": "Матчі наживо на головному екрані ТБ",
  "Live now in Sports": "Зараз наживо у спорті",
  "A \"Live now in Sports\" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game's channel.":
      "Рядок «Зараз наживо у спорті» з матчами, що тривають зараз у ваших лігах Sports Trak і які транслює один із ваших каналів. Картка вмикає канал матчу.",
  // Update channel (2026-11-21).
  "Test build {version} is available": "Доступна тестова версія {version}",
  "Update channel": "Канал оновлень",
  "Stable": "Стабільна",
  "Test builds": "Тестові версії",
  "One tested update a week.": "Одне перевірене оновлення на тиждень.",
  "Fixes as soon as they are made, before the weekly update. A test build can have new bugs: send a log if something breaks.":
      "Виправлення одразу, щойно вони готові, ще до щотижневого оновлення. Тестова версія може мати нові помилки: надішліть журнал, якщо щось не працює.",
  "Player": "Плеєр",
  "Player bar transparency": "Прозорість панелі плеєра",
  "Options row transparency": "Прозорість ряду параметрів",
  "The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear.":
      "Інформаційна панель каналу внизу та панель фільмів / серій. 0% — непрозоро, 15% — як раніше, 100% — прозоро.",
  "The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear.":
      "Ряд кнопок, що відкривається кнопкою Вниз (Канали, Субтитри, Multiview...). 0% — непрозоро, 15% — як раніше, 100% — прозоро.",
  // Silo connector (2026-11-21).
  "Connect a media server": "Підключити медіасервер",
  "Jellyfin, Emby or Plex": "Jellyfin, Emby або Plex",
  "Connect Silo": "Підключити Silo",
  "Sign in with a code on this screen, then pick a profile":
      "Увійдіть за кодом на цьому екрані, потім виберіть профіль",
  "Sign in to your Silo server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server.":
      "Увійдіть на свій сервер Silo: його бібліотеки фільмів і серіалів з'являться в Media Hub. Файли відтворюються так, як вони збережені на сервері.",
  "Couldn't find a Silo server at that address.":
      "За цією адресою не знайдено сервер Silo.",
  "On your phone, scan the QR code, or open {url} and enter this code:":
      "На телефоні відскануйте QR-код або відкрийте {url} і введіть цей код:",
  "Sign in with a password instead": "Увійти за паролем",
  "Sign in with a code instead": "Увійти за кодом",
  "Sign-in was refused on the server.": "Сервер відхилив вхід.",
  "Could not connect to Silo. Try again.":
      "Не вдалося підключитися до Silo. Спробуйте ще раз.",
  "Too many tries. Try again in a few minutes.":
      "Забагато спроб. Спробуйте ще раз за кілька хвилин.",
  "Choose a profile": "Виберіть профіль",
  "PIN for {name}": "PIN для {name}",
  "Wrong PIN.": "Неправильний PIN.",
  "Sign in": "Увійти",
  "The server sign-in has expired. Connect the server again in Settings.":
      "Вхід на сервер закінчився. Підключіть сервер знову в Налаштуваннях.",
  "The server can't play this file: {reason}":
      "Сервер не може відтворити цей файл: {reason}",
  "The server can't play this file right now.":
      "Сервер зараз не може відтворити цей файл.",
  // Apple TV touch surface (2026-11-21).
  "Touch surface": "Сенсорна поверхня",
  "How lightly a swipe on the Siri Remote moves the selection. This device only.":
      "Наскільки легкий свайп на Siri Remote переміщує виділення. Лише цей пристрій.",
  "Less sensitive": "Менш чутлива",
  "Very sensitive": "Дуже чутлива",
  // First launch > From another device (2026-11-22).
  "From another device": "З іншого пристрою",
  "Already use VesperTV on another device? Bring your playlists, favourites and settings here.":
      "Уже користуєтеся VesperTV на іншому пристрої? Перенесіть сюди свої плейлисти, обране та налаштування.",
  "Both devices stay up to date. On the other device: Settings > Backup & devices > Sync > Link a device, then enter its code here.":
      "Обидва пристрої залишаються актуальними. На іншому пристрої: Налаштування > Резервні копії та пристрої > Синхронізація > Пов'язати пристрій, а потім введіть тут його код.",
  "Receive a transfer": "Отримати перенесення",
  "Copies everything once. On the other device: Settings > Backup & devices > Transfer to another device > Send from this device.":
      "Копіює все один раз. На іншому пристрої: Налаштування > Резервні копії та пристрої > Перенесення на інший пристрій > Надіслати з цього пристрою.",
  "Restore a backup": "Відновити резервну копію",
  "From a backup file VesperTV saved":
      "З файлу резервної копії, збереженого VesperTV",
  // Backup folder (iPhone / iPad) + iCloud backups (2026-11-22).
  "this Apple TV": "цьому Apple TV",
  "Sign in to iCloud in this device's Settings to keep backups in iCloud.":
      "Увійдіть в iCloud у Параметрах цього пристрою, щоб зберігати резервні копії в iCloud.",
  "iCloud is restricted on this device.": "iCloud обмежено на цьому пристрої.",
  "iCloud backups aren't available in this build yet.":
      "Резервні копії в iCloud ще недоступні в цій версії.",
  "iCloud can't be reached right now. Try again later.":
      "iCloud зараз недоступний. Спробуйте пізніше.",
  "Your iCloud storage is full.": "Ваше сховище iCloud заповнене.",
  "Restore from iCloud": "Відновити з iCloud",
  "Backups your iPhone, iPad or Apple TV saved to iCloud with this Apple ID. Each device keeps its newest one there.":
      "Резервні копії, які ваш iPhone, iPad або Apple TV зберіг в iCloud з цим Apple ID. Кожен пристрій тримає там свою найновішу.",
  "No backups in iCloud yet. On the other device: Settings > Backup & devices > Backup & restore > Also save to iCloud.":
      "В iCloud ще немає резервних копій. На іншому пристрої: Налаштування > Резервні копії та пристрої > Резервне копіювання та відновлення > Також зберігати в iCloud.",
  "Backup saved to {path}, but not to iCloud: {error}":
      "Резервну копію збережено в {path}, але не в iCloud: {error}",
  "Backup folder": "Папка резервних копій",
  "Backups now go to {name}.": "Тепер резервні копії зберігаються в {name}.",
  "On this device. Choose iCloud Drive, OneDrive or a network share in Files instead.":
      "На цьому пристрої. Натомість виберіть iCloud Drive, OneDrive або мережеву папку у Файлах.",
  "Also save to iCloud": "Також зберігати в iCloud",
  "Each backup also goes to your iCloud, so your other Apple devices (Apple TV too) can restore it. iCloud keeps the newest one from this device.":
      "Кожна резервна копія також потрапляє у ваш iCloud, щоб інші пристрої Apple (і Apple TV) могли її відновити. iCloud зберігає найновішу з цього пристрою.",
  "From a backup your iPhone, iPad or Apple TV saved to iCloud":
      "З резервної копії, яку ваш iPhone, iPad або Apple TV зберіг в iCloud",
  "Switches the TV to the video's frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV's Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again.":
      "Перемикає телевізор на частоту кадрів відео, щойно воно починається (50 Гц для британських і європейських каналів, 24 Гц для фільмів), для плавного руху. Також увімкніть «Узгоджувати частоту кадрів» у Параметрах Apple TV > Відео й аудіо > Узгодження вмісту (tvOS 17 або новіша). Під час перемикання екран темніє на секунду-дві; канали з тією ж частотою більше не перемикаються.",
  "Frame rate": "Частота кадрів",
  "Sound out": "Звук на виході",
  "Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV's home screen when VesperTV is in its top row (Top Shelf).":
      "Продовжити перегляд, нові епізоди, ваш список перегляду та улюблені канали над головним екраном Apple TV, коли VesperTV у верхньому ряду (Top Shelf).",
  "Rename group": "Перейменувати групу",
  "You already have a group named {group}.":
      "У вас уже є група з назвою {group}.",
  "{group} now holds both groups. Hold OK on it > Use the provider's name to split them.":
      "{group} тепер містить обидві групи. Утримуйте на ній OK > Використовувати назву провайдера, щоб розділити їх.",
  "{group} is now called {name}.": "{group} тепер називається {name}.",
  "I could not find the group \"{title}\".":
      "Не вдалося знайти групу «{title}».",
  "An AI app wants to rename your group {group} to {name}.":
      "AI-застосунок хоче перейменувати вашу групу {group} на {name}.",
  "No profile": "Жодного профілю",
  "Every profile": "Усі профілі",
  "Only this profile ({name})": "Лише цей профіль ({name})",
  "Which profiles get it?": "Які профілі його отримають?",
  "Only this profile": "Лише цей профіль",
  "This profile": "Цей профіль",
  "Already added, now also on for the profiles you picked: {names}":
      "Уже додано, тепер увімкнено й для вибраних профілів: {names}",
  "Added, off for this profile": "Додано, вимкнено для цього профілю",
  "{name} was already added for other profiles. It is on for the profiles you picked now.":
      "{name} уже було додано для інших профілів. Тепер його увімкнено для вибраних профілів.",
  "Always hidden on a Kids profile": "Завжди приховано в дитячому профілі",
  "Groups named XXX, Adult, Porn or 18+ are always hidden on a Kids profile.":
      "Групи з назвами XXX, Adult, Porn або 18+ завжди приховані в дитячому профілі.",
  "Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player's game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs.":
      "Вимкнення вимикає всі спортивні функції на цьому пристрої: вкладку, Спортивний режим, матчі на Головній і на головному екрані ТВ, сповіщення про голи, нагадування про матчі та вкладки матчу в плеєрі. Ваші ліги, команди та вибір зберігаються. Щоб приховати лише вкладку, скористайтеся Налаштування > Інтерфейс > Вкладки.",
  "Allow {app} to install apps on the next screen, then come back and press this again.":
      "Дозвольте {app} встановлювати застосунки на наступному екрані, потім поверніться й натисніть тут ще раз.",
  "Downloading…": "Завантаження…",
  "A recording on the Tuliprox server failed.":
      "Запис на сервері Tuliprox не вдався.",
  "A recording on the Tuliprox server is ready.":
      "Запис на сервері Tuliprox готовий.",
  "Another device on your account took over this stream.":
      "Інший пристрій вашого облікового запису перехопив цей потік.",
  "Channel {id}": "Канал {id}",
  "Delete from the server": "Видалити з сервера",
  "Every {day} at {time}": "Щоразу {day} о {time}",
  "Not working right now · tried again in {n} s":
      "Зараз не працює · нова спроба через {n} с",
  "On the Tuliprox server": "На сервері Tuliprox",
  "On the Tuliprox server ({server})": "На сервері Tuliprox ({server})",
  "On your own connection now. Pick a source in Sources to switch just for you.":
      "Тепер у вас власне з’єднання. Виберіть джерело в Джерелах, щоб перемкнути лише для себе.",
  "Only a .ts stream can get its own connection. This one plays as HLS.":
      "Власне з’єднання може мати лише потік .ts. Цей відтворюється як HLS.",
  "Record on the server": "Записати на сервері",
  "Record weekly on the server": "Записувати щотижня на сервері",
  "Recording is switched off on this server.":
      "Запис на цьому сервері вимкнено.",
  "Someone else is watching this channel on the server. Pick \"Your own connection\" in Sources first, then the source.":
      "Хтось інший дивиться цей канал на сервері. Спершу виберіть «Власне з’єднання» в Джерелах, потім джерело.",
  "Stop it and cancel the ones coming up": "Зупинити й скасувати наступні",
  "Stop weekly recording": "Зупинити щотижневий запис",
  "Stopping": "Зупиняється",
  "The server didn't take the recording.": "Сервер не прийняв запис.",
  "The server is already recording as many shows as you are allowed at that time.":
      "Сервер уже записує стільки програм, скільки вам дозволено в цей час.",
  "The server is already recording this show.":
      "Сервер уже записує цю програму.",
  "The server records {title} every week.":
      "Сервер записуватиме {title} щотижня.",
  "The server records {title}.": "Сервер запише {title}.",
  "The server's disk is full.": "Диск сервера заповнений.",
  "This Tuliprox version can only record weekly. A one-time recording needs a newer Tuliprox.":
      "Ця версія Tuliprox записує лише щотижня. Для одноразового запису потрібен новіший Tuliprox.",
  "This account may not record on the server.":
      "Цей обліковий запис не може записувати на сервері.",
  "This show has already ended or has no times in the guide.":
      "Ця програма вже закінчилась або не має часу в телегіді.",
  "Tuliprox couldn't give this channel its own connection.":
      "Tuliprox не зміг дати цьому каналу власне з’єднання.",
  "Tuliprox moved this channel to another of its sources.":
      "Tuliprox переключив цей канал на інше своє джерело.",
  "Tuliprox records it, even with this box off.":
      "Tuliprox запише це, навіть коли цей пристрій вимкнено.",
  "Unstable": "Нестабільне",
  "Uses one more provider connection":
      "Використовує ще одне з’єднання провайдера",
  "Waiting for a connection": "Очікує з’єднання",
  "Weekly": "Щотижня",
  "You have as many weekly recordings on the server as you are allowed.":
      "У вас уже стільки щотижневих записів на сервері, скільки дозволено.",
  "You're the only one watching it on the server: pick the source you want directly.":
      "Лише ви дивитеся це на сервері: виберіть потрібне джерело напряму.",
  "Your own connection": "Власне з’єднання",
  "Your recording space on the server is full.":
      "Ваше місце для записів на сервері заповнене.",
  "{n} % reliable": "{n} % надійності",
  "{title} · every {day} at {time}": "{title} · щоразу {day} о {time}",
  "{used} of {cap} used on the server": "{used} з {cap} зайнято на сервері",
  "{used} used on the server": "{used} зайнято на сервері",
  "Delete from the network folder": "Видалити з мережевої папки",
  "Gone for every device that uses this folder.":
      "Зникне на всіх пристроях, що користуються цією папкою.",
  "Delete {title} from the network folder?":
      "Видалити {title} з мережевої папки?",
  "Keep it": "Залишити",
  "Deleted from the network folder.": "Видалено з мережевої папки.",
  "Couldn't delete it from the network folder.":
      "Не вдалося видалити з мережевої папки.",
  // Hold OK on a group > Colour… (2026-11-25).
  "Orange": "Помаранчевий",
  "Purple": "Фіолетовий",
  "Pink": "Рожевий",
  "No colour": "Без кольору",
  "Colour…": "Колір…",
  "Group colour": "Колір групи",
  // Sports Trak > Find games in hidden groups (2026-11-25).
  "Find games in hidden groups": "Шукати матчі в прихованих групах",
  "Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.":
      "Канали матчів можуть братися й із прихованих груп наживо: група, прихована для порядку в ТБ, і далі дає свої матчі. Канали, приховані поодинці, залишаються поза пошуком. Ніколи в дитячому профілі. Збережено для цього глядача.",
  // Settings > Appearance > Column lines (2026-11-25).
  "White": "Білий",
  "Column lines": "Лінії колонок",
  // Column lines > Transparent (2026-11-29).
  "Transparent": "Прозорий",
  "The colour of the lines between the columns and in the guide. Just for this profile.":
      "Колір ліній між колонками та в програмі передач. Лише для цього профілю.",
  // Settings > Appearance > Guide text (2026-12-11).
  "Guide text": "Текст програми передач",
  "Theme match": "Як у темі",
  "The colour of the programme titles and channel names in the Timeline guide. Just for this profile.":
      "Колір назв передач і назв каналів у програмі передач Timeline. Лише для цього профілю.",
  // Settings > Appearance > Now playing tag (2026-12-11).
  "Now playing tag": "Мітка «Зараз грає»",
  "The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.":
      "Колір мітки «Зараз грає» на передачі каналу, що грає, у програмі передач Timeline. Лише для цього профілю.",
  "Back {seconds} s": "Назад {seconds} с",
  "Ahead {seconds} s": "Вперед {seconds} с",
  "◀ Rewind": "◀ Назад",
  "Skip buttons": "Кнопки перемотки",
  // Player > Speed (movies, episodes, recordings, catch-up).
  "Speed": "Швидкість",
  "Playback speed": "Швидкість відтворення",
  "Surround passthrough sends this sound to your receiver as it is, so the speed can't change. Turn it off in Settings > Playback to change speed.": "Наскрізне виведення surround передає цей звук на ресивер без змін, тому швидкість не змінюється. Вимкніть його в Налаштування > Відтворення, щоб змінити швидкість.",
  "How far one press of the back / ahead buttons and the remote's Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.":
      "На скільки перескакує одне натискання кнопок назад / вперед і Перемотки назад / вперед на пульті у фільмах, серіях, catch-up і призупиненому прямому ефірі. Якщо утримувати, перескакує все далі.",
  "Pause & rewind live TV": "Пауза й перемотка прямого ефіру",
  "Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don't have it. Applies from the next channel.":
      "Канали прямого ефіру зберігають останні хвилини на цьому пристрої, поки ви дивитеся, через те саме з'єднання: Пауза зупиняє зображення, а не потік, і Відтворення продовжує з місця паузи. Кнопки назад / вперед і Перемотка назад рухаються в ньому (повтор), НАЖИВО повертає до зараз. Займає пам'ять пристрою під час перегляду (близько 2 ГБ на 30 хвилин HD-каналу, видаляється при зміні каналу); якщо вільного місця мало, зберігає близько 30 секунд в оперативній пам'яті. Канали у форматі HLS (.m3u8) цього не мають. Діє з наступного каналу.",
  "The update to {version} didn't install: this device still has the version above. Try again; if it fails again, free some storage or install it with the Downloader app.":
      "Оновлення {version} не встановилося: на цьому пристрої досі версія вище. Спробуйте ще раз; якщо знову не вдасться, звільніть місце або встановіть його через застосунок Downloader.",
  "Episodes": "Епізоди",
  "Up/Down: browse · Left/Right: season · OK: play · Back: close":
      "Вгору/вниз: перегляд · Ліворуч/праворуч: сезон · OK: відтворити · «Назад»: закрити",
  "Up/Down: browse · OK: play · Back: close":
      "Вгору/вниз: перегляд · OK: відтворити · «Назад»: закрити",
  "Select more groups…": "Вибрати більше груп…",
  "Colour for {count} groups": "Колір для {count} груп",
  "Choose a colour ({count})": "Вибрати колір ({count})",
  "OK: tick · Back: cancel · Right: choose the colour":
      "OK: позначити · «Назад»: скасувати · праворуч: вибрати колір",
  "My groups": "Мої групи",
  "Skip": "Перехід",

  // Media Hub: a source that found torrent links only (no debrid service).

  // Trailers: YouTube's bot check refused this connection (a VPN).

  // Live group styles + the Favourites / History / Catch-up hold menu (2026-11-26).
  "Live styles…": "Анімовані стилі…",
  "Live styles": "Анімовані стилі",
  "Live style for {count} groups": "Анімований стиль для {count} груп",
  "Getting live styles…": "Завантаження анімованих стилів…",
  "Couldn't get the live styles. Check the connection and try again.":
      "Не вдалося отримати анімовані стилі. Перевірте з’єднання та спробуйте ще раз.",
  "Seasonal": "Сезонні",
  "Fun": "Розважальні",
  "Clear favourites…": "Очистити улюблене…",
  "Delete watched history…": "Видалити історію переглядів…",

  // Your live styles (import your own, 2026-11-27).
  "Your live styles": "Ваші анімовані стилі",
  "Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….":
      "Анімовані фони для груп, створені вами: додайте їх посиланням або з телефона, потім виберіть у Колір… > Анімовані стилі….",
  "Scan this code with your phone camera and paste a link to your style file, or the style itself — it appears here for you to check and import.":
      "Відскануйте цей код камерою телефона і вставте посилання на файл стилю або сам стиль — він з’явиться тут, щоб ви перевірили та імпортували його.",
  "1 style imported. Hold OK on a group > Colour… > Live styles… to use it.":
      "Імпортовано 1 стиль. Утримуйте OK на групі > Колір… > Анімовані стилі…, щоб застосувати його.",
  "{n} styles imported. Hold OK on a group > Colour… > Live styles… to use them.":
      "Імпортовано стилів: {n}. Утримуйте OK на групі > Колір… > Анімовані стилі…, щоб застосувати їх.",
  "{n} left out: nothing this version can draw.":
      "Пропущено: {n}. Ця версія не вміє їх намалювати.",
  "Could not download the style file ({error}).":
      "Не вдалося завантажити файл стилю ({error}).",
  "This is too big for a style file.": "Це завелике для файлу стилю.",
  "No style in it can be drawn: check the shapes and motions it uses.":
      "Жоден стиль тут не можна намалювати: перевірте форми й рухи, які він використовує.",
  "This is not a live style. Paste a link to a style file or the style itself.":
      "Це не анімований стиль. Вставте посилання на файл стилю або сам стиль.",
  "It came from a link with {n} styles: they all go (the link would bring it back).":
      "Він з посилання, де {n} стилів: зникнуть усі (посилання повернуло б його).",
  "Make your own moving backgrounds for groups and bring them in here: a link to a style file, or the style itself.":
      "Створюйте власні анімовані фони для груп і додавайте їх сюди: посилання на файл стилю або сам стиль.",
  "How to make one, with a starter file: {address}. An AI app connected to VesperTV can also make one for you.":
      "Як створити, з початковим файлом: {address}. ШІ-застосунок, під’єднаний до VesperTV, теж може створити його для вас.",
  "Link or style": "Посилання або стиль",
  "No styles of your own yet.": "Власних стилів поки немає.",
  "Your styles": "Ваші стилі",
  "OK on a style removes it.": "OK на стилі видаляє його.",
  "Your own styles…": "Власні стилі…",
  // Trakt & Simkl: an account per profile; the phone's Connect window.
  "Connected as {name} ({profiles}) — press OK for options":
      "Підключено як {name} ({profiles}) — натисніть OK, щоб побачити параметри",
  "Each profile can have its own account: connect it while that profile is in use.":
      "Кожен профіль може мати власний обліковий запис: підключіть його, коли цей профіль використовується.",
  "Use {name} ({profiles})": "Використати {name} ({profiles})",
  "Sign in with another account": "Увійти з іншим обліковим записом",
  "Profiles: {profiles}": "Профілі: {profiles}",
  "Use another account on this profile":
      "Використати інший обліковий запис у цьому профілі",
  "Every profile that uses it is disconnected: {profiles}.":
      "Буде відключено всі профілі, які його використовують: {profiles}.",
  "Copied":
      "Скопійовано",
  "Copy code":
      "Копіювати код",
  "Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.":
      "На сервері Tuliprox ще нічого немає. Утримуйте OK на каналі в ефірі й виберіть «Записати на сервері».",
  // Pause & rewind live TV on computers / iPhone / Apple TV (mpv).
  "Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.":
      "Канали прямого ефіру зберігають останні хвилини на цьому пристрої, поки ви дивитеся на весь екран, через те саме з'єднання: Пауза зупиняє зображення, а не потік, і Відтворення продовжує з місця паузи. Кнопки назад / вперед рухаються в ньому, НАЖИВО повертає до зараз; з пультом Вгору від кнопок веде до шкали часу (Ліворуч / Праворуч, потім OK). Займає пам'ять пристрою під час перегляду: копія росте, поки канал грає (близько 3 ГБ на годину HD-каналу), до {gb} ГБ на цьому пристрої, потім канал на мить відкривається знову в прямому ефірі. Видаляється при зміні каналу або зупинці. Діє з наступного каналу.",

  // Multiview presets (2026-11-28).
  "Presets": "Набори",
  "Multiview presets": "Набори Multiview",
  "Save these screens as a preset": "Зберегти ці екрани як набір",
  "No presets yet. Save the screens on show to bring them back in one step.":
      "Наборів ще немає. Збережіть показані екрани, щоб повернути їх одним кроком.",
  "Hold a preset to rename, replace or delete it":
      "Утримуйте набір, щоб перейменувати, замінити або видалити його",
  "Replace with these screens": "Замінити цими екранами",
  "Rename preset": "Перейменувати набір",
  "Preset name": "Назва набору",
  "Saved as a preset: {name}": "Збережено як набір: {name}",
  "Replace which preset?": "Який набір замінити?",
  "You can keep 5 presets. Pick the one these screens replace.":
      "Можна зберігати 5 наборів. Виберіть той, який замінять ці екрани.",
  "{n} of this preset's channels weren't found":
      "Не знайдено каналів цього набору: {n}",
  "This preset's channels weren't found": "Канали цього набору не знайдено",
  "1 screen": "1 екран",
  "{n} screens": "Екранів: {n}",
  // Search: one result per movie / show, its copies in "Choose a source".
  "Choose a source · {n} available":
      "Виберіть джерело · доступно: {n}",
  // Subtitle style (2026-11-29).
  "Subtitle style":
      "Стиль субтитрів",
  "Subtitle background":
      "Фон субтитрів",
  "Subtitle colour":
      "Колір субтитрів",
  "Subtitle font":
      "Шрифт субтитрів",
  "Black box":
      "Чорна плашка",
  "Faded box":
      "Бліда плашка",
  "Outline only":
      "Лише контур",
  "Shadow only":
      "Лише тінь",
  "Serif":
      "Із засічками",
  "Monospace":
      "Моноширинний",
  "Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player's Subtitles menu.":
      "Текстові субтитри та приховані субтитри, на цьому пристрої. Субтитри-зображення (DVB, PGS) зберігають власний вигляд. Також у меню «Субтитри» плеєра.",
  // Media Hub: Search again (Discord, 2026-11-27).
  "Search again":
      "Шукати знову",
  "Slow add-ons often answer the second time.":
      "Повільні доповнення часто відповідають з другого разу.",
  "OK: search again · Back: close":
      "OK: шукати знову · «Назад»: закрити",
  // Open by itself (Settings > Startup, 2026-11-27).
  "Open by itself":
      "Автоматичне відкриття",
  "Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.":
      "Відкриває {app}, коли пристрій вмикається, або також коли він виходить зі сну. Відкривається як завжди: «Відкривати на» і «Продовжувати останній канал» вирішують, де.",
  "When the box starts":
      "Коли пристрій вмикається",
  "After a restart or a power cut.":
      "Після перезапуску чи вимкнення світла.",
  "When the box starts or wakes up":
      "Коли пристрій вмикається чи прокидається",
  "Waking up needs the free remote buttons add-on.":
      "Для пробудження потрібен безкоштовний додаток кнопок пульта.",
  "Done: {app} opens by itself when the box starts or wakes up.":
      "Готово: {app} відкривається сам, коли пристрій вмикається чи прокидається.",
  "Done: {app} opens by itself when the box starts.":
      "Готово: {app} відкривається сам, коли пристрій вмикається.",
  "Waking up needs the add-on":
      "Для пробудження потрібен додаток",
  "Android doesn't tell a sleeping app that the box woke up. The free \"{name}\" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android's Accessibility settings.":
      "Android не повідомляє сплячому застосунку, що пристрій прокинувся. Безкоштовний додаток «{name}» це вміє: він відкриває {app}, коли пристрій прокидається чи вмикається. Установіть його, а потім увімкніть у налаштуваннях спеціальних можливостей Android.",
  "Install the add-on":
      "Установити додаток",
  "Update the add-on":
      "Оновити додаток",
  "This needs the newest \"{name}\" add-on: it opens {app} when the box wakes up or starts.":
      "Потрібна найновіша версія додатка «{name}»: він відкриває {app}, коли пристрій прокидається чи вмикається.",
  "Turn on the add-on":
      "Увімкнути додаток",
  "Turn on \"{name}\" in Android's Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.":
      "Увімкніть «{name}» у налаштуваннях спеціальних можливостей Android. Якщо Android каже, що це обмежене налаштування, спершу дозвольте обмежені налаштування в його «Про застосунок». У «Кнопки пульта» є обидва.",
  "Open Remote buttons":
      "Відкрити «Кнопки пульта»",
  "Allow Display over other apps":
      "Дозволити показ поверх інших додатків",
  "To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.":
      "Щоб відкриватися самому після перезапуску, Android має дозволити {app} показ поверх інших додатків: увімкніть це для {app} на наступному екрані. Безкоштовний додаток кнопок пульта може відкрити його замість цього.",
  "Open the setting":
      "Відкрити налаштування",
  "One more step":
      "Ще один крок",
  "This box hides Android's Display over other apps page. The free \"{name}\" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.":
      "Цей пристрій приховує сторінку Android «Показ поверх інших додатків». Безкоштовний додаток «{name}» відкриває {app} замість цього: Налаштування > Резервні копії та пристрої > Кнопки пульта.",
  // Settings > Sync > Devices on this sync (2026-11-29).
  "Devices on this sync":
      "Пристрої цієї синхронізації",
  "{used} of {max} places used. A device unused for 30 days frees its place on its own.":
      "Зайнято місць: {used} з {max}. Пристрій, що не використовувався 30 днів, сам звільняє місце.",
  "Remove one to make room for this device.":
      "Видаліть один, щоб звільнити місце для цього пристрою.",
  "A device without a name":
      "Пристрій без назви",
  "Its name shows once it has VesperTV 1.0.74 or newer.":
      "Його назва з'явиться, коли на ньому буде VesperTV 1.0.74 або новіша.",
  "Remove {name}":
      "Видалити {name}",
  "It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.":
      "Він припиняє синхронізацію, а його місце звільняється. Те, що на ньому, лишається. Щоб синхронізувати його знову, під'єднайте його новим кодом.",
  "Another device removed this one from the sync. Link it again to sync.":
      "Інший пристрій видалив цей із синхронізації. Під'єднайте його знову, щоб синхронізувати.",
  "Last synced: {time}":
      "Остання синхронізація: {time}",
  // Settings > Appearance > Look > Main tabs (2026-11-29).
  "Main tabs":
      "Головні вкладки",
  "Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile.":
      "Де розташовані головні вкладки: колонка ліворуч або пігулка вгорі (Налаштування, Оновити вміст, Vesper AI і Вихід у її «Більше»). Пігулка може лишатися видимою або ховатися, поки ви переглядаєте: «Вгору» повертає її. Лише для цього профілю.",
  "Left column":
      "Колонка ліворуч",
  "Top pill":
      "Пігулка вгорі",
  "Top pill, slides away":
      "Пігулка вгорі, ховається",
  // Group Management > Use your phone.
  "Use your phone":
      "Використати телефон",
  "Sort the groups on your phone":
      "Упорядкувати групи на телефоні",
  "Choose on your phone":
      "Вибрати на телефоні",
  "Scan the code with your phone: the playlist editor opens on these groups (Live TV, Movies and TV Shows at the top). Hide, show and move them, then press Save groups there: they change here at once.":
      "Відскануйте код телефоном: редактор плейлиста відкриється на цих групах (Live TV, Movies і TV Shows угорі). Приховуйте, показуйте й переміщуйте їх, а потім натисніть там Save groups: тут вони зміняться одразу.",
  "When you are done, press Confirm here to save the playlist and download the groups you kept.":
      "Коли закінчите, натисніть тут «Підтвердити», щоб зберегти плейлист і завантажити залишені групи.",
  "Same Wi-Fi or network as this device. The phone stays connected until you leave Group Management.":
      "Та сама Wi-Fi чи мережа, що й у цього пристрою. Телефон лишається підключеним, доки ви не вийдете з Керування групами.",
  // Settings > Faster downloads: any file that comes in slower than it plays (2026-11-29).
  "Unlimited": "Без обмежень",
  "Faster downloads: Media Hub":
      "Швидше завантаження: Media Hub",
  "Movies and episodes from your Media Hub sources load over up to 3 connections at once when one connection is slower than they play, so a slow server doesn't freeze the picture.":
      "Фільми та епізоди з ваших джерел Media Hub завантажуються через до 3 з'єднань одночасно, коли одне повільніше за відтворення, щоб повільний сервер не заморожував зображення.",
  "Your provider allows 1 connection. A second one would cut the movie, so this stays off.":
      "Ваш провайдер дозволяє 1 з'єднання. Друге обірвало б фільм, тому це лишається вимкненим.",
  "A heavy movie can take up to {n} of your provider's connections at once. If someone else uses the same account, a stream can be cut.":
      "Важкий фільм може зайняти до {n} з'єднань вашого провайдера одночасно. Якщо хтось інший користується тим самим обліковим записом, потік може обірватися.",
  "VesperTV can't see how many connections your provider allows. Only turn it on if it allows more than one.":
      "VesperTV не бачить, скільки з'єднань дозволяє ваш провайдер. Вмикайте, лише якщо він дозволяє більше одного.",
  "Stays on 1 connection: {names}.":
      "Лишається на 1 з'єднанні: {names}.",
  "Off for {names}: 1 connection":
      "Вимкнено для {names}: 1 з'єднання",
  "Faster downloads: IPTV":
      "Швидше завантаження: IPTV",
  "Big movies and episodes from your playlists load over up to 3 connections at once. Only turn it on if your provider allows more than one connection: with one, it cuts the movie.":
      "Великі фільми та епізоди з ваших плейлистів завантажуються через до 3 з'єднань одночасно. Вмикайте, лише якщо ваш провайдер дозволяє більше одного з'єднання: з одним він обриває фільм.",
  // Data pool overlay (Settings > Advanced).
  "Data pool overlay":
      "Накладка даних потоку",
  "Download speed and stream numbers in a corner":
      "Швидкість завантаження та дані потоку в куті",
  "Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.":
      "Тримає позначені нижче рядки в куті плеєра, поки грає канал, фільм або серія: як швидко постачальник насправді надсилає потік, скільки потрібно потоку, використані дані та буфер. Коли швидкість завантаження лишається нижчою, ніж потрібно потоку, вона стає бурштиновою: постачальник або з'єднання надто повільні для цього потоку, і він зупинятиметься для буферизації.",
  "Overlay corner":
      "Кут накладки",
  "Top left":
      "Угорі ліворуч",
  "Top right":
      "Угорі праворуч",
  "Bottom left":
      "Унизу ліворуч",
  "Bottom right":
      "Унизу праворуч",
  "Overlay transparency":
      "Прозорість накладки",
  "How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.":
      "Скільки зображення видно крізь тло накладки. 100 %: лише текст із тінню.",
  "Download speed":
      "Швидкість завантаження",
  "How fast the provider sends it (last 5 s)":
      "Як швидко його надсилає постачальник (останні 5 с)",
  "Bitrate":
      "Бітрейт",
  "The bitrate the stream plays at":
      "Бітрейт, з яким відтворюється потік",
  "Data used":
      "Використано даних",
  "Downloaded since the stream started":
      "Завантажено від початку потоку",
  "Seconds of video ready ahead":
      "Секунди відео, готові наперед",
  "Resolution, frame rate and codec":
      "Роздільність, частота кадрів і кодек",
  "Codec and channels":
      "Кодек і канали",
  "Frames the device could not show in time":
      "Кадри, які пристрій не встиг показати",
  "Reconnects":
      "Перепідключення",
  "Dropped connections the player opened again":
      "Обірвані з'єднання, які плеєр відкрив знову",
  "A line of the Data pool overlay.":
      "Рядок накладки даних потоку.",
  "{count} connections":
      "{count} з'єднання",
  "buffer full":
      "буфер повний",
  "(file average)":
      "(середнє файлу)",
  "(declared)":
      "(заявлено)",
  // Data pool overlay: the player's button + size.
  "Hide overlay":
      "Сховати накладку",
  "Show overlay":
      "Показати накладку",
  "While it is on, the player has a Hide overlay / Show overlay button.":
      "Поки її ввімкнено, у плеєрі є кнопка Сховати / Показати накладку.",
  "Overlay size":
      "Розмір накладки",
  "How big the overlay's text is: 100 % is the usual size.":
      "Розмір тексту накладки: 100 % — звичайний розмір.",
  "Show / hide the Data pool overlay":
      "Показати / сховати накладку даних потоку",
  // Media Hub > Movies > What's New (digital releases).
  "Movies out on digital in the last 30 days":
      "Фільми, що вийшли в цифрі за останні 30 днів",
  // What's New spotlight (Media Hub / Home).
  "TV Show":
      "Серіал",
  "New series":
      "Новий серіал",
  "New season {n}":
      "Новий сезон {n}",
  "More info":
      "Докладніше",
  "What's New on Home":
      "«Що нового» на Головній",
  "A slideshow of new movies and shows":
      "Слайд-шоу нових фільмів і серіалів",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons.":
      "Слайд-шоу «Що нового» з Media Hub угорі Головної: фільми, що щойно вийшли в цифрі (оренда, купівля чи стримінг), і серіали з новим сезоном, найпопулярніші спершу. Відтворити або Докладніше на кожному; вони грають із ваших доповнень потоків у Media Hub.",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.":
      "Слайд-шоу «Що нового» з Media Hub угорі Головної: фільми, що щойно вийшли в цифрі (оренда, купівля чи стримінг), і серіали з новим сезоном, найпопулярніші спершу. Відтворити або Докладніше на кожному; вони грають із вашого власного медіасервера.",
  // Select… > Hide + the History group switch.
  "History group":
      "Група «Історія»",
  "The TV tab's History row (the channels you watched last). Each profile has its own.":
      "Рядок «Історія» на вкладці TV (канали, які ви дивилися останніми). У кожного профілю свій.",
  "Hide History group":
      "Приховати групу «Історія»",
  "Hide these channels":
      "Приховати ці канали",
  "{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels":
      "Приховано: {count} — знайдіть їх знову в Налаштування > Менеджер плейлистів > Приховані канали",
  // Catch-up picked again in the guide: where it was left.
  "Resumed at {time}": "Продовжено з {time}",
  // Free guides by country (epgshare01).
  "Up to {count} extra guides per playlist.":
      "До {count} додаткових телегідів на плейлист.",
  "Remove this guide from the playlist? The channels it filled go back to no guide.":
      "Видалити цей телегід із плейлиста? Канали, які він заповнював, знову залишаться без телегіда.",
  "Free guides by country":
      "Безкоштовні телегіди за країною",
  "The list of free guides did not answer. Try again later.":
      "Список безкоштовних телегідів не відповідає. Спробуйте пізніше.",
  "Reading the list of free guides…":
      "Читання списку безкоштовних телегідів…",
  "Added":
      "Додано",
  "{count} channels without a guide":
      "Канали без телегіда: {count}",
  "Fill the channels that have no guide with free guides from {site}, a free site run on donations. VesperTV links your channels to their channels by name. A guide only fills the channels no earlier guide fills.":
      "Заповніть канали без телегіда безкоштовними телегідами з {site}, безкоштовного сайту, що живе на пожертви. VesperTV пов'язує ваші канали з їхніми за назвою. Телегід заповнює лише ті канали, які не заповнює жоден попередній телегід.",
  "Add the ticked guides ({count})":
      "Додати позначені телегіди ({count})",
  "Suggested for this playlist":
      "Рекомендовані для цього плейлиста",
  "Added to this playlist":
      "Додані до цього плейлиста",
  "Networks and sports":
      "Мережі та спорт",
  "Linking your channels…":
      "Пов'язування ваших каналів…",
  "Loading the programmes…":
      "Завантаження програм…",
  "Downloading the guides…":
      "Завантаження телегідів…",
  "This can take a few minutes. You can leave this page: it carries on.":
      "Це може тривати кілька хвилин. Можна покинути цю сторінку: процес триває.",
  "Adding the guides did not work: {error}":
      "Не вдалося додати телегіди: {error}",
  "No channel was linked: the names in these guides did not match your channels.":
      "Жоден канал не пов'язано: назви в цих телегідах не збігаються з вашими каналами.",
  "{count} channels now have a guide.":
      "Каналів із телегідом тепер: {count}.",
  "{count} more might be a match: link them yourself in EPG Matching (the next tab).":
      "Ще можуть підійти: {count}. Пов'яжіть їх самі в «Зіставлення EPG» (наступна вкладка).",
  "Not downloaded: {names}. They are tried again at the next guide update.":
      "Не завантажено: {names}. Повторна спроба під час наступного оновлення телегіда.",
  "An AI app wants to add {count} free guides.":
      "ШІ-застосунок хоче додати безкоштовні телегіди ({count}).",
  "An AI app wants to remove {count} free guides.":
      "ШІ-застосунок хоче видалити безкоштовні телегіди ({count}).",
  "Your provider refused this channel: too many connections on this account. Still trying to reconnect...":
      "Ваш провайдер відхилив цей канал: забагато підключень на цьому обліковому записі. Спроби перепідключення тривають...",
  "Your provider refused this channel (HTTP {code}). The account may be in use on another device, expired or blocked. Still trying to reconnect...":
      "Ваш провайдер відхилив цей канал (HTTP {code}). Обліковий запис може використовуватися на іншому пристрої, бути простроченим або заблокованим. Спроби перепідключення тривають...",
  "Your provider doesn't have this channel any more (HTTP {code}). Still trying to reconnect...":
      "Ваш провайдер більше не має цього каналу (HTTP {code}). Спроби перепідключення тривають...",
  // Speed test (2026-11-30).
  "Speed test":
      "Тест швидкості",
  "How fast your internet and your provider are":
      "Наскільки швидкі ваш інтернет і ваш провайдер",
  "Tests this device's internet, then your provider on one of your live channels. Whatever is playing stops during the test.":
      "Перевіряє інтернет цього пристрою, а потім вашого провайдера на одному з ваших каналів наживо. Те, що відтворюється, зупиниться на час тесту.",
  "See how fast this device's internet is, and how fast your provider sends one of your channels.":
      "Дізнайтеся, наскільки швидкий інтернет цього пристрою і як швидко ваш провайдер надсилає один із ваших каналів.",
  "Whatever is playing stops during the test. The internet part uses Cloudflare's free speed test: about 10 seconds, up to 300 MB on a fast line.":
      "Те, що відтворюється, зупиниться на час тесту. Для інтернету використовується безкоштовний тест швидкості Cloudflare: близько 10 секунд, до 300 МБ на швидкому з'єднанні.",
  "Start the test":
      "Почати тест",
  "Test again":
      "Перевірити ще раз",
  "Channel: {name}":
      "Канал: {name}",
  "Choose the channel to test":
      "Виберіть канал для тесту",
  "Play a live channel once to test your provider too.":
      "Увімкніть один раз канал наживо, щоб перевірити й провайдера.",
  "Testing the internet...":
      "Перевірка інтернету...",
  "Testing {name}...":
      "Перевірка: {name}...",
  "Internet":
      "Інтернет",
  "Ping {n} ms":
      "Пінг {n} мс",
  "Enough for 4K":
      "Достатньо для 4K",
  "Enough for HD, not 4K":
      "Достатньо для HD, але не для 4K",
  "Enough for SD only":
      "Достатньо лише для SD",
  "Too slow for most channels":
      "Надто повільно для більшості каналів",
  "Your provider":
      "Ваш провайдер",
  "Keeps up: this channel comes in faster than it plays.":
      "Встигає: цей канал надходить швидше, ніж відтворюється.",
  "Just keeps up: a busy moment could make it buffer.":
      "Ледве встигає: у завантажений момент може почати буферизуватися.",
  "Too slow: this channel comes in slower than it plays, so it will buffer.":
      "Надто повільно: цей канал надходить повільніше, ніж відтворюється, тож буферизуватиметься.",
  "Needs {need} Mbit/s, came in at {got} Mbit/s":
      "Потрібно {need} Мбіт/с, надходило {got} Мбіт/с",
  "Came in at {n} Mbit/s. VesperTV can't tell what this channel needs (not MPEG-TS or HLS).":
      "Надходило {n} Мбіт/с. VesperTV не може визначити, що потрібно цьому каналу (це не MPEG-TS і не HLS).",
  "Started in {s} s":
      "Почалося за {s} с",
  "The provider refused the channel (HTTP {code}). If your subscription allows one connection, make sure nothing else is playing on it.":
      "Провайдер відхилив канал (HTTP {code}). Якщо ваша підписка дозволяє одне з'єднання, переконайтеся, що через нього більше нічого не відтворюється.",
  "The provider answered but sent no picture.":
      "Провайдер відповів, але не надіслав зображення.",
  "The provider didn't answer.":
      "Провайдер не відповів.",
  "Skipped: a recording is using your provider connection.":
      "Пропущено: запис використовує з'єднання з вашим провайдером.",
  "Couldn't reach the speed test server. Check the internet connection.":
      "Не вдалося зв'язатися з сервером тесту швидкості. Перевірте з'єднання з інтернетом.",
  "All good: your internet and your provider keep up with this channel.":
      "Усе гаразд: ваш інтернет і провайдер встигають за цим каналом.",
  "Your internet is fast enough: the slow part is your provider (or the way to its server).":
      "Ваш інтернет достатньо швидкий: повільний ваш провайдер (або шлях до його сервера).",
  "Your internet is too slow for this channel.":
      "Ваш інтернет надто повільний для цього каналу.",
  "Cloudflare's speed test is pausing this connection after too many tests. Try again in {n} min.":
      "Тест швидкості Cloudflare призупинив це з'єднання після надто багатьох тестів. Спробуйте ще раз за {n} хв.",
  "Media Hub rows": "Рядки Media Hub",
  "Your categories": "Ваші категорії",
  "No trailer found for this title.":
      "Для цієї назви не знайдено трейлера.",
  "On digital {date}": "У цифрі з {date}",
  // What's New slideshow switch (Media Hub, phones too).
  "What's New slideshow":
      "Слайд-шоу «Що нового»",
  "The slideshow of new movies and shows at the top of the Media Hub's Movies and TV Shows. Off: they open on their rows.":
      "Слайд-шоу нових фільмів і серіалів угорі «Фільмів» і «Серіалів» у Media Hub. Вимкнено: вони відкриваються на своїх рядах.",
  // Sync on your own Tuliprox (Tuliprox 3.3.215+).
  "Couldn't reach your Tuliprox server ({host}). Check this device's internet connection and try again.":
      "Не вдалося зв'язатися з вашим сервером Tuliprox ({host}). Перевірте підключення цього пристрою до інтернету й спробуйте ще раз.",
  "Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV's server, or ask the server's owner to turn it on again.":
      "Ваш сервер Tuliprox ({host}) вимкнув синхронізацію Vesper для цього користувача плейлиста. Поверніть синхронізацію на сервер VesperTV або попросіть власника сервера знову її ввімкнути.",
  "Your Tuliprox server ({host}) refused the playlist's sign-in. Check the playlist's user name and password, or move the sync back to VesperTV's server.":
      "Ваш сервер Tuliprox ({host}) відхилив вхід плейлиста. Перевірте ім'я користувача й пароль плейлиста або поверніть синхронізацію на сервер VesperTV.",
  "Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV's server.":
      "На вашому сервері Tuliprox ({host}) не залишилося місця для синхронізації. Звільніть на ньому місце або поверніть синхронізацію на сервер VesperTV.",
  "Kept on VesperTV's server (up to {max} devices).":
      "Зберігається на сервері VesperTV (до {max} пристроїв).",
  "Kept on your Tuliprox server ({host}), no device limit.":
      "Зберігається на вашому сервері Tuliprox ({host}), без обмеження пристроїв.",
  "Move the sync back to VesperTV's server":
      "Повернути синхронізацію на сервер VesperTV",
  "Move the sync to your Tuliprox server":
      "Перенести синхронізацію на ваш сервер Tuliprox",
  "VesperTV's server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.":
      "Сервер VesperTV приймає до {max} пристроїв. Ваші пристрої перейдуть під час наступної синхронізації; понад {max} пристрій перестає синхронізуватися, доки не буде видалено інший.",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can't read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they're updated.":
      "Ваші пристрої перейдуть під час наступної синхронізації, без обмеження пристроїв. Усе й далі синхронізується: кожен плейлист, з Tuliprox чи ні. Ваш Tuliprox ({host}) зберігає лише запечатані дані: він не може їх прочитати. Пристрої з VesperTV 1.0.74 або старішою залишаються на старій копії, доки їх не оновлять.",
  "Where should the sync live?":
      "Де зберігати синхронізацію?",
  "Your Tuliprox server":
      "Ваш сервер Tuliprox",
  "{host} · no device limit. It stores your data sealed: it can't read it.":
      "{host} · без обмеження пристроїв. Зберігає ваші дані запечатаними: не може їх прочитати.",
  "VesperTV's server":
      "Сервер VesperTV",
  "Up to {max} devices.":
      "До {max} пристроїв.",
  "{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.":
      "Пристроїв у цій синхронізації: {used}. Ваш сервер Tuliprox не має обмеження пристроїв. Пристрій, що не використовувався 30 днів, сам вибуває.",
  // Network folder on Apple TV / iPhone (2026-12-01).
  "Watch what another device records or downloads to a shared folder":
      "Дивіться те, що інший пристрій записує або завантажує до спільної папки",
  "No folder with that name in the shared folder":
      "У спільній папці немає папки з такою назвою",
  "This computer only accepts SMB 3, which VesperTV can't use on this device yet":
      "Цей комп'ютер приймає лише SMB 3, який VesperTV поки не може використовувати на цьому пристрої",
  "Saved. Its videos show in Recordings.":
      "Збережено. Його відео показано в Записах.",
  "Watch what another VesperTV device (an Android box) records or downloads to a shared folder on a computer or NAS. Use the same folder, user name and password as on that device.":
      "Дивіться те, що інший пристрій VesperTV (приставка Android) записує або завантажує до спільної папки на комп'ютері чи NAS. Використовуйте ту саму папку, ім'я користувача й пароль, що й на тому пристрої.",
  "The user name and password stay on this device. The videos show in Recordings > On the network folder.":
      "Ім'я користувача й пароль залишаються на цьому пристрої. Відео показано в Записах > У мережевій папці.",
  "Folder inside it":
      "Папка всередині",

  // Media Hub usenet streams (UsenetStreams).
  // Data pool: Rebuffers (GitHub #32).
  "Rebuffers": "Зупинки на буферизацію",
  "Times the picture stopped to buffer on this channel, and for how long":
      "Скільки разів зображення зупинялося для буферизації на цьому каналі та як довго",
  "On this profile only ({name}). Each profile has its own switch; off on every profile frees the account's stream slot.":
      "Лише в цьому профілі ({name}). Кожен профіль має власний перемикач; вимкнений у всіх профілях, він звільняє з'єднання облікового запису.",
  "This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.":
      "Цей плейлист вимкнено для цього профілю — увімкніть його в Налаштування > Менеджер плейлистів, щоб дивитися.",
  // Settings > Appearance > Live TV > Your provider's channel numbers.
  "Your provider's channel numbers": "Номери каналів від провайдера",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote's number keys to change channel. A playlist without numbers counts its rows.":
      "Номери, які ваш провайдер або сервер (наприклад, Tuliprox чи Dispatcharr) дає своїм каналам, або ваші власні з Редактора плейлиста, у телегіді. Наберіть номер цифровими кнопками пульта, щоб перемкнути канал. Список без номерів рахує свої рядки.",
  "No channel {n}": "Немає каналу {n}",
  // Catch-up group: the day button beside the guide's search button.
  "Go to a day": "Перейти до дня",
  "{day}: pick a time": "{day}: виберіть час",
  // Radio screen (a channel with sound and no picture).
  "Radio": "Радіо",
  // Sync on a Dispatcharr (2026-12-02).
  "Couldn't reach your Dispatcharr server ({host}). Check this device's internet connection and try again.":
      "Не вдалося зв'язатися з вашим сервером Dispatcharr ({host}). Перевірте підключення цього пристрою до інтернету й спробуйте ще раз.",
  "Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV's server.":
      "Ваш сервер Dispatcharr ({host}) не має сховища даних застосунків: потрібен Dispatcharr 0.33 або новіший. Оновіть Dispatcharr або залиште синхронізацію на сервері VesperTV.",
  "Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV's server, then move it to Dispatcharr again.":
      "Ваш сервер Dispatcharr ({host}) відхилив вхід, який VesperTV зберігає для синхронізації. Поверніть синхронізацію на сервер VesperTV, а потім знову перенесіть її на Dispatcharr.",
  "Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app's data in Dispatcharr (Users, App Data), or keep the sync on VesperTV's server.":
      "У вашого користувача Dispatcharr на {host} не залишилося місця для даних застосунків (потрібно {size}, вільно {limit}). Видаліть дані іншого застосунку в Dispatcharr (Users, App Data) або залиште синхронізацію на сервері VesperTV.",
  "Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV's server. Dispatcharr's admin may be able to raise the limit.":
      "Ваша синхронізація займає {size}, а ваш сервер Dispatcharr ({host}) зберігає до {limit} для кожного застосунку. Вона залишається на сервері VesperTV. Адміністратор Dispatcharr може підняти обмеження.",
  "Move the sync to your Dispatcharr server":
      "Перенести синхронізацію на ваш сервер Dispatcharr",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can't read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV's server on its own. Devices on an older VesperTV stay on the old copy until they're updated.":
      "Ваші пристрої підуть за нею під час наступної синхронізації, без обмеження пристроїв. Усе й далі синхронізується: кожен плейлист. Ваш Dispatcharr ({host}) зберігає лише запечатані дані у своїх даних застосунків: він не може їх прочитати. Dispatcharr зберігає обмежений обсяг для кожного застосунку (128 КБ, якщо адміністратор його не підняв): якщо синхронізація перевищить його, вона сама повернеться на сервер VesperTV. Пристрої зі старішим VesperTV залишаються на старій копії, доки їх не оновлять.",
  "Kept on your Dispatcharr server ({host}), no device limit.":
      "Зберігається на вашому сервері Dispatcharr ({host}), без обмеження пристроїв.",
  "The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV's server. Your devices follow at their next sync.":
      "Синхронізація перевищила те, що ваш сервер Dispatcharr ({host}) зберігає для одного застосунку ({limit}), тож вона повернулася на сервер VesperTV. Ваші пристрої підуть за нею під час наступної синхронізації.",
  "{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.":
      "Пристроїв у цій синхронізації: {used}. Ваш сервер Dispatcharr не має обмеження пристроїв. Кожен пристрій показує, коли востаннє надіслав зміну.",
  "Your Dispatcharr server ({host}) doesn't let this device's network in (Dispatcharr's Network Access settings). Allow it there, or keep the sync on VesperTV's server.":
      "Ваш сервер Dispatcharr ({host}) не пускає мережу цього пристрою (налаштування Network Access у Dispatcharr). Дозвольте її там або залиште синхронізацію на сервері VesperTV.",
  // Settings > Playback > Live TV > Connection check (2026-12-02).
  "Connection check":
      "Перевірка з'єднань",
  "Before a live channel opens, VesperTV asks your provider how many of the account's connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.":
      "Перш ніж відкрити канал наживо, VesperTV питає вашого провайдера, скільки з'єднань облікового запису зараз використовується. Коли обліковий запис заповнений (інший телевізор, екран Multiview), той самий канал грає з іншого вашого плейлиста, а не обриває інший потік. Лише плейлисти Xtream, для каналів, які є і в іншому плейлисті. Такі канали можуть запускатися трохи довше.",
  "{full} is full ({active} of {max} in use): playing from {other}":
      "{full} заповнений ({active} з {max} використовується): грає з {other}",
  "In use now":
      "Використовується зараз",
  "{active} of {max}":
      "{active} з {max}",
  "{active} (no limit)":
      "{active} (без обмеження)",
  // Playlist selector: connections in use (2026-12-02).
  "{active} of {max} connections in use":
      "{active} з {max} з'єднань використовується",
  "{active} connections in use (no limit)":
      "{active} з'єднань використовується (без обмеження)",
  // Search: Row / List per category (2026-12-02).
  "Row": "Ряд",
  "List": "Список",
  "Grid": "Сітка",
  "Showing {shown} of {total}: type more to narrow it down": "Показано {shown} з {total}: введіть більше, щоб звузити",
  // Apple TV / App Store builds: What's New + channel numbers help (2026-12-02).
  "New digital releases of movies and shows in the Media Hub. They play from your own media server.":
      "Нові цифрові релізи фільмів і серіалів у Media Hub. Вони грають із вашого власного медіасервера.",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.":
      "Номери, які ваш провайдер або сервер (наприклад, Tuliprox чи Dispatcharr) дає своїм каналам, або ваші власні з Редактора плейлиста, у телегіді. Список без номерів рахує свої рядки.",
  // Settings > Playback > Player app, Open in external player (2026-12-03).
  "Player app": "Застосунок-програвач",
  "The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android's list. Once one is chosen, the player's options row has an External player button.":
      "Застосунок, який відкриває потоки через Відкрити в зовнішньому програвачі (утримуйте OK на каналі, фільмі чи епізоді): той, що на цьому пристрої відкриває відеопосилання (встановіть VLC, MX Player..., щоб побачити його тут), або Питати щоразу для списку Android. Щойно його вибрано, у рядку параметрів програвача є кнопка Зовнішній програвач.",
  "Ask each time": "Питати щоразу",
  "Not set": "Не вибрано",
  "Open in the external player automatically":
      "Автоматично відкривати в зовнішньому програвачі",
  "Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player's External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV's player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV's own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don't work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.":
      "Вимк.: у застосунку-програвачі відкриваються лише вибрані вами потоки (Відкрити в зовнішньому програвачі, утримуючи OK, або кнопка Зовнішній програвач у програвачі). Ефір, Фільми та епізоди чи Усе: вони відкриваються там самі замість програвача VesperTV. Попередній перегляд у телепрограмі, міні-програвач на Головній, мультиперегляд, трейлери, записи й захищені (DRM) канали й далі грають тут. Власні функції VesperTV (пауза ефіру, керування архівом, мультиперегляд, запис, Джерела, накладка даних потоку) не працюють в іншому застосунку. Фільми й епізоди продовжуються з місця, де ви зупинилися, коли застосунок повідомляє про це VesperTV.",
  "Movies & episodes": "Фільми та епізоди",
  "Open in external player": "Відкрити в зовнішньому програвачі",
  "Open in {app}": "Відкрити в {app}",
  "Open in another player…": "Відкрити в іншому програвачі…",
  "Play in external player": "Відтворити в зовнішньому програвачі",
  "VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC's Settings > Audio.":
      "VLC: щоб зберігати місце, де ви зупинилися, VLC потрібен доступ до сховища (Налаштування Android > Застосунки > VLC > Дозволи). Немає звуку? Увімкніть цифровий аудіовихід (passthrough) у Налаштуваннях VLC > Аудіо.",
  "VesperTV couldn't see where VLC stopped. To keep your place, allow VLC's storage access (Android Settings > Apps > VLC > Permissions).":
      "VesperTV не зміг побачити, де зупинився VLC. Щоб зберігати місце, де ви зупинилися, дозвольте VLC доступ до сховища (Налаштування Android > Застосунки > VLC > Дозволи).",
  "External player": "Зовнішній програвач",
  "This channel keeps starting over at your provider.":
      "Цей канал у вашого провайдера постійно починається знову.",
  "This channel keeps starting over at your provider. Try another source.":
      "Цей канал у вашого провайдера постійно починається знову. Спробуйте інше джерело.",
  "{app} is not installed any more. Playing in VesperTV.":
      "{app} більше не встановлено. Відтворення у VesperTV.",
  "{app} can't open this link. Playing in VesperTV.":
      "{app} не може відкрити це посилання. Відтворення у VesperTV.",
  "No other app can play this. Playing in VesperTV.":
      "Жоден інший застосунок не може це відтворити. Відтворення у VesperTV.",
  "Play with": "Відтворити за допомогою",
  // Settings > Appearance > Look > Frosted tab bar (phones, 2026-12-03).
  "Frosted tab bar": "Матова панель вкладок",
  "The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.":
      "Панелі вкладок унизу екрана (головні вкладки, Media Hub) стають прозорим матовим склом: сторінка прокручується під ними, розмита. Лише для цього профілю.",
  // Settings > Playback > Video player (AetherEngine, iOS / tvOS 18+).
  "Video player": "Відеоплеєр",
  "Automatic: full screen goes on with mpv, on the preview's own stream, and uses AetherEngine (through Apple's own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can't open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie.":
      "Автоматично: повний екран продовжує грати в mpv, на тому самому потоці, що й попередній перегляд, і використовує AetherEngine (через власний відеоплеєр Apple) для Dolby Vision і HDR, щоб телевізор перейшов у режим HDR, а також для звуку Dolby Atmos або TrueHD, про який повідомляють теги чи назва, щоб Atmos із висотою доходив до ресивера. Канал чи фільм, що хоч раз так грав, одразу відкривається в AetherEngine. Потік, який AetherEngine не може відкрити, грає в mpv. AetherEngine: кожен повний екран, без перемикання на mpv (також Atmos, про який нічого не повідомлено). mpv: плеєр, який VesperTV мав завжди. Попередній перегляд, мініплеєр і Multiview завжди використовують mpv. Діє з наступного каналу або фільму.",
  "Stream info in Multiview":
      "Дані потоку в Мультиперегляді",
  "Every Multiview screen shows the lines ticked below for its own stream. Multiview's top bar and each screen's OK menu have a Stream info button that turns it on and off.":
      "Кожен екран Мультиперегляду показує позначені нижче рядки для власного потоку. Верхня панель Мультиперегляду і меню OK кожного екрана мають кнопку Дані потоку, що вмикає й вимикає це.",
  "Show stream info":
      "Показати дані потоку",
  "Hide stream info":
      "Сховати дані потоку",
  // V-Musik (2026-12-04).
  "Play next":
      "Відтворити наступним",
  "Add to queue":
      "Додати до черги",
  "Start radio":
      "Увімкнути радіо",
  "Remove from Liked songs":
      "Прибрати з улюблених пісень",
  "Like":
      "Подобається",
  "Add to playlist…":
      "Додати до плейлиста…",
  "Go to album":
      "Перейти до альбому",
  "Go to artist":
      "Перейти до виконавця",
  "Remove from queue":
      "Прибрати з черги",
  "Remove from this playlist":
      "Прибрати з цього плейлиста",
  "{title} plays next":
      "«{title}» гратиме наступним",
  "Added to the queue":
      "Додано до черги",
  "{title} radio":
      "Радіо: {title}",
  "Add to playlist":
      "Додати до плейлиста",
  "New playlist…":
      "Новий плейлист…",
  "New playlist":
      "Новий плейлист",
  "Added to {name}":
      "Додано до: {name}",
  "Send the link from your phone":
      "Надіслати посилання з телефона",
  "Type the link":
      "Ввести посилання",
  "Reading the playlist…":
      "Читання плейлиста…",
  "Finding songs: {done} of {total}":
      "Пошук пісень: {done} з {total}",
  "{name}: {found} of {total} songs found":
      "{name}: знайдено {found} з {total} пісень",
  "Playing from":
      "Відтворення з",
  "Shuffle":
      "Перемішати",
  "Repeat":
      "Повтор",
  "Repeat all":
      "Повторювати все",
  "Repeat this song":
      "Повторювати цю пісню",
  "Now playing":
      "Зараз грає",
  "Lyrics":
      "Текст",
  "Up next":
      "Далі",
  "Sound":
      "Звук",
  "No lyrics for this song.":
      "Немає тексту для цієї пісні.",
  "Stops in {minutes} min":
      "Зупиниться через {minutes} хв",
  "Same loudness for every song":
      "Однакова гучність усіх пісень",
  "Keep playing similar songs":
      "Далі грати схожі пісні",
  "When an album or playlist ends, a radio of its last song carries on.":
      "Коли альбом чи плейлист закінчується, далі грає радіо його останньої пісні.",
  "Stops at the end of this song":
      "Зупиниться в кінці цієї пісні",
  "Stop the music":
      "Зупинити музику",
  "{minutes} minutes":
      "{minutes} хвилин",
  "End of this song":
      "Кінець цієї пісні",
  "Album":
      "Альбом",
  "Artist":
      "Виконавець",
  "Length {time}":
      "Тривалість {time}",
  "Liked songs":
      "Улюблені пісні",
  "{name} mix":
      "Мікс: {name}",
  "Removed from your library":
      "Прибрано з вашої бібліотеки",
  "Saved to your library":
      "Збережено у вашій бібліотеці",
  "Rename playlist":
      "Перейменувати плейлист",
  "Clear history?":
      "Очистити історію?",
  "Quick picks start over from what you play next.":
      "Швидкий вибір почнеться знову з того, що ви слухатимете далі.",
  "Clear history":
      "Очистити історію",
  "Songs you like show here. Hold OK on a song (or press and hold it) and pick Like.":
      "Пісні, які вам подобаються, з’являються тут. Утримуйте OK на пісні (або натисніть і утримуйте її) та виберіть «Подобається».",
  "Songs you play show here.":
      "Пісні, які ви слухаєте, з’являються тут.",
  "Add songs with Add to playlist… in a song's menu (hold OK on it, or press and hold it).":
      "Додавайте пісні через «Додати до плейлиста…» в меню пісні (утримуйте на ній OK або натисніть і утримуйте).",
  "{n} song": "{n} пісня",
  "{n} songs": "{n} пісень",
  "{n} songs#few": "{n} пісні",
  "{n} songs#one": "{n} пісня",
  "Top songs":
      "Найкращі пісні",
  "Mix":
      "Мікс",
  "All songs":
      "Усі пісні",
  "Saved":
      "Збережено",
  "Library":
      "Бібліотека",
  "Songs, albums, artists":
      "Пісні, альбоми, виконавці",
  "Top results":
      "Найкращі результати",
  "Top result":
      "Найкращий результат",
  "Songs":
      "Пісні",
  "Albums":
      "Альбоми",
  "Artists":
      "Виконавці",
  "Videos":
      "Відео",
  "Nothing found for \"{query}\".":
      "Нічого не знайдено для «{query}».",
  "{artist} station":
      "Станція: {artist}",
  "Starting {name}…":
      "Запуск: {name}…",
  "Play a few songs: your quick picks are made from what you listen to.":
      "Послухайте кілька пісень: швидкий вибір складається з того, що ви слухаєте.",
  "Quick picks":
      "Швидкий вибір",
  "Based on what you play":
      "За тим, що ви слухаєте",
  "Listen again":
      "Послухати знову",
  "Your stations":
      "Ваші станції",
  "Station":
      "Станція",
  "Forgotten favourites":
      "Забуті улюблені",
  "Stations of the artists you play most show here. Or pick a mood below.":
      "Тут з’являються станції виконавців, яких ви слухаєте найбільше. Або виберіть настрій нижче.",
  "Song radios":
      "Радіо пісень",
  "From songs you played":
      "З пісень, які ви слухали",
  "Moods & genres":
      "Настрої та жанри",
  "Your music":
      "Ваша музика",
  "Your playlists":
      "Ваші плейлисти",
  "Saved albums":
      "Збережені альбоми",
  "Saved playlists":
      "Збережені плейлисти",
  "Couldn't play {title}.":
      "Не вдалося відтворити «{title}».",
  "3 songs in a row couldn't play, so the music is paused. Check the connection, then press Play.":
      "Не вдалося відтворити 3 пісні поспіль, тому музику призупинено. Перевірте з’єднання й натисніть «Відтворити».",
  "Hide V-Musik":
      "Сховати V-Musik",
  "Hides V-Musik (music).":
      "Ховає V-Musik (музику).",
  // V-Musik (2026-12-04).
  // V-Musik (2026-12-04).
  "About":
      "Про виконавця",
  "MORE":
      "БІЛЬШЕ",
  "LESS":
      "МЕНШЕ",
  "For you":
      "Для вас",
  "Search your library":
      "Пошук у вашій бібліотеці",
  "Artists you follow":
      "Виконавці, за якими ви стежите",
  // Player > Sleep timer; Settings > TV guide (EPG) > Guide times.
  "Sleep timer": "Таймер сну",
  "Timer off": "Вимкнено",
  "{n} minutes": "{n} хвилин",
  "End of this programme ({time})": "Кінець цієї передачі ({time})",
  "Sleep": "Сон",
  "Sleep · {n} min": "Сон · {n} хв",
  "Still watching?": "Ще дивитеся?",
  "The sleep timer stops playback in a minute.":
      "Таймер сну зупинить відтворення за хвилину.",
  "Keep watching ({n} more minutes)": "Дивитися далі (ще {n} хвилин)",
  "Stop now": "Зупинити зараз",
  "Guide time": "Час програми",
  "Guide times": "Час програм",
  "If every programme of a guide starts too early or too late, move that guide's times here.":
      "Якщо всі передачі програми починаються зарано або запізно, змістіть тут її час.",
  "Guide time saved. Updating the guide…":
      "Час програми збережено. Оновлення програми…",
  "Guide's own times": "Власний час програми",
  "{h} h": "{h} год",
  // Hold OK on a group > Lock with PIN (groups locked with the parental PIN).
  "Lock again now": "Заблокувати знову зараз",
  "Remove the PIN lock": "Зняти блокування PIN-кодом",
  "The PIN lock is off for {group}.": "Блокування PIN-кодом для {group} знято.",
  "{group} is locked with the PIN. Its channels show again once the PIN opens it.":
      "{group} заблоковано PIN-кодом. Її канали знову з’являться, коли PIN-код її відкриє.",
  "This group is locked with the PIN.": "Цю групу заблоковано PIN-кодом.",
  "Select the group to enter the PIN.": "Виберіть групу, щоб ввести PIN-код.",
  "Locked with the PIN": "Заблоковано PIN-кодом",
  "This channel is in a group locked with the PIN. Open the group with the PIN to watch it.":
      "Цей канал належить до групи, заблокованої PIN-кодом. Відкрийте групу PIN-кодом, щоб його дивитися.",
  "Groups opened with the PIN lock again at the same time.":
      "Групи, відкриті PIN-кодом, блокуються знову в той самий час.",
  // Sports Trak > a finished game > Highlights.
  "Highlights": "Огляди",
  "Condensed game": "Стислий матч",
  "Recap": "Підсумок",
  "Goal": "Гол",
  "Looking for highlights…": "Пошук оглядів…",
  "No highlights yet. The leagues usually post them within a few hours after the game.":
      "Оглядів ще немає. Ліги зазвичай публікують їх протягом кількох годин після матчу.",
  "This video could not be opened.": "Не вдалося відкрити це відео.",
  // Settings > Playlist Manager > a playlist > DNS.
  "DNS": "DNS",
  "System": "Система",
  "DNS for this provider": "DNS для цього провайдера",
  "System: your internet provider's DNS, and Cloudflare / Google when it can't find this provider. Cloudflare or Google: always theirs, for a provider your internet provider blocks. For this provider's lists, guides and channels, on this device only. Applies from the next channel.":
      "Система: DNS вашого інтернет-провайдера, а коли він не знаходить цього провайдера, Cloudflare / Google. Cloudflare або Google: завжди їхній, для провайдера, якого блокує ваш інтернет-провайдер. Для списків, програм і каналів цього провайдера, лише на цьому пристрої. Діє з наступного каналу.",
  // Settings > Playlist Manager > a playlist > User agent (2026-12-07).
  "User agent": "Агент користувача",
  "User agent for this provider": "Агент користувача для цього провайдера",
  "Sends: {agent}": "Надсилає: {agent}",
  "Edit…": "Змінити…",
  "What this playlist's list, guide and channels tell the provider they are. Some providers only play, or only play without ads, in apps they know. A channel's own user agent from the playlist still wins. Applies from the next channel.":
      "Ким список, гід і канали цього плейлиста представляються провайдеру. Деякі провайдери відтворюють, або відтворюють без реклами, лише в застосунках, які знають. Власний агент користувача каналу з плейлиста й надалі має перевагу. Діє з наступного каналу.",
  "Logos only": "Лише логотипи",
  "The guide shows each channel's logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name.":
      "Телегід показує логотип кожного каналу без назви, більшим, у вужчій колонці, що лишає більше місця для передач. Канал без логотипа зберігає свою назву.",
  // Settings > Appearance > Live TV > Channel name width; Release notes.
  "Channel name width": "Ширина назв каналів",
  "How wide the Timeline's channel column is. Wider fits long channel names; the programmes get less room.":
      "Наскільки широка колонка каналів на Шкалі часу. Ширша вміщує довгі назви каналів; програмам лишається менше місця.",
  "Wide": "Широка",
  "Wider": "Ширша",
  "Up: read all the notes": "Вгору: прочитати всі нотатки",
  "Release notes": "Нотатки до випуску",
  "What changed in each version": "Що змінилося в кожній версії",
  "Test build {version}": "Тестова збірка {version}",
  "Installed": "Встановлено",
  "No release notes found.": "Нотаток до випуску не знайдено.",
  // WireGuard per playlist (2026-12-04).
  "A key in the WireGuard file is not valid.":
      "Ключ у файлі WireGuard недійсний.",
  "A playlist through a WireGuard tunnel (VPN), on this device only":
      "Плейлист через тунель WireGuard (VPN), лише на цьому пристрої",
  "Connected: the WireGuard server answers.":
      "Підключено: сервер WireGuard відповідає.",
  "Couldn't download the WireGuard file ({error}).":
      "Не вдалося завантажити файл WireGuard ({error}).",
  "Couldn't find the WireGuard server's address.":
      "Не вдалося знайти адресу сервера WireGuard.",
  "Couldn't read this file.":
      "Не вдалося прочитати цей файл.",
  "No WireGuard tunnels on this device yet.":
      "На цьому пристрої ще немає тунелів WireGuard.",
  "No playlist uses it yet":
      "Жоден плейлист його ще не використовує",
  "OK on a tunnel: test, rename or remove it. A playlist picks its tunnel in Settings > Playlist Manager.":
      "OK на тунелі: перевірити, перейменувати або видалити. Плейлист вибирає свій тунель у Налаштування > Менеджер плейлистів.",
  "Pick a file":
      "Вибрати файл",
  "Play without WireGuard":
      "Дивитися без WireGuard",
  "Play without WireGuard?":
      "Дивитися без WireGuard?",
  "Keep the V-Musik server reachable":
      "Залишити сервер V-Musik доступним",
  "This box turns its network off in standby, so phones and Apple TVs can't reach the V-Musik server then. To keep it on, choose Increased energy in the box's energy modes.":
      "Цей бокс вимикає мережу в режимі очікування, тому телефони й Apple TV тоді не можуть підключитися до сервера V-Musik. Щоб мережа лишалася ввімкненою, виберіть «Підвищена енергія» в режимах енергії бокса.",
  "A Fire TV can stop answering while it sleeps, so phones and Apple TVs may lose the V-Musik server until it wakes up.":
      "Fire TV може перестати відповідати, коли «спить», тому телефони й Apple TV можуть втратити сервер V-Musik, доки він не прокинеться.",
  "Open energy modes":
      "Відкрити режими енергії",
  "Send a playlist's lists, guides and channels through a WireGuard tunnel: the .conf file from your VPN provider or your own WireGuard server. Nothing else on this device goes through it, and no VPN permission is asked. Kept on this device only: import it on each device.":
      "Пропускайте завантаження, телепрограми та канали плейлиста через тунель WireGuard: файл .conf від вашого VPN-провайдера або з вашого власного сервера WireGuard. Ніщо інше на цьому пристрої через нього не йде, і дозвіл VPN не потрібен. Зберігається лише на цьому пристрої: імпортуйте його на кожному пристрої.",
  "Test the tunnel":
      "Перевірити тунель",
  "The WireGuard file has no Address.":
      "У файлі WireGuard немає Address.",
  "The WireGuard file has no AllowedIPs.":
      "У файлі WireGuard немає AllowedIPs.",
  "The WireGuard file has no [Peer] with an Endpoint.":
      "У файлі WireGuard немає [Peer] з Endpoint.",
  "The WireGuard file's Endpoint should look like server:51820.":
      "Endpoint у файлі WireGuard має виглядати як server:51820.",
  "The WireGuard server didn't answer: check the file and this device's internet.":
      "Сервер WireGuard не відповів: перевірте файл та інтернет цього пристрою.",
  "The WireGuard tunnel didn't start: {reason}":
      "Тунель WireGuard не запустився: {reason}",
  "The WireGuard tunnel stopped.":
      "Тунель WireGuard зупинився.",
  "The tunnel is up, but this playlist's server didn't answer through it.":
      "Тунель працює, але сервер цього плейлиста не відповів через нього.",
  "This is not a WireGuard file: it has no [Interface] with a PrivateKey.":
      "Це не файл WireGuard: у ньому немає [Interface] з PrivateKey.",
  "This playlist's lists, guides and channels go through the tunnel, on this device only; its DNS is the tunnel's. Applies from the next channel.":
      "Завантаження, телепрограми та канали цього плейлиста йдуть через тунель, лише на цьому пристрої; його DNS — DNS тунелю. Діє з наступного каналу.",
  "Used by {names}":
      "Використовують: {names}",
  "WireGuard":
      "WireGuard",
  "WireGuard file or a link to it":
      "Файл WireGuard або посилання на нього",
  "WireGuard isn't in this build of VesperTV.":
      "WireGuard немає в цій збірці VesperTV.",
  "WireGuard tunnel":
      "Тунель WireGuard",
  "WireGuard tunnels…":
      "Тунелі WireGuard…",
  "Without it, this channel connects straight to the provider and your internet provider can see it. VesperTV asks again once the tunnel answers.":
      "Без нього цей канал підключається безпосередньо до провайдера, і ваш інтернет-провайдер може це бачити. VesperTV запитає знову, щойно тунель відповість.",
  "Your tunnels":
      "Ваші тунелі",
  "{name} imported. Pick it for a playlist in Playlist Manager.":
      "{name} імпортовано. Виберіть його для плейлиста в Менеджері плейлистів.",
  "{n} playlists use it: they go back to their usual connection.":
      "Його використовують плейлисти: {n}. Вони повертаються до звичайного з'єднання.",
  "No tunnel":
      "Без тунелю",
  "Scan this code with your phone camera on the same Wi-Fi, then paste or pick the WireGuard file there. It comes straight to this TV over your Wi-Fi, for you to check and import.":
      "Відскануйте цей код камерою телефона в тій самій мережі Wi-Fi, а потім вставте або виберіть там файл WireGuard. Він надійде через ваш Wi-Fi прямо на цей телевізор, щоб ви перевірили та імпортували його.",
  // V-Musik settings: the YouTube Music account, merged bars (2026-12-05).
  "Google didn't sign you in. Try again.":
      "Google не виконав вхід. Спробуйте ще раз.",
  "Signed in as {name}.":
      "Ви увійшли як {name}.",
  "This device has no Wi-Fi address, so a phone can't reach it.":
      "Цей пристрій не має адреси Wi-Fi, тому телефон не може до нього підключитися.",
  "V-Musik settings":
      "Налаштування V-Musik",
  "Merge the bars when scrolling":
      "Об'єднувати панелі під час прокручування",
  "Like Square: scrolled down, the player and the tabs become one bar. Its Home button brings the tabs back; the top of the page shows both again.":
      "Як у Square: під час прокручування вниз плеєр і вкладки стають однією панеллю. Її кнопка Головна повертає вкладки; угорі сторінки знову видно обидві.",
  "Scan this with an Android phone that has VesperTV, on the same Wi-Fi as this TV. Sign in to Google there: the sign-in comes straight here.":
      "Скануйте це телефоном Android, на якому є VesperTV, у тій самій мережі Wi-Fi, що й цей телевізор. Увійдіть там у Google: вхід надійде прямо сюди.",
  "On an iPhone, use Sign in on this TV.":
      "На iPhone скористайтеся кнопкою Увійти на цьому телевізорі.",
  "The sign-in stays on this device, for this profile only. It never goes into sync, backups, Transfer or Send log, and never to VesperTV.":
      "Вхід залишається на цьому пристрої, лише для цього профілю. Він ніколи не потрапляє в синхронізацію, резервні копії, Перенесення чи Надіслати журнал і ніколи не надсилається до VesperTV.",
  "Sign out":
      "Вийти",
  "Sign in on this TV":
      "Увійти на цьому телевізорі",
  "Sign in with Google":
      "Увійти через Google",
  "The TV didn't take it. Open Use your phone on the TV again and scan its new QR.":
      "Телевізор не прийняв це. Знову відкрийте Використати телефон на телевізорі та скануйте його новий QR.",
  "Couldn't reach {tv}. Is this phone on the same Wi-Fi?":
      "Не вдалося зв'язатися з {tv}. Цей телефон у тій самій мережі Wi-Fi?",
  "Done: {name} is signed in on {tv}.":
      "Готово: вхід для {name} виконано на {tv}.",
  "Your Google sign-in goes straight to the TV over your Wi-Fi. This phone keeps nothing.":
      "Ваш вхід у Google надходить прямо на телевізор через ваш Wi-Fi. Цей телефон нічого не зберігає.",
  "This device can't show Google's sign-in page.":
      "Цей пристрій не може показати сторінку входу Google.",
  "Sending to {tv}…":
      "Надсилання на {tv}…",
  "Open VesperTV on this phone and sign in with Google there. The sign-in goes straight to the TV over your Wi-Fi.":
      "Відкрийте VesperTV на цьому телефоні та увійдіть там у Google. Вхід надходить прямо на телевізор через ваш Wi-Fi.",
  "Open VesperTV":
      "Відкрити VesperTV",
  "VesperTV isn't on this phone. Install it, or use Sign in on this TV.":
      "VesperTV немає на цьому телефоні. Установіть його або скористайтеся кнопкою Увійти на цьому телевізорі.",
  // Startup > Open on: V-Musik (2026-12-05).
  "No channel plays at start: music and live TV never play together.":
      "Під час запуску канал не вмикається: музика й ефір ніколи не грають одночасно.",
  // V-Musik: Import from Spotify, Open VesperTV on V-Musik (2026-12-05).
  "Open VesperTV on V-Musik":
      "Відкривати VesperTV у V-Musik",
  "This device only (never synced). No channel plays at start.":
      "Лише цей пристрій (ніколи не синхронізується). Під час запуску жоден канал не відтворюється.",
  "One playlist or album":
      "Один плейлист або альбом",
  "A public playlist's or album's link.":
      "Посилання на публічний плейлист або альбом.",
  "This device can't open a file picker.":
      "Цей пристрій не може відкрити вибір файлу.",
  "2. Bring the file here":
      "2. Принесіть файл сюди",
  "Send it from my phone":
      "Надіслати з мого телефону",
  "Choose the file":
      "Вибрати файл",
  "In the file:":
      "У файлі:",
  "Liked Songs ({n})":
      "Улюблені пісні ({n})",
  "Playlists ({n})":
      "Плейлисти ({n})",
  "Saved albums ({n})":
      "Збережені альбоми ({n})",
  "Artists you follow ({n})":
      "Виконавці, на яких ви підписані ({n})",
  "Finding your albums and artists: {n} of {total}":
      "Пошук ваших альбомів і виконавців: {n} з {total}",
  "Saving to your library…":
      "Збереження у вашій бібліотеці…",
  "You can leave this page: it carries on while VesperTV is open.":
      "Ви можете залишити цю сторінку: імпорт триває, поки VesperTV відкритий.",
  "Stop (nothing is added)":
      "Стоп (нічого не буде додано)",
  "Added: {liked} liked songs, {playlists} playlists, {saved} albums and artists.":
      "Додано: {liked} улюблених пісень, {playlists} плейлистів, {saved} альбомів і виконавців.",
  "Import another file":
      "Імпортувати інший файл",
  "…and {n} more.":
      "…і ще {n}.",
  "3. Open Library":
      "3. Відкрийте Бібліотеку",
  "Sending…":
      "Надсилання…",
  "Sent. Carry on on the TV.":
      "Надіслано. Продовжуйте на телевізорі.",
  "It didn't arrive. Is this phone on the same Wi-Fi?":
      "Не дійшло. Цей телефон у тій самій мережі Wi-Fi?",
  // Settings > Appearance > Tabs > Favourites (2026-12-05).
  "Adds a tab with your favourite movies and shows.":
      "Додає вкладку з улюбленими фільмами й серіалами.",
  "Favourites tab": "Вкладка «Улюблене»",
  // Sports Trak > Highlights page (2026-12-05).
  "Last 3 days": "Останні 3 дні",
  "Last 7 days": "Останні 7 днів",
  "Last 30 days": "Останні 30 днів",
  "This season": "Цей сезон",
  "Team": "Команда",
  "All teams": "Усі команди",
  "No finished games on these days.": "Немає завершених матчів у ці дні.",
  "1 video": "1 відео",
  "{n} videos": "{n} відео",
  "No videos yet": "Відео ще немає",
  "OK: the videos": "OK: відео",
  "OK: the videos · Hold OK: the game menu": "OK: відео · Утримувати OK: меню матчу",
  "An AI app wants to make the V-Musik playlist \"{name}\" with {count} songs.":
      "Застосунок ШІ хоче створити плейлист V-Musik «{name}» із {count} пісень.",
  "An AI app wants to add {count} songs to the V-Musik playlist \"{name}\".":
      "Застосунок ШІ хоче додати {count} пісень до плейлиста V-Musik «{name}».",
  "An AI app wants to save {count} albums and artists to your V-Musik library.":
      "Застосунок ШІ хоче зберегти {count} альбомів і виконавців у вашій Бібліотеці V-Musik.",
  "An AI app wants to remove {count} albums and artists from your V-Musik library.":
      "Застосунок ШІ хоче видалити {count} альбомів і виконавців з вашої Бібліотеки V-Musik.",
  "Optional: your own Quick picks, playlists and library":
      "Необов’язково: ваш Швидкий вибір, плейлисти та бібліотека",
  "Sound, equalizer and what plays next":
      "Звук, еквалайзер і що грає далі",
  "Glass, the bars and Now playing":
      "Скло, панелі та Зараз грає",
  "What V-Musik keeps, and cleaning up":
      "Що зберігає V-Musik і очищення",
  "App":
      "Застосунок",
  "Startup and language":
      "Запуск і мова",
  "Equalizer, output and quality":
      "Еквалайзер, вивід і якість",
  "Listening":
      "Прослуховування",
  "What plays when a list ends":
      "Що грає, коли список закінчується",
  "What VesperTV opens on":
      "З чого починається VesperTV",
  "V-Musik speaks VesperTV's language ({language}). Change it in VesperTV's Settings.":
      "V-Musik використовує мову VesperTV ({language}). Змініть її в налаштуваннях VesperTV.",
  "Glass":
      "Скло",
  "The mini player and the tab bar":
      "Мініпрогравач і панель вкладок",
  "Frost":
      "Матовість",
  "See-through: the page shows through, blurred. Off: solid glass, lighter on the phone.":
      "Прозоре: сторінка видно крізь скло, розмито. Вимкнено: суцільне скло, легше для телефону.",
  "Frost amount":
      "Рівень матовості",
  "Tint":
      "Відтінок",
  "Light along the edge":
      "Світло по краю",
  "A bright rim and a sheen on the glass.":
      "Яскравий обідок і відблиск на склі.",
  "Back to the first look":
      "Повернути початковий вигляд",
  "Bars":
      "Панелі",
  "The mini player and the tabs while scrolling":
      "Мініпрогравач і вкладки під час прокручування",
  "The background behind the song":
      "Тло за піснею",
  "Background":
      "Тло",
  "The cover's colours":
      "Кольори обкладинки",
  "Lighter":
      "Світліше",
  "Black":
      "Чорний",
  "Covers cleared. They download again when they show.":
      "Обкладинки очищено. Вони завантажаться знову, коли знадобляться.",
  "Clear listening history?":
      "Очистити історію прослуховування?",
  "Quick picks start over from what you play next. Your liked songs and playlists stay.":
      "Швидкий вибір почнеться заново з того, що ви слухатимете далі. Улюблені пісні й плейлисти залишаться.",
  "Listening history cleared.":
      "Історію прослуховування очищено.",
  "Covers":
      "Обкладинки",
  "Library: {liked} liked songs, {playlists} playlists":
      "Бібліотека: {liked} улюблених пісень, {playlists} плейлистів",
  "Listening history: {n} plays":
      "Історія прослуховування: {n} відтворень",
  "Queue":
      "Черга",
  "Cleaning up":
      "Очищення",
  "Covers and listening history":
      "Обкладинки та історія прослуховування",
  "Clear covers":
      "Очистити обкладинки",
  "They download again when they show.":
      "Вони завантажаться знову, коли знадобляться.",
  "Clear listening history":
      "Очистити історію прослуховування",
  "Quick picks start over. Your library stays.":
      "Швидкий вибір почнеться заново. Бібліотека залишиться.",
  "One per line: English":
      "uk",
  "Equalizer":
      "Еквалайзер",
  "Turned off":
      "Вимкнено",
  "Custom":
      "Власний",
  "Preamp":
      "Підсил.",
  "Reset to flat":
      "Скинути до нуля",
  "Save as preset":
      "Зберегти як набір",
  "Saved as {name}":
      "Збережено як {name}",
  "Delete preset":
      "Видалити набір",
  "Delete the preset {name}?":
      "Видалити набір {name}?",
  "Touch and drag the bands":
      "Торкніться й перетягуйте смуги",
  "Left / Right picks a band, Up / Down moves it":
      "Вліво / вправо: вибір смуги, вгору / вниз: її рівень",
  "Flat":
      "Рівний",
  "Bass boost":
      "Посилення басів",
  "Bass reducer":
      "Зменшення басів",
  "Treble boost":
      "Посилення високих",
  "Treble reducer":
      "Зменшення високих",
  "Vocal":
      "Вокал",
  "Spoken word":
      "Мовлення",
  "Loudness":
      "Тонкомпенсація",
  "Rock":
      "Рок",
  "Pop":
      "Поп",
  "Hip-hop":
      "Хіп-хоп",
  "Electronic":
      "Електронна",
  "Classical":
      "Класична",
  "Jazz":
      "Джаз",
  "Acoustic":
      "Акустична",
  "Output":
      "Вихід",
  "The system's choice":
      "Вибір системи",
  "Not connected":
      "Не підключено",
  "Not connected: the system's choice plays until it's back":
      "Не підключено: до його повернення грає вибір системи",
  "Phone speaker":
      "Динамік телефона",
  "Built-in speaker":
      "Вбудований динамік",
  "Wired headphones":
      "Дротові навушники",
  "Bluetooth":
      "Bluetooth",
  "Hearing aid":
      "Слуховий апарат",
  "USB audio":
      "USB-аудіо",
  "HDMI":
      "HDMI",
  "HDMI ARC (soundbar or receiver)":
      "HDMI ARC (саундбар або ресивер)",
  "Optical / digital out":
      "Оптичний / цифровий вихід",
  "Line out":
      "Лінійний вихід",
  "Dock":
      "Док-станція",
  "High":
      "Висока",
  "Data saver":
      "Економія трафіку",
  "AAC, about 130 kbit/s":
      "AAC, близько 130 кбіт/с",
  "HE-AAC, about 50 kbit/s: less than half the data":
      "HE-AAC, близько 50 кбіт/с: менше половини трафіку",
  "Sound quality":
      "Якість звуку",
  "Watch the video":
      "Дивитися відео",
  "Couldn't play the video.":
      "Не вдалося відтворити відео.",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "V-Musik server is on":
      "Сервер V-Musik увімкнено",
  "Phones and Apple TVs can play V-Musik from this device.":
      "Телефони й Apple TV можуть відтворювати V-Musik з цього пристрою.",
  "V-Musik server":
      "Сервер V-Musik",
  "Devices signed in with the old password have to sign in again.":
      "Пристрої, які увійшли зі старим паролем, мають увійти знову.",
  "Share V-Musik":
      "Поділитися V-Musik",
  "On":
      "Увімк.",
  "Use this device as a V-Musik server":
      "Використовувати цей пристрій як сервер V-Musik",
  "VesperTV on an iPhone, iPad or Apple TV plays V-Musik from this device.":
      "VesperTV на iPhone, iPad або Apple TV відтворює V-Musik з цього пристрою.",
  "Keep this device on and VesperTV open: Back keeps the server running, Exit VesperTV stops it.":
      "Залишайте цей пристрій увімкненим, а VesperTV відкритим: «Назад» залишає сервер працювати, «Вийти з VesperTV» зупиняє його.",
  "Your login":
      "Ваш логін",
  "For the profile in use. Each profile has its own.":
      "Для поточного профілю. Кожен профіль має власний.",
  "Away from home (Tailscale)":
      "Поза домом (Tailscale)",
  "User":
      "Користувач",
  "Signed in":
      "Увійшли",
  "A device":
      "Пристрій",
  "New password":
      "Новий пароль",
  "How to":
      "Як це зробити",
  "On the iPhone, iPad or Apple TV":
      "На iPhone, iPad або Apple TV",
  "On the iPhone, iPad or Apple TV: VesperTV > Settings > Media Hub sources > Media servers > Jellyfin, Emby or Plex. Type the address, your profile name and this password. The V-Musik tab then appears.":
      "На iPhone, iPad або Apple TV: VesperTV > Налаштування > Джерела Media Hub > Медіасервери > Jellyfin, Emby або Plex. Введіть адресу, назву свого профілю та цей пароль. Після цього з'явиться вкладка V-Musik.",
  "Away from home (the car, the gym): install Tailscale on this device and on the iPhone, sign in to the same account, then use the Tailscale address.":
      "Поза домом (в авто, у спортзалі): встановіть Tailscale на цьому пристрої та на iPhone, увійдіть в той самий обліковий запис, а потім використовуйте адресу Tailscale.",
  "The server couldn't start: port {port} is in use.":
      "Не вдалося запустити сервер: порт {port} зайнятий.",
  "Play this V-Musik on an iPhone, iPad or Apple TV":
      "Відтворювати цей V-Musik на iPhone, iPad або Apple TV",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "The V-Musik server signed this device out. Add it again in Media Hub with its new password.":
      "Сервер V-Musik вивів цей пристрій із системи. Додайте його знову в Media Hub з новим паролем.",
  "The V-Musik server didn't answer. Check that it's on and reachable, then try again.":
      "Сервер V-Musik не відповів. Перевірте, чи він увімкнений і доступний, а потім спробуйте ще раз.",
  "Turns loud songs down to the same level.":
      "Знижує гучність гучних пісень до одного рівня.",
  "From your V-Musik server.":
      "З вашого сервера V-Musik.",
  "V-Musik downloads no songs: they play from your V-Musik server.":
      "V-Musik не завантажує пісні: вони грають з вашого сервера V-Musik.",
  "Playlists from your account":
      "Плейлисти з вашого облікового запису",
  "Albums from your account":
      "Альбоми з вашого облікового запису",
  "The V-Musik server didn't answer. Try again.":
      "Сервер V-Musik не відповів. Спробуйте ще раз.",
  "This is a V-Musik server: V-Musik is already in this device's tabs.":
      "Це сервер V-Musik: V-Musik уже є у вкладках цього пристрою.",
  "Removes the V-Musik tab (music from your V-Musik server).":
      "Прибирає вкладку V-Musik (музика з вашого сервера V-Musik).",
  "Sound, look and storage":
      "Звук, вигляд і сховище",
  // Settings > Interface > Search from the TV home screen (2026-12-07).
  "Search from the TV home screen": "Пошук з головного екрана ТБ",
  "The TV's own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners' apps.":
      "Пошук телевізора знаходить ваші канали, фільми та серіали й відкриває їх у VesperTV. Приховані канали та групи, групи, заблоковані PIN-кодом, і групи для дорослих там ніколи не з'являються. Лише головні екрани Android TV: пошук Google TV і Fire TV показує лише застосунки їхніх партнерів.",
  // Moved out of the Streams map (2026-12-07): App Store builds never read it.
  // Dispatcharr DVR (2026-12-03)
  "Dispatcharr records it, even with this box off.":
      "Dispatcharr запише це, навіть коли цей пристрій вимкнено.",
  "Record every episode on the server":
      "Записувати кожен епізод на сервері",
  "New episodes only":
      "Лише нові епізоди",
  "Only the ones the guide marks as new":
      "Лише ті, що телегід позначає як нові",
  "The server records every episode of {title}.":
      "Сервер записуватиме кожен епізод {title}.",
  "The server records the new episodes of {title}.":
      "Сервер записуватиме нові епізоди {title}.",
  "Dispatcharr has no guide for this channel, so it can't find the episodes.":
      "Dispatcharr не має телегіда для цього каналу, тож не може знайти епізоди.",
  "On the Dispatcharr server":
      "На сервері Dispatcharr",
  "Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.":
      "На сервері Dispatcharr ще нічого немає. Утримуйте OK на каналі в ефірі й виберіть «Записати на сервері».",
  "A recording on the Dispatcharr server is ready.":
      "Запис на сервері Dispatcharr готовий.",
  "A recording on the Dispatcharr server stopped early. What it recorded is in Recordings.":
      "Запис на сервері Dispatcharr зупинився раніше. Те, що він записав, є в «Записах».",
  "A recording on the Dispatcharr server failed.":
      "Запис на сервері Dispatcharr не вдався.",
  // Dispatcharr weekly recording + DVR Access (2026-12-03)
  "For 1 month":
      "На 1 місяць",
  "For 3 months":
      "На 3 місяці",
  "For 6 months":
      "На 6 місяців",
  "Until {date}":
      "До {date}",
  "The server records {title} every {day} at {time} until {date}.":
      "Сервер записуватиме {title} щоразу {day} о {time} до {date}.",
  "The server's clock doesn't match this device's, so a weekly recording would start at the wrong time.":
      "Годинник сервера не збігається з годинником цього пристрою, тож щотижневий запис почався б не в той час.",
  "Recording on the Dispatcharr server needs DVR Access: Manage. Ask your Dispatcharr admin.":
      "Для запису на сервері Dispatcharr потрібен «DVR Access: Manage». Попросіть адміністратора вашого Dispatcharr.",
  // TV guide: Every hour + the Updating cue (2026-12-03).
  "Updating TV guide…": "Оновлення телегіду…",
  "Updating TV guide… {n} of {total}": "Оновлення телегіду… {n} з {total}",
  "Loading guide…": "Завантаження телегіду…",
  "Each update downloads and reads the whole guide again, so every hour uses more of the box. On a slow box, pick 3 hours or more. While VesperTV is closed, the guide updates every 3 hours at most.":
      "Кожне оновлення заново завантажує й читає весь телегід, тож щогодини пристрій працює більше. На повільному пристрої виберіть 3 години або більше. Коли VesperTV закрито, телегід оновлюється не частіше ніж раз на 3 години.",
  // Play on TV (2026-12-07).
  "Play on TV": "Відтворити на телевізорі",
  "Looking for TVs…": "Пошук телевізорів…",
  "No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.":
      "Телевізор не знайдено. Відкрийте VesperTV на телевізорі, у тій самій мережі Wi-Fi або зв'язаному через Синхронізацію.",
  "Same Wi-Fi": "Та сама мережа Wi-Fi",
  "Through Sync": "Через Синхронізацію",
  "Not open now": "Зараз не відкрито",
  "Playing on {tv}": "Відтворюється на {tv}",
  "VesperTV isn't open on {tv}": "VesperTV не відкрито на {tv}",
  "{tv} doesn't have this": "На {tv} цього немає",
  "{tv} asks for the PIN": "{tv} просить PIN",
  "{tv} said no": "{tv} відмовив",
  "Press OK on {tv} to allow this phone":
      "Натисніть OK на {tv}, щоб дозволити цей телефон",
  "Couldn't reach {tv}": "Не вдалося зв'язатися з {tv}",
  "Couldn't play on {tv}": "Не вдалося відтворити на {tv}",
  "Allow {phone} to play on this TV?":
      "Дозволити {phone} відтворювати на цьому телевізорі?",
  "Allow": "Дозволити",
  "Don't allow": "Не дозволяти",
  "From {phone}: {title}": "Від {phone}: {title}",
  "{phone} sent {title}: not on this TV":
      "{phone} надіслав {title}: немає на цьому телевізорі",
  "Phones can send what to play here":
      "Телефони можуть надсилати, що тут відтворити",
  "A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.":
      "Телефон із VesperTV у тій самій мережі Wi-Fi питає один раз: OK на цьому екрані дозволяє. Ваші пристрої, зв'язані через Синхронізацію, працюють звідусіль. Лише поки VesperTV відкрито.",
  "Forget allowed phones": "Забути дозволені телефони",
  "Each phone asks again next time":
      "Кожен телефон спитає знову наступного разу",
  // Multiview 9 screens (2026-12-07).
  "9 screens":
      "9 екранів",
  "9 screens means 9 video decoders and 9 connections to your providers at once: your playlists must allow that many (see Max connections in Playlist Manager).\n\nChannels in 720p or 1080p work best. A weaker box may not keep up: screens can stutter, and some take a moment to reconnect.":
      "9 екранів — це 9 відеодекодерів і 9 з'єднань із вашими провайдерами одночасно: ваші плейлисти мають дозволяти стільки (див. Макс. з'єднань у Менеджері плейлистів).\n\nНайкраще працюють канали 720p або 1080p. Слабший пристрій може не впоратися: екрани можуть смикатися, а деякі не одразу перепідключаються.",
  "No video decoder left for this screen. Close a screen, or pick a 720p channel.":
      "Для цього екрана не лишилося вільного відеодекодера. Закрийте один екран або виберіть канал 720p.",
  "This screen couldn't play. Press OK for Reload or Change channel.":
      "Цей екран не зміг відтворити. Натисніть OK, щоб Перезавантажити або Змінити канал.",
  "Only 4 screens fit this layout: the others were closed.":
      "У цьому макеті вміщується лише 4 екрани: інші закрито.",
  // V-Musik server: Second address (Media Hub sources).
  "Second address": "Друга адреса",
  "Used when the first address doesn't answer, like the box's Tailscale address away from home. The box adds it by itself when it can.": "Використовується, коли перша адреса не відповідає, наприклад адреса Tailscale приставки поза домом. Приставка додає її сама, коли може.",
  "That isn't a server address.": "Це не адреса сервера.",
  "{tv} can't play music": "{tv} не може відтворювати музику",
  "Can't play music": "Не відтворює музику",
  "Update VesperTV on this TV": "Оновіть VesperTV на цьому телевізорі",
  'Pick a profile on the TV first, then try again.':
      'Спершу виберіть профіль на телевізорі, а потім спробуйте ще раз.',
  '{phone} wants to play something. Pick a profile first.':
      '{phone} хоче щось відтворити. Спершу виберіть профіль.',
  // Programme pictures from TMDB (2026-12-07).
  "Programme pictures from TMDB": "Зображення програм із TMDB",
  "The preview box shows the programme's picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme's exact title.":
      "Вікно попереднього перегляду показує зображення програми замість логотипа каналу, коли нічого не відтворюється, так само й записи на сервері Dispatcharr. Знаходяться за вашим ключем TMDB, за точною назвою програми.",
  'One row': 'Один ряд',
  'Playlists and Media Hub apart': 'Плейлисти й Media Hub окремо',
  "Your playlists' movies and shows and the Media Hub's together in one row, or in two rows you can move or hide on their own. Just for this profile.":
      'Фільми й серіали ваших плейлистів і Media Hub разом в одному ряду або у двох рядах, які можна окремо переміщати чи приховувати. Лише для цього профілю.',
  'Best match': 'Найкращий збіг',
  'Newest first': 'Спершу новіші',
  'Oldest first': 'Спершу старіші',
  // V-Musik settings > App > Music only (2026-12-09).
  "Music only":
      "Лише музика",
  "VesperTV opens on V-Musik alone: no live TV, movies, shows or guide updates. Profiles, sync and the V-Musik server keep working.":
      "VesperTV відкривається лише у V-Musik: без прямого ТБ, фільмів, серіалів і оновлень телепрограми. Профілі, синхронізація та сервер V-Musik і далі працюють.",
  "Turn on Music only?":
      "Увімкнути «Лише музика»?",
  "Turn off Music only?":
      "Вимкнути «Лише музика»?",
  "VesperTV restarts to apply it. Music playing now stops.":
      "VesperTV перезапуститься, щоб застосувати це. Музика, що грає зараз, зупиниться.",
  "VesperTV settings":
      "Налаштування VesperTV",
  "Profiles, sync, backups and updates":
      "Профілі, синхронізація, резервні копії та оновлення",
  // V-Musik server: keep running on Windows (2026-12-09).
  "V-Musik server: playing":
      "Сервер V-Musik: відтворює",
  "V-Musik server: on":
      "Сервер V-Musik: увімкнено",
  "Quit":
      "Вийти",
  "On this PC":
      "На цьому ПК",
  "Keep running when VesperTV is closed":
      "Працювати, коли VesperTV закрито",
  "Closing VesperTV leaves it in the notification area (beside the clock), so iPhones and Apple TVs can still play. Quit it from that icon.":
      "Після закриття VesperTV залишається в області сповіщень (біля годинника), тож iPhone і Apple TV можуть і далі відтворювати. Закрийте його з цього значка.",
  "Start with Windows":
      "Запускати з Windows",
  "VesperTV starts in the notification area when you sign in to Windows, without a window.":
      "VesperTV запускається в області сповіщень, коли ви входите у Windows, без вікна.",
  "While an iPhone or Apple TV plays, this PC doesn't go to sleep.":
      "Поки iPhone або Apple TV відтворює, цей ПК не переходить у сон.",
  "If Windows asks, allow VesperTV on private networks.":
      "Якщо Windows запитає, дозвольте VesperTV у приватних мережах.",
  "Windows didn't allow it. Try again.":
      "Windows не дозволила. Спробуйте ще раз.",
  // Remote assistance: the helper (Help someone).
  'Help someone': 'Допомогти комусь',
  'See their VesperTV and press its buttons for them': 'Бачити її VesperTV і натискати кнопки замість неї',
  'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.': 'Людина відкриває Налаштування > Допомога > Віддалена допомога й читає вам код. Тоді ви бачите її VesperTV і натискаєте кнопки пультом, телефоном чи комп’ютером.',
  'Enter the code shown on their screen': 'Введіть код з її екрана',
  'They open Settings > Help > Remote assistance on their box and read you the code.': 'Людина відкриває Налаштування > Допомога > Віддалена допомога на своєму пристрої й читає вам код.',
  'Read this number to them:': 'Прочитайте їй це число:',
  'Waiting for them to press OK…': 'Чекаємо, поки вона натисне OK…',
  "That code isn't open. Check it with them, or ask them for a new one.": 'Цей код не відкритий. Перевірте його разом або попросіть новий.',
  'They said no.': 'Вона відмовилася.',
  'They ended remote assistance.': 'Вона завершила віддалену допомогу.',
  'Too many tries from this network. Try again later.': 'Забагато спроб із цієї мережі. Спробуйте пізніше.',
  'Remote assistance is busy right now. Try again in a minute.': 'Віддалена допомога зараз зайнята. Спробуйте за хвилину.',
  'Remote assistance timed out.': 'Час віддаленої допомоги минув.',
  'You left.': 'Ви вийшли.',
  'The connection was lost.': 'З’єднання втрачено.',
  'Waiting for their screen…': 'Чекаємо на її екран…',
  'Your remote presses their buttons · Hold Back for options': 'Ваш пульт натискає її кнопки · Утримуйте Назад для параметрів',
  'Helping {name}': 'Ви допомагаєте: {name}',
  'Playing: {name}': 'Відтворюється: {name}',
  'Back to helping': 'Назад до допомоги',
  'Type text': 'Ввести текст',
  'Send their log': 'Надіслати її журнал',
  'Reload their channel': 'Перезавантажити її канал',
  'Their log was sent: {code}': 'Її журнал надіслано: {code}',
  "Their log couldn't be sent.": 'Не вдалося надіслати її журнал.',
  'Their channel is reloading.': 'Її канал перезавантажується.',
  "Their channel couldn't be reloaded.": 'Не вдалося перезавантажити її канал.',
  'Sending their log…': 'Надсилаємо її журнал…',
  'Reloading their channel…': 'Перезавантажуємо її канал…',
  'It goes into the field they have selected.': 'Текст потрапить у поле, яке вона вибрала.',
  'Left': 'Ліворуч',
  'Right': 'Праворуч',
  'Send': 'Надіслати',
  // Remote assistance: Mom's side (Settings > Help > Remote assistance).
  "The helper left.": "Людина, яка вам допомагала, пішла.",
  "You said no. Nobody was connected.": "Ви відмовили. Ніхто не був підключений.",
  "Nobody used the code in time.": "Ніхто не скористався кодом вчасно.",
  "Too many codes asked from here. Try again later.": "Звідси запросили забагато кодів. Спробуйте пізніше.",
  "Remote assistance is busy. Try again in a minute.": "Віддалена допомога зараз зайнята. Спробуйте за хвилину.",
  "The connection was lost. Check the internet connection.": "З’єднання втрачено. Перевірте підключення до інтернету.",
  "Remote assistance stopped when VesperTV was closed.": "Віддалена допомога зупинилася, коли VesperTV закрили.",
  "Remote assistance stopped.": "Віддалену допомогу зупинено.",
  "Getting a code...": "Отримання коду...",
  "Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.": "Дайте цей код людині, яка вам допомагає. Вона відкриває VesperTV > Налаштування > Допомога > Віддалена допомога > Допомогти комусь або pair.vespertv.app/help на телефоні чи комп’ютері.",
  "Waiting for them to type it...": "Чекаємо, поки вона його введе...",
  "Someone": "Хтось",
  "Let {name} help you?": "Дозволити {name} допомагати вам?",
  "They will see VesperTV's screen and press its buttons until you stop it. Only say yes if they read you this number:": "Вона побачить екран VesperTV і натискатиме його кнопки, доки ви цього не зупините. Погоджуйтеся, лише якщо вона прочитає вам це число:",
  "Yes, let them help": "Так, нехай допомагає",
  "{name} is helping you": "{name} допомагає вам",
  "They see VesperTV's screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.": "Вона бачить екран VesperTV і може натискати його кнопки. Ви теж можете далі користуватися пультом. Щоб зупинити: натисніть тут Стоп або утримуйте Назад 3 секунди будь-де.",
  "Get a new code": "Отримати новий код",
  "Remote assistance": "Віддалена допомога",
  "Let someone you trust help from their phone or TV": "Дозвольте людині, якій ви довіряєте, допомогти зі свого телефона чи телевізора",
  "Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.": "«Отримати допомогу» показує код. Людина, яка вам допомагає, вводить його у VesperTV (Налаштування > Допомога > Віддалена допомога > Допомогти комусь) або на pair.vespertv.app/help, потім бачить цей екран і натискає його кнопки. Спершу ви кажете так і можете зупинити це будь-коли. «Допомогти комусь» працює навпаки: ви бачите його VesperTV і натискаєте його кнопки.",
  "{name} is helping you · Hold Back to stop": "{name} допомагає вам · Утримуйте Назад, щоб зупинити",
  "{name} is helping you · Stop it in Settings > Help": "{name} допомагає вам · Зупиніть у Налаштування > Допомога",
  // Settings > Appearance > Look > OLED black (2026-12-09).
  "OLED black": "Чорний OLED",
  "A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.":
      "Чисто чорне тло, без рамок за рядками: лише значок і текст, доки пульт не опиниться на рядку. Лише для цього профілю.",
  // Sports Trak: open on All leagues instead of the favourite league.
  "Open on my favourite league": "Відкривати на моїй улюбленій лізі",
  "Off: Sports Trak opens on All leagues. Your favourite league keeps its star.":
      "Вимкнено: Sports Trak відкривається на Усіх лігах. Ваша улюблена ліга зберігає свою зірочку.",
  // Continue Watching: hold OK > Details (the title's page).
  "Details": "Деталі",
  "An AI app wants to mark {title} as watched.":
      "ШІ-застосунок хоче позначити {title} як переглянуте.",
  "An AI app wants to mark {title} as unwatched.":
      "ШІ-застосунок хоче позначити {title} як непереглянуте.",
  // Playlist Manager: the pane's tabs.
  "Overview": "Огляд",
  "Updates": "Оновлення",
  "Connection": "З'єднання",
  "Login": "Вхід",
  'This list has no movies or TV shows. They come with an Xtream Codes login (server, username and password).':
      "У цьому списку немає фільмів чи серіалів. Вони доступні з входом Xtream Codes (сервер, ім'я користувача та пароль).",
  'The link did not give a playlist: a web page or an empty list came back. Try again later.':
      "Посилання не дало плейлист: повернулася вебсторінка або порожній список. Спробуйте пізніше.",
  'Last update refused ({date}): the link gave {n} entries, the saved list has {m}. Update Content applies the new list anyway.':
      "Останнє оновлення відхилено ({date}): посилання дало {n} записів, збережений список має {m}. «Оновити вміст» усе одно застосує новий список.",
  'Last update refused ({date}): the link did not give a playlist (a web page or an empty list). The saved list stays.':
      "Останнє оновлення відхилено ({date}): посилання не дало плейлиста (вебсторінка або порожній список). Збережений список залишається.",
  "By league": "За лігами",
  'Album art':
      "Обкладинка альбому",
  // VesperTV's own on-screen keyboard (TvTextFieldGate).
  "On-screen keyboard":
      "Екранна клавіатура",
  "The keyboard that comes up when you press OK on a text field. VesperTV's keyboard: for a TV whose own keyboard doesn't move with the remote. This device only.":
      "Клавіатура, що з'являється, коли ви натискаєте OK у текстовому полі. Клавіатура VesperTV: для телевізора, чия клавіатура не реагує на пульт. Лише цей пристрій.",
  "The keyboard that comes up when you click a text field. Apple's full-screen keyboard is the default. VesperTV's keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone's keyboard notification. This device only.":
      "Клавіатура, що з'являється, коли ви натискаєте на текстове поле. Типово — повноекранна клавіатура Apple. Клавіатура VesperTV друкує пультом поверх сторінки, без диктування (Siri) і без введення зі сповіщення клавіатури на iPhone. Лише цей пристрій.",
  "TV keyboard":
      "Клавіатура телевізора",
  "VesperTV's keyboard":
      "Клавіатура VesperTV",
  "Letters, numbers and symbols; no voice typing":
      "Літери, цифри та символи; без голосового введення",
  "The TV's keyboard isn't taking the remote.":
      "Клавіатура телевізора не реагує на пульт.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.":
      "Клавіатура VesperTV друкує пультом: літери, цифри та символи. Змінити це можна в Налаштування > Додатково > Виправлення для пристроїв.",
  "Use VesperTV's keyboard":
      "Використати клавіатуру VesperTV",
  "Keep the TV keyboard":
      "Залишити клавіатуру телевізора",
  "OK types · hold OK: capital · Back closes":
      "OK друкує · утримуйте OK: велика літера · Назад закриває",
  "Go":
      "Перейти",
  // Remote assistance: one row with a menu (Settings > Help).
  "Get help, or help someone from your phone or TV": "Отримайте допомогу або допоможіть комусь зі свого телефона чи телевізора",
  "Get help": "Отримати допомогу",
  "Shows a code for someone you trust to type in": "Показує код, який вводить довірена людина",
  "Keep playing on Home and Sports Trak":
      "Далі грати на Головній і в Sports Trak",
  "A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.":
      "Канал наживо, що грає в телегіді, грає далі, коли ви відкриваєте Головну (у її мініплеєрі) або {tab}. Вимкнено: він зупиняється, коли ви виходите з телегіду, і знову грає, коли ви повертаєтеся. Лише для цього профілю.",
  "Keep playing after leaving V-Musik":
      "Далі грати після виходу з V-Musik",
  "Off: the music pauses when you go back from V-Musik.":
      "Вимкнено: музика ставиться на паузу, коли ви виходите з V-Musik.",
  // Movies / TV Shows: History group, Remove from watch history.
  "History in Movies and TV Shows":
      "Історія у Фільмах і Серіалах",
  "A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.":
      "Група «Історія» у Фільмах і Серіалах: назви, які ви дивилися, від найновіших. Кожен профіль має свою.",
  "Hide History in Movies and TV Shows":
      "Сховати Історію у Фільмах і Серіалах",
  "Remove from watch history":
      "Видалити з історії перегляду",
  "Removes this tab's titles from History and Continue Watching. Where you stopped in each is kept.":
      "Прибирає назви цієї вкладки з Історії та з «Продовжити перегляд». Місце, де ви зупинилися в кожній, зберігається.",
  "Reminder position":
      "Розташування нагадування",
  "Bottom middle":
      "Унизу посередині",
  "Where the resume reminder sits on the screen.":
      "Де на екрані з’являється нагадування про відновлення.",
  // Setup walkthrough (2026-12-11).
  'If asked, allow VesperTV to find devices on your network.':
      "Якщо з'явиться запит, дозвольте VesperTV знаходити пристрої у вашій мережі.",
  'Yes, walk me through it': "Так, проведіть мене",
  'No, I know my way': "Ні, я розберуся",
  'First time on VesperTV?': "Вперше у VesperTV?",
  'A short walkthrough helps you add your playlist, tidy it up and set up the app the way you like. Every part can be skipped.':
      "Короткий посібник допоможе додати плейлист, навести в ньому лад і налаштувати застосунок під себе. Кожну частину можна пропустити.",
  'Back: return to the setup walkthrough':
      "Назад: повернутися до майстра налаштування",
  'Welcome': "Вітаємо",
  'Groups': "Групи",
  'TV guide': "Телегід",
  'Devices': "Пристрої",
  'All set': "Усе готово",
  'Leave the walkthrough?': "Вийти з майстра?",
  'You can run it again any time: Settings > Help > Setup walkthrough.':
      "Ви можете запустити його знову будь-коли: Налаштування > Довідка > Майстер налаштування.",
  'Everything you set here is in Settings, to change any time.':
      "Усе, що ви налаштуєте тут, є в Налаштуваннях, щоб змінити будь-коли.",
  'Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).':
      "Усі меню довгого натискання та скорочення пульта: Налаштування > Довідка > Поради щодо пульта (код, який відкривається на телефоні).",
  'Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.':
      "Запитайте Vesper: скажіть або введіть, що хочете, наприклад «увімкни хокейний матч» чи «збільш текст». Vesper AI поруч із вкладками.",
  'Run this again: Settings > Help > Setup walkthrough.':
      "Щоб запустити знову: Налаштування > Довідка > Майстер налаштування.",
  "You're all set": "Усе готово",
  'Enjoy VesperTV.': "Приємного перегляду з VesperTV.",
  'Tidy up your groups': "Наведіть лад у групах",
  'Most providers send hundreds of groups: countries, languages, sports, adult. Group Management hides the ones you never watch, so the guide is shorter, easier to browse and faster on small boxes. Nothing is deleted: you can show them again any time.\n\nA small playlist with a few groups? You can skip this.':
      "Більшість провайдерів надсилають сотні груп: країни, мови, спорт, для дорослих. Керування групами ховає ті, які ви ніколи не дивитеся, тож програма коротша, її легше гортати, а на малих приставках вона швидша. Нічого не видаляється: їх можна показати знову будь-коли.\n\nНевеликий плейлист із кількома групами? Можна пропустити.",
  'Open Group Management': "Відкрити Керування групами",
  'Skip this part': "Пропустити цю частину",
  'Want to use your phone? Go all the way right on the top bar and pick Use your phone. Done when you are finished.':
      "Хочете скористатися телефоном? Перейдіть на верхній панелі до крайнього правого пункту й виберіть Використати телефон. Готово, коли закінчите.",
  'Untick the groups you never watch, then Done.':
      "Зніміть позначку з груп, які ніколи не дивитеся, потім Готово.",
  'Hide the groups you never watch. Later: Settings > Playlist Manager > your playlist > Group Management.':
      "Сховайте групи, які ніколи не дивитеся. Пізніше: Налаштування > Менеджер плейлистів > ваш плейлист > Керування групами.",
  'Where do you want the tabs?': "Де розмістити вкладки?",
  'Live TV, Movies, TV Shows and the other tabs: in a column on the left, or in a pill along the top. The pill can also slide away while you browse (Up brings it back).':
      "Ефір, Фільми, Серіали та інші вкладки: у стовпці ліворуч або в капсулі вгорі. Капсула також може ховатися під час перегляду (Вгору повертає її).",
  'How big should things be?': "Якого розміру елементи?",
  'Compact fits more on screen. Large has bigger text and rows, easier to read from the couch.':
      "Компактний вміщує більше на екрані. Великий має більший текст і рядки, їх легше читати з дивана.",
  'Pick a colour': "Виберіть колір",
  'News': "Новини",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File. From phone lets you type it all on your phone.':
      "Виберіть те, що дав вам провайдер: Xtream Codes (сервер, ім’я користувача, пароль), M3U URL або Файл. З телефона дає змогу ввести все на телефоні.",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File.':
      "Виберіть те, що дав вам провайдер: Xtream Codes (сервер, ім’я користувача, пароль), M3U URL або Файл.",
  'Add your playlist': "Додайте свій плейлист",
  'A playlist is what your TV provider gave you: an Xtream login (server, username and password), an M3U link, or a file. VesperTV comes with no channels of its own: everything you watch comes from your playlist.':
      "Плейлист — це те, що дав вам ТБ-провайдер: вхід Xtream (сервер, ім’я користувача та пароль), посилання M3U або файл. VesperTV не має власних каналів: усе, що ви дивитеся, походить із вашого плейлиста.",
  'Add another playlist': "Додати ще один плейлист",
  'Add a playlist': "Додати плейлист",
  'You already have 1 playlist.': "У вас уже є 1 плейлист.",
  'You already have {n} playlists.': "У вас уже є плейлистів: {n}.",
  'No playlist was added. Try again, or skip this part and add one later in Settings > Playlist Manager.':
      "Плейлист не додано. Спробуйте ще раз або пропустіть цю частину й додайте його пізніше в Налаштування > Менеджер плейлистів.",
  "I'll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before.":
      "Я проведу вас через додавання плейлиста, його налаштування та налаштування застосунку. Будь-яку частину можна пропустити, а Назад повертає на попередню сторінку.",
  "Let's start": "Почнімо",
  'Not now': "Не зараз",
  'Setup walkthrough': "Майстер налаштування",
  'Playlist, groups, the look and more, step by step':
      "Плейлист, групи, вигляд і більше, крок за кроком",
  // First-setup walkthrough: profile, home and Sports Trak pages.
  "A kids profile only shows the groups you allow, and its settings ask for your PIN.":
      "Дитячий профіль показує лише дозволені вами групи, а його налаштування запитують ваш PIN-код.",
  "Add a kids profile":
      "Додати дитячий профіль",
  "Add a team, then hold OK on a team in the standings to follow it. Back when you are done.":
      "Додайте команду, потім утримуйте OK на команді в таблиці, щоб стежити за нею. Назад, коли закінчите.",
  "Add another kids profile":
      "Додати ще один дитячий профіль",
  "Add another profile":
      "Додати ще один профіль",
  "Add leagues from the bank. OK shows or hides one of yours; hold OK to make it your favourite or send it back. Back when you are done.":
      "Додайте ліги з банку. OK показує або ховає одну з ваших; утримуйте OK, щоб зробити її улюбленою або повернути назад. Назад, коли закінчите.",
  "Choose a wallpaper":
      "Вибрати шпалери",
  "Choose leagues":
      "Вибрати ліги",
  "Choose my teams":
      "Вибрати мої команди",
  "Choose rows":
      "Вибрати рядки",
  "Choose what you see when VesperTV opens.":
      "Виберіть, що ви бачите під час відкриття VesperTV.",
  "Edit my profile":
      "Редагувати мій профіль",
  "Follow your teams to see their next games and scores first, and get a reminder when they play.":
      "Стежте за своїми командами, щоб спершу бачити їхні наступні матчі та рахунки й отримувати нагадування, коли вони грають.",
  "Give your profile a name and a picture. Each profile keeps its own favourites, history and settings.":
      "Дайте своєму профілю ім'я та зображення. Кожен профіль має власні вибрані, історію та налаштування.",
  "Give yourself a name and a picture, and choose what VesperTV shows first when it opens.":
      "Дайте собі ім'я та зображення й виберіть, що VesperTV показує першим під час відкриття.",
  "Home shows rows: your recent channels, favourites, movies and more. Choose the ones you want to see.":
      "Головна показує рядки: нещодавні канали, вибране, фільми та інше. Виберіть ті, які хочете бачити.",
  "How VesperTV starts":
      "Як запускається VesperTV",
  "Is there a child watching?":
      "Чи дивиться дитина?",
  "Live scores, schedules and standings for the leagues you follow, with the channel showing each game. Choose the leagues you want to see.":
      "Рахунки наживо, розклади й таблиці ліг, за якими ви стежите, разом із каналом, що показує кожен матч. Виберіть ліги, які хочете бачити.",
  "Name the kids profile and pick a colour, then create it. Back when you are done.":
      "Назвіть дитячий профіль, виберіть колір і створіть його. Назад, коли закінчите.",
  "Name the new profile and create it. Back when you are done.":
      "Назвіть новий профіль і створіть його. Назад, коли закінчите.",
  "Open Sports Trak on":
      "Відкривати Sports Trak на",
  "Open VesperTV on":
      "Відкривати VesperTV на",
  "Pick a picture, or send one from your phone. Back when you are done.":
      "Виберіть зображення або надішліть його з телефона. Назад, коли закінчите.",
  "Put a picture of your own behind Home. You can send it from your phone. This is optional.":
      "Поставте власне зображення за Головною. Можна надіслати його з телефона. Це необов'язково.",
  "Set up a profile and a home screen?":
      "Налаштувати профіль і головний екран?",
  "Set up my profile":
      "Налаштувати мій профіль",
  "Skip it":
      "Пропустити",
  "Skip the profile setup?":
      "Пропустити налаштування профілю?",
  "Start on all your leagues, or on one favourite league. You can change this any time in Settings.":
      "Починайте з усіх ваших ліг або з однієї улюбленої. Це можна змінити будь-коли в Налаштуваннях.",
  "Switch off the rows you do not want. Back when you are done.":
      "Вимкніть рядки, які вам не потрібні. Назад, коли закінчите.",
  "Type your name and save it, then pick a picture: send one from your phone or choose a photo. Back when you are done.":
      "Введіть своє ім'я та збережіть його, потім виберіть зображення: надішліть його з телефона або виберіть фото. Назад, коли закінчите.",
  "You can do this later in Settings > Profiles.":
      "Це можна зробити пізніше в Налаштування > Профілі.",
  "Your profile":
      "Ваш профіль",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Start a sync here, or join one with its link code. Press Back to go on.":
      "Почніть синхронізацію тут або приєднайтеся до неї за кодом зв'язування. Натисніть Назад, щоб продовжити.",
  "VesperTV on another device too?":
      "VesperTV і на іншому пристрої?",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Link one later with its code in Settings > Backup & devices > Sync.":
      "Синхронізація зберігає однакові плейлисти, улюблене, налаштування та місце, де ви зупинилися, на кожному пов'язаному пристрої. Пов'яжіть інший пізніше за його кодом у Налаштування > Резервні копії та пристрої > Синхронізація.",
  "Set up Sync":
      "Налаштувати синхронізацію",
  "Skip devices":
      "Пропустити пристрої",
  "Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.":
      "Відтворити на телевізорі: утримуйте канал, фільм або серію на цьому телефоні та оберіть Відтворити на телевізорі, щоб запустити їх на телевізорі з VesperTV.",
  "Your remote":
      "Ваш пульт",
  "A few things that make the remote nicer. All of them are optional and stay in Settings.":
      "Кілька речей, які роблять пульт зручнішим. Усі вони необов'язкові й залишаються в Налаштуваннях.",
  "Scan the code with your phone for every remote move. Press Back to go on.":
      "Скануйте код телефоном, щоб побачити всі дії пульта. Натисніть Назад, щоб продовжити.",
  "Give a spare button on your remote a job. Press Back to go on.":
      "Призначте функцію вільній кнопці пульта. Натисніть Назад, щоб продовжити.",
  "How full the guide is shows here once your channels load.":
      "Тут буде видно, наскільки повний телегід, щойно канали завантажаться.",
  "{n} of {m} channels have a guide.":
      "{n} із {m} каналів мають телегід.",
  "Your playlist's own guide loads by itself and updates on its own. It shows what is on now and next on each channel.":
      "Телегід вашого плейлиста завантажується й оновлюється сам. Він показує, що йде зараз і далі на кожному каналі.",
  "Skip TV guide":
      "Пропустити телегід",
  "Tick the countries you want, pick Add, then press Back to go on.":
      "Позначте потрібні країни, оберіть Додати, потім натисніть Назад, щоб продовжити.",
  "Only {p} % of your channels have a guide. Free guides by country can fill many of the others: the countries your groups name are ticked already.":
      "Лише {p} % ваших каналів мають телегід. Безкоштовні телегіди за країною можуть заповнити багато інших: країни, названі у ваших групах, уже позначено.",
  "Add free guides":
      "Додати безкоштовні телегіди",
  "Guide updates":
      "Оновлення телегіда",
  "How often the guide downloads again. Every 12 hours suits most playlists; a slow box is happier with fewer updates.":
      "Як часто телегід завантажується знову. Кожні 12 годин підходить більшості плейлистів; повільна приставка віддає перевагу рідшим оновленням.",
  "The guide and your playlists stay fresh overnight, ready when you open the app.":
      "Телегід і ваші плейлисти оновлюються вночі, готові, коли ви відкриєте застосунок.",
  "Your own media server: Jellyfin, Emby, Plex or Silo.":
      "Ваш власний медіасервер: Jellyfin, Emby, Plex або Silo.",
  "A V-Musik server: an Android box or computer with VesperTV shares its V-Musik. Add its address like a Jellyfin server.":
      "Сервер V-Musik: приставка Android або комп'ютер із VesperTV ділиться своїм V-Musik. Додайте його адресу як сервер Jellyfin.",
  "Trakt or Simkl: your watch list and what you watched, as rows.":
      "Trakt або Simkl: ваш список для перегляду й те, що ви дивилися, рядками.",
  "Media Hub plays films and shows from sources you add yourself. VesperTV comes with no content of its own. You can add them now or later in Settings > Media Hub sources.":
      "Media Hub відтворює фільми й серіали з джерел, які ви додаєте самі. VesperTV не містить власного контенту. Ви можете додати їх зараз або пізніше в Налаштування > Джерела Media Hub.",
  "Skip Media Hub":
      "Пропустити Media Hub",
  "Add a source, then press Back to go on.":
      "Додайте джерело, потім натисніть Назад, щоб продовжити.",
  "When you are done here, press Back to go on.":
      "Коли закінчите тут, натисніть Назад, щоб продовжити.",
  "Skip V-Musik":
      "Пропустити V-Musik",
  "A longer swipe moves the selection: a light touch does nothing.":
      "Вибір переміщує лише довший свайп: легкий дотик нічого не робить.",
  "Right for most people. VesperTV starts on this one.":
      "Підходить більшості. VesperTV починає з цього налаштування.",
  "The lightest touch moves the selection.":
      "Найлегший дотик переміщує вибір.",
  "Try a swipe after picking: it changes at once.":
      "Після вибору спробуйте свайп: зміна діє одразу.",
  // Walkthrough: Basic or Advanced (2026-12-12).
  "How do you want to use VesperTV?":
      "Як ви хочете користуватися VesperTV?",
  "Keep it simple, or have everything VesperTV can do. Both play your playlists the same way.":
      "Залиште все просто або отримайте все, що вміє VesperTV. Обидва варіанти однаково відтворюють ваші плейлисти.",
  "Basic":
      "Базовий",
  "Your typical basic IPTV player":
      "Звичайний базовий IPTV-плеєр",
  "The Universal Media Player":
      "Універсальний медіаплеєр",
  "Live TV with the classic compact guide":
      "Пряме ТБ із класичним компактним гідом",
  "Groups that fold away":
      "Групи, що згортаються",
  "Movies and TV Shows from your playlist":
      "Фільми й серіали з вашого плейлиста",
  "A plain look, without Refined finish":
      "Простий вигляд, без Вишуканого оздоблення",
  "No Home, profiles, {sports}, Media Hub or V-Musik":
      "Без Головної, профілів, {sports}, Media Hub і V-Musik",
  "No Home, profiles, {sports} or Media Hub":
      "Без Головної, профілів, {sports} і Media Hub",
  "Home with your own rows and profiles":
      "Головна з вашими рядами й профілями",
  "{sports}: live scores and the channel for each game":
      "{sports}: рахунки наживо й канал кожного матчу",
  "The Media Hub: your own media servers and sources":
      "Media Hub: ваші власні медіасервери й джерела",
  "Multiview: several channels at once":
      "Multiview: кілька каналів одночасно",
  "V-Musik: your music, in its own tab":
      "V-Musik: ваша музика в окремій вкладці",
  "You can switch any time in {place}.":
      "Змінити можна будь-коли в {place}.",
  // Playback > Live TV (HVACMike, 2026-12-12).
  "Free the connection when you leave":
      "Звільняти з'єднання, коли ви виходите",
  "With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.":
      "Коли грає канал наживо, VesperTV звільняє своє з'єднання з провайдером через 2 хвилини після того, як ви вийшли із застосунку кнопкою «Додому», щоб інший телевізор чи застосунок міг користуватися вашим обліковим записом. Коли ви повернетеся, канал знову гратиме наживо, трохи повільніше, ніж зазвичай.",
  "With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.":
      "Коли грає канал наживо, VesperTV звільняє з'єднання з вашим провайдером, щойно ви виходите з застосунку (кнопка TV, інший застосунок, заставка), щоб інший телевізор чи застосунок міг використати ваш обліковий запис. Коли ви повертаєтеся, канал знову грає наживо.",
  // Apple parity: on-screen updates, network recordings on Home (2026-12-12).
  "Update while VesperTV is not in use":
      "Оновлювати, коли VesperTV не використовується",
  "While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Коли VesperTV лишається на екрані й ніхто ним не користується, телегід і ваші плейлисти оновлюються за звичним розкладом і будуть готові, коли ви повернетеся. Ніколи під час відтворення, запису чи музики V-Musik і протягом 30 хвилин після пульта.",
  "The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.":
      "Найновіші записи з вашої мережевої теки, у рядку на Головній. OK відтворює один. Лише для цього профілю.",
  // Posters > Make it your own (2026-12-12).
  "Posters":
      "Постери",
  "Vertical":
      "Вертикальні",
  "Wide (16:9)":
      "Широкі (16:9)",
  "Make it your own…":
      "Налаштуйте по-своєму…",
  "Card size, rounded corners, spacing and titles":
      "Розмір карток, заокруглені кути, відступи й назви",
  "How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.":
      "Як виглядають фільми й серіали в рядах і сітках. Широкі: більші картки 16:9 з фоновим зображенням; назва без нього показує постер, доки провайдер його не надішле. Лише для цього профілю.",
  "Card size":
      "Розмір карток",
  "Rounded corners":
      "Заокруглені кути",
  "Card width":
      "Ширина карток",
  "Card height":
      "Висота карток",
  "Card spacing":
      "Відступ між картками",
  "Show titles":
      "Показувати назви",
  "Reset to default":
      "Скинути до типових",
  "Apply":
      "Застосувати",
  "Discard":
      "Скасувати зміни",
  "Apply your changes?":
      "Застосувати зміни?",
  "Title {n}":
      "Назва {n}",
  "{count} per row · {gap} px between cards":
      "{count} у ряду · {gap} px між картками",
  "Square":
      "Прямі",
  "{n} px":
      "{n} px",
  "Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.":
      "Зміни спершу видно тут. Застосувати переносить їх на кожен ряд і сітку фільмів і серіалів, для цього профілю.",
  // V-Musik: Personalize (2026-12-12).
  "Personalize":
      "Персоналізувати",
  "Make V-Musik yours":
      "Зробіть V-Musik своїм",
  "Step {n} of {total}":
      "Крок {n} з {total}",
  "Genres":
      "Жанри",
  "Pick the kinds of music you like.":
      "Оберіть стилі музики, які вам подобаються.",
  "Optional: countries whose charts and artists you want to see.":
      "Необов'язково: країни, чиї чарти та виконавців ви хочете бачити.",
  "Pick artists you like: their songs and stations fill your Home.":
      "Оберіть виконавців, які вам подобаються: їхні пісні та станції наповнять вашу Головну.",
  "Search for an artist":
      "Шукати виконавця",
  "{n} picked":
      "Вибрано: {n}",
  "No artists found.":
      "Виконавців не знайдено.",
  "Search for an artist you like.":
      "Знайдіть виконавця, який вам подобається.",
  "Pick genres, artists and countries you like: Home starts from them.":
      "Оберіть жанри, виконавців і країни, які вам подобаються: Головна починається з них.",
  "Your artists":
      "Ваші виконавці",
  "From your picks":
      "З вашого вибору",
  "Based on your picks":
      "За вашим вибором",
  "Top in {country}":
      "Топ: {country}",
  "Pick genres, artists and countries you like":
      "Оберіть жанри, виконавців і країни, які вам подобаються",
  "Genres: {n}":
      "Жанри: {n}",
  "Artists: {n}":
      "Виконавці: {n}",
  "{range} (shown as SDR)": "{range} (показано як SDR)",
  // V-Musik Home chips switch (2026-12-12).
  "My genres":
      "Мої жанри",
  // Stream sources: Same show (2026-12-12).
  "Also on":
      "Також на",
  "Up/Down: browse · OK: watch · Left: sources":
      "Вгору/Вниз: перегляд · OK: дивитися · Ліворуч: джерела",
  "No other channel shows this now.":
      "Жоден інший канал зараз цього не показує.",
  "Load more ({n} more)":
      "Показати ще (ще {n})",
  "Same episode":
      "Та сама серія",
  // Movies / TV Shows: their own search (2026-12-12).
  'Show results in a grid': 'Показати результати сіткою',
  'Show results in rows': 'Показати результати рядами',
  "Search Movies":
      "Пошук фільмів",
  "Search TV Shows":
      "Пошук серіалів",
  // Movies / TV Shows: search in the section (2026-12-12).
  "{n} movies":
      "Фільми: {n}",
  "{n} shows":
      "Серіали: {n}",
  "No movies match this search.":
      "Жоден фільм не відповідає цьому пошуку.",
  "No shows match this search.":
      "Жоден серіал не відповідає цьому пошуку.",
  // TV PiP (2026-12-13)
  "PiP couldn't start on this box.":
      "Не вдалося запустити PiP на цьому пристрої.",
  "Back to VesperTV":
      "Назад до VesperTV",
  "Close PiP":
      "Закрити PiP",
  "Move to another corner":
      "Перемістити в інший кут",
  "Open the page":
      "Відкрити сторінку",
  "PiP closed: another app took the video decoder.":
      "PiP закрито: інший додаток зайняв відеодекодер.",
  "PiP keeps the picture in a corner over your other apps, which Android only allows once VesperTV has \"Display over other apps\": turn it on for VesperTV on the next page, then press PiP again.":
      "PiP тримає зображення в куті поверх інших додатків, а Android дозволяє це лише тоді, коли VesperTV має дозвіл «Показ поверх інших додатків»: увімкніть його для VesperTV на наступній сторінці, потім знову натисніть PiP.",
  "PiP window":
      "Вікно PiP",
  "Playing in PiP":
      "Грає в PiP",
  "Press Home to leave VesperTV. OK on the channel brings it back to full screen.":
      "Натисніть Home, щоб вийти з VesperTV. OK на каналі повертає його на весь екран.",
  "Size":
      "Розмір",
  "Sound off":
      "Звук вимкнено",
  "Sound on":
      "Звук увімкнено",
  "This box has no page to allow Display over other apps, so PiP can't work on it.":
      "На цьому пристрої немає сторінки, щоб дозволити показ поверх інших додатків, тож PiP на ньому не працюватиме.",
  "VesperTV PiP":
      "VesperTV PiP",
  "Voice typing didn't work. Try again, or type.":
      "Голосове введення не спрацювало. Спробуйте ще раз або введіть текст.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols, and its microphone key types what you say. You can change it in Settings > Advanced > Device fixes.":
      "Клавіатура VesperTV друкує пультом: літери, цифри та символи, а її клавіша мікрофона вводить те, що ви кажете. Змінити це можна в Налаштування > Додатково > Виправлення для пристроїв.",
  "Letters, numbers, symbols, and a microphone key where the box can type by voice":
      "Літери, цифри, символи та клавіша мікрофона, якщо пристрій підтримує голосове введення",
  "Letters, numbers and symbols. Fire TV gives apps no voice typing: for the remote's microphone, keep the TV keyboard":
      "Літери, цифри та символи. Fire TV не дає застосункам голосового введення: для мікрофона пульта залиште клавіатуру телевізора",
  // Frost theme (2026-12-14).
  "Frost theme": "Тема «Іній»",
  "Frosted glass panels over a soft glow in your theme colours, or over your Home wallpaper. Just for this profile.":
      "Панелі з матового скла на м’якому сяйві в кольорах вашої теми або на шпалерах головної. Лише для цього профілю.",
  "Remote: {phone}":
      "Пульт: {phone}",
  "Allow {phone} to control VesperTV on this TV?":
      "Дозволити {phone} керувати VesperTV на цьому телевізорі?",
  "Connecting to {tv}…":
      "Підключення до {tv}…",
  "{tv} didn't allow this phone":
      "{tv} не дозволив цей телефон",
  "{tv} is asking about another phone. Try again.":
      "{tv} уже питає про інший телефон. Спробуйте ще раз.",
  "Pick a profile on {tv} first":
      "Спершу виберіть профіль на {tv}",
  "Turn on Play on TV on {tv}":
      "Увімкніть «Відтворити на телевізорі» на {tv}",
  "Not on the same Wi-Fi as {tv}":
      "Не в тій самій мережі Wi-Fi, що й {tv}",
  "Add to Home screen":
      "Додати на головний екран",
  "This phone's home screen doesn't take shortcuts":
      "Головний екран цього телефона не приймає ярлики",
  "Choose a TV":
      "Виберіть телевізор",
  "No TV found on this Wi-Fi. Open VesperTV on your TV.":
      "У цій мережі Wi-Fi телевізор не знайдено. Відкрийте VesperTV на телевізорі.",
  "Sections":
      "Розділи",
  "Edit order":
      "Змінити порядок",
  "Options":
      "Параметри",
  "Recall":
      "Недавні",
  "Round trip":
      "Туди й назад",
  "Press to TV":
      "Натискання → ТБ",
  "Keep at least two tabs":
      "Залиште щонайменше дві вкладки",
  "The same order as the tabs on the TV. Drag a tab under \"In More\" to put it in More.":
      "Той самий порядок, що й вкладки на телевізорі. Перетягніть вкладку під «У Більше», щоб перенести її в Більше.",
  "In More":
      "У Більше",
  "Nothing is playing on the TV":
      "На телевізорі нічого не відтворюється",
  "Arrows and OK":
      "Стрілки та OK",
  "Type for the TV":
      "Введіть для телевізора",
  "Typing on the TV":
      "Введення на телевізорі",
  "Drive VesperTV on your TV from this phone":
      "Керуйте VesperTV на телевізорі з цього телефона",
  "Enter the TV's address":
      "Введіть адресу телевізора",
  "Full screen on the TV":
      "На весь екран на телевізорі",
  "Add this page to your Home screen to keep the remote one tap away.":
      "Додайте цю сторінку на головний екран, щоб пульт був під рукою.",
  "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.":
      "Не вдається з'єднатися з телевізором. Чи відкрито на ньому VesperTV? Якщо його адреса змінилася, знову відскануйте QR-код.",
  "Scan the QR code on your TV: Settings > Backup & devices > Vesper Remote.":
      "Відскануйте QR-код на телевізорі: Налаштування > Резервні копії та пристрої > Vesper Remote.",
  "This TV no longer knows this phone. Scan the QR code on the TV again.":
      "Цей телевізор більше не знає цей телефон. Знову відскануйте QR-код на телевізорі.",
  "This is another TV. Scan the QR code on the TV you want to use.":
      "Це інший телевізор. Відскануйте QR-код на телевізорі, яким хочете керувати.",
  "Vesper Remote uses the Play on TV switch, which is off on this TV.":
      "Vesper Remote використовує перемикач «Відтворити на телевізорі», який на цьому телевізорі вимкнено.",
  "Turn on Play on TV":
      "Увімкнути «Відтворити на телевізорі»",
  "Connect this TV to Wi-Fi to use Vesper Remote.":
      "Під'єднайте цей телевізор до Wi-Fi, щоб користуватися Vesper Remote.",
  "Scan with your phone's camera: it becomes this TV's remote, no app needed.":
      "Відскануйте камерою телефона: він стане пультом цього телевізора, без застосунку.",
  "Your phone and this TV on the same Wi-Fi. Add the page to the phone's Home screen to keep it.":
      "Телефон і цей телевізор в одній мережі Wi-Fi. Додайте сторінку на головний екран телефона, щоб зберегти її.",
  "Vesper Remote uses the Play on TV switch, which is off on this computer.":
      "Vesper Remote використовує перемикач «Відтворити на телевізорі», який на цьому комп'ютері вимкнено.",
  "Connect this computer to your home network to use Vesper Remote.":
      "Під'єднайте цей комп'ютер до домашньої мережі, щоб користуватися Vesper Remote.",
  "Scan with your phone's camera: it becomes this computer's remote, no app needed.":
      "Відскануйте камерою телефона: він стане пультом цього комп'ютера, без застосунку.",
  "Your phone and this computer on the same home network. Add the page to the phone's Home screen to keep it.":
      "Телефон і цей комп'ютер в одній домашній мережі. Додайте сторінку на головний екран телефона, щоб зберегти її.",
  "Windows may ask the first time: allow VesperTV on private networks.":
      "Уперше Windows може запитати: дозвольте VesperTV у приватних мережах.",
  "Each code is new: every phone keeps its own. Play on TV > Forget allowed phones removes them.":
      "Кожен код новий: кожен телефон зберігає свій. «Відтворити на телевізорі» > «Забути дозволені телефони» їх видаляє.",
  "Your phone as the remote: scan a code, no app needed":
      "Телефон як пульт: відскануйте код, без застосунку",
  // Setup through a phone (General).
  "A PIN for the TV (4 digits): it keeps the kids profile closed":
      "PIN-код для телевізора (4 цифри): він тримає дитячий профіль закритим",
  "A child watches too: add a kids profile":
      "Дивиться й дитина: додайте дитячий профіль",
  "Add a playlist first.":
      "Спершу додайте плейлист.",
  "Add the playlist":
      "Додати плейлист",
  "All set!":
      "Усе готово!",
  "Basic or Advanced":
      "Базовий чи розширений",
  "Checking the playlist…":
      "Перевірка плейлиста…",
  "Checking with your provider…":
      "Перевірка в провайдера…",
  "Connect this TV to Wi-Fi first.":
      "Спершу підключіть цей телевізор до Wi-Fi.",
  "Done with groups":
      "Групи готові",
  "EPG (XMLTV) URL (optional)":
      "URL EPG (XMLTV) (необов'язково)",
  "Each choice shows on the TV at once.":
      "Кожен вибір одразу з'являється на телевізорі.",
  "Enjoy VesperTV. Everything is in Settings on the TV.":
      "Приємного перегляду з VesperTV. Усе є в Налаштуваннях на телевізорі.",
  "Finish":
      "Готово",
  "Finish closes the setup on the TV. Everything stays in Settings there.":
      "Готово закриває налаштування на телевізорі. Усе залишається там у Налаштуваннях.",
  "Hide the groups you never watch: a shorter guide, faster on small boxes. Nothing is deleted.":
      "Сховайте групи, які ви ніколи не дивитеся: коротший гід, швидший на невеликих приставках. Нічого не видаляється.",
  "It opens in a new tab. Come back to this one when you are done.":
      "Відкривається в новій вкладці. Поверніться до цієї, коли закінчите.",
  "M3U playlist URL":
      "URL плейлиста M3U",
  "Open the groups page":
      "Відкрити сторінку груп",
  "Pick at least one league.":
      "Оберіть щонайменше одну лігу.",
  "Scan the QR code on the TV: its setup walkthrough > Set up through my phone.":
      "Відскануйте QR-код на телевізорі: його майстер налаштування > Налаштувати через мій телефон.",
  "Scan with your phone's camera, on the same Wi-Fi. The whole setup is on the phone, and each step happens here at once.":
      "Скануйте камерою телефона в тій самій мережі Wi-Fi. Усе налаштування відбувається на телефоні, а кожен крок одразу застосовується тут.",
  "Set up through my phone":
      "Налаштувати через мій телефон",
  "Set up through your phone":
      "Налаштувати через ваш телефон",
  "Setup through your phone uses the Play on TV switch, which is off on this device.":
      "Налаштування через телефон використовує перемикач Відтворити на телевізорі, який вимкнено на цьому пристрої.",
  "Something went wrong. Try again.":
      "Щось пішло не так. Спробуйте ще раз.",
  "The PIN is 4 digits.":
      "PIN-код складається з 4 цифр.",
  "The TV and this page change at once.":
      "Телевізор і ця сторінка змінюються одночасно.",
  "The TV did not answer. Try again.":
      "Телевізор не відповів. Спробуйте ще раз.",
  "The TV's PIN":
      "PIN-код телевізора",
  "The child's name":
      "Ім'я дитини",
  "The leagues you follow: live scores and the channel for each game.":
      "Ліги, за якими ви стежите: результати наживо та канал для кожного матчу.",
  "The setup is closed on {tv}. Pick Set up through my phone on its first setup page to go on.":
      "Налаштування закрито на {tv}. Щоб продовжити, оберіть Налаштувати через мій телефон на його першій сторінці налаштування.",
  "Type a name.":
      "Введіть ім'я.",
  "Use the remote instead":
      "Натомість скористатися пультом",
  "What VesperTV shows when it starts.":
      "Що VesperTV показує під час запуску.",
  "What the kids profile can watch is picked on the TV: Settings > Profiles.":
      "Що може дивитися дитячий профіль, обирається на телевізорі: Налаштування > Профілі.",
  "What your provider gave you: an Xtream Codes login or an M3U link. VesperTV comes with no channels.":
      "Те, що надав вам провайдер: логін Xtream Codes або посилання M3U. VesperTV не містить каналів.",
  "Your name":
      "Ваше ім'я",
  "Your phone":
      "Ваш телефон",
  "skipped":
      "пропущено",
  "{phone} is setting up this TV. Each step shows here.":
      "{phone} налаштовує цей телевізор. Кожен крок показано тут.",
  // News (lib/services/news/).
  "Adds a News tab: headlines from public news feeds for your country and region (Settings > News).":
      "Додає вкладку Новини: заголовки з публічних стрічок новин вашої країни та регіону (Налаштування > Новини).",
  "Adds a News tab: headlines, summaries and pictures from public news feeds (no full articles). OK on a story shows a code to read it on your phone and the live channels from your playlists that carry it.":
      "Додає вкладку Новини: заголовки, короткий зміст і зображення з публічних стрічок (без повних статей). OK на новині показує код, щоб прочитати її на телефоні, і прямі канали з ваших плейлистів, що її показують.",
  "Adds your state, province or region's local news. A region with no outlet of its own reads Google News for that place.":
      "Додає місцеві новини вашого штату, провінції чи регіону. Регіон без власного медіа читає Google Новини для цього місця.",
  "BREAKING":
      "ТЕРМІНОВО",
  "Breaking news":
      "Термінові новини",
  "Climate":
      "Клімат",
  "Economy":
      "Економіка",
  "Entertainment":
      "Розваги",
  "Gaming":
      "Ігри",
  "Headlines from public news feeds, by country and region.":
      "Заголовки з публічних стрічок новин за країною та регіоном.",
  "Health":
      "Здоров'я",
  "Play/Pause: read it or watch it live":
      "Відтворення/Пауза: прочитати або дивитися наживо",
  "National":
      "Країна",
  "News tab":
      "Вкладка Новини",
  "No channel for this story in your playlists.":
      "Немає каналу для цієї новини у ваших плейлистах.",
  "No stories here right now.":
      "Наразі тут немає новин.",
  "Not on a Kids profile":
      "Не в дитячому профілі",
  "OK: read the story · Hold OK: hide this outlet · Outlets and region: Settings > News":
      "OK: читати · Утримуйте OK: приховати це медіа · Медіа й регіон: Налаштування > Новини",
  "Outlets":
      "Медіа",
  "Politics":
      "Політика",
  "Region":
      "Регіон",
  "Scan to read the whole story on your phone":
      "Скануйте, щоб прочитати всю новину на телефоні",
  "Science":
      "Наука",
  "Tech":
      "Технології",
  "This device's country":
      "Країна цього пристрою",
  "Top stories":
      "Головне",
  "Topics":
      "Теми",
  "Where":
      "Де",
  "While VesperTV is open, a small pop-up at the top left when three or more of your outlets put the same story at the top within half an hour. It never takes the remote.":
      "Поки VesperTV відкритий, невелике вікно вгорі ліворуч, коли три або більше ваших медіа ставлять ту саму новину нагору протягом пів години. Воно ніколи не забирає пульт.",
  "Whole country":
      "Уся країна",
  "just now":
      "щойно",
  "{n} h ago":
      "{n} год тому",
  "{n} min ago":
      "{n} хв тому",
  "{outlet} hidden. Settings > News brings it back.":
      "{outlet} приховано. Налаштування > Новини повертають його.",
  // The App Store subscription (lib/services/app_purchase.dart).
  "VesperTV subscription":
      "Підписка VesperTV",
  "Watch your own playlists, guide, Media Hub and Sports Trak on your iPhone, iPad and Apple TV.":
      "Дивіться власні плейлисти, телепрограму, Media Hub і Sports Trak на iPhone, iPad і Apple TV.",
  "Loading prices…":
      "Завантаження цін…",
  "The App Store didn't answer. Check the network and try again.":
      "App Store не відповів. Перевірте мережу й спробуйте ще раз.",
  "Start the free trial":
      "Почати безкоштовний пробний період",
  "{trial}, then {renewal}.":
      "{trial}, потім {renewal}.",
  "Subscribe for {renewal}":
      "Підписатися за {renewal}",
  "Lifetime for {price}":
      "Назавжди за {price}",
  "Lifetime: pay once, no renewals.":
      "Назавжди: один платіж, без поновлень.",
  "Restore Purchases":
      "Відновити покупки",
  "Manage subscription":
      "Керувати підпискою",
  "Terms of Use":
      "Умови використання",
  "Privacy Policy":
      "Політика конфіденційності",
  "Thank you! Enjoy VesperTV.":
      "Дякуємо! Приємного перегляду з VesperTV.",
  "Waiting for approval. VesperTV opens up once it is approved.":
      "Очікує схвалення. VesperTV відкриється, щойно його схвалять.",
  "Nothing to restore on this Apple Account.":
      "На цьому обліковому записі Apple нічого відновлювати.",
  "On Apple TV: Settings > Users and Accounts > your account > Subscriptions.":
      "На Apple TV: Параметри > Користувачі й облікові записи > ваш обліковий запис > Підписки.",
  "Scan to read it on your phone":
      "Скануйте, щоб прочитати на телефоні",
  "Payment is charged to your Apple Account. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the period. Manage or cancel it in your Apple Account settings.":
      "Оплата стягується з вашого облікового запису Apple. Підписка поновлюється автоматично, якщо її не скасовано щонайменше за 24 години до кінця періоду. Керуйте нею або скасуйте її в параметрах облікового запису Apple.",
  "{n}-day free trial":
      "Безкоштовний пробний період: {n} дн.",
  "{n}-week free trial":
      "Безкоштовний пробний період: {n} тиж.",
  "{n}-month free trial":
      "Безкоштовний пробний період: {n} міс.",
  "{n}-year free trial":
      "Безкоштовний пробний період: {n} р.",
  "{price} a year":
      "{price} на рік",
  "{price} a month":
      "{price} на місяць",
  "{price} a week":
      "{price} на тиждень",
  "Not subscribed":
      "Без підписки",
  "Lifetime: thank you!":
      "Назавжди: дякуємо!",
  "Subscribed":
      "Підписку оформлено",
  "Free trial until {date}":
      "Пробний період до {date}",
  "Subscribed until {date}":
      "Підписка до {date}",
  "Videos play with the VesperTV subscription. Start the free trial with Subscription below, or later from Settings > Help.":
      "Відео відтворюються з підпискою VesperTV. Почніть безкоштовний пробний період кнопкою Підписка нижче або пізніше в Налаштування > Довідка.",
  "Subscription":
      "Підписка",
  "Purchases are turned off on this device (Screen Time).":
      "Покупки вимкнено на цьому пристрої (Екранний час).",
  "Open Settings > your name > Subscriptions.":
      "Відкрийте Параметри > ваше ім'я > Підписки.",
  "Regions in {country}":
      "Регіони: {country}",
  "Adds this state, province or region's local news. Pick as many as you like. A region with no outlet of its own reads Google News for that place.":
      "Додає місцеві новини цього штату, провінції чи регіону. Вибирайте скільки завгодно. Регіон без власного медіа читає Google Новини для цього місця.",
  "Regions in other countries":
      "Регіони інших країн",
  "Add a region from another country":
      "Додати регіон з іншої країни",
  "For a region across a border: its local news joins your feed, your country stays the main one.":
      "Для регіону за кордоном: його місцеві новини додаються, ваша країна лишається основною.",
  "Read the full story":
      "Читати всю новину",
  "This story can't be shown here, scan to read it on your phone.":
      "Цю новину не можна показати тут, скануйте, щоб прочитати її на телефоні.",
  "Read on {outlet}":
      "Читати на {outlet}",
  "PiP window style":
      "Стиль вікна PiP",
  "How the player's PiP plays over other apps. Automatic: VesperTV's own window when the box allows Display over other apps, else Android's picture in picture. Google TV's home screen hides VesperTV's window: pick Android's picture in picture there.":
      "Як PiP плеєра грає поверх інших застосунків. Автоматично: вікно VesperTV, коли пристрій дозволяє Показ поверх інших застосунків, інакше картинка в картинці Android. Головний екран Google TV ховає вікно VesperTV: виберіть там картинку в картинці Android.",
  "VesperTV's window":
      "Вікно VesperTV",
  "Android's picture in picture":
      "Картинка в картинці Android",
  "This box doesn't offer it":
      "Цей пристрій цього не пропонує",
  "On this box: {style}.":
      "На цьому пристрої: {style}.",
  "No PiP":
      "Без PiP",
  "Profiles on this device":
      "Профілі на цьому пристрої",
  "The profile in use stays on this device. Switch to another one first.":
      "Профіль, що використовується, лишається на цьому пристрої. Спершу перейдіть на інший.",
  "At least one profile stays on this device.":
      "Принаймні один профіль лишається на цьому пристрої.",
  "Choose the profiles this device offers in \"Who is watching?\" and on Home. The others stay in the sync: their favourites and watch history keep syncing, and they can be shown here again at any time. A profile made on another device shows here from the next start.":
      "Виберіть профілі, які цей пристрій показує в «Хто дивиться?» і на головній. Інші лишаються в синхронізації: їхні вибрані та історія далі синхронізуються, і їх можна будь-коли знову показати тут. Профіль, створений на іншому пристрої, з’явиться тут під час наступного запуску.",
  "Not on this device":
      "Не на цьому пристрої",
  "Show here":
      "Показати тут",
  "It is deleted on every device in sync, also where it is not shown.":
      "Його буде видалено на всіх синхронізованих пристроях, навіть там, де він не показується.",
  "Show \"{name}\" on this device?":
      "Показати «{name}» на цьому пристрої?",
  "This profile is not on this device. Show it here to switch to it.":
      "Цього профілю немає на цьому пристрої. Покажіть його тут, щоб перейти на нього.",
  "Show on this device":
      "Показати на цьому пристрої",
  "The profile in use stays on this device.":
      "Профіль, що використовується, лишається на цьому пристрої.",
  "Off: not in \"Who is watching?\" or on Home here. It keeps syncing.":
      "Вимкнено: немає в «Хто дивиться?» і на головній тут. Далі синхронізується.",
  "Read it":
      "Прочитати вголос",
  "Stop reading":
      "Зупинити читання",
  "Volume up":
      "Гучніше",
  "Volume down":
      "Тихіше",
  "Muted":
      "Без звуку",
  'Box volume':
      "Гучність приставки",
  'VesperTV volume':
      "Гучність VesperTV",
  "VesperTV's volume: {n}%":
      "Гучність VesperTV: {n}%",
  "VesperTV's sound is off":
      "Звук VesperTV вимкнено",
  'Show on its own row': 'Показувати в окремому ряду',
  'Its games of the next 7 days in {tab}, every competition':
      'Її матчі на найближчі 7 днів у {tab}, усі турніри',
  'Touch pad': 'Сенсорна панель',
  'D-pad': 'Хрестовина',
  'Swipe to move, tap for OK': 'Проведіть, щоб рухатися, торкніться для OK',
  "This channel's protection (DRM) couldn't be opened on this device, so its picture can't play. Check that your playlist's keys for it are current; if another app plays it here, please report it with a photo of the technical details below.":
      "Не вдалося відкрити захист (DRM) цього каналу на цьому пристрої, тому його зображення не може відтворитися. Перевірте, чи ключі вашого плейлиста для нього актуальні; якщо інша програма відтворює його тут, повідомте про це з фото технічних подробиць нижче.",
  'This event starts at {time}.': 'Ця подія починається о {time}.',
  'This event starts tomorrow at {time}.': 'Ця подія починається завтра о {time}.',
  'This event starts on {date} at {time}.': 'Ця подія починається {date} о {time}.',
  // Update content at a set time (ContentUpdateTime).
  'Update content at a set time': 'Оновлювати у визначений час',
  'Every playlist and the guide update at this time each day, on every device of your sync (a few minutes apart). Off: only on the schedule above.': 'Кожен плейлист і програма передач оновлюються щодня в цей час на всіх пристроях вашої синхронізації (з різницею в кілька хвилин). Вимкнено: лише за розкладом вище.',
  'No set time': 'Без визначеного часу',
  // Sync: what each device syncs, the mother ship.
  "Its profiles show here once it has synced with this version of VesperTV.": "Його профілі з'являться тут, щойно він синхронізується з цією версією VesperTV.",
  "Your playlists, their guides, channel links and content updates.": "Ваші плейлисти, їхні телегіди, зв'язки каналів і оновлення вмісту.",
  "Favourites & groups": "Обране й групи",
  "Favourites, hidden and own groups, group colours and channel order.": "Обране, приховані й власні групи, кольори груп і порядок каналів.",
  "Where you stopped, Continue Watching, the watch list and recent searches.": "Де ви зупинилися, Продовжити перегляд, список перегляду й нещодавні пошуки.",
  "The look, tabs, Home rows, the guide and every setting not listed here.": "Вигляд, вкладки, ряди Головної, телегід і всі налаштування, яких тут немає.",
  "Audio and subtitle choices, the player, Multiview and startup.": "Вибір звуку й субтитрів, програвач, Multiview і запуск.",
  "Media Hub sources, rows and favourites, and your TMDB key.": "Джерела, ряди й обране Media Hub, а також ваш ключ TMDB.",
  "Leagues, My Teams, channel picks and alerts.": "Ліги, Мої команди, вибрані канали й сповіщення.",
  "Your music library and V-Musik settings.": "Ваша музична бібліотека й налаштування V-Musik.",
  "Locked by the mother ship.": "Заблоковано кораблем-маткою.",
  "Locked by the mother ship ({name}).": "Заблоковано кораблем-маткою ({name}).",
  "Only the mother ship can change another device.": "Лише корабель-матка може змінювати інший пристрій.",
  "Sync {part} again": "Знову синхронізувати: {part}",
  "This device's own {part} will be replaced by the synced one.": "Те, що цей пристрій має в «{part}», буде замінено синхронізованою версією.",
  "The own {part} of {device} will be replaced by the synced one.": "Те, що {device} має в «{part}», буде замінено синхронізованою версією.",
  "At least one profile stays on {device}.": "Принаймні один профіль лишається на {device}.",
  "Make this the mother ship": "Зробити кораблем-маткою",
  "The mother ship can change what every device syncs and lock it. Each device can still change its own unless it is locked.": "Корабель-матка може змінювати, що синхронізує кожен пристрій, і блокувати це. Кожен пристрій і далі може змінювати своє, якщо його не заблоковано.",
  "What this device syncs": "Що синхронізує цей пристрій",
  "What {device} syncs": "Що синхронізує {device}",
  "A part that is off keeps the device's own copy: it isn't sent to your other devices and their changes don't arrive there. Profiles, the parental PIN and sync itself always sync.": "Вимкнена частина зберігає власну копію пристрою: її не надсилають іншим пристроям, і їхні зміни туди не надходять. Профілі, батьківський PIN і сама синхронізація синхронізуються завжди.",
  "This device is the mother ship": "Цей пристрій — корабель-матка",
  "Favourites, groups and history then only match playlists added the same way on each device.": "Обране, групи й історія тоді збігаються лише з плейлистами, доданими однаково на кожному пристрої.",
  "Profiles on {device}": "Профілі на {device}",
  "Lock this device's choices": "Заблокувати вибір цього пристрою",
  "It can't change them itself.": "Він не зможе змінити їх сам.",
  "Mother ship": "Корабель-матка",
  "Keeps its own: {parts}": "Зберігає власне: {parts}",
  // Settings > Sync, its own category (2026-12-17).
  "Sync is off":
      "Синхронізацію вимкнено",
  "Sync is full":
      "Синхронізація заповнена",
  "Syncing…":
      "Синхронізація…",
  "The last sync didn't go through":
      "Остання синхронізація не вдалася",
  "Waiting for the internet":
      "Очікування інтернету",
  "In sync · {time}":
      "Синхронізовано · {time}",
  "Every device on this sync. Remove one you no longer use.":
      "Усі пристрої цієї синхронізації. Вилучіть той, яким більше не користуєтеся.",
  "Who uses VesperTV on this device?":
      "Хто користується VesperTV на цьому пристрої?",
  "Send this device's changes and get the others' now.":
      "Надіслати зміни цього пристрою та отримати зміни інших зараз.",
  "Add a device":
      "Додати пристрій",
  "Show a code to type or scan on the other device.":
      "Показати код, який треба ввести або відсканувати на іншому пристрої.",
  "What this device syncs and which profiles it shows.":
      "Що синхронізує цей пристрій і які профілі він показує.",
  "Where the sync is stored, the recovery code, reset and stop.":
      "Де зберігається синхронізація, код відновлення, скидання та зупинка.",
  "Answer one question to start syncing.":
      "Дайте відповідь на одне запитання, щоб почати синхронізацію.",
  "Just me":
      "Лише я",
  "Only you use VesperTV here. Your setup follows you to your other devices.":
      "Тут VesperTV користуєтеся лише ви. Ваші налаштування переходять на інші ваші пристрої.",
  "My household":
      "Моя родина",
  "Several people use VesperTV here. Everyone's profiles follow to your other devices.":
      "Тут VesperTV користуються кілька людей. Профілі всіх переходять на інші ваші пристрої.",
  "Turn off a part this device keeps to itself.":
      "Вимкніть частину, яку цей пристрій залишає собі.",
  "Which profiles this device shows.":
      "Які профілі показує цей пристрій.",
  "Where the sync is stored":
      "Де зберігається синхронізація",
  "The way back in if you lose all your devices. Keep it somewhere safe.":
      "Спосіб повернутися, якщо ви втратите всі пристрої. Зберігайте його в надійному місці.",
  "Every other device stops syncing until you add it again.":
      "Усі інші пристрої припиняють синхронізацію, доки ви не додасте їх знову.",
  "I have a code from another device":
      "У мене є код з іншого пристрою",
  "Another device already syncs: join it with its code.":
      "Інший пристрій уже синхронізується: приєднайтеся за його кодом.",
  "On the other device, open Settings > Sync > I have a code from another device.":
      "На іншому пристрої відкрийте Налаштування > Синхронізація > У мене є код з іншого пристрою.",
  "This code works for one device, once. Create a new code to add another device.":
      "Цей код діє для одного пристрою, один раз. Створіть новий код, щоб додати інший пристрій.",
  "Sync is on. Your recovery code is in Settings > Sync > Advanced.":
      "Синхронізацію ввімкнено. Код відновлення — у Налаштування > Синхронізація > Додатково.",
  "This device can change what every device syncs.":
      "Цей пристрій може змінювати, що синхронізує кожен пристрій.",
  "Keep your playlists, favourites, settings and where you stopped the same on every device. No account needed.":
      "Тримайте плейлисти, обране, налаштування й місце, де ви зупинилися, однаковими на кожному пристрої. Обліковий запис не потрібен.",
  "Press OK to sync now.":
      "Натисніть OK, щоб синхронізувати зараз.",
  "Both devices stay up to date. On the other device: Settings > Sync > Add a device, then enter its code here.":
      "Обидва пристрої залишаються актуальними. На іншому пристрої: Налаштування > Синхронізація > Додати пристрій, потім введіть його код тут.",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Add one later with its code in Settings > Sync.":
      "Синхронізація тримає плейлисти, обране, налаштування й місце, де ви зупинилися, однаковими на кожному пов'язаному пристрої. Додайте пристрій пізніше за його кодом у Налаштування > Синхронізація.",
  // Settings > Sync > Profiles (2026-12-17).
  "a device":
      "пристрій",
  "Update VesperTV on {names} first":
      "Спершу оновіть VesperTV на: {names}",
  "Syncs with the household":
      "Синхронізується з родиною",
  "Its own sync · not synced yet on this device":
      "Власна синхронізація · на цьому пристрої ще не синхронізовано",
  "Its own sync · {time}":
      "Власна синхронізація · {time}",
  "Its own sync":
      "Власна синхронізація",
  "Its own sync · on 1 device":
      "Власна синхронізація · на 1 пристрої",
  "Its own sync · on {n} devices":
      "Власна синхронізація · на {n} пристроях",
  "Each person's favourites, history and look, and the devices they use.":
      "Обране, історія та вигляд кожної людини, а також пристрої, якими вона користується.",
  "Sync {name} with the household again":
      "Знову синхронізувати {name} з родиною",
  "{name}'s favourites, history and look go back into the household's sync. Their own sync ends on every device.":
      "Обране, історія та вигляд {name} повертаються до синхронізації родини. Власна синхронізація завершується на кожному пристрої.",
  "Give {name} their own sync":
      "Надати {name} власну синхронізацію",
  "{name}'s favourites, history and look will sync on their own. {name}'s devices join it by themselves.":
      "Обране, історія та вигляд {name} синхронізуватимуться окремо. Пристрої {name} приєднаються самі.",
  "The devices {name} uses, and what each one syncs for them.":
      "Пристрої, якими користується {name}, і що кожен із них синхронізує для цієї людини.",
  "Their settings go back into the household's sync.":
      "Налаштування повертаються до синхронізації родини.",
  "Their favourites, history and look sync on their own.":
      "Обране, історія та вигляд синхронізуються окремо.",
  "{name}'s devices":
      "Пристрої {name}",
  "The devices that show {name}. OK on one: what it syncs for {name}.":
      "Пристрої, що показують {name}. OK на одному: що він синхронізує для {name}.",
  "this device":
      "цьому пристрої",
  "Off for everyone on this device":
      "Вимкнено для всіх на цьому пристрої",
  "Change this on that device, or from the mother ship":
      "Змініть це на тому пристрої або з корабля-матки",
  "{name}'s own {part} on {device} will be replaced by the synced one.":
      "Власне «{part}» {name} на {device} буде замінено синхронізованим.",
  "Remove {name} from this device":
      "Вилучити {name} з цього пристрою",
  "Remove {name} from {device}":
      "Вилучити {name} з {device}",
  "{name} no longer shows on {device}. Their settings stay in the sync and on their other devices.":
      "{name} більше не показується на {device}. Налаштування залишаються в синхронізації та на інших пристроях.",
  "{name} on {device}":
      "{name} на {device}",
  "A part that is off keeps {name}'s own copy on {device}: it isn't sent to {name}'s other devices and their changes don't arrive there.":
      "Вимкнена частина зберігає власну копію {name} на {device}: її не надсилають на інші пристрої {name}, і їхні зміни туди не надходять.",
  // Settings > Sync > Profiles: sharing (2026-12-17).
  "Shared profile":
      "Спільний профіль",
  "Shared from another home":
      "Поширено з іншого дому",
  "Change {name}'s key":
      "Змінити ключ {name}",
  "Every TV {name} was shared to stops getting {name}'s favourites and history. {name}'s own devices keep working.":
      "Кожен телевізор, якому поширено {name}, перестає отримувати обране та історію {name}. Пристрої {name} працюють далі.",
  "Remove from this TV":
      "Вилучити з цього телевізора",
  "{name} leaves this TV. Nothing changes in {name}'s own home.":
      "{name} зникає з цього телевізора. У домі {name} нічого не змінюється.",
  "Its settings here go with it. Nothing changes in its own home.":
      "Його налаштування тут зникають разом із ним. У його домі нічого не змінюється.",
  "Share on another TV":
      "Поширити на інший телевізор",
  "Show a code for a TV in another home: only {name} goes there.":
      "Показати код для телевізора в іншому домі: туди потрапить лише {name}.",
  "Stops sharing with every other home's TV at once.":
      "Одразу припиняє поширення на телевізори інших домів.",
  "Remove {name} from that TV":
      "Вилучити {name} з того телевізора",
  "That TV stops getting {name}'s favourites and history. Sharing again needs a new code.":
      "Той телевізор перестає отримувати обране та історію {name}. Щоб поширити знову, потрібен новий код.",
  "Shared to another home":
      "Поширено в інший дім",
  "Add a profile from another home":
      "Додати профіль з іншого дому",
  "Someone shared their profile with this TV: type its code.":
      "Хтось поширив свій профіль на цей телевізор: введіть його код.",
  "On the other TV: Settings > Sync > Add a profile from another home, then type this code.":
      "На іншому телевізорі: Налаштування > Синхронізація > Додати профіль з іншого дому, потім введіть цей код.",
  "Switch to {name}":
      "Перейти до {name}",
  "{name} is on this TV now.":
      "{name} тепер на цьому телевізорі.",
  "That profile is already on {max} devices. Remove it from one of them first.":
      "Цей профіль уже на {max} пристроях. Спершу вилучіть його з одного з них.",
  "Your sync is at its limit of {max} devices. Remove one in Devices to make room.":
      "Ваша синхронізація досягла ліміту в {max} пристроїв. Вилучіть один у розділі «Пристрої», щоб звільнити місце.",
  "That code is wrong or has expired. Ask for a new one on the other TV.":
      "Код неправильний або застарів. Попросіть новий на іншому телевізорі.",
  "Add the profile":
      "Додати профіль",
  // Settings > Sync > Profiles: Kids PIN and guardians (2026-12-17).
  "Remove {name}'s PIN":
      "Вилучити PIN {name}",
  "Leaving {name} then asks this home's PIN only.":
      "Вихід із {name} тоді вимагатиме лише PIN цього дому.",
  "Give {name} a PIN first: that home doesn't know yours.":
      "Спершу дайте {name} PIN: той дім не знає вашого.",
  "Change {name}'s PIN":
      "Змінити PIN {name}",
  "Give {name} their own PIN":
      "Надати {name} власний PIN",
  "Asked when leaving {name}, on every TV. This home's PIN works too.":
      "Запитується під час виходу з {name}, на кожному телевізорі. PIN цього дому теж підходить.",
  "Guardians":
      "Опікуни",
  "a profile":
      "профіль",
  "None yet":
      "Поки нікого",
  "Remove {name} as a guardian":
      "Вилучити {name} з опікунів",
  "{name} then needs the PIN to open {kid}'s page.":
      "{name} тоді потребуватиме PIN, щоб відкрити сторінку {kid}.",
  "A guardian can change what {name} may see, {name}'s PIN and key, on any TV, without the PIN.":
      "Опікун може змінювати, що може бачити {name}, PIN і ключ {name}, на будь-якому телевізорі, без PIN.",
  "OK: remove":
      "OK: вилучити",
  "Add a guardian":
      "Додати опікуна",
  "Who looks after {name}?":
      "Хто наглядає за {name}?",
  // Settings > Sync > Profiles: an old device in the way (2026-12-17).
  "Open Sync > Devices":
      "Відкрити Синхронізація > Пристрої",
  // A playlist that belongs to one profile (2026-12-17).
  "Everyone in this home":
      "Усі в цьому домі",
  "Just me ({name})":
      "Лише я ({name})",
  "Belongs to":
      "Належить",
  "Who is this playlist for?":
      "Для кого цей плейлист?",
  "A playlist for one person shows only on their profile, and goes with them to their other devices.":
      "Плейлист для однієї людини показується лише в її профілі й переходить з нею на інші пристрої.",
  // Sync words for a person alone (2026-12-17).
  "Syncs with your devices":
      "Синхронізується з вашими пристроями",
  "Sync {name} with the others again":
      "Знову синхронізувати {name} з іншими",
  "{name}'s favourites, history and look go back into the main sync. Their own sync ends on every device.":
      "Обране, історія та вигляд {name} повертаються до основної синхронізації. Власна синхронізація завершується на кожному пристрої.",
  "Their settings go back into the main sync.":
      "Налаштування повертаються до основної синхронізації.",
  // AI apps add sources (add_source) and keep only some countries.
  'An AI app wants to add the playlist {name} ({host}).': 'Застосунок ШІ хоче додати плейлист {name} ({host}).',
  'An AI app wants to add the media server {host}.': 'Застосунок ШІ хоче додати медіасервер {host}.',
  'An AI app wants to sign in to Plex on this TV.': 'Застосунок ШІ хоче увійти в Plex на цьому телевізорі.',
  'An AI app wants to add {count} Media Hub add-ons.': 'Застосунок ШІ хоче додати {count} доповнень до Media Hub.',
  'An AI app wants to hide {count} groups of {playlist}.': 'Застосунок ШІ хоче приховати {count} груп із {playlist}.',
  // Settings > Appearance > Live TV > Search in hidden groups (2026-12-17).
  "Search in hidden groups": "Шукати в прихованих групах",
  "Search also finds the channels, movies and shows of the groups you hid. Channels you hid one by one and groups locked with the PIN stay out. Never on a Kids profile. Saved for this viewer.":
      "Пошук також знаходить канали, фільми й серіали з груп, які ви приховали. Канали, приховані поодинці, і групи, заблоковані PIN-кодом, залишаються поза пошуком. Ніколи в дитячому профілі. Зберігається для цього профілю.",
  // The Sync page: tabs and cards, How sync works (2026-12-18).
  "Five short slides, for someone new to sync.":
      "П'ять коротких слайдів для тих, хто ще не синхронізував.",
  "Start syncing":
      "Почати синхронізацію",
  "New to sync? See how it works":
      "Вперше? Подивіться, як це працює",
  "Your sync":
      "Ваша синхронізація",
  "1 device":
      "1 пристрій",
  "{n} devices":
      "Пристроїв: {n}",
  "1 profile":
      "1 профіль",
  "Computer":
      "Комп'ютер",
  "Device":
      "Пристрій",
  "VesperTV {version}":
      "VesperTV {version}",
  "Needs the newer VesperTV for profile syncs":
      "Потрібна новіша версія VesperTV для синхронізації профілів",
  "What it syncs":
      "Що він синхронізує",
  "No device limit.":
      "Без обмеження пристроїв.",
  "With your devices":
      "З вашими пристроями",
  "With the household":
      "З родиною",
  "It syncs with the home that shared it.":
      "Синхронізується з домом, який ним поділився.",
  "Their favourites, history and look sync on their own, to the devices that show this profile.":
      "Обране, історія та вигляд синхронізуються окремо, на пристрої, що показують цей профіль.",
  "Their favourites, history and look sync to all your devices.":
      "Обране, історія та вигляд синхронізуються на всі ваші пристрої.",
  "Their favourites, history and look sync with the rest of the household.":
      "Обране, історія та вигляд синхронізуються з рештою родини.",
  "On {devices}":
      "На: {devices}",
  "Change how {name} syncs":
      "Змінити синхронізацію: {name}",
  "Where it's kept":
      "Де вона зберігається",
  "Recovery":
      "Відновлення",
  "How sync works":
      "Як працює синхронізація",
  "One setup on every device":
      "Одне налаштування на кожному пристрої",
  "Your playlists, favourites and where you stopped watching are the same on each of your devices.":
      "Ваші плейлисти, обране та місце, де ви зупинилися, однакові на кожному пристрої.",
  "Adding a device":
      "Додавання пристрою",
  "On a device that already syncs, choose Add a device. On the new one, choose I have a code, then type it or scan it.":
      "На пристрої, що вже синхронізується, виберіть Додати пристрій. На новому виберіть У мене є код, потім введіть або відскануйте його.",
  "A device can keep parts to itself":
      "Пристрій може залишати частини собі",
  "For example, a phone can keep its own look and still get your playlists and favourites.":
      "Наприклад, телефон може мати власний вигляд і все одно отримувати ваші плейлисти та обране.",
  "A profile syncs with the household, gets its own sync, or is shared with another home.":
      "Профіль синхронізується з родиною, має власну синхронізацію або поширюється в інший дім.",
  "Private":
      "Приватно",
  "Everything is locked on your devices before it leaves, and the server only keeps it locked. No account. It is kept on VesperTV's server (up to {max} devices) or on your own Tuliprox or Dispatcharr.":
      "Усе замикається на ваших пристроях, перш ніж їх покинути, а сервер зберігає лише замкнене. Без облікового запису. Зберігається на сервері VesperTV (до {max} пристроїв) або на вашому власному Tuliprox чи Dispatcharr.",
  // Sync: the profile path in the Profiles tab, why sharing waits (2026-12-18).
  "Type the 16-digit code shown on the other home's TV (its Settings > Sync > the Profiles tab > Change how … syncs > Share on another TV).":
      "Введіть 16-значний код, показаний на телевізорі іншого дому (Налаштування > Синхронізація > вкладка Профілі > Змінити синхронізацію: … > Поширити на інший телевізор).",
  "Sharing and their own sync wait for: {device} (needs the newer VesperTV). Update it or remove it in Devices.":
      "Поширення і власна синхронізація чекають на: {device} (потрібен новіший VesperTV). Оновіть його або вилучіть у Пристроях.",
  "Sharing and their own sync wait for: {devices} (they need the newer VesperTV). Update them or remove them in Devices.":
      "Поширення і власна синхронізація чекають на: {devices} (їм потрібен новіший VesperTV). Оновіть їх або вилучіть у Пристроях.",
  // Settings > Backup & devices > Storage.
  "Clearing posters & pictures…":
      "Видалення постерів і зображень…",
  "Posters & pictures cleared.":
      "Постери й зображення видалено.",
  "No turned-off playlist keeps a catalog here.":
      "Жоден вимкнений плейлист не тримає тут каталог.",
  "Free space from turned-off playlists?":
      "Звільнити місце від вимкнених плейлистів?",
  "The movies, shows and channel lists of playlists that are turned off (about {size}) are deleted. Turn one back on and it downloads them again at its next content update.":
      "Фільми, серіали та списки каналів вимкнених плейлистів (близько {size}) буде видалено. Якщо знову ввімкнути плейлист, він завантажить їх під час наступного оновлення вмісту.",
  "Free space":
      "Звільнити місце",
  "Freeing space…":
      "Звільнення місця…",
  "Turned-off playlists cleared.":
      "Вимкнені плейлисти очищено.",
  "Compacting the databases…":
      "Ущільнення баз даних…",
  "Not enough free space to compact. Free some space first.":
      "Недостатньо вільного місця для ущільнення. Спершу звільніть місце.",
  "The catalog is too big to compact safely on this device. Free space from turned-off playlists instead.":
      "Каталог завеликий, щоб безпечно ущільнити його на цьому пристрої. Натомість звільніть місце від вимкнених плейлистів.",
  "The databases are already compact.":
      "Бази даних уже ущільнені.",
  "{size} saved.":
      "Заощаджено {size}.",
  "This device is low on space. The options below can help.":
      "На цьому пристрої мало місця. Параметри нижче можуть допомогти.",
  "VesperTV uses {size}.":
      "VesperTV займає {size}.",
  "VesperTV uses {size}. Free on this device: {free}.":
      "VesperTV займає {size}. Вільно на цьому пристрої: {free}.",
  "Movies & shows catalog":
      "Каталог фільмів і серіалів",
  "Posters & pictures":
      "Постери й зображення",
  "Channel lists":
      "Списки каналів",
  "Live pause copy (while a channel plays)":
      "Копія паузи ефіру (поки грає канал)",
  "Clear posters & pictures":
      "Видалити постери й зображення",
  "{size}. They download again as they show.":
      "{size}. Вони знову завантажуються, коли з'являються.",
  "Free space from turned-off playlists":
      "Звільнити місце від вимкнених плейлистів",
  "About {size}. Asks first; their catalog downloads again if you turn one back on.":
      "Близько {size}. Спершу питає; їхній каталог завантажиться знову, якщо ввімкнути один із них.",
  "Compact the databases now":
      "Ущільнити бази даних зараз",
  "Rebuilds the catalog and guide files without their free space ({size} free inside them). On a big catalog it can take a minute or two.":
      "Перебудовує файли каталогу й телегіда без вільного місця в них ({size} вільно всередині). З великим каталогом це може тривати хвилину-дві.",
  "For small devices (off unless you turn them on)":
      "Для малих пристроїв (вимкнено, доки ви їх не ввімкнете)",
  "Smaller picture cache (about 60 MB)":
      "Менший кеш зображень (близько 60 МБ)",
  "Saves up to {size}. Posters you haven't seen in a while download again when they show, so a row can show empty cards for a moment.":
      "Заощаджує до {size}. Постери, які ви давно не бачили, знову завантажуються, коли з'являються, тож ряд може на мить показати порожні картки.",
  "Compact automatically when idle":
      "Автоматично ущільнювати під час простою",
  "Keeps the catalog and guide files small. It runs only when VesperTV isn't in use, and only when it takes a few seconds; a longer one is left to Compact the databases now.":
      "Тримає файли каталогу й телегіда малими. Працює лише тоді, коли VesperTV не використовується, і лише якщо це займе кілька секунд; довше ущільнення залишається для «Ущільнити бази даних зараз».",
  "Shorter TV guide":
      "Коротший телегід",
  "Catch-up channels keep only the last 2 hours of the guide. Their past programmes come back after the next guide update when you turn this off.":
      "Канали з catch-up зберігають лише останні 2 години телегіда. Їхні минулі передачі повернуться після наступного оновлення телегіда, коли ви це вимкнете.",
  "Saves about {size}. Catch-up channels keep only the last 2 hours of the guide, so their past programmes show no names. For people who don't use catch-up.":
      "Заощаджує близько {size}. Канали з catch-up зберігають лише останні 2 години телегіда, тож їхні минулі передачі не мають назв. Для тих, хто не користується catch-up.",
  "This device is low on space. {path} can help.":
      "На цьому пристрої мало місця. {path} може допомогти.",
  "What VesperTV keeps on this device, and room to free":
      "Що VesperTV зберігає на цьому пристрої і скільки місця можна звільнити",
  // Own Movies / TV Shows groups, the streaming-service sort.
  "An AI app wants to add {count} titles to your group {group}.":
      "ШІ-застосунок хоче додати {count} назв до вашої групи {group}.",
  "An AI app wants to remove {count} titles from your group {group}.":
      "ШІ-застосунок хоче прибрати {count} назв із вашої групи {group}.",
  "An AI app wants to sort {count} titles into groups by streaming service.":
      "ШІ-застосунок хоче розсортувати {count} назв у групи за стримінговими сервісами.",
  "An AI app wants to hide the provider's categories in {tab}.":
      "ШІ-застосунок хоче приховати категорії провайдера в {tab}.",
  "Sorting titles · {n} of {total}":
      "Сортування назв · {n} з {total}",
  "Other services":
      "Інші сервіси",
  "Not on a streaming service":
      "Немає в жодному стримінговому сервісі",
  "Show the provider's categories again":
      "Знову показати категорії провайдера",
  "Stop sorting titles":
      "Зупинити сортування назв",
  "{group} deleted. Its titles stay in their categories.":
      "{group} видалено. Її назви лишаються у своїх категоріях.",
  "Where-to-watch data by JustWatch (via TMDB), not affiliated with VesperTV.":
      "Дані про те, де дивитися, від JustWatch (через TMDB), не пов’язаного з VesperTV.",
  // Settings > Help > Reset VesperTV (2026-12-18).
  "Your backups and your other devices on the sync stay.":
      "Ваші резервні копії та інші синхронізовані пристрої залишаються.",
  "Reset VesperTV":
      "Скинути VesperTV",
  "Erase this device and start like a fresh install":
      "Стерти цей пристрій і почати як після нового встановлення",
  "Reset VesperTV isn't available on a Kids profile.":
      "Скидання VesperTV недоступне в дитячому профілі.",
  "Reset VesperTV is off while someone helps you through Remote assistance.":
      "Скидання VesperTV вимкнене, поки хтось допомагає вам через віддалену допомогу.",
  "Couldn't erase VesperTV. Nothing was changed.":
      "Не вдалося стерти VesperTV. Нічого не змінено.",
  "Settings, playlists, profiles and their photos":
      "Налаштування, плейлисти, профілі та їхні фото",
  "The TV guide and the movie and show catalogs":
      "Телегід і каталоги фільмів та серіалів",
  "Media Hub sources and every sign-in: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard":
      "Джерела Media Hub і кожен вхід: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard",
  "Recordings and downloads on this device, also those in VesperTV's folder on a USB drive or SD card":
      "Записи й завантаження на цьому пристрої, також ті, що в теці VesperTV на USB-накопичувачі чи SD-картці",
  "Recordings and downloads kept in VesperTV's own storage":
      "Записи й завантаження у власному сховищі VesperTV",
  "Saved pictures, caches and the log":
      "Збережені зображення, кеш і журнал",
  "Your backups ({place})":
      "Ваші резервні копії ({place})",
  "Files on a network folder":
      "Файли в мережевій теці",
  "Files on a USB drive or SD card":
      "Файли на USB-накопичувачі чи SD-картці",
  "Your other devices on the sync":
      "Ваші інші синхронізовані пристрої",
  "Close VesperTV and open it again. It starts like a fresh install.":
      "Закрийте VesperTV і відкрийте знову. Він запуститься як після нового встановлення.",
  "Erases everything VesperTV keeps on this device. It then starts like a fresh install.":
      "Стирає все, що VesperTV зберігає на цьому пристрої. Потім він запускається як після нового встановлення.",
  "What goes":
      "Що буде стерто",
  "What stays":
      "Що залишиться",
  "Make a backup first":
      "Спершу створіть резервну копію",
  "Opens Backup & restore":
      "Відкриває Резервне копіювання та відновлення",
  "Also take this device off the sync":
      "Також вилучити цей пристрій із синхронізації",
  "Frees its place for another device. Your other devices keep everything.":
      "Звільняє його місце для іншого пристрою. Ваші інші пристрої зберігають усе.",
  "Erasing...":
      "Стирання...",
  "Erase and start fresh":
      "Стерти й почати заново",
  "VesperTV starts again on its own.":
      "VesperTV запуститься знову сам.",
  "VesperTV closes. Open it again to start fresh.":
      "VesperTV закриється. Відкрийте його знову, щоб почати заново.",
  "Then close VesperTV and open it again.":
      "Потім закрийте VesperTV і відкрийте знову.",
  "Erase everything on this device?":
      "Стерти все на цьому пристрої?",
  "This can't be undone.":
      "Це не можна скасувати.",
  "Erase":
      "Стерти",
  // Settings > Appearance > Look > Deep blue (2026-12-18).
  "Deep blue":
      "Глибокий синій",
  "The original look on a deep night-sky blue with golden stars, and now and then a shooting star. Turns Frost theme and OLED black off. Just for this profile.":
      "Початковий вигляд на глибокому синьому нічному небі із золотими зірками та час від часу падаючою зіркою. Вимикає тему «Іній» і Чорний OLED. Лише для цього профілю.",
  "ESPN refused the VPN helper too: in your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "ESPN відхилив і помічника VPN: у застосунку VPN виключіть VesperTV VPN helper з VPN (розділене тунелювання).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the VPN helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN відхилив це з'єднання. VPN часто блокують: спробуйте інший сервер VPN, вимкніть VPN або додайте помічника VPN (Налаштування > Sports Trak) і виключіть його з VPN.",
  "Your VPN's address is blocked by the scores service. Add the free VesperTV VPN helper: it asks for the scores on your own connection, while VesperTV and your channels stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Сервіс результатів блокує адресу вашого VPN. Додайте безкоштовного помічника VPN VesperTV: він запитує результати через ваше власне з'єднання, а VesperTV і канали лишаються у VPN. Потім виключіть його з VPN у застосунку VPN.",
  "Your VPN's address is blocked by the music service. Add the free VesperTV VPN helper: it looks songs up on your own connection, while VesperTV and your music stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Музичний сервіс блокує адресу вашого VPN. Додайте безкоштовного помічника VPN VesperTV: він шукає пісні через ваше власне з'єднання, а VesperTV і музика лишаються у VPN. Потім виключіть його з VPN у застосунку VPN.",
  "Your VPN helper only does scores. Update it so V-Musik can look songs up through it too.":
      "Ваш помічник VPN вміє лише результати. Оновіть його, щоб V-Musik теж шукав пісні через нього.",
  "The VPN helper is installed but still inside the VPN. In your VPN app, leave VesperTV VPN helper out of the VPN: look for split tunneling, apps to bypass or exclude apps.":
      "Помічника VPN встановлено, але він досі у VPN. У застосунку VPN виключіть VesperTV VPN helper з VPN: шукайте розділене тунелювання, обхід застосунків або виключення застосунків.",
  "Add the VPN helper":
      "Додати помічника VPN",
  "Update the VPN helper":
      "Оновити помічника VPN",
  "Open VPN settings":
      "Відкрити налаштування VPN",
  "Open your VPN app and look for split tunneling (apps to bypass).":
      "Відкрийте застосунок VPN і знайдіть розділене тунелювання (обхід застосунків).",
  "Music refused on this VPN":
      "Музику відхилено в цьому VPN",
  "VPN helper installed":
      "Помічника VPN встановлено",
  "ESPN, where Sports Trak gets its scores, and V-Musik's song lookups refuse most VPN servers. The free VesperTV VPN helper is a small separate app: leave it out of your VPN (split tunneling) and those requests skip the VPN, while VesperTV, your channels and your music stay in it. It only does that, only for VesperTV.":
      "ESPN, звідки Sports Trak бере результати, і пошук пісень V-Musik відхиляють більшість серверів VPN. Безкоштовний помічник VPN VesperTV — це маленький окремий застосунок: виключіть його з VPN (розділене тунелювання), і ці запити обходитимуть VPN, а VesperTV, канали й музика лишаться в ньому. Він робить лише це, лише для VesperTV.",
  "The VPN helper is installed. In your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "Помічника VPN встановлено. У застосунку VPN виключіть VesperTV VPN helper з VPN (розділене тунелювання).",
  "A QR code for a phone on the same Wi-Fi: live charts of the stream playing on this TV (download speed against what it needs, buffer, freezes, reconnects, source switches), the last 5, 15 or 60 minutes. The player's Stream info shows the same code.":
      "QR-код для телефона в тій самій мережі Wi-Fi: графіки наживо потоку, що грає на цьому телевізорі (швидкість завантаження порівняно з тим, що йому потрібно, буфер, зависання, повторні підключення, зміни джерела), за останні 5, 15 або 60 хвилин. Інформація про потік у програвачі показує той самий код.",
  "Channel":
      "Канал",
  "Connections in use":
      "Підключення в користуванні",
  "Delivery vs real time":
      "Доставка порівняно з реальним часом",
  "Frozen picture":
      "Застигле зображення",
  "Live charts of the stream playing here":
      "Графіки наживо потоку, що грає тут",
  "Live charts on your phone (same Wi-Fi)":
      "Графіки наживо на телефоні (та сама Wi-Fi)",
  "Longest wait for data (60 s)":
      "Найдовше очікування даних (60 с)",
  "Nothing is playing on the TV.":
      "На телевізорі нічого не грає.",
  "Nothing yet.":
      "Поки нічого.",
  "Picture changed":
      "Зображення змінилося",
  "Rebuffer":
      "Буферизація",
  "Reconnect":
      "Повторне підключення",
  "Restart loop":
      "Цикл перезапусків",
  "Scan the code with a phone on the same Wi-Fi: it shows the stream playing on this TV, live: download speed against what the stream needs, the buffer, waits, freezes, reconnects and source switches, over the last 5, 15 or 60 minutes. Nothing leaves your home network, and it stops by itself 15 minutes after the phone closes it.":
      "Відскануйте код телефоном у тій самій мережі Wi-Fi: він показує наживо потік, що грає на цьому телевізорі: швидкість завантаження порівняно з тим, що потрібно потоку, буфер, очікування, зависання, повторні підключення та зміни джерела, за останні 5, 15 або 60 хвилин. Ніщо не залишає вашу домашню мережу, і панель зупиняється сама через 15 хвилин після того, як телефон її закриє.",
  "Screen":
      "Екран",
  "Source switch":
      "Зміна джерела",
  "Source switch in the stream":
      "Зміна джерела в потоці",
  "Stop the dashboard":
      "Зупинити панель",
  "Stream dashboard":
      "Панель потоку",
  "Stream dashboard on your phone":
      "Панель потоку на телефоні",
  "The TV stopped the dashboard. Open it again on the TV.":
      "Телевізор зупинив панель. Відкрийте її знову на телевізорі.",
  "Time jump":
      "Стрибок часу",
  "Waiting for the TV…":
      "Чекаю на телевізор…",
  "What happened":
      "Що сталося",
  "Average":
      "Середнє",
  "Highest":
      "Максимум",
  "Lowest":
      "Мінімум",
  "Compare":
      "Порівняти",
  "Live charts":
      "Графіки наживо",
  "Longest wait for data":
      "Найдовше очікування даних",
  "Played for {time}":
      "Відтворювалось {time}",
  "Switch to another source of this channel to compare them here.":
      "Перемкніться на інше джерело цього каналу, щоб порівняти їх тут.",
  "Bits per pixel":
      "Біт на піксель",
  "Copy {n}":
      "Копія {n}",
  "Data per pixel per frame: higher = less compressed. Compare it between copies with the same frame rate, or read it with fps.":
      "Дані на піксель на кадр: більше = менше стиснення. Порівнюйте між копіями з однаковою частотою кадрів або читайте разом із fps.",
  "{n} min":
      "{n} хв",
  "Add {name} to":
      "Додати {name} до",
  "Added to {group}":
      "Додано до {group}",
  "Already in {group}":
      "Уже в {group}",
  "Your own groups are full: remove some titles first.":
      "Ваші групи заповнені: спершу приберіть кілька назв.",
  "{group} created. Hold OK on a movie or show > Add to group… to add titles.":
      "{group} створено. Утримуйте OK на фільмі чи серіалі > Додати до групи…, щоб додати назви.",
  "These channels can't be moved here.":
      "Ці канали не можна перемістити сюди.",
  "Favourites are sorted A–Z: pick Revert to original order to move.":
      "Обране відсортовано від А до Я: виберіть Повернути початковий порядок, щоб переміщувати.",
  "The ticked channels aren't in this group.":
      "Позначених каналів немає в цій групі.",
  "Move {count} channels to":
      "Перемістити {count} каналів до",
  "{count} moved to {group}":
      "{count} переміщено до {group}",
  "Hide these groups":
      "Приховати ці групи",
  "{count} groups hidden":
      "Приховано груп: {count}",
  "Groups are sorted A–Z: switch to Provider order to move.":
      "Групи відсортовано від А до Я: перемкніть на Порядок провайдера, щоб переміщувати.",
  "Switch {tv} to your profile first, then try again.":
      "Спершу перемкніть {tv} на свій профіль, а потім спробуйте ще раз.",
  "{phone} wants to play for {profile}. Switch to {profile} first.":
      "{phone} хоче відтворити щось для профілю {profile}. Спершу перемкніть на {profile}.",
  "another profile":
      "інший профіль",
};

/// The texts that name debrid, torrent, usenet or Stremio-style add-on
/// services: never in an App Store build (`kAppStoreBinary`, lib/l10n/l10n.dart;
/// App Review 2.5.19, 2026-12-03).
const Map<String, String> kUkStreams = {
  "Catalogs from Cinemeta": "Каталоги з Cinemeta",
  "Posters and episode details may still use Cinemeta when this is off.":
      "Постери та дані епізодів можуть і далі використовувати Cinemeta, коли це вимкнено.",
  "The Media Hub tab shows films and series from sources you add here. Any source that follows the catalog/stream add-on format works; a source that only offers streams by IMDb id gets its posters and episodes from Cinemeta. Only direct video links are played; torrent links are ignored.":
      "Вкладка Media Hub показує фільми й серіали з джерел, які ви тут додаєте. Підійде будь-яке джерело у форматі додатків catalog/stream; джерело, що пропонує лише потоки за ID IMDb, бере постери та епізоди з Cinemeta. Відтворюються лише прямі відеопосилання; торент-посилання ігноруються.",
  "Debrid accounts": "Облікові записи debrid",
  "To watch with your Real-Debrid or TorBox account, add a Media Hub source that uses it, such as Torrentio or AIOStreams set up with your debrid key. Its movies and shows then appear in the Media Hub.":
      "Щоб дивитися з вашим обліковим записом Real-Debrid або TorBox, додайте джерело Media Hub, яке його використовує, наприклад Torrentio або AIOStreams, налаштований з вашим ключем debrid. Його фільми й серіали тоді з'являться в Media Hub.",
  "Optional. Some debrid sources answer Play with a short \"being downloaded\" video while your account fetches the title. With your key here, VesperTV asks your account directly and puts a \"Ready\" tag on the poster as soon as the title is there. Without a key it still works: VesperTV asks the source again every minute.":
      "Необов'язково. Деякі джерела debrid відповідають на «Відтворити» коротким відео «завантажується», поки ваш обліковий запис отримує назву. З вашим ключем тут VesperTV питає ваш обліковий запис напряму й ставить позначку «Готово» на постер, щойно назва там. Без ключа теж працює: VesperTV питає джерело знову щохвилини.",
  "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Kept in VesperTV and only used to read your downloads list.":
      "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Зберігається у VesperTV і використовується лише для читання списку ваших завантажень.",
  "Real-Debrid API token": "Токен API Real-Debrid",
  "TorBox API key": "Ключ API TorBox",
  "Check your source or debrid account (plan limits, active downloads), or pick another stream.":
      "Перевірте джерело або обліковий запис debrid (ліміти тарифу, активні завантаження) чи виберіть інший потік.",
  "Import from Stremio": "Імпорт зі Stremio",
  "Couldn't reach Stremio. Check your internet connection.":
      "Не вдалося зв'язатися зі Stremio. Перевірте інтернет-з'єднання.",
  "Couldn't read your Stremio add-ons. Try again.":
      "Не вдалося прочитати ваші додатки Stremio. Спробуйте ще раз.",
  "Copy the add-ons from your Stremio account. Nothing is changed on your Stremio account.":
      "Скопіюйте додатки з вашого облікового запису Stremio. У вашому обліковому записі Stremio нічого не змінюється.",
  "Then sign in to Stremio there. This page continues on its own.":
      "Потім увійдіть там у Stremio. Ця сторінка продовжить сама.",
  "Your Stremio account has no add-ons VesperTV can copy.":
      "У вашому обліковому записі Stremio немає додатків, які VesperTV може скопіювати.",
  "Your Stremio add-ons. Untick any you don't want.":
      "Ваші додатки Stremio. Зніміть позначку з тих, які вам не потрібні.",
  "Show Cinemeta catalog": "Показувати каталог Cinemeta",
  "Show the default Popular, New and Featured rows and Cinemeta search results. Turn off to browse only your own catalogs. Posters and episode details may still use Cinemeta.":
      "Показувати стандартні рядки «Популярне», «Нове» та «Рекомендоване» й результати пошуку Cinemeta. Вимкніть, щоб переглядати лише власні каталоги. Постери та дані епізодів можуть і далі використовувати Cinemeta.",
  "A link, Stremio, a media server or Trakt / Simkl":
      "Посилання, Stremio, медіасервер або Trakt / Simkl",
  "By luckynumb3rs (stremio-perfect-setup). Its tiles show once your AIOMetadata has the same catalogs.":
      "Від luckynumb3rs (stremio-perfect-setup). Його плитки з'являються, щойно ваш AIOMetadata має ті ж каталоги.",
  "Torrents only": "Лише торенти",
  "Only torrent links were found, and {app} can't play torrents. Turn on a debrid service (Real-Debrid, TorBox…) in the add-on's settings so it sends direct links.":
      "Знайдено лише торент-посилання, а {app} не відтворює торенти. Увімкни debrid-сервіс (Real-Debrid, TorBox…) у налаштуваннях додатка, щоб він давав прямі посилання.",
  "Usenet only": "Лише usenet",
  "Only usenet streams were found, and {app} plays usenet on Android only for now. Here, set the add-on to a usenet service that sends links (TorBox, Easynews, NzbDAV…).":
      "Знайдено лише потоки usenet, а {app} поки що відтворює usenet лише на Android. Тут налаштуйте в додатку сервіс usenet, який надсилає посилання (TorBox, Easynews, NzbDAV…).",
  "Opening the usenet file…": "Відкриття файлу usenet…",
  "New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta's catalog.":
      "Нові цифрові релізи фільмів і серіалів у Media Hub, з будь-яким доповненням, що відтворює назви з IMDb. Працює з каталогом Cinemeta або без нього.",
  // V-Musik's account and import, and Android-only YouTube texts.
  "On Fire TV sticks, a trailer that needs YouTube's own player plays full screen.":
      "На Fire TV Stick трейлер, якому потрібен плеєр YouTube, відтворюється на весь екран.",
  "On: {app} can learn buttons like TV, YouTube or Prime. They keep their usual job outside {app}.":
      "Увімк.: {app} може вивчити кнопки на кшталт TV, YouTube чи Prime. Поза {app} вони виконують свою звичайну роль.",
  "Off: to use buttons like TV, YouTube or Prime, turn on \"{name}\" in Android's Accessibility settings.":
      "Вимк.: щоб використовувати кнопки на кшталт TV, YouTube чи Prime, увімкніть «{name}» у налаштуваннях спеціальних можливостей Android.",
  "To use buttons like TV, YouTube or Prime, add the free \"{name}\" add-on, a small separate app. Press OK to download and install it.":
      "Щоб користуватися кнопками TV, YouTube чи Prime, додайте безкоштовний додаток «{name}» — невеликий окремий застосунок. Натисніть OK, щоб завантажити й установити його.",
  "YouTube won't play trailers on this connection: it asks to confirm you're not a bot. Using a VPN? Try another server, or turn it off.":
      "YouTube не відтворює трейлери на цьому з’єднанні: просить підтвердити, що ти не бот. Користуєшся VPN? Спробуй інший сервер або вимкни його.",
  "Import from Spotify":
      "Імпорт зі Spotify",
  "A public Spotify playlist or album: its songs are found on YouTube Music and saved as your playlist.":
      "Публічний плейлист або альбом зі Spotify: його пісні знаходяться в YouTube Music і зберігаються як ваш плейлист.",
  "Spotify link":
      "Посилання на Spotify",
  "Spotify playlist or album link":
      "Посилання на плейлист або альбом у Spotify",
  "That isn't a Spotify playlist or album link.":
      "Це не посилання на плейлист чи альбом у Spotify.",
  "Couldn't read that Spotify link. Is the playlist public?":
      "Не вдалося прочитати це посилання Spotify. Плейлист публічний?",
  "Turns loud songs down to YouTube Music's level.":
      "Робить гучні пісні тихішими, до рівня YouTube Music.",
  "From YouTube Music.":
      "З YouTube Music.",
  "YouTube Music didn't answer. Check the connection and try again.":
      "YouTube Music не відповідає. Перевірте з’єднання та спробуйте ще раз.",
  "YouTube Music didn't answer. Try again.":
      "YouTube Music не відповідає. Спробуйте ще раз.",
  "The music service is refusing this network: it asks to confirm you're not a bot. Try another network, like your phone's hotspot or a VPN. Already on a VPN? Try another server.":
      "Музичний сервіс відхиляє цю мережу: просить підтвердити, що ви не бот. Спробуйте іншу мережу, наприклад точку доступу телефона або VPN. Уже користуєтеся VPN? Спробуйте інший сервер.",
  "Removes the V-Musik tab (music from YouTube Music).":
      "Прибирає вкладку V-Musik (музика з YouTube Music).",
  "Spotify shows a playlist's first 100 songs: the rest weren't imported.":
      "Spotify показує лише перші 100 пісень плейлиста: решту не імпортовано.",
  "Signed out of YouTube Music on this device.":
      "Ви вийшли з YouTube Music на цьому пристрої.",
  "YouTube Music account":
      "Обліковий запис YouTube Music",
  "Signed in to YouTube Music":
      "Виконано вхід у YouTube Music",
  "Add songs played here to my YouTube history":
      "Додавати пісні, відтворені тут, до моєї історії YouTube",
  "YouTube Music's own Quick picks then learn from what you play in V-Musik.":
      "Тоді Швидкий вибір у YouTube Music вчиться з того, що ви слухаєте у V-Musik.",
  "YouTube Music signed this device out. Sign in again to see your own music.":
      "YouTube Music завершив сеанс на цьому пристрої. Увійдіть знову, щоб бачити свою музику.",
  "Optional: sign in to see your own Quick picks and mixes, liked songs, playlists, albums and artists from YouTube Music.":
      "Необов'язково: увійдіть, щоб бачити власний Швидкий вибір і мікси, улюблені пісні, плейлисти, альбоми та виконавців з YouTube Music.",
  "Checking with YouTube Music…":
      "Перевірка в YouTube Music…",
  "Sign in to YouTube Music for {tv}":
      "Увійдіть у YouTube Music для {tv}",
  "Link YouTube Music on {tv}":
      "Підключіть YouTube Music на {tv}",
  "Your YouTube Music playlists":
      "Ваші плейлисти YouTube Music",
  "Your YouTube Music albums":
      "Ваші альбоми YouTube Music",
  "Artists you follow on YouTube Music":
      "Виконавці, на яких ви підписані в YouTube Music",
  "YouTube Music account, bars, sound":
      "Обліковий запис YouTube Music, панелі, звук",
  "Your whole library, one playlist, or through YouTube Music":
      "Уся ваша бібліотека, один плейлист або через YouTube Music",
  "Importing from Spotify: {n} of {total}":
      "Імпорт зі Spotify: {n} з {total}",
  "Your whole Spotify library":
      "Уся ваша бібліотека Spotify",
  "Liked Songs, every playlist, saved albums and artists, from Spotify's own data download.":
      "Улюблені пісні, усі плейлисти, збережені альбоми та виконавці, з власного завантаження даних Spotify.",
  "Through your YouTube Music account":
      "Через ваш обліковий запис YouTube Music",
  "A transfer service copies Spotify to YouTube Music; sign in here and it shows in Library.":
      "Служба перенесення копіює Spotify до YouTube Music; увійдіть тут, і це з'явиться в Бібліотеці.",
  "That isn't Spotify's data download. Pick the ZIP from Spotify's email.":
      "Це не завантаження даних Spotify. Виберіть ZIP з листа від Spotify.",
  "V-Musik finds every song on YouTube Music and fills your Library: Liked Songs, playlists, saved albums and artists. Nothing is sent to VesperTV, and no Spotify sign-in is needed.":
      "V-Musik знаходить кожну пісню в YouTube Music і наповнює вашу Бібліотеку: улюблені пісні, плейлисти, збережені альбоми та виконавців. Нічого не надсилається до VesperTV, а входити в Spotify не потрібно.",
  "1. Ask Spotify for your data":
      "1. Попросіть у Spotify свої дані",
  "On spotify.com: Account > Privacy > Download your data. Tick Account data and ask for it. Spotify emails you a link when it's ready; it can take a few days.":
      "На spotify.com: Account > Privacy > Download your data. Позначте Account data і надішліть запит. Spotify надішле вам посилання електронною поштою, коли все буде готове; це може зайняти кілька днів.",
  "Spotify's privacy page":
      "Сторінка конфіденційності Spotify",
  "Scan this with your phone, on the same Wi-Fi, and pick the ZIP from Spotify's email.":
      "Відскануйте це телефоном, у тій самій мережі Wi-Fi, і виберіть ZIP з листа від Spotify.",
  "The ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "ZIP з листа від Spotify (my_spotify_data.zip) або файли JSON усередині нього.",
  "Start my Quick picks from what I played on Spotify":
      "Побудувати мій Швидкий вибір на тому, що відтворювалося у Spotify",
  "Also add them to my YouTube Music account":
      "Додати їх також до мого облікового запису YouTube Music",
  "Liked Songs and playlists, so the YouTube Music app has them too.":
      "Улюблені пісні та плейлисти, щоб вони були й у застосунку YouTube Music.",
  "Each song is looked up on YouTube Music, so a big library takes a while ({n} songs). You can leave this page: it carries on while VesperTV is open.":
      "Кожна пісня шукається в YouTube Music, тому велика бібліотека потребує часу ({n} пісень). Ви можете залишити цю сторінку: імпорт триває, поки VesperTV відкритий.",
  "Finding your songs on YouTube Music: {n} of {total}":
      "Пошук ваших пісень у YouTube Music: {n} з {total}",
  "Adding to your YouTube Music account: {n} of {total}":
      "Додавання до вашого облікового запису YouTube Music: {n} з {total}",
  "{found} of {total} songs found on YouTube Music.":
      "Знайдено {found} з {total} пісень у YouTube Music.",
  "Your Quick picks start from what you played on Spotify.":
      "Ваш Швидкий вибір починається з того, що ви слухали у Spotify.",
  "On your YouTube Music account: {liked} liked songs, {playlists} playlists.":
      "У вашому обліковому записі YouTube Music: {liked} улюблених пісень, {playlists} плейлистів.",
  "YouTube Music stopped answering part way. Import the same file again later: only what's missing is added.":
      "YouTube Music перестав відповідати на півдорозі. Імпортуйте той самий файл пізніше: додається лише те, чого бракує.",
  "Not found on YouTube Music ({n})":
      "Не знайдено в YouTube Music ({n})",
  "1. Copy Spotify to YouTube Music":
      "1. Скопіюйте Spotify до YouTube Music",
  "A transfer service such as TuneMyMusic or Soundiiz copies your Spotify playlists and liked songs to your YouTube Music account. Do it on your phone or computer. Their free plans copy a limited number of songs.":
      "Служба перенесення, як-от TuneMyMusic або Soundiiz, копіює ваші плейлисти та улюблені пісні зі Spotify до вашого облікового запису YouTube Music. Зробіть це на телефоні або комп'ютері. Їхні безкоштовні плани копіюють обмежену кількість пісень.",
  "2. Sign in to YouTube Music here":
      "2. Увійдіть тут у YouTube Music",
  "Your YouTube Music playlists, albums and artists show in Library, with Liked Music among the playlists.":
      "Ваші плейлисти, альбоми та виконавці YouTube Music з'являться в Бібліотеці, а серед плейлистів — улюблені пісні.",
  "Send your Spotify data to {tv}":
      "Надіслати ваші дані Spotify на {tv}",
  "Pick the ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Виберіть ZIP з листа від Spotify (my_spotify_data.zip) або файли JSON усередині нього.",
  "Signed out by YouTube Music: sign in again":
      "YouTube Music вийшов з вашого облікового запису: увійдіть знову",
  "V-Musik downloads no songs: they play from YouTube Music.":
      "V-Musik не завантажує пісні: вони грають з YouTube Music.",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Add-ons, by their link (it ends with manifest.json). Several links at once work too.":
      "Додатки за їхнім посиланням (воно закінчується на manifest.json). Кілька посилань одразу теж працюють.",
  "Import from Stremio: sign in once, then pick your add-ons.":
      "Імпорт зі Stremio: увійдіть один раз, потім оберіть свої додатки.",
  "V-Musik is the music tab. Sign in for your own quick picks, playlists and library, or bring your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik — вкладка з музикою. Увійдіть, щоб мати власні швидкі добірки, плейлисти та бібліотеку, або перенесіть свої плейлисти зі Spotify. Обидва кроки необов'язкові й залишаються в налаштуваннях V-Musik.",
  "V-Musik is the music tab. Connect your YouTube Music account to bring in your quick picks, playlists, likes and library, or import your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik — вкладка з музикою. Під'єднайте свій обліковий запис YouTube Music, щоб перенести швидкі добірки, плейлисти, вподобане та бібліотеку, або імпортуйте свої плейлисти зі Spotify. Обидва кроки необов'язкові й залишаються в налаштуваннях V-Musik.",
  "Connect YouTube Music":
      "Під'єднати YouTube Music",
};
