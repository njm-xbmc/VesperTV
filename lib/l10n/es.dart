/// Spanish UI strings, keyed by the English text in the code (see l10n.dart).
///
/// Neutral (Latin American) Spanish. TV labels are often narrow, so short
/// forms are used on purpose (ACT., PJ/G/P for standings, etc.). Keep every
/// `{placeholder}` exactly as in the key. `{s}` is an English-style plural
/// "s" filled in by the code; Spanish plurals don't always work that way
/// (canal/canales), so those strings are phrased to avoid it.
const Map<String, String> kEs = {
  'Channel link':
      'Enlace del canal',
  'Copy link':
      'Copiar enlace',
  'Link copied':
      'Enlace copiado',
  'Channel not found for this link':
      'No se encontró ningún canal para este enlace',
  'Title not found for this link':
      'No se encontró ningún título para este enlace',
  "Titles opened from other apps":
      "Títulos abiertos desde otras apps",
  "When another app (a launcher such as Vesper Home) opens a movie or show that both Media Hub and your playlists have: ask each time, or open its Media Hub page or its playlist page right away. A title only one of them has opens there.":
      "Cuando otra app (un lanzador como Vesper Home) abre una película o serie que tienen tanto Media Hub como tus listas: preguntar cada vez, o abrir enseguida su página de Media Hub o su página en la lista. Un título que solo tiene uno de los dos se abre allí.",
  "My playlists":
      "Mis listas",
  'Opening this link on an Android device with VesperTV plays this channel. Use it in a remote or automation app.':
      'Al abrir este enlace en un dispositivo Android con VesperTV se reproduce este canal. Úsalo en una app de control remoto o automatización.',
  "New episodes": "Nuevos episodios",
  "Notify me": "Avisarme",
  "NEW": "NUEVO",
  "Airs today": "Se emite hoy",
  "Airs tomorrow": "Se emite mañana",
  "Airs in {count} days": "Se emite en {count} días",
  "{code} is available": "{code} está disponible",
  "{count} new episodes - {code} is available":
      "{count} episodios nuevos - {code} está disponible",
  "You'll be told when a new episode is out":
      "Te avisaremos cuando salga un nuevo episodio",
  "New episode alerts off for this show":
      "Avisos de nuevos episodios desactivados para esta serie",
  "This show's Media Hub source was removed.":
      "La fuente de Media Hub de esta serie se eliminó.",
  "Discord": "Discord",
  "Direct support through Discord": "Soporte directo en Discord",
  "Questions, help with setup, feature ideas and release news: join the VesperTV community on Discord.":
      "Preguntas, ayuda con la configuración, ideas y novedades: únete a la comunidad de VesperTV en Discord.",
  "VesperTV is free, with no ads. See how you can help keep it running.":
      "VesperTV es gratis y sin anuncios. Descubre cómo ayudar a mantenerlo.",
  "Show a test popup": "Mostrar una ventana de prueba",
  "A sample goal alert for 8 seconds.":
      "Un aviso de gol de ejemplo durante 8 segundos.",
  "Guide": "Guía",
  "Live TV guide layout, full-screen video, compact rows":
      "Diseño de la guía, vídeo a pantalla completa, filas compactas",
  "{n} titles": "{n} títulos",
  "No game at this time": "No hay partido a esta hora",
  "Wide cards": "Tarjetas anchas",
  "Movies and TV Shows rows show bigger 16:9 cards with the backdrop. A title without one shows its poster until the provider sends it.":
      "Las filas de Películas y Series muestran tarjetas 16:9 más grandes con la imagen de fondo. Un título sin ella muestra su póster hasta que el proveedor la envíe.",
  "Open groups as expanded catalog": "Abrir grupos como catálogo ampliado",
  "Movies and TV Shows groups open the full poster grid instead of the rows.":
      "Los grupos de Películas y Series abren la cuadrícula completa de carteles en lugar de las filas.",
  "Compact guide": "Guía compacta",
  "Shorter Timeline rows so more channels fit in the same space.":
      "Filas más cortas en la línea de tiempo para ver más canales.",
  "Preview on highlight": "Vista previa al resaltar",
  "The channel you stop on plays in the preview and in Home's mini player, without pressing OK. OK again opens it full screen.":
      "El canal en el que te detienes se reproduce en la vista previa y en el minirreproductor de Inicio, sin pulsar OK. OK otra vez lo abre en pantalla completa.",
  "Transparent popups": "Ventanas transparentes",
  "Reminders and goal alerts lose their background and outline, keeping only the logo and text.":
      "Los recordatorios y avisos de gol pierden el fondo y el contorno, y conservan solo el logo y el texto.",
  "Use with playlist": "Usar con la lista",
  "Save EPG URL": "Guardar URL de la guía",
  "Custom EPG URL saved.": "URL de guía propia guardada.",
  "Custom EPG URL cleared.": "URL de guía propia borrada.",
  "Pick a playlist, then paste a third-party XMLTV link. Leave it blank to use the guide of that playlist. A channel is only filled in when the ids in the feed match the playlist.":
      "Elige una lista y pega un enlace XMLTV de terceros. Déjalo vacío para usar la guía de la lista. Solo se completa un canal si los ids de la fuente coinciden con los de la lista.",
  // Sports Trak quality preference (moved from the league bar).
  "Prefer higher-quality channels among game matches":
      "Preferir los canales de mayor calidad que coincidan con el partido",
  "On by default. Your saved channel choices still come first. Turn this off to keep the usual match order. Saved for this viewer.":
      "Activado de forma predeterminada. Tus canales guardados siguen teniendo prioridad. Desactívalo para mantener el orden habitual de las coincidencias. Guardado para este perfil.",
  // Android phone player touch lock.
  "Lock touch controls": "Bloquear controles táctiles",
  "Unlock touch controls": "Desbloquear controles táctiles",
  "Touch controls locked": "Controles táctiles bloqueados",
  // Media Hub custom posters.
  "Add {imdb_id} or {tmdb_id} where the title goes.":
      "Añade {imdb_id} o {tmdb_id} donde va el título.",
  "Custom posters": "Pósters personalizados",
  "Custom posters off: Media Hub shows the sources' posters.":
      "Pósters personalizados desactivados: Media Hub muestra los pósters de las fuentes.",
  "Example: {url}": "Ejemplo: {url}",
  "Media Hub posters from a poster service":
      "Pósters de Media Hub desde un servicio de pósters",
  "Poster address": "Dirección de los pósters",
  "Saved. Media Hub posters now come from this address.":
      "Guardado. Los pósters de Media Hub ahora vienen de esta dirección.",
  "Show Media Hub posters from a poster service of your choice, for example one that adds ratings. Paste its poster address with {imdb_id} (or {tmdb_id}) where the title goes; include your own key if the service needs one.":
      "Muestra los pósters de Media Hub desde el servicio que elijas, por ejemplo uno que añade puntuaciones. Pega su dirección de póster con {imdb_id} (o {tmdb_id}) donde va el título; incluye tu propia clave si el servicio la pide.",
  "Turn off": "Desactivar",
  "When a title has no matching ID, its normal poster is shown. Leave empty to turn it off.":
      "Si un título no tiene el identificador necesario, se muestra su póster normal. Déjalo vacío para desactivarlo.",
  // Media Hub experience (progressive sources, rows, discovery).
  "Add your TMDB key for collections and cast credits":
      "Añade tu clave de TMDB para colecciones y reparto",
  "Airs {date}": "Se emite {date}",
  "All sources": "Todas las fuentes",
  "Any source": "Cualquier fuente",
  "Auto-play preferred stream": "Reproducir automáticamente el flujo preferido",
  "Cast and credits": "Reparto y créditos",
  "Collection": "Colección",
  "Continue series": "Continuar la serie",
  "Could not load credits.": "No se pudieron cargar los créditos.",
  "Could not load this title. Try again.":
      "No se pudo cargar este título. Inténtalo de nuevo.",
  "Customize": "Personalizar",
  "Customize Media Hub": "Personalizar Media Hub",
  "Customize rows": "Personalizar filas",
  "Explore more": "Explorar más",
  "Explore this genre": "Explorar este género",
  "Hide a row without disabling its playback source.":
      "Oculta una fila sin desactivar su fuente de reproducción.",
  "Hide row": "Ocultar fila",
  "If no stream matches, choose one manually. Format and language information comes from your sources.":
      "Si ningún flujo coincide, elige uno manualmente. La información de formato e idioma procede de tus fuentes.",
  "Leave empty to reset": "Déjalo vacío para restablecer",
  "Loading": "Cargando",
  "Loading recommendations…": "Cargando recomendaciones…",
  "Looking for streams…": "Buscando flujos…",
  "Maximum quality": "Calidad máxima",
  "Any language": "Cualquier idioma",
  "Any quality": "Cualquier calidad",
  "Media Hub audio language": "Idioma de audio de Media Hub",
  "More like this": "Más como este",
  "No compatible source for this title. Add a playback source in Media Hub settings.":
      "No hay ninguna fuente compatible para este título. Añade una fuente de reproducción en los ajustes de Media Hub.",
  "No credits found.": "No se encontraron créditos.",
  "No results": "Sin resultados",
  "No streams": "Sin flujos",
  "Pin row": "Fijar fila",
  "Playback preferences": "Preferencias de reproducción",
  "Prefer SDR": "Preferir SDR",
  "Preferred source": "Fuente preferida",
  "Rename row": "Renombrar fila",
  "Results": "Resultados",
  "Retry recommendations": "Reintentar recomendaciones",
  "Search sources": "Fuentes de búsqueda",
  "Show row": "Mostrar fila",
  "Sources": "Fuentes",
  "Servers": "Servidores",
  "Sources · searching…": "Fuentes · buscando…",
  "Unavailable": "No disponible",
  "subtitles": "subtítulos",
  // Sports matchup information and activation.
  "Key stats": "Estadísticas clave",
  "Latest goal": "Último gol",
  "Last play": "Última jugada",
  "Game situation": "Situación del partido",
  "OK: watch here  ·  Hold: pick the channel":
      "OK: ver aquí  ·  Mantener: elegir canal",
  "Click: watch here  ·  Hold: pick the channel":
      "Clic: ver aquí  ·  Mantener: elegir canal",
  "Open full Live TV": "Abrir TV en vivo completa",
  // Startup profile selector.
  "Launch with profiles selector": "Iniciar con el selector de perfiles",
  'Also behind "Who is watching?"': 'También detrás de «¿Quién está viendo?»',
  'Shows while your profile is highlighted. Needs Launch with profiles selector (Settings > Profiles & startup).':
      'Se muestra mientras tu perfil está resaltado. Requiere Iniciar con el selector de perfiles (Ajustes > Perfiles e inicio).',
  "Choose a profile after the splash, before the app opens. Applies from the next start.":
      "Elige un perfil después de la pantalla de inicio, antes de abrir la aplicación. Se aplica en el próximo inicio.",
  "Lock": "Bloqueo",
  "Lock with PIN": "Bloquear con PIN",
  "Opening this profile asks for the parental PIN. After VesperTV starts or was left for a while, it shows \"Who is watching?\" instead.":
      "Abrir este perfil pide el PIN parental. Cuando VesperTV se inicia o se dejó un rato, muestra «¿Quién está viendo?» en su lugar.",
  "Lock profiles again": "Volver a bloquear los perfiles",
  "For profiles with Lock with PIN on: how long VesperTV can be left before it shows \"Who is watching?\" again.":
      "Para perfiles con «Bloquear con PIN»: cuánto tiempo puede dejarse VesperTV antes de volver a mostrar «¿Quién está viendo?».",
  "Every time VesperTV is left": "Cada vez que se sale de VesperTV",
  "After 1 minute": "Después de 1 minuto",
  "After {n} minutes": "Después de {n} minutos",
  "After 1 hour": "Después de 1 hora",
  "Who is watching?": "¿Quién está viendo?",
  "Choose your profile to get started.": "Elige tu perfil para empezar.",
  "Welcome, {name}": "Bienvenido, {name}",
  "Could not switch profile. Please try again.":
      "No se pudo cambiar de perfil. Inténtalo de nuevo.",

  "Sports Mode": "Modo Deportes",
  "Make Sports Trak your home, with your top five leagues at the side.":
      "Usa Sports Trak como inicio, con tus cinco primeras ligas en el lateral.",
  "Could not change Sports Mode. Try again.":
      "No se pudo cambiar el modo Deportes. Inténtalo de nuevo.",
  // Media Hub source cards.
  "Enabled": "Activada",
  "Media server": "Servidor multimedia",
  "Tracker lists": "Listas de seguimiento",
  "Catalogs only": "Solo catálogos",
  "Streams only": "Solo flujos",
  "Catalogs + streams": "Catálogos + flujos",
  "Provides video playback": "Proporciona reproducción de vídeo",
  "Refresh Media Hub after changing Other.":
      "Actualiza Media Hub tras cambiar Otros.",
  "Playback sources": "Fuentes de reproducción",
  "These sources provide the video when you press Play.":
      "Estas fuentes proporcionan el vídeo al pulsar Reproducir.",
  "No playback sources yet.": "Aún no hay fuentes de reproducción.",
  "Catalogs & lists": "Catálogos y listas",
  "Discover titles here; playback comes from your sources above.":
      "Descubre títulos aquí; la reproducción usa tus fuentes de arriba.",
  "Popular · New · Featured": "Populares · Novedades · Destacados",
  "Catalogs for stream-only sources":
      "Catálogos para fuentes que solo ofrecen flujos",
  "Hold OK on Enabled to remove a source.":
      "Mantén OK en Activada para eliminar una fuente.",
  "Show under Other keeps a source behind the Other genre filter in Movies and TV Shows.":
      "Mostrar en Otros coloca una fuente en el filtro de género Otros de Películas y Series.",

  "Remove from history": "Eliminar del historial",
  "Automatically play the largest file":
      "Reproducir automáticamente el archivo más grande",
  "Use the largest known file size when starting a title. Resume keeps your selected stream.":
      "Elige el archivo de mayor tamaño conocido al iniciar. Al reanudar se conserva el flujo seleccionado.",
  "IPTV copies in Sources": "Copias IPTV en Fuentes",
  "Faster downloads for big files": "Descarga más rápida de archivos grandes",
  "Big movie files (4K remuxes) download over up to 3 connections at once when one connection is slower than the movie needs, so a slow server doesn't freeze the picture.":
      "Los archivos de película grandes (remux 4K) se descargan por hasta 3 conexiones a la vez cuando una sola es más lenta de lo que necesita la película, para que un servidor lento no congele la imagen.",
  "When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.":
      "Al iniciar una película o un episodio de Media Hub, su lista de Fuentes también ofrece el mismo título de tus listas IPTV (emparejado por nombre y año, o por id de TMDB). Desactivado por defecto.",
  "Prefer highest quality": "Preferir la máxima calidad",
  "Remind me for every game: {team}": "Recordarme cada partido: {team}",
  "Stop team reminders: {team}": "Desactivar recordatorios: {team}",
  "Remind me": "Recordármelo",
  "Cancel reminder": "Cancelar recordatorio",
  "15 minutes before and at game time (while VesperTV is open)":
      "15 minutos antes y al comenzar el partido (con VesperTV abierto)",
  "Reminder set": "Recordatorio activado",
  "Reminder cancelled": "Recordatorio cancelado",
  "Could not save reminder.": "No se pudo guardar el recordatorio.",
  "This game has already started.": "Este partido ya ha comenzado.",
  "Your team: {home} vs {away}": "Tu equipo: {home} contra {away}",
  "Starts in 15 minutes": "Empieza en 15 minutos",
  "Is about to start": "Está a punto de empezar",

  "Display": "Pantalla",
  "Match the TV to the video's frame rate and resolution":
      "Ajustar el televisor a la frecuencia de imagen y la resolución del vídeo",
  "Match frame rate": "Ajustar frecuencia de imagen",
  "Switches the TV to the video's frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again. Leaving the app gives the TV its own setting back.":
      "Cambia el televisor a la frecuencia de imagen del vídeo unos segundos después de empezar (50 Hz para canales del Reino Unido y Europa, 24 Hz para películas), para un movimiento fluido. La pantalla se pone negra uno o dos segundos mientras cambia; los canales con la misma frecuencia no vuelven a cambiar. Al salir de la app, el televisor recupera su propio ajuste.",
  "Only switch between 50 and 60 Hz": "Cambiar solo entre 50 y 60 Hz",
  "Films at 24 frames per second keep the current rate, so fewer switches.":
      "Las películas a 24 imágenes por segundo mantienen la frecuencia actual: menos cambios.",
  "Match resolution": "Ajustar resolución",
  "Switches the TV to the video's resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.":
      "Cambia el televisor a la resolución del vídeo (1080p, 4K…) para que el televisor haga el escalado. Desactivado: este dispositivo escala cada vídeo a su resolución actual.",
  "Stream HDR": "HDR del stream",
  "No (SDR)": "No (SDR)",
  "Home": "Inicio",
  "Today's games": "Partidos de hoy",
  "Recent channels": "Canales recientes",
  "Recent recordings": "Grabaciones recientes",
  "Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.":
      "Tus últimas grabaciones en una fila de Inicio. OK reproduce una; mantén OK para reproducirla o eliminarla. Solo para este perfil.",
  "Favourite channels": "Canales favoritos",
  "New movies": "Películas nuevas",
  "New TV shows": "Series nuevas",
  'Series': "Serie",
  "Series{tab}": "Series{tab}",
  "Open by default": "Abrir por defecto",
  "Move": "Mover",
  "Move to More": "Mover a Más",
  "Move to tabs": "Mover a las pestañas",
  "Open by default…": "Abrir por defecto…",
  "Reset tab order": "Restablecer el orden de las pestañas",
  "Tab order": "Orden de las pestañas",
  "Tab order (left column)": "Orden de las pestañas (columna izquierda)",
  "On Demand": "A la carta",
  "On Demand opens on": "A la carta abre en",
  "Movie": "Película",
  "Move row up": "Subir la fila",
  "Move row down": "Bajar la fila",
  "Hide this row": "Ocultar esta fila",
  "Edit Home rows…": "Editar filas de Inicio…",
  "Home rows": "Filas de Inicio",
  "Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.":
      "Aún no hay nada. Mira un canal, una película o una serie y aparecerá en Inicio.",
  "Native video surface (beta)": "Superficie de vídeo nativa (beta)",
  "Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.":
      "Muestra la imagen como las apps de TV nativas, para un HDR que se ve deslavado o destellos verdes bajo la guía (Fire TV Cube, NVIDIA Shield). Reinicia la app después de cambiarlo. Si falta la imagen, está en el lugar equivocado o los menús se ven mal, desactívalo y envíanos un registro.",
  "Close the app completely and open it again to apply this change.":
      "Cierra la app por completo y vuelve a abrirla para aplicar este cambio.",
  "Green flicker fix (test)": "Arreglo del parpadeo verde (prueba)",
  "For green flashes on the picture while the guide or a menu is over it (NVIDIA Shield). Unlike Compatibility video it keeps HDR. Applies from the next channel. If the guide or menus disappear behind the video, turn it off.":
      "Para destellos verdes en la imagen cuando la guía o un menú está encima (NVIDIA Shield). A diferencia de Vídeo compatible, mantiene el HDR. Se aplica desde el siguiente canal. Si la guía o los menús desaparecen detrás del vídeo, desactívalo.",
  'Automatic: on for this device.':
      'Automático: activado para este dispositivo.',
  '1 hour': '1 hora',
  '{h} hours': '{h} horas',

  'Sort groups': 'Ordenar grupos',
  'Provider order': 'Orden del proveedor',
  'Name A–Z': 'Nombre A–Z',
  'Name Z–A': 'Nombre Z–A',

  // ── Startup / catalog sync ───────────────────────────────────────────
  'Starting...': "Iniciando…",
  'Content updated': "Contenido actualizado",
  'Startup failed:\n{bootstrapError}': "Error al iniciar:\n{bootstrapError}",
  'Retry': "Reintentar",
  'Your catalog has never been fully synced.':
      "Tu catálogo nunca se ha sincronizado por completo.",
  'Your catalog was last fully synced earlier today.':
      "Última sincronización completa del catálogo: hoy, más temprano.",
  'Your catalog was last fully synced {days} day{s} ago.':
      "Última sincronización completa del catálogo: hace {days} día{s}.",
  'Update content now?': "¿Actualizar el contenido ahora?",
  'This can take a few minutes on a large catalog. Skipping opens the app with what\'s already cached.':
      "Puede tardar unos minutos con un catálogo grande. Si lo omites, la app se abre con lo que ya está en caché.",
  'Skip for now': "Ahora no",
  'Update': "Actualizar",
  'Loading movies & TV shows...': "Cargando películas y series…",
  'Connecting to server...': "Conectando al servidor…",
  'Updating Content': "Actualizando contenido",
  '{done} / {total} categories': "{done} / {total} categorías",
  'This happens every few days to keep your catalog current — everyday launches open straight in.':
      "Esto ocurre cada pocos días para mantener tu catálogo al día; los demás días la app se abre directamente.",
  'Re-checks every visible category for new content. This can take a few minutes on a large catalog.':
      "Vuelve a revisar cada categoría visible en busca de contenido nuevo. Puede tardar unos minutos con un catálogo grande.",
  'Cancel': "Cancelar",

  // ── Multiview ────────────────────────────────────────────────────────
  'Multiview': "Multivista",
  'Layout': "Diseño",
  '2 channels': "2 canales",
  '4 channels': "4 canales",
  '= audio — click a channel to switch':
      "= audio — haz clic en un canal para cambiar",
  'Reload': "Recargar",
  'Change channel': "Cambiar de canal",
  'Remove': "Quitar",
  'Search channels...': "Buscar canales…",
  'Before you start': "Antes de empezar",
  'Every screen in Multiview is its own connection to your provider. Your playlist must allow at least as many connections as screens you open (see Max connections in Playlist Manager).\n\nIf two screens share an account that allows only one connection, they keep kicking each other off and will freeze or buffer. Tip: use channels from different playlists, one per account.\n\nA screen that freezes restarts on its own. If it doesn\'t, press OK on it and choose Reload.':
      "Cada pantalla de la Multivista es una conexión propia con tu proveedor. Tu lista debe permitir al menos tantas conexiones como pantallas abras (ver Conexiones máx. en Gestor de listas).\n\nSi dos pantallas comparten una cuenta que solo permite una conexión, se desconectan entre sí y se congelan o cargan sin parar. Consejo: usa canales de listas distintas, una por cuenta.\n\nUna pantalla congelada se reinicia sola. Si no, pulsa OK sobre ella y elige Recargar.",
  'Don\'t show this again': "No volver a mostrar",
  'OK': "OK",
  'Couldn\'t start that channel': "No se pudo iniciar ese canal",
  'This box can\'t decode this many full-HD screens at once. Close a screen, or pick an HD or SD version of a channel.':
      "Este dispositivo no puede decodificar tantas pantallas Full HD a la vez. Cierra una pantalla o elige una versión HD o SD de un canal.",
  'For 3 or 4 screens, 720p channels play smoothest.':
      "Con 3 o 4 pantallas, los canales en 720p van más fluidos.",
  'Screen {n} now plays a 720p copy: {name}':
      "La pantalla {n} pasa a una copia en 720p: {name}",
  'Multiview frame saver': "Ahorro de fotogramas en Multiview",
  'Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can\'t keep up.':
      "Las pantallas de Multiview sin sonido omiten un fotograma de cada dos (un canal de 50 fps se ve a 25), así el dispositivo puede decodificar más pantallas a la vez. La pantalla con sonido siempre muestra todos los fotogramas. Auto: solo cuando el dispositivo no da abasto.",
  'Always': "Siempre",
  'Auto (on)': "Auto (activo)",
  'Frame saver': "Ahorro de fotogramas",
  'Frame saver on: silent screens skip every other frame so this box can keep up.':
      "Ahorro de fotogramas activo: las pantallas sin sonido omiten un fotograma de cada dos para que el dispositivo dé abasto.",
  'Full screen': "Pantalla completa",
  'Windowed': "En ventana",
  '4 screens': "4 pantallas",
  '1 + 3 screens': "1 + 3 pantallas",
  'Move to the big screen': "Pasar a la pantalla grande",
  'Swap mode': "Modo intercambio",
  'SWAP': "INTERCAMBIO",
  'Arrows swap · OK or Back to finish':
      "Flechas: intercambiar · OK o Atrás: terminar",
  '2 screens': "2 pantallas",
  '= audio — Select to switch, hold Select for options':
      "= audio — OK para cambiar, mantén OK para opciones",
  'Pick a channel': "Elige un canal",
  'No channels found': "No se encontraron canales",
  'Open in Multiview': "Abrir en Multivista",

  // ── Player ───────────────────────────────────────────────────────────
  'Recall — recently watched': "Recientes — vistos hace poco",
  'No other live channels watched yet this session.':
      "Todavía no has visto otros canales en vivo en esta sesión.",
  'Recall — go back to a recent channel':
      "Recientes — volver a un canal reciente",
  'Remove from favorites': "Quitar de favoritos",
  'Add to favorites': "Añadir a favoritos",
  'Reload channel': "Recargar canal",
  'Previous episode': "Episodio anterior",
  'Next episode': "Episodio siguiente",
  'Ending now': "Terminando",
  '{minutes} min left': "Quedan {minutes} min",
  'Back': "Atrás",
  'Fit to screen': "Ajustar a la pantalla",
  'Fill screen': "Llenar la pantalla",
  'Closed captions (CC) — if the channel broadcasts them':
      "Subtítulos (CC) — si el canal los emite",
  'Up Next': "A continuación",
  'Playing in {countdown}s': "Reproduciendo en {countdown} s",
  'Playing now...': "Reproduciendo…",
  'Play now': "Reproducir ya",
  'Dismiss': "Descartar",
  'Select a channel to start watching': "Elige un canal para empezar a ver",
  'Switch to {p}: {name}': "Cambiar a {p}: {name}",
  'Switch to {playlistName}: {name}': "Cambiar a {playlistName}: {name}",
  'Technical details': "Detalles técnicos",
  "This is a Dolby Vision video, and this device can't play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.":
      "Este video es Dolby Vision y este dispositivo no puede reproducir este tipo de Dolby Vision. Elige una versión sin DV (HDR10 o SDR) si tu fuente la ofrece.",
  "This channel is protected (DRM) and couldn't be unlocked. The keys in your playlist may be out of date, or this device can't play this kind of protection.":
      "Este canal está protegido (DRM) y no se pudo desbloquear. Puede que las claves de tu lista estén desactualizadas o que este dispositivo no admita este tipo de protección.",
  "The server sent an empty answer instead of the video. This channel may only play in its own country.":
      "El servidor envió una respuesta vacía en lugar del vídeo. Puede que este canal solo se vea en su propio país.",
  "This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.":
      "Esta transmisión se cortaba y reiniciaba sin parar, así que se detuvo la reproducción. Vuelve a probar el canal en un momento o elige otro.",
  'This device\'s video decoder couldn\'t play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.':
      "El decodificador de video de este dispositivo no pudo reproducir esta transmisión; probablemente sea 4K HDR (HEVC 10 bits). Si tu proveedor ofrece una versión HD (no 4K) de este canal o título, prueba con esa. Si otra app reproduce esta transmisión en este dispositivo, avísanos con una foto de los detalles técnicos de abajo.",
  'Playback error:\n{raw}': "Error de reproducción:\n{raw}",
  "Server error {code}": "Error del servidor {code}",
  "The provider's server had a problem. Try again in a moment.":
      "El servidor del proveedor tuvo un problema. Inténtalo de nuevo en un momento.",
  "The provider refused the stream: check that your account is active and not already in use on another device.":
      "El proveedor rechazó la transmisión: comprueba que tu cuenta está activa y no se está usando en otro dispositivo.",
  "The provider has no stream at this address: the channel or title may have been removed.":
      "El proveedor no tiene ninguna transmisión en esta dirección: puede que el canal o el título se haya eliminado.",
  "The provider rejected the request.": "El proveedor rechazó la solicitud.",
  "Couldn't reach the provider's server. Check your internet connection, or the server may be down.":
      "No se pudo conectar con el servidor del proveedor. Comprueba tu conexión a Internet, o puede que el servidor esté caído.",
  "Couldn't find the provider's server address. Check your internet connection or DNS settings, or try again later.":
      "No se pudo encontrar la dirección del servidor del proveedor. Comprueba tu conexión a Internet o la configuración de DNS, o inténtalo de nuevo más tarde.",
  'Subtitles': "Subtítulos",
  "1 game": "1 partido",
  "{live} live": "{live} en vivo",
  "Leagues with games": "Ligas con partidos",
  "All leagues": "Todas las ligas",
  "{n} games": "{n} partidos",
  "{n} games · {live} live": "{n} partidos · {live} en vivo",
  "No games": "Sin partidos",
  "Favourite networks": "Cadenas favoritas",
  "Favourite this network": "Añadir esta cadena a favoritos",
  "Remove from favourite networks": "Quitar de cadenas favoritas",
  "Networks": "Cadenas",
  "Other sports channels": "Otros canales deportivos",
  "On now": "Ahora",
  "Programmes": "Programas",
  "No channel matches these filters.":
      "Ningún canal coincide con estos filtros.",
  "No sports channels found in your playlists.":
      "No se encontraron canales deportivos en tus listas.",
  "Empty list: hold OK on any channel card to add it here.":
      "Lista vacía: mantén OK en una tarjeta de canal para añadirla aquí.",
  "OK · Full screen   Hold OK · Pick a channel   Back · Stop":
      "OK · Pantalla completa   Mantener OK · Elegir canal   Atrás · Detener",
  "OK · Preview   Hold OK · Pick a channel or add to a list":
      "OK · Vista previa   Mantener OK · Elegir canal o añadir a una lista",
  "See all": "Ver todo",
  "Update automatically": "Actualizar automáticamente",
  "Live stream format: HLS": "Formato de emisión en directo: HLS",
  "Off: MPEG-TS (default, fastest start). On: HLS, like the HLS option in TiviMate. Plays about 10 seconds further behind live, but hides servers that send live TV in bursts. Applies from the next channel.":
      "Desactivado: MPEG-TS (predeterminado, inicio más rápido). Activado: HLS, como la opción HLS de TiviMate. Va unos 10 segundos más atrás del directo, pero oculta los servidores que envían la TV en directo a ráfagas. Se aplica desde el siguiente canal.",
  "On: when an update is due, it runs at launch without asking. Off: the app asks \"Update content now?\" first.":
      "Activado: cuando toca actualizar, se hace al abrir la app sin preguntar. Desactivado: la app pregunta antes «¿Actualizar el contenido ahora?».",
  "Open on": "Abrir en",
  "{section}. Where the app opens after starting. With \"Resume last channel in full screen\" on, the channel then plays in the background instead.":
      "{section}. Dónde se abre la app al iniciar. Si «Reanudar el último canal en pantalla completa» está activado, el canal se reproduce entonces en segundo plano.",
  "Subtitle size": "Tamaño de los subtítulos",
  "Enter a name first": "Escribe un nombre primero",
  "Dolby Vision (profile {p}, no HDR10 fallback)":
      "Dolby Vision (perfil {p}, sin respaldo HDR10)",
  "Dolby Vision (profile {p}, HDR10 compatible)":
      "Dolby Vision (perfil {p}, compatible con HDR10)",
  "Dolby Vision (profile {p}, HLG compatible)":
      "Dolby Vision (perfil {p}, compatible con HLG)",
  "Dolby Vision (profile {p})": "Dolby Vision (perfil {p})",
  "Extra small": "Muy pequeño",
  "Small": "Pequeño",
  "Normal": "Normal",
  "Large": "Grande",
  "Extra large": "Muy grande",
  'Off': "Desactivados",
  'Forced': "Forzados",
  'Online': 'En línea',
  'Search online subtitles': 'Buscar subtítulos en línea',
  'From your add-ons (Settings > Playlists & sources > Online subtitles)':
      'Con tus complementos (Ajustes > Listas y fuentes > Subtítulos en línea)',
  'Online subtitles': 'Subtítulos en línea',
  'No subtitles found for this title.':
      'No se encontraron subtítulos para este título.',
  "Couldn't download that subtitle. Try another.":
      'No se pudo descargar ese subtítulo. Prueba otro.',
  'Add-ons': 'Complementos',
  'Online subtitles in more languages': 'Subtítulos en línea en más idiomas',
  'Remove {name}?': '¿Quitar {name}?',
  "That link isn't a subtitle add-on (only subtitle add-ons are supported).":
      'Ese enlace no es un complemento de subtítulos (solo se admiten esos).',
  'That add-on is already in the list.': 'Ese complemento ya está en la lista.',
  '{name} added.': '{name} añadido.',
  "Add-ons find subtitles online for movies and episodes, in many languages. They are free community services, separate from your provider — VesperTV only uses them for subtitles. Turn one on, then pick \"Search online subtitles\" in the player's Subtitles button.":
      'Los complementos buscan subtítulos en línea para películas y episodios, en muchos idiomas. Son servicios comunitarios gratuitos, distintos de tu proveedor — VesperTV solo los usa para subtítulos. Activa uno y elige «Buscar subtítulos en línea» en el botón Subtítulos del reproductor.',
  'Subtitle add-ons': 'Complementos de subtítulos',
  'Subtitles in 60+ languages from OpenSubtitles.org':
      'Subtítulos en más de 60 idiomas de OpenSubtitles.org',
  'Hold OK to remove': 'Mantén OK para quitar',
  'Add an add-on': 'Añadir un complemento',
  'Add-on link (ends with manifest.json)':
      'Enlace del complemento (termina en manifest.json)',
  'Only subtitle add-ons work here. When one is on, the title and episode you are watching are sent to it to find subtitles; nothing else is shared.':
      'Aquí solo funcionan complementos de subtítulos. Cuando uno está activo, se le envían el título y el episodio que ves para buscar subtítulos; no se comparte nada más.',
  'Looking for {language} subtitles…': "Buscando subtítulos en {language}…",
  'No {language} subtitles for this title.':
      "No hay subtítulos en {language} para este título.",
  'No {language} subtitles online for this title.':
      "No hay subtítulos en {language} en línea para este título.",
  'Track {id}': "Pista {id}",
  'Audio {n}': "Audio {n}",
  'Audio Track': "Pista de audio",
  'Audio track': "Pista de audio",

  // ── Catalog / browse ─────────────────────────────────────────────────
  'Sort': "Ordenar",
  'Default': "Predeterminado",
  'A to Z': "A a Z",
  'Z to A': "Z a A",
  'Rating (high to low)': "Calificación (mayor a menor)",
  'Date added/updated': "Fecha de alta/act.",
  'Fetching TMDB release dates... {done}/{total}':
      "Obteniendo fechas de estreno de TMDB… {done}/{total}",
  'Added to Favorites': "Añadido a favoritos",
  'Removed from Favorites': "Quitado de favoritos",
  'No items in this group.': "No hay nada en este grupo.",
  'Re-checks your M3U playlist URL(s) for new content.':
      "Vuelve a revisar la URL de tus listas M3U en busca de contenido nuevo.",
  'Set your playlist source in Settings first.':
      "Primero configura tu lista en Ajustes.",
  'Continue Watching': "Seguir viendo",
  'Search': "Buscar",
  'Update content': "Act. contenido",
  'Update EPG now': "Act. guía",
  'Settings': "Ajustes",
  'No TV shows found. Pick a category on the left.':
      "No se encontraron series. Elige una categoría a la izquierda.",
  'No channels found.': "No se encontraron canales.",
  'Loading playlist...': "Cargando lista…",
  'Failed to load playlist.': "No se pudo cargar la lista.",
  'Open Settings': "Abrir Ajustes",
  '{p}% watched': "{p} % visto",
  'Resume': "Reanudar",
  'Play': "Reproducir",
  'Restart': "Desde el inicio",
  'Failed to load episodes.': "No se pudieron cargar los episodios.",
  "Your provider has no episodes for this show. If it is also in Movies, play it from there.":
      "Tu proveedor no tiene episodios de esta serie. Si también está en Películas, reprodúcela desde allí.",
  'No episodes found.': "No se encontraron episodios.",
  'Season {season}': "Temporada {season}",
  'Expand catalog': "Catálogo completo",
  'Expand collection': "Colección completa",
  'Draw the menus inside the app window':
      "Dibujar los menús dentro de la ventana de la app",
  'On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.':
      "Activado por defecto. Desactivado, los menús tienen su propia capa, que algunos dispositivos dibujan con más fluidez, pero otros muestran entonces imágenes a medio dibujar (la parte inferior negra con un borde dentado) mientras un canal se reproduce en la guía o en Inicio. Reinicia la app después de cambiarlo.",
  'Keep groups open': "Mantener los grupos abiertos",
  'The TV tab\'s groups stay open beside the channels after you pick one.':
      "Los grupos de la pestaña TV siguen abiertos junto a los canales después de elegir uno.",
  'Show channels while moving through groups':
      "Mostrar los canales al recorrer los grupos",
  'The channels of the group you move onto show right away, without pressing OK.':
      "Los canales del grupo al que llegas se muestran enseguida, sin pulsar OK.",
  'Quality on the preview': "Calidad en la vista previa",
  'HD, FHD or 4K and the frame rate in a corner of the guide\'s preview.':
      "HD, FHD o 4K y la velocidad de fotogramas en una esquina de la vista previa de la guía.",
  'Keep the side panel open': "Mantener abierto el panel lateral",
  'Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.':
      "Izquierda en el reproductor a pantalla completa abre el panel lateral (Últimos canales, Mis equipos, En vivo). Activado: sigue abierto después de elegir un canal. Atrás lo cierra.",
  'Switch channels while moving in the side panel':
      "Cambiar de canal al moverse en el panel lateral",
  'The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.':
      "El canal cambia cuando la selección se detiene en él, sin pulsar OK. El panel lateral sigue abierto.",
  'NFL RedZone button': "Botón NFL RedZone",
  'The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.':
      "El botón RedZone junto a Clasificación, visible cuando una lista tiene un canal NFL RedZone. Guardado para este perfil.",
  'Hide this button': "Ocultar este botón",
  'Settings > {tab} brings it back.': "Ajustes > {tab} lo vuelve a mostrar.",
  'Enter a full http(s):// link to an XMLTV file.':
      "Introduce un enlace http(s):// completo a un archivo XMLTV.",
  'This guide is already in the list.': "Esta guía ya está en la lista.",
  'Five extra guides at most.': "Cinco guías adicionales como máximo.",
  'Guide added. Updating the guide…': "Guía añadida. Actualizando la guía…",
  'Guide removed.': "Guía quitada.",
  'More guides for this playlist': "Más guías para esta lista",
  'They load after the guide of the playlist, in this order. A channel an earlier guide already fills keeps it, so these only fill the gaps. A channel is filled when the ids in the feed match it, or once you assign it a guide channel.':
      "Se cargan después de la guía de la lista, en este orden. Un canal que ya llena una guía anterior se queda con ella, así que estas solo rellenan los huecos. Un canal se llena cuando los identificadores del archivo coinciden con él, o cuando le asignas un canal de guía.",
  'Another guide (XMLTV) URL': "URL de otra guía (XMLTV)",
  'Add guide': "Añadir guía",
  'Oldest': "Más antiguos",
  'Most popular': "Más populares",
  'Filter': "Filtrar",
  'Catalog': "Catálogo",
  'Decade': "Década",
  'Clear filters': "Quitar filtros",
  'Loading every title…': "Cargando todos los títulos…",
  'These titles carry nothing to filter by.':
      "Estos títulos no traen nada para filtrar.",
  "Finding years…": "Buscando los años…",
  'No titles match these filters.': "Ningún título coincide con estos filtros.",
  '{n}s': "Años {n}",
  'Year': "Año",
  'All years': "Todos los años",
  'Browse': "Explorar",
  'Playlist': "Lista",
  'Previous': "Anterior",
  'Next': "Siguiente",
  'Loading...': "Cargando…",
  'Loading…': "Cargando…",
  'No recently added movies yet': "Aún no hay películas añadidas recientemente",
  'Loading movie categories...': "Cargando categorías de películas…",
  'No recently added shows yet': "Aún no hay series añadidas recientemente",
  'Loading TV show categories...': "Cargando categorías de series…",
  "What's New": "Novedades",

  // ── Search ───────────────────────────────────────────────────────────
  'Switch Profile': "Cambiar de perfil",
  'Restricted': "Restringido",
  'Search everything...': "Buscar en todo…",
  'Search everything... (press OK to type)':
      "Buscar en todo… (OK para escribir)",
  'Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.':
      "El catálogo completo aún se está cargando en segundo plano ({warmCatalogDone}/{warmCatalogTotal} categorías); puede que falten algunos resultados.",
  'Search Live TV, Movies & TV Shows':
      "Busca en TV en vivo, películas y series",
  'Recent searches': "Búsquedas recientes",
  'Clear': "Borrar",
  'Live TV': "TV en vivo",
  'Movies': "Películas",
  'TV Shows': "Series",
  'Nothing found': "Sin resultados",

  // ── Sports ───────────────────────────────────────────────────────────
  'Sports': "Deportes",
  'this team': "este equipo",
  'My Teams': "Mis equipos",
  'Last channels': "Últimos canales",
  'No other source found for this game.':
      "No se encontró otra fuente para este partido.",
  '◀ ▶ tabs  ·  OK to watch  ·  Back to close':
      "◀ ▶ pestañas  ·  OK para ver  ·  Atrás para cerrar",
  'None of your teams play today.': "Ninguno de tus equipos juega hoy.",
  'Follow teams from {tab} > Standings to see them here.':
      "Sigue equipos desde {tab} > Clasificación para verlos aquí.",
  'No games from your leagues are live right now.':
      "Ningún partido de tus ligas está en directo ahora.",
  'Hold OK on a team to unfollow · on a game to pick the channel':
      "Mantén OK en un equipo para dejar de seguirlo · en un partido para elegir el canal",
  'Add team': "Añadir equipo",
  'Follow one from Standings': "Sigue uno desde la tabla",
  'Could not load': "No se pudo cargar",
  'Follow your teams to see them here': "Sigue a tus equipos para verlos aquí",
  'Follow another team': "Seguir otro equipo",
  'Add team opens Standings: hold OK on a team to follow it.':
      "«Añadir equipo» abre la tabla: mantén OK en un equipo para seguirlo.",
  'This team could not be loaded. Check the connection.':
      "No se pudo cargar este equipo. Revisa la conexión.",
  'Next 2 weeks': "Próximas 2 semanas",
  'No games in the next two weeks.':
      "No hay partidos en las próximas dos semanas.",
  'vs': "vs",
  'at': "@",
  'Today {time}': "Hoy {time}",
  'Tomorrow {time}': "Mañana {time}",
  'Last game: {opponent} · Final': "Últ. partido: {opponent} · Final",
  'Last game: {result} {mine}-{other} {opponent}':
      "Últ. partido: {result} {mine}-{other} {opponent}",
  'LIVE': "EN VIVO",
  'Looking…': "Buscando…",
  'TEAM': "EQUIPO",
  'Later today': "Hoy, más tarde",
  'Tomorrow': "Mañana",
  'Not played': "No jugados",
  'Scheduled': "Programados",
  'Live now': "En vivo",
  'Final': "Final",
  'All': "Todo",
  'Edit leagues': "Ligas",
  'Scores hidden': "Marcadores ocultos",
  'Scores shown': "Marcadores visibles",
  'Yesterday': "Ayer",
  'Today': "Hoy",
  'Day': "Día",
  'OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games':
      "OK: ver  ·  OK otra vez: pantalla completa  ·  Mantener OK: estadísticas  ·  ▼ todos los partidos",
  'OK again on a game: full screen  ·  ▶❚❚: stop':
      "OK otra vez en un partido: pantalla completa  ·  ▶❚❚: detener",
  'Standings': "Clasificación",
  '{name} standings': "Clasificación {name}",
  '{name} championship': "Campeonato de {name}",
  'No games on this day for your leagues':
      "No hay partidos este día en tus ligas",
  'Try another day, or add leagues with Edit leagues.':
      "Prueba otro día o añade ligas con el botón Ligas.",
  'Live now  {count}': "En vivo  {count}",
  'Live': "En vivo",
  'Starts in {p}{p2}m': "Empieza en {p}{p2} min",
  'Looking for the channel…': "Buscando el canal…",
  'No channel found — OK to pick one':
      "No se encontró canal — OK para elegir uno",
  'Hold OK to pick or swap the channel':
      "Mantén OK para elegir o cambiar el canal",
  'Hold OK: pick the channel  ·  ▶❚❚: watch here':
      "Mantén OK: elegir el canal  ·  ▶❚❚: ver aquí",
  'Tap the game again: full screen  ·  Back: stop':
      "Toca el partido otra vez: pantalla completa  ·  Atrás: detener",
  'Tap: watch here  ·  Hold: pick the channel':
      "Tocar: ver aquí  ·  Mantener: elegir el canal",
  'Play here': "Reproducir aquí",
  '{channel} · plays at the top of {tab}':
      "{channel} · se reproduce arriba en {tab}",
  '▶❚❚: watch this game  ·  Back: playing game':
      "▶❚❚: ver este partido  ·  Atrás: partido en curso",
  'OK: full screen  ·  ▶❚❚ or Back: stop':
      "OK: pantalla completa  ·  ▶❚❚ o Atrás: detener",
  'Still looking for channels…': "Todavía buscando canales…",
  'No channel found for this game': "No se encontró canal para este partido",
  'On {matches} channel{s}': "Canales: {matches}",
  'Pick the channel': "Elegir el canal",
  'Choose a different channel': "Elegir otro canal",
  'Search your channels — it can be remembered for this game or team':
      "Busca en tus canales; se puede recordar para este partido o equipo",
  'Forget my pick': "Olvidar mi elección",
  'Go back to the automatic match': "Volver a la elección automática",
  'Remember this channel?': "¿Recordar este canal?",
  'Just this game': "Solo este partido",
  'Best for channels named after one game':
      "Ideal para canales con el nombre de un partido",
  'Always for the {shortName}': "Siempre para {shortName}",
  'Best for a regular channel, like a regional network':
      "Ideal para un canal fijo, como una cadena regional",
  'Leagues': "Ligas",
  'Save': "Guardar",
  'Pick the channel for {title}': "Elige el canal para {title}",
  'Search channels': "Buscar canales",
  'No channels match "{query}"': "Ningún canal coincide con «{query}»",
  '{results}{p} channels': "{results}{p} canales",
  '{group} · Now: {now}': "{group} · Ahora: {now}",
  'Preseason': "Pretemporada",
  'Pick a league above, then hold OK on a team to follow it. Back returns to My Teams.':
      "Elige una liga arriba y mantén OK en un equipo para seguirlo. Atrás vuelve a Mis equipos.",
  'Standings could not be loaded. Check the connection.':
      "No se pudo cargar la clasificación. Revisa la conexión.",
  'switch conference': "cambiar conferencia",
  'switch table': "cambiar de tabla",
  'Hold OK on a team to follow it (My Teams)':
      "Mantén OK en un equipo para seguirlo (Mis equipos)",
  'Your pick': "Tu elección",
  'Found by its name': "Encontrado por su nombre",
  'Found in the guide': "Encontrado en la guía",
  "Team's channel, no guide listing": "Canal del equipo, sin ficha en la guía",
  "Broadcaster, no guide listing": "Cadena emisora, sin ficha en la guía",
  "Only on a hidden channel": "Solo en un canal oculto",
  "Not in your guide yet": "Aún no está en tu guía",
  "On a hidden channel — OK to pick one":
      "En un canal oculto — OK para elegir uno",
  "Not in your guide yet — OK to pick one":
      "Aún no está en tu guía — OK para elegir uno",
  "Only found on {channel}, which is hidden in your lists.":
      "Solo se encontró en {channel}, que está oculto en tus listas.",
  "Your guide doesn't cover this game's time yet. Update the guide closer to the game.":
      "Tu guía aún no cubre la hora de este partido. Actualiza la guía más cerca del partido.",
  "No channel name or guide listing names this game.":
      "Ningún nombre de canal ni ficha de la guía menciona este partido.",
  'Some scores could not be loaded. Check the connection.':
      "No se pudieron cargar algunos marcadores. Revisa la conexión.",
  'Unfollow': "Dejar de seguir",
  'Follow': "Seguir",
  'Remove from My Teams': "Quitar de Mis equipos",
  'Add to My Teams — their games show first in {tab}':
      "Añadir a Mis equipos: sus partidos salen primero en {tab}",
  // Results (W/L/D = won/lost/draw) and standings columns.
  'W': "G",
  'L': "P",
  'D': "E",
  'T': "E",
  'GP': "PJ",
  'GD': "DIF",
  'PTS': "PTS",
  'OTL': "PPR",
  'DIFF': "DIF",
  'STRK': "RACHA",
  'L10': "ÚLT10",
  'REC': "G-P",
  'PF': "PF",
  'PA': "PC",
  'HOME': "LOCAL",
  'AWAY': "VISIT",
  'PCT': "PCT",
  'GB': "JD",

  // ── TV home ──────────────────────────────────────────────────────────
  'TV': "TV",
  'Favorites': "Favoritos",
  'Favourites': "Favoritos",
  'Remove from Favourites': "Quitar de favoritos",
  'Add to Favourites': "Añadir a favoritos",
  'Cancel Hide': "Cancelar ocultar",
  'Hide Group': "Ocultar grupo",
  'Move Up / Down': "Subir / bajar",
  "Show": "Mostrar",
  "Hide": "Ocultar",
  "Hidden here · {n} groups": "Oculta aquí · {n} grupos",
  "At least one playlist stays shown.":
      "Al menos una lista debe seguir visible.",
  "{name} hidden in {tab}": "{name} oculta en {tab}",
  "{name} shown in {tab}": "{name} visible en {tab}",
  "Playlists": "Listas",
  "Jump to playlist": "Ir a la lista",
  "{n} groups": "{n} grupos",
  "Background video": "Vídeo en segundo plano",
  "Mute": "Silenciar",
  "Unmute": "Activar sonido",
  "Show under Other": "Mostrar en Otros",
  "On: this source only appears behind the Other genre filter (Movies and TV Shows). Off: in the main rows. Press Refresh in Media Hub after changing this.":
      "Activado: esta fuente solo aparece tras el filtro de género Otros (Películas y Series). Desactivado: en las filas principales. Pulsa Actualizar en Media Hub después de cambiarlo.",
  "Use the Other filter in Media Hub > Movies / TV Shows > Genre to see this source.":
      "Usa el filtro Otros en Media Hub > Películas / Series > Género para ver esta fuente.",
  "Back to main": "Volver al principal",
  "Compatibility video": "Vídeo compatible",
  "Turn this on if the picture shows twice, in the wrong size or as coloured stripes (older Fire TV sticks). Applies from the next channel. On by default on Android 7 and older.":
      "Actívalo si la imagen aparece duplicada, con un tamaño incorrecto o con rayas de colores (Fire TV Stick antiguos). Se aplica desde el siguiente canal. Activado por defecto en Android 7 y anteriores.",
  "Hide the live picture behind other pages":
      "Ocultar la imagen en directo detrás de otras páginas",
  "A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device's software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.":
      "Un canal en directo sigue sonando detrás de {tab}, Ajustes y Buscar. Algunos Fire TV Stick siguen mostrando su imagen encima de esas páginas. Actívalo si te pasa: el sonido sigue, solo se oculta la imagen hasta que vuelvas. Actualizar el software del dispositivo (Fire TV: Configuración > Mi Fire TV > Acerca de > Buscar actualizaciones) también puede solucionarlo.",
  'Go to row': "Ir a la fila",
  "Typing a server address and password with a remote is painful. Scan this code with your phone camera and sign in there — the details appear here for you to check and connect.":
      "Escribir la dirección de un servidor y una contraseña con el mando es incómodo. Escanea este código con la cámara del teléfono e inicia sesión allí: los datos aparecen aquí para que los compruebes.",
  "Check the details here, then press Connect.":
      "Comprueba los datos aquí y pulsa Conectar.",
  "{n} other catalogs": "{n} otros catálogos",
  "Use the Other filter in Media Hub > Movies > Genre to see this content.":
      "Usa el filtro Otros en Media Hub > Películas > Género para ver este contenido.",
  "Backup & restore": "Copia de seguridad y restauración",
  "Save everything to a file on this device":
      "Guardar todo en un archivo en este dispositivo",
  "Back up now": "Hacer copia ahora",
  "Playlists, favourites, profiles, progress and settings, saved to {path}":
      "Listas, favoritos, perfiles, progreso y ajustes, guardados en {path}",
  "Automatic backup": "Copia automática",
  "When VesperTV starts. Keeps the last {n}.":
      "Al iniciar VesperTV. Conserva las últimas {n}.",
  "How often": "Frecuencia",
  "Every day": "Cada día",
  "Every 3 days": "Cada 3 días",
  "Every week": "Cada semana",
  "Every 2 weeks": "Cada 2 semanas",
  "Every month": "Cada mes",
  "Restore from a file": "Restaurar desde un archivo",
  "Pick a backup file, e.g. after reinstalling VesperTV":
      "Elige un archivo de copia, por ejemplo tras reinstalar VesperTV",
  "Backups": "Copias de seguridad",
  "No backups yet.": "Todavía no hay copias.",
  "Backups include your playlist logins. Keep the files private.":
      "Las copias incluyen los datos de acceso de tus listas. Mantén los archivos en privado.",
  "Manual": "Manual",
  "Restore this backup": "Restaurar esta copia",
  "Restore": "Restaurar",
  "Restore backup?": "¿Restaurar la copia?",
  "Everything on this device (playlists, favourites, profiles, settings) is replaced by the backup from {from}. Your current setup is saved as an automatic backup first. VesperTV closes afterwards.":
      "Todo lo que hay en este dispositivo (listas, favoritos, perfiles, ajustes) se sustituye por la copia de {from}. Tu configuración actual se guarda antes como copia automática. VesperTV se cierra después.",
  "the chosen file": "el archivo elegido",
  "Backup restored": "Copia restaurada",
  "Backup saved to {path}": "Copia guardada en {path}",
  "Backup failed: {error}": "Error en la copia: {error}",
  "VesperTV needs storage access to save backups.":
      "VesperTV necesita acceso al almacenamiento para guardar copias.",
  "Couldn't read the backup folder: {error}":
      "No se pudo leer la carpeta de copias: {error}",
  "Couldn't read this backup: {error}": "No se pudo leer esta copia: {error}",
  "Couldn't delete this backup.": "No se pudo eliminar esta copia.",
  "This device has no file picker. Copy the backup into {path} on this device instead.":
      "Este dispositivo no tiene selector de archivos. Copia la copia de seguridad en {path} de este dispositivo.",
  "This file is not a VesperTV backup.":
      "Este archivo no es una copia de VesperTV.",
  "Up / Down moves {name}. OK when done.":
      "Arriba / Abajo mueve {name}. OK para terminar.",
  "Mix playlists in Favourites": "Mezclar las listas en Favoritos",
  "Mix playlists in groups": "Mezclar las listas en los grupos",
  "The TV tab's groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.":
      "Los grupos de la pestaña TV de todas las listas en una sola lista que ordenas como quieras (Subir / Bajar, Ordenar grupos), en lugar de un bloque por lista. Cada perfil tiene la suya.",
  "All playlists": "Todas las listas",
  "TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.":
      "Los favoritos de TV, Películas y Series de todas las listas en una sola lista de la A a la Z, en lugar de una lista por cada una.",
  'Move to Top': "Mover arriba del todo",
  'Unhide this channel': "Volver a mostrar este canal",
  'Hide this channel': "Ocultar este canal",
  'Double': "Doble",
  'for groups': "para los grupos",
  'Exit': "Salir",
  'Exit {appName}?': "¿Salir de {appName}?",
  'Are you sure you want to exit {appName}?':
      "¿Seguro que quieres salir de {appName}?",
  'Stay': "Quedarme",
  'History': "Historial",
  'No channels watched yet.': "Todavía no has visto ningún canal.",
  'Update Content': "Act. contenido",
  'Minimize': "Minimizar",
  'Close': "Cerrar",
  'Exit {appName}': "Salir de {appName}",
  'Long-press a group elsewhere to favorite the whole thing.':
      "Mantén OK en un grupo en otra parte para añadirlo entero a favoritos.",
  'Nothing playing': "Nada en reproducción",
  'Click to resume': "Clic para reanudar",
  'Filter channels in this group...': "Filtrar canales de este grupo…",
  'Close filter': "Cerrar filtro",
  'Hidden — find it again in Settings > Playlist Manager > Hidden Channels':
      "Oculto: lo encontrarás en Ajustes > Gestor de listas > Canales ocultos",
  'Unhidden': "Visible otra vez",
  'No favorited movies or TV shows yet.\nHold Select on a poster to add one.':
      "Aún no hay películas ni series en favoritos.\nMantén OK en un póster para añadir una.",
  'No favorited movies yet.': "Aún no hay películas en favoritos.",
  'No favorited TV shows yet.': "Aún no hay series en favoritos.",
  'No favorite channels yet — press Down while watching one to add it.':
      "Aún no hay canales favoritos: pulsa Abajo mientras ves uno para añadirlo.",
  'Updating…': "Actualizando…",
  'No program data': "Sin programación",
  'No program data available': "Programación no disponible",
  'Next: {title} ({p})': "Después: {title} ({p})",
  'Focus a program to see details':
      "Selecciona un programa para ver los detalles",
  'Space': "Espacio",
  'Loading EPG…': "Cargando guía…",

  // ── Welcome ──────────────────────────────────────────────────────────
  'Hey beautiful Human,': "Hola, hermoso humano,",
  'Hey beautiful Human': "Hola, hermoso humano",
  'Welcome to VesperTV': "Bienvenido a VesperTV",
  'Add your first playlist?': "¿Añadir tu primera lista?",
  'Add a playlist to kick things off, or skip for now if you just want to browse and discover the app without content.':
      "Añade una lista para empezar, u omítelo por ahora si solo quieres recorrer y descubrir la app sin contenido.",

  // ── Add playlist ─────────────────────────────────────────────────────
  'Add Playlist': "Añadir lista",
  'Paste some text first.': "Primero pega algún texto.",
  "Couldn't find anything usable in that text.":
      "No se encontró nada útil en ese texto.",
  'Received from your phone — check the details, then press Add Playlist.':
      "Recibido desde tu teléfono: revisa los datos y pulsa «Añadir lista».",
  'Scan the code with your phone and send the form first.':
      "Primero escanea el código con tu teléfono y envía el formulario.",
  'Playlist name is required.': "El nombre de la lista es obligatorio.",
  'Server, username, and password are all required.':
      "Servidor, usuario y contraseña son obligatorios.",
  'M3U playlist URL is required.': "La URL de la lista M3U es obligatoria.",
  'Playlist updated.': "Lista actualizada.",
  'Playlist added.': "Lista añadida.",
  'Download content': "Descargar contenido",
  'This provider has a large catalog. Download everything in the background, or choose which groups to include first?':
      "Este proveedor tiene un catálogo grande. ¿Descargar todo en segundo plano o elegir primero qué grupos incluir?",
  'Choose Groups First': "Elegir grupos",
  'Download All': "Descargar todo",
  'Edit Playlist': "Editar lista",
  'Playlist source': "Origen de la lista",
  'M3U URL': "URL M3U",
  'Xtream Codes': "Xtream Codes",
  'Smart Add': "Añadido inteligente",
  'From phone': "Desde el teléfono",
  'Playlist name': "Nombre de la lista",
  'Name': "Nombre",
  'e.g. My Provider, or 8kStrong': "p. ej. Mi proveedor, o 8kStrong",
  'M3U Playlist URL': "URL de la lista M3U",
  'EPG (XMLTV) URL': "URL de la guía (XMLTV)",
  'Paste the message your provider sent you — we\'ll pull out the server, username, and password.':
      "Pega el mensaje que te envió tu proveedor; sacaremos el servidor, el usuario y la contraseña.",
  'Paste provider message': "Pegar mensaje del proveedor",
  'Parse': "Analizar",
  'Confirm the server': "Confirmar el servidor",
  'No server URL found in that text — enter it below.':
      "No hay URL de servidor en ese texto; escríbela abajo.",
  'Server URL (e.g. http://host:port)':
      "URL del servidor (p. ej. http://host:puerto)",
  'Username': "Usuario",
  'Password': "Contraseña",
  'Custom EPG (XMLTV) URL — optional': "URL de guía propia (XMLTV) — opcional",
  'Leave blank to use the panel\'s own xmltv.php. Set this if your provider\'s EPG is empty or unreliable (e.g. a third-party feed like EPGgenius) — it only fills in a channel if that feed\'s ids match this panel\'s.':
      "Déjalo vacío para usar el xmltv.php del panel. Rellénalo si la guía de tu proveedor está vacía o no es fiable (p. ej. una fuente externa como EPGgenius); solo completa un canal si los ID de esa fuente coinciden con los del panel.",
  'Paste different text': "Pegar otro texto",
  'Status': "Estado",
  'Failed to add playlist: {p}': "No se pudo añadir la lista: {p}",
  'Save Changes': "Guardar cambios",
  'Fill in the form on the left, then press {p} above.':
      "Rellena el formulario de la izquierda y pulsa «{p}» arriba.",
  'Unexpected Xtream API response': "Respuesta inesperada de la API Xtream",
  'Invalid Xtream username/password':
      "Usuario o contraseña de Xtream no válidos",
  'Xtream account is not active (status: {status})':
      "La cuenta Xtream no está activa (estado: {status})",

  // ── Phone pairing ────────────────────────────────────────────────────
  'Code expired': "Código caducado",
  'Add from your phone': "Añadir desde tu teléfono",
  'Typing a long password with a remote is painful. Scan this code with your phone camera and fill in the form there — it appears here for you to check and add.':
      "Escribir una contraseña larga con el control remoto es un fastidio. Escanea este código con la cámara del teléfono y rellena el formulario allí; aparecerá aquí para que lo revises y lo añadas.",
  'Scan with your phone (mobile data is fine).':
      "Escanea con tu teléfono (los datos móviles sirven).",
  'Connect your phone to the same Wi-Fi as this TV, then scan.':
      "Conecta tu teléfono al mismo Wi-Fi que esta TV y luego escanea.",
  'Fill in the form and tap Send to TV.':
      "Rellena el formulario y toca «Send to TV».",
  'Check the details here, then press Add Playlist.':
      "Revisa los datos aquí y pulsa «Añadir lista».",
  'Waiting for your phone…': "Esperando a tu teléfono…",
  'Or open on the phone:': "O abre en el teléfono:",
  'Your details are encrypted on the phone; the relay only passes along scrambled data and deletes it.':
      "Tus datos se cifran en el teléfono; el relé solo transmite datos cifrados y luego los borra.",
  'New code': "Nuevo código",
  'Phone on this Wi-Fi? Use the Wi-Fi code':
      "¿Teléfono en este Wi-Fi? Usa el código Wi-Fi",
  'Phone not on this Wi-Fi? Use the other code':
      "¿Teléfono fuera de este Wi-Fi? Usa el otro código",

  // ── Channel linking / EPG matching ───────────────────────────────────
  'Add and enable a second playlist first — a link connects a channel on one playlist to its equivalent on another.':
      "Primero añade y activa una segunda lista: un enlace une un canal de una lista con su equivalente en otra.",
  'Auto-Pair Channels': "Emparejar auto.",
  'Unpair Channels': "Desemparejar",
  'Reviewing {reviewFilter} auto-paired channel{s} — type to search all instead':
      "Revisando canales emparejados auto. ({reviewFilter}): escribe para buscar en todos",
  'Search your channels': "Buscar en tus canales",
  'Not linked': "Sin enlazar",
  'Linked channel no longer available':
      "El canal enlazado ya no está disponible",
  'Linked to {p}: {name}': "Enlazado a {p}: {name}",
  'Clear link': "Quitar enlace",
  'Link "{name}"': "Enlazar «{name}»",
  'Search other playlists\' channels': "Buscar en los canales de otras listas",
  'No matches.': "Sin coincidencias.",
  'No EPG feed has been loaded yet this session — run "Update EPG Now" first so there\'s a channel directory to match against.':
      "Aún no se cargó ninguna guía en esta sesión: ejecuta primero «Act. guía» para tener un directorio de canales.",
  'No EPG feed has been loaded yet this session — run "Update EPG Now" above first so there\'s a channel directory to search.':
      "Aún no se cargó ninguna guía en esta sesión: ejecuta primero «Act. guía» (arriba) para tener un directorio de canales.",
  'Assigned: {p}': "Asignado: {p}",
  'Matched automatically': "Asociado automáticamente",
  'Clear assignment': "Quitar asignación",
  'Assign "{channelName}"': "Asignar «{channelName}»",
  'Search the EPG feed\'s channels': "Buscar en los canales de la guía",
  'No EPG feed has been loaded yet this app session — go back and run "Update EPG Now" first.':
      "Aún no se cargó ninguna guía en esta sesión: vuelve atrás y ejecuta primero «Act. guía».",
  'Now: {title}': "Ahora: {title}",
  'No current program data': "Sin programa actual",
  'Channels are pairing, please wait…': "Emparejando canales, espera…",
  'No new matches found — anything still unmatched needs a manual pick.':
      "No hay nuevas coincidencias; lo que falte hay que elegirlo a mano.",
  'Paired {paired} channel{s} automatically.':
      "Canales emparejados automáticamente: {paired}.",
  'Review': "Revisar",
  'Continue': "Continuar",
  'Nothing was auto-paired — there\'s nothing to undo.':
      "No se emparejó nada automáticamente; no hay nada que deshacer.",
  'Undo {autoPairedCount} automatic pairing{s}? Anything you\'ve set by hand is kept.':
      "¿Deshacer los emparejamientos automáticos ({autoPairedCount})? Lo que hiciste a mano se conserva.",
  'Unpair': "Desemparejar",

  // ── Check for updates ────────────────────────────────────────────────
  'Couldn\'t open the download link.':
      "No se pudo abrir el enlace de descarga.",
  'Allow installing updates': "Permitir instalar actualizaciones",
  'Android needs one-time permission for VesperTV to install an update it downloaded. The next screen is Android\'s own settings — turn the toggle on, then come back here and press Install again.':
      "Android necesita un permiso único para que VesperTV instale una actualización descargada. La siguiente pantalla es de los ajustes de Android: activa la opción, vuelve aquí y pulsa Instalar otra vez.",
  'Check for Updates': "Buscar actualizaciones",
  'Current version: —': "Versión actual: —",
  'Current version: {currentVersion}': "Versión actual: {currentVersion}",
  'Checking...': "Comprobando…",
  'You\'re on the latest version.': "Tienes la última versión.",
  'Check Again': "Volver a comprobar",
  'Version {version} is available': "La versión {version} está disponible",
  'Open Download Page': "Abrir página de descarga",
  'Opens in your browser — unzip the download and run VesperTV.exe to update, replacing the old folder.':
      "Se abre en tu navegador: descomprime la descarga y ejecuta VesperTV.exe para actualizar, reemplazando la carpeta anterior.",
  "Opens in your browser — open the downloaded file and drag VesperTV into Applications, replacing the old one.":
      "Se abre en tu navegador: abre el archivo descargado y arrastra VesperTV a Aplicaciones, reemplazando la versión anterior.",
  'Download & Install': "Descargar e instalar",
  'Downloading update... {p}%': "Descargando actualización… {p} %",
  'Download complete.': "Descarga completa.",
  'Install': "Instalar",
  'Android will ask you to confirm the install — that\'s normal, not every app can skip it.':
      "Android te pedirá que confirmes la instalación; es normal, no todas las apps pueden saltarse ese paso.",
  'Something went wrong: {p}': "Algo salió mal: {p}",
  'unknown error': "error desconocido",
  'Try Again': "Reintentar",
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minute.':
      "GitHub está limitando temporalmente las comprobaciones desde esta red; vuelve a intentarlo en {n} minuto aprox.",
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minutes.':
      "GitHub está limitando temporalmente las comprobaciones desde esta red; vuelve a intentarlo en {n} minutos aprox.",
  'GitHub is temporarily rate-limiting update checks from this network — try again shortly.':
      "GitHub está limitando temporalmente las comprobaciones desde esta red; vuelve a intentarlo en un rato.",

  // ── EPG settings ─────────────────────────────────────────────────────
  'No EPG URL set yet — add a playlist first.':
      "Todavía no hay URL de guía; primero añade una lista.",
  'Cache cleared.': "Caché borrada.",
  'EPG': "Guía (EPG)",
  'General': "General",
  'EPG Matching': "Asoc. de guía",
  'Channel Pairing': "Emparejar canales",
  'Auto-refresh interval': "Intervalo de act. automática",
  '{p} hours': "{p} horas",
  'EPG never updated': "La guía nunca se actualizó",
  'EPG last updated: {p}': "Última act. de la guía: {p}",
  'Update EPG Now': "Act. guía",
  'Clear Cache': "Borrar caché",
  'Clears the cached EPG and catalog data — playlist source, favorites, and group visibility are kept.':
      "Borra la guía y el catálogo en caché; se conservan el origen de las listas, los favoritos y la visibilidad de los grupos.",
  'Fixes a channel with no program data by manually assigning it to an entry in the loaded EPG feed — useful when a provider\'s own id doesn\'t match a third-party source.':
      "Arregla un canal sin programación asignándolo a mano a una entrada de la guía cargada; útil cuando el ID del proveedor no coincide con una fuente externa.",
  'Links a channel on one playlist to its equivalent on another. If a live channel fails to load, or you switch to it yourself from the player, playback can fall back to the paired channel on the other playlist instead.':
      "Une un canal de una lista con su equivalente en otra. Si un canal en vivo no carga, o cambias tú desde el reproductor, la reproducción puede pasar al canal emparejado de la otra lista.",

  // ── General settings ─────────────────────────────────────────────────
  'Clear search & channel history?':
      "¿Borrar el historial de búsqueda y canales?",
  'Removes your recent searches and the History list of live channels.':
      "Elimina tus búsquedas recientes y el historial de canales en vivo.",
  'Search and channel history cleared.':
      "Historial de búsqueda y canales borrado.",
  'Clear Movies & TV Shows history?':
      "¿Borrar el historial de películas y series?",
  'Removes Continue Watching and the saved progress of every movie and episode.':
      "Elimina Seguir viendo y el progreso guardado de cada película y episodio.",
  'Movies & TV Shows history cleared.':
      "Historial de películas y series borrado.",
  'Language': "Idioma",
  'Follows the device language': "Usa el idioma del dispositivo",
  'Automatic': "Automático",
  "Fallback": "Respaldo",
  'Startup': "Inicio",
  'Resume last channel in full screen':
      "Reanudar el último canal en pantalla completa",
  'Opens the last live channel full screen after the splash.':
      "Abre el último canal en vivo en pantalla completa tras la pantalla de inicio.",
  'Resume last channel with the guide open':
      "Reanudar el último canal con la guía abierta",
  'Plays the last live channel in the small preview, with the channel list.':
      "Reproduce el último canal en vivo en la vista previa pequeña, con la lista de canales.",
  'Both off: nothing plays at startup (a "Hold > to resume" reminder instead).':
      "Ambos desactivados: no se reproduce nada al iniciar (un aviso «Mantén > para reanudar» en su lugar).",
  'Tabs': "Pestañas",
  'Hide Movies and TV Shows': "Ocultar Películas y Series",
  'Removes both tabs and their search results, e.g. if you watch movies and shows elsewhere.':
      "Quita ambas pestañas y sus resultados de búsqueda, p. ej. si ves películas y series en otro lugar.",
  'Favorite channels are in the TV tab, under Favourites.':
      "Los canales favoritos están en la pestaña TV, en Favoritos.",
  'Show the Multiview tip': "Mostrar el consejo de Multivista",
  'The connections reminder shown when opening Multiview.':
      "El aviso sobre conexiones al abrir la Multivista.",
  'Resume reminder': "Aviso para reanudar",
  'Show the "Hold > to resume" reminder':
      "Mostrar el aviso «Mantén > para reanudar»",
  'The pill at the bottom while a channel plays in the background. Off: hidden.':
      "La píldora de abajo mientras un canal suena en segundo plano. Desactivado: oculta.",
  'The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.':
      "La píldora de abajo mientras un canal suena en segundo plano. Desactivado: oculta; mantener Derecha sigue reanudando.",
  'Clear search & channel history': "Borrar historial de búsqueda y canales",
  'Recent searches and the live channel History':
      "Búsquedas recientes e historial de canales en vivo",
  'Clear Movies & TV Shows history': "Borrar historial de películas y series",
  'Continue Watching and saved progress': "«Seguir viendo» y progreso guardado",

  // ── Group management / hidden channels ───────────────────────────────
  'Leave group selection?': "¿Salir de la selección de grupos?",
  'Your show/hide choices are saved, and anything still visible will start downloading — same as pressing Done.':
      "Tus elecciones de mostrar/ocultar se guardan y todo lo visible empezará a descargarse, igual que al pulsar Listo.",
  'Leave': "Salir",
  'Save playlist?': "¿Guardar la lista?",
  'Your playlist will be saved with the selected groups. You can always add or remove groups later in Settings > Group Management.':
      "Tu lista se guardará con los grupos elegidos. Siempre puedes añadir o quitar grupos después en Ajustes > Gestión de grupos.",
  'Confirm': "Confirmar",
  'Group Management': "Gestión de grupos",
  'Done': "Listo",
  'If you are done selecting your groups, press Confirm below.\n\nIf you are not done yet, press Left to go back to your categories.':
      "Si terminaste de elegir tus grupos, pulsa Confirmar abajo.\n\nSi aún no, pulsa Izquierda para volver a tus categorías.",
  'No categories yet — load a playlist first.':
      "Aún no hay categorías; primero carga una lista.",
  'Search groups': 'Buscar grupos',
  "Countries": "Países",
  "Countries and prefixes": "Países y prefijos",
  "{count} hidden": "{count} ocultos",
  "Shown groups": "Grupos visibles",
  "Hidden groups": "Grupos ocultos",
  "No groups here.": "No hay grupos aquí.",
  "Hide every group": "Ocultar todos los grupos",
  "Then select the countries to keep.":
      "Luego elige los países que quieres conservar.",
  "All hidden. Select the countries to keep.":
      "Todo oculto. Elige los países que quieres conservar.",
  "Found at the start of the group names. Select one to show or hide all its groups at once.":
      "Encontrados al principio de los nombres de grupo. Elige uno para mostrar u ocultar todos sus grupos a la vez.",
  "1 group": "1 grupo",
  "{count} groups": "{count} grupos",
  "{shown} of {total} shown": "{shown} de {total} visibles",
  "Groups without a country": "Grupos sin país",
  '{shown} of {total} groups': '{shown} de {total} grupos',
  'Show results': 'Mostrar resultados',
  'Hide results': 'Ocultar resultados',
  'No groups start with "{query}".': 'Ningún grupo empieza por «{query}».',
  'Show All': "Mostrar todo",
  'Hide All': "Ocultar todo",
  'Hidden channels': "Canales ocultos",
  'No channels are individually hidden. Hide one from its row in the Live TV list.':
      "No hay canales ocultos individualmente. Oculta uno desde su fila en la lista de TV en vivo.",
  'Unhide': "Mostrar",
  'Show group': "Mostrar grupo",
  'Hide group': "Ocultar grupo",

  // ── Playlist manager / priority ──────────────────────────────────────
  'Playlist Manager': "Gestor de listas",
  'Playlist Priority': "Prioridad de listas",
  'Which playlist\'s groups show first, per tab':
      "Qué lista muestra sus grupos primero, por pestaña",
  'No playlists yet — tap "Add Playlist" above to get started.':
      "Aún no hay listas: pulsa «Añadir lista» arriba para empezar.",
  'Delete playlist?': "¿Eliminar la lista?",
  'This removes "{name}"\'s login and cached catalog from this device. Its favorited channels/movies stay in your shared Favorites list, but will no longer play unless you add this playlist back.':
      "Esto elimina de este dispositivo la cuenta y el catálogo en caché de «{name}». Sus canales y películas favoritos siguen en tus Favoritos, pero no se reproducirán hasta que vuelvas a añadir esta lista.",
  'Delete': "Eliminar",
  'Add backup server': "Añadir servidor de respaldo",
  'The full address, exactly like the main one — for example http://backup.example.com:8080':
      "La dirección completa, igual que la principal; por ejemplo http://backup.example.com:8080",
  'Server address': "Dirección del servidor",
  'Add': "Añadir",
  'Edit login': "Editar cuenta",
  'Delete playlist': "Eliminar lista",
  'This Playlist': "Esta lista",
  'Playlist enabled': "Lista activada",
  'Frees up this account\'s stream slot for another device — stops playback here immediately, keeps everything else intact.':
      "Libera la conexión de esta cuenta para otro dispositivo: detiene la reproducción aquí al instante y conserva todo lo demás.",
  'Login Details': "Datos de la cuenta",
  'Server': "Servidor",
  'Expires': "Caduca",
  'Max connections': "Conexiones máx.",
  'Backup Servers': "Servidores de respaldo",
  'None yet. If your provider gave you more than one server address for this same account, add them here and this playlist will try them in order whenever the main one can\'t be reached.':
      "Ninguno todavía. Si tu proveedor te dio más de una dirección de servidor para esta misma cuenta, añádelas aquí y la lista las probará en orden cuando la principal no responda.",
  'Same username and password as above — only the address differs. Tried in order, a few seconds apart, and whichever answers is used first next time.':
      "Mismo usuario y contraseña que arriba; solo cambia la dirección. Se prueban en orden, con unos segundos entre cada uno, y el que responda se usa primero la próxima vez.",
  'Content Overview': "Resumen del contenido",
  'Not loaded yet.': "Aún no cargado.",
  '{p} live channels · {p2} movie categories · {p3} TV show categories':
      "{p} canales en vivo · {p2} categorías de películas · {p3} categorías de series",
  '{p} live · {p2} movies · {p3} TV shows':
      "{p} en vivo · {p2} películas · {p3} series",
  'Last updated: {p}': "Última act.: {p}",
  'Added: {p}': "Añadida: {p}",
  'Hidden Channels': "Canales ocultos",
  'Hide a group here and it\'s excluded from the background download too, not just the browse tabs.':
      "Un grupo oculto aquí también se excluye de la descarga en segundo plano, no solo de las pestañas.",
  'Full Catalog Sync': "Sincronización completa del catálogo",
  'Update content every': "Actualizar contenido cada",
  '1 day': "1 día",
  '{d} days': "{d} días",
  'A stale sync prompts "Update content now?" on launch instead of running automatically.':
      "Una sincronización antigua muestra «¿Actualizar el contenido ahora?» al iniciar, en vez de hacerse sola.",
  'in use': "en uso",
  'Remove {server}': "Quitar {server}",
  'Which playlist\'s groups show first — set independently for each tab below.':
      "Qué lista muestra sus grupos primero; se ajusta por separado para cada pestaña de abajo.",
  'Add another enabled playlist to set a priority between them.':
      "Añade otra lista activada para fijar una prioridad entre ellas.",
  'Live TV order': "Orden de TV en vivo",
  'Movies order': "Orden de películas",
  'TV Shows order': "Orden de series",
  'Move up': "Subir",
  'Move down': "Bajar",
  'Move left': "Mover a la izquierda",
  'Move right': "Mover a la derecha",
  'Playlist added': "Lista añadida",
  'This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.':
      "Esta lista está desactivada en este dispositivo: actívala en Ajustes > Gestor de listas para ver.",

  // ── Profiles / PIN ───────────────────────────────────────────────────
  'Profiles': "Perfiles",
  'Add Profile': "Añadir perfil",
  'Rename profile': "Renombrar perfil",
  'Delete "{name}"?': "¿Eliminar «{name}»?",
  'Their favorites, hidden groups, and watch history are deleted too. This can\'t be undone.':
      "También se eliminan sus favoritos, grupos ocultos e historial. No se puede deshacer.",
  'Switch to another profile before deleting this one':
      "Cambia a otro perfil antes de eliminar este",
  'Delete profile': "Eliminar perfil",
  'This is the active profile': "Este es el perfil activo",
  'Switch to this profile': "Cambiar a este perfil",
  'Rename': "Renombrar",
  'What this profile can see': "Lo que puede ver este perfil",
  'Groups — {name}': "Grupos — {name}",
  'Hidden channels — {name}': "Canales ocultos — {name}",
  'For a child — hides every group, including adult content, by default. A parent unhides specific categories per playlist afterward in Group Management. A PIN is required to switch away from this profile or to open Settings while it\'s active.':
      "Para un niño: oculta todos los grupos por defecto, incluido el contenido para adultos. Después, un adulto muestra categorías concretas por lista en Gestión de grupos. Se necesita un PIN para salir de este perfil o abrir Ajustes mientras esté activo.",
  'Create': "Crear",
  'Incorrect PIN': "PIN incorrecto",
  "PINs didn't match — try again": "Los PIN no coinciden; inténtalo de nuevo",
  'Enter PIN': "Escribe el PIN",
  'Confirm PIN': "Confirma el PIN",
  'Set a PIN': "Elige un PIN",
  'Too many attempts — try again in {p}s':
      "Demasiados intentos; inténtalo de nuevo en {p} s",

  // ── Settings menu ────────────────────────────────────────────────────
  'M3U URL or Xtream Codes login': "URL M3U o cuenta Xtream Codes",
  'Every playlist: login, groups, enable/disable':
      "Todas las listas: cuenta, grupos, activar/desactivar",
  'Separate favorites, history & hidden groups per viewer':
      "Favoritos, historial y grupos ocultos separados por persona",
  'Language and history': "Idioma e historial",
  'Language, startup, Multiview and history':
      "Idioma, inicio, Multivista e historial",
  'Theme': "Tema",
  'Clock, accent color, layout': "Reloj, color, diseño",
  'Auto-refresh, channel matching & pairing, clear cache':
      "Act. automática, asociación y emparejado de canales, borrar caché",
  'TMDB (Release Dates)': "TMDB (fechas de estreno)",
  'Optional key for sorting by real release date':
      "Clave opcional para ordenar por fecha de estreno real",
  'Download and install the latest release':
      "Descargar e instalar la última versión",
  'Version —': "Versión —",
  'Version {version}': "Versión {version}",
  'Report any bugs or glitches to noxqcx@gmail.com':
      "Informa de errores o fallos a noxqcx@gmail.com",

  // ── Theme ────────────────────────────────────────────────────────────
  'Show clock': "Mostrar reloj",
  'Displays the current time in the top bar':
      "Muestra la hora en la barra superior",
  "Clock in full screen": "Reloj en pantalla completa",
  "A small clock in the top-right corner of the full-screen player":
      "Un pequeño reloj en la esquina superior derecha del reproductor a pantalla completa",
  'Theme color': "Color del tema",
  'Auto picks phone vs TV layout by screen size — force one if your box isn\'t detected correctly.':
      "«Auto» elige el diseño de teléfono o TV según la pantalla; fuerza uno si tu equipo no se detecta bien.",
  'Live TV guide': "Guía de TV en vivo",
  'Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel\'s now/next at a time.':
      "«Parrilla» muestra todos los canales a la vez en una cuadrícula desplazable, en lugar del ahora/después de un solo canal.",
  'Full-screen video behind the guide':
      "Vídeo a pantalla completa detrás de la guía",
  'The live channel fills the screen behind a see-through guide showing 3 rows':
      "El canal en directo llena la pantalla detrás de una guía transparente de 3 filas",
  'Auto': "Auto",
  'Phone': "Teléfono",
  'Timeline': "Parrilla",
  'Platinum': "Platino",
  'Rosé': "Rosé",
  'Neon Purple': "Morado neón",
  'Neon Green': "Verde neón",
  'Aqua': "Aguamarina",
  'Red': "Rojo",
  'Blue': "Azul",
  'Dark / Gold': "Negro / Oro",
  "Graphite": "Grafito",
  "Focus style": "Estilo del foco",
  "Standard": "Estándar",
  "Quiet": "Discreto",
  "How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.":
      "Cómo se muestra el elemento seleccionado. Discreto: se eleva un poco con un contorno fino y un tono suave, sin brillo ni anillo dorado, y sin Acabado refinado. Solo para este perfil.",

  // ── TMDB ─────────────────────────────────────────────────────────────
  'Cleared — TMDB sorting is now off':
      "Borrada: el orden por TMDB está desactivado",
  'Saved — key verified with TMDB ✓': "Guardada: clave verificada con TMDB ✓",
  'Saved, but TMDB rejected this key — double-check it\'s correct':
      "Guardada, pero TMDB rechazó esta clave; revisa que sea correcta",
  'What\'s New refreshed from TMDB': "Novedades actualizadas desde TMDB",
  'TMDB (The Movie Database) is a free, independent movie and TV database — not your IPTV provider. Adding your own free TMDB key lets VesperTV look up a title\'s actual real-world release date, which powers two things: a "TMDB" sort option on any group\'s "Expand catalog" screen, and a more accurate "What\'s New" row (ordered by real release date instead of just when your provider added the title).':
      "TMDB (The Movie Database) es una base de datos de películas y series gratuita e independiente; no es tu proveedor IPTV. Con tu propia clave gratuita de TMDB, VesperTV consulta la fecha de estreno real de un título, lo que sirve para dos cosas: una opción de orden «TMDB» en la pantalla «Catálogo completo» de cada grupo, y una fila de «Novedades» más precisa (ordenada por fecha de estreno real en vez de por cuándo la añadió tu proveedor).",
  'This is completely optional and free — VesperTV works 100% without it. Without a key, sorting just falls back to whenever your provider added or updated each title, which is still available and works fine on its own.':
      "Es totalmente opcional y gratis: VesperTV funciona al 100 % sin ella. Sin clave, el orden usa la fecha en que tu proveedor añadió o actualizó cada título, que también funciona bien.",
  'To get one: create a free account at themoviedb.org, then generate an API key under Settings > API (choose "Personal use" when asked) and paste it below. VesperTV never collects or shares it — it\'s stored only on this device.':
      "Para obtenerla: crea una cuenta gratis en themoviedb.org, genera una clave API en Settings > API (elige «Personal use» cuando te lo pida) y pégala abajo. VesperTV nunca la recopila ni la comparte; solo se guarda en este dispositivo.",
  'TMDB API Key': "Clave API de TMDB",
  'What\'s New only re-checks TMDB about once a week on its own. Use this to force it right now instead of waiting — useful right after saving a key for the first time.':
      "Novedades solo vuelve a consultar TMDB más o menos una vez por semana. Usa esto para forzarlo ahora mismo; útil justo después de guardar una clave por primera vez.",
  'Refresh What\'s New Now': "Actualizar Novedades ahora",
  'This product uses the TMDB API but is not endorsed or certified by TMDB.':
      "Este producto usa la API de TMDB, pero no está respaldado ni certificado por TMDB.",

  // ── Loading phases / connection ──────────────────────────────────────
  'No Title': "Sin título",
  'Reconnecting...': "Reconectando…",
  'Trying to reconnect on backup servers ({p}/{candidates})...':
      "Intentando reconectar en servidores de respaldo ({p}/{candidates})…",
  'Finding live channels... ({p} found)':
      "Buscando canales en vivo… ({p} encontrados)",
  'Finding movies... ({p} found)': "Buscando películas… ({p} encontradas)",
  'Finding TV shows... ({p} found)': "Buscando series… ({p} encontradas)",
  'Connecting to {label} ({p}/{candidates})...':
      "Conectando a {label} ({p}/{candidates})…",
  'Connected to {label}': "Conectado a {label}",
  'Connecting to {label} ({p}/{candidates})... failed':
      "Conectando a {label} ({p}/{candidates})… error",
  'Finding live channels...': "Buscando canales en vivo…",
  'Finding live channels... ({loadedLive} found)':
      "Buscando canales en vivo… ({loadedLive} encontrados)",
  'Finding movie categories...': "Buscando categorías de películas…",
  'Finding movies... ({vodCategories} categories found)':
      "Buscando películas… ({vodCategories} categorías encontradas)",
  'Finding TV show categories...': "Buscando categorías de series…",
  'Finding TV shows... ({seriesCategories} categories found)':
      "Buscando series… ({seriesCategories} categorías encontradas)",
  'Loading full catalog in the background — {p}':
      "Cargando el catálogo completo en segundo plano — {p}",
  'Ready': "Listo",
  '{done}/{total} categories': "{done}/{total} categorías",

  'Failed to load EPG (HTTP {code})': "No se pudo cargar la guía (HTTP {code})",
  'Failed to load playlist from {host} (HTTP {code})':
      "No se pudo cargar la lista desde {host} (HTTP {code})",
  'Xtream request to {server} failed: {action} (HTTP {code})':
      "Falló la solicitud Xtream a {server}: {action} (HTTP {code})",
  'Main': "Principal",
  '{h}h ': "{h} h ",

  // ── Small widgets ────────────────────────────────────────────────────
  'Unpin': "Quitar de favoritos",
  'Pin as favorite': "Fijar como favorito",
  'Next: {p}': "Después: {p}",
  'NOW: {title} ({p}-{p2})': "AHORA: {title} ({p}-{p2})",
  'NEXT: {title} ({p})': "DESPUÉS: {title} ({p})",
  'Hold ': "Mantén ",
  ' to resume': " para reanudar",
  'Expand sidebar': "Expandir panel",
  'Collapse sidebar': "Contraer panel",
  'Pinned channels': "Canales fijados",
  'League manager': "Gestor de ligas",
  'Your leagues': "Tus ligas",
  'League bank': "Banco de ligas",
  'Every league is added.': "Todas las ligas están añadidas.",
  'Added · hold to send back': "Añadida · mantén para devolverla",
  '{name} is back in the league bank': "{name} volvió al banco de ligas",
  'England': "Inglaterra",
  'Spain': "España",
  'Germany': "Alemania",
  'Italy': "Italia",
  'France': "Francia",
  'Europe': "Europa",
  'Cups': "Copas",
  'Americas': "Américas",
  'World': "Mundo",
  'Women': "Femenino",
  'Basketball': "Baloncesto",
  'Hockey': "Hockey",
  'Baseball': "Béisbol",
  'Other': "Otros",
  'Golf': "Golf",
  'Tennis': "Tenis",
  'Rugby': "Rugby",
  'Cricket': "Críquet",
  'Darts': "Dardos",
  'Fighting': "Combate",
  'Motorsport': "Motor",
  'Always for {name}': "Siempre para {name}",
  'Best for a channel that carries the whole series':
      "Ideal para un canal que emite toda la serie",
  'Next game: {date}': "Próximo partido: {date}",
  'No upcoming games listed yet for this league.':
      "Todavía no hay próximos partidos para esta liga.",
  'Transfer to another device': "Transferir a otro dispositivo",
  'Copy all of your data to another device':
      "Copia todos tus datos a otro dispositivo",
  'Copies your playlists, favorites, hidden groups, profiles, watch progress, {tab} (leagues, favourite league, My Teams) and settings to another device. On the same Wi-Fi it goes straight across; anywhere else it goes through an encrypted upload only the code can open. Channels, movies and the guide download again on the new device.':
      "Copia tus listas, favoritos, grupos ocultos, perfiles, progreso, {tab} (ligas, liga favorita, Mis equipos) y ajustes a otro dispositivo. En el mismo Wi-Fi pasa directamente; desde otro lugar pasa por una subida cifrada que solo el código puede abrir. Los canales, películas y la guía se vuelven a descargar en el nuevo dispositivo.",
  'This setup is too big to upload. Use the same-Wi-Fi transfer instead.':
      "Esta configuración es demasiado grande para subirla. Usa la transferencia por el mismo Wi-Fi.",
  'Couldn\'t reach the VesperTV transfer server. Check this device\'s internet connection and try again.':
      "No se pudo contactar con el servidor de transferencia de VesperTV. Revisa la conexión a internet de este dispositivo y vuelve a intentarlo.",
  '{n} hour': "{n} hora",
  '{n} hours': "{n} horas",
  '{n} day': "{n} día",
  '{n} days': "{n} días",
  'Your setup is encrypted on this device and uploaded. Any device that enters the code can copy it until it expires — even with this device turned off. How long should it stay available?':
      "Tu configuración se cifra en este dispositivo y se sube. Cualquier dispositivo que escriba el código puede copiarla hasta que caduque, incluso con este dispositivo apagado. ¿Cuánto tiempo debe estar disponible?",
  'Encrypting and uploading…': "Cifrando y subiendo…",
  'Works on any network until {time}':
      "Funciona en cualquier red hasta: {time}",
  'Anyone with this code can copy your setup, playlist logins included. Changes made after this upload aren\'t in it — upload again to update it.':
      "Cualquiera con este código puede copiar tu configuración, incluidos los accesos de las listas. Los cambios posteriores a esta subida no están incluidos: vuelve a subirla para actualizarla.",
  'Upload again': "Volver a subir",
  'Delete now': "Eliminar ahora",
  'Nothing was found for that code. Check it — the upload may also have expired or been deleted.':
      "No se encontró nada con ese código. Revísalo; la subida también puede haber caducado o haberse eliminado.",
  '9 digits on the same Wi-Fi, 16 digits over the internet':
      "9 dígitos en el mismo Wi-Fi, 16 por internet",
  '24-hour clock': "Reloj de 24 horas",
  'Times show as 21:30': "Las horas se muestran así: 21:30",
  'Times show as 9:30 PM': "Las horas se muestran así: 9:30 PM",
  'Welcome back, legend': "Bienvenido de nuevo, leyenda",
  'No favourites yet. Hold Select on a poster or a group to add one.':
      "Todavía no hay favoritos. Mantén OK sobre un póster o un grupo para añadir uno.",
  'Rotate': "Girar",
  'You have great taste': "Tienes un gusto excelente",
  'Looking sharp today': "Hoy te ves increíble",
  'You make this place better': "Haces de este lugar algo mejor",
  'Hey superstar': "Hola, superestrella",
  'You deserve this break': "Te mereces este descanso",
  'You\'re doing amazing': "Lo estás haciendo genial",
  'Hello, wonderful you': "Hola, persona maravillosa",
  'Smart choice, as always': "Buena elección, como siempre",
  'You light up the room': "Iluminas la habitación",
  'Keep shining, you\'ve got this': "Sigue brillando, tú puedes",
  'You earned some fun today': "Hoy te ganaste un poco de diversión",
  'The world is better with you in it': "El mundo es mejor contigo",
  'Hey champ, welcome in': "Hola, campeón, adelante",
  'Send from this device': "Enviar desde este dispositivo",
  'Shows a code to enter on the other device':
      "Muestra un código para escribir en el otro dispositivo",
  'Both devices on the same Wi-Fi?': "¿Los dos dispositivos en el mismo Wi-Fi?",
  'Send directly, without uploading': "Enviar directamente, sin subir nada",
  'Receive on this device': "Recibir en este dispositivo",
  'Replaces this device\'s setup with the other one\'s':
      "Reemplaza la configuración de este dispositivo por la del otro",
  'This device isn\'t on a Wi-Fi or wired home network.':
      "Este dispositivo no está en una red Wi-Fi o por cable.",
  'Sent! Finish on the other device.':
      "¡Enviado! Termina en el otro dispositivo.",
  'This code has expired. Go back and start again.':
      "Este código caducó. Vuelve atrás y empieza de nuevo.",
  'On the other device, open Settings > Backup & devices > Transfer to another device > Receive, and enter:':
      "En el otro dispositivo, abre Ajustes > Copia y dispositivos > Transferir a otro dispositivo > Recibir y escribe:",
  'This device: {address} · the code works once, for 10 minutes':
      "Este dispositivo: {address} · el código sirve una vez, durante 10 minutos",
  'Couldn\'t find the other device. Check the code, and that both devices are on the same Wi-Fi with the code still showing.':
      "No se encontró el otro dispositivo. Revisa el código y que ambos estén en el mismo Wi-Fi con el código todavía en pantalla.",
  'That code isn\'t right. Check it on the other device.':
      "Ese código no es correcto. Revísalo en el otro dispositivo.",
  'That code has expired or was already used. Start again on the other device.':
      "Ese código caducó o ya se usó. Empieza de nuevo en el otro dispositivo.",
  'The transfer didn\'t go through. Try again.':
      "La transferencia no se completó. Inténtalo de nuevo.",
  'Transfer complete': "Transferencia completa",
  '{app} will close now. Open it again to load your playlists.':
      "{app} se cerrará ahora. Ábrelo de nuevo para cargar tus listas.",
  'Enter the code shown on the other device':
      "Escribe el código que aparece en el otro dispositivo",
  'Ready to copy': "Listo para copiar",
  '{playlists} playlists · {profiles} profiles · {favorites} favorites':
      "Listas: {playlists} · Perfiles: {profiles} · Favoritos: {favorites}",
  'This replaces the playlists, favorites and settings on this device.':
      "Esto reemplaza las listas, favoritos y ajustes de este dispositivo.",
  'Replace my data': "Reemplazar mis datos",
  'Enter the address shown under the code on the other device (This device: …)':
      "Escribe la dirección que aparece bajo el código en el otro dispositivo (Este dispositivo: …)",
  'Code: {code}': "Código: {code}",
  'Type the address instead': "Escribir la dirección",
  '{n} playlist': "{n} lista",
  '{n} playlists': "{n} listas",
  '{n} profile': "{n} perfil",
  '{n} profiles': "{n} perfiles",
  '{n} favorite': "{n} favorito",
  '{n} favorites': "{n} favoritos",
  'Clear favourites?': "¿Borrar favoritos?",
  "Removes every starred item and favourite group from this tab's Favourites.":
      "Quita todos los elementos marcados y grupos favoritos de los Favoritos de esta pestaña.",
  'Favourites cleared.': "Favoritos borrados.",
  'Delete watched history?': "¿Eliminar el historial de visualización?",
  'Removes the History list of live channels.':
      "Borra la lista Historial de canales en directo.",
  'Watched history deleted.': "Historial de visualización eliminado.",
  'NFL RedZone channel': "Canal NFL RedZone",
  // Series detail screen
  'Resume {code}': "Reanudar {code}",
  'Play {code}': "Reproducir {code}",
  '{n} seasons': "{n} temporadas",
  '{n} episodes': "{n} episodios",
  '1 episode': "1 episodio",
  '{m} min': "{m} min",
  '{h} h {m} min': "{h} h {m} min",
  'Episode {n}': "Episodio {n}",
  'Watched': "Visto",
  'More': "Más",
  'Watching': "Viendo",
  'Marked as watched': "Marcado como visto",
  'Marked as unwatched': "Marcado como no visto",
  'Hold to mark as watched': "Mantén pulsado para marcar como visto",
  'Hold to mark as unwatched': "Mantén pulsado para marcar como no visto",
  'Cast: {names}': "Reparto: {names}",
  'Director: {names}': "Dirección: {names}",
  'Specials': "Especiales",
  'Movie and TV artwork and data may come from TMDB (The Movie Database).':
      "Las imágenes y los datos de películas y series pueden provenir de TMDB (The Movie Database).",
  '{appName} {version} is available': "{appName} {version} está disponible",
  "What's new:": "Novedades:",
  'A new version is ready to install.':
      "Hay una nueva versión lista para instalar.",
  'Skip this version': "Omitir esta versión",
  'Later': "Más tarde",
  'See all · stats': "Ver todo · estadísticas",
  'Live games': "Partidos en vivo",
  'Click a game for its stats':
      "Haz clic en un partido para ver sus estadísticas",
  'No games are live right now': "No hay partidos en vivo ahora",
  'RED ZONE': "ZONA ROJA",
  'No channel': "Sin canal",
  'Watch on {channel}': "Ver en {channel}",
  'No channel found. Hold OK on the game in {tab} to pick one.':
      "No se encontró canal. Mantén OK sobre el partido en {tab} para elegir uno.",
  '▲▼ scroll · Back closes': "▲▼ desplazar · Atrás cierra",
  'Passing': "Pases",
  'Rushing': "Carrera",
  'Receiving': "Recepción",
  'Defense': "Defensa",
  'Kicking': "Pateo",
  'Forwards': "Delanteros",
  'Defensemen': "Defensas",
  'Goalies': "Porteros",
  'Batting': "Bateo",
  'Pitching': "Pitcheo",
  'Players': "Jugadores",
  'No stats for this game yet.': "Aún no hay estadísticas de este partido.",
  "No stats for tennis matches.":
      "No hay estadísticas para los partidos de tenis.",
  'Top performers': "Mejores jugadores",
  'Injuries': "Lesiones",
  'Goals': "Goles",
  'pen.': "pen.",
  'Team stats': "Estadísticas de equipo",
  'OK = stats · hold OK = channels · ▶❚❚ = watch':
      "OK = estadísticas · mantener OK = canales · ▶❚❚ = ver",
  '{channel} · full screen': "{channel} · pantalla completa",
  // ── Archive tab ──────────────────────────────────────────────────────
  "Add a source": "Añadir una fuente",
  "Couldn't load the catalog: {error}":
      "No se pudo cargar el catálogo: {error}",
  "Couldn't reach that link.": "No se pudo acceder a ese enlace.",
  "This link failed at the provider. Choose another stream.":
      "Este enlace falló en el proveedor. Elige otro stream.",
  "Menu": "Menú",
  "No playable stream for this title.":
      "No hay ningún stream reproducible para este título.",
  "No sources yet.": "Todavía no hay fuentes.",
  "None of your sources has TV shows.": "Ninguna de tus fuentes tiene series.",
  "None of your sources has movies.": "Ninguna de tus fuentes tiene películas.",
  "Nothing here yet.": "Aún no hay nada aquí.",
  "Refresh": "Actualizar",
  "Source link (ends with manifest.json)":
      "Enlace de la fuente (termina en manifest.json)",
  "That source is already in the list.": "Esa fuente ya está en la lista.",
  "This source lists no episodes for this show.":
      "Esta fuente no muestra episodios para esta serie.",
  "VesperTV ships no sources. The titles you open are requested from the source you added; nothing else is shared.":
      "VesperTV no incluye fuentes. Los títulos que abres se piden a la fuente que añadiste; no se comparte nada más.",
  "Your sources": "Tus fuentes",
  "{n} TV show catalogs": "{n} catálogos de series",
  "{n} movie catalogs": "{n} catálogos de películas",
  "Check the link here, then press Add.":
      "Revisa el enlace aquí y pulsa Añadir.",
  "Hide Movies": "Ocultar Películas",
  "Hide TV Shows": "Ocultar Series",
  "Hide What's New": "Ocultar Novedades",
  "Hide Recordings": "Ocultar grabaciones",
  "Typing a key with a remote is painful. Scan this code with your phone camera and paste the key there — it appears here for you to check and save.":
      "Escribir una clave con un mando es tedioso. Escanea este código con la cámara del teléfono y pega allí la clave: aparecerá aquí para que la revises y la guardes.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and save.":
      "Escribir un enlace largo con un mando es tedioso. Escanea este código con la cámara del teléfono y pega allí el enlace: aparecerá aquí para que lo revises y lo guardes.",
  "Paste the key and tap Send to TV.": "Pega la clave y toca Enviar a la TV.",
  "Check it here, then press Save.": "Revísalo aquí y pulsa Guardar.",
  "Paste the link and tap Send to TV.": "Pega el enlace y toca Enviar a la TV.",
  "Removes the Movies tab and movie search results.":
      "Quita la pestaña Películas y las películas de la búsqueda.",
  "Removes the TV Shows tab and show search results.":
      "Quita la pestaña Series y las series de la búsqueda.",
  "Removes What's New from Movies and TV Shows: they open on All.":
      "Quita Novedades de Películas y Series: se abren en Todo.",
  "Removes the Recordings tab.": "Quita la pestaña Grabaciones.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and add.":
      "Escribir un enlace largo con el mando es un suplicio. Escanea este código con la cámara del móvil y pega ahí el enlace — aparecerá aquí para que lo revises y lo añadas.",
  // Archive: rows, search, stream picker
  'Popular': 'Populares',
  'New': 'Novedades',
  'Featured': 'Destacados',
  'Search movies': 'Buscar películas',
  'Search TV shows': 'Buscar series',
  'Title': 'Título',
  'Searching…': 'Buscando…',
  'Clear search': 'Borrar búsqueda',
  'Results for "{query}"': 'Resultados para «{query}»',
  'No results for "{query}"': 'Sin resultados para «{query}»',
  'Choose a stream': 'Elegir una fuente',
  "Couldn't replay the stream you picked. Choose one to resume.":
      "No se pudo reproducir la fuente que elegiste. Elige una para continuar.",
  'Stream {n}': 'Fuente {n}',
  // Transfer: Archive tab data
  // Media Hub tab (was Extras, before that Archive) + Multiview toggle
  // Trakt & Simkl (trackers_screen.dart, tracker rows)
  'Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.':
      "Seguimiento de lo que ves con Trakt y Simkl; VesperTV no está afiliado ni respaldado por ninguno de los dos.",
  "Sports scores, schedules and standings come from ESPN's and TheSportsDB's public data; VesperTV is not affiliated with or endorsed by either.":
      "Los resultados, horarios y clasificaciones deportivas vienen de los datos públicos de ESPN y TheSportsDB; VesperTV no está afiliado ni respaldado por ninguno de los dos.",
  'Powered by Trakt (trakt.tv) and Simkl (simkl.com).':
      "Con la tecnología de Trakt (trakt.tv) y Simkl (simkl.com).",
  'VesperTV is not affiliated with or endorsed by Trakt or Simkl.':
      "VesperTV no está afiliado ni respaldado por Trakt o Simkl.",
  'Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.':
      "Datos deportivos de ESPN y TheSportsDB, tiempos para saltar la intro de IntroDB. VesperTV no está afiliado ni respaldado por ellos, ni por ninguna liga o equipo que se muestre.",
  'The scores provider asked us to slow down. Scores will be back in a few minutes.':
      "El proveedor de resultados nos pidió ir más despacio. Los resultados volverán en unos minutos.",
  'ESPN refused this connection. VPNs are often blocked: try another VPN server or turn the VPN off.':
      "ESPN rechazó esta conexión. Las VPN suelen estar bloqueadas: prueba otro servidor VPN o desactiva la VPN.",
  "ESPN refused the Sports helper too: in your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "ESPN también rechazó al asistente de deportes: en tu app de VPN, deja VesperTV Sports helper fuera de la VPN (túnel dividido).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN rechazó esta conexión. Las VPN suelen estar bloqueadas: prueba otro servidor VPN, desactiva la VPN o añade el asistente de deportes (Ajustes > Sports Trak) y déjalo fuera de la VPN.",
  "Scores with a VPN":
      "Resultados con una VPN",
  "Sports helper installed":
      "Asistente de deportes instalado",
  "Add the Sports helper":
      "Añadir el asistente de deportes",
  "ESPN, where Sports Trak gets its scores, refuses most VPN servers. The free Sports helper is a small separate app: leave it out of your VPN (split tunneling) and Sports Trak's score requests skip the VPN, while VesperTV and your channels stay in it. It only fetches scores, only for VesperTV.":
      "ESPN, de donde Sports Trak obtiene sus resultados, rechaza la mayoría de los servidores VPN. El asistente de deportes gratuito es una pequeña app aparte: déjala fuera de tu VPN (túnel dividido) y las peticiones de resultados de Sports Trak no pasan por la VPN, mientras VesperTV y tus canales siguen en ella. Solo obtiene resultados, solo para VesperTV.",
  "Leave it out of your VPN":
      "Déjalo fuera de tu VPN",
  "The Sports helper is installed. In your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "El asistente de deportes está instalado. En tu app de VPN, deja VesperTV Sports helper fuera de la VPN (túnel dividido).",
  'Trakt & Simkl': 'Trakt y Simkl',
  'Track what you watch, lists in the Media Hub':
      'Registra lo que ves, listas en el Media Hub',
  'Connected as {name} — press OK to disconnect':
      'Conectado como {name} — pulsa OK para desconectar',
  'Not available in this build yet': 'Aún no disponible en esta versión',
  'Connect a watch tracker: what you watch in the Media Hub is marked as watched on your account, and your lists show up as Media Hub rows. Nothing is sent unless you connect an account.':
      'Conecta un servicio de seguimiento: lo que ves en el Media Hub se marca como visto en tu cuenta y tus listas aparecen como filas en el Media Hub. No se envía nada si no conectas una cuenta.',
  'Watchlist and trending rows, scrobbling':
      'Filas de watchlist y tendencias, scrobbling',
  'Watching and plan-to-watch rows, scrobbling':
      'Filas viendo y por ver, scrobbling',
  'Titles from your lists play through your stream add-ons (Media Hub sources), by IMDb id. Only titles with an IMDb id are reported.':
      'Los títulos de tus listas se reproducen con tus complementos de flujo (fuentes del Media Hub), por id de IMDb. Solo se informan los títulos con id de IMDb.',
  '{name} connected.': '{name} conectado.',
  'Disconnect {name}?': '¿Desconectar {name}?',
  'Its rows leave the Media Hub and plays are no longer reported. Your account itself is untouched.':
      'Sus filas salen del Media Hub y las reproducciones ya no se informan. Tu cuenta no se modifica.',
  'Disconnect': 'Desconectar',
  'Couldn\'t reach {name}. Check the connection.':
      'No se pudo conectar con {name}. Revisa la conexión.',
  'The code expired. Try again.': 'El código caducó. Inténtalo de nuevo.',
  'Sign-in was not completed. Try again.':
      'No se completó el inicio de sesión. Inténtalo de nuevo.',
  'Connect {name}': 'Conectar {name}',
  'On your phone or computer, open': 'En tu teléfono u ordenador, abre',
  'and enter this code:': 'e introduce este código:',
  'Waiting for you to approve…': 'Esperando tu aprobación…',
  'Try again': 'Reintentar',
  'Trakt watchlist': 'Watchlist de Trakt',
  'Trending on Trakt': 'Tendencias en Trakt',
  'Watching on Simkl': 'Viendo en Simkl',
  'Simkl plan to watch': 'Por ver en Simkl',
  // Multiview picker: Live now / Sports shortcuts
  '{n} channels': '{n} canales',
  'No live games on your channels right now':
      'Ningún partido en directo en tus canales ahora mismo',
  // Media Hub: Connect Jellyfin / Emby (media_server_screen.dart)
  'Connect Jellyfin / Emby': 'Conectar Jellyfin / Emby',
  'User name': 'Nombre de usuario',
  'Connect': 'Conectar',
  'Enter the server address and your user name.':
      'Introduce la dirección del servidor y tu nombre de usuario.',
  'Wrong user name or password.': 'Nombre de usuario o contraseña incorrectos.',
  'This account has no movie or TV library.':
      'Esta cuenta no tiene ninguna biblioteca de películas o series.',
  'Couldn\'t find a Jellyfin or Emby server at that address.':
      'No se encontró ningún servidor Jellyfin o Emby en esa dirección.',
  'Sign in to your own Jellyfin or Emby server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server (no transcoding).':
      'Inicia sesión en tu propio servidor Jellyfin o Emby: sus bibliotecas de películas y series aparecen en el Media Hub. Los archivos se reproducen tal como están guardados en el servidor (sin transcodificación).',
  'Your password is only sent to your server. VesperTV keeps the sign-in token the server gives back, not the password.':
      'Tu contraseña solo se envía a tu servidor. VesperTV guarda el token de sesión que devuelve el servidor, no la contraseña.',
  'Media Hub': 'Media Hub',
  'Media Hub sources': 'Fuentes de Media Hub',
  'Add-on sources for the Media Hub tab':
      'Fuentes de complementos para la pestaña Media Hub',
  'Clear Media Hub?': '¿Borrar Media Hub?',
  'Clear Media Hub': 'Borrar Media Hub',
  'Media Hub cleared.': 'Media Hub borrado.',
  'Include Media Hub tab data': 'Incluir los datos de la pestaña Media Hub',
  'Media Hub sources and their watch progress are sent too':
      'También se envían las fuentes de Media Hub y su progreso',
  'The other device keeps its own Media Hub sources':
      'El otro dispositivo conserva sus propias fuentes de Media Hub',
  'Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.':
      'Añade una fuente para explorar películas y series. Funciona cualquier fuente que siga el formato de complemento catálogo/flujo.',
  'That link isn\'t a Media Hub source (it needs movie or series streams).':
      'Ese enlace no es una fuente de Media Hub (necesita flujos de películas o series).',
  'Removes every Media Hub source and its saved catalog from this device.':
      'Quita todas las fuentes de Media Hub y su catálogo guardado de este dispositivo.',
  'Hide Media Hub': 'Ocultar Media Hub',
  'Removes the Media Hub tab.': 'Quita la pestaña Media Hub.',
  'Hide Multiview': 'Ocultar Multivista',
  'Removes the Multiview row and the player\'s Open in Multiview button.':
      'Quita la fila Multivista y el botón Abrir en Multivista del reproductor.',
  // Extras genre filter
  'Genre': 'Género',
  'All genres': 'Todos los géneros',
  'genre.Action': 'Acción',
  'genre.Adventure': 'Aventura',
  'genre.Animation': 'Animación',
  'genre.Biography': 'Biografía',
  'genre.Comedy': 'Comedia',
  'genre.Crime': 'Crimen',
  'genre.Documentary': 'Documental',
  'genre.Drama': 'Drama',
  'genre.Family': 'Familia',
  'genre.Fantasy': 'Fantasía',
  'genre.History': 'Historia',
  'genre.Horror': 'Terror',
  'genre.Mystery': 'Misterio',
  'genre.Romance': 'Romance',
  'genre.Sci-Fi': 'Ciencia ficción',
  'genre.Sport': 'Deporte',
  'genre.Thriller': 'Suspense',
  'genre.War': 'Bélica',
  'genre.Western': 'Western',
  'genre.Reality-TV': 'Telerrealidad',
  'genre.Talk-Show': 'Programa de entrevistas',
  'genre.Game-Show': 'Concurso',
  // Sports: favourite league
  'OK: show/hide or add · Hold OK: favourite league, or send an added league back to the bank':
      'OK: mostrar/ocultar o añadir · Mantén OK: liga favorita, o devolver una liga añadida al banco',
  'Make favourite league': 'Hacerla liga favorita',
  'Remove from favourite': 'Quitar de favorita',
  '{tab} opens on it and its games come first in Live now':
      '{tab} se abre en ella y sus partidos salen primero en En vivo',
  'Send back to the league bank': 'Devolver al banco de ligas',
  'Favourite league': 'Liga favorita',
  // Player side panel: Pull stats
  '◀ ▶ tabs  ·  OK to watch  ·  Hold OK for stats  ·  Back to close':
      '◀ ▶ pestañas  ·  OK para ver  ·  Mantén OK: estadísticas  ·  Atrás para cerrar',
  // Sports hero on Windows
  'Click the game again or Enter: full screen  ·  Esc: stop':
      'Haz clic otra vez en el partido o Intro: pantalla completa  ·  Esc: detener',
  'Click again: watch here  ·  Hold: pick the channel':
      'Clic otra vez: ver aquí  ·  Mantener: elegir el canal',
  // Extras floating Search / Genre bar
  'Movie genres': 'Géneros de películas',
  'TV show genres': 'Géneros de series',
  // Extras: watched history + recent searches
  'Recently watched': 'Vistos recientemente',
  'Clear recent searches': 'Borrar búsquedas recientes',
  // Data pool (player stream details, Settings > General)
  "Data pool": "Data pool",
  "Data pool display": "Mostrar el Data pool",
  "Press OK while a live channel plays to open a second card under the channel info with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Pulsa OK mientras se reproduce un canal en directo para abrir una segunda tarjeta bajo la información del canal con los detalles de la emisión: resolución, fotogramas por segundo, códecs, tasa de bits, variantes de calidad, pistas de audio, búfer y HDR. Desactivado: OK solo muestra la información del canal.",
  "Reading the stream…": "Leyendo la emisión…",
  "Video": "Vídeo",
  "Video bitrate": "Tasa de bits de vídeo",
  "Picture": "Imagen",
  "Quality variants": "Variantes de calidad",
  "One (not adaptive)": "Una (no adaptativa)",
  "Audio": "Audio",
  "Audio tracks": "Pistas de audio",
  "Stream": "Emisión",
  "Buffered": "En búfer",
  "{seconds} s": "{seconds} s",
  "State": "Estado",
  "Buffering…": "Cargando búfer…",
  "Playing for {time}": "Reproduciendo desde hace {time}",
  "Paused": "En pausa",
  "Device HDR": "HDR del dispositivo",
  "Not reported by the stream": "La emisión no lo indica",
  "Mono": "Mono",
  "Stereo": "Estéreo",
  "Direct stream": "Emisión directa",
  "Yes": "Sí",
  "No": "No",
  "Stream bitrate": "Tasa de bits de la emisión",
  "Declared bitrate": "Tasa de bits declarada",
  "Dropped frames": "Fotogramas perdidos",
  "(measured)": "(medido)",
  "Measuring…": "Midiendo…",
  // Settings categories (left panel)
  "Playlists & guide": "Listas y guía",
  "Your playlists and their logins, the TV guide (EPG) and the viewer profiles.":
      "Tus listas y sus accesos, la guía de TV (EPG) y los perfiles.",
  "Everything the Media Hub uses: its add-on sources, online subtitles, Trakt & Simkl watch tracking and the optional TMDB key.":
      "Todo lo que usa el Media Hub: sus fuentes de add-ons, subtítulos en línea, el seguimiento de Trakt y Simkl y la clave TMDB opcional.",
  "Interface": "Interfaz",
  "How the app looks and what it shows: theme, tabs, matching the TV's frame rate, the player's extras and reminders.":
      "Cómo se ve la app y qué muestra: tema, pestañas, ajustar la frecuencia de imagen del televisor, extras del reproductor y recordatorios.",
  "Hide Movies, TV Shows, Media Hub, Recordings or Multiview":
      "Ocultar Películas, Series, Media Hub, Grabaciones o Multiview",
  "Fixes for the picture on some Fire TV sticks":
      "Arreglos para la imagen en algunos Fire TV Stick",
  "Dolby Atmos to your soundbar or receiver":
      "Dolby Atmos a tu barra de sonido o receptor",
  "Surround passthrough (Dolby Atmos)":
      "Sonido envolvente directo (Dolby Atmos)",
  "Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.":
      "Envía el sonido Dolby Digital, Dolby Atmos y DTS sin tocar a tu barra de sonido o receptor (passthrough HDMI), para que pueda reproducir Atmos. Desactivado: este dispositivo convierte antes ese sonido en estéreo/5.1 normal y se pierde el Atmos. Activado, el volumen de ese sonido se ajusta solo en tu TV o receptor, y si no oyes nada en un canal, desactívalo. Multiview siempre usa sonido normal (allí el passthrough dejaba sonar las pantallas silenciadas). Se aplica desde el siguiente canal.",
  "Stream details when you press OK on a channel":
      "Detalles del flujo al pulsar OK en un canal",
  "One list for every playlist, or one per playlist":
      "Una lista para todas las listas, o una por lista",
  "The connections tip when opening Multiview":
      "El aviso de conexiones al abrir Multiview",
  "The \"Hold > to resume\" pill": "La píldora «Mantén > para reanudar»",
  "Language and clock, what plays when the app starts, Fast startup, and clearing your history.":
      "Idioma y reloj, qué se reproduce al iniciar, Inicio rápido y borrar tu historial.",
  "App language and 24-hour clock": "Idioma de la app y reloj de 24 horas",
  "Resume the last channel, Fast startup":
      "Reanudar el último canal, Inicio rápido",
  "Clear searches, channels, Continue Watching":
      "Borrar búsquedas, canales, Seguir viendo",
  "Device & data": "Dispositivo y datos",
  "Move your whole setup to another device, keep a backup of it, and update VesperTV.":
      "Copia toda tu configuración a otro dispositivo, guarda una copia de seguridad y actualiza VesperTV.",
  // Own live groups (Move to group)
  "Move to group…": "Mover a un grupo…",
  "Move {name} to": "Mover {name} a",
  "New group…": "Nuevo grupo…",
  "Back to {group}": "Volver a {group}",
  "New group": "Nuevo grupo",
  "Group name": "Nombre del grupo",
  "{name} is now in {group}": "{name} ahora está en {group}",
  "Delete this group": "Eliminar este grupo",
  "{group} deleted. Its channels are back in their groups.":
      "{group} eliminado. Sus canales vuelven a sus grupos.",
  // Fast startup
  "Press Back to use the app now. Movies and TV Shows keep updating behind it.":
      "Pulsa Atrás para usar la app ya. Películas y Series siguen actualizándose en segundo plano.",
  "Update while VesperTV is closed": "Actualizar con VesperTV cerrado",
  "The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "La guía y tus listas se actualizan con su frecuencia habitual aunque la app esté cerrada, para que estén listas al abrirla. Algunos dispositivos lo pausan en reposo. También cuando VesperTV sigue en pantalla sin que nadie lo use: nunca mientras algo se reproduce, se graba o suena V-Musik, ni durante 30 minutos después del mando.",
  "Update in the background": "Actualizar en segundo plano",
  "When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.":
      "Cuando toca actualizar el contenido, abre directamente la TV en vivo y actualiza Películas y Series en segundo plano. Se van completando durante los próximos minutos y el mando puede ir más lento hasta que termine. Se aplica desde el próximo inicio.",
  "Fast startup": "Inicio rápido",
  "Ask before exiting": "Preguntar antes de salir",
  "Back on the first screen asks before leaving, so one Back too many doesn't close the app.":
      "Atrás en la primera pantalla pregunta antes de salir: un Atrás de más no cierra la aplicación.",
  "Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn't close the app.":
      "Menú en la primera pantalla muestra un aviso, y un segundo Menú va a la pantalla de inicio del Apple TV: un Menú de más no cierra la app.",
  "Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.":
      "Abre la app sin esperar a que carguen Películas y Series; se completan unos segundos después. Para dispositivos rápidos — déjalo desactivado en un aparato antiguo si la app se cierra sola justo después de iniciar. Se aplica en el próximo inicio.",
  // Group hold menu: New group
  "{group} created. Hold OK on a channel > Move to group… to add channels.":
      "{group} creado. Mantén OK en un canal > Mover a un grupo… para añadir canales.",
  // Channel menu: Remove from group
  "Remove from {group}": "Quitar de {group}",
  // Settings > Device & data > Send log
  "Send log": "Enviar registro",
  "Send the app's log to the developer":
      "Enviar el registro de la app al desarrollador",
  "Sending...": "Enviando...",
  "Send again": "Enviar de nuevo",
  "Log sent. Your code:": "Registro enviado. Tu código:",
  "Mention this code on Reddit or Discord with what happened, so the developer can find your log.":
      "Menciona este código en Reddit o Discord junto con lo que pasó, para que el desarrollador encuentre tu registro.",
  "Something not working? Send the app's log to the VesperTV developer. It holds what the app did recently (this session and the last one) and your device model, nothing else.":
      "¿Algo no funciona? Envía el registro de la app al desarrollador de VesperTV. Contiene lo que la app hizo recientemente (esta sesión y la anterior) y el modelo de tu dispositivo, nada más.",
  "Server addresses, user names, passwords and other private details are removed before sending.":
      "Las direcciones de servidor, nombres de usuario, contraseñas y otros datos privados se eliminan antes de enviar.",
  "Too many logs sent from here. Try again in an hour.":
      "Demasiados registros enviados desde aquí. Inténtalo de nuevo en una hora.",
  "Couldn't send the log. Check the internet connection and try again.":
      "No se pudo enviar el registro. Comprueba la conexión a Internet e inténtalo de nuevo.",
  // Recordings (Sports Trak recording, Recordings tab)
  "Watch live": "Ver en directo",
  "Play from the start": "Reproducir desde el principio",
  "What has been recorded so far": "Lo grabado hasta ahora",
  "Stop recording": "Detener la grabación",
  "Keeps what has been recorded": "Conserva lo grabado",
  "Cancel recording": "Cancelar la grabación",
  "Delete recording": "Eliminar la grabación",
  "Frees {size}": "Libera {size}",
  "Removes it from the list": "La quita de la lista",
  "Recordings": "Grabaciones",
  "Recording every {team} game": "Grabando cada partido de {team}",
  "Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.":
      "Aún no hay grabaciones. Mantén OK en un partido de {tab} y elige Grabar, o mantén OK en un canal en directo.",
  "Recording now": "Grabando ahora",
  "Recorded": "Grabados",
  "{used} of {cap} GB used": "{used} usados de {cap} GB",
  "{size} in the network folder": "{size} en la carpeta de red",
  "Copy to this device": "Copiar a este dispositivo",
  "{size}, to watch without the network": "{size}, para ver sin red",
  "Play from the network folder": "Reproducir desde la carpeta de red",
  "Copying to this device. It shows under Downloading.":
      "Copiando a este dispositivo. Aparece en Descargando.",
  "On the network folder": "En la carpeta de red",
  "Looking in the network folder…": "Buscando en la carpeta de red…",
  "The network folder can't be reached: {reason}":
      "No se puede acceder a la carpeta de red: {reason}",
  "Nothing new there. Downloads and recordings that another device saves there show up here.":
      "Nada nuevo. Las descargas y grabaciones que otro dispositivo guarde allí aparecen aquí.",
  "Save only": "Solo guardar",
  "Saved. Its files show in Recordings; this device keeps saving to itself.":
      "Guardado. Sus archivos aparecen en Grabaciones; este dispositivo sigue guardando en sí mismo.",
  "Taking a tablet on a trip? Set up the same folder on it with Save only, then copy what the TV saved there: Recordings > On the network folder.":
      "¿Una tableta de viaje? Configura en ella la misma carpeta con Solo guardar y copia lo que la TV guardó allí: Grabaciones > En la carpeta de red.",
  "The file is no longer in the network folder":
      "El archivo ya no está en la carpeta de red",
  "REC · {size}": "GRAB · {size}",
  "Waiting for a channel": "Esperando un canal",
  "Interrupted · {size}": "Interrumpida · {size}",
  "Missed": "Perdida",
  "Failed": "Fallida",
  "Live channel": "Canal en directo",
  "Start early: {min} min": "Empezar antes: {min} min",
  "Before a show's or game's scheduled start":
      "Antes del inicio previsto de un programa o partido",
  "Keep recording: {min} min": "Seguir grabando: {min} min",
  "After a show's or game's scheduled end, for overtime and late programmes. Ends sooner when another recording needs the connection.":
      "Después del final previsto de un programa o partido, para prórrogas y retrasos. Termina antes si otra grabación necesita la conexión.",
  "Space for recordings: {gb} GB": "Espacio para grabaciones: {gb} GB",
  "{used} used. Recording stops when this is full or the storage has less than 1 GB left.":
      "{used} usados. La grabación se detiene cuando se llena o quedan menos de 1 GB libres.",
  "Save recordings to": "Guardar grabaciones en",
  "USB drive / SD card": "Unidad USB / tarjeta SD",
  "This device": "Este dispositivo",
  "{free} free of {total}": "{free} libres de {total}",
  "Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.":
      "Conecta una unidad USB o una tarjeta SD para grabar en ella. Las grabaciones en este dispositivo se borran si se desinstala VesperTV.",
  "Recording in progress": "Grabación en curso",
  "{title} is recording on {channel}. Your playlist allows one connection, so playing another of its channels stops the recording.":
      "{title} se está grabando en {channel}. Tu lista permite una conexión, así que ver otro de sus canales detiene la grabación.",
  "Recording cancelled": "Grabación cancelada",
  "Not enough free space to record": "No hay espacio suficiente para grabar",
  "Recording {title}": "Grabando {title}",
  "{title} will be recorded": "{title} se grabará",
  "No longer recording every {team} game":
      "Ya no se graban los partidos de {team}",
  "Every {team} game will be recorded": "Se grabará cada partido de {team}",
  "Waiting for a channel in the guide": "Esperando un canal en la guía",
  "Record": "Grabar",
  "{channel} · starts now": "{channel} · empieza ahora",
  "{channel} · from {time}": "{channel} · desde las {time}",
  "Stop recording every {team} game": "Dejar de grabar cada partido de {team}",
  "Record every {team} game": "Grabar cada partido de {team}",
  "Recordings already made are kept": "Las grabaciones hechas se conservan",
  "One team at a time, on the channel {tab} picks":
      "Un equipo a la vez, en el canal que elige {tab}",
  "Replaces {team}": "Sustituye a {team}",
  "Recording stopped": "Grabación detenida",
  "Margins, space and where recordings are saved":
      "Márgenes, espacio y dónde se guardan",
  "Record until the show ends": "Grabar hasta que termine el programa",
  "Record until I stop it": "Grabar hasta que lo detenga",
  "Keeps going across shows (4 hours at most)":
      "Sigue entre programas (4 horas como máximo)",
  "{title} · stops at {time}": "{title} · se detiene a las {time}",
  "No guide for this channel: stops after 2 hours":
      "Sin guía para este canal: se detiene tras 2 horas",
  // Media Hub: Ready tag / Debrid accounts
  "Cleared": "Borrado",
  "Saved — key verified ✓": "Guardado — clave verificada ✓",
  "Saved, but {service} rejected the key — double-check it":
      "Guardado, pero {service} rechazó la clave — revísala",
  "This page doesn't add movies or shows":
      "Esta página no añade películas ni series",
  "Open Media Hub sources": "Abrir fuentes de Media Hub",
  "What these keys do": "Para qué sirven estas claves",
  "Only for the \"Ready\" tag. Add content in Media Hub sources":
      "Solo para la etiqueta «Listo». El contenido se añade en Fuentes de Media Hub",
  // Sports Trak: League bank heading for college conferences
  "College": "Universitario",
  // Settings > General > Support VesperTV
  "Support VesperTV": "Apoyar VesperTV",
  "How you can help": "Cómo ayudar",
  "VesperTV is free and always will be: no ads, no tracking, no paid features. The support page shows how you can help pay for the server, the website and development.":
      "VesperTV es gratis y siempre lo será: sin anuncios, sin rastreo, sin funciones de pago. La página de apoyo explica cómo ayudar a pagar el servidor, el sitio web y el desarrollo.",
  "Supporting is a thank-you, never a paywall: everyone gets the same app.":
      "Apoyar es un agradecimiento, nunca un muro de pago: todos tienen la misma aplicación.",
  // Settings > General > Remote tips
  "Language and clock, what plays when the app starts, Fast startup, your Home wallpaper, clearing your history, and remote tips.":
      "Idioma y reloj, qué se reproduce al iniciar, Inicio rápido, tu fondo de Inicio, borrar el historial y trucos del control remoto.",
  "Remote tips": "Trucos del control",
  "Every hold menu and shortcut, on your phone":
      "Cada menú de mantener pulsado y atajo, en tu teléfono",
  "Every hold menu and remote shortcut, on one page: hold OK on channels, groups and posters, the side panel on ← in full screen, Multiview, Sports Trak and more.":
      "Cada menú de mantener pulsado y atajo del control en una sola página: mantener OK en canales, grupos y pósteres, el panel lateral con ← en pantalla completa, Multiview, Sports Trak y más.",
  "Scan with your phone, or open": "Escanea con tu teléfono, o abre",
  "Open": "Abrir",
  "The basics: hold OK (about half a second) opens a menu almost everywhere. Back always steps out one level. OK twice on a channel = full screen.":
      "Lo básico: mantener OK (medio segundo) abre un menú casi en todas partes. Atrás siempre sale un nivel. OK dos veces en un canal = pantalla completa.",
  "Fetching…": "Obteniendo…",
  // Media Hub: list-only sources
  "Plays through your other sources": "Se reproduce con tus otras fuentes",
  // Search: Media Hub results
  "Search Live TV, Movies, TV Shows & the Media Hub":
      "Buscar TV en vivo, películas, series y el Media Hub",
  // Player: what an unreadable link really served
  "This file's format can't be played here. Try another stream (an MKV or MP4 one).":
      "El formato de este archivo no se puede reproducir aquí. Prueba otra transmisión (MKV o MP4).",
  "Your source sent a message instead of the video:":
      "Tu fuente envió un mensaje en lugar del video:",
  "Check your source (plan limits, active downloads), or pick another stream.":
      "Revisa tu fuente (límites del plan, descargas activas) o elige otra transmisión.",
  // Media Hub: import add-ons (pasted links, Stremio)
  "Added to the Media Hub: {names}": "Añadido al Media Hub: {names}",
  "Added to subtitle add-ons: {names}":
      "Añadido a los add-ons de subtítulos: {names}",
  "Already added: {names}": "Ya añadido: {names}",
  "Not usable in VesperTV: {names}": "No se puede usar en VesperTV: {names}",
  "Couldn't reach: {names}": "No se pudo acceder: {names}",
  "On your phone, scan the code or open":
      "En tu teléfono, escanea el código o abre",
  "Code": "Código",
  "Add {n} add-ons": "Añadir {n} add-ons",
  "Already added": "Ya añadido",
  "Can't play in VesperTV": "No se puede reproducir en VesperTV",
  "Several links at once work too.":
      "También funcionan varios enlaces a la vez.",
  "{n} links checked": "{n} enlaces revisados",
  // Data pool on movies / episodes
  "Press OK while a channel, movie or episode plays to open a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Pulsa OK mientras se reproduce un canal, una película o un episodio para abrir una tarjeta con los detalles de la transmisión: resolución, fotogramas por segundo, códecs, bitrate, variantes de calidad, pistas de audio, búfer y HDR. Desactivado: OK muestra solo la info del canal.",
  "Stream details when you press OK while watching":
      "Detalles de la transmisión al pulsar OK mientras ves",
  // CFL official feed
  'East Division': 'División Este',
  'West Division': 'División Oeste',
  'Score unavailable': 'Marcador no disponible',
  'Passing yards': 'Yardas de pase',
  'Rushing yards': 'Yardas de carrera',
  'Net offence': 'Ataque neto',
  'First downs': 'Primeros downs',
  'Sacks': 'Capturas',
  '2nd down conversions': 'Conversiones de 2.º down',
  'Turnovers': 'Pérdidas de balón',
  'Penalties (yards)': 'Penalizaciones (yardas)',
  'Field goals': 'Goles de campo',
  'Time of possession': 'Tiempo de posesión',
  'Punting': 'Despejes',
  'Kickoffs': 'Saques iniciales',
  'Kickoff returns': 'Retornos de saque inicial',
  'Punt returns': 'Retornos de despeje',

  "Pick channels myself": "Elegir mis canales",
  "All groups": "Todos los grupos",
  "{count} selected": "{count} seleccionados",
  "Select results": "Seleccionar resultados",
  "Clear results": "Desmarcar resultados",
  "Browse all channels": "Ver todos los canales",
  "My sports channels": "Mis canales deportivos",
  "List name": "Nombre de la lista",
  "Add to list": "Añadir a la lista",
  "Create list": "Crear lista",
  "Edit list": "Editar lista",
  "Versions": "Versiones",
  "My lists": "Mis listas",
  "League networks": "Canales de ligas",
  "Sports networks": "Canales deportivos",
  "Regional channels": "Canales regionales",
  "Channels": "Canales",
  "Games": "Partidos",
  "Use a playlist group": "Usar un grupo de lista",
  "Rename list": "Renombrar lista",
  "Delete list": "Eliminar lista",

  "Filters": "Filtros",
  "Edit tags": "Editar etiquetas",
  "Country": "País",
  "Network": "Cadena",
  "Sport": "Deporte",
  "League": "Liga",
  "Group": "Grupo",
  "Unknown": "Desconocido",
  "Clear all": "Borrar todo",
  "Keep this list updated": "Mantener esta lista actualizada",
  "Comma-separated tags": "Etiquetas separadas por comas",
  "Add sources": "Añadir fuentes",
  "More sources": "Más fuentes",
  "Your added source": "Fuente añadida por ti",
  "This game": "Este partido",
  "hockey": "Hockey",
  "basketball": "Baloncesto",
  "football": "Fútbol americano",
  "soccer": "Fútbol",
  "baseball": "Béisbol",
  "tennis": "Tenis",
  "golf": "Golf",
  "racing": "Automovilismo",

  "Trailer": "Tráiler",
  "Cast": "Reparto",
  "Unable to open trailer": "No se pudo abrir el tráiler",
  "Next episode airs {date}": "El próximo episodio se emite el {date}",
  "Next episode: {code} · {date}": "Próximo episodio: {code} · {date}",
  "YouTube playback needs Android System WebView or Microsoft Edge WebView2.":
      "La reproducción de YouTube requiere Android System WebView o Microsoft Edge WebView2.",
  "YouTube could not play this video ({code}).":
      "YouTube no puede reproducir este vídeo ({code}).",
  "Open in YouTube": "Abrir en YouTube",
  "Back 10 seconds": "Retroceder 10 segundos",
  "Forward 10 seconds": "Avanzar 10 segundos",
  "Play / pause": "Reproducir / pausar",
  "Mark season watched": "Marcar temporada como vista",
  "Mark season unwatched": "Marcar temporada como no vista",
  "Season {season} marked as watched": "Temporada {season} marcada como vista",
  "Season {season} marked as unwatched":
      "Temporada {season} marcada como no vista",
  "Colour": "Color",
  "Kids profile": "Perfil infantil",
  "Photo": "Foto",
  "Profile": "Perfil",
  "Actions": "Acciones",
  "Active": "Activo",
  "Kids & PIN": "Niños y PIN",
  "Scan with your phone to add a photo":
      "Escanea con tu teléfono para añadir una foto",
  "Choose a photo": "Elegir una foto",
  "Remove photo": "Eliminar foto",
  "Choose a photo and tap Send to TV.": "Elige una foto y pulsa Enviar a TV.",
  "Your photo appears here automatically.":
      "Tu foto aparece aquí automáticamente.",
  "Could not read photo. Choose a JPEG or PNG under 2 MB.":
      "No se pudo leer la foto. Elige un JPEG o PNG de menos de 2 MB.",
  "Could not save profile. Try again.":
      "No se pudo guardar el perfil. Inténtalo de nuevo.",
  "Watch history": "Historial de reproducción",
  "Hidden groups and channels": "Grupos y canales ocultos",
  "Home rows layout": "Diseño de filas de inicio",
  "What should this profile get from Main?":
      "¿Qué debe copiar este perfil de Principal?",
  "Copies are independent. Playlists, accounts and device settings stay shared.":
      "Las copias son independientes. Listas, cuentas y ajustes del dispositivo siguen compartidos.",
  "Everything": "Todo",
  "None": "Nada",
  "Save name": "Guardar nombre",
  "Saving…": "Guardando…",
  "Profile restrictions are fixed when the profile is created.":
      "Las restricciones se fijan al crear el perfil.",
  "{n} groups allowed": "{n} grupos permitidos",
  "{groups} groups hidden · {channels} channels hidden":
      "{groups} grupos ocultos · {channels} canales ocultos",
  "Main cannot be deleted": "No se puede eliminar Principal",
  "Hold OK on a profile to edit it. Hold OK on a season to mark it watched or unwatched.":
      "Mantén OK en un perfil para editarlo o en una temporada para marcarla vista o no vista.",
  'Coming soon': 'Próximamente',
  "Expand": "Expandir",
  "Fill the screen with the Timeline guide":
      "Llenar la pantalla con la guía de programación",
  "Channel numbers": "Números de canal",
  "Show a number before each channel in the guide.":
      "Mostrar un número delante de cada canal en la guía.",
  "Long channel names on two lines": "Nombres de canal largos en dos líneas",
  "Channel names that don't fit go on a second line in the guide.":
      "Los nombres de canal que no caben pasan a una segunda línea en la guía.",
  "Programme details in the guide": "Detalles del programa en la guía",
  "Stay on a programme for 1 second to see its description under it.":
      "Quédate 1 segundo en un programa para ver su descripción debajo.",
  "The live channel fills the screen behind a see-through guide":
      "El canal en directo ocupa toda la pantalla detrás de una guía semitransparente",
  "Source: {source}": "Fuente: {source}",
  "File size: {size}": "Tamaño del archivo: {size}",
  "File size unavailable": "Tamaño del archivo no disponible",

  // Automatic detail trailers.
  "Automatic trailers": "Tráilers automáticos",
  "Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.":
      "Reproducir automáticamente con sonido los tráilers disponibles en las páginas de películas y series de IPTV y Media Hub.",
  "Trailers": "Tráilers",
  "Play trailers automatically on movie and show pages":
      "Reproducción automática de tráilers en las páginas de películas y series",
  "Trailers on Media Hub cards": "Tráileres en las tarjetas del Media Hub",
  "Resting on a title in Media Hub's rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide).":
      "Al quedarte en un título de las filas y colecciones del Media Hub, su tarjeta se ensancha y reproduce el tráiler, con sonido (Colección completa: con Pósteres en Anchos).",
  "Remove \"{title}\" from history?": "¿Quitar «{title}» del historial?",
  "Import from storage": "Importar desde almacenamiento",
  "Add M3U playlists and Media Hub sources from USB or external storage":
      "Añadir listas M3U y fuentes de Media Hub desde USB o almacenamiento externo",
  "Choose a folder": "Elegir una carpeta",
  // Add Playlist > File (2026-12-05).
  "This file is empty.": "Este archivo está vacío.",
  "This file is too big (over {mb} MB).":
      "Este archivo es demasiado grande (más de {mb} MB).",
  "This file is one stream (HLS), not a list of channels.":
      "Este archivo es una sola emisión (HLS), no una lista de canales.",
  "This is not a channel playlist. Choose an M3U file.":
      "Esto no es una lista de canales. Elige un archivo M3U.",
  "All files": "Todos los archivos",
  "Send it from your phone": "Envíalo desde tu teléfono",
  "Scan this code with your phone on the same Wi-Fi as this TV and pick the playlist file there (Downloads, Google Drive, iCloud…). It comes straight to this TV, not through the internet.":
      "Escanea este código con tu teléfono en el mismo Wi-Fi que esta tele y elige allí el archivo de la lista (Descargas, Google Drive, iCloud…). Llega directo a esta tele, sin pasar por internet.",
  "No network address found. Connect this TV to your Wi-Fi or network, then try again.":
      "No se encontró ninguna dirección de red. Conecta esta tele a tu Wi-Fi o a tu red e inténtalo de nuevo.",
  "Pick the playlist file and tap Send to TV.":
      "Elige el archivo de la lista y toca «Send to TV».",
  "Check the name here, then press Add Playlist.":
      "Revisa el nombre aquí y pulsa Añadir lista.",
  "Receiving… {size}": "Recibiendo… {size}",
  "Received {name}. Send another file to replace it.":
      "Se recibió {name}. Envía otro archivo para reemplazarlo.",
  "This device has no file picker. Send the file from your phone instead.":
      "Este dispositivo no tiene selector de archivos. Envía el archivo desde tu teléfono.",
  "Could not read this file.": "No se pudo leer este archivo.",
  "Received {name} from your phone. Check the name, then press Add Playlist.":
      "Se recibió {name} desde tu teléfono. Revisa el nombre y pulsa Añadir lista.",
  "Playlist file": "Archivo de la lista",
  "Copying the file…": "Copiando el archivo…",
  "Current file: {name}": "Archivo actual: {name}",
  "No file chosen yet.": "Aún no hay ningún archivo elegido.",
  "Choose a file": "Elegir un archivo",
  "Choose another file": "Elegir otro archivo",
  "The playlist stays on this device: Sync leaves it out, Transfer and backups take it along. Update Content reads this copy again; for a newer file, choose it again.":
      "La lista se queda en este dispositivo: la sincronización la deja fuera, la transferencia y las copias de seguridad se la llevan. Act. contenido vuelve a leer esta copia; para un archivo más nuevo, elígelo otra vez.",
  "Choose a playlist file first.": "Elige primero un archivo de lista.",
  "The file is gone. Choose it again.":
      "El archivo ya no está. Elígelo otra vez.",
  "File": "Archivo",
  "On this device only: Sync leaves it out. Update Content reads this copy again; for a newer file, choose it again.":
      "Solo en este dispositivo: la sincronización la deja fuera. Act. contenido vuelve a leer esta copia; para un archivo más nuevo, elígelo otra vez.",
  "Choose the file again": "Elegir el archivo otra vez",
  "The playlist file is no longer on this device. Choose it again in Playlist Manager.":
      "El archivo de la lista ya no está en este dispositivo. Elígelo otra vez en Gestor de listas.",
  "Page does not open on the phone? A VPN on this TV can block it: turn the VPN off while you send the file.":
      "¿La página no se abre en el teléfono? Una VPN en este televisor puede bloquearla: desactiva la VPN mientras envías el archivo.",
  "Import from storage?": "¿Importar desde almacenamiento?",
  "Import": "Importar",
  "Import \"{name}\"? M3U playlists and included Media Hub sources are added without replacing your current setup.":
      "¿Importar «{name}»? Las listas M3U y las fuentes de Media Hub incluidas se añaden sin reemplazar tu configuración actual.",
  "Import M3U playlists and Media Hub source links from USB, SD card or external storage. Choose M3U/M3U8 playlists or TXT/JSON source files.":
      "Importa listas M3U y enlaces de fuentes de Media Hub desde USB, tarjeta SD o almacenamiento externo. Elige listas M3U/M3U8 o archivos de fuentes TXT/JSON.",
  "Could not read this storage location. Use Choose a folder to grant access.":
      "No se pudo leer esta ubicación. Usa Elegir una carpeta para conceder acceso.",
  "No folder picker on this device. Browse the storage devices below instead.":
      "Este dispositivo no tiene selector de carpetas. Explora los dispositivos de almacenamiento de abajo.",
  "No playlists or source files in this folder.":
      "No hay listas ni archivos de fuentes en esta carpeta.",
  "Imported {items} playlist items and {sources} Media Hub sources. {existing} sources already existed; {failed} could not be reached.":
      "Se importaron {items} elementos de listas y {sources} fuentes de Media Hub. {existing} fuentes ya existían; no se pudo contactar con {failed}.",
  "Could not import this file. Choose an M3U channel playlist or a TXT/JSON file containing Media Hub manifest links.":
      "No se pudo importar este archivo. Elige una lista de canales M3U o un archivo TXT/JSON con enlaces de manifiestos de Media Hub.",
  "Hide profiles": "Ocultar perfiles",
  "Hides the profiles row on Home.": "Oculta la fila de perfiles en Inicio.",
  "Mini player on Home": "Minirreproductor en Inicio",
  "OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.":
      "OK en una tarjeta en directo la reproduce arriba a la derecha de Inicio, OK otra vez la abre a pantalla completa (con Vista previa al resaltar activada, la tarjeta en la que te detienes se reproduce sola). Reproducir/Pausa o mantener OK la detiene.",
  "Stop mini player": "Detener el minirreproductor",
  "Turn off the mini player": "Desactivar el minirreproductor",
  "Turn on the mini player": "Activar el minirreproductor",
  "Preferred audio language": "Idioma de audio preferido",
  "Preferred subtitle language": "Idioma de subtítulos preferido",
  "Source default": "Predeterminado de la fuente",
  "Movies and episodes use these languages when available. Your manual track choices take priority when resuming.":
      "Las películas y los episodios usan estos idiomas cuando están disponibles. Tus selecciones manuales de pistas tienen prioridad al reanudar.",
  "Playback": "Reproducción",
  "Frame rate & resolution": "Frecuencia de imagen y resolución",
  "Video, audio, subtitles, trailers and player behaviour.":
      "Vídeo, audio, subtítulos, tráileres y comportamiento del reproductor.",
  "Theme, tabs, favourites and how the app looks.":
      "Tema, pestañas, favoritos y apariencia de la aplicación.",
  "Audio languages, subtitles and surround sound":
      "Idiomas de audio, subtítulos y sonido envolvente",
  "Media Hub playback": "Reproducción de Media Hub",
  "Default stream selection for movies and episodes":
      "Selección de transmisión predeterminada para películas y episodios",
  "Boxing": "Boxeo",
  "Stream sources": "Fuentes de reproducción",
  "Up/Down: browse · OK: switch · Back: close":
      "Arriba/Abajo: explorar · OK: cambiar · Atrás: cerrar",
  "Could not load stream sources.":
      "No se pudieron cargar las fuentes de reproducción.",
  "Could not switch stream. Try another source.":
      "No se pudo cambiar de fuente. Prueba otra.",
  "Current stream": "Fuente actual",
  "Size unknown": "Tamaño desconocido",
  "View source URL": "Ver URL de la fuente",
  "Source URL": "URL de la fuente",
  "Copy URL": "Copiar URL",
  "URL copied": "URL copiada",
  "Goals alert": "Alerta de goles",
  "Score alerts for My Teams on any screen":
      "Alertas de marcador de Mis equipos en cualquier pantalla",
  "Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.":
      "Muestra un aviso arriba a la izquierda cuando marca un equipo de Mis equipos. Las alertas siguen las actualizaciones del marcador y se pausan si los marcadores están ocultos.",
  "{team} scored!": "¡{team} ha marcado!",
  "{first} {firstScore} – {secondScore} {second}":
      "{first} {firstScore} – {secondScore} {second}",
  'Catch-up is not available for this channel.':
      'La reproducción en diferido no está disponible para este canal.',
  'This programme is not available in catch-up.':
      'Este programa no está disponible en diferido.',
  "Hide Catch-up group": "Ocultar el grupo Diferido",
  "Removes the TV tab's Catch-up row (every channel you can replay).":
      "Quita la fila Diferido de la pestaña TV (todos los canales que se pueden volver a ver).",
  "No channels with catch-up.": "Ningún canal con diferido.",
  "Catch-up playlists": "Listas con diferido",
  "Hidden here · {n} channels": "Oculta aquí · {n} canales",
  'Catch-up': 'Diferido',
  'Previous programme': 'Programa anterior',
  'Next programme': 'Programa siguiente',
  'Watch from the start': 'Ver desde el principio',
  '{time} behind live': '{time} por detrás del directo',
  'Back to live': 'Volver al directo',
  'Catch-up {time}': 'Diferido {time}',
  'Now': 'Ahora',
  "Refined finish": "Acabado refinado",
  "Glossy surfaces, reflections and blur. Uses more graphics resources.":
      "Superficies brillantes, reflejos y desenfoque. Usa más recursos gráficos.",
  "Video HDR": "HDR del vídeo",
  "Decoder HDR": "HDR decodificado",
  "Unknown / not reported": "Desconocido / no indicado",
  "{format} (stream)": "{format} (flujo)",
  "{format} (decoder)": "{format} (decodificador)",
  "File size": "Tamaño del archivo",

  // Match-specific score alerts.
  "Remove goals alert for {league}": "Quitar alertas de goles de {league}",
  "Goals alert for all of {league}": "Alertas de goles de toda la {league}",
  "Notify me of every goal in this league (while VesperTV is open). Hide scores pauses alerts.":
      "Avisarme de cada gol de esta liga (con VesperTV abierto). Ocultar marcadores pausa las alertas.",
  "Watch game button": "Botón Ver partido",
  "A reminded game offers Watch game in the player at kickoff":
      "Un partido con recordatorio ofrece Ver partido en el reproductor al inicio",
  "When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.":
      "Cuando un partido con recordatorio está por empezar, un botón Ver partido aparece en el reproductor durante 10 minutos. Pulsa Arriba desde la barra del reproductor para llegar a él y OK para cambiar al partido en su mejor canal. Crea un recordatorio manteniendo OK en el partido. {app} debe estar abierto. Guardado para este perfil.",
  "Watch game": "Ver partido",
  // The player's Game stats option and Sports Trak's game menu (2026-12-05).
  "Game stats": "Estadísticas del partido",
  "When the next episode starts by itself":
      "Cuándo empieza solo el siguiente episodio",
  "Play the next episode": "Reproducir el siguiente episodio",
  "30 seconds before the end": "30 segundos antes del final",
  "When the episode ends": "Al terminar el episodio",
  "Never": "Nunca",
  "{when}. On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "{when}. En episodios de series, la tarjeta A continuación cuenta hacia atrás y el siguiente episodio empieza solo. Nunca: sin cuenta atrás, el episodio se reproduce hasta el final.",
  "Set goals alert for this match":
      "Activar alertas de goles para este partido",
  "Remove goals alert for this match":
      "Quitar alertas de goles para este partido",
  "Notify me when either team scores (while VesperTV is open). Hide scores pauses alerts.":
      "Avisarme cuando marque cualquiera de los equipos (mientras VesperTV esté abierto). Ocultar los resultados pausa las alertas.",
  "Could not save score alert.": "No se pudo guardar la alerta de marcador.",
  // Game reminder timing.
  "1 hour before": "1 hora antes",
  "1 day before": "1 día antes",
  "1 week before": "1 semana antes",
  "At game time only": "Solo al comenzar el partido",
  "15 minutes before": "15 minutos antes",
  "Reminder timing": "Horario del recordatorio",
  "Advance reminders also notify at game time. VesperTV must be open.":
      "Los recordatorios anticipados también avisan al comenzar el partido. VesperTV debe estar abierto.",
  "This reminder time has passed": "La hora de este recordatorio ya pasó",
  "Choose when to be reminded (while VesperTV is open)":
      "Elige cuándo recibir el aviso (mientras VesperTV esté abierto)",
  "Starts in 1 hour": "Comienza en 1 hora",
  "Starts in 1 day": "Comienza en 1 día",
  "Starts in 1 week": "Comienza en 1 semana",
  "Schedule": "Calendario",
  "Every game of the season, cups included":
      "Todos los partidos de la temporada, copas incluidas",
  "Could not load the schedule.": "No se pudo cargar el calendario.",
  "OK: stats, watch or game menu · Hold OK: game menu · CH+/CH-: month":
      "OK: estadísticas, ver o menú del partido · Mantén OK: menú del partido · CH+/CH-: mes",
  "No game this day.": "No hay partido este día.",
  "Next game": "Próximo partido",
  "Newest": "Novedades",
  'What happens when a catch-up programme ends':
      "Qué pasa cuando termina un programa en diferido",
  'Keep playing after the programme': "Seguir reproduciendo tras el programa",
  "Off: catch-up pauses when the programme you picked ends, so the next one doesn't start on its own; press Play to carry on. On: it keeps going like the channel did.":
      "Desactivado: el diferido se pausa al terminar el programa elegido, así el siguiente no empieza solo; pulsa Reproducir para continuar. Activado: sigue como lo hizo el canal.",
  "Channel schedule": "Programación del canal",
  "▲ ▼ programmes  ·  OK to watch  ·  Back to close":
      "▲ ▼ programas  ·  OK para ver  ·  Atrás para cerrar",
  "On now  ·  OK to watch live": "En emisión  ·  OK para ver en directo",
  "Catch-up  ·  OK to watch from the start":
      "Catch-up  ·  OK para verlo desde el principio",
  "Upcoming": "Próximamente",
  "Show group counts": "Mostrar el número por grupo",
  "How many channels, movies or shows each group holds, beside its name.":
      "Cuántos canales, películas o series tiene cada grupo, junto a su nombre.",
  "{m} min back": "{m} min atrás",

  // Upcoming TV programmes
  "Starts in 5 minutes": "Empieza en 5 minutos",
  "5 minutes before and at programme time (while VesperTV is open)":
      "5 minutos antes y al comenzar el programa (con VesperTV abierto)",
  "Overlaps {title}. Your playlist has no free recording connection.":
      "Se solapa con {title}. Tu lista no tiene conexiones libres para grabar.",
  "Records the programme start to end. Manage it in Recordings.":
      "Graba el programa de principio a fin. Gestiona la grabación en Grabaciones.",
  "Could not schedule recording. Check recording storage and try again.":
      "No se pudo programar la grabación. Comprueba el almacenamiento e inténtalo de nuevo.",
  "▲ ▼ programmes  ·  OK for options  ·  Back to close":
      "▲ ▼ programas  ·  OK para opciones  ·  Atrás para cerrar",
  "Upcoming  ·  OK to remind or record":
      "Próximamente  ·  OK para recordar o grabar",
  "Recording scheduled. Android may delay the start without exact alarm access.":
      "Grabación programada. Android puede retrasar el inicio sin permiso para alarmas exactas.",

  // Plex media-server connector.
  "Connect Jellyfin / Emby / Plex": "Conectar Jellyfin / Emby / Plex",
  "Connect Plex": "Conectar Plex",
  "Sign in on your phone and choose a Plex server":
      "Inicia sesión en tu teléfono y elige un servidor Plex",
  "Sign in with Plex on your phone, then choose a server. Your movie and TV libraries appear in the Media Hub. Files play directly, without transcoding.":
      "Inicia sesión en Plex desde tu teléfono y elige un servidor. Tus bibliotecas de películas y series aparecen en el Media Hub. Los archivos se reproducen directamente, sin transcodificación.",
  "Could not connect to Plex. Try again.":
      "No se pudo conectar con Plex. Inténtalo de nuevo.",
  "Plex sign-in expired. Try again.":
      "El inicio de sesión de Plex ha caducado. Inténtalo de nuevo.",
  "Plex access was denied. Sign in again.":
      "Se denegó el acceso a Plex. Vuelve a iniciar sesión.",
  "Could not reach this Plex server. Check that it is online and accessible from this device.":
      "No se pudo acceder a este servidor Plex. Comprueba que esté conectado y sea accesible desde este dispositivo.",
  "Choose a Plex server": "Elige un servidor Plex",
  "No Plex servers are available on this account.":
      "No hay servidores Plex disponibles en esta cuenta.",
  "Sign in again": "Volver a iniciar sesión",
  "Scan the QR code or visit {url} and enter this code:":
      "Escanea el código QR o visita {url} e introduce este código:",

  // Title page row order.
  "Customize title page": "Personalizar la página del título",
  "Choose the order of rows below title details. Saved for this viewer.":
      "Elige el orden de las filas bajo los detalles del título. Se guarda para este perfil.",

  // My Teams preferred channel.
  "Set preferred channel": "Elegir canal preferido",
  "Automatic channel": "Canal automático",
  "Preferred channel for {team}": "Canal preferido para {team}",
  "Saved channel is unavailable": "El canal guardado no está disponible",
  "Hold OK on a team for schedule, preferred channel or unfollow · on a game to pick the channel":
      "Mantén OK en un equipo: calendario, canal preferido o dejar de seguir · en un partido: elegir canal",

  // Sports channel country preferences.
  "Channel preferences and settings for {tab}.":
      "Preferencias de canales y ajustes de {tab}.",
  "Preferred channel countries": "Países preferidos para los canales",
  "Prefer local channels while keeping other matches available":
      "Prioriza los canales locales manteniendo disponibles las demás coincidencias",
  "Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.":
      "Prioriza estos países entre los canales que coinciden con el partido. Los demás países siguen disponibles. Tus canales elegidos para partidos y equipos siguen teniendo prioridad.",
  "Selected countries have equal priority. Match evidence comes before country, then video quality within each group. Saved for this viewer.":
      "Los países seleccionados tienen la misma prioridad. La evidencia del partido va antes del país y después se considera la calidad dentro de cada grupo. Se guarda para este perfil.",
  "No country preference": "Sin preferencia de país",
  "Keep the current automatic ranking": "Mantener el orden automático actual",
  "Canada": "Canadá",
  "United States": "Estados Unidos",
  "United Kingdom": "Reino Unido",
  "Portugal": "Portugal",
  "Greece": "Grecia",
  "Ireland": "Irlanda",
  "Netherlands": "Países Bajos",
  "Belgium": "Bélgica",
  "Switzerland": "Suiza",
  "Austria": "Austria",
  "Denmark": "Dinamarca",
  "Sweden": "Suecia",
  "Norway": "Noruega",
  "Finland": "Finlandia",
  "Poland": "Polonia",
  "Czechia": "Chequia",
  "Slovakia": "Eslovaquia",
  "Hungary": "Hungría",
  "Romania": "Rumanía",
  "Bulgaria": "Bulgaria",
  "Croatia": "Croacia",
  "Serbia": "Serbia",
  "Slovenia": "Eslovenia",
  "Bosnia and Herzegovina": "Bosnia y Herzegovina",
  "Albania": "Albania",
  "Türkiye": "Turquía",
  "Ukraine": "Ucrania",
  "Australia": "Australia",
  "New Zealand": "Nueva Zelanda",
  "Brazil": "Brasil",
  "Mexico": "México",
  "Argentina": "Argentina",
  "Cyprus": "Chipre",
  "Estonia": "Estonia",
  "Latvia": "Letonia",
  "Lithuania": "Lituania",
  "Luxembourg": "Luxemburgo",
  "Malta": "Malta",
  "Iceland": "Islandia",
  // Sports preferred playlist.
  "Preferred playlist": "Lista preferida",
  "Try matching channels from this playlist first":
      "Buscar primero canales coincidentes en esta lista",
  "Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.":
      "Entre coincidencias comparables, prioriza esta lista, después tus países preferidos y luego la calidad del vídeo. Tus elecciones de canal para partidos y equipos siguen teniendo prioridad. Las demás listas siguen disponibles.",
  "Your preferred playlist is unavailable or disabled. Other matching playlists will be used.":
      "Tu lista preferida no está disponible o está desactivada. Se usarán otras listas con coincidencias.",
  "No playlist preference": "Sin preferencia de lista",
  "Disabled": "Desactivada",
  "No playlists yet": "Aún no hay listas",
  "Selected countries have equal priority. Match evidence comes first, then preferred playlist, country and video quality. Saved for this viewer.":
      "Los países seleccionados tienen la misma prioridad. Primero se valora la coincidencia del partido, después la lista preferida, el país y la calidad del vídeo. Se guarda para este perfil.",
  "Rank countries equally": "Dar la misma prioridad a todos los países",
  // Hide empty sports leagues.
  "Hide leagues with no games": "Ocultar ligas sin partidos",
  "Show only leagues with games on the selected day":
      "Mostrar solo las ligas con partidos el día seleccionado",
  "Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.":
      "Sigue el día seleccionado en Sports Trak. Las ligas permanecen visibles mientras se cargan los calendarios o si no están disponibles. Tus ligas y su orden se conservan en Editar ligas. Se guarda para este perfil.",
  // Updater storage and download checks.
  "Free about {mb} MB and try again.":
      "Libera unos {mb} MB y vuelve a intentarlo.",
  "Could not check free storage. Restart VesperTV and try again.":
      "No se pudo comprobar el espacio libre. Reinicia VesperTV y vuelve a intentarlo.",
  "Could not check the update size. Check for updates and try again.":
      "No se pudo comprobar el tamaño de la actualización. Busca actualizaciones y vuelve a intentarlo.",
  "Download failed. Please try again.":
      "La descarga ha fallado. Vuelve a intentarlo.",
  // IPTV cast portraits.
  "Metadata provided by TMDB.": "Metadatos proporcionados por TMDB.",
  "No matching title found in your playlists.":
      "No se ha encontrado un título coincidente en tus listas.",
  "Skip intro": "Saltar intro",
  "Skip recap": "Saltar resumen",
  "Skip credits": "Saltar créditos",
  "Skip intro and credits button": "Botón para saltar la intro y los créditos",
  "Skip intros and credits on TV show episodes":
      "Saltar la intro y los créditos en los episodios",
  "On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show's IMDb id, season and episode number, nothing else.":
      "En los episodios de series, un botón salta la intro, el resumen y los créditos (o reproduce el siguiente episodio). Pulsa OK mientras aparece. Los tiempos vienen de IntroDB (introdb.app), una base comunitaria gratuita: solo se le envía el id de IMDb de la serie, la temporada y el número de episodio.",
  "Betting odds": "Cuotas de apuestas",
  "Show betting odds": "Mostrar las cuotas",
  "The line and over/under on game cards, more in the game stats":
      "La línea y el total (over/under) en las tarjetas de partido, más en las estadísticas",
  "Show the line and over/under on games":
      "Mostrar la línea y el total de los partidos",
  "Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.":
      "Las cuotas llegan con los marcadores (una sola casa de apuestas, sobre todo ligas norteamericanas) y se muestran antes y durante un partido. Solo se muestran: {app} nunca acepta apuestas ni enlaza a una casa de apuestas. Guardado para este perfil.",
  "Moneyline": "Ganador",
  "Spread": "Hándicap",
  "Over": "Más",
  "Under": "Menos",
  "Draw": "Empate",
  "Favourite": "Favorito",
  "Total": "Total",
  "Betting odds · {book}": "Cuotas · {book}",
  "Playlist editor": "Editor de listas",
  "Rename, hide copies, fallbacks and stream test, from your phone or PC":
      "Renombrar, ocultar copias, canales de respaldo y prueba de streams, desde tu móvil o PC",
  "Rename, change logos, hide copies and dead streams, set fallback channels and clean up the guide, from your phone or PC. Your provider's playlist is never changed: edits are kept on this device and run again on every content update.":
      "Renombra canales, cambia logos, oculta copias y streams caídos, elige canales de respaldo y limpia la guía, desde tu móvil o PC. La lista de tu proveedor nunca se modifica: los cambios se guardan en este dispositivo y se aplican de nuevo en cada actualización.",
  "Could not open the editor: {e}": "No se pudo abrir el editor: {e}",
  "Phone: scan the code.": "Móvil: escanea el código.",
  "PC: open this address in a browser":
      "PC: abre esta dirección en un navegador",
  "and enter the code": "e introduce el código",
  "Same Wi-Fi or network as this device. The editor closes when you leave this screen.":
      "Misma Wi-Fi o red que este dispositivo. El editor se cierra al salir de esta pantalla.",
  "Open in browser": "Abrir en el navegador",
  "Saved from your phone or PC: {name}": "Guardado desde tu móvil o PC: {name}",
  "Stream test {done}/{total}: {name}":
      "Prueba de streams {done}/{total}: {name}",
  "Stream test: {done}/{total} tested.":
      "Prueba de streams: {done}/{total} probados.",
  "Switch to another copy when a channel fails":
      "Cambiar a otra copia cuando un canal falla",
  "If a channel doesn't start or keeps dropping, play its next copy (FHD, then HD…) or your fallback channels, without an error screen.":
      "Si un canal no arranca o se corta, se reproduce su siguiente copia (FHD, luego HD…) o tus canales de respaldo, sin pantalla de error.",
  "Hide lower-quality copies": "Ocultar copias de menor calidad",
  "Only the best copy of each channel is listed; the others stay as automatic fallbacks.":
      "Solo se muestra la mejor copia de cada canal; las demás quedan como respaldo automático.",
  "Hide separator rows": "Ocultar filas separadoras",
  "Rows like ##### SPORTS #####": "Filas como ##### SPORTS #####",
  "{n} channels hidden by the editor": "{n} canales ocultos por el editor",
  "Rename channel": "Renombrar canal",
  "Channel name": "Nombre del canal",
  "Rename…": "Renombrar…",
  "Use the provider's name": "Usar el nombre del proveedor",
  "Trying another copy: {name}": "Probando otra copia: {name}",
  "Previous month": "Mes anterior",
  "Next month": "Mes siguiente",
  "Pause": "Pausa",
  "No guide information": "Sin información de guía",
  "Playing {name}": "Reproduciendo {name}",
  "Up": "Arriba",
  "Down": "Abajo",
  "Recently added": "Añadidos recientemente",
  "Recently added channels": "Canales añadidos recientemente",
  "Adds a TV tab group with the channels your playlists added in the last 14 days.":
      "Añade un grupo en la pestaña TV con los canales que tus listas añadieron en los últimos 14 días.",
  "No channels added in the last 14 days.":
      "Ningún canal añadido en los últimos 14 días.",
  "Live buffer": "Búfer en directo",
  "Buffer": "Búfer",
  "Gradual": "Progresivo",
  "Hide short dropouts on live channels":
      "Oculta los cortes breves en los canales en directo",
  "Small (1.5 seconds)": "Pequeño (1,5 segundos)",
  "Gradual (starts fast, builds up)": "Gradual (empieza rápido, se acumula)",
  "building at 96 % speed": "acumulando al 96 % de velocidad",
  "4 seconds": "4 segundos",
  "8 seconds": "8 segundos",
  "12 seconds": "12 segundos",
  "{size}. Live channels store this much before playing, so short dropouts from the server don't show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.":
      "{size}. Los canales en directo guardan esta reserva antes de reproducir, para que los cortes breves del servidor no se vean. Más grande oculta cortes más largos, pero los canales tardan más en empezar y van ese tiempo por detrás del directo. Se aplica desde el siguiente canal.",
  "Seasons": "Temporadas",
  "Playlist editor (Test flight)": "Editor de listas (Test flight)",
  "Add screen": "Añadir pantalla",
  "Enlarge screen": "Ampliar pantalla",
  "Equal screens": "Pantallas iguales",
  "Exit full screen": "Salir de pantalla completa",
  "Remove screen": "Quitar pantalla",
  "= audio follows the selected screen · OK for options · hold OK to enlarge":
      "= el sonido sigue a la pantalla elegida · OK para opciones · mantén OK para ampliar",
  "Search and add": "Buscar y añadir",
  "Hide league names": "Ocultar nombres de las ligas",
  "Show league names": "Mostrar nombres de las ligas",
  "Check up to 4 live games, then choose Open Multiview":
      "Marca hasta 4 partidos en directo y elige Abrir Multiview",
  "Only live games can be added": "Solo se pueden añadir partidos en directo",
  "Multiview shows up to 4 screens": "Multiview muestra hasta 4 pantallas",
  "Check at least one live game": "Marca al menos un partido en directo",
  "Open Multiview ({n})": "Abrir Multiview ({n})",
  "Play in Multiview": "Ver en Multiview",
  "Check other live games to watch together":
      "Marca otros partidos en directo para verlos juntos",
  "{n} sources": "{n} fuentes",
  "Not listed yet": "Aún no listado",
  "The newest episode may not be in the catalog yet. Press Play to ask your sources.":
      "Puede que el episodio más reciente aún no esté en el catálogo. Pulsa Reproducir para consultar tus fuentes.",
  "The channel stopped. Still trying to reconnect...":
      "El canal se detuvo. Seguimos intentando reconectar…",
  "Software video": "Vídeo por software",
  "Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.":
      "Actívalo si los canales o las películas se quedan en negro mientras suena el audio o se reproduce la emisión. Muestra el vídeo sin la tarjeta gráfica. Usa más CPU en 4K. Se aplica desde el siguiente vídeo.",
  "For PCs where video stays black":
      "Para PC en los que el vídeo se queda en negro",

  // Cloud sync settings.
  "Sync": "Sincronización",
  "Keep your setup and watch progress together across devices":
      "Mantén tu configuración y progreso entre dispositivos",
  "Keep your setup and watch progress together across devices. No account needed.":
      "Mantén tu configuración y progreso entre dispositivos. No necesitas una cuenta.",
  "Restart now": "Reiniciar ahora",
  "Your playlists and sources from your other devices are ready. Restart VesperTV to load them.":
      "Tus listas y fuentes de tus otros dispositivos están listas. Reinicia VesperTV para cargarlas.",
  "Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.":
      "Algunos cambios aparecen al reiniciar VesperTV. Las fotos de perfil se quedan en cada dispositivo. Las listas importadas desde un archivo (memoria USB, tarjeta SD o carpeta) no se sincronizan: importa el archivo en cada dispositivo. Las listas añadidas con un enlace o una cuenta Xtream se sincronizan normalmente.",
  "The sync code was reset on another device. Link this device again.":
      "El código de sincronización se restableció en otro dispositivo. Vuelve a vincular este dispositivo.",
  "Not synced yet": "Aún sin sincronizar",
  "Last sync: {time}": "Última sincronización: {time}",
  "Sync now": "Sincronizar ahora",
  "Link a device": "Vincular un dispositivo",
  "Show recovery code": "Mostrar código de recuperación",
  "Reset sync code": "Restablecer código de sincronización",

  "Stop syncing on this device": "Dejar de sincronizar este dispositivo",
  "Your data stays on this device. Other devices keep syncing.":
      "Tus datos permanecen en este dispositivo. Los otros dispositivos siguen sincronizándose.",
  "Set up sync": "Configurar sincronización",
  "I have a code": "Tengo un código",
  "Recovery code": "Código de recuperación",
  "Save this code. It's the only way back in if you lose all your devices. We can't recover it.":
      "Guarda este código. Es la única forma de recuperar el acceso si pierdes todos tus dispositivos. No podemos recuperarlo.",
  "On the other device, open Settings > Backup & devices > Sync > I have a code.":
      "En el otro dispositivo, abre Ajustes > Copia y dispositivos > Sincronización > Tengo un código.",
  "Expires in {time}": "Caduca en {time}",
  "I saved my recovery code": "He guardado mi código de recuperación",
  "Enter your 26-character recovery code":
      "Introduce tu código de recuperación de 26 caracteres",
  "Enter the 16-digit link code shown on the other device":
      "Introduce el código de vinculación de 16 dígitos del otro dispositivo",
  "Use a link code": "Usar un código de vinculación",
  "Use a recovery code": "Usar un código de recuperación",
  "Link code": "Código de vinculación",
  "Join sync": "Unirse a la sincronización",

  // Sync device limit and reset.
  "This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.":
      "Esta sincronización ya tiene {max} dispositivos. Deja de sincronizar uno de ellos y vuelve a intentarlo. Un dispositivo sin usar durante 30 días libera su plaza automáticamente.",
  "Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.":
      "Al restablecer el código de sincronización se eliminan todos tus datos cifrados del servidor. Los demás dispositivos dejan de sincronizarse y deben vincularse de nuevo con un código nuevo. Guarda el nuevo código de recuperación.",
  "This code works for one device, once. Create a new code to link another device.":
      "Este código sirve una sola vez para un dispositivo. Crea un código nuevo para vincular otro dispositivo.",
  "Sync a phone? Scan the QR code":
      "¿Sincronizar un teléfono? Escanea el código QR",
  "This device already syncs. To link it with the scanned code, stop syncing here first.":
      "Este dispositivo ya se sincroniza. Para vincularlo con el código escaneado, primero deja de sincronizar aquí.",
  "Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.":
      "¿Unirse a la sincronización del dispositivo que mostró este código? A partir de entonces, ambos tendrán las mismas listas, favoritos y ajustes.",
  "Guide transparency": "Transparencia de la guía",
  "{percent}%": "{percent} %",
  "0% is solid; 100% is clear.": "0 % es opaco; 100 % es transparente.",

  // Collapsible league bank sports.
  "Football 🏈": "Fútbol americano 🏈",
  "Football ⚽": "Fútbol ⚽",
  "Hockey 🏒": "Hockey 🏒",
  "Basketball 🏀": "Baloncesto 🏀",
  "Baseball ⚾": "Béisbol ⚾",
  "Golf ⛳": "Golf ⛳",
  "Fighting 🥊": "Combate 🥊",
  "Motorsport 🏎️": "Automovilismo 🏎️",
  "Tennis 🎾": "Tenis 🎾",
  "Rugby 🏉": "Rugby 🏉",
  "Cricket 🏏": "Críquet 🏏",
  "Darts 🎯": "Dardos 🎯",
  "Volleyball 🏐": "Voleibol 🏐",
  "Australian football 🏉": "Fútbol australiano 🏉",
  "Hide Live TV": "Ocultar TV en directo",
  "Removes the Live TV tab.": "Quita la pestaña de TV en directo.",
  "Hide Sports Trak": "Ocultar Sports Trak",
  "Removes Sports Trak from navigation and turns off Sports Mode.":
      "Quita Sports Trak de la navegación y desactiva el modo Deportes.",
  "Choose which tabs to show.": "Elige qué pestañas mostrar.",

  // Native outside-app overlay capability test.
  "Alerts over other apps (beta)": "Alertas sobre otras aplicaciones (beta)",
  "Checking overlay access…": "Comprobando el permiso de superposición…",
  "Overlay access granted": "Superposición permitida",
  "Open settings to allow overlays":
      "Abre los ajustes para permitir superposiciones",
  "Overlay access not available": "Superposición no disponible",
  "Open overlay settings": "Abrir ajustes de superposición",
  "Allow VesperTV to display over other apps, then return here.":
      "Permite que VesperTV se muestre sobre otras aplicaciones y vuelve aquí.",
  "Test popup over other apps": "Probar ventana sobre otras aplicaciones",
  "Overlay test running. Switch to another app.":
      "Prueba en curso. Cambia a otra aplicación.",
  "Waits 10 seconds, shows a test card for 6 seconds, then stops.":
      "Espera 10 segundos, muestra una tarjeta de prueba durante 6 segundos y se detiene.",
  "Test popup in 10 seconds. Switch to another app.":
      "Ventana de prueba en 10 segundos. Cambia a otra aplicación.",
  "The overlay test could not start. Check overlay access and try again.":
      "No se pudo iniciar la prueba. Comprueba el permiso de superposición e inténtalo de nuevo.",
  "Test finished. Check whether the popup appeared in the other app.":
      "Prueba terminada. Comprueba si la ventana apareció en la otra aplicación.",
  "Overlay test cancelled.": "Prueba de superposición cancelada.",
  "The overlay test could not run on this device.":
      "La prueba de superposición no pudo ejecutarse en este dispositivo.",
  "VesperTV overlay test": "Prueba de superposición de VesperTV",
  "This test closes after 6 seconds.":
      "Esta prueba se cierra después de 6 segundos.",
  "Overlay tests": "Pruebas de superposición",
  "No delay": "Sin retraso",
  "{value} · sound later": "{value} · sonido más tarde",
  "{value} · sound earlier": "{value} · sonido antes",
  "Audio sync": "Sincronía de audio",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. OK when it matches.":
      "¿El sonido va por delante de la imagen? Pulsa Derecha. ¿Va retrasado? Pulsa Izquierda. OK cuando coincida.",
  "Reset": "Restablecer",
  "Audio delay": "Retraso de audio",
  "For sound that is ahead of or behind the picture. Also in the player: Audio sync.":
      "Para un sonido adelantado o retrasado respecto a la imagen. También en el reproductor: Sincronía de audio.",

  // Android phone sports notifications.
  "Phone notifications": "Notificaciones del teléfono",
  "Game reminders": "Recordatorios de partidos",
  "Goal alerts": "Alertas de goles",
  "Following games": "Siguiendo partidos",
  "Following goals: {game}": "Siguiendo goles: {game}",
  "Starting now": "Empieza ahora",
  "Stop": "Detener",
  "Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.":
      "Recibe en este teléfono recordatorios de partidos y alertas de goles suscritas, incluso con la aplicación cerrada. Guardado para este perfil.",
  "Game reminders and goal alerts while the app is closed":
      "Recordatorios de partidos y alertas de goles con la aplicación cerrada",
  "{home} vs {away}": "{home} vs {away}",
  "Channels list": "Lista de canales",
  "Stream info": "Info del stream",
  "TV add-on": "Add-on de TV",
  "TV add-on lists a source of live channels under Media Hub > Live TV (on by itself for TV-type add-ons).":
      "Add-on de TV muestra una fuente de canales en directo en Media Hub > TV en directo (activado solo para add-ons de tipo TV).",
  "No live channels. In Media Hub sources, turn on TV add-on for a source of live channels.":
      "No hay canales en directo. En las fuentes de Media Hub, activa Add-on de TV para una fuente de canales en directo.",
  "◀ Catch-up": "◀ Diferido",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. Hold to go faster. OK when it matches.":
      "¿El sonido va por delante de la imagen? Pulsa Derecha. ¿Va retrasado? Pulsa Izquierda. Mantén pulsado para ir más rápido. OK cuando coincida.",
  // Subtitle sync (player, per title).
  "Subtitle sync": "Sincronía de subtítulos",
  "{value} · subtitles later": "{value} · subtítulos más tarde",
  "{value} · subtitles earlier": "{value} · subtítulos antes",
  "Subtitles too early? Press Right. Too late? Press Left. Hold to go faster. OK when they match.":
      "¿Los subtítulos van adelantados? Pulsa Derecha. ¿Van retrasados? Pulsa Izquierda. Mantén pulsado para ir más rápido. OK cuando coincidan.",
  "Saved for this channel.": "Guardado para este canal.",
  "Saved for this title.": "Guardado para este título.",
  "Saved for every episode of this show.":
      "Guardado para todos los episodios de esta serie.",
  "This removes it for every profile on this device. To hide it for this profile only, turn off Enabled instead.":
      "Esto la quita para todos los perfiles de este dispositivo. Para ocultarla solo en este perfil, desactiva Activada.",
  "Enabled and Show under Other are your own for each profile; sources are shared on this device.":
      "Activada y Mostrar en Otros son propios de cada perfil; las fuentes se comparten en este dispositivo.",
  "Downloading playlist... {mb} MB": "Descargando la lista… {mb} MB",
  "The server stopped sending the playlist after {mb} MB. Try again later.":
      "El servidor dejó de enviar la lista tras {mb} MB. Inténtalo más tarde.",
  "The server did not answer within {s} seconds.":
      "El servidor no respondió en {s} segundos.",
  "The server closed the connection without answering.":
      "El servidor cerró la conexión sin responder.",
  "This is a VesperTV backup.": "Es una copia de seguridad de VesperTV.",
  "Only add its Media Hub sources": "Añadir solo sus fuentes de Media Hub",
  "Add M3U playlists, Media Hub sources or a backup from USB or external storage":
      "Añade listas M3U, fuentes de Media Hub o una copia de seguridad desde USB o almacenamiento externo",
  "This device has no file picker. Copy the backup onto a USB drive and open it in Import from storage.":
      "Este dispositivo no tiene selector de archivos. Copia la copia de seguridad en un USB y ábrela en Importar desde almacenamiento.",
  "Preparing {name} for faster starts. This happens once... {p}%":
      "Preparando {name} para arranques más rápidos. Solo esta vez... {p} %",
  "Goal disallowed after review": "Gol anulado tras la revisión",
  "Score overturned after review": "Anotación anulada tras la revisión",
  // Vesper AI
  "I did not hear anything.": "No he oído nada.",
  "Listening stopped because another screen opened. Press Talk to try again, or type instead.":
      "La escucha se detuvo porque se abrió otra pantalla. Pulsa Hablar para intentarlo de nuevo, o escribe.",
  "I did not understand \"{text}\". Try \"play TSN 1\", \"what's on\" or \"open the movies\". Add your own AI in Settings > Vesper AI for anything else.":
      "No he entendido «{text}». Prueba «pon TSN 1», «qué es esto» o «abre las películas». Añade tu propia IA en Ajustes > Vesper AI para todo lo demás.",
  "Opened {title}": "{title} abierto",
  "Playing {title}": "Reproduciendo {title}",
  "Playing {game} on {title}": "{game} en {title}",
  "Playing": "Reproduciendo",
  "Stopped": "Detenido",
  "Nothing is playing.": "No se está reproduciendo nada.",
  "now: {title}": "ahora: {title}",
  "next: {title} at {time}": "después: {title} a las {time}",
  "No guide for {title}.": "No hay guía para {title}.",
  "That is not in the guide.": "No está en la guía.",
  "No favourites yet.": "Aún no hay favoritos.",
  "Added {title} to Favourites": "{title} añadido a favoritos",
  "Removed {title} from Favourites": "{title} quitado de favoritos",
  "Nothing watched yet.": "Aún no has visto nada.",
  "No games today.": "No hay partidos hoy.",
  "today": "hoy",
  "tomorrow": "mañana",
  "yesterday": "ayer",
  "I could not find \"{title}\" in your playlists.":
      "No encontré «{title}» en tus listas.",
  "I could not find \"{title}\" in Media Hub.":
      "No encontré «{title}» en Media Hub.",
  "No channel shows a {title} game today.":
      "Ningún canal emite un partido de {title} hoy.",
  "I could not find the channel \"{title}\".":
      "No encontré el canal «{title}».",
  "That section is hidden.": "Esa sección está oculta.",
  "This channel cannot be rewound.": "Este canal no se puede retroceder.",
  "Not available on Windows yet.": "Aún no disponible en Windows.",
  "No next episode.": "No hay episodio siguiente.",
  "No previous episode.": "No hay episodio anterior.",
  "No subtitles in this file.": "No hay subtítulos en este archivo.",
  "This stream has no audio tracks to choose from.":
      "Esta transmisión no tiene pistas de audio para elegir.",
  "That language is not in this stream.":
      "Ese idioma no está en esta transmisión.",
  "This channel has no closed captions.":
      "Este canal no tiene subtítulos ocultos.",
  "No subtitles in that language.": "No hay subtítulos en ese idioma.",
  "That did not work.": "No ha funcionado.",
  "Talk from my phone": "Hablar desde mi teléfono",
  "Scan with your phone. Works on any network, and the page has its own microphone button.":
      "Escanéalo con tu teléfono. Funciona en cualquier red y la página tiene su propio botón de micrófono.",
  "Scan with your phone on the same Wi-Fi as this TV, then type or tap the microphone on your phone's keyboard.":
      "Escanéalo con tu teléfono en la misma Wi-Fi que esta tele y luego escribe o toca el micrófono del teclado.",
  "This TV is not on a Wi-Fi or wired network.":
      "Esta tele no está en una red Wi-Fi o por cable.",
  "Same Wi-Fi instead": "Mejor la misma Wi-Fi",
  "Phone not on this Wi-Fi?": "¿El teléfono no está en esta Wi-Fi?",
  "AI app": "App de IA",
  "VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.":
      "VesperTV no puede usar el micrófono. Permítelo en Ajustes de Android > Aplicaciones > VesperTV, o escribe.",
  "Voice needs the internet.": "La voz necesita Internet.",
  "The microphone is busy. Try again.":
      "El micrófono está ocupado. Inténtalo de nuevo.",
  "Voice is not available on this device. Type, or talk from your phone.":
      "La voz no está disponible en este dispositivo. Escribe o habla desde tu teléfono.",
  "Press Talk and say what you want to watch.":
      "Pulsa Hablar y di lo que quieres ver.",
  "Type what you want, or talk from your phone.":
      "Escribe lo que quieres o habla desde tu teléfono.",
  "Listening...": "Escuchando...",
  "Thinking...": "Pensando...",
  "Built-in commands": "Comandos integrados",
  "Or type here": "O escribe aquí",
  "Talk": "Hablar",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\".":
      "Prueba: «pon TSN 1», «qué es esto», «pausa», «retrocede 30 segundos», «abre las películas», «pon el partido del Madrid».",
  "Learned: {key}": "Aprendido: {key}",
  "Vesper uses its built-in commands only.":
      "Vesper solo usa sus comandos integrados.",
  "Saved. Add the model name (and the key for OpenAI).":
      "Guardado. Añade el nombre del modelo (y la clave para OpenAI).",
  "Saved. Add your key to use it.": "Guardado. Añade tu clave para usarlo.",
  "Saved — it answered: {text}": "Guardado — respondió: {text}",
  "Your AI key": "Tu clave de IA",
  "Tell VesperTV what you want: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"put on the Habs game\". Everyday commands work without any AI. Add your own AI below for anything else (\"make me a movie night list\", \"hide every Turkish group\"), or link the AI app you already use.":
      "Dile a VesperTV lo que quieres: «pon TSN 1», «qué es esto», «pausa», «retrocede 30 segundos», «pon el partido del Madrid». Los comandos de cada día funcionan sin IA. Añade tu propia IA abajo para todo lo demás («hazme una lista de películas para el viernes», «oculta todos los grupos turcos»), o conecta la app de IA que ya usas.",
  "Talk to Vesper now": "Hablar con Vesper",
  "Opens the Vesper panel": "Abre el panel de Vesper",
  "Voice": "Voz",
  "Remote voice button opens Vesper": "El botón de voz del mando abre Vesper",
  "The microphone / search button of your remote, while VesperTV is open. Off: it opens the device's own assistant.":
      "El botón de micrófono / búsqueda de tu mando, con VesperTV abierto. Desactivado: abre el asistente del dispositivo.",
  "Press your remote's button now...": "Pulsa ahora el botón del mando...",
  "Teach it your remote's button": "Enseñarle el botón de tu mando",
  "For a remote whose button is not found by itself":
      "Para un mando cuyo botón no se detecta solo",
  "Forget the learned button": "Olvidar el botón aprendido",
  "If nothing happens, your TV keeps that button for its own assistant (Fire TV always does). Use Talk to Vesper, the mic in Search, or your phone.":
      "Si no pasa nada, tu tele reserva ese botón para su propio asistente (Fire TV siempre lo hace). Usa Hablar con Vesper, el micrófono de Búsqueda o tu teléfono.",
  "Read replies aloud": "Leer las respuestas en voz alta",
  "A QR code for your phone: type or speak there":
      "Un código QR para tu teléfono: escribe o habla allí",
  "Make Vesper the TV's assistant (advanced)":
      "Hacer de Vesper el asistente de la tele (avanzado)",
  "On some Android TV boxes the remote's assistant button can open Vesper even outside VesperTV. From a computer with ADB connected to the box, run:":
      "En algunos boxes Android TV, el botón de asistente del mando puede abrir Vesper incluso fuera de VesperTV. Desde un ordenador con ADB conectado al box, ejecuta:",
  "To undo it, pick your assistant again in the TV's settings (Apps > Default apps > Assistant), or run: adb shell settings delete secure assistant. Google TV and Fire TV may ignore it.":
      "Para deshacerlo, vuelve a elegir tu asistente en los ajustes de la tele (Aplicaciones > Aplicaciones predeterminadas > Asistente) o ejecuta: adb shell settings delete secure assistant. Google TV y Fire TV pueden ignorarlo.",
  "Your AI": "Tu IA",
  "Bring your own AI key: VesperTV sends what you say and what it finds in your playlists straight to that AI, never through us. You pay the AI service for what you use.":
      "Usa tu propia clave de IA: VesperTV envía lo que dices y lo que encuentra en tus listas directamente a esa IA, nunca a través de nosotros. Pagas al servicio de IA lo que uses.",
  "OpenAI-compatible": "Compatible con OpenAI",
  "Key from console.anthropic.com. Models: {list}.":
      "Clave en console.anthropic.com. Modelos: {list}.",
  "Key from aistudio.google.com.": "Clave en aistudio.google.com.",
  "OpenAI, or any service with the same API (OpenRouter, Groq, Mistral, a local Ollama or LM Studio): its address, model name and key.":
      "OpenAI o cualquier servicio con la misma API (OpenRouter, Groq, Mistral, un Ollama o LM Studio local): su dirección, el nombre del modelo y la clave.",
  "Model": "Modelo",
  "Default: {model}": "Predeterminado: {model}",
  "API key": "Clave de API",
  "Address": "Dirección",
  "Save and test": "Guardar y probar",
  "Key from phone": "Clave desde el teléfono",
  "AI apps": "Apps de IA",
  "Use VesperTV from the AI app you already have (Claude, ChatGPT or any app with MCP connectors), on your phone or computer, by voice or text, with your own subscription. Plays and changes are confirmed on the TV.":
      "Usa VesperTV desde la app de IA que ya tienes (Claude, ChatGPT o cualquier app con conectores MCP), en tu teléfono u ordenador, por voz o texto, con tu propia suscripción. Las reproducciones y cambios se confirman en la tele.",
  "Let AI apps control VesperTV": "Dejar que las apps de IA controlen VesperTV",
  "Requests pass through the VesperTV relay to this TV while the app is open. The relay keeps nothing.":
      "Las peticiones pasan por el relé de VesperTV hasta esta tele mientras la app está abierta. El relé no guarda nada.",
  "Scan with your phone to copy this connector address, then add it in your AI app:":
      "Escanéalo con tu teléfono para copiar esta dirección de conector y añádela en tu app de IA:",
  "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (developer mode, no authentication).":
      "Claude: Ajustes > Conectores > Añadir conector personalizado. ChatGPT: Ajustes > Conectores > Crear (modo desarrollador, sin autenticación).",
  "Connecting to the relay...": "Conectando con el relé...",
  "Connected to the relay": "Conectado al relé",
  "Keep this address private: anyone with it can control VesperTV while it is open.":
      "Mantén esta dirección en privado: quien la tenga puede controlar VesperTV mientras está abierto.",
  "Ask on the TV first": "Preguntar antes en la tele",
  "Playing, hiding, changing settings or clearing history from an AI app waits for OK on the TV.":
      "Reproducir, ocultar, cambiar ajustes o borrar el historial desde una app de IA espera OK en la tele.",
  "Reset the address": "Restablecer la dirección",
  "The old address stops working; add the new one":
      "La dirección antigua deja de funcionar; añade la nueva",
  "Recent requests": "Peticiones recientes",
  "Talk to VesperTV with your remote's microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.":
      "Habla con VesperTV con el micrófono del mando, tu teléfono o escribiendo. Usa tu propia IA para más, o conecta la app de IA que ya usas.",
  "Voice, your own AI, AI apps": "Voz, tu IA, apps de IA",
  "An AI app wants to play {title}.":
      "Una app de IA quiere reproducir {title}.",
  "An AI app wants to open {title}.": "Una app de IA quiere abrir {title}.",
  "An AI app wants to hide {count} groups ({words}).":
      "Una app de IA quiere ocultar {count} grupos ({words}).",
  "An AI app wants to delete your group {group}.":
      "Una app de IA quiere eliminar tu grupo {group}.",
  "An AI app wants to show {count} groups ({words}).":
      "Una app de IA quiere mostrar {count} grupos ({words}).",
  "An AI app wants {game} to play on {channel} in {tab}.":
      "Una app de IA quiere que {game} se vea en {channel} en {tab}.",
  "An AI app wants to set the channels of {count} games in {tab}.":
      "Una app de IA quiere elegir el canal de {count} partidos en {tab}.",
  "An AI app wants to switch to the profile {name}.":
      "Una app de IA quiere cambiar al perfil {name}.",
  "An AI app wants to create the kids profile {name}.":
      "Una app de IA quiere crear el perfil infantil {name}.",
  "An AI app wants to create the profile {name}.":
      "Una app de IA quiere crear el perfil {name}.",
  "An AI app wants to rename the profile {name} to {new}.":
      "Una app de IA quiere cambiar el nombre del perfil {name} a {new}.",
  "Delete the profile {name}? Its favourites and history are deleted too.":
      "¿Eliminar el perfil {name}? También se eliminan sus favoritos y su historial.",
  "An AI app wants to let {name} see {count} groups ({words}).":
      "Una app de IA quiere que {name} vea {count} grupos ({words}).",
  "An AI app wants to block {count} groups ({words}) for {name}.":
      "Una app de IA quiere bloquear {count} grupos ({words}) para {name}.",
  "An AI app wants to change the parental PIN.":
      "Una app de IA quiere cambiar el PIN parental.",
  "An AI app wants to edit your playlist: {what}.":
      "Una app de IA quiere editar tu playlist: {what}.",
  "An AI app wants to undo its playlist change: {what}.":
      "Una app de IA quiere deshacer su cambio de playlist: {what}.",
  "{n} channels hidden": "{n} canales ocultos",
  "{n} channels shown again": "{n} canales visibles de nuevo",
  "{n} channels renamed": "{n} canales renombrados",
  "fallback channels changed": "canales de respaldo cambiados",
  "rules changed": "reglas cambiadas",
  "settings changed": "ajustes cambiados",
  "Nothing found.": "No se encontró nada.",
  "No channel in your playlists carries {game}.":
      "Ningún canal de tus playlists emite {game}.",
  "Main guide": "Guía principal",
  "Extra guide {number}": "Guía adicional {number}",
  "Use EPG logo": "Usar logo de la EPG",
  "Use provider logo": "Usar logo del proveedor",
  "All guide sources": "Todas las fuentes de guía",
  "No EPG logo": "Sin logo de EPG",
  "Logo selected. Save changes to apply it.":
      "Logo seleccionado. Guarda los cambios para aplicarlo.",
  "Provider logo selected. Save changes to apply it.":
      "Logo del proveedor seleccionado. Guarda los cambios para aplicarlo.",
  "The viewer changed. Reopen the playlist editor.":
      "El perfil ha cambiado. Vuelve a abrir el editor de listas.",
  "Logo URLs must be HTTP(S) links of at most 1000 characters.":
      "Las URL de logos deben ser enlaces HTTP(S) de hasta 1000 caracteres.",
  "Guide sources": "Fuentes de guía",
  "Guide and logo": "Guía y logo",
  "Using the channel's default guide match.":
      "Se usa la coincidencia predeterminada de la guía del canal.",
  "The TV is loading the guide. Search again when it finishes.":
      "La TV está cargando la guía. Busca de nuevo cuando termine.",
  "No matching guide channels. Try fewer words or Update EPG Now.":
      "No hay canales coincidentes. Prueba con menos palabras o Actualizar EPG ahora.",
  "Decoder": "Decodificador",
  "Software": "Software",
  "Hardware ({api})": "Hardware ({api})",
  "Stream details from a button in the player bar":
      "Detalles de la transmisión desde un botón de la barra del reproductor",
  "Adds a Data pool button to the player bar (or press I) that opens a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.":
      "Añade un botón Data pool a la barra del reproductor (o pulsa I) que abre una tarjeta con los detalles de la transmisión: resolución, fotogramas por segundo, códecs, tasa de bits, variantes de calidad, pistas de audio, búfer, HDR y decodificador.",
  "Arrows or a click swap · Esc to finish":
      "Flechas o un clic para intercambiar · Esc para terminar",
  "Recent": "Recientes",
  "Start over": "Desde el inicio",
  "Stretched": "Estirado",
  "Crop": "Recortado",
  "Fit height": "Ajustar alto",
  "Fit width": "Ajustar ancho",
  "Slight zoom": "Zoom ligero",
  "Cinema zoom": "Zoom cine",
  "Fit": "Ajustar",
  "Fill": "Llenar",
  // Vesper AI
  "Your watch list is empty.": "Tu lista está vacía.",
  "Added {title} to your watch list": "{title} añadido a tu lista",
  "{title} is already on your watch list": "{title} ya está en tu lista",
  "Ask me anything about what's on: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".":
      "Pregúntame lo que quieras sobre lo que hay: «pon TSN 1», «qué hay esta noche», «pon el partido del Madrid», «hazme una lista de películas para el viernes», «oculta todos los grupos turcos», «retrocede 30 segundos».",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Add your own AI in Settings > Vesper AI for anything else.":
      "Prueba: «pon TSN 1», «qué es esto», «pausa», «retrocede 30 segundos», «abre las películas», «pon el partido del Madrid», «añadir a mi lista». Añade tu propia IA en Ajustes > Vesper AI para todo lo demás.",
  "Vesper shortcut": "Acceso directo a Vesper",
  "A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).":
      "Una fila ✨ Vesper 🎙️ en el menú de la tele, bajo Búsqueda (un micrófono en la cabecera del teléfono).",
  "Things to ask": "Qué preguntar",
  "Without any AI (remote, typing or phone):":
      "Sin IA (mando, teclado o teléfono):",
  "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"":
      "«pon TSN 1» · «pausa» · «retrocede 30 segundos» · «canal siguiente» · «siguiente episodio» · «en directo» · «qué es esto» · «cuándo juega el Madrid» · «abre las películas» · «busca Dune» · «pon el partido del Madrid» · «partidos de hoy» · «añadir a mi lista» · «mis favoritos» · «ayuda»",
  "With your AI, or from Claude / ChatGPT:":
      "Con tu IA, o desde Claude / ChatGPT:",
  "\"make me a movie night list for Friday\" (it goes on your watch list on Home) · \"hide every Turkish group\" · \"what crime shows do I have?\" · \"is the Leafs game on, and on which channel?\" · \"play the newest episode of something like Severance\" · \"pause the TV\" · \"tell the TV dinner is ready\"":
      "«hazme una lista de películas para el viernes» (va a tu lista en Inicio) · «oculta todos los grupos turcos» · «¿qué series policiacas tengo?» · «¿hay partido del Madrid y en qué canal?» · «pon algo parecido a Severance» · «pausa la tele» · «dile a la tele que la cena está lista»",
  "Added to watch list": "Añadido a Mi lista",
  "Removed from watch list": "Quitado de Mi lista",
  "This title's Media Hub source is not available.":
      "La fuente de Media Hub de este título no está disponible.",
  "Nothing on your watch list yet. Open a movie or show and choose Watch list.":
      "Aún no hay nada en Mi lista. Abre una película o serie y elige Mi lista.",
  "Hold OK on a title to take it off the list.":
      "Mantén OK sobre un título para quitarlo de la lista.",
  "Continue Watching · Media Hub": "Seguir viendo · Media Hub",
  "Mark as done": "Marcar como visto",
  "Mark as not done": "Marcar como no visto",
  "Hold OK on a title to mark it done or take it off the list.":
      "Mantén OK sobre un título para marcarlo como visto o quitarlo de la lista.",
  "Watch list": "Mi lista",
  "Remove from watch list": "Quitar de mi lista",
  "turn on": "activar",
  "turn off": "desactivar",
  "Hide scores": "Ocultar marcadores",
  "Clear Media Hub history": "Borrar historial de Media Hub",
  "An AI app wants to change settings: {what}.":
      "Una app de IA quiere cambiar ajustes: {what}.",
  "An AI app wants to: {what}.": "Una app de IA quiere: {what}.",
  "An AI app wants to clear your watch list.":
      "Una app de IA quiere vaciar tu lista.",
  "Game card size": "Tamaño de las tarjetas de partido",
  "Smaller cards for sitting closer to the TV":
      "Tarjetas más pequeñas para ver más cerca de la TV",
  "Medium": "Mediano",
  "The original size, for watching from across the room":
      "El tamaño original, para ver desde el otro lado de la sala",
  "Smaller cards, more games on screen":
      "Tarjetas más pequeñas, más partidos en pantalla",
  "The most games on screen, for sitting close to the TV":
      "El máximo de partidos en pantalla, para ver cerca de la TV",
  "Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.":
      "Cambia las tarjetas de partido en las filas de {tab}, Ver todo y En vivo. Grande es el tamaño original. Guardado para este espectador.",
  "This TV is on a VPN, so this code goes through the internet.":
      "Este televisor está en una VPN, así que este código va por internet.",
  "Page does not open? A VPN on this TV can block it: use \"Phone not on this Wi-Fi?\" below.":
      "¿La página no se abre? Una VPN en este televisor puede bloquearla: usa «¿El teléfono no está en esta Wi-Fi?» abajo.",
  "Games layout": "Diseño de los partidos",
  "Game cards, or a TV guide-style list":
      "Tarjetas de partido, o una lista tipo guía de TV",
  "Cards": "Tarjetas",
  "Game cards in rows": "Tarjetas de partido en filas",
  "A TV guide-style list, one game per row":
      "Una lista tipo guía de TV, un partido por fila",
  "Guide lists the day's games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.":
      "Guía muestra los partidos del día bajo el enfrentamiento, uno por fila, con la liga, el marcador o la hora y el canal. Al recorrer las ligas de la izquierda se ven sus partidos. OK mira, OK otra vez pasa a pantalla completa, mantener OK abre el menú del partido. Tarjetas sigue siendo la opción predeterminada. Guardado para este espectador.",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: game menu":
      "OK: ver  ·  OK otra vez: pantalla completa  ·  Mantener OK: menú del partido",
  "Sort favourites": "Ordenar favoritos",
  "Revert to original order": "Restaurar el orden original",
  "the app's own storage": "el almacenamiento de la app",
  "Export a backup": "Exportar una copia",
  "Save a backup file anywhere on this Mac":
      "Guardar un archivo de copia en cualquier lugar de este Mac",
  "Backup exported.": "Copia exportada.",
  "TV home screen": "Pantalla de inicio de la TV",
  "Show on the TV home screen": "Mostrar en la pantalla de inicio de la TV",
  "Continue watching and your Watch list in the launcher's Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy.":
      "Seguir viendo y Mi lista en la fila Watch Next del launcher, más una fila con tus canales favoritos. Para launchers de Android TV como Projectivy.",
  "Continue watching and favourites on the TV launcher":
      "Seguir viendo y favoritos en el launcher de la TV",
  // iPhone picture-in-picture (2026-11-09).
  "Picture-in-picture": "Imagen en imagen",
  "Picture-in-picture isn't available for this stream. It works with live channels from Xtream playlists and MP4 files.":
      "La imagen en imagen no está disponible para esta transmisión. Funciona con los canales en directo de listas Xtream y los archivos MP4.",
  "Picture-in-picture couldn't open this stream.":
      "La imagen en imagen no pudo abrir esta transmisión.",
  "Opening picture-in-picture…": "Abriendo imagen en imagen…",
  "Playing in picture-in-picture": "Reproduciendo en imagen en imagen",
  "Watch here": "Ver aquí",
  "VesperTV may not use the microphone. Allow Microphone and Speech Recognition in Settings > VesperTV, or type instead.":
      "VesperTV no puede usar el micrófono. Permite Micrófono y Reconocimiento de voz en Ajustes > VesperTV, o escribe.",
  // Downloads and the network folder (recording_service.dart).
  "Like watching": "Como al ver",
  "No limit": "Sin límite",
  "{n} Mbit/s": "{n} Mbit/s",
  "Tonight at {time}": "Esta noche a las {time}",
  "Today at {time}": "Hoy a las {time}",
  "Tomorrow at {time}": "Mañana a las {time}",
  "Download set for {when}. It shows in Recordings.":
      "Descarga programada: {when}. Aparece en Grabaciones.",
  "Downloading. It shows in Recordings.":
      "Descargando. Aparece en Grabaciones.",
  "About {size}": "Unos {size}",
  "about {time} at your speed limit ({speed})":
      "unos {time} con su límite de velocidad ({speed})",
  "Network folder": "Carpeta de red",
  "{free} free": "{free} libres",
  "Download \"{title}\"": "Descargar «{title}»",
  "Download {n} episodes": "Descargar {n} episodios",
  "A download uses one connection to your provider. On an account with only one, it waits while you watch. It can slow your stream on Wi-Fi, and some providers don't allow downloads.":
      "Una descarga usa una conexión de su proveedor. En una cuenta con solo una, espera mientras usted mira. Puede ralentizar su transmisión por Wi-Fi, y algunos proveedores no permiten descargas.",
  "It can slow what you watch on Wi-Fi while it runs.":
      "Mientras corre, puede ralentizar lo que ve por Wi-Fi.",
  "Best: download overnight.": "Lo mejor: descargar de noche.",
  "Saves to {where}": "Se guarda en: {where}",
  "◀ ▶ change the time": "◀ ▶ cambiar la hora",
  "Tap the arrows to change the time": "Toque las flechas para cambiar la hora",
  "Download now": "Descargar ahora",
  "Waits while you watch, if your account has one connection":
      "Espera mientras mira, si su cuenta tiene una conexión",
  "Download": "Descargar",
  "Download at {time}": "Descarga a las {time}",
  "Waiting to download": "Esperando para descargar",
  "Downloading {pct}%": "Descargando {pct} %",
  "Downloading {size}": "Descargando {size}",
  "Downloaded": "Descargado",
  "Download stopped": "Descarga detenida",
  "Play what's downloaded": "Reproducir lo descargado",
  "{done} of {total}": "{done} de {total}",
  "Resume download": "Reanudar descarga",
  "Instead of {time}": "En vez de a las {time}",
  "Cancel download": "Cancelar descarga",
  "Stop download": "Detener descarga",
  "Keeps what has been downloaded": "Conserva lo ya descargado",
  "Delete download": "Eliminar descarga",
  "Not enough storage space": "No hay suficiente espacio",
  "Bigger than the space left for recordings":
      "Más grande que el espacio que queda para grabaciones",
  "The source sent a short clip, not the file. Try again later or pick another stream.":
      "La fuente envió un clip corto, no el archivo. Inténtelo más tarde o elija otra transmisión.",
  "This stream is a playlist (HLS), not a file. It can't be downloaded.":
      "Esta transmisión es una lista (HLS), no un archivo. No se puede descargar.",
  "Connecting…": "Conectando…",
  "Connected. {free} free.": "Conectado. {free} libres.",
  "Connected.": "Conectado.",
  "Couldn't use this folder: {reason}":
      "No se pudo usar esta carpeta: {reason}",
  "Saved. Recordings and downloads go to the network folder.":
      "Guardado. Las grabaciones y descargas van a la carpeta de red.",
  "Record and download to a shared folder on a computer or NAS on your network, instead of this device. On Windows: right-click a folder > Properties > Sharing.":
      "Grabe y descargue en una carpeta compartida de un ordenador o NAS de su red, en lugar de este dispositivo. En Windows: clic derecho en una carpeta > Propiedades > Compartir.",
  "The user name and password stay on this device. Wi-Fi carries the video twice (in, then to the folder), so a wired connection or overnight downloads work best.":
      "El usuario y la contraseña se quedan en este dispositivo. El Wi-Fi lleva el vídeo dos veces (entrada y luego a la carpeta), así que una conexión por cable o las descargas de noche funcionan mejor.",
  "Shared folder": "Carpeta compartida",
  "Folder inside it (made if missing)": "Carpeta dentro (se crea si falta)",
  "User name (empty for a guest share)":
      "Usuario (vacío para un recurso de invitado)",
  "Test": "Probar",
  "Save and use it": "Guardar y usarla",
  "Network folders don't work on this device":
      "Las carpetas de red no funcionan en este dispositivo",
  "Wrong user name or password, or no access to this folder":
      "Usuario o contraseña incorrectos, o sin acceso a esta carpeta",
  "No shared folder with that name": "No hay carpeta compartida con ese nombre",
  "The computer didn't answer": "El ordenador no respondió",
  "Address not found": "Dirección no encontrada",
  "Can't reach the computer (is it on, and sharing turned on?)":
      "No se puede llegar al ordenador (¿está encendido y con el uso compartido activado?)",
  "Address and shared folder are needed":
      "Se necesitan la dirección y la carpeta compartida",
  "About the video's own bitrate: to the provider it looks like someone watching. The safest choice.":
      "Más o menos la tasa de bits del vídeo: para el proveedor parece alguien mirando. La opción más segura.",
  "As fast as the source sends. Some providers don't allow this.":
      "Tan rápido como envíe la fuente. Algunos proveedores no lo permiten.",
  "At most this speed.": "Como máximo esta velocidad.",
  "Downloads": "Descargas",
  "Speed limit: {speed}": "Límite de velocidad: {speed}",
  "Always slower while you watch something.":
      "Siempre más lento mientras mira algo.",
  "Suggested start: {time}": "Inicio sugerido: {time}",
  "What Download offers first: overnight, while nobody watches":
      "Lo que Descargar ofrece primero: de noche, cuando nadie mira",
  "Save recordings and downloads to": "Guardar grabaciones y descargas en",
  "Set up a network folder": "Configurar una carpeta de red",
  "Network folder settings": "Ajustes de la carpeta de red",
  "A shared folder on a computer or NAS (SMB)":
      "Una carpeta compartida en un ordenador o NAS (SMB)",
  "Downloads: the Download button on a movie or show page.":
      "Descargas: el botón Descargar en la página de una película o serie.",
  "Downloading": "Descargando",
  "Waiting": "En espera",
  "Waits for a free connection": "Espera una conexión libre",
  "Waiting its turn": "Esperando su turno",
  "Downloaded · {size}": "Descargado · {size}",
  "Interrupted · {pct}": "Interrumpida · {pct}",
  "Stopped · {pct}": "Detenida · {pct}",
  "This episode: {code}": "Este episodio: {code}",
  "{season}: all {n} episodes": "{season}: los {n} episodios",
  "{season}: the {n} not downloaded yet": "{season}: los {n} aún sin descargar",
  "{n} without a downloadable stream, left out.":
      "{n} sin transmisión descargable, omitidos.",
  "Typing a folder address and password with a remote is painful. Scan this code with your phone camera and fill them in there — they appear here for you to check and save.":
      "Escribir la dirección de una carpeta y una contraseña con el mando es pesado. Escanee este código con la cámara del teléfono y rellénelos allí — aparecen aquí para que los revise y guarde.",
  "Check the details here, then press Save and use it.":
      "Revise los datos aquí y pulse Guardar y usarla.",
  "Home wallpaper": "Fondo de Inicio",
  "Shows behind Home when the card you are on has no picture of its own, instead of the live channels' colours.":
      "Se muestra detrás de Inicio cuando la tarjeta seleccionada no tiene imagen propia, en lugar de los colores de los canales en directo.",
  "Could not read the picture. Choose a JPEG or PNG under 15 MB.":
      "No se pudo leer la imagen. Elige un JPEG o PNG de menos de 15 MB.",
  "On: your picture shows behind Home.":
      "Activado: tu imagen se muestra detrás de Inicio.",
  "A picture of your own behind Home.": "Una imagen tuya detrás de Inicio.",
  "Hide Downloads": "Ocultar descargas",
  "Removes the Downloads tab.": "Quita la pestaña Descargas.",
  "Speed, space and where downloads are saved":
      "Velocidad, espacio y dónde se guardan las descargas",
  "Space for downloads: {gb} GB": "Espacio para descargas: {gb} GB",
  "{used} used. Downloads stop when this is full or the drive has less than 1 GB left.":
      "{used} usados. Las descargas se detienen cuando está lleno o al disco le queda menos de 1 GB.",
  "Save downloads to": "Guardar las descargas en",
  "This computer": "Este ordenador",
  "Download set for {when}. It shows in Downloads.":
      "Descarga programada {when}. Aparece en Descargas.",
  "Downloading. It shows in Downloads.": "Descargando. Aparece en Descargas.",
  "VesperTV has to be open then (minimized is fine).":
      "VesperTV tiene que estar abierto entonces (minimizado vale).",
  // Series recording (2026-11-10).
  "Record this show": "Grabar este programa",
  "Record series…": "Grabar la serie…",
  "Record series": "Grabar la serie",
  "Every showing of {title} on this channel":
      "Cada emisión de {title} en este canal",
  "Every showing of {title} on {channel}":
      "Cada emisión de {title} en {channel}",
  "Stop series recording": "Dejar de grabar la serie",
  "Series recording stopped. Recordings made stay.":
      "Grabación de la serie detenida. Las grabaciones hechas se conservan.",
  "Recordings made stay.": "Las grabaciones hechas se conservan.",
  "Cancels {count} scheduled. Recordings made stay.":
      "Cancela {count} programada(s). Las grabaciones hechas se conservan.",
  "Every airing": "Cada emisión",
  "Skip repeats": "Omitir repeticiones",
  "Not an episode it already has (same guide description)":
      "No un episodio que ya tiene (misma descripción en la guía)",
  "Series recording on. Airings are added as the guide lists them.":
      "Grabación de serie activada. Las emisiones se añaden cuando la guía las muestra.",
  "Series recording on: {count} scheduled":
      "Grabación de serie activada: {count} programada(s)",
  "{count} skipped (no free connection)":
      "{count} omitida(s) (sin conexión libre)",
  "Series recordings": "Series grabadas",
  "Waiting for the guide": "Esperando la guía",
  "{count} scheduled": "{count} programada(s)",
  "Next: {when}": "Próxima: {when}",
  "No repeats": "Sin repeticiones",
  // Compact UI (2026-11-10).
  "Compact UI": "Interfaz compacta",
  "Smaller tabs, groups and channel rows so more fit on screen. Just for this profile.":
      "Pestañas, grupos y filas de canales más pequeños para ver más en pantalla. Solo para este perfil.",
  // Settings rework (2026-11-10).
  "Playlists & sources": "Listas y fuentes",
  "Where your channels, movies and shows come from.":
      "De dónde vienen tus canales, películas y series.",
  "TV guide (EPG)": "Guía de TV (EPG)",
  "Appearance": "Apariencia",
  "Colours, language, Home, tabs and how lists look.":
      "Colores, idioma, Inicio, pestañas y aspecto de las listas.",
  "Look": "Estilo",
  "The colour of the focus outline, the selected tab and badges. Each profile has its own.":
      "El color del contorno de selección, de la pestaña elegida y de las etiquetas. Cada perfil tiene el suyo.",
  "Language and clock": "Idioma y hora",
  "A picture of your own behind Home and Settings, just for this profile.":
      "Una imagen tuya detrás de Inicio y Ajustes, solo para este perfil.",
  "Profiles row on Home": "Fila de perfiles en Inicio",
  "The profile cards at the top of Home.":
      "Las tarjetas de perfil arriba en Inicio.",
  "Catch-up group": "Grupo Diferido",
  "The TV tab's Catch-up row (every channel you can replay).":
      "La fila Diferido de la pestaña TV (todos los canales que se pueden volver a ver).",
  "Movies & TV Shows": "Películas y series",
  "Audio & subtitles": "Audio y subtítulos",
  "On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "En episodios de series, la tarjeta A continuación cuenta hacia atrás y el siguiente episodio empieza solo. Nunca: sin cuenta atrás, el episodio se reproduce hasta el final.",
  "Profiles & startup": "Perfiles e inicio",
  "Who is watching, and what happens when the app opens.":
      "Quién está viendo y qué pasa al abrir la app.",
  "Resume last channel": "Reanudar el último canal",
  "What plays after the splash.":
      "Lo que se reproduce tras la pantalla de inicio.",
  "What plays after the splash. Off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Lo que se reproduce tras la pantalla de inicio. Desactivado: no se reproduce nada al iniciar (un aviso «Mantén > para reanudar» en su lugar).",
  "With the guide open": "Con la guía abierta",
  "Recordings & downloads": "Grabaciones y descargas",
  "Backup & devices": "Copia y dispositivos",
  "Help": "Ayuda",
  "Tips, support and how to reach us.":
      "Consejos, soporte y cómo contactarnos.",
  "Advanced": "Avanzado",
  "Fixes for some devices and extra tools. Most people never need these.":
      "Arreglos para algunos dispositivos y herramientas extra. La mayoría nunca los necesita.",
  "Device fixes": "Arreglos de dispositivo",
  "Hide the picture behind other pages":
      "Ocultar la imagen detrás de otras páginas",
  "Info and tips": "Info y consejos",
  "Keys and services": "Claves y servicios",
  "Start here": "Para empezar",
  "An M3U link or an Xtream Codes login":
      "Un enlace M3U o un acceso Xtream Codes",
  "Start early": "Empezar antes",
  "Keep recording": "Seguir grabando",
  "Speed limit": "Límite de velocidad",
  "Suggested start": "Inicio sugerido",
  "Storage": "Almacenamiento",
  "Space for recordings": "Espacio para grabaciones",
  "Space for downloads": "Espacio para descargas",
  "{min} min": "{min} min",
  "Search settings": "Buscar ajustes",
  "Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.":
      "Escribe una palabra, como subtítulos, hora o Atmos. OK en un resultado lo cambia ahí mismo.",
  "No setting matches \"{query}\".": "Ningún ajuste coincide con «{query}».",
  "{count} more settings match: keep typing.":
      "{count} ajustes más coinciden: sigue escribiendo.",
  // Media Hub sources as one list, Manage from phone, row eye (2026-11-11).
  "Streams": "Streams",
  "Media servers": "Servidores multimedia",
  "Manage from phone": "Gestionar desde el teléfono",
  "{n} sources · {on} on": "{n} fuentes · {on} activadas",
  "No sources here yet. Add one with Add a source.":
      "Aún no hay fuentes aquí. Añade una con Añadir una fuente.",
  "Add, remove, turn on or off and copy links from your phone.":
      "Añade, quita, activa o desactiva y copia enlaces desde tu teléfono.",
  "Show the code": "Mostrar el código",
  "Scan it with your phone's camera": "Escanéalo con la cámara del teléfono",
  "Your phone gets this TV's list of sources: add, remove, turn on or off, copy a link. From any network.":
      "Tu teléfono recibe la lista de fuentes de esta tele: añadir, quitar, activar o desactivar, copiar un enlace. Desde cualquier red.",
  "Not available right now. Try again in a moment.":
      "No disponible ahora. Inténtalo de nuevo en un momento.",
  "Scan with your phone's camera.": "Escanea con la cámara del teléfono.",
  "Works from any network while VesperTV is open, for an hour after its last use. On and Under Other are for the profile in use here.":
      "Funciona desde cualquier red con VesperTV abierto, una hora después del último uso. Activada y En Otros son para el perfil en uso aquí.",
  "Order, rename, pin or hide its rows":
      "Ordenar, renombrar, fijar u ocultar sus filas",
  "The rows of the Media Hub tab. Hiding a row keeps its source.":
      "Las filas de la pestaña Media Hub. Ocultar una fila conserva su fuente.",
  "Refresh Media Hub": "Actualizar el Media Hub",
  "Reads every add-on again: new catalogs, logos, versions":
      "Vuelve a leer cada complemento: catálogos, logotipos, versiones nuevos",
  "Media Hub refreshed.": "Media Hub actualizado.",
  "Catalogs": "Catálogos",
  'Discover': 'Descubrir',
  "More catalogs": "Más catálogos",
  "Lists": "Listas",
  "Built in": "Integrada",
  "Under Other": "En Otros",
  "On. OK turns it off, Right for its options.":
      "Activada. OK la desactiva, Derecha para sus opciones.",
  "Off. OK turns it on, Right for its options.":
      "Desactivada. OK la activa, Derecha para sus opciones.",
  "On for this profile. OK turns it off, Right for its options.":
      "Activada para este perfil. OK la desactiva, Derecha para sus opciones.",
  "Off for this profile. OK turns it on, Right for its options.":
      "Desactivada para este perfil. OK la activa, Derecha para sus opciones.",
  "Options for {name}: Show under Other, TV add-on, its link and Remove.":
      "Opciones de {name}: Mostrar en Otros, complemento de TV, su enlace y Quitar.",
  "This removes it from this device.": "Se quitará de este dispositivo.",
  "On this device": "En este dispositivo",
  "Just for this profile": "Solo para este perfil",
  "Its channels in Media Hub > Live TV":
      "Sus canales en Media Hub > TV en directo",
  "See and copy its link": "Ver y copiar su enlace",
  "From this device": "De este dispositivo",
  "For every profile on this device":
      "Para todos los perfiles de este dispositivo",
  "Scan, paste the link on your phone":
      "Escanea y pega el enlace en tu teléfono",
  "Your whole list on your phone": "Toda tu lista en tu teléfono",
  "Sign in once, pick your add-ons":
      "Inicia sesión una vez y elige tus complementos",
  "Your own media server": "Tu propio servidor multimedia",
  "Your lists in the Media Hub": "Tus listas en el Media Hub",
  "OpenSubtitles, or any subtitle add-on":
      "OpenSubtitles o cualquier complemento de subtítulos",
  "An add-on link ends with manifest.json.":
      "Un enlace de complemento termina en manifest.json.",
  "Checks the link, then adds it": "Comprueba el enlace y lo añade",
  "Other ways": "Otras formas",
  "Show this row": "Mostrar esta fila",
  "Hidden": "Oculta",
  "OK shows them": "OK los muestra",
  "Tap to show them": "Toca para mostrarlos",
  "Collections": "Colecciones",
  "Rows of tiles on the Media Hub tab, like Nuvio: each tile opens a page of catalogs from your add-ons.":
      "Filas de mosaicos en la pestaña Media Hub, como Nuvio: cada mosaico abre una página de catálogos de tus complementos.",
  "Add from a link": "Añadir desde un enlace",
  "A Nuvio collections file (.json)":
      "Un archivo de colecciones de Nuvio (.json)",
  "Tiles need their catalogs in your add-ons (AIOMetadata with the same catalogs). Missing ones are left out.":
      "Los mosaicos necesitan sus catálogos en tus complementos (AIOMetadata con los mismos catálogos). Los que faltan se omiten.",
  "Send the file link from your phone":
      "Envía el enlace del archivo desde tu teléfono",
  "Community pack: Nuvio Perfect Collections":
      "Paquete de la comunidad: Nuvio Perfect Collections",
  "Streaming, genres, studios, decades… made for the AIOMetadata catalogs of the same setup":
      "Streaming, géneros, estudios, décadas… hecho para los catálogos de AIOMetadata de la misma configuración",
  "Hide their catalogs from the rows": "Ocultar sus catálogos de las filas",
  "A catalog in a collection shows only on its tile's page":
      "Un catálogo de una colección solo aparece en la página de su mosaico",
  "{found} of {n} tiles found in your add-ons":
      "{found} de {n} mosaicos encontrados en tus complementos",
  "None of its catalogs are in your add-ons: add the AIOMetadata setup it was made for.":
      "Ninguno de sus catálogos está en tus complementos: añade la configuración de AIOMetadata para la que se hizo.",
  "OK for its options: on or off, Home, order, update, remove.":
      "OK para sus opciones: activar o desactivar, Inicio, orden, actualizar, quitar.",
  "Turn on": "Activar",
  "Update from its link": "Actualizar desde su enlace",
  "{n} collections added. They show on the Media Hub tab.":
      "{n} colecciones añadidas. Aparecen en la pestaña Media Hub.",
  "No collections in that file.": "No hay colecciones en ese archivo.",
  "Collections file link": "Enlace del archivo de colecciones",
  "Rows of tiles, like Nuvio": "Filas de mosaicos, como Nuvio",
  "This tile's catalogs aren't in your add-ons. Add the add-on its collection was made for (AIOMetadata) with the same catalogs.":
      "Los catálogos de este mosaico no están en tus complementos. Añade el complemento para el que se hizo su colección (AIOMetadata) con los mismos catálogos.",
  "{n} catalogs": "{n} catálogos",
  "Show on Home": "Mostrar en Inicio",
  "Remove from Home": "Quitar de Inicio",
  "On Home": "En Inicio",
  "Turn off this collection": "Desactivar esta colección",
  "{name} is off. Settings > Media Hub sources > Collections turns it back on.":
      "{name} está desactivada. Ajustes > Fuentes de Media Hub > Colecciones la vuelve a activar.",
  "Streaming is on. Turn on the other collections here when you want them.":
      "Streaming está activada. Activa las otras colecciones aquí cuando las quieras.",
  // Interface size (2026-11-11).
  "Interface size": "Tamaño de la interfaz",
  "Compact": "Compacto",
  "Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.":
      "Compacto muestra más en pantalla. Grande agranda el texto y las filas para leer mejor. Solo para este perfil.",
  // Remote buttons (Settings > Backup & devices > Remote)
  "Play / Pause": "Reproducir / Pausa",
  "Stop playback": "Detener la reproducción",
  "Full screen on the playing channel": "Pantalla completa en el canal actual",
  "Previous channel": "Canal anterior",
  "Channel up": "Canal +",
  "Channel down": "Canal -",
  "Channel info": "Información del canal",
  "Live guide": "Guía en directo",
  "Next audio track": "Siguiente pista de audio",
  "Subtitles on / off": "Subtítulos sí / no",
  "Picture mode": "Modo de imagen",
  "Record this channel": "Grabar este canal",
  "Player options": "Opciones del reproductor",
  "Side drawer": "Panel lateral",
  "Last channel": "Último canal",
  "Player bar": "Barra del reproductor",
  "Back to the guide": "Volver a la guía",
  "Nothing": "Nada",
  "Fast forward": "Avance rápido",
  "Rewind": "Retroceso",
  "Last": "Último",
  "Info": "Info",
  "Bookmark": "Marcador",
  "Assistant": "Asistente",
  "Green": "Verde",
  "Yellow": "Amarillo",
  "Input": "Entrada",
  "Not available here": "No disponible aquí",
  "This stream has one audio track.":
      "Esta emisión solo tiene una pista de audio.",
  "Audio: {name}": "Audio: {name}",
  "Subtitles off": "Subtítulos desactivados",
  "Subtitles on": "Subtítulos activados",
  "No subtitles in this stream": "No hay subtítulos en esta emisión",
  "Subtitles: {name}": "Subtítulos: {name}",
  "No live channel is playing.":
      "No se está reproduciendo ningún canal en directo.",
  "Button {key}": "Botón {key}",
  "Nothing arrived. If you pressed a button, your device keeps it for itself.":
      "No llegó nada. Si pulsaste un botón, tu dispositivo se lo reserva.",
  "Buttons your box keeps": "Botones que se queda tu equipo",
  "If Android says it is a restricted setting":
      "Si Android dice que es un ajuste restringido",
  "Open {app}'s App info, allow restricted settings, then turn it on again.":
      "Abre la información de la app {app}, permite los ajustes restringidos y vuelve a activarlo.",
  "Nothing arrived. Your device keeps that button for itself: turn on Buttons your box keeps below, then try again.":
      "No llegó nada. Tu dispositivo se queda ese botón: activa Botones que se queda tu equipo abajo y vuelve a intentarlo.",
  "{button}: short press": "{button}: pulsación corta",
  "{button} set. Hold it too? Open the button below.":
      "{button} configurado. ¿También mantenerlo pulsado? Abre el botón abajo.",
  "{button}: hold": "{button}: mantener pulsado",
  "Short press: {action}": "Pulsación corta: {action}",
  "Hold: {action}": "Mantener: {action}",
  "Forget this button": "Olvidar este botón",
  "Remote buttons": "Botones del mando",
  "Give your remote's spare buttons a job in {app}: a short press and a hold each. They work while {app} is open, for this profile on this device.":
      "Da una función en {app} a los botones libres de tu mando: una pulsación corta y una larga cada uno. Funcionan mientras {app} está abierto, para este perfil en este dispositivo.",
  "Press the button on your remote now...": "Pulsa ahora el botón del mando...",
  "Add a button": "Añadir un botón",
  "OK cancels": "OK cancela",
  "Then choose what it does": "Después elige lo que hace",
  "Press: {action}": "Pulsar: {action}",
  "OK, Back and the arrows keep their jobs. A button set here only does what you set: a hold you leave on Nothing does nothing.":
      "OK, Atrás y las flechas mantienen su función. Un botón configurado aquí solo hace lo que elijas: una pulsación larga en Nada no hace nada.",
  "Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.":
      "Copia toda tu configuración a otro dispositivo, guarda una copia de seguridad, actualiza VesperTV y configura tu mando.",
  "Remote": "Mando",
  "Give spare buttons a job": "Da una función a los botones libres",
  "Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.":
      "Pulsa un botón del mando y elige qué hacen una pulsación corta y una larga: abrir Favoritos o la guía, cambiar la pista de audio, grabar... Para este perfil en este dispositivo.",
  "Left in the player": "Izquierda en el reproductor",
  "Right in the player": "Derecha en el reproductor",
  "Up in the player": "Arriba en el reproductor",
  "Down in the player": "Abajo en el reproductor",
  "Hold Left in the player": "Izquierda en el reproductor (mantenido)",
  "Hold Right in the player": "Derecha en el reproductor (mantenido)",
  "Hold Up in the player": "Arriba en el reproductor (mantenido)",
  "Hold Down in the player": "Abajo en el reproductor (mantenido)",
  "Held about half a second. With one set, the normal press waits until you let go.":
      "Mantenido medio segundo. Con una acción elegida, la pulsación normal espera a que sueltes.",
  "In the full-screen player on a live channel, with nothing on screen.":
      "En el reproductor a pantalla completa en un canal en directo, sin nada en pantalla.",
  "Reset remote buttons": "Restablecer los botones del mando",
  "Forget every button and put the arrows back":
      "Olvidar todos los botones y restaurar las flechas",
  "Forget every button you set and put the player's arrows back as they were?":
      "¿Olvidar todos los botones configurados y devolver las flechas del reproductor a como estaban?",
  // Vesper AI: TV guide (EPG) matching confirms.
  "An AI app wants to add a TV guide to {playlist}.":
      "Una app de IA quiere añadir una guía de TV a {playlist}.",
  "An AI app wants to remove a TV guide from {playlist}.":
      "Una app de IA quiere quitar una guía de TV de {playlist}.",
  "An AI app wants to link {count} channels to the TV guide.":
      "Una app de IA quiere vincular {count} canales a la guía de TV.",
  "An AI app wants to unlink {count} channels from the TV guide.":
      "Una app de IA quiere desvincular {count} canales de la guía de TV.",
  "An AI app wants to undo its TV guide change.":
      "Una app de IA quiere deshacer su cambio en la guía de TV.",
  "Goals alert delay": "Retraso de la alerta de goles",
  "Wait before showing a goal, so the popup doesn't come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.":
      "Esperar antes de mostrar un gol, para que el aviso no llegue antes de verlo. Las emisiones en HLS suelen ir de 20 a 30 segundos por detrás. Se guarda para este perfil.",
  "{n} seconds": "{n} segundos",
  // Hold menu on movie / show posters (2026-11-13).
  "Mark every episode watched": "Marcar todos los episodios como vistos",
  "Mark every episode unwatched": "Marcar todos los episodios como no vistos",
  "Mark as watched": "Marcar como visto",
  "Mark as unwatched": "Marcar como no visto",
  "Couldn't load the episodes": "No se pudieron cargar los episodios",
  "{count} episodes marked as watched":
      "{count} episodios marcados como vistos",
  "{count} episodes marked as unwatched":
      "{count} episodios marcados como no vistos",
  // Multiview: a recording beside live channels
  "Add a recording": "Añadir una grabación",
  "Play a recording here": "Reproducir una grabación aquí",
  "Back 30 s": "Atrás 30 s",
  "Forward 30 s": "Adelante 30 s",
  // Vesper AI on the iPhone / computer player
  "Closed captions are not available in this player.":
      "Los subtítulos ocultos no están disponibles en este reproductor.",
  // App Store build (media servers and Trakt / Simkl only)
  "Reads your sources again": "Vuelve a leer tus fuentes",
  "A media server or Trakt / Simkl": "Un servidor multimedia o Trakt / Simkl",
  "Your own media server, or your Trakt / Simkl lists.":
      "Tu propio servidor multimedia, o tus listas de Trakt / Simkl.",
  "Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.":
      "Conecta tu servidor Jellyfin, Emby o Plex, o tus listas de Trakt / Simkl, en Ajustes > Fuentes de Media Hub.",
  "Your media server and Trakt / Simkl lists":
      "Tu servidor multimedia y tus listas de Trakt / Simkl",
  "Give this code to the developer with what happened, so your log can be found.":
      "Da este código al desarrollador junto con lo que pasó, para que encuentre tu registro.",
  "From your media server": "Desde tu servidor multimedia",
  // App Store build: collections for the viewer's server
  "Bring your own collections for your server":
      "Trae tus propias colecciones para tu servidor",
  "Bring your own collections for your server: rows of tiles on the Media Hub tab, each opening a page of your server's libraries.":
      "Trae tus propias colecciones para tu servidor: filas de mosaicos en la pestaña Media Hub, cada uno abre una página con bibliotecas de tu servidor.",
  "A collections file (.json)": "Un archivo de colecciones (.json)",
  "Tiles need their catalogs as libraries on your server. Missing ones are left out.":
      "Los mosaicos necesitan sus catálogos como bibliotecas en tu servidor. Los que faltan se omiten.",
  "{found} of {n} tiles found on your server":
      "{found} de {n} mosaicos encontrados en tu servidor",
  "None of its catalogs are libraries on your server yet.":
      "Ninguno de sus catálogos es todavía una biblioteca de tu servidor.",
  "This tile's catalogs aren't libraries on your server yet.":
      "Los catálogos de este mosaico aún no son bibliotecas de tu servidor.",
  // Minimalist (Settings > Appearance)
  "Minimalist": "Minimalista",
  "A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.":
      "Un reproductor IPTV sencillo: la guía clásica compacta, grupos que se pliegan, sin Acabado refinado y sin Inicio, perfiles, Sports Trak ni Media Hub. Desactívalo para dejarlo todo como estaba. Las pestañas también se pueden volver a activar una a una.",
  "Removes the Home tab.": "Quita la pestaña Inicio.",
  "Press Menu again to go to the Apple TV Home screen.":
      "Pulsa Menú otra vez para volver a la pantalla de inicio del Apple TV.",
  // Vesper AI settings tool + guide order (2026-11-14).
  "Hide Home": "Ocultar Inicio",
  "An AI app wants to change the order of the TV guides of {playlist}.":
      "Una app de IA quiere cambiar el orden de las guías de TV de {playlist}.",
  "No other source for this channel.": "No hay otra fuente para este canal.",
  "Add another source": "Añadir otra fuente",
  "Any channel, any playlist: tried first if this one fails":
      "Cualquier canal, cualquier lista: se prueba primero si este falla",
  "Another source for {channel}": "Otra fuente para {channel}",
  "That source is already on the list.": "Esa fuente ya está en la lista.",
  "Type a channel name.": "Escribe el nombre de un canal.",
  "Showing the first {n}. Type more to narrow it down.":
      "Solo los primeros {n}. Escribe más para afinar.",
  // Stream badges (2026-11-16).
  "Stream badges": "Insignias de las fuentes",
  "Picture badges on Media Hub sources (4K, HDR, Atmos…)":
      "Insignias con imagen en las fuentes del Media Hub (4K, HDR, Atmos…)",
  "Saved. Media Hub sources now show these badges.":
      "Guardado. Las fuentes del Media Hub ahora muestran estas insignias.",
  "This address is not a badge pack.":
      "Esta dirección no es un paquete de insignias.",
  "Could not download the badge pack ({error}).":
      "No se pudo descargar el paquete de insignias ({error}).",
  "Show picture badges such as 4K, Dolby Vision or Atmos on Media Hub sources. Paste the address of a badge pack made for Nuvio or Fusion (their badge URL).":
      "Muestra insignias con imagen como 4K, Dolby Vision o Atmos en las fuentes del Media Hub. Pega la dirección de un paquete de insignias hecho para Nuvio o Fusion (su URL de insignias).",
  "Without a pack, sources show VesperTV's own tags. Leave empty to turn it off.":
      "Sin paquete, las fuentes muestran las etiquetas de VesperTV. Déjalo vacío para desactivarlo.",
  "Badge pack address": "Dirección del paquete de insignias",
  "{n} badges in this pack": "{n} insignias en este paquete",
  "{n} could not be read and are left out.":
      "{n} no se pudieron leer y quedan fuera.",
  "Stream badges saved: {n} badges. Turn them on or off under Stream badges.":
      "Insignias de las fuentes guardadas: {n} insignias. Actívalas o desactívalas en Insignias de las fuentes.",
  "Badge pack removed: sources show VesperTV's own tags.":
      "Paquete de insignias quitado: las fuentes muestran las etiquetas de VesperTV.",
  "Show stream badges": "Mostrar insignias de las fuentes",
  "Change badge pack": "Cambiar paquete de insignias",
  "Add a badge pack": "Añadir un paquete de insignias",
  "Its address, typed or from your phone":
      "Su dirección, escrita o desde tu teléfono",
  "Remove badge pack": "Quitar paquete de insignias",
  "Sources show VesperTV's own tags":
      "Las fuentes muestran las etiquetas de VesperTV",
  "Every stream of a channel in the player's Sources":
      "Todas las emisiones de un canal en las Fuentes del reproductor",
  "Dispatcharr switched the channel to {stream}.":
      "Dispatcharr cambió el canal a {stream}.",
  "Dispatcharr refused the saved sign-in. Sign in again.":
      "Dispatcharr rechazó el inicio de sesión guardado. Vuelve a iniciar sesión.",
  "Dispatcharr doesn't answer right now.":
      "Dispatcharr no responde ahora mismo.",
  "Couldn't find a Dispatcharr server at that address.":
      "No se encontró ningún servidor Dispatcharr en esa dirección.",
  "Connected to {server} as {user}": "Conectado a {server} como {user}",
  "No playlist loads from this server yet.":
      "Ninguna lista se carga todavía desde este servidor.",
  "Playlists on this server: {names}": "Listas en este servidor: {names}",
  "In the player, Sources lists every stream Dispatcharr has for the channel. Picking one plays it for you only: other viewers keep theirs.":
      "En el reproductor, Fuentes muestra todas las emisiones que Dispatcharr tiene para el canal. Elegir una la reproduce solo para ti: los demás espectadores mantienen la suya.",
  "Add as a playlist": "Añadir como lista",
  "Sources in the player": "Fuentes en el reproductor",
  "Which streams Sources lists for a Dispatcharr channel":
      "Qué streams muestra Fuentes para un canal de Dispatcharr",
  "Dispatcharr's first": "Primero los de Dispatcharr",
  "Then VesperTV's matches: quality copies, fallbacks, other playlists":
      "Luego los que encuentra VesperTV: copias de otra calidad, respaldos, otras listas",
  "Only Dispatcharr's": "Solo los de Dispatcharr",
  "The channel and the streams you assigned to it in Dispatcharr":
      "El canal y los streams que le asignaste en Dispatcharr",
  "Only VesperTV's": "Solo los de VesperTV",
  "Quality copies, fallbacks and other playlists, as without Dispatcharr":
      "Copias de otra calidad, respaldos y otras listas, como sin Dispatcharr",
  "An AI app wants to save the network folder {folder}.":
      "Una app de IA quiere guardar la carpeta de red {folder}.",
  "An AI app wants to forget the network folder {folder}.":
      "Una app de IA quiere olvidar la carpeta de red {folder}.",
  "Select…": "Seleccionar…",
  "Stop selecting": "Dejar de seleccionar",
  "{count} added to Favourites": "{count} añadidos a Favoritos",
  "{count} removed from Favourites": "{count} quitados de Favoritos",
  "Add to group…": "Añadir a un grupo…",
  "Add {count} channels to": "Añadir {count} canales a",
  "{count} added to {group}": "{count} añadidos a {group}",
  "{count} selected · OK: tick · Hold OK: see options · Back: done":
      "{count} seleccionados · OK: marcar · Mantener OK: ver opciones · Atrás: listo",
  "Subscription ended": "Suscripción terminada",
  "Subscription ends today": "La suscripción termina hoy",
  "Subscription ends tomorrow": "La suscripción termina mañana",
  "Subscription ends in {days} days": "La suscripción termina en {days} días",
  "Renew with your provider so it keeps playing.":
      "Renueva con tu proveedor para seguir viendo.",
  "Add another playlist from it": "Añadir otra lista desde él",
  "Dispatcharr merges several provider streams into each channel. Sign in to load its channels and to pick those streams from the player's Sources.":
      "Dispatcharr reúne varias emisiones de proveedores en cada canal. Inicia sesión para cargar sus canales y elegir esas emisiones desde las Fuentes del reproductor.",
  "Your password is only sent to your server, once. VesperTV keeps your Dispatcharr API key (an existing one is reused, never replaced), not the password.":
      "Tu contraseña solo se envía a tu servidor, una vez. VesperTV guarda tu clave API de Dispatcharr (una existente se reutiliza, nunca se reemplaza), no la contraseña.",
  "Too many tries. Wait a minute, then connect again.":
      "Demasiados intentos. Espera un minuto y vuelve a conectar.",
  "This Dispatcharr user has no XC password, so it would be added as an M3U playlist. For an Xtream playlist (steadier, with catch-up, movies and shows), give the user an XC password in Dispatcharr (Users > Edit), then come back here.":
      "Este usuario de Dispatcharr no tiene contraseña XC, así que se añadiría como lista M3U. Para una lista Xtream (más estable, con catch-up, películas y series), dale una contraseña XC en Dispatcharr (Users > Edit) y vuelve aquí.",
  "Enter the server address, then your user name and password or your API key.":
      "Escribe la dirección del servidor y luego tu usuario y contraseña o tu clave API.",
  "Dispatcharr refused this API key.": "Dispatcharr rechazó esta clave API.",
  "Or your API key": "O tu clave API",
  "Instead of the user name and password":
      "En lugar del usuario y la contraseña",
  "Your Dispatcharr only allows the password sign-in from some networks. Use your API key instead.":
      "Tu Dispatcharr solo permite iniciar sesión con contraseña desde algunas redes. Usa tu clave API.",
  "Dispatcharr refused the sign-in (HTTP {code}).":
      "Dispatcharr rechazó el inicio de sesión (HTTP {code}).",
  "Your password works, but your server refused to hand over your API key (HTTP {code}). Paste your API key instead.":
      "Tu contraseña funciona, pero tu servidor se negó a dar tu clave API (HTTP {code}). Pega tu clave API.",
  // Tuliprox (2026-11-19)
  "Tuliprox refused the saved sign-in. Sign in again.":
      "Tuliprox rechazó el inicio de sesión guardado. Vuelve a iniciar sesión.",
  "Tuliprox doesn't answer right now.": "Tuliprox no responde en este momento.",
  "This login can't see the server's streams. Sign in with an admin login to list a channel's sources.":
      "Este inicio de sesión no ve las transmisiones del servidor. Inicia sesión con una cuenta de administrador para ver las fuentes de un canal.",
  "Enter the Web UI address, your user name and password.":
      "Escribe la dirección de la interfaz web, tu usuario y tu contraseña.",
  "Couldn't find a Tuliprox Web UI at that address. Add its path, for example /admin.":
      "No hay una interfaz web de Tuliprox en esa dirección. Añade su ruta, por ejemplo /admin.",
  "Tuliprox refused the sign-in (HTTP {code}).":
      "Tuliprox rechazó el inicio de sesión (HTTP {code}).",
  "Watching now: {n}": "Viendo ahora: {n}",
  "Provider connections in use": "Conexiones de proveedor en uso",
  "In the player, Sources lists the providers Tuliprox merged into the channel and the one on air. Picking one switches the stream on the server, for everyone watching that channel.":
      "En el reproductor, Fuentes muestra los proveedores que Tuliprox unió en el canal y el que está al aire. Elegir uno cambia la transmisión en el servidor, para todos los que ven ese canal.",
  "Tuliprox can merge the same channel from several providers into one and switch between them on the server. Sign in with your Tuliprox Web UI login to see and switch those sources from the player's Sources.":
      "Tuliprox puede unir el mismo canal de varios proveedores en uno y cambiar entre ellos en el servidor. Inicia sesión con tu cuenta de la interfaz web de Tuliprox para ver y cambiar esas fuentes desde Fuentes en el reproductor.",
  "Web UI address": "Dirección de la interfaz web",
  "Your password is only sent to your server, once. VesperTV keeps a sign-in token, not the password.":
      "Tu contraseña solo se envía a tu servidor, una vez. VesperTV guarda un token de sesión, no la contraseña.",
  "Changing source to {stream}…": "Cambiando la fuente a {stream}…",
  "Source changed to {stream}.": "Fuente cambiada: {stream}.",
  "Source {n}": "Fuente {n}",
  "Not working right now": "No funciona ahora mismo",
  "Someone else is watching this channel on the server, so its source can't be switched just for you.":
      "Otra persona está viendo este canal en el servidor, así que su fuente no se puede cambiar solo para ti.",
  "Tuliprox is already switching. Try again in a moment.":
      "Tuliprox ya está cambiando. Vuelve a intentarlo en un momento.",
  "Wait a moment before switching again.":
      "Espera un momento antes de volver a cambiar.",
  "That source didn't start. Still on the one before.":
      "Esa fuente no arrancó. Sigue la anterior.",
  "Tuliprox couldn't start this channel from any of its sources. Try again later, or pick another channel.":
      "Tuliprox no pudo iniciar este canal desde ninguna de sus fuentes. Inténtalo más tarde o elige otro canal.",
  "Your account is already watching on all the screens it allows. Stop one of them, or wait a moment and try again.":
      "Tu cuenta ya se está viendo en todas las pantallas que permite. Detén una de ellas o espera un momento y vuelve a intentarlo.",
  "All of the server's provider connections are in use. Try again later, or watch a channel that's already playing.":
      "Todas las conexiones del proveedor del servidor están en uso. Inténtalo más tarde o mira un canal que ya se esté reproduciendo.",
  "A stream or recording with a higher priority took this connection.":
      "Una emisión o grabación con mayor prioridad ocupó esta conexión.",
  "Your account on this server has expired.":
      "Tu cuenta en este servidor ha caducado.",
  "The server is still setting up this account. Try again in a few minutes.":
      "El servidor todavía está configurando esta cuenta. Inténtalo de nuevo en unos minutos.",
  "The stream session ended. Start the channel again.":
      "La sesión de la emisión terminó. Vuelve a iniciar el canal.",
  "This source is in maintenance. Try again later.":
      "Esta fuente está en mantenimiento. Inténtalo más tarde.",
  "Playing now on the server, ready to join (in Sources): {channels}":
      "En reproducción en el servidor, listos para unirse (en Fuentes): {channels}",
  "Playing now on the server": "En reproducción en el servidor",
  "Tuliprox didn't switch the source.": "Tuliprox no cambió la fuente.",
  "Switch a channel's providers from the player's Sources":
      "Cambia los proveedores de un canal desde Fuentes en el reproductor",
  "Add a playlist from this server": "Añadir una lista de este servidor",
  "Use an existing user": "Usar un usuario existente",
  "Pick a user, then type its password":
      "Elige un usuario y escribe su contraseña",
  "Create a user for this TV": "Crear un usuario para este televisor",
  "A new user with 1 connection and a password VesperTV picks":
      "Un usuario nuevo con 1 conexión y una contraseña que elige VesperTV",
  "This login can't manage the server's users.":
      "Este inicio de sesión no puede gestionar los usuarios del servidor.",
  "Pick a user": "Elige un usuario",
  "Which playlist?": "¿Qué lista?",
  "Create {user} on {playlist}?": "¿Crear {user} en {playlist}?",
  "1 connection, a password VesperTV picks. You can delete the user in the Tuliprox Web UI.":
      "1 conexión, una contraseña que elige VesperTV. Puedes borrar el usuario en la interfaz web de Tuliprox.",
  "Tuliprox didn't create the user (HTTP {code}).":
      "Tuliprox no creó el usuario (HTTP {code}).",
  "Tuliprox's first": "Primero Tuliprox",
  "Only Tuliprox's": "Solo Tuliprox",
  "The channel and the providers Tuliprox merged into it":
      "El canal y los proveedores que Tuliprox unió en él",
  "Quality copies, fallbacks and other playlists, as without Tuliprox":
      "Copias de calidad, respaldos y otras listas, como sin Tuliprox",
  "Which streams Sources lists for a Tuliprox channel":
      "Qué transmisiones muestra Fuentes para un canal de Tuliprox",
  // TV launcher "Live now in Sports" row (2026-11-21).
  "Live games on the TV home screen":
      "Partidos en directo en la pantalla de inicio de la TV",
  "Live now in Sports": "En directo en Deportes",
  "A \"Live now in Sports\" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game's channel.":
      "Una fila «En directo en Deportes» con los partidos en curso de tus ligas de Sports Trak que emite uno de tus canales. Una tarjeta reproduce el canal del partido.",
  // Update channel (2026-11-21).
  "Test build {version} is available": "Versión de prueba {version} disponible",
  "Update channel": "Canal de actualizaciones",
  "Stable": "Estable",
  "Test builds": "Versiones de prueba",
  "One tested update a week.": "Una actualización probada por semana.",
  "Fixes as soon as they are made, before the weekly update. A test build can have new bugs: send a log if something breaks.":
      "Las correcciones en cuanto están listas, antes de la actualización semanal. Una versión de prueba puede tener errores nuevos: envía un registro si algo falla.",
  "Player": "Reproductor",
  "Player bar transparency": "Transparencia de la barra del reproductor",
  "Options row transparency": "Transparencia de la fila de opciones",
  "The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear.":
      "La barra de información del canal abajo y la barra de películas / episodios. 0 % es opaco, 15 % como antes, 100 % es transparente.",
  "The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear.":
      "La fila de botones que se abre con Abajo (Canales, Subtítulos, Multivista...). 0 % es opaco, 15 % como antes, 100 % es transparente.",
  // Silo connector (2026-11-21).
  "Connect a media server": "Conectar un servidor multimedia",
  "Jellyfin, Emby or Plex": "Jellyfin, Emby o Plex",
  "Connect Silo": "Conectar Silo",
  "Sign in with a code on this screen, then pick a profile":
      "Inicia sesión con un código en esta pantalla y elige un perfil",
  "Sign in to your Silo server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server.":
      "Inicia sesión en tu servidor Silo: sus bibliotecas de películas y series aparecen en el Media Hub. Los archivos se reproducen tal como están guardados en el servidor.",
  "Couldn't find a Silo server at that address.":
      "No se encontró ningún servidor Silo en esa dirección.",
  "On your phone, scan the QR code, or open {url} and enter this code:":
      "En tu teléfono, escanea el código QR o abre {url} e introduce este código:",
  "Sign in with a password instead": "Iniciar sesión con una contraseña",
  "Sign in with a code instead": "Iniciar sesión con un código",
  "Sign-in was refused on the server.":
      "El servidor rechazó el inicio de sesión.",
  "Could not connect to Silo. Try again.":
      "No se pudo conectar con Silo. Inténtalo de nuevo.",
  "Too many tries. Try again in a few minutes.":
      "Demasiados intentos. Inténtalo de nuevo en unos minutos.",
  "Choose a profile": "Elige un perfil",
  "PIN for {name}": "PIN de {name}",
  "Wrong PIN.": "PIN incorrecto.",
  "Sign in": "Iniciar sesión",
  "The server sign-in has expired. Connect the server again in Settings.":
      "La sesión del servidor ha caducado. Vuelve a conectar el servidor en Ajustes.",
  "The server can't play this file: {reason}":
      "El servidor no puede reproducir este archivo: {reason}",
  "The server can't play this file right now.":
      "El servidor no puede reproducir este archivo ahora mismo.",
  // Apple TV touch surface (2026-11-21).
  "Touch surface": "Superficie táctil",
  "How lightly a swipe on the Siri Remote moves the selection. This device only.":
      "Con qué suavidad un deslizamiento en el Siri Remote mueve la selección. Solo este dispositivo.",
  "Less sensitive": "Menos sensible",
  "Very sensitive": "Muy sensible",
  // First launch > From another device (2026-11-22).
  "From another device": "Desde otro dispositivo",
  "Already use VesperTV on another device? Bring your playlists, favourites and settings here.":
      "¿Ya usas VesperTV en otro dispositivo? Trae aquí tus listas, favoritos y ajustes.",
  "Both devices stay up to date. On the other device: Settings > Backup & devices > Sync > Link a device, then enter its code here.":
      "Ambos dispositivos se mantienen al día. En el otro dispositivo: Ajustes > Copia y dispositivos > Sincronización > Vincular un dispositivo, y luego introduce su código aquí.",
  "Receive a transfer": "Recibir una transferencia",
  "Copies everything once. On the other device: Settings > Backup & devices > Transfer to another device > Send from this device.":
      "Copia todo una sola vez. En el otro dispositivo: Ajustes > Copia y dispositivos > Transferir a otro dispositivo > Enviar desde este dispositivo.",
  "Restore a backup": "Restaurar una copia de seguridad",
  "From a backup file VesperTV saved":
      "Desde un archivo de copia guardado por VesperTV",
  // Backup folder (iPhone / iPad) + iCloud backups (2026-11-22).
  "this Apple TV": "este Apple TV",
  "Sign in to iCloud in this device's Settings to keep backups in iCloud.":
      "Inicia sesión en iCloud en los Ajustes de este dispositivo para guardar copias en iCloud.",
  "iCloud is restricted on this device.":
      "iCloud está restringido en este dispositivo.",
  "iCloud backups aren't available in this build yet.":
      "Las copias en iCloud aún no están disponibles en esta versión.",
  "iCloud can't be reached right now. Try again later.":
      "No se puede conectar con iCloud ahora mismo. Inténtalo más tarde.",
  "Your iCloud storage is full.": "Tu almacenamiento de iCloud está lleno.",
  "Restore from iCloud": "Restaurar desde iCloud",
  "Backups your iPhone, iPad or Apple TV saved to iCloud with this Apple ID. Each device keeps its newest one there.":
      "Copias que tu iPhone, iPad o Apple TV guardó en iCloud con este Apple ID. Cada dispositivo conserva allí la más reciente.",
  "No backups in iCloud yet. On the other device: Settings > Backup & devices > Backup & restore > Also save to iCloud.":
      "Aún no hay copias en iCloud. En el otro dispositivo: Ajustes > Copia y dispositivos > Copia de seguridad y restauración > Guardar también en iCloud.",
  "Backup saved to {path}, but not to iCloud: {error}":
      "Copia guardada en {path}, pero no en iCloud: {error}",
  "Backup folder": "Carpeta de copias",
  "Backups now go to {name}.": "Las copias ahora van a {name}.",
  "On this device. Choose iCloud Drive, OneDrive or a network share in Files instead.":
      "En este dispositivo. Elige iCloud Drive, OneDrive o una carpeta de red en Archivos.",
  "Also save to iCloud": "Guardar también en iCloud",
  "Each backup also goes to your iCloud, so your other Apple devices (Apple TV too) can restore it. iCloud keeps the newest one from this device.":
      "Cada copia también va a tu iCloud, para que tus otros dispositivos Apple (Apple TV incluido) puedan restaurarla. iCloud conserva la más reciente de este dispositivo.",
  "From a backup your iPhone, iPad or Apple TV saved to iCloud":
      "Desde una copia que tu iPhone, iPad o Apple TV guardó en iCloud",
  "Switches the TV to the video's frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV's Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again.":
      "Cambia el televisor a la frecuencia de imagen del vídeo al empezar (50 Hz para canales británicos y europeos, 24 Hz para películas), para un movimiento fluido. Activa también Ajustar frecuencia de fotogramas en Ajustes > Vídeo y audio > Ajustar contenido del Apple TV (tvOS 17 o posterior). La pantalla se pone negra uno o dos segundos mientras cambia; los canales con la misma frecuencia no vuelven a cambiar.",
  "Frame rate": "Frecuencia de imagen",
  "Sound out": "Sonido de salida",
  "Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV's home screen when VesperTV is in its top row (Top Shelf).":
      "Seguir viendo, episodios nuevos, tu lista para ver y tus canales favoritos encima de la pantalla de inicio del Apple TV cuando VesperTV está en la fila superior (Top Shelf).",
  "Rename group": "Renombrar grupo",
  "You already have a group named {group}.":
      "Ya tienes un grupo llamado {group}.",
  "{group} now holds both groups. Hold OK on it > Use the provider's name to split them.":
      "{group} reúne ahora los dos grupos. Mantén OK en él > Usar el nombre del proveedor para separarlos.",
  "{group} is now called {name}.": "{group} ahora se llama {name}.",
  "I could not find the group \"{title}\".": "No encontré el grupo «{title}».",
  "An AI app wants to rename your group {group} to {name}.":
      "Una app de IA quiere renombrar tu grupo {group} a {name}.",
  "No profile": "Ningún perfil",
  "Every profile": "Todos los perfiles",
  "Only this profile ({name})": "Solo este perfil ({name})",
  "Which profiles get it?": "¿Qué perfiles lo tendrán?",
  "Only this profile": "Solo este perfil",
  "This profile": "Este perfil",
  "Already added, now also on for the profiles you picked: {names}":
      "Ya añadidos, ahora también activados para los perfiles elegidos: {names}",
  "Added, off for this profile": "Añadido, desactivado en este perfil",
  "{name} was already added for other profiles. It is on for the profiles you picked now.":
      "{name} ya estaba añadido para otros perfiles. Ahora está activado para los perfiles elegidos.",
  "Always hidden on a Kids profile": "Siempre oculto en un perfil infantil",
  "Groups named XXX, Adult, Porn or 18+ are always hidden on a Kids profile.":
      "Los grupos llamados XXX, Adult, Porn o 18+ siempre están ocultos en un perfil infantil.",
  "Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player's game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs.":
      "Desactivado, apaga todas las funciones de deportes en este dispositivo: la pestaña, el Modo Deportes, los partidos en Inicio y en la pantalla de inicio de la TV, las alertas de goles, los recordatorios de partidos y las pestañas de partido del reproductor. Tus ligas, equipos y elecciones se conservan. Para ocultar solo la pestaña, usa Ajustes > Interfaz > Pestañas.",
  "Allow {app} to install apps on the next screen, then come back and press this again.":
      "Permite que {app} instale aplicaciones en la siguiente pantalla, luego vuelve y pulsa aquí otra vez.",
  "Downloading…": "Descargando…",
  "A recording on the Tuliprox server failed.":
      "Falló una grabación en el servidor Tuliprox.",
  "A recording on the Tuliprox server is ready.":
      "Una grabación en el servidor Tuliprox está lista.",
  "Another device on your account took over this stream.":
      "Otro dispositivo de tu cuenta tomó esta transmisión.",
  "Channel {id}": "Canal {id}",
  "Delete from the server": "Eliminar del servidor",
  "Every {day} at {time}": "Cada {day} a las {time}",
  "Not working right now · tried again in {n} s":
      "No funciona ahora · nuevo intento en {n} s",
  "On the Tuliprox server": "En el servidor Tuliprox",
  "On the Tuliprox server ({server})": "En el servidor Tuliprox ({server})",
  "On your own connection now. Pick a source in Sources to switch just for you.":
      "Ahora estás en tu propia conexión. Elige una fuente en Fuentes para cambiar solo para ti.",
  "Only a .ts stream can get its own connection. This one plays as HLS.":
      "Solo una transmisión .ts puede tener su propia conexión. Esta se reproduce como HLS.",
  "Record on the server": "Grabar en el servidor",
  "Record weekly on the server": "Grabar cada semana en el servidor",
  "Recording is switched off on this server.":
      "La grabación está desactivada en este servidor.",
  "Someone else is watching this channel on the server. Pick \"Your own connection\" in Sources first, then the source.":
      "Otra persona está viendo este canal en el servidor. Elige primero «Tu propia conexión» en Fuentes y luego la fuente.",
  "Stop it and cancel the ones coming up": "Detenerla y cancelar las próximas",
  "Stop weekly recording": "Detener la grabación semanal",
  "Stopping": "Deteniendo",
  "The server didn't take the recording.":
      "El servidor no aceptó la grabación.",
  "The server is already recording as many shows as you are allowed at that time.":
      "El servidor ya está grabando tantos programas como tienes permitido a esa hora.",
  "The server is already recording this show.":
      "El servidor ya está grabando este programa.",
  "The server records {title} every week.":
      "El servidor grabará {title} cada semana.",
  "The server records {title}.": "El servidor grabará {title}.",
  "The server's disk is full.": "El disco del servidor está lleno.",
  "This Tuliprox version can only record weekly. A one-time recording needs a newer Tuliprox.":
      "Esta versión de Tuliprox solo graba cada semana. Una grabación única necesita un Tuliprox más reciente.",
  "This account may not record on the server.":
      "Esta cuenta no puede grabar en el servidor.",
  "This show has already ended or has no times in the guide.":
      "Este programa ya terminó o no tiene horario en la guía.",
  "Tuliprox couldn't give this channel its own connection.":
      "Tuliprox no pudo darle a este canal su propia conexión.",
  "Tuliprox moved this channel to another of its sources.":
      "Tuliprox pasó este canal a otra de sus fuentes.",
  "Tuliprox records it, even with this box off.":
      "Tuliprox lo graba, incluso con este aparato apagado.",
  "Unstable": "Inestable",
  "Uses one more provider connection": "Usa una conexión más del proveedor",
  "Waiting for a connection": "Esperando una conexión",
  "Weekly": "Cada semana",
  "You have as many weekly recordings on the server as you are allowed.":
      "Ya tienes tantas grabaciones semanales en el servidor como se permite.",
  "You're the only one watching it on the server: pick the source you want directly.":
      "Solo tú lo ves en el servidor: elige directamente la fuente que quieras.",
  "Your own connection": "Tu propia conexión",
  "Your recording space on the server is full.":
      "Tu espacio de grabación en el servidor está lleno.",
  "{n} % reliable": "{n} % fiable",
  "{title} · every {day} at {time}": "{title} · cada {day} a las {time}",
  "{used} of {cap} used on the server": "{used} de {cap} usados en el servidor",
  "{used} used on the server": "{used} usados en el servidor",
  "Delete from the network folder": "Eliminar de la carpeta de red",
  "Gone for every device that uses this folder.":
      "Desaparece en todos los dispositivos que usan esta carpeta.",
  "Delete {title} from the network folder?":
      "¿Eliminar {title} de la carpeta de red?",
  "Keep it": "Conservarlo",
  "Deleted from the network folder.": "Eliminado de la carpeta de red.",
  "Couldn't delete it from the network folder.":
      "No se pudo eliminar de la carpeta de red.",
  // Hold OK on a group > Colour… (2026-11-25).
  "Orange": "Naranja",
  "Purple": "Morado",
  "Pink": "Rosa",
  "No colour": "Sin color",
  "Colour…": "Color…",
  "Group colour": "Color del grupo",
  // Sports Trak > Find games in hidden groups (2026-11-25).
  "Find games in hidden groups": "Buscar partidos en grupos ocultos",
  "Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.":
      "Los canales de los partidos también pueden venir de los grupos en directo que ocultaste: un grupo oculto para ordenar la TV sigue llevando sus partidos. Los canales ocultados uno a uno quedan fuera. Nunca en un perfil Infantil. Guardado para este espectador.",
  // Settings > Appearance > Column lines (2026-11-25).
  "White": "Blanco",
  "Column lines": "Líneas de las columnas",
  // Column lines > Transparent (2026-11-29).
  "Transparent": "Transparente",
  "The colour of the lines between the columns and in the guide. Just for this profile.":
      "El color de las líneas entre las columnas y en la guía. Solo para este perfil.",
  // Settings > Appearance > Guide text (2026-12-11).
  "Guide text": "Texto de la guía",
  "Theme match": "Igual que el tema",
  "The colour of the programme titles and channel names in the Timeline guide. Just for this profile.":
      "El color de los títulos de los programas y los nombres de los canales en la guía Timeline. Solo para este perfil.",
  // Settings > Appearance > Now playing tag (2026-12-11).
  "Now playing tag": "Etiqueta «Reproduciendo ahora»",
  "The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.":
      "El color de la etiqueta «Reproduciendo ahora» en el programa del canal que se está viendo, en la guía Timeline. Solo para este perfil.",
  "Back {seconds} s": "Atrás {seconds} s",
  "Ahead {seconds} s": "Adelante {seconds} s",
  "◀ Rewind": "◀ Retroceder",
  "Skip buttons": "Botones de salto",
  // Player > Speed (movies, episodes, recordings, catch-up).
  "Speed": "Velocidad",
  "Playback speed": "Velocidad de reproducción",
  "Surround passthrough sends this sound to your receiver as it is, so the speed can't change. Turn it off in Settings > Playback to change speed.": "El paso directo envolvente envía este sonido tal cual a tu receptor, así que la velocidad no puede cambiar. Desactívalo en Ajustes > Reproducción para cambiar la velocidad.",
  "How far one press of the back / ahead buttons and the remote's Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.":
      "Cuánto salta una pulsación de los botones atrás / adelante y de Retroceder / Avanzar del control remoto, en películas, episodios, catch-up y TV en vivo en pausa. Mantenerlos pulsados salta cada vez más.",
  "Pause & rewind live TV": "Pausar y retroceder la TV en vivo",
  "Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don't have it. Applies from the next channel.":
      "Los canales en vivo guardan sus últimos minutos en este dispositivo mientras miras, con la misma conexión: Pausa detiene la imagen, no la transmisión, y Reproducir sigue donde pausaste. Los botones atrás / adelante y Retroceder se mueven dentro (una repetición), EN VIVO salta al presente. Usa almacenamiento mientras miras (unos 2 GB por 30 minutos de un canal HD, se borra al cambiar de canal); con poco espacio libre guarda unos 30 segundos en memoria. Los canales en formato HLS (.m3u8) no lo tienen. Se aplica desde el próximo canal.",
  "The update to {version} didn't install: this device still has the version above. Try again; if it fails again, free some storage or install it with the Downloader app.":
      "La actualización {version} no se instaló: este dispositivo sigue con la versión de arriba. Inténtalo de nuevo; si vuelve a fallar, libera espacio o instálala con la app Downloader.",
  "Episodes": "Episodios",
  "Up/Down: browse · Left/Right: season · OK: play · Back: close":
      "Arriba/Abajo: explorar · Izquierda/Derecha: temporada · OK: reproducir · Atrás: cerrar",
  "Up/Down: browse · OK: play · Back: close":
      "Arriba/Abajo: explorar · OK: reproducir · Atrás: cerrar",
  "Select more groups…": "Seleccionar más grupos…",
  "Colour for {count} groups": "Color para {count} grupos",
  "Choose a colour ({count})": "Elegir un color ({count})",
  "OK: tick · Back: cancel · Right: choose the colour":
      "OK: marcar · Atrás: cancelar · Derecha: elegir el color",
  "My groups": "Mis grupos",
  "Skip": "Salto",

  // Media Hub: a source that found torrent links only (no debrid service).

  // Trailers: YouTube's bot check refused this connection (a VPN).

  // Live group styles + the Favourites / History / Catch-up hold menu (2026-11-26).
  "Live styles…": "Estilos animados…",
  "Live styles": "Estilos animados",
  "Live style for {count} groups": "Estilo animado para {count} grupos",
  "Getting live styles…": "Obteniendo estilos animados…",
  "Couldn't get the live styles. Check the connection and try again.":
      "No se pudieron obtener los estilos animados. Revisa la conexión e inténtalo de nuevo.",
  "Seasonal": "De temporada",
  "Fun": "Divertidos",
  "Clear favourites…": "Vaciar favoritos…",
  "Delete watched history…": "Borrar historial…",

  // Your live styles (import your own, 2026-11-27).
  "Your live styles": "Tus estilos animados",
  "Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….":
      "Fondos animados para los grupos hechos por ti: añádelos con un enlace o desde el teléfono y elígelos en Color… > Estilos animados….",
  "Scan this code with your phone camera and paste a link to your style file, or the style itself — it appears here for you to check and import.":
      "Escanea este código con la cámara del teléfono y pega el enlace de tu archivo de estilo, o el propio estilo; aparecerá aquí para que lo revises e importes.",
  "1 style imported. Hold OK on a group > Colour… > Live styles… to use it.":
      "1 estilo importado. Mantén OK en un grupo > Color… > Estilos animados… para usarlo.",
  "{n} styles imported. Hold OK on a group > Colour… > Live styles… to use them.":
      "{n} estilos importados. Mantén OK en un grupo > Color… > Estilos animados… para usarlos.",
  "{n} left out: nothing this version can draw.":
      "{n} descartado(s): nada que esta versión pueda dibujar.",
  "Could not download the style file ({error}).":
      "No se pudo descargar el archivo de estilo ({error}).",
  "This is too big for a style file.":
      "Es demasiado grande para un archivo de estilo.",
  "No style in it can be drawn: check the shapes and motions it uses.":
      "No hay ningún estilo que se pueda dibujar: revisa las formas y los movimientos que usa.",
  "This is not a live style. Paste a link to a style file or the style itself.":
      "Esto no es un estilo animado. Pega el enlace de un archivo de estilo o el propio estilo.",
  "It came from a link with {n} styles: they all go (the link would bring it back).":
      "Viene de un enlace con {n} estilos: se quitan todos (el enlace lo volvería a traer).",
  "Make your own moving backgrounds for groups and bring them in here: a link to a style file, or the style itself.":
      "Crea tus propios fondos animados para los grupos y añádelos aquí: el enlace de un archivo de estilo, o el propio estilo.",
  "How to make one, with a starter file: {address}. An AI app connected to VesperTV can also make one for you.":
      "Cómo hacer uno, con un archivo de inicio: {address}. Una app de IA conectada a VesperTV también puede hacerlo por ti.",
  "Link or style": "Enlace o estilo",
  "No styles of your own yet.": "Todavía no tienes estilos propios.",
  "Your styles": "Tus estilos",
  "OK on a style removes it.": "OK en un estilo lo elimina.",
  "Your own styles…": "Tus propios estilos…",
  // Trakt & Simkl: an account per profile; the phone's Connect window.
  "Connected as {name} ({profiles}) — press OK for options":
      "Conectado como {name} ({profiles}) — pulsa OK para ver opciones",
  "Each profile can have its own account: connect it while that profile is in use.":
      "Cada perfil puede tener su propia cuenta: conéctala mientras ese perfil está en uso.",
  "Use {name} ({profiles})": "Usar {name} ({profiles})",
  "Sign in with another account": "Iniciar sesión con otra cuenta",
  "Profiles: {profiles}": "Perfiles: {profiles}",
  "Use another account on this profile": "Usar otra cuenta en este perfil",
  "Every profile that uses it is disconnected: {profiles}.":
      "Se desconectan todos los perfiles que la usan: {profiles}.",
  "Copied":
      "Copiado",
  "Copy code":
      "Copiar código",
  "Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.":
      "Todavía no hay nada en el servidor Tuliprox. Mantén OK en un canal en directo y elige Grabar en el servidor.",
  // Pause & rewind live TV on computers / iPhone / Apple TV (mpv).
  "Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.":
      "Los canales en vivo guardan sus últimos minutos en este dispositivo mientras miras en pantalla completa, con la misma conexión: Pausa detiene la imagen, no la transmisión, y Reproducir sigue donde pausaste. Los botones atrás / adelante se mueven dentro, EN VIVO salta al presente; con un control remoto, Arriba desde los botones llega a la línea de tiempo (Izquierda / Derecha, luego OK). Usa almacenamiento mientras miras: la copia crece mientras el canal se reproduce (unos 3 GB por hora en un canal HD) hasta {gb} GB en este dispositivo; luego el canal vuelve a abrirse en vivo un momento. Se borra al cambiar de canal o al detener. Se aplica desde el próximo canal.",

  // Multiview presets (2026-11-28).
  "Presets": "Preajustes",
  "Multiview presets": "Preajustes de Multivista",
  "Save these screens as a preset": "Guardar estas pantallas como preajuste",
  "No presets yet. Save the screens on show to bring them back in one step.":
      "Aún no hay preajustes. Guarda las pantallas visibles para recuperarlas en un paso.",
  "Hold a preset to rename, replace or delete it":
      "Mantén pulsado un preajuste para renombrarlo, reemplazarlo o eliminarlo",
  "Replace with these screens": "Reemplazar con estas pantallas",
  "Rename preset": "Renombrar preajuste",
  "Preset name": "Nombre del preajuste",
  "Saved as a preset: {name}": "Guardado como preajuste: {name}",
  "Replace which preset?": "¿Qué preajuste reemplazar?",
  "You can keep 5 presets. Pick the one these screens replace.":
      "Puedes guardar 5 preajustes. Elige el que reemplazarán estas pantallas.",
  "{n} of this preset's channels weren't found":
      "No se encontraron {n} canales de este preajuste",
  "This preset's channels weren't found":
      "No se encontraron los canales de este preajuste",
  "1 screen": "1 pantalla",
  "{n} screens": "{n} pantallas",
  // Search: one result per movie / show, its copies in "Choose a source".
  "Choose a source · {n} available":
      "Elegir una fuente · {n} disponibles",
  // Subtitle style (2026-11-29).
  "Subtitle style":
      "Estilo de subtítulos",
  "Subtitle background":
      "Fondo de subtítulos",
  "Subtitle colour":
      "Color de subtítulos",
  "Subtitle font":
      "Fuente de subtítulos",
  "Black box":
      "Caja negra",
  "Faded box":
      "Caja atenuada",
  "Outline only":
      "Solo contorno",
  "Shadow only":
      "Solo sombra",
  "Serif":
      "Con serifa",
  "Monospace":
      "Monoespaciada",
  "Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player's Subtitles menu.":
      "Subtítulos de texto y subtítulos ocultos, en este dispositivo. Los subtítulos de imagen (DVB, PGS) mantienen su propio aspecto. También en el menú Subtítulos del reproductor.",
  // Media Hub: Search again (Discord, 2026-11-27).
  "Search again":
      "Buscar de nuevo",
  "Slow add-ons often answer the second time.":
      "Los complementos lentos suelen responder la segunda vez.",
  "OK: search again · Back: close":
      "OK: buscar de nuevo · Atrás: cerrar",
  // Open by itself (Settings > Startup, 2026-11-27).
  "Open by itself":
      "Abrir automáticamente",
  "Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.":
      "Abre {app} cuando se enciende el equipo, o también cuando sale del reposo. Se abre como siempre: Abrir en y Reanudar el último canal deciden dónde.",
  "When the box starts":
      "Al encender el equipo",
  "After a restart or a power cut.":
      "Tras un reinicio o un corte de luz.",
  "When the box starts or wakes up":
      "Al encender o salir del reposo",
  "Waking up needs the free remote buttons add-on.":
      "Salir del reposo necesita el complemento gratuito de los botones del mando.",
  "Done: {app} opens by itself when the box starts or wakes up.":
      "Listo: {app} se abre solo al encender el equipo o al salir del reposo.",
  "Done: {app} opens by itself when the box starts.":
      "Listo: {app} se abre solo al encender el equipo.",
  "Waking up needs the add-on":
      "Salir del reposo necesita el complemento",
  "Android doesn't tell a sleeping app that the box woke up. The free \"{name}\" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android's Accessibility settings.":
      "Android no avisa a una app dormida de que el equipo se ha despertado. El complemento gratuito «{name}» sí puede: abre {app} cuando el equipo se despierta o se enciende. Instálalo y actívalo en los ajustes de accesibilidad de Android.",
  "Install the add-on":
      "Instalar el complemento",
  "Update the add-on":
      "Actualizar el complemento",
  "This needs the newest \"{name}\" add-on: it opens {app} when the box wakes up or starts.":
      "Hace falta la última versión del complemento «{name}»: abre {app} cuando el equipo se despierta o se enciende.",
  "Turn on the add-on":
      "Activar el complemento",
  "Turn on \"{name}\" in Android's Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.":
      "Activa «{name}» en los ajustes de accesibilidad de Android. Si Android dice que es un ajuste restringido, permite primero los ajustes restringidos en su información de la app. Botones del mando tiene las dos cosas.",
  "Open Remote buttons":
      "Abrir Botones del mando",
  "Allow Display over other apps":
      "Permitir mostrar sobre otras aplicaciones",
  "To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.":
      "Para abrirse solo tras un reinicio, Android necesita que {app} pueda mostrarse sobre otras aplicaciones: actívalo para {app} en la pantalla siguiente. El complemento gratuito de los botones del mando puede abrirlo en su lugar.",
  "Open the setting":
      "Abrir el ajuste",
  "One more step":
      "Un paso más",
  "This box hides Android's Display over other apps page. The free \"{name}\" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.":
      "Este equipo oculta la página de Android «Mostrar sobre otras aplicaciones». El complemento gratuito «{name}» abre {app} en su lugar: Ajustes > Copia y dispositivos > Botones del mando.",
  // Settings > Sync > Devices on this sync (2026-11-29).
  "Devices on this sync":
      "Dispositivos de esta sincronización",
  "{used} of {max} places used. A device unused for 30 days frees its place on its own.":
      "{used} de {max} plazas en uso. Un dispositivo sin usar durante 30 días libera su plaza solo.",
  "Remove one to make room for this device.":
      "Quita uno para hacer sitio a este dispositivo.",
  "A device without a name":
      "Un dispositivo sin nombre",
  "Its name shows once it has VesperTV 1.0.74 or newer.":
      "Su nombre aparece cuando tenga VesperTV 1.0.74 o posterior.",
  "Remove {name}":
      "Quitar {name}",
  "It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.":
      "Deja de sincronizar y su plaza queda libre. Lo que tiene se queda en él. Para sincronizarlo de nuevo, vincúlalo con un código nuevo.",
  "Another device removed this one from the sync. Link it again to sync.":
      "Otro dispositivo quitó este de la sincronización. Vincúlalo de nuevo para sincronizar.",
  "Last synced: {time}":
      "Última sincronización: {time}",
  // Settings > Appearance > Look > Main tabs (2026-11-29).
  "Main tabs":
      "Pestañas principales",
  "Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile.":
      "Dónde están las pestañas principales: la columna de la izquierda o una píldora arriba (Ajustes, Act. contenido, Vesper AI y Salir están en su Más). La píldora puede quedarse visible o esconderse mientras navegas: Arriba la trae de vuelta. Solo para este perfil.",
  "Left column":
      "Columna izquierda",
  "Top pill":
      "Píldora arriba",
  "Top pill, slides away":
      "Píldora arriba, se esconde",
  // Group Management > Use your phone.
  "Use your phone":
      "Usar tu teléfono",
  "Sort the groups on your phone":
      "Ordenar los grupos en tu teléfono",
  "Choose on your phone":
      "Elegir en tu teléfono",
  "Scan the code with your phone: the playlist editor opens on these groups (Live TV, Movies and TV Shows at the top). Hide, show and move them, then press Save groups there: they change here at once.":
      "Escanea el código con tu teléfono: el editor de listas se abre en estos grupos (Live TV, Movies y TV Shows arriba). Ocúltalos, muéstralos y muévelos, y pulsa Save groups: cambian aquí al instante.",
  "When you are done, press Confirm here to save the playlist and download the groups you kept.":
      "Cuando termines, pulsa Confirmar aquí para guardar la lista y descargar los grupos que hayas dejado.",
  "Same Wi-Fi or network as this device. The phone stays connected until you leave Group Management.":
      "La misma Wi-Fi o red que este dispositivo. El teléfono sigue conectado hasta que salgas de Gestión de grupos.",
  // Settings > Faster downloads: any file that comes in slower than it plays (2026-11-29).
  "Unlimited": "Ilimitadas",
  "Faster downloads: Media Hub":
      "Descargas más rápidas: Media Hub",
  "Movies and episodes from your Media Hub sources load over up to 3 connections at once when one connection is slower than they play, so a slow server doesn't freeze the picture.":
      "Las películas y los episodios de tus fuentes de Media Hub se cargan con hasta 3 conexiones a la vez cuando una sola es más lenta que la reproducción, para que un servidor lento no congele la imagen.",
  "Your provider allows 1 connection. A second one would cut the movie, so this stays off.":
      "Tu proveedor permite 1 conexión. Una segunda cortaría la película, así que esto sigue desactivado.",
  "A heavy movie can take up to {n} of your provider's connections at once. If someone else uses the same account, a stream can be cut.":
      "Una película pesada puede ocupar hasta {n} de las conexiones de tu proveedor a la vez. Si otra persona usa la misma cuenta, puede cortarse un stream.",
  "VesperTV can't see how many connections your provider allows. Only turn it on if it allows more than one.":
      "VesperTV no puede ver cuántas conexiones permite tu proveedor. Actívalo solo si permite más de una.",
  "Stays on 1 connection: {names}.":
      "Sigue con 1 conexión: {names}.",
  "Off for {names}: 1 connection":
      "Desactivado para {names}: 1 conexión",
  "Faster downloads: IPTV":
      "Descargas más rápidas: IPTV",
  "Big movies and episodes from your playlists load over up to 3 connections at once. Only turn it on if your provider allows more than one connection: with one, it cuts the movie.":
      "Las películas y los episodios grandes de tus listas se cargan con hasta 3 conexiones a la vez. Actívalo solo si tu proveedor permite más de una conexión: con una sola, corta la película.",
  // Data pool overlay (Settings > Advanced).
  "Data pool overlay":
      "Superposición del Data pool",
  "Download speed and stream numbers in a corner":
      "Velocidad de descarga y datos del stream en una esquina",
  "Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.":
      "Mantiene las líneas que marques abajo en una esquina del reproductor mientras se reproduce un canal, una película o un episodio: la velocidad real a la que tu proveedor envía el stream, lo que necesita el stream, los datos usados y el búfer. Cuando la velocidad de descarga se queda por debajo de lo que necesita el stream, se pone ámbar: el proveedor o la conexión es demasiado lento para ese stream y se detendrá para cargar.",
  "Overlay corner":
      "Esquina de la superposición",
  "Top left":
      "Arriba a la izquierda",
  "Top right":
      "Arriba a la derecha",
  "Bottom left":
      "Abajo a la izquierda",
  "Bottom right":
      "Abajo a la derecha",
  "Overlay transparency":
      "Transparencia de la superposición",
  "How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.":
      "Cuánto de la imagen se ve a través del fondo de la superposición. 100 %: solo el texto, con sombra.",
  "Download speed":
      "Velocidad de descarga",
  "How fast the provider sends it (last 5 s)":
      "A qué velocidad lo envía el proveedor (últimos 5 s)",
  "Bitrate":
      "Tasa de bits",
  "The bitrate the stream plays at":
      "La tasa de bits a la que se reproduce el stream",
  "Data used":
      "Datos usados",
  "Downloaded since the stream started":
      "Descargado desde que empezó el stream",
  "Seconds of video ready ahead":
      "Segundos de vídeo listos por delante",
  "Resolution, frame rate and codec":
      "Resolución, fotogramas por segundo y códec",
  "Codec and channels":
      "Códec y canales",
  "Frames the device could not show in time":
      "Fotogramas que el dispositivo no pudo mostrar a tiempo",
  "Reconnects":
      "Reconexiones",
  "Dropped connections the player opened again":
      "Conexiones caídas que el reproductor volvió a abrir",
  "A line of the Data pool overlay.":
      "Una línea de la superposición del Data pool.",
  "{count} connections":
      "{count} conexiones",
  "buffer full":
      "búfer lleno",
  "(file average)":
      "(media del archivo)",
  "(declared)":
      "(declarado)",
  // Data pool overlay: the player's button + size.
  "Hide overlay":
      "Ocultar superposición",
  "Show overlay":
      "Mostrar superposición",
  "While it is on, the player has a Hide overlay / Show overlay button.":
      "Mientras está activada, el reproductor tiene un botón Ocultar / Mostrar superposición.",
  "Overlay size":
      "Tamaño de la superposición",
  "How big the overlay's text is: 100 % is the usual size.":
      "El tamaño del texto de la superposición: 100 % es el tamaño habitual.",
  "Show / hide the Data pool overlay":
      "Mostrar / ocultar la superposición del Data pool",
  // Media Hub > Movies > What's New (digital releases).
  "Movies out on digital in the last 30 days":
      "Películas estrenadas en digital en los últimos 30 días",
  // What's New spotlight (Media Hub / Home).
  "TV Show":
      "Serie",
  "New series":
      "Serie nueva",
  "New season {n}":
      "Nueva temporada {n}",
  "More info":
      "Más info",
  "What's New on Home":
      "Novedades en Inicio",
  "A slideshow of new movies and shows":
      "Una presentación de películas y series nuevas",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons.":
      "La presentación de Novedades del Media Hub arriba en Inicio: películas recién estrenadas en digital (alquiler, compra o streaming) y series con nueva temporada, las más vistas primero. Reproducir o Más info en cada una; se reproducen con tus complementos de streams del Media Hub.",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.":
      "La presentación de Novedades del Media Hub arriba en Inicio: películas recién estrenadas en digital (alquiler, compra o streaming) y series con nueva temporada, las más vistas primero. Reproducir o Más info en cada una; se reproducen desde tu propio servidor multimedia.",
  // Select… > Hide + the History group switch.
  "History group":
      "Grupo Historial",
  "The TV tab's History row (the channels you watched last). Each profile has its own.":
      "La fila Historial de la pestaña TV (los últimos canales que viste). Cada perfil tiene la suya.",
  "Hide History group":
      "Ocultar el grupo Historial",
  "Hide these channels":
      "Ocultar estos canales",
  "{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels":
      "{count} ocultos: los encontrarás en Ajustes > Gestor de listas > Canales ocultos",
  // Catch-up picked again in the guide: where it was left.
  "Resumed at {time}": "Se reanuda a las {time}",
  // Free guides by country (epgshare01).
  "Up to {count} extra guides per playlist.":
      "Hasta {count} guías adicionales por lista.",
  "Remove this guide from the playlist? The channels it filled go back to no guide.":
      "¿Quitar esta guía de la lista? Los canales que llenaba vuelven a quedarse sin guía.",
  "Free guides by country":
      "Guías gratuitas por país",
  "The list of free guides did not answer. Try again later.":
      "La lista de guías gratuitas no responde. Inténtalo más tarde.",
  "Reading the list of free guides…":
      "Leyendo la lista de guías gratuitas…",
  "Added":
      "Añadida",
  "{count} channels without a guide":
      "{count} canales sin guía",
  "Fill the channels that have no guide with free guides from {site}, a free site run on donations. VesperTV links your channels to their channels by name. A guide only fills the channels no earlier guide fills.":
      "Llena los canales sin guía con guías gratuitas de {site}, un sitio gratuito que vive de donaciones. VesperTV vincula tus canales con los suyos por el nombre. Una guía solo llena los canales que ninguna guía anterior llena.",
  "Add the ticked guides ({count})":
      "Añadir las guías marcadas ({count})",
  "Suggested for this playlist":
      "Sugeridas para esta lista",
  "Added to this playlist":
      "Añadidas a esta lista",
  "Networks and sports":
      "Cadenas y deportes",
  "Linking your channels…":
      "Vinculando tus canales…",
  "Loading the programmes…":
      "Cargando la programación…",
  "Downloading the guides…":
      "Descargando las guías…",
  "This can take a few minutes. You can leave this page: it carries on.":
      "Puede tardar unos minutos. Puedes salir de esta página: sigue en marcha.",
  "Adding the guides did not work: {error}":
      "No se pudieron añadir las guías: {error}",
  "No channel was linked: the names in these guides did not match your channels.":
      "No se vinculó ningún canal: los nombres de estas guías no coinciden con tus canales.",
  "{count} channels now have a guide.":
      "{count} canales ya tienen guía.",
  "{count} more might be a match: link them yourself in EPG Matching (the next tab).":
      "{count} más podrían coincidir: vincúlalos tú en Asoc. de guía (la pestaña siguiente).",
  "Not downloaded: {names}. They are tried again at the next guide update.":
      "No descargadas: {names}. Se intentará de nuevo en la próxima actualización de la guía.",
  "An AI app wants to add {count} free guides.":
      "Una app de IA quiere añadir {count} guías gratuitas.",
  "An AI app wants to remove {count} free guides.":
      "Una app de IA quiere quitar {count} guías gratuitas.",
  "Your provider refused this channel: too many connections on this account. Still trying to reconnect...":
      "Tu proveedor ha rechazado este canal: demasiadas conexiones en esta cuenta. Seguimos intentando reconectar...",
  "Your provider refused this channel (HTTP {code}). The account may be in use on another device, expired or blocked. Still trying to reconnect...":
      "Tu proveedor ha rechazado este canal (HTTP {code}). Puede que la cuenta esté en uso en otro dispositivo, caducada o bloqueada. Seguimos intentando reconectar...",
  "Your provider doesn't have this channel any more (HTTP {code}). Still trying to reconnect...":
      "Tu proveedor ya no tiene este canal (HTTP {code}). Seguimos intentando reconectar...",
  // Speed test (2026-11-30).
  "Speed test":
      "Prueba de velocidad",
  "How fast your internet and your provider are":
      "Qué tan rápidos son tu internet y tu proveedor",
  "Tests this device's internet, then your provider on one of your live channels. Whatever is playing stops during the test.":
      "Prueba el internet de este dispositivo y luego tu proveedor con uno de tus canales en directo. Lo que se esté reproduciendo se detiene durante la prueba.",
  "See how fast this device's internet is, and how fast your provider sends one of your channels.":
      "Mira qué tan rápido es el internet de este dispositivo y qué tan rápido te envía tu proveedor uno de tus canales.",
  "Whatever is playing stops during the test. The internet part uses Cloudflare's free speed test: about 10 seconds, up to 300 MB on a fast line.":
      "Lo que se esté reproduciendo se detiene durante la prueba. La parte de internet usa la prueba de velocidad gratuita de Cloudflare: unos 10 segundos, hasta 300 MB en una conexión rápida.",
  "Start the test":
      "Iniciar la prueba",
  "Test again":
      "Probar de nuevo",
  "Channel: {name}":
      "Canal: {name}",
  "Choose the channel to test":
      "Elige el canal que quieres probar",
  "Play a live channel once to test your provider too.":
      "Reproduce un canal en directo una vez para probar también tu proveedor.",
  "Testing the internet...":
      "Probando el internet...",
  "Testing {name}...":
      "Probando {name}...",
  "Internet":
      "Internet",
  "Ping {n} ms":
      "Ping {n} ms",
  "Enough for 4K":
      "Suficiente para 4K",
  "Enough for HD, not 4K":
      "Suficiente para HD, no para 4K",
  "Enough for SD only":
      "Suficiente solo para SD",
  "Too slow for most channels":
      "Demasiado lento para la mayoría de los canales",
  "Your provider":
      "Tu proveedor",
  "Keeps up: this channel comes in faster than it plays.":
      "Va al día: este canal llega más rápido de lo que se reproduce.",
  "Just keeps up: a busy moment could make it buffer.":
      "Va justo: un momento de mucha carga podría hacer que se detenga a cargar.",
  "Too slow: this channel comes in slower than it plays, so it will buffer.":
      "Demasiado lento: este canal llega más despacio de lo que se reproduce, así que se detendrá a cargar.",
  "Needs {need} Mbit/s, came in at {got} Mbit/s":
      "Necesita {need} Mbit/s, llegó a {got} Mbit/s",
  "Came in at {n} Mbit/s. VesperTV can't tell what this channel needs (not MPEG-TS or HLS).":
      "Llegó a {n} Mbit/s. VesperTV no puede saber lo que necesita este canal (no es MPEG-TS ni HLS).",
  "Started in {s} s":
      "Empezó en {s} s",
  "The provider refused the channel (HTTP {code}). If your subscription allows one connection, make sure nothing else is playing on it.":
      "El proveedor rechazó el canal (HTTP {code}). Si tu suscripción permite una sola conexión, asegúrate de que no se esté reproduciendo nada más con ella.",
  "The provider answered but sent no picture.":
      "El proveedor respondió pero no envió imagen.",
  "The provider didn't answer.":
      "El proveedor no respondió.",
  "Skipped: a recording is using your provider connection.":
      "Omitido: una grabación está usando la conexión de tu proveedor.",
  "Couldn't reach the speed test server. Check the internet connection.":
      "No se pudo contactar con el servidor de la prueba de velocidad. Comprueba la conexión a internet.",
  "All good: your internet and your provider keep up with this channel.":
      "Todo bien: tu internet y tu proveedor van al día con este canal.",
  "Your internet is fast enough: the slow part is your provider (or the way to its server).":
      "Tu internet es lo bastante rápido: lo lento es tu proveedor (o el camino hasta su servidor).",
  "Your internet is too slow for this channel.":
      "Tu internet es demasiado lento para este canal.",
  "Cloudflare's speed test is pausing this connection after too many tests. Try again in {n} min.":
      "La prueba de velocidad de Cloudflare está pausando esta conexión tras demasiadas pruebas. Inténtalo de nuevo en {n} min.",
  "Media Hub rows": "Filas del Media Hub",
  "Your categories": "Tus categorías",
  "No trailer found for this title.":
      "No se encontró ningún tráiler para este título.",
  "On digital {date}": "En digital desde el {date}",
  // What's New slideshow switch (Media Hub, phones too).
  "What's New slideshow":
      "Presentación de Novedades",
  "The slideshow of new movies and shows at the top of the Media Hub's Movies and TV Shows. Off: they open on their rows.":
      "La presentación de películas y series nuevas arriba en Películas y Series del Media Hub. Desactivada: se abren en sus filas.",
  // Sync on your own Tuliprox (Tuliprox 3.3.215+).
  "Couldn't reach your Tuliprox server ({host}). Check this device's internet connection and try again.":
      "No se pudo conectar con tu servidor Tuliprox ({host}). Comprueba la conexión a Internet de este dispositivo y vuelve a intentarlo.",
  "Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV's server, or ask the server's owner to turn it on again.":
      "Tu servidor Tuliprox ({host}) desactivó la sincronización de Vesper para este usuario de la lista. Devuelve la sincronización al servidor de VesperTV o pide al dueño del servidor que la vuelva a activar.",
  "Your Tuliprox server ({host}) refused the playlist's sign-in. Check the playlist's user name and password, or move the sync back to VesperTV's server.":
      "Tu servidor Tuliprox ({host}) rechazó el inicio de sesión de la lista. Comprueba el usuario y la contraseña de la lista, o devuelve la sincronización al servidor de VesperTV.",
  "Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV's server.":
      "Tu servidor Tuliprox ({host}) se quedó sin espacio para la sincronización. Libera espacio en él o devuelve la sincronización al servidor de VesperTV.",
  "Kept on VesperTV's server (up to {max} devices).":
      "Guardada en el servidor de VesperTV (hasta {max} dispositivos).",
  "Kept on your Tuliprox server ({host}), no device limit.":
      "Guardada en tu servidor Tuliprox ({host}), sin límite de dispositivos.",
  "Move the sync back to VesperTV's server":
      "Devolver la sincronización al servidor de VesperTV",
  "Move the sync to your Tuliprox server":
      "Mover la sincronización a tu servidor Tuliprox",
  "VesperTV's server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.":
      "El servidor de VesperTV admite hasta {max} dispositivos. Tus dispositivos se cambian en su próxima sincronización; a partir de {max}, un dispositivo deja de sincronizar hasta que se quite otro.",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can't read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they're updated.":
      "Tus dispositivos se cambian en su próxima sincronización, sin límite de dispositivos. Todo se sigue sincronizando: todas las listas, de Tuliprox o no. Tu Tuliprox ({host}) solo guarda los datos sellados: no puede leerlos. Los dispositivos con VesperTV 1.0.74 o anterior siguen en la copia antigua hasta que se actualicen.",
  "Where should the sync live?":
      "¿Dónde guardar la sincronización?",
  "Your Tuliprox server":
      "Tu servidor Tuliprox",
  "{host} · no device limit. It stores your data sealed: it can't read it.":
      "{host} · sin límite de dispositivos. Guarda tus datos sellados: no puede leerlos.",
  "VesperTV's server":
      "El servidor de VesperTV",
  "Up to {max} devices.":
      "Hasta {max} dispositivos.",
  "{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.":
      "{used} dispositivos en esta sincronización. Tu servidor Tuliprox no tiene límite de dispositivos. Un dispositivo sin usar durante 30 días sale solo.",
  // Network folder on Apple TV / iPhone (2026-12-01).
  "Watch what another device records or downloads to a shared folder":
      "Mira lo que otro dispositivo graba o descarga en una carpeta compartida",
  "No folder with that name in the shared folder":
      "No hay ninguna carpeta con ese nombre en la carpeta compartida",
  "This computer only accepts SMB 3, which VesperTV can't use on this device yet":
      "Este ordenador solo acepta SMB 3, que VesperTV aún no puede usar en este dispositivo",
  "Saved. Its videos show in Recordings.":
      "Guardado. Sus vídeos aparecen en Grabaciones.",
  "Watch what another VesperTV device (an Android box) records or downloads to a shared folder on a computer or NAS. Use the same folder, user name and password as on that device.":
      "Mira lo que otro dispositivo VesperTV (un aparato Android) graba o descarga en una carpeta compartida de un ordenador o NAS. Usa la misma carpeta, nombre de usuario y contraseña que en ese dispositivo.",
  "The user name and password stay on this device. The videos show in Recordings > On the network folder.":
      "El nombre de usuario y la contraseña se quedan en este dispositivo. Los vídeos aparecen en Grabaciones > En la carpeta de red.",
  "Folder inside it":
      "Carpeta dentro",

  // Media Hub usenet streams (UsenetStreams).
  // Data pool: Rebuffers (GitHub #32).
  "Rebuffers": "Paradas de búfer",
  "Times the picture stopped to buffer on this channel, and for how long":
      "Veces que la imagen se detuvo para cargar el búfer en este canal, y durante cuánto tiempo",
  "On this profile only ({name}). Each profile has its own switch; off on every profile frees the account's stream slot.":
      "Solo en este perfil ({name}). Cada perfil tiene su propio interruptor; desactivada en todos los perfiles, libera la conexión de la cuenta.",
  "This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.":
      "Esta lista está desactivada para este perfil: actívala en Ajustes > Gestor de listas para ver.",
  // Settings > Appearance > Live TV > Your provider's channel numbers.
  "Your provider's channel numbers": "Números de canal de tu proveedor",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote's number keys to change channel. A playlist without numbers counts its rows.":
      "Los números que tu proveedor o servidor (como Tuliprox o Dispatcharr) da a sus canales, o los tuyos desde el Editor de listas, en la guía. Escribe uno con las teclas numéricas del mando para cambiar de canal. Una lista sin números cuenta sus filas.",
  "No channel {n}": "No hay canal {n}",
  // Catch-up group: the day button beside the guide's search button.
  "Go to a day": "Ir a un día",
  "{day}: pick a time": "{day}: elige una hora",
  // Radio screen (a channel with sound and no picture).
  "Radio": "Radio",
  // Sync on a Dispatcharr (2026-12-02).
  "Couldn't reach your Dispatcharr server ({host}). Check this device's internet connection and try again.":
      "No se pudo conectar con tu servidor Dispatcharr ({host}). Comprueba la conexión a Internet de este dispositivo y vuelve a intentarlo.",
  "Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV's server.":
      "Tu servidor Dispatcharr ({host}) no tiene almacenamiento de datos de aplicaciones: necesita Dispatcharr 0.33 o más reciente. Actualiza Dispatcharr o mantén la sincronización en el servidor de VesperTV.",
  "Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV's server, then move it to Dispatcharr again.":
      "Tu servidor Dispatcharr ({host}) rechazó el inicio de sesión que VesperTV guarda para la sincronización. Devuelve la sincronización al servidor de VesperTV y luego vuelve a moverla a Dispatcharr.",
  "Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app's data in Dispatcharr (Users, App Data), or keep the sync on VesperTV's server.":
      "Tu usuario de Dispatcharr en {host} no tiene espacio para datos de aplicaciones ({size} necesarios, {limit} libres). Borra los datos de otra aplicación en Dispatcharr (Usuarios, App Data) o mantén la sincronización en el servidor de VesperTV.",
  "Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV's server. Dispatcharr's admin may be able to raise the limit.":
      "Tu sincronización ocupa {size} y tu servidor Dispatcharr ({host}) guarda hasta {limit} por aplicación. Se queda en el servidor de VesperTV. Quizá el administrador de Dispatcharr pueda subir el límite.",
  "Move the sync to your Dispatcharr server":
      "Mover la sincronización a tu servidor Dispatcharr",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can't read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV's server on its own. Devices on an older VesperTV stay on the old copy until they're updated.":
      "Tus dispositivos la siguen en su próxima sincronización, sin límite de dispositivos. Todo se sigue sincronizando: todas las listas. Tu Dispatcharr ({host}) solo guarda los datos sellados en sus datos de aplicaciones: no puede leerlos. Dispatcharr guarda una cantidad limitada por aplicación (128 KB salvo que su administrador la haya subido): si la sincronización la supera, vuelve sola al servidor de VesperTV. Los dispositivos con un VesperTV más antiguo se quedan en la copia anterior hasta que se actualicen.",
  "Kept on your Dispatcharr server ({host}), no device limit.":
      "Guardada en tu servidor Dispatcharr ({host}), sin límite de dispositivos.",
  "The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV's server. Your devices follow at their next sync.":
      "La sincronización superó lo que tu servidor Dispatcharr ({host}) guarda para una aplicación ({limit}), así que volvió al servidor de VesperTV. Tus dispositivos la siguen en su próxima sincronización.",
  "{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.":
      "{used} dispositivos en esta sincronización. Tu servidor Dispatcharr no tiene límite de dispositivos. Cada dispositivo muestra cuándo envió un cambio por última vez.",
  "Your Dispatcharr server ({host}) doesn't let this device's network in (Dispatcharr's Network Access settings). Allow it there, or keep the sync on VesperTV's server.":
      "Tu servidor Dispatcharr ({host}) no deja entrar a la red de este dispositivo (ajustes Network Access de Dispatcharr). Permítela allí o mantén la sincronización en el servidor de VesperTV.",
  // Settings > Playback > Live TV > Connection check (2026-12-02).
  "Connection check":
      "Comprobación de conexiones",
  "Before a live channel opens, VesperTV asks your provider how many of the account's connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.":
      "Antes de que se abra un canal en directo, VesperTV pregunta a tu proveedor cuántas conexiones de la cuenta están en uso. Cuando la cuenta está llena (otro televisor, una pantalla de Multivista), el mismo canal se reproduce desde otra de tus listas en vez de cortar la otra emisión. Solo listas Xtream, para canales que otra lista también tiene. Esos canales pueden tardar un momento más en empezar.",
  "{full} is full ({active} of {max} in use): playing from {other}":
      "{full} está lleno ({active} de {max} en uso): reproduciendo desde {other}",
  "In use now":
      "En uso ahora",
  "{active} of {max}":
      "{active} de {max}",
  "{active} (no limit)":
      "{active} (sin límite)",
  // Playlist selector: connections in use (2026-12-02).
  "{active} of {max} connections in use":
      "{active} de {max} conexiones en uso",
  "{active} connections in use (no limit)":
      "{active} conexiones en uso (sin límite)",
  // Search: Row / List per category (2026-12-02).
  "Row": "Fila",
  "List": "Lista",
  "Grid": "Cuadrícula",
  "Showing {shown} of {total}: type more to narrow it down": "Se muestran {shown} de {total}: escribe más para afinar",
  // Apple TV / App Store builds: What's New + channel numbers help (2026-12-02).
  "New digital releases of movies and shows in the Media Hub. They play from your own media server.":
      "Los nuevos estrenos digitales de películas y series en el Media Hub. Se reproducen desde tu propio servidor multimedia.",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.":
      "Los números que tu proveedor o servidor (como Tuliprox o Dispatcharr) da a sus canales, o los tuyos desde el Editor de listas, en la guía. Una lista sin números cuenta sus filas.",
  // Settings > Playback > Player app, Open in external player (2026-12-03).
  "Player app": "App de reproducción",
  "The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android's list. Once one is chosen, the player's options row has an External player button.":
      "La app que abre los streams con Abrir en el reproductor externo (mantén OK en un canal, una película o un episodio): una de este dispositivo que abra enlaces de vídeo (instala VLC, MX Player... para verla aquí), o Preguntar cada vez para la lista de Android. Una vez elegida, la fila de opciones del reproductor tiene un botón Reproductor externo.",
  "Ask each time": "Preguntar cada vez",
  "Not set": "Sin elegir",
  "Open in the external player automatically":
      "Abrir automáticamente en el reproductor externo",
  "Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player's External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV's player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV's own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don't work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.":
      "Desactivado: solo los streams que elijas se abren en la app de reproducción (Abrir en el reproductor externo al mantener OK, o el botón Reproductor externo del reproductor). TV en vivo, Películas y episodios o Todo: esos se abren allí solos en lugar del reproductor de VesperTV. La vista previa de la guía, el minirreproductor de Inicio, Multiview, los tráileres, las grabaciones y los canales protegidos (DRM) siguen reproduciéndose aquí. Las funciones propias de VesperTV (pausa en directo, controles de catch-up, Multiview, grabación, Fuentes, la superposición del Data pool) no funcionan dentro de la otra app. Las películas y los episodios siguen donde los dejaste cuando la app se lo indica a VesperTV.",
  "Movies & episodes": "Películas y episodios",
  "Open in external player": "Abrir en el reproductor externo",
  "Open in {app}": "Abrir en {app}",
  "Open in another player…": "Abrir en otro reproductor…",
  "Play in external player": "Reproducir en el reproductor externo",
  "VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC's Settings > Audio.":
      "VLC: para guardar dónde lo dejaste, VLC necesita acceso al almacenamiento (Ajustes de Android > Aplicaciones > VLC > Permisos). ¿Sin sonido? Activa la salida de audio digital (passthrough) en Ajustes de VLC > Audio.",
  "VesperTV couldn't see where VLC stopped. To keep your place, allow VLC's storage access (Android Settings > Apps > VLC > Permissions).":
      "VesperTV no pudo ver dónde se detuvo VLC. Para guardar dónde lo dejaste, permite el acceso al almacenamiento de VLC (Ajustes de Android > Aplicaciones > VLC > Permisos).",
  "External player": "Reproductor externo",
  "This channel keeps starting over at your provider.":
      "Este canal vuelve a empezar una y otra vez en tu proveedor.",
  "This channel keeps starting over at your provider. Try another source.":
      "Este canal vuelve a empezar una y otra vez en tu proveedor. Prueba otra fuente.",
  "{app} is not installed any more. Playing in VesperTV.":
      "{app} ya no está instalada. Se reproduce en VesperTV.",
  "{app} can't open this link. Playing in VesperTV.":
      "{app} no puede abrir este enlace. Se reproduce en VesperTV.",
  "No other app can play this. Playing in VesperTV.":
      "Ninguna otra app puede reproducir esto. Se reproduce en VesperTV.",
  "Play with": "Reproducir con",
  // Settings > Appearance > Look > Frosted tab bar (phones, 2026-12-03).
  "Frosted tab bar": "Barra de pestañas esmerilada",
  "The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.":
      "Las barras de pestañas de la parte inferior de la pantalla (pestañas principales, Media Hub) se vuelven de cristal esmerilado transparente: la página se desplaza por debajo, desenfocada. Solo para este perfil.",
  // Settings > Playback > Video player (AetherEngine, iOS / tvOS 18+).
  "Video player": "Reproductor de vídeo",
  "Automatic: full screen goes on with mpv, on the preview's own stream, and uses AetherEngine (through Apple's own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can't open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie.":
      "Automático: la pantalla completa sigue con mpv, en el mismo flujo de la vista previa, y usa AetherEngine (mediante el reproductor de vídeo de Apple) para Dolby Vision y HDR, para que la tele cambie a su modo HDR, y para el sonido Dolby Atmos o TrueHD que anuncian sus etiquetas o su nombre, para que el Atmos con altura llegue a tu receptor. Un canal o una película que ya se reprodujo así se abre directamente con AetherEngine. Un flujo que AetherEngine no puede abrir se reproduce con mpv. AetherEngine: toda la pantalla completa, sin pasar nunca a mpv (también el Atmos que nada anuncia). mpv: el reproductor que VesperTV siempre tuvo. La vista previa, el minirreproductor y Multiview siempre usan mpv. Se aplica desde el siguiente canal o película.",
  "Stream info in Multiview":
      "Info del stream en Multivista",
  "Every Multiview screen shows the lines ticked below for its own stream. Multiview's top bar and each screen's OK menu have a Stream info button that turns it on and off.":
      "Cada pantalla de Multivista muestra las líneas marcadas abajo para su propio stream. La barra superior de Multivista y el menú OK de cada pantalla tienen un botón Info del stream que lo activa y desactiva.",
  "Show stream info":
      "Mostrar info del stream",
  "Hide stream info":
      "Ocultar info del stream",
  // V-Musik (2026-12-04).
  "Play next":
      "Reproducir a continuación",
  "Add to queue":
      "Añadir a la cola",
  "Start radio":
      "Iniciar radio",
  "Remove from Liked songs":
      "Quitar de Canciones que te gustan",
  "Like":
      "Me gusta",
  "Add to playlist…":
      "Añadir a una lista…",
  "Go to album":
      "Ir al álbum",
  "Go to artist":
      "Ir al artista",
  "Remove from queue":
      "Quitar de la cola",
  "Remove from this playlist":
      "Quitar de esta lista",
  "{title} plays next":
      "{title} sonará a continuación",
  "Added to the queue":
      "Añadido a la cola",
  "{title} radio":
      "Radio de {title}",
  "Add to playlist":
      "Añadir a una lista",
  "New playlist…":
      "Nueva lista…",
  "New playlist":
      "Nueva lista",
  "Added to {name}":
      "Añadido a {name}",
  "Send the link from your phone":
      "Enviar el enlace desde tu móvil",
  "Type the link":
      "Escribir el enlace",
  "Reading the playlist…":
      "Leyendo la lista…",
  "Finding songs: {done} of {total}":
      "Buscando canciones: {done} de {total}",
  "{name}: {found} of {total} songs found":
      "{name}: {found} de {total} canciones encontradas",
  "Playing from":
      "Reproduciendo desde",
  "Shuffle":
      "Aleatorio",
  "Repeat":
      "Repetir",
  "Repeat all":
      "Repetir todo",
  "Repeat this song":
      "Repetir esta canción",
  "Now playing":
      "Reproduciendo ahora",
  "Lyrics":
      "Letra",
  "Up next":
      "A continuación",
  "Sound":
      "Sonido",
  "No lyrics for this song.":
      "No hay letra para esta canción.",
  "Stops in {minutes} min":
      "Se detiene en {minutes} min",
  "Same loudness for every song":
      "Mismo volumen para todas las canciones",
  "Keep playing similar songs":
      "Seguir con canciones similares",
  "When an album or playlist ends, a radio of its last song carries on.":
      "Cuando termina un álbum o una lista, sigue una radio de su última canción.",
  "Stops at the end of this song":
      "Se detiene al final de esta canción",
  "Stop the music":
      "Detener la música",
  "{minutes} minutes":
      "{minutes} minutos",
  "End of this song":
      "Final de esta canción",
  "Album":
      "Álbum",
  "Artist":
      "Artista",
  "Length {time}":
      "Duración {time}",
  "Liked songs":
      "Canciones que te gustan",
  "{name} mix":
      "Mix de {name}",
  "Removed from your library":
      "Quitado de tu biblioteca",
  "Saved to your library":
      "Guardado en tu biblioteca",
  "Rename playlist":
      "Cambiar el nombre de la lista",
  "Clear history?":
      "¿Borrar el historial?",
  "Quick picks start over from what you play next.":
      "Las selecciones rápidas empezarán de nuevo con lo que escuches después.",
  "Clear history":
      "Borrar el historial",
  "Songs you like show here. Hold OK on a song (or press and hold it) and pick Like.":
      "Las canciones que te gustan aparecen aquí. Mantén pulsado OK en una canción (o mantenla pulsada) y elige Me gusta.",
  "Songs you play show here.":
      "Las canciones que escuchas aparecen aquí.",
  "Add songs with Add to playlist… in a song's menu (hold OK on it, or press and hold it).":
      "Añade canciones con Añadir a una lista… en el menú de una canción (mantén pulsado OK sobre ella, o mantenla pulsada).",
  "{n} song": "{n} canción",
  "{n} songs": "{n} canciones",
  "Top songs":
      "Canciones principales",
  "Mix":
      "Mix",
  "All songs":
      "Todas las canciones",
  "Saved":
      "Guardado",
  "Library":
      "Biblioteca",
  "Songs, albums, artists":
      "Canciones, álbumes, artistas",
  "Top results":
      "Mejores resultados",
  "Top result":
      "Mejor resultado",
  "Songs":
      "Canciones",
  "Albums":
      "Álbumes",
  "Artists":
      "Artistas",
  "Videos":
      "Vídeos",
  "Nothing found for \"{query}\".":
      "No se encontró nada para «{query}».",
  "{artist} station":
      "Emisora de {artist}",
  "Starting {name}…":
      "Iniciando {name}…",
  "Play a few songs: your quick picks are made from what you listen to.":
      "Escucha algunas canciones: tus selecciones rápidas se crean a partir de lo que escuchas.",
  "Quick picks":
      "Selecciones rápidas",
  "Based on what you play":
      "Según lo que escuchas",
  "Listen again":
      "Volver a escuchar",
  "Your stations":
      "Tus emisoras",
  "Station":
      "Emisora",
  "Forgotten favourites":
      "Favoritas olvidadas",
  "Stations of the artists you play most show here. Or pick a mood below.":
      "Aquí aparecen emisoras de los artistas que más escuchas. O elige un estado de ánimo abajo.",
  "Song radios":
      "Radios de canciones",
  "From songs you played":
      "A partir de canciones que escuchaste",
  "Moods & genres":
      "Estados de ánimo y géneros",
  "Your music":
      "Tu música",
  "Your playlists":
      "Tus listas",
  "Saved albums":
      "Álbumes guardados",
  "Saved playlists":
      "Listas guardadas",
  "Couldn't play {title}.":
      "No se pudo reproducir {title}.",
  "3 songs in a row couldn't play, so the music is paused. Check the connection, then press Play.":
      "No se pudieron reproducir 3 canciones seguidas, así que la música está en pausa. Comprueba la conexión y pulsa Reproducir.",
  "Hide V-Musik":
      "Ocultar V-Musik",
  "Hides V-Musik (music).":
      "Oculta V-Musik (música).",
  // V-Musik (2026-12-04).
  // V-Musik (2026-12-04).
  "About":
      "Acerca de",
  "MORE":
      "MÁS",
  "LESS":
      "MENOS",
  "For you":
      "Para ti",
  "Search your library":
      "Buscar en tu biblioteca",
  "Artists you follow":
      "Artistas que sigues",
  // Player > Sleep timer; Settings > TV guide (EPG) > Guide times.
  "Sleep timer": "Temporizador de apagado",
  "Timer off": "Sin temporizador",
  "{n} minutes": "{n} minutos",
  "End of this programme ({time})": "Fin de este programa ({time})",
  "Sleep": "Apagado",
  "Sleep · {n} min": "Apagado · {n} min",
  "Still watching?": "¿Sigues viendo?",
  "The sleep timer stops playback in a minute.":
      "El temporizador detiene la reproducción en un minuto.",
  "Keep watching ({n} more minutes)": "Seguir viendo ({n} minutos más)",
  "Stop now": "Detener ahora",
  "Guide time": "Hora de la guía",
  "Guide times": "Horas de la guía",
  "If every programme of a guide starts too early or too late, move that guide's times here.":
      "Si todos los programas de una guía empiezan demasiado pronto o demasiado tarde, mueve aquí sus horas.",
  "Guide time saved. Updating the guide…":
      "Hora de la guía guardada. Actualizando la guía…",
  "Guide's own times": "Horas propias de la guía",
  "{h} h": "{h} h",
  // Hold OK on a group > Lock with PIN (groups locked with the parental PIN).
  "Lock again now": "Bloquear de nuevo ahora",
  "Remove the PIN lock": "Quitar el bloqueo con PIN",
  "The PIN lock is off for {group}.":
      "El bloqueo con PIN de {group} está desactivado.",
  "{group} is locked with the PIN. Its channels show again once the PIN opens it.":
      "{group} está bloqueado con el PIN. Sus canales vuelven a aparecer cuando el PIN lo abre.",
  "This group is locked with the PIN.": "Este grupo está bloqueado con el PIN.",
  "Select the group to enter the PIN.":
      "Selecciona el grupo para introducir el PIN.",
  "Locked with the PIN": "Bloqueado con el PIN",
  "This channel is in a group locked with the PIN. Open the group with the PIN to watch it.":
      "Este canal está en un grupo bloqueado con el PIN. Abre el grupo con el PIN para verlo.",
  "Groups opened with the PIN lock again at the same time.":
      "Los grupos abiertos con el PIN se vuelven a bloquear al mismo tiempo.",
  // Sports Trak > a finished game > Highlights.
  "Highlights": "Resúmenes",
  "Condensed game": "Partido condensado",
  "Recap": "Resumen",
  "Goal": "Gol",
  "Looking for highlights…": "Buscando resúmenes…",
  "No highlights yet. The leagues usually post them within a few hours after the game.":
      "Aún no hay resúmenes. Las ligas suelen publicarlos unas horas después del partido.",
  "This video could not be opened.": "No se pudo abrir este vídeo.",
  // Settings > Playlist Manager > a playlist > DNS.
  "DNS": "DNS",
  "System": "Sistema",
  "DNS for this provider": "DNS para este proveedor",
  "System: your internet provider's DNS, and Cloudflare / Google when it can't find this provider. Cloudflare or Google: always theirs, for a provider your internet provider blocks. For this provider's lists, guides and channels, on this device only. Applies from the next channel.":
      "Sistema: el DNS de tu proveedor de Internet, y Cloudflare / Google cuando no encuentra este proveedor. Cloudflare o Google: siempre el suyo, para un proveedor que tu proveedor de Internet bloquea. Para las listas, guías y canales de este proveedor, solo en este dispositivo. Se aplica desde el próximo canal.",
  // Settings > Playlist Manager > a playlist > User agent (2026-12-07).
  "User agent": "Agente de usuario",
  "User agent for this provider": "Agente de usuario para este proveedor",
  "Sends: {agent}": "Envía: {agent}",
  "Edit…": "Editar…",
  "What this playlist's list, guide and channels tell the provider they are. Some providers only play, or only play without ads, in apps they know. A channel's own user agent from the playlist still wins. Applies from the next channel.":
      "Lo que la lista, la guía y los canales de esta lista dicen ser ante el proveedor. Algunos proveedores solo reproducen, o solo reproducen sin anuncios, en las aplicaciones que conocen. El agente de usuario propio de un canal en la lista sigue teniendo prioridad. Se aplica desde el próximo canal.",
  "Logos only": "Solo logotipos",
  "The guide shows each channel's logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name.":
      "La guía muestra el logotipo de cada canal sin su nombre, más grande, en una columna más estrecha que deja más espacio a los programas. Un canal sin logotipo conserva su nombre.",
  // Settings > Appearance > Live TV > Channel name width; Release notes.
  "Channel name width": "Ancho de los nombres de canales",
  "How wide the Timeline's channel column is. Wider fits long channel names; the programmes get less room.":
      "El ancho de la columna de canales de la Parrilla. Más ancha, caben los nombres largos; los programas tienen menos espacio.",
  "Wide": "Ancho",
  "Wider": "Más ancho",
  "Up: read all the notes": "Arriba: leer todas las notas",
  "Release notes": "Notas de la versión",
  "What changed in each version": "Qué cambió en cada versión",
  "Test build {version}": "Versión de prueba {version}",
  "Installed": "Instalada",
  "No release notes found.": "No se encontraron notas de la versión.",
  // WireGuard per playlist (2026-12-04).
  "A key in the WireGuard file is not valid.":
      "Una clave del archivo WireGuard no es válida.",
  "A playlist through a WireGuard tunnel (VPN), on this device only":
      "Una lista a través de un túnel WireGuard (VPN), solo en este dispositivo",
  "Connected: the WireGuard server answers.":
      "Conectado: el servidor WireGuard responde.",
  "Couldn't download the WireGuard file ({error}).":
      "No se pudo descargar el archivo WireGuard ({error}).",
  "Couldn't find the WireGuard server's address.":
      "No se encontró la dirección del servidor WireGuard.",
  "Couldn't read this file.":
      "No se pudo leer este archivo.",
  "No WireGuard tunnels on this device yet.":
      "Aún no hay túneles WireGuard en este dispositivo.",
  "No playlist uses it yet":
      "Ninguna lista lo usa todavía",
  "OK on a tunnel: test, rename or remove it. A playlist picks its tunnel in Settings > Playlist Manager.":
      "OK en un túnel: probarlo, cambiarle el nombre o quitarlo. Cada lista elige su túnel en Ajustes > Gestor de listas.",
  "Pick a file":
      "Elegir un archivo",
  "Play without WireGuard":
      "Ver sin WireGuard",
  "Play without WireGuard?":
      "¿Ver sin WireGuard?",
  "Keep the V-Musik server reachable":
      "Mantener accesible el servidor de V-Musik",
  "This box turns its network off in standby, so phones and Apple TVs can't reach the V-Musik server then. To keep it on, choose Increased energy in the box's energy modes.":
      "Este dispositivo apaga su red en modo de espera, así que, mientras tanto, los móviles y los Apple TV no pueden acceder al servidor de V-Musik. Para mantenerla activa, elige «Mayor energía» en los modos de energía del dispositivo.",
  "A Fire TV can stop answering while it sleeps, so phones and Apple TVs may lose the V-Musik server until it wakes up.":
      "Un Fire TV puede dejar de responder mientras está en reposo, así que los móviles y los Apple TV pueden perder el servidor de V-Musik hasta que se active.",
  "Open energy modes":
      "Abrir modos de energía",
  "Send a playlist's lists, guides and channels through a WireGuard tunnel: the .conf file from your VPN provider or your own WireGuard server. Nothing else on this device goes through it, and no VPN permission is asked. Kept on this device only: import it on each device.":
      "Haz pasar la carga, las guías y los canales de una lista por un túnel WireGuard: el archivo .conf de tu proveedor de VPN o de tu propio servidor WireGuard. Nada más de este dispositivo pasa por él y no se pide ningún permiso de VPN. Se guarda solo en este dispositivo: impórtalo en cada dispositivo.",
  "Test the tunnel":
      "Probar el túnel",
  "The WireGuard file has no Address.":
      "El archivo WireGuard no tiene Address.",
  "The WireGuard file has no AllowedIPs.":
      "El archivo WireGuard no tiene AllowedIPs.",
  "The WireGuard file has no [Peer] with an Endpoint.":
      "El archivo WireGuard no tiene un [Peer] con Endpoint.",
  "The WireGuard file's Endpoint should look like server:51820.":
      "El Endpoint del archivo WireGuard debe ser como servidor:51820.",
  "The WireGuard server didn't answer: check the file and this device's internet.":
      "El servidor WireGuard no respondió: revisa el archivo y la conexión a internet de este dispositivo.",
  "The WireGuard tunnel didn't start: {reason}":
      "El túnel WireGuard no se inició: {reason}",
  "The WireGuard tunnel stopped.":
      "El túnel WireGuard se detuvo.",
  "The tunnel is up, but this playlist's server didn't answer through it.":
      "El túnel funciona, pero el servidor de esta lista no respondió a través de él.",
  "This is not a WireGuard file: it has no [Interface] with a PrivateKey.":
      "Esto no es un archivo WireGuard: no tiene [Interface] con una PrivateKey.",
  "This playlist's lists, guides and channels go through the tunnel, on this device only; its DNS is the tunnel's. Applies from the next channel.":
      "La carga, las guías y los canales de esta lista pasan por el túnel, solo en este dispositivo; su DNS es el del túnel. Se aplica desde el próximo canal.",
  "Used by {names}":
      "Usado por {names}",
  "WireGuard":
      "WireGuard",
  "WireGuard file or a link to it":
      "Archivo WireGuard o un enlace a él",
  "WireGuard isn't in this build of VesperTV.":
      "WireGuard no está en esta versión de VesperTV.",
  "WireGuard tunnel":
      "Túnel WireGuard",
  "WireGuard tunnels…":
      "Túneles WireGuard…",
  "Without it, this channel connects straight to the provider and your internet provider can see it. VesperTV asks again once the tunnel answers.":
      "Sin él, este canal se conecta directamente al proveedor y tu proveedor de internet puede verlo. VesperTV volverá a preguntar cuando el túnel responda.",
  "Your tunnels":
      "Tus túneles",
  "{name} imported. Pick it for a playlist in Playlist Manager.":
      "{name} importado. Elígelo para una lista en el Gestor de listas.",
  "{n} playlists use it: they go back to their usual connection.":
      "{n} listas lo usan: vuelven a su conexión habitual.",
  "No tunnel":
      "Sin túnel",
  "Scan this code with your phone camera on the same Wi-Fi, then paste or pick the WireGuard file there. It comes straight to this TV over your Wi-Fi, for you to check and import.":
      "Escanea este código con la cámara del teléfono en la misma Wi-Fi y pega o elige ahí el archivo WireGuard. Llega directamente a esta TV por tu Wi-Fi, para que lo revises e importes.",
  // V-Musik settings: the YouTube Music account, merged bars (2026-12-05).
  "Google didn't sign you in. Try again.":
      "Google no te ha iniciado sesión. Inténtalo de nuevo.",
  "Signed in as {name}.":
      "Sesión iniciada como {name}.",
  "This device has no Wi-Fi address, so a phone can't reach it.":
      "Este dispositivo no tiene dirección Wi-Fi, así que un teléfono no puede conectarse.",
  "V-Musik settings":
      "Ajustes de V-Musik",
  "Merge the bars when scrolling":
      "Unir las barras al desplazar",
  "Like Square: scrolled down, the player and the tabs become one bar. Its Home button brings the tabs back; the top of the page shows both again.":
      "Como Square: al desplazarte hacia abajo, el reproductor y las pestañas forman una sola barra. Su botón Inicio devuelve las pestañas; en la parte superior de la página vuelven a verse ambos.",
  "Scan this with an Android phone that has VesperTV, on the same Wi-Fi as this TV. Sign in to Google there: the sign-in comes straight here.":
      "Escanea esto con un teléfono Android que tenga VesperTV, en el mismo Wi-Fi que esta TV. Inicia sesión en Google allí: el inicio de sesión llega directamente aquí.",
  "On an iPhone, use Sign in on this TV.":
      "En un iPhone, usa Iniciar sesión en esta TV.",
  "The sign-in stays on this device, for this profile only. It never goes into sync, backups, Transfer or Send log, and never to VesperTV.":
      "El inicio de sesión se queda en este dispositivo, solo para este perfil. Nunca entra en la sincronización, las copias de seguridad, la Transferencia ni Enviar registro, y nunca llega a VesperTV.",
  "Sign out":
      "Cerrar sesión",
  "Sign in on this TV":
      "Iniciar sesión en esta TV",
  "Sign in with Google":
      "Iniciar sesión con Google",
  "The TV didn't take it. Open Use your phone on the TV again and scan its new QR.":
      "La TV no lo ha recibido. Abre de nuevo Usar tu teléfono en la TV y escanea su nuevo QR.",
  "Couldn't reach {tv}. Is this phone on the same Wi-Fi?":
      "No se pudo conectar con {tv}. ¿Está este teléfono en el mismo Wi-Fi?",
  "Done: {name} is signed in on {tv}.":
      "Listo: {name} ha iniciado sesión en {tv}.",
  "Your Google sign-in goes straight to the TV over your Wi-Fi. This phone keeps nothing.":
      "Tu inicio de sesión de Google va directo a la TV por tu Wi-Fi. Este teléfono no guarda nada.",
  "This device can't show Google's sign-in page.":
      "Este dispositivo no puede mostrar la página de inicio de sesión de Google.",
  "Sending to {tv}…":
      "Enviando a {tv}…",
  "Open VesperTV on this phone and sign in with Google there. The sign-in goes straight to the TV over your Wi-Fi.":
      "Abre VesperTV en este teléfono e inicia sesión en Google allí. El inicio de sesión va directo a la TV por tu Wi-Fi.",
  "Open VesperTV":
      "Abrir VesperTV",
  "VesperTV isn't on this phone. Install it, or use Sign in on this TV.":
      "VesperTV no está en este teléfono. Instálalo o usa Iniciar sesión en esta TV.",
  // Startup > Open on: V-Musik (2026-12-05).
  "No channel plays at start: music and live TV never play together.":
      "Ningún canal se reproduce al iniciar: la música y la TV en vivo nunca suenan a la vez.",
  // V-Musik: Import from Spotify, Open VesperTV on V-Musik (2026-12-05).
  "Open VesperTV on V-Musik":
      "Abrir VesperTV en V-Musik",
  "This device only (never synced). No channel plays at start.":
      "Solo en este dispositivo (nunca se sincroniza). Ningún canal se reproduce al iniciar.",
  "One playlist or album":
      "Una lista o un álbum",
  "A public playlist's or album's link.":
      "El enlace de una lista o un álbum público.",
  "This device can't open a file picker.":
      "Este dispositivo no puede abrir un selector de archivos.",
  "2. Bring the file here":
      "2. Trae el archivo aquí",
  "Send it from my phone":
      "Enviarlo desde mi teléfono",
  "Choose the file":
      "Elegir el archivo",
  "In the file:":
      "En el archivo:",
  "Liked Songs ({n})":
      "Canciones que te gustan ({n})",
  "Playlists ({n})":
      "Listas ({n})",
  "Saved albums ({n})":
      "Álbumes guardados ({n})",
  "Artists you follow ({n})":
      "Artistas que sigues ({n})",
  "Finding your albums and artists: {n} of {total}":
      "Buscando tus álbumes y artistas: {n} de {total}",
  "Saving to your library…":
      "Guardando en tu biblioteca…",
  "You can leave this page: it carries on while VesperTV is open.":
      "Puedes salir de esta página: sigue mientras VesperTV esté abierto.",
  "Stop (nothing is added)":
      "Detener (no se añade nada)",
  "Added: {liked} liked songs, {playlists} playlists, {saved} albums and artists.":
      "Añadido: {liked} canciones que te gustan, {playlists} listas, {saved} álbumes y artistas.",
  "Import another file":
      "Importar otro archivo",
  "…and {n} more.":
      "…y {n} más.",
  "3. Open Library":
      "3. Abre la Biblioteca",
  "Sending…":
      "Enviando…",
  "Sent. Carry on on the TV.":
      "Enviado. Sigue en la TV.",
  "It didn't arrive. Is this phone on the same Wi-Fi?":
      "No llegó. ¿Está este teléfono en el mismo Wi-Fi?",
  // Settings > Appearance > Tabs > Favourites (2026-12-05).
  "Adds a tab with your favourite movies and shows.":
      "Añade una pestaña con tus películas y series favoritas.",
  "Favourites tab": "Pestaña Favoritos",
  // Sports Trak > Highlights page (2026-12-05).
  "Last 3 days": "Últimos 3 días",
  "Last 7 days": "Últimos 7 días",
  "Last 30 days": "Últimos 30 días",
  "This season": "Esta temporada",
  "Team": "Equipo",
  "All teams": "Todos los equipos",
  "No finished games on these days.": "No hay partidos terminados en estos días.",
  "1 video": "1 vídeo",
  "{n} videos": "{n} vídeos",
  "No videos yet": "Aún no hay vídeos",
  "OK: the videos": "OK: los vídeos",
  "OK: the videos · Hold OK: the game menu": "OK: los vídeos · Mantener OK: menú del partido",
  "An AI app wants to make the V-Musik playlist \"{name}\" with {count} songs.":
      "Una app de IA quiere crear la lista V-Musik \"{name}\" con {count} canciones.",
  "An AI app wants to add {count} songs to the V-Musik playlist \"{name}\".":
      "Una app de IA quiere añadir {count} canciones a la lista V-Musik \"{name}\".",
  "An AI app wants to save {count} albums and artists to your V-Musik library.":
      "Una app de IA quiere guardar {count} álbumes y artistas en tu Biblioteca de V-Musik.",
  "An AI app wants to remove {count} albums and artists from your V-Musik library.":
      "Una app de IA quiere quitar {count} álbumes y artistas de tu Biblioteca de V-Musik.",
  "Optional: your own Quick picks, playlists and library":
      "Opcional: tus Selecciones rápidas, listas y biblioteca",
  "Sound, equalizer and what plays next":
      "Sonido, ecualizador y qué suena después",
  "Glass, the bars and Now playing":
      "Cristal, barras y Reproduciendo ahora",
  "What V-Musik keeps, and cleaning up":
      "Lo que guarda V-Musik y cómo limpiarlo",
  "App":
      "App",
  "Startup and language":
      "Inicio e idioma",
  "Equalizer, output and quality":
      "Ecualizador, salida y calidad",
  "Listening":
      "Escucha",
  "What plays when a list ends":
      "Qué suena cuando termina una lista",
  "What VesperTV opens on":
      "Con qué se abre VesperTV",
  "V-Musik speaks VesperTV's language ({language}). Change it in VesperTV's Settings.":
      "V-Musik usa el idioma de VesperTV ({language}). Cámbialo en los ajustes de VesperTV.",
  "Glass":
      "Cristal",
  "The mini player and the tab bar":
      "El minirreproductor y la barra de pestañas",
  "Frost":
      "Desenfoque",
  "See-through: the page shows through, blurred. Off: solid glass, lighter on the phone.":
      "Transparente: la página se ve a través, desenfocada. Desactivado: cristal sólido, más ligero para el teléfono.",
  "Frost amount":
      "Cantidad de desenfoque",
  "Tint":
      "Tinte",
  "Light along the edge":
      "Luz en el borde",
  "A bright rim and a sheen on the glass.":
      "Un borde brillante y un destello sobre el cristal.",
  "Back to the first look":
      "Volver al estilo inicial",
  "Bars":
      "Barras",
  "The mini player and the tabs while scrolling":
      "El minirreproductor y las pestañas al desplazarte",
  "The background behind the song":
      "El fondo detrás de la canción",
  "Background":
      "Fondo",
  "The cover's colours":
      "Los colores de la carátula",
  "Lighter":
      "Más claro",
  "Black":
      "Negro",
  "Covers cleared. They download again when they show.":
      "Carátulas borradas. Se vuelven a descargar al mostrarse.",
  "Clear listening history?":
      "¿Borrar el historial de escucha?",
  "Quick picks start over from what you play next. Your liked songs and playlists stay.":
      "Las Selecciones rápidas empiezan de nuevo con lo que escuches. Tus canciones que te gustan y tus listas se quedan.",
  "Listening history cleared.":
      "Historial de escucha borrado.",
  "Covers":
      "Carátulas",
  "Library: {liked} liked songs, {playlists} playlists":
      "Biblioteca: {liked} canciones que te gustan, {playlists} listas",
  "Listening history: {n} plays":
      "Historial de escucha: {n} reproducciones",
  "Queue":
      "Cola",
  "Cleaning up":
      "Limpieza",
  "Covers and listening history":
      "Carátulas e historial de escucha",
  "Clear covers":
      "Borrar carátulas",
  "They download again when they show.":
      "Se vuelven a descargar al mostrarse.",
  "Clear listening history":
      "Borrar historial de escucha",
  "Quick picks start over. Your library stays.":
      "Las Selecciones rápidas empiezan de nuevo. Tu biblioteca se queda.",
  "One per line: English":
      "es",
  "Equalizer":
      "Ecualizador",
  "Turned off":
      "Desactivado",
  "Custom":
      "Personalizado",
  "Preamp":
      "Preamp.",
  "Reset to flat":
      "Restablecer a plano",
  "Save as preset":
      "Guardar como preajuste",
  "Saved as {name}":
      "Guardado como {name}",
  "Delete preset":
      "Eliminar preajuste",
  "Delete the preset {name}?":
      "¿Eliminar el preajuste {name}?",
  "Touch and drag the bands":
      "Toca y arrastra las bandas",
  "Left / Right picks a band, Up / Down moves it":
      "Izquierda / Derecha elige una banda, Arriba / Abajo la mueve",
  "Flat":
      "Plano",
  "Bass boost":
      "Refuerzo de graves",
  "Bass reducer":
      "Reducción de graves",
  "Treble boost":
      "Refuerzo de agudos",
  "Treble reducer":
      "Reducción de agudos",
  "Vocal":
      "Voz",
  "Spoken word":
      "Voz hablada",
  "Loudness":
      "Loudness",
  "Rock":
      "Rock",
  "Pop":
      "Pop",
  "Hip-hop":
      "Hip-hop",
  "Electronic":
      "Electrónica",
  "Classical":
      "Clásica",
  "Jazz":
      "Jazz",
  "Acoustic":
      "Acústica",
  "Output":
      "Salida",
  "The system's choice":
      "La elección del sistema",
  "Not connected":
      "No conectado",
  "Not connected: the system's choice plays until it's back":
      "No conectado: suena la elección del sistema hasta que vuelva",
  "Phone speaker":
      "Altavoz del teléfono",
  "Built-in speaker":
      "Altavoz integrado",
  "Wired headphones":
      "Auriculares con cable",
  "Bluetooth":
      "Bluetooth",
  "Hearing aid":
      "Audífono",
  "USB audio":
      "Audio USB",
  "HDMI":
      "HDMI",
  "HDMI ARC (soundbar or receiver)":
      "HDMI ARC (barra de sonido o receptor)",
  "Optical / digital out":
      "Salida óptica / digital",
  "Line out":
      "Salida de línea",
  "Dock":
      "Base",
  "High":
      "Alta",
  "Data saver":
      "Ahorro de datos",
  "AAC, about 130 kbit/s":
      "AAC, unos 130 kbit/s",
  "HE-AAC, about 50 kbit/s: less than half the data":
      "HE-AAC, unos 50 kbit/s: menos de la mitad de datos",
  "Sound quality":
      "Calidad del sonido",
  "Watch the video":
      "Ver el vídeo",
  "Couldn't play the video.":
      "No se pudo reproducir el vídeo.",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "V-Musik server is on":
      "El servidor de V-Musik está activado",
  "Phones and Apple TVs can play V-Musik from this device.":
      "Los móviles y los Apple TV pueden reproducir V-Musik desde este dispositivo.",
  "V-Musik server":
      "Servidor de V-Musik",
  "Devices signed in with the old password have to sign in again.":
      "Los dispositivos que iniciaron sesión con la contraseña anterior tendrán que volver a iniciarla.",
  "Share V-Musik":
      "Compartir V-Musik",
  "On":
      "Activado",
  "Use this device as a V-Musik server":
      "Usar este dispositivo como servidor de V-Musik",
  "VesperTV on an iPhone, iPad or Apple TV plays V-Musik from this device.":
      "VesperTV en un iPhone, iPad o Apple TV reproduce V-Musik desde este dispositivo.",
  "Keep this device on and VesperTV open: Back keeps the server running, Exit VesperTV stops it.":
      "Mantén este dispositivo encendido y VesperTV abierto: Atrás mantiene el servidor en marcha y Salir de VesperTV lo detiene.",
  "Your login":
      "Tu acceso",
  "For the profile in use. Each profile has its own.":
      "Para el perfil en uso. Cada perfil tiene el suyo.",
  "Away from home (Tailscale)":
      "Fuera de casa (Tailscale)",
  "User":
      "Usuario",
  "Signed in":
      "Sesión iniciada",
  "A device":
      "Un dispositivo",
  "New password":
      "Nueva contraseña",
  "How to":
      "Cómo hacerlo",
  "On the iPhone, iPad or Apple TV":
      "En el iPhone, iPad o Apple TV",
  "On the iPhone, iPad or Apple TV: VesperTV > Settings > Media Hub sources > Media servers > Jellyfin, Emby or Plex. Type the address, your profile name and this password. The V-Musik tab then appears.":
      "En el iPhone, iPad o Apple TV: VesperTV > Ajustes > Fuentes de Media Hub > Servidores multimedia > Jellyfin, Emby o Plex. Escribe la dirección, el nombre de tu perfil y esta contraseña. Entonces aparecerá la pestaña V-Musik.",
  "Away from home (the car, the gym): install Tailscale on this device and on the iPhone, sign in to the same account, then use the Tailscale address.":
      "Fuera de casa (el coche, el gimnasio): instala Tailscale en este dispositivo y en el iPhone, inicia sesión con la misma cuenta y usa la dirección de Tailscale.",
  "The server couldn't start: port {port} is in use.":
      "No se pudo iniciar el servidor: el puerto {port} está en uso.",
  "Play this V-Musik on an iPhone, iPad or Apple TV":
      "Reproduce este V-Musik en un iPhone, iPad o Apple TV",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "The V-Musik server signed this device out. Add it again in Media Hub with its new password.":
      "El servidor de V-Musik cerró la sesión de este dispositivo. Vuelve a añadirlo en Media Hub con su nueva contraseña.",
  "The V-Musik server didn't answer. Check that it's on and reachable, then try again.":
      "El servidor de V-Musik no respondió. Comprueba que está encendido y accesible, y vuelve a intentarlo.",
  "Turns loud songs down to the same level.":
      "Baja las canciones más fuertes al mismo nivel.",
  "From your V-Musik server.":
      "De tu servidor de V-Musik.",
  "V-Musik downloads no songs: they play from your V-Musik server.":
      "V-Musik no descarga canciones: se reproducen desde tu servidor de V-Musik.",
  "Playlists from your account":
      "Listas de tu cuenta",
  "Albums from your account":
      "Álbumes de tu cuenta",
  "The V-Musik server didn't answer. Try again.":
      "El servidor de V-Musik no respondió. Vuelve a intentarlo.",
  "This is a V-Musik server: V-Musik is already in this device's tabs.":
      "Este es un servidor de V-Musik: V-Musik ya está en las pestañas de este dispositivo.",
  "Removes the V-Musik tab (music from your V-Musik server).":
      "Quita la pestaña V-Musik (música de tu servidor de V-Musik).",
  "Sound, look and storage":
      "Sonido, aspecto y almacenamiento",
  // Settings > Interface > Search from the TV home screen (2026-12-07).
  "Search from the TV home screen": "Buscar desde la pantalla de inicio de la TV",
  "The TV's own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners' apps.":
      "La búsqueda de la TV encuentra tus canales, películas y series y los abre en VesperTV. Los canales y grupos ocultos, los grupos bloqueados con el PIN y los grupos para adultos nunca aparecen allí. Solo pantallas de inicio de Android TV: la búsqueda de Google TV y Fire TV solo muestra las apps de sus socios.",
  // Moved out of the Streams map (2026-12-07): App Store builds never read it.
  // Dispatcharr DVR (2026-12-03)
  "Dispatcharr records it, even with this box off.":
      "Dispatcharr lo graba, incluso con este aparato apagado.",
  "Record every episode on the server":
      "Grabar cada episodio en el servidor",
  "New episodes only":
      "Solo episodios nuevos",
  "Only the ones the guide marks as new":
      "Solo los que la guía marca como nuevos",
  "The server records every episode of {title}.":
      "El servidor grabará cada episodio de {title}.",
  "The server records the new episodes of {title}.":
      "El servidor grabará los episodios nuevos de {title}.",
  "Dispatcharr has no guide for this channel, so it can't find the episodes.":
      "Dispatcharr no tiene guía para este canal, así que no puede encontrar los episodios.",
  "On the Dispatcharr server":
      "En el servidor Dispatcharr",
  "Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.":
      "Todavía no hay nada en el servidor Dispatcharr. Mantén OK en un canal en directo y elige Grabar en el servidor.",
  "A recording on the Dispatcharr server is ready.":
      "Una grabación en el servidor Dispatcharr está lista.",
  "A recording on the Dispatcharr server stopped early. What it recorded is in Recordings.":
      "Una grabación en el servidor Dispatcharr se detuvo antes de tiempo. Lo que grabó está en Grabaciones.",
  "A recording on the Dispatcharr server failed.":
      "Falló una grabación en el servidor Dispatcharr.",
  // Dispatcharr weekly recording + DVR Access (2026-12-03)
  "For 1 month":
      "Durante 1 mes",
  "For 3 months":
      "Durante 3 meses",
  "For 6 months":
      "Durante 6 meses",
  "Until {date}":
      "Hasta el {date}",
  "The server records {title} every {day} at {time} until {date}.":
      "El servidor grabará {title} cada {day} a las {time} hasta el {date}.",
  "The server's clock doesn't match this device's, so a weekly recording would start at the wrong time.":
      "El reloj del servidor no coincide con el de este aparato, así que una grabación semanal empezaría a la hora equivocada.",
  "Recording on the Dispatcharr server needs DVR Access: Manage. Ask your Dispatcharr admin.":
      "Grabar en el servidor Dispatcharr requiere «DVR Access: Manage». Pídeselo al administrador de tu Dispatcharr.",
  // TV guide: Every hour + the Updating cue (2026-12-03).
  "Updating TV guide…": "Actualizando la guía de TV…",
  "Updating TV guide… {n} of {total}":
      "Actualizando la guía de TV… {n} de {total}",
  "Loading guide…": "Cargando la guía…",
  "Each update downloads and reads the whole guide again, so every hour uses more of the box. On a slow box, pick 3 hours or more. While VesperTV is closed, the guide updates every 3 hours at most.":
      "Cada actualización descarga y vuelve a leer toda la guía, así que cada hora exige más al dispositivo. En un dispositivo lento, elige 3 horas o más. Con VesperTV cerrado, la guía se actualiza como mucho cada 3 horas.",
  // Play on TV (2026-12-07).
  "Play on TV": "Reproducir en la TV",
  "Looking for TVs…": "Buscando TVs…",
  "No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.":
      "No se encontró ninguna TV. Abre VesperTV en tu TV, en el mismo Wi-Fi o vinculada con Sincronización.",
  "Same Wi-Fi": "Mismo Wi-Fi",
  "Through Sync": "Por Sincronización",
  "Not open now": "No abierta ahora",
  "Playing on {tv}": "Reproduciendo en {tv}",
  "VesperTV isn't open on {tv}": "VesperTV no está abierto en {tv}",
  "{tv} doesn't have this": "{tv} no tiene esto",
  "{tv} asks for the PIN": "{tv} pide el PIN",
  "{tv} said no": "{tv} dijo que no",
  "Press OK on {tv} to allow this phone":
      "Pulsa OK en {tv} para permitir este teléfono",
  "Couldn't reach {tv}": "No se pudo conectar con {tv}",
  "Couldn't play on {tv}": "No se pudo reproducir en {tv}",
  "Allow {phone} to play on this TV?":
      "¿Permitir que {phone} reproduzca en esta TV?",
  "Allow": "Permitir",
  "Don't allow": "No permitir",
  "From {phone}: {title}": "De {phone}: {title}",
  "{phone} sent {title}: not on this TV":
      "{phone} envió {title}: no está en esta TV",
  "Phones can send what to play here":
      "Los teléfonos pueden enviar qué reproducir aquí",
  "A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.":
      "Un teléfono con VesperTV en el mismo Wi-Fi pregunta una sola vez: OK en esta pantalla lo permite. Tus dispositivos vinculados con Sincronización funcionan desde cualquier lugar. Solo mientras VesperTV está abierto.",
  "Forget allowed phones": "Olvidar teléfonos permitidos",
  "Each phone asks again next time":
      "Cada teléfono volverá a preguntar la próxima vez",
  // Multiview 9 screens (2026-12-07).
  "9 screens":
      "9 pantallas",
  "9 screens means 9 video decoders and 9 connections to your providers at once: your playlists must allow that many (see Max connections in Playlist Manager).\n\nChannels in 720p or 1080p work best. A weaker box may not keep up: screens can stutter, and some take a moment to reconnect.":
      "9 pantallas son 9 decodificadores de vídeo y 9 conexiones a tus proveedores a la vez: tus listas deben permitir tantas (mira Conexiones máximas en el Gestor de listas).\n\nLos canales en 720p o 1080p funcionan mejor. Un dispositivo más débil puede no dar abasto: algunas pantallas pueden ir a saltos y otras tardar un momento en reconectarse.",
  "No video decoder left for this screen. Close a screen, or pick a 720p channel.":
      "No queda ningún decodificador de vídeo para esta pantalla. Cierra una pantalla o elige un canal en 720p.",
  "This screen couldn't play. Press OK for Reload or Change channel.":
      "Esta pantalla no se pudo reproducir. Pulsa OK para Recargar o Cambiar de canal.",
  "Only 4 screens fit this layout: the others were closed.":
      "En esta disposición solo caben 4 pantallas: las demás se cerraron.",
  // V-Musik server: Second address (Media Hub sources).
  "Second address": "Segunda dirección",
  "Used when the first address doesn't answer, like the box's Tailscale address away from home. The box adds it by itself when it can.": "Se usa cuando la primera dirección no responde, como la dirección Tailscale del receptor fuera de casa. El receptor la añade por sí mismo cuando puede.",
  "That isn't a server address.": "Eso no es una dirección de servidor.",
  "{tv} can't play music": "{tv} no puede reproducir música",
  "Can't play music": "No puede reproducir música",
  "Update VesperTV on this TV": "Actualiza VesperTV en este televisor",
  'Pick a profile on the TV first, then try again.':
      'Elige primero un perfil en la tele y vuelve a intentarlo.',
  '{phone} wants to play something. Pick a profile first.':
      '{phone} quiere reproducir algo. Elige primero un perfil.',
  // Programme pictures from TMDB (2026-12-07).
  "Programme pictures from TMDB": "Imágenes de programas de TMDB",
  "The preview box shows the programme's picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme's exact title.":
      "La ventana de vista previa muestra la imagen del programa en lugar del logo del canal cuando no se reproduce nada, y lo mismo las grabaciones del servidor Dispatcharr. Se buscan con tu clave de TMDB, por el título exacto del programa.",
  'One row': 'Una fila',
  'Playlists and Media Hub apart': 'Listas y Media Hub por separado',
  "Your playlists' movies and shows and the Media Hub's together in one row, or in two rows you can move or hide on their own. Just for this profile.":
      'Las películas y series de tus listas y las del Media Hub juntas en una fila, o en dos filas que puedes mover u ocultar por separado. Solo para este perfil.',
  'Best match': 'Mejor coincidencia',
  'Newest first': 'Más recientes',
  'Oldest first': 'Más antiguos',
  // V-Musik settings > App > Music only (2026-12-09).
  "Music only":
      "Solo música",
  "VesperTV opens on V-Musik alone: no live TV, movies, shows or guide updates. Profiles, sync and the V-Musik server keep working.":
      "VesperTV se abre solo en V-Musik: sin TV en directo, películas, series ni actualizaciones de la guía. Los perfiles, la sincronización y el servidor V-Musik siguen funcionando.",
  "Turn on Music only?":
      "¿Activar Solo música?",
  "Turn off Music only?":
      "¿Desactivar Solo música?",
  "VesperTV restarts to apply it. Music playing now stops.":
      "VesperTV se reinicia para aplicarlo. La música que suena ahora se detiene.",
  "VesperTV settings":
      "Ajustes de VesperTV",
  "Profiles, sync, backups and updates":
      "Perfiles, sincronización, copias de seguridad y actualizaciones",
  // V-Musik server: keep running on Windows (2026-12-09).
  "V-Musik server: playing":
      "Servidor V-Musik: reproduciendo",
  "V-Musik server: on":
      "Servidor V-Musik: activado",
  "Quit":
      "Salir",
  "On this PC":
      "En este PC",
  "Keep running when VesperTV is closed":
      "Seguir funcionando al cerrar VesperTV",
  "Closing VesperTV leaves it in the notification area (beside the clock), so iPhones and Apple TVs can still play. Quit it from that icon.":
      "Al cerrar VesperTV, queda en el área de notificación (junto al reloj), para que los iPhone y Apple TV puedan seguir reproduciendo. Ciérralo desde ese icono.",
  "Start with Windows":
      "Iniciar con Windows",
  "VesperTV starts in the notification area when you sign in to Windows, without a window.":
      "VesperTV se inicia en el área de notificación al iniciar sesión en Windows, sin ventana.",
  "While an iPhone or Apple TV plays, this PC doesn't go to sleep.":
      "Mientras un iPhone o Apple TV reproduce, este PC no entra en suspensión.",
  "If Windows asks, allow VesperTV on private networks.":
      "Si Windows lo pide, permite VesperTV en redes privadas.",
  "Windows didn't allow it. Try again.":
      "Windows no lo permitió. Inténtalo de nuevo.",
  // Remote assistance: the helper (Help someone).
  'Help someone': 'Ayudar a alguien',
  'See their VesperTV and press its buttons for them': 'Ver su VesperTV y pulsar sus botones por esa persona',
  'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.': 'La persona abre Ajustes > Ayuda > Asistencia remota y te lee el código. Luego ves su VesperTV y pulsas sus botones con tu mando, teléfono u ordenador.',
  'Enter the code shown on their screen': 'Introduce el código que aparece en su pantalla',
  'They open Settings > Help > Remote assistance on their box and read you the code.': 'La persona abre Ajustes > Ayuda > Asistencia remota en su dispositivo y te lee el código.',
  'Read this number to them:': 'Léele este número:',
  'Waiting for them to press OK…': 'Esperando a que pulse OK…',
  "That code isn't open. Check it with them, or ask them for a new one.": 'Ese código no está abierto. Compruébalo con la persona o pídele uno nuevo.',
  'They said no.': 'La persona dijo que no.',
  'They ended remote assistance.': 'La persona terminó la asistencia remota.',
  'Too many tries from this network. Try again later.': 'Demasiados intentos desde esta red. Inténtalo más tarde.',
  'Remote assistance is busy right now. Try again in a minute.': 'La asistencia remota está ocupada. Inténtalo en un minuto.',
  'Remote assistance timed out.': 'La asistencia remota caducó.',
  'You left.': 'Has salido.',
  'The connection was lost.': 'Se perdió la conexión.',
  'Waiting for their screen…': 'Esperando su pantalla…',
  'Your remote presses their buttons · Hold Back for options': 'Tu mando pulsa sus botones · Mantén Atrás para ver opciones',
  'Helping {name}': 'Ayudando a {name}',
  'Playing: {name}': 'Reproduciendo: {name}',
  'Back to helping': 'Volver a ayudar',
  'Type text': 'Escribir texto',
  'Send their log': 'Enviar su registro',
  'Reload their channel': 'Recargar su canal',
  'Their log was sent: {code}': 'Su registro se envió: {code}',
  "Their log couldn't be sent.": 'No se pudo enviar su registro.',
  'Their channel is reloading.': 'Su canal se está recargando.',
  "Their channel couldn't be reloaded.": 'No se pudo recargar su canal.',
  'Sending their log…': 'Enviando su registro…',
  'Reloading their channel…': 'Recargando su canal…',
  'It goes into the field they have selected.': 'Va al campo que tiene seleccionado.',
  'Left': 'Izquierda',
  'Right': 'Derecha',
  'Send': 'Enviar',
  // Remote assistance: Mom's side (Settings > Help > Remote assistance).
  "The helper left.": "La persona que te ayudaba se ha ido.",
  "You said no. Nobody was connected.": "Dijiste que no. No se conectó nadie.",
  "Nobody used the code in time.": "Nadie usó el código a tiempo.",
  "Too many codes asked from here. Try again later.": "Se han pedido demasiados códigos desde aquí. Inténtalo más tarde.",
  "Remote assistance is busy. Try again in a minute.": "La asistencia remota está ocupada. Inténtalo en un minuto.",
  "The connection was lost. Check the internet connection.": "Se perdió la conexión. Revisa la conexión a internet.",
  "Remote assistance stopped when VesperTV was closed.": "La asistencia remota se detuvo al cerrar VesperTV.",
  "Remote assistance stopped.": "La asistencia remota se detuvo.",
  "Getting a code...": "Obteniendo un código...",
  "Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.": "Da este código a la persona que te ayuda. Abre VesperTV > Ajustes > Ayuda > Asistencia remota > Ayudar a alguien, o pair.vespertv.app/help en un teléfono u ordenador.",
  "Waiting for them to type it...": "Esperando a que lo escriba...",
  "Someone": "Alguien",
  "Let {name} help you?": "¿Dejar que {name} te ayude?",
  "They will see VesperTV's screen and press its buttons until you stop it. Only say yes if they read you this number:": "Verá la pantalla de VesperTV y pulsará sus botones hasta que lo detengas. Di que sí solo si te lee este número:",
  "Yes, let them help": "Sí, dejar que ayude",
  "{name} is helping you": "{name} te está ayudando",
  "They see VesperTV's screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.": "Ve la pantalla de VesperTV y puede pulsar sus botones. También puedes seguir usando el mando. Para detenerlo: pulsa Detener aquí o mantén pulsado Atrás durante 3 segundos en cualquier sitio.",
  "Get a new code": "Obtener un código nuevo",
  "Remote assistance": "Asistencia remota",
  "Let someone you trust help from their phone or TV": "Deja que alguien de confianza te ayude desde su teléfono o TV",
  "Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.": "Recibir ayuda muestra un código. La persona que te ayuda lo escribe en VesperTV (Ajustes > Ayuda > Asistencia remota > Ayudar a alguien) o en pair.vespertv.app/help, y ve esta pantalla y pulsa sus botones. Tú dices que sí primero y puedes detenerlo en cualquier momento. Ayudar a alguien es al revés: ves su VesperTV y pulsas sus botones.",
  "{name} is helping you · Hold Back to stop": "{name} te está ayudando · Mantén pulsado Atrás para detener",
  "{name} is helping you · Stop it in Settings > Help": "{name} te está ayudando · Detenlo en Ajustes > Ayuda",
  // Settings > Appearance > Look > OLED black (2026-12-09).
  "OLED black": "Negro OLED",
  "A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.":
      "Un fondo negro puro, sin recuadros detrás de las filas: solo el icono y el texto, hasta que el mando esté en una fila. Solo para este perfil.",
  // Sports Trak: open on All leagues instead of the favourite league.
  "Open on my favourite league": "Abrir en mi liga favorita",
  "Off: Sports Trak opens on All leagues. Your favourite league keeps its star.":
      "Desactivado: Sports Trak se abre en Todas las ligas. Tu liga favorita conserva su estrella.",
  // Continue Watching: hold OK > Details (the title's page).
  "Details": "Detalles",
  "An AI app wants to mark {title} as watched.":
      "Una app de IA quiere marcar {title} como visto.",
  "An AI app wants to mark {title} as unwatched.":
      "Una app de IA quiere marcar {title} como no visto.",
  // Playlist Manager: the pane's tabs.
  "Overview": "Resumen",
  "Updates": "Actualizaciones",
  "Connection": "Conexión",
  "Login": "Cuenta",
  'This list has no movies or TV shows. They come with an Xtream Codes login (server, username and password).':
      "Esta lista no tiene películas ni series. Vienen con un acceso Xtream Codes (servidor, usuario y contraseña).",
  'The link did not give a playlist: a web page or an empty list came back. Try again later.':
      "El enlace no devolvió una lista: llegó una página web o una lista vacía. Inténtalo más tarde.",
  'Last update refused ({date}): the link gave {n} entries, the saved list has {m}. Update Content applies the new list anyway.':
      "Última actualización rechazada ({date}): el enlace dio {n} entradas y la lista guardada tiene {m}. Act. contenido aplica la nueva lista de todos modos.",
  'Last update refused ({date}): the link did not give a playlist (a web page or an empty list). The saved list stays.':
      "Última actualización rechazada ({date}): el enlace no dio una lista (una página web o una lista vacía). Se conserva la lista guardada.",
  "By league": "Por liga",
  'Album art':
      "Carátula del álbum",
  // VesperTV's own on-screen keyboard (TvTextFieldGate).
  "On-screen keyboard":
      "Teclado en pantalla",
  "The keyboard that comes up when you press OK on a text field. VesperTV's keyboard: for a TV whose own keyboard doesn't move with the remote. This device only.":
      "El teclado que aparece al pulsar OK en un campo de texto. Teclado de VesperTV: para un televisor cuyo teclado no se mueve con el mando. Solo en este dispositivo.",
  "The keyboard that comes up when you click a text field. Apple's full-screen keyboard is the default. VesperTV's keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone's keyboard notification. This device only.":
      "El teclado que aparece al hacer clic en un campo de texto. El teclado a pantalla completa de Apple es el predeterminado. El teclado de VesperTV escribe con el mando sobre la página, sin dictado (Siri) ni escritura desde la notificación de teclado de tu iPhone. Solo este dispositivo.",
  "TV keyboard":
      "Teclado del televisor",
  "VesperTV's keyboard":
      "Teclado de VesperTV",
  "Letters, numbers and symbols; no voice typing":
      "Letras, números y símbolos; sin escritura por voz",
  "The TV's keyboard isn't taking the remote.":
      "El teclado del televisor no responde al mando.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.":
      "El teclado de VesperTV escribe con el mando: letras, números y símbolos. Puedes cambiarlo en Ajustes > Avanzado > Arreglos de dispositivo.",
  "Use VesperTV's keyboard":
      "Usar el teclado de VesperTV",
  "Keep the TV keyboard":
      "Mantener el teclado del televisor",
  "OK types · hold OK: capital · Back closes":
      "OK escribe · mantén OK: mayúscula · Atrás cierra",
  "Go":
      "Ir",
  // Remote assistance: one row with a menu (Settings > Help).
  "Get help, or help someone from your phone or TV": "Recibe ayuda, o ayuda a alguien desde tu teléfono o TV",
  "Get help": "Recibir ayuda",
  "Shows a code for someone you trust to type in": "Muestra un código para que alguien de confianza lo escriba",
  "Keep playing on Home and Sports Trak":
      "Seguir reproduciendo en Inicio y Sports Trak",
  "A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.":
      "Un canal en directo que se reproduce en la guía sigue sonando cuando abres Inicio (en su minirreproductor) o {tab}. Desactivado: se detiene al salir de la guía y vuelve a reproducirse cuando regresas a ella. Solo para este perfil.",
  "Keep playing after leaving V-Musik":
      "Seguir reproduciendo al salir de V-Musik",
  "Off: the music pauses when you go back from V-Musik.":
      "Desactivado: la música se pausa cuando sales de V-Musik.",
  // Movies / TV Shows: History group, Remove from watch history.
  "History in Movies and TV Shows":
      "Historial en Películas y Series",
  "A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.":
      "Un grupo Historial en Películas y Series: los títulos que viste, del más reciente al más antiguo. Cada perfil tiene el suyo.",
  "Hide History in Movies and TV Shows":
      "Ocultar el Historial en Películas y Series",
  "Remove from watch history":
      "Eliminar del historial de reproducción",
  "Removes this tab's titles from History and Continue Watching. Where you stopped in each is kept.":
      "Quita los títulos de esta pestaña del Historial y de Seguir viendo. Se conserva dónde te quedaste en cada uno.",
  "Reminder position":
      "Posición del recordatorio",
  "Bottom middle":
      "Abajo en el centro",
  "Where the resume reminder sits on the screen.":
      "Dónde aparece en la pantalla el recordatorio para reanudar.",
  // Setup walkthrough (2026-12-11).
  'If asked, allow VesperTV to find devices on your network.':
      'Si se te pide, permite que VesperTV encuentre dispositivos en tu red.',
  'Yes, walk me through it': "Sí, guíame",
  'No, I know my way': "No, ya me las arreglo",
  'First time on VesperTV?': "¿Primera vez en VesperTV?",
  'A short walkthrough helps you add your playlist, tidy it up and set up the app the way you like. Every part can be skipped.':
      "Una guía corta te ayuda a añadir tu lista, ordenarla y configurar la app a tu gusto. Cada parte se puede saltar.",
  'Back: return to the setup walkthrough':
      "Atrás: volver a la guía de configuración",
  'Welcome': "Bienvenido",
  'Groups': "Grupos",
  'TV guide': "Guía TV",
  'Devices': "Dispositivos",
  'All set': "Todo listo",
  'Leave the walkthrough?': "¿Salir de la guía?",
  'You can run it again any time: Settings > Help > Setup walkthrough.':
      "Puedes volver a abrirla cuando quieras: Ajustes > Ayuda > Guía de configuración.",
  'Everything you set here is in Settings, to change any time.':
      "Todo lo que configures aquí está en Ajustes, para cambiarlo cuando quieras.",
  'Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).':
      "Todos los menús de mantener pulsado y atajos del control: Ajustes > Ayuda > Trucos del control (un código para abrir en tu teléfono).",
  'Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.':
      "Pregunta a Vesper: di o escribe lo que quieras, como «pon el partido de hockey» o «haz el texto más grande». Vesper AI está junto a las pestañas.",
  'Run this again: Settings > Help > Setup walkthrough.':
      "Para repetirla: Ajustes > Ayuda > Guía de configuración.",
  "You're all set": "Todo listo",
  'Enjoy VesperTV.': "Disfruta de VesperTV.",
  'Tidy up your groups': "Ordena tus grupos",
  'Most providers send hundreds of groups: countries, languages, sports, adult. Group Management hides the ones you never watch, so the guide is shorter, easier to browse and faster on small boxes. Nothing is deleted: you can show them again any time.\n\nA small playlist with a few groups? You can skip this.':
      "La mayoría de los proveedores envían cientos de grupos: países, idiomas, deportes, adultos. Gestión de grupos oculta los que nunca ves, así la guía es más corta, más fácil de recorrer y más rápida en cajas pequeñas. No se borra nada: puedes volver a mostrarlos cuando quieras.\n\n¿Una lista pequeña con pocos grupos? Puedes saltarte esto.",
  'Open Group Management': "Abrir Gestión de grupos",
  'Skip this part': "Saltar esta parte",
  'Want to use your phone? Go all the way right on the top bar and pick Use your phone. Done when you are finished.':
      "¿Quieres usar tu teléfono? Ve hasta el final a la derecha de la barra superior y elige Usar tu teléfono. Listo cuando termines.",
  'Untick the groups you never watch, then Done.':
      "Desmarca los grupos que nunca ves y pulsa Listo.",
  'Hide the groups you never watch. Later: Settings > Playlist Manager > your playlist > Group Management.':
      "Oculta los grupos que nunca ves. Más adelante: Ajustes > Gestor de listas > tu lista > Gestión de grupos.",
  'Where do you want the tabs?': "¿Dónde quieres las pestañas?",
  'Live TV, Movies, TV Shows and the other tabs: in a column on the left, or in a pill along the top. The pill can also slide away while you browse (Up brings it back).':
      "TV en vivo, Películas, Series y las demás pestañas: en una columna a la izquierda o en una píldora arriba. La píldora también puede esconderse mientras navegas (Arriba la devuelve).",
  'How big should things be?': "¿De qué tamaño?",
  'Compact fits more on screen. Large has bigger text and rows, easier to read from the couch.':
      "Compacto cabe más en pantalla. Grande tiene texto y filas más grandes, más fáciles de leer desde el sofá.",
  'Pick a colour': "Elige un color",
  'News': "Las noticias",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File. From phone lets you type it all on your phone.':
      "Elige lo que te dio tu proveedor: Xtream Codes (servidor, usuario, contraseña), una M3U URL o un Archivo. Desde el teléfono te deja escribirlo todo en tu teléfono.",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File.':
      "Elige lo que te dio tu proveedor: Xtream Codes (servidor, usuario, contraseña), una M3U URL o un Archivo.",
  'Add your playlist': "Añade tu lista",
  'A playlist is what your TV provider gave you: an Xtream login (server, username and password), an M3U link, or a file. VesperTV comes with no channels of its own: everything you watch comes from your playlist.':
      "Una lista es lo que te dio tu proveedor de TV: un acceso Xtream (servidor, usuario y contraseña), un enlace M3U o un archivo. VesperTV no trae canales propios: todo lo que ves viene de tu lista.",
  'Add another playlist': "Añadir otra lista",
  'Add a playlist': "Añadir una lista",
  'You already have 1 playlist.': "Ya tienes 1 lista.",
  'You already have {n} playlists.': "Ya tienes {n} listas.",
  'No playlist was added. Try again, or skip this part and add one later in Settings > Playlist Manager.':
      "No se añadió ninguna lista. Inténtalo de nuevo, o salta esta parte y añade una más tarde en Ajustes > Gestor de listas.",
  "I'll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before.":
      "Te guiaré para añadir tu lista, configurarla y ajustar la app. Cualquier parte se puede saltar y Atrás vuelve a la página anterior.",
  "Let's start": "Empecemos",
  'Not now': "Ahora no",
  'Setup walkthrough': "Guía de configuración",
  'Playlist, groups, the look and more, step by step':
      "Lista, grupos, el aspecto y más, paso a paso",
  // First-setup walkthrough: profile, home and Sports Trak pages.
  "A kids profile only shows the groups you allow, and its settings ask for your PIN.":
      "Un perfil infantil solo muestra los grupos que permites, y sus ajustes piden tu PIN.",
  "Add a kids profile":
      "Añadir un perfil infantil",
  "Add a team, then hold OK on a team in the standings to follow it. Back when you are done.":
      "Añade un equipo y mantén OK sobre un equipo de la clasificación para seguirlo. Atrás cuando termines.",
  "Add another kids profile":
      "Añadir otro perfil infantil",
  "Add another profile":
      "Añadir otro perfil",
  "Add leagues from the bank. OK shows or hides one of yours; hold OK to make it your favourite or send it back. Back when you are done.":
      "Añade ligas desde el banco. OK muestra u oculta una de las tuyas; mantén OK para hacerla tu favorita o devolverla. Atrás cuando termines.",
  "Choose a wallpaper":
      "Elegir un fondo de pantalla",
  "Choose leagues":
      "Elegir ligas",
  "Choose my teams":
      "Elegir mis equipos",
  "Choose rows":
      "Elegir filas",
  "Choose what you see when VesperTV opens.":
      "Elige lo que ves al abrir VesperTV.",
  "Edit my profile":
      "Editar mi perfil",
  "Follow your teams to see their next games and scores first, and get a reminder when they play.":
      "Sigue a tus equipos para ver primero sus próximos partidos y resultados, y recibir un recordatorio cuando jueguen.",
  "Give your profile a name and a picture. Each profile keeps its own favourites, history and settings.":
      "Dale un nombre y una imagen a tu perfil. Cada perfil guarda sus propios favoritos, historial y ajustes.",
  "Give yourself a name and a picture, and choose what VesperTV shows first when it opens.":
      "Ponte un nombre y una imagen, y elige lo que VesperTV muestra primero al abrirse.",
  "Home shows rows: your recent channels, favourites, movies and more. Choose the ones you want to see.":
      "Inicio muestra filas: tus canales recientes, favoritos, películas y más. Elige las que quieres ver.",
  "How VesperTV starts":
      "Cómo arranca VesperTV",
  "Is there a child watching?":
      "¿Hay algún niño viendo?",
  "Live scores, schedules and standings for the leagues you follow, with the channel showing each game. Choose the leagues you want to see.":
      "Resultados en directo, calendarios y clasificaciones de las ligas que sigues, con el canal que emite cada partido. Elige las ligas que quieres ver.",
  "Name the kids profile and pick a colour, then create it. Back when you are done.":
      "Pon nombre al perfil infantil y elige un color; luego créalo. Atrás cuando termines.",
  "Name the new profile and create it. Back when you are done.":
      "Pon nombre al nuevo perfil y créalo. Atrás cuando termines.",
  "Open Sports Trak on":
      "Abrir Sports Trak en",
  "Open VesperTV on":
      "Abrir VesperTV en",
  "Pick a picture, or send one from your phone. Back when you are done.":
      "Elige una imagen o envía una desde tu teléfono. Atrás cuando termines.",
  "Put a picture of your own behind Home. You can send it from your phone. This is optional.":
      "Pon una imagen tuya detrás de Inicio. Puedes enviarla desde tu teléfono. Es opcional.",
  "Set up a profile and a home screen?":
      "¿Configurar un perfil y una pantalla de inicio?",
  "Set up my profile":
      "Configurar mi perfil",
  "Skip it":
      "Omitirlo",
  "Skip the profile setup?":
      "¿Omitir la configuración del perfil?",
  "Start on all your leagues, or on one favourite league. You can change this any time in Settings.":
      "Empieza en todas tus ligas o en una liga favorita. Puedes cambiarlo cuando quieras en Ajustes.",
  "Switch off the rows you do not want. Back when you are done.":
      "Desactiva las filas que no quieras. Atrás cuando termines.",
  "Type your name and save it, then pick a picture: send one from your phone or choose a photo. Back when you are done.":
      "Escribe tu nombre y guárdalo; luego elige una imagen: envía una desde tu teléfono o elige una foto. Atrás cuando termines.",
  "You can do this later in Settings > Profiles.":
      "Podrás hacerlo más tarde en Ajustes > Perfiles.",
  "Your profile":
      "Tu perfil",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Start a sync here, or join one with its link code. Press Back to go on.":
      "Inicia una sincronización aquí, o únete a una con su código de enlace. Pulsa Atrás para continuar.",
  "VesperTV on another device too?":
      "¿VesperTV también en otro dispositivo?",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Link one later with its code in Settings > Backup & devices > Sync.":
      "La sincronización mantiene iguales tus listas, favoritos, ajustes y dónde lo dejaste en cada dispositivo enlazado. Enlaza otro más tarde con su código en Ajustes > Copia y dispositivos > Sincronización.",
  "Set up Sync":
      "Configurar la sincronización",
  "Skip devices":
      "Omitir dispositivos",
  "Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.":
      "Reproducir en la TV: mantén pulsado un canal, una película o un episodio en este teléfono y elige Reproducir en la TV para verlo en una TV con VesperTV.",
  "Your remote":
      "Tu mando",
  "A few things that make the remote nicer. All of them are optional and stay in Settings.":
      "Algunas cosas que hacen el mando más cómodo. Todas son opcionales y se quedan en Ajustes.",
  "Scan the code with your phone for every remote move. Press Back to go on.":
      "Escanea el código con tu teléfono para ver todos los gestos del mando. Pulsa Atrás para continuar.",
  "Give a spare button on your remote a job. Press Back to go on.":
      "Dale una función a un botón libre de tu mando. Pulsa Atrás para continuar.",
  "How full the guide is shows here once your channels load.":
      "Aquí verás cuánta guía tienen tus canales cuando se carguen.",
  "{n} of {m} channels have a guide.":
      "{n} de {m} canales tienen guía.",
  "Your playlist's own guide loads by itself and updates on its own. It shows what is on now and next on each channel.":
      "La guía de tu lista se carga y se actualiza sola. Muestra qué hay ahora y después en cada canal.",
  "Skip TV guide":
      "Omitir la guía de TV",
  "Tick the countries you want, pick Add, then press Back to go on.":
      "Marca los países que quieras, elige Añadir y pulsa Atrás para continuar.",
  "Only {p} % of your channels have a guide. Free guides by country can fill many of the others: the countries your groups name are ticked already.":
      "Solo el {p} % de tus canales tiene guía. Las guías gratuitas por país pueden completar muchos más: los países que nombran tus grupos ya están marcados.",
  "Add free guides":
      "Añadir guías gratuitas",
  "Guide updates":
      "Actualizaciones de la guía",
  "How often the guide downloads again. Every 12 hours suits most playlists; a slow box is happier with fewer updates.":
      "Cada cuánto se vuelve a descargar la guía. Cada 12 horas va bien para la mayoría de listas; un equipo lento prefiere menos actualizaciones.",
  "The guide and your playlists stay fresh overnight, ready when you open the app.":
      "La guía y tus listas se mantienen al día por la noche, listas cuando abras la app.",
  "Your own media server: Jellyfin, Emby, Plex or Silo.":
      "Tu propio servidor multimedia: Jellyfin, Emby, Plex o Silo.",
  "A V-Musik server: an Android box or computer with VesperTV shares its V-Musik. Add its address like a Jellyfin server.":
      "Un servidor V-Musik: un equipo Android u ordenador con VesperTV comparte su V-Musik. Añade su dirección como un servidor Jellyfin.",
  "Trakt or Simkl: your watch list and what you watched, as rows.":
      "Trakt o Simkl: tu lista por ver y lo que has visto, en filas.",
  "Media Hub plays films and shows from sources you add yourself. VesperTV comes with no content of its own. You can add them now or later in Settings > Media Hub sources.":
      "Media Hub reproduce películas y series de fuentes que añades tú. VesperTV no incluye contenido propio. Puedes añadirlas ahora o más tarde en Ajustes > Fuentes de Media Hub.",
  "Skip Media Hub":
      "Omitir Media Hub",
  "Add a source, then press Back to go on.":
      "Añade una fuente y pulsa Atrás para continuar.",
  "When you are done here, press Back to go on.":
      "Cuando termines aquí, pulsa Atrás para continuar.",
  "Skip V-Musik":
      "Omitir V-Musik",
  "A longer swipe moves the selection: a light touch does nothing.":
      "Hace falta un deslizamiento más largo para mover la selección: un toque ligero no hace nada.",
  "Right for most people. VesperTV starts on this one.":
      "Adecuado para la mayoría. VesperTV empieza con este ajuste.",
  "The lightest touch moves the selection.":
      "El toque más leve mueve la selección.",
  "Try a swipe after picking: it changes at once.":
      "Prueba a deslizar después de elegir: el cambio es inmediato.",
  // Walkthrough: Basic or Advanced (2026-12-12).
  "How do you want to use VesperTV?":
      "¿Cómo quieres usar VesperTV?",
  "Keep it simple, or have everything VesperTV can do. Both play your playlists the same way.":
      "Mantenlo simple o ten todo lo que VesperTV puede hacer. Los dos reproducen tus listas igual.",
  "Basic":
      "Básico",
  "Your typical basic IPTV player":
      "Tu reproductor IPTV básico de siempre",
  "The Universal Media Player":
      "El reproductor multimedia universal",
  "Live TV with the classic compact guide":
      "TV en directo con la guía compacta clásica",
  "Groups that fold away":
      "Grupos que se pliegan",
  "Movies and TV Shows from your playlist":
      "Películas y series de tu lista",
  "A plain look, without Refined finish":
      "Un aspecto sencillo, sin Acabado refinado",
  "No Home, profiles, {sports}, Media Hub or V-Musik":
      "Sin Inicio, perfiles, {sports}, Media Hub ni V-Musik",
  "No Home, profiles, {sports} or Media Hub":
      "Sin Inicio, perfiles, {sports} ni Media Hub",
  "Home with your own rows and profiles":
      "Inicio con tus propias filas y perfiles",
  "{sports}: live scores and the channel for each game":
      "{sports}: resultados en directo y el canal de cada partido",
  "The Media Hub: your own media servers and sources":
      "El Media Hub: tus propios servidores multimedia y fuentes",
  "Multiview: several channels at once":
      "Multiview: varios canales a la vez",
  "V-Musik: your music, in its own tab":
      "V-Musik: tu música, en su propia pestaña",
  "You can switch any time in {place}.":
      "Puedes cambiarlo cuando quieras en {place}.",
  // Playback > Live TV (HVACMike, 2026-12-12).
  "Free the connection when you leave":
      "Liberar la conexión al salir",
  "With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.":
      "Con un canal en directo, VesperTV libera su conexión con tu proveedor 2 minutos después de que salgas de la app con el botón Inicio, para que otra tele u otra app pueda usar tu cuenta. Al volver, el canal se reproduce de nuevo en directo, un poco más lento de lo habitual.",
  "With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.":
      "Con un canal en directo en reproducción, VesperTV libera su conexión con tu proveedor en cuanto sales de la app (el botón TV, otra app, el salvapantallas), para que otra tele u otra app pueda usar tu cuenta. Al volver, el canal se reproduce de nuevo en directo.",
  // Apple parity: on-screen updates, network recordings on Home (2026-12-12).
  "Update while VesperTV is not in use":
      "Actualizar cuando VesperTV no está en uso",
  "While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Cuando VesperTV sigue en pantalla sin que nadie lo use, la guía y tus listas se actualizan según su horario habitual, listas para cuando vuelvas. Nunca mientras algo se reproduce, se graba o suena V-Musik, ni durante 30 minutos tras usar el mando.",
  "The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.":
      "Las últimas grabaciones de tu carpeta de red, en una fila de Inicio. OK reproduce una. Solo para este perfil.",
  // Posters > Make it your own (2026-12-12).
  "Posters":
      "Pósteres",
  "Vertical":
      "Verticales",
  "Wide (16:9)":
      "Anchos (16:9)",
  "Make it your own…":
      "Personalízalo…",
  "Card size, rounded corners, spacing and titles":
      "Tamaño de las tarjetas, esquinas redondeadas, espaciado y títulos",
  "How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.":
      "Cómo se ven las películas y series en filas y cuadrículas. Anchos: tarjetas 16:9 más grandes con la imagen de fondo; un título sin ella muestra su póster hasta que el proveedor la envíe. Solo para este perfil.",
  "Card size":
      "Tamaño de las tarjetas",
  "Rounded corners":
      "Esquinas redondeadas",
  "Card width":
      "Ancho de las tarjetas",
  "Card height":
      "Alto de las tarjetas",
  "Card spacing":
      "Espacio entre tarjetas",
  "Show titles":
      "Mostrar títulos",
  "Reset to default":
      "Restablecer",
  "Apply":
      "Aplicar",
  "Discard":
      "Descartar",
  "Apply your changes?":
      "¿Aplicar los cambios?",
  "Title {n}":
      "Título {n}",
  "{count} per row · {gap} px between cards":
      "{count} por fila · {gap} px entre tarjetas",
  "Square":
      "Rectas",
  "{n} px":
      "{n} px",
  "Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.":
      "Los cambios se ven primero aquí. Aplicar los lleva a todas las filas y cuadrículas de películas y series, para este perfil.",
  // V-Musik: Personalize (2026-12-12).
  "Personalize":
      "Personalizar",
  "Make V-Musik yours":
      "Haz tuyo V-Musik",
  "Step {n} of {total}":
      "Paso {n} de {total}",
  "Genres":
      "Géneros",
  "Pick the kinds of music you like.":
      "Elige los tipos de música que te gustan.",
  "Optional: countries whose charts and artists you want to see.":
      "Opcional: países cuyas listas y artistas quieres ver.",
  "Pick artists you like: their songs and stations fill your Home.":
      "Elige artistas que te gusten: sus canciones y emisoras llenan tu Inicio.",
  "Search for an artist":
      "Buscar un artista",
  "{n} picked":
      "{n} elegidos",
  "No artists found.":
      "No se encontraron artistas.",
  "Search for an artist you like.":
      "Busca un artista que te guste.",
  "Pick genres, artists and countries you like: Home starts from them.":
      "Elige géneros, artistas y países que te gusten: el Inicio parte de ellos.",
  "Your artists":
      "Tus artistas",
  "From your picks":
      "De tus elecciones",
  "Based on your picks":
      "Según tus elecciones",
  "Top in {country}":
      "Top en {country}",
  "Pick genres, artists and countries you like":
      "Elige géneros, artistas y países que te gusten",
  "Genres: {n}":
      "Géneros: {n}",
  "Artists: {n}":
      "Artistas: {n}",
  "{range} (shown as SDR)": "{range} (mostrado en SDR)",
  // V-Musik Home chips switch (2026-12-12).
  "My genres":
      "Mis géneros",
  // Stream sources: Same show (2026-12-12).
  "Also on":
      "También en",
  "Up/Down: browse · OK: watch · Left: sources":
      "Arriba/Abajo: explorar · OK: ver · Izquierda: fuentes",
  "No other channel shows this now.":
      "Ningún otro canal lo emite ahora.",
  "Load more ({n} more)":
      "Cargar más ({n} más)",
  "Same episode":
      "Mismo episodio",
  // Movies / TV Shows: their own search (2026-12-12).
  'Show results in a grid': 'Mostrar los resultados en cuadrícula',
  'Show results in rows': 'Mostrar los resultados en filas',
  "Search Movies":
      "Buscar películas",
  "Search TV Shows":
      "Buscar series",
  // Movies / TV Shows: search in the section (2026-12-12).
  "{n} movies":
      "{n} películas",
  "{n} shows":
      "{n} series",
  "No movies match this search.":
      "Ninguna película coincide con esta búsqueda.",
  "No shows match this search.":
      "Ninguna serie coincide con esta búsqueda.",
  // TV PiP (2026-12-13)
  "PiP couldn't start on this box.":
      "El PiP no se ha podido iniciar en este dispositivo.",
  "Back to VesperTV":
      "Volver a VesperTV",
  "Close PiP":
      "Cerrar PiP",
  "Move to another corner":
      "Mover a otra esquina",
  "Open the page":
      "Abrir la página",
  "PiP closed: another app took the video decoder.":
      "PiP cerrado: otra aplicación tomó el decodificador de vídeo.",
  "PiP keeps the picture in a corner over your other apps, which Android only allows once VesperTV has \"Display over other apps\": turn it on for VesperTV on the next page, then press PiP again.":
      "El PiP mantiene la imagen en una esquina sobre tus otras aplicaciones, algo que Android solo permite cuando VesperTV tiene \"Mostrar sobre otras aplicaciones\": actívalo para VesperTV en la página siguiente y vuelve a pulsar PiP.",
  "PiP window":
      "Ventana PiP",
  "Playing in PiP":
      "Reproduciendo en PiP",
  "Press Home to leave VesperTV. OK on the channel brings it back to full screen.":
      "Pulsa Inicio para salir de VesperTV. OK en el canal lo devuelve a pantalla completa.",
  "Size":
      "Tamaño",
  "Sound off":
      "Sonido desactivado",
  "Sound on":
      "Sonido activado",
  "This box has no page to allow Display over other apps, so PiP can't work on it.":
      "Este dispositivo no tiene una página para permitir mostrar sobre otras aplicaciones, así que el PiP no puede funcionar en él.",
  "VesperTV PiP":
      "VesperTV PiP",
  "Voice typing didn't work. Try again, or type.":
      "La escritura por voz no ha funcionado. Inténtalo de nuevo o escribe.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols, and its microphone key types what you say. You can change it in Settings > Advanced > Device fixes.":
      "El teclado de VesperTV escribe con el mando: letras, números y símbolos, y su tecla de micrófono escribe lo que dices. Puedes cambiarlo en Ajustes > Avanzado > Arreglos de dispositivo.",
  "Letters, numbers, symbols, and a microphone key where the box can type by voice":
      "Letras, números, símbolos y una tecla de micrófono si el aparato permite escribir por voz",
  "Letters, numbers and symbols. Fire TV gives apps no voice typing: for the remote's microphone, keep the TV keyboard":
      "Letras, números y símbolos. Fire TV no da escritura por voz a las apps: para el micrófono del mando, quédate con el teclado de la tele",
  // Frost theme (2026-12-14).
  "Frost theme": "Tema escarchado",
  "Frosted glass panels over a soft glow in your theme colours, or over your Home wallpaper. Just for this profile.":
      "Paneles de vidrio esmerilado sobre un brillo suave con los colores de tu tema, o sobre tu fondo de Inicio. Solo para este perfil.",
  "Remote: {phone}":
      "Mando: {phone}",
  "Allow {phone} to control VesperTV on this TV?":
      "¿Permitir que {phone} controle VesperTV en este televisor?",
  "Connecting to {tv}…":
      "Conectando con {tv}…",
  "{tv} didn't allow this phone":
      "{tv} no ha permitido este teléfono",
  "{tv} is asking about another phone. Try again.":
      "{tv} está preguntando por otro teléfono. Inténtalo de nuevo.",
  "Pick a profile on {tv} first":
      "Elige primero un perfil en {tv}",
  "Turn on Play on TV on {tv}":
      "Activa «Reproducir en la TV» en {tv}",
  "Not on the same Wi-Fi as {tv}":
      "No está en la misma Wi-Fi que {tv}",
  "Add to Home screen":
      "Añadir a la pantalla de inicio",
  "This phone's home screen doesn't take shortcuts":
      "La pantalla de inicio de este teléfono no admite accesos directos",
  "Choose a TV":
      "Elegir una TV",
  "No TV found on this Wi-Fi. Open VesperTV on your TV.":
      "No se ha encontrado ninguna TV en esta Wi-Fi. Abre VesperTV en tu TV.",
  "Sections":
      "Secciones",
  "Edit order":
      "Editar el orden",
  "Options":
      "Opciones",
  "Recall":
      "Recientes",
  "Round trip":
      "Ida y vuelta",
  "Press to TV":
      "Pulsación → TV",
  "Keep at least two tabs":
      "Deja al menos dos pestañas",
  "The same order as the tabs on the TV. Drag a tab under \"In More\" to put it in More.":
      "El mismo orden que las pestañas de la TV. Arrastra una pestaña bajo «En Más» para ponerla en Más.",
  "In More":
      "En Más",
  "Nothing is playing on the TV":
      "No se está reproduciendo nada en la TV",
  "Arrows and OK":
      "Flechas y OK",
  "Type for the TV":
      "Escribe para la TV",
  "Typing on the TV":
      "Escribiendo en la TV",
  "Drive VesperTV on your TV from this phone":
      "Controla VesperTV en tu TV desde este teléfono",
  "Enter the TV's address":
      "Introducir la dirección de la TV",
  "Full screen on the TV":
      "Pantalla completa en la TV",
  "Add this page to your Home screen to keep the remote one tap away.":
      "Añade esta página a tu pantalla de inicio para tener el mando a un toque.",
  "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.":
      "No se puede conectar con la TV. ¿Está VesperTV abierto en ella? Si su dirección cambió, vuelve a escanear su código QR.",
  "Scan the QR code on your TV: Settings > Backup & devices > Vesper Remote.":
      "Escanea el código QR de tu TV: Ajustes > Copia y dispositivos > Vesper Remote.",
  "This TV no longer knows this phone. Scan the QR code on the TV again.":
      "Esta TV ya no reconoce este teléfono. Vuelve a escanear el código QR de la TV.",
  "This is another TV. Scan the QR code on the TV you want to use.":
      "Es otra TV. Escanea el código QR de la TV que quieres usar.",
  "Vesper Remote uses the Play on TV switch, which is off on this TV.":
      "Vesper Remote usa el interruptor Reproducir en la TV, que está desactivado en esta TV.",
  "Turn on Play on TV":
      "Activar Reproducir en la TV",
  "Connect this TV to Wi-Fi to use Vesper Remote.":
      "Conecta esta TV al Wi-Fi para usar Vesper Remote.",
  "Scan with your phone's camera: it becomes this TV's remote, no app needed.":
      "Escanea con la cámara del teléfono: se convierte en el mando de esta TV, sin aplicación.",
  "Your phone and this TV on the same Wi-Fi. Add the page to the phone's Home screen to keep it.":
      "Tu teléfono y esta TV en el mismo Wi-Fi. Añade la página a la pantalla de inicio del teléfono para conservarla.",
  "Vesper Remote uses the Play on TV switch, which is off on this computer.":
      "Vesper Remote usa el interruptor Reproducir en la TV, que está desactivado en este ordenador.",
  "Connect this computer to your home network to use Vesper Remote.":
      "Conecta este ordenador a tu red doméstica para usar Vesper Remote.",
  "Scan with your phone's camera: it becomes this computer's remote, no app needed.":
      "Escanea con la cámara del teléfono: se convierte en el mando de este ordenador, sin aplicación.",
  "Your phone and this computer on the same home network. Add the page to the phone's Home screen to keep it.":
      "Tu teléfono y este ordenador en la misma red doméstica. Añade la página a la pantalla de inicio del teléfono para conservarla.",
  "Windows may ask the first time: allow VesperTV on private networks.":
      "Puede que Windows pregunte la primera vez: permite VesperTV en redes privadas.",
  "Each code is new: every phone keeps its own. Play on TV > Forget allowed phones removes them.":
      "Cada código es nuevo: cada teléfono conserva el suyo. Reproducir en la TV > Olvidar teléfonos permitidos los elimina.",
  "Your phone as the remote: scan a code, no app needed":
      "Tu teléfono como mando: escanea un código, sin aplicación",
  // Setup through a phone (General).
  "A PIN for the TV (4 digits): it keeps the kids profile closed":
      "Un PIN para la TV (4 dígitos): mantiene cerrado el perfil infantil",
  "A child watches too: add a kids profile":
      "También mira un niño: añade un perfil infantil",
  "Add a playlist first.":
      "Primero añade una lista.",
  "Add the playlist":
      "Añadir la lista",
  "All set!":
      "¡Todo listo!",
  "Basic or Advanced":
      "Básico o avanzado",
  "Checking the playlist…":
      "Comprobando la lista…",
  "Checking with your provider…":
      "Comprobando con tu proveedor…",
  "Connect this TV to Wi-Fi first.":
      "Primero conecta esta TV al Wi-Fi.",
  "Done with groups":
      "Grupos terminados",
  "EPG (XMLTV) URL (optional)":
      "URL de EPG (XMLTV) (opcional)",
  "Each choice shows on the TV at once.":
      "Cada elección se ve en la TV al instante.",
  "Enjoy VesperTV. Everything is in Settings on the TV.":
      "Disfruta de VesperTV. Todo está en Ajustes, en la TV.",
  "Finish":
      "Terminar",
  "Finish closes the setup on the TV. Everything stays in Settings there.":
      "Terminar cierra la configuración en la TV. Todo queda en Ajustes.",
  "Hide the groups you never watch: a shorter guide, faster on small boxes. Nothing is deleted.":
      "Oculta los grupos que nunca ves: una guía más corta y más rápida en cajas pequeñas. No se borra nada.",
  "It opens in a new tab. Come back to this one when you are done.":
      "Se abre en una pestaña nueva. Vuelve a esta cuando termines.",
  "M3U playlist URL":
      "URL de la lista M3U",
  "Open the groups page":
      "Abrir la página de grupos",
  "Pick at least one league.":
      "Elige al menos una liga.",
  "Scan the QR code on the TV: its setup walkthrough > Set up through my phone.":
      "Escanea el código QR de la TV: su guía de configuración > Configurar con mi teléfono.",
  "Scan with your phone's camera, on the same Wi-Fi. The whole setup is on the phone, and each step happens here at once.":
      "Escanea con la cámara de tu teléfono, en el mismo Wi-Fi. Toda la configuración se hace en el teléfono y cada paso se aplica aquí al instante.",
  "Set up through my phone":
      "Configurar con mi teléfono",
  "Set up through your phone":
      "Configurar con tu teléfono",
  "Setup through your phone uses the Play on TV switch, which is off on this device.":
      "La configuración con tu teléfono usa el interruptor Reproducir en la TV, que está desactivado en este dispositivo.",
  "Something went wrong. Try again.":
      "Algo salió mal. Inténtalo de nuevo.",
  "The PIN is 4 digits.":
      "El PIN tiene 4 dígitos.",
  "The TV and this page change at once.":
      "La TV y esta página cambian a la vez.",
  "The TV did not answer. Try again.":
      "La TV no respondió. Inténtalo de nuevo.",
  "The TV's PIN":
      "El PIN de la TV",
  "The child's name":
      "El nombre del niño",
  "The leagues you follow: live scores and the channel for each game.":
      "Las ligas que sigues: resultados en vivo y el canal de cada partido.",
  "The setup is closed on {tv}. Pick Set up through my phone on its first setup page to go on.":
      "La configuración está cerrada en {tv}. Elige Configurar con mi teléfono en su primera página de configuración para continuar.",
  "Type a name.":
      "Escribe un nombre.",
  "Use the remote instead":
      "Usar el mando en su lugar",
  "What VesperTV shows when it starts.":
      "Lo que VesperTV muestra al iniciar.",
  "What the kids profile can watch is picked on the TV: Settings > Profiles.":
      "Lo que puede ver el perfil infantil se elige en la TV: Ajustes > Perfiles.",
  "What your provider gave you: an Xtream Codes login or an M3U link. VesperTV comes with no channels.":
      "Lo que te dio tu proveedor: un acceso Xtream Codes o un enlace M3U. VesperTV no incluye canales.",
  "Your name":
      "Tu nombre",
  "Your phone":
      "Tu teléfono",
  "skipped":
      "omitido",
  "{phone} is setting up this TV. Each step shows here.":
      "{phone} está configurando esta TV. Cada paso se muestra aquí.",
  // News (lib/services/news/).
  "Adds a News tab: headlines from public news feeds for your country and region (Settings > News).":
      "Añade una pestaña Noticias: titulares de fuentes de noticias públicas de tu país y región (Ajustes > Noticias).",
  "Adds a News tab: headlines, summaries and pictures from public news feeds (no full articles). OK on a story shows a code to read it on your phone and the live channels from your playlists that carry it.":
      "Añade una pestaña Noticias: titulares, resúmenes e imágenes de fuentes públicas (sin artículos completos). OK en una noticia muestra un código para leerla en tu teléfono y los canales en directo de tus listas que la emiten.",
  "Adds your state, province or region's local news. A region with no outlet of its own reads Google News for that place.":
      "Añade las noticias locales de tu estado, provincia o región. Una región sin medio propio usa Google Noticias para ese lugar.",
  "BREAKING":
      "ÚLTIMA HORA",
  "Breaking news":
      "Última hora",
  "Climate":
      "Clima",
  "Economy":
      "Economía",
  "Entertainment":
      "Entretenimiento",
  "Gaming":
      "Videojuegos",
  "Headlines from public news feeds, by country and region.":
      "Titulares de fuentes de noticias públicas, por país y región.",
  "Health":
      "Salud",
  "Play/Pause: read it or watch it live":
      "Reproducir/Pausa: léela o mírala en directo",
  "National":
      "Nacional",
  "News tab":
      "Pestaña Noticias",
  "No channel for this story in your playlists.":
      "Ningún canal para esta noticia en tus listas.",
  "No stories here right now.":
      "No hay noticias aquí ahora mismo.",
  "Not on a Kids profile":
      "No en un perfil Infantil",
  "OK: read the story · Hold OK: hide this outlet · Outlets and region: Settings > News":
      "OK: leer la noticia · Mantener OK: ocultar este medio · Medios y región: Ajustes > Noticias",
  "Outlets":
      "Medios",
  "Politics":
      "Política",
  "Region":
      "Región",
  "Scan to read the whole story on your phone":
      "Escanea para leer la noticia completa en tu teléfono",
  "Science":
      "Ciencia",
  "Tech":
      "Tecnología",
  "This device's country":
      "El país de este dispositivo",
  "Top stories":
      "Principales",
  "Topics":
      "Temas",
  "Where":
      "Dónde",
  "While VesperTV is open, a small pop-up at the top left when three or more of your outlets put the same story at the top within half an hour. It never takes the remote.":
      "Mientras VesperTV está abierto, un pequeño aviso arriba a la izquierda cuando tres o más de tus medios ponen la misma noticia arriba en media hora. Nunca toma el mando.",
  "Whole country":
      "Todo el país",
  "just now":
      "ahora mismo",
  "{n} h ago":
      "hace {n} h",
  "{n} min ago":
      "hace {n} min",
  "{outlet} hidden. Settings > News brings it back.":
      "{outlet} oculto. Ajustes > Noticias lo devuelve.",
  // The App Store subscription (lib/services/app_purchase.dart).
  "VesperTV subscription":
      "Suscripción a VesperTV",
  "Watch your own playlists, guide, Media Hub and Sports Trak on your iPhone, iPad and Apple TV.":
      "Mira tus propias listas, la guía, Media Hub y Sports Trak en tu iPhone, iPad y Apple TV.",
  "Loading prices…":
      "Cargando precios…",
  "The App Store didn't answer. Check the network and try again.":
      "La App Store no respondió. Revisa la red e inténtalo de nuevo.",
  "Start the free trial":
      "Empezar la prueba gratuita",
  "{trial}, then {renewal}.":
      "{trial}, luego {renewal}.",
  "Subscribe for {renewal}":
      "Suscribirse por {renewal}",
  "Lifetime for {price}":
      "De por vida por {price}",
  "Lifetime: pay once, no renewals.":
      "De por vida: un solo pago, sin renovaciones.",
  "Restore Purchases":
      "Restaurar compras",
  "Manage subscription":
      "Gestionar suscripción",
  "Terms of Use":
      "Condiciones de uso",
  "Privacy Policy":
      "Política de privacidad",
  "Thank you! Enjoy VesperTV.":
      "¡Gracias! Disfruta de VesperTV.",
  "Waiting for approval. VesperTV opens up once it is approved.":
      "Esperando aprobación. VesperTV se abre en cuanto se apruebe.",
  "Nothing to restore on this Apple Account.":
      "No hay nada que restaurar en esta cuenta de Apple.",
  "On Apple TV: Settings > Users and Accounts > your account > Subscriptions.":
      "En el Apple TV: Ajustes > Usuarios y cuentas > tu cuenta > Suscripciones.",
  "Scan to read it on your phone":
      "Escanea para leerlo en tu teléfono",
  "Payment is charged to your Apple Account. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the period. Manage or cancel it in your Apple Account settings.":
      "El pago se carga a tu cuenta de Apple. La suscripción se renueva automáticamente salvo que se cancele al menos 24 horas antes del final del periodo. Gestiónala o cancélala en los ajustes de tu cuenta de Apple.",
  "{n}-day free trial":
      "Prueba gratuita de {n} días",
  "{n}-week free trial":
      "Prueba gratuita de {n} semanas",
  "{n}-month free trial":
      "Prueba gratuita de {n} meses",
  "{n}-year free trial":
      "Prueba gratuita de {n} años",
  "{price} a year":
      "{price} al año",
  "{price} a month":
      "{price} al mes",
  "{price} a week":
      "{price} a la semana",
  "Not subscribed":
      "Sin suscripción",
  "Lifetime: thank you!":
      "De por vida: ¡gracias!",
  "Subscribed":
      "Suscrito",
  "Free trial until {date}":
      "Prueba gratuita hasta el {date}",
  "Subscribed until {date}":
      "Suscrito hasta el {date}",
  "Videos play with the VesperTV subscription. Start the free trial with Subscription below, or later from Settings > Help.":
      "Los vídeos se reproducen con la suscripción a VesperTV. Empieza la prueba gratuita con Suscripción, abajo, o más tarde en Ajustes > Ayuda.",
  "Subscription":
      "Suscripción",
  "Purchases are turned off on this device (Screen Time).":
      "Las compras están desactivadas en este dispositivo (Tiempo de uso).",
  "Open Settings > your name > Subscriptions.":
      "Abre Ajustes > tu nombre > Suscripciones.",
  "Regions in {country}":
      "Regiones: {country}",
  "Adds this state, province or region's local news. Pick as many as you like. A region with no outlet of its own reads Google News for that place.":
      "Añade las noticias locales de este estado, provincia o región. Elige tantas como quieras. Una región sin medio propio usa Google Noticias para ese lugar.",
  "Regions in other countries":
      "Regiones de otros países",
  "Add a region from another country":
      "Añadir una región de otro país",
  "For a region across a border: its local news joins your feed, your country stays the main one.":
      "Para una región al otro lado de una frontera: sus noticias locales se suman, tu país sigue siendo el principal.",
  "Read the full story":
      "Leer la noticia completa",
  "This story can't be shown here, scan to read it on your phone.":
      "Esta noticia no se puede mostrar aquí, escanea para leerla en tu teléfono.",
  "Read on {outlet}":
      "Leer en {outlet}",
  "PiP window style":
      "Estilo de la ventana PiP",
  "How the player's PiP plays over other apps. Automatic: VesperTV's own window when the box allows Display over other apps, else Android's picture in picture. Google TV's home screen hides VesperTV's window: pick Android's picture in picture there.":
      "Cómo se reproduce el PiP del reproductor sobre otras apps. Automático: la ventana de VesperTV cuando el dispositivo permite Mostrar sobre otras apps; si no, el picture-in-picture de Android. La pantalla de inicio de Google TV oculta la ventana de VesperTV: elija allí el picture-in-picture de Android.",
  "VesperTV's window":
      "La ventana de VesperTV",
  "Android's picture in picture":
      "El picture-in-picture de Android",
  "This box doesn't offer it":
      "Este dispositivo no lo ofrece",
  "On this box: {style}.":
      "En este dispositivo: {style}.",
  "No PiP":
      "Sin PiP",
  "Profiles on this device":
      "Perfiles en este dispositivo",
  "The profile in use stays on this device. Switch to another one first.":
      "El perfil en uso se queda en este dispositivo. Cambia antes a otro.",
  "At least one profile stays on this device.":
      "Al menos un perfil se queda en este dispositivo.",
  "Choose the profiles this device offers in \"Who is watching?\" and on Home. The others stay in the sync: their favourites and watch history keep syncing, and they can be shown here again at any time. A profile made on another device shows here from the next start.":
      "Elige los perfiles que este dispositivo ofrece en «¿Quién está viendo?» y en Inicio. Los demás siguen en la sincronización: sus favoritos e historial se siguen sincronizando y puedes volver a mostrarlos aquí cuando quieras. Un perfil creado en otro dispositivo aparece aquí en el próximo inicio.",
  "Not on this device":
      "No está en este dispositivo",
  "Show here":
      "Mostrar aquí",
  "It is deleted on every device in sync, also where it is not shown.":
      "Se elimina en todos los dispositivos sincronizados, también donde no se muestra.",
  "Show \"{name}\" on this device?":
      "¿Mostrar «{name}» en este dispositivo?",
  "This profile is not on this device. Show it here to switch to it.":
      "Este perfil no está en este dispositivo. Muéstralo aquí para cambiar a él.",
  "Show on this device":
      "Mostrar en este dispositivo",
  "The profile in use stays on this device.":
      "El perfil en uso se queda en este dispositivo.",
  "Off: not in \"Who is watching?\" or on Home here. It keeps syncing.":
      "Desactivado: no aparece en «¿Quién está viendo?» ni en Inicio aquí. Se sigue sincronizando.",
  "Read it":
      "Leer en voz alta",
  "Stop reading":
      "Dejar de leer",
  "Volume up":
      "Subir volumen",
  "Volume down":
      "Bajar volumen",
  "Muted":
      "Silenciado",
  'Box volume':
      "Volumen del dispositivo",
  'VesperTV volume':
      "Volumen de VesperTV",
  "VesperTV's volume: {n}%":
      "Volumen de VesperTV: {n} %",
  "VesperTV's sound is off":
      "El sonido de VesperTV está apagado",
  'Show on its own row': 'Mostrar en su propia fila',
  'Its games of the next 7 days in {tab}, every competition':
      'Sus partidos de los próximos 7 días en {tab}, todas las competiciones',
  'Touch pad': 'Panel táctil',
  'D-pad': 'Cruceta',
  'Swipe to move, tap for OK': 'Desliza para moverte, toca para OK',
  "This channel's protection (DRM) couldn't be opened on this device, so its picture can't play. Check that your playlist's keys for it are current; if another app plays it here, please report it with a photo of the technical details below.":
      "La protección (DRM) de este canal no se pudo abrir en este dispositivo, así que su imagen no se puede reproducir. Comprueba que las claves de tu lista para él estén al día; si otra app lo reproduce aquí, repórtalo con una foto de los detalles técnicos de abajo.",
  'This event starts at {time}.': 'Este evento empieza a las {time}.',
  'This event starts tomorrow at {time}.': 'Este evento empieza mañana a las {time}.',
  'This event starts on {date} at {time}.': 'Este evento empieza el {date} a las {time}.',
  // Update content at a set time (ContentUpdateTime).
  'Update content at a set time': 'Actualizar a una hora fija',
  'Every playlist and the guide update at this time each day, on every device of your sync (a few minutes apart). Off: only on the schedule above.': 'Cada lista y la guía se actualizan a esta hora cada día, en todos los dispositivos de tu sincronización (con unos minutos de diferencia). Desactivado: solo según la programación de arriba.',
  'No set time': 'Sin hora fija',
  // Sync: what each device syncs, the mother ship.
  "Its profiles show here once it has synced with this version of VesperTV.": "Sus perfiles se muestran aquí cuando se haya sincronizado con esta versión de VesperTV.",
  "Your playlists, their guides, channel links and content updates.": "Tus listas, sus guías, los enlaces de canales y las actualizaciones de contenido.",
  "Favourites & groups": "Favoritos y grupos",
  "Favourites, hidden and own groups, group colours and channel order.": "Favoritos, grupos ocultos y propios, colores de grupo y orden de canales.",
  "Where you stopped, Continue Watching, the watch list and recent searches.": "Dónde te quedaste, Seguir viendo, la lista para ver y las búsquedas recientes.",
  "The look, tabs, Home rows, the guide and every setting not listed here.": "El aspecto, las pestañas, las filas de Inicio, la guía y cualquier ajuste no listado aquí.",
  "Audio and subtitle choices, the player, Multiview and startup.": "Elecciones de audio y subtítulos, el reproductor, Multivista y el inicio.",
  "Media Hub sources, rows and favourites, and your TMDB key.": "Fuentes, filas y favoritos del Media Hub, y tu clave de TMDB.",
  "Leagues, My Teams, channel picks and alerts.": "Ligas, Mis equipos, canales elegidos y alertas.",
  "Your music library and V-Musik settings.": "Tu biblioteca de música y los ajustes de V-Musik.",
  "Locked by the mother ship.": "Bloqueado por la nave nodriza.",
  "Locked by the mother ship ({name}).": "Bloqueado por la nave nodriza ({name}).",
  "Only the mother ship can change another device.": "Solo la nave nodriza puede cambiar otro dispositivo.",
  "Sync {part} again": "Sincronizar de nuevo: {part}",
  "This device's own {part} will be replaced by the synced one.": "Lo que este dispositivo tiene en «{part}» se sustituirá por la versión sincronizada.",
  "The own {part} of {device} will be replaced by the synced one.": "Lo que {device} tiene en «{part}» se sustituirá por la versión sincronizada.",
  "At least one profile stays on {device}.": "Al menos un perfil se queda en {device}.",
  "Make this the mother ship": "Convertir en nave nodriza",
  "The mother ship can change what every device syncs and lock it. Each device can still change its own unless it is locked.": "La nave nodriza puede cambiar lo que sincroniza cada dispositivo y bloquearlo. Cada dispositivo aún puede cambiar lo suyo, salvo que esté bloqueado.",
  "What this device syncs": "Qué sincroniza este dispositivo",
  "What {device} syncs": "Qué sincroniza {device}",
  "A part that is off keeps the device's own copy: it isn't sent to your other devices and their changes don't arrive there. Profiles, the parental PIN and sync itself always sync.": "Una parte desactivada conserva la copia propia del dispositivo: no se envía a tus otros dispositivos y sus cambios no llegan a él. Los perfiles, el PIN parental y la propia sincronización siempre se sincronizan.",
  "This device is the mother ship": "Este dispositivo es la nave nodriza",
  "Favourites, groups and history then only match playlists added the same way on each device.": "Favoritos, grupos e historial solo coinciden entonces con listas añadidas del mismo modo en cada dispositivo.",
  "Profiles on {device}": "Perfiles en {device}",
  "Lock this device's choices": "Bloquear las elecciones de este dispositivo",
  "It can't change them itself.": "No podrá cambiarlas por sí mismo.",
  "Mother ship": "Nave nodriza",
  "Keeps its own: {parts}": "Conserva lo suyo: {parts}",
  // Settings > Sync, its own category (2026-12-17).
  "Sync is off":
      "La sincronización está desactivada",
  "Sync is full":
      "La sincronización está completa",
  "Syncing…":
      "Sincronizando…",
  "The last sync didn't go through":
      "La última sincronización no se completó",
  "Waiting for the internet":
      "Esperando a Internet",
  "In sync · {time}":
      "Sincronizado · {time}",
  "Every device on this sync. Remove one you no longer use.":
      "Todos los dispositivos de esta sincronización. Quita el que ya no uses.",
  "Who uses VesperTV on this device?":
      "¿Quién usa VesperTV en este dispositivo?",
  "Send this device's changes and get the others' now.":
      "Envía ahora los cambios de este dispositivo y recibe los de los demás.",
  "Add a device":
      "Añadir un dispositivo",
  "Show a code to type or scan on the other device.":
      "Muestra un código para escribir o escanear en el otro dispositivo.",
  "What this device syncs and which profiles it shows.":
      "Lo que sincroniza este dispositivo y los perfiles que muestra.",
  "Where the sync is stored, the recovery code, reset and stop.":
      "Dónde se guarda la sincronización, el código de recuperación, restablecer y detener.",
  "Answer one question to start syncing.":
      "Responde a una pregunta para empezar a sincronizar.",
  "Just me":
      "Solo yo",
  "Only you use VesperTV here. Your setup follows you to your other devices.":
      "Solo tú usas VesperTV aquí. Tu configuración te sigue a tus otros dispositivos.",
  "My household":
      "Mi hogar",
  "Several people use VesperTV here. Everyone's profiles follow to your other devices.":
      "Varias personas usan VesperTV aquí. Los perfiles de todos pasan a tus otros dispositivos.",
  "Turn off a part this device keeps to itself.":
      "Desactiva una parte que este dispositivo guarda para sí.",
  "Which profiles this device shows.":
      "Los perfiles que muestra este dispositivo.",
  "Where the sync is stored":
      "Dónde se guarda la sincronización",
  "The way back in if you lose all your devices. Keep it somewhere safe.":
      "La forma de volver a entrar si pierdes todos tus dispositivos. Guárdalo en un lugar seguro.",
  "Every other device stops syncing until you add it again.":
      "Los demás dispositivos dejan de sincronizar hasta que los vuelvas a añadir.",
  "I have a code from another device":
      "Tengo un código de otro dispositivo",
  "Another device already syncs: join it with its code.":
      "Otro dispositivo ya sincroniza: únete con su código.",
  "On the other device, open Settings > Sync > I have a code from another device.":
      "En el otro dispositivo, abre Ajustes > Sincronización > Tengo un código de otro dispositivo.",
  "This code works for one device, once. Create a new code to add another device.":
      "Este código sirve para un dispositivo, una vez. Crea un código nuevo para añadir otro dispositivo.",
  "Sync is on. Your recovery code is in Settings > Sync > Advanced.":
      "La sincronización está activada. Tu código de recuperación está en Ajustes > Sincronización > Avanzado.",
  "This device can change what every device syncs.":
      "Este dispositivo puede cambiar lo que sincroniza cada dispositivo.",
  "Keep your playlists, favourites, settings and where you stopped the same on every device. No account needed.":
      "Mantén tus listas, favoritos, ajustes y dónde te quedaste iguales en todos tus dispositivos. Sin cuenta.",
  "Press OK to sync now.":
      "Pulsa OK para sincronizar ahora.",
  "Both devices stay up to date. On the other device: Settings > Sync > Add a device, then enter its code here.":
      "Ambos dispositivos se mantienen al día. En el otro dispositivo: Ajustes > Sincronización > Añadir un dispositivo y escribe aquí su código.",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Add one later with its code in Settings > Sync.":
      "La sincronización mantiene tus listas, favoritos, ajustes y dónde te quedaste iguales en cada dispositivo vinculado. Añade uno más tarde con su código en Ajustes > Sincronización.",
  // Settings > Sync > Profiles (2026-12-17).
  "a device":
      "un dispositivo",
  "Update VesperTV on {names} first":
      "Actualiza primero VesperTV en {names}",
  "Syncs with the household":
      "Se sincroniza con el hogar",
  "Its own sync · not synced yet on this device":
      "Su propia sincronización · aún no sincronizado en este dispositivo",
  "Its own sync · {time}":
      "Su propia sincronización · {time}",
  "Its own sync":
      "Su propia sincronización",
  "Its own sync · on 1 device":
      "Su propia sincronización · en 1 dispositivo",
  "Its own sync · on {n} devices":
      "Su propia sincronización · en {n} dispositivos",
  "Each person's favourites, history and look, and the devices they use.":
      "Los favoritos, el historial y el aspecto de cada persona, y los dispositivos que usa.",
  "Sync {name} with the household again":
      "Volver a sincronizar a {name} con el hogar",
  "{name}'s favourites, history and look go back into the household's sync. Their own sync ends on every device.":
      "Los favoritos, el historial y el aspecto de {name} vuelven a la sincronización del hogar. Su propia sincronización termina en todos los dispositivos.",
  "Give {name} their own sync":
      "Dar a {name} su propia sincronización",
  "{name}'s favourites, history and look will sync on their own. {name}'s devices join it by themselves.":
      "Los favoritos, el historial y el aspecto de {name} se sincronizarán por separado. Los dispositivos de {name} se unen solos.",
  "The devices {name} uses, and what each one syncs for them.":
      "Los dispositivos que usa {name} y lo que cada uno sincroniza para esa persona.",
  "Their settings go back into the household's sync.":
      "Sus ajustes vuelven a la sincronización del hogar.",
  "Their favourites, history and look sync on their own.":
      "Sus favoritos, historial y aspecto se sincronizan por separado.",
  "{name}'s devices":
      "Dispositivos de {name}",
  "The devices that show {name}. OK on one: what it syncs for {name}.":
      "Los dispositivos que muestran a {name}. OK en uno: lo que sincroniza para {name}.",
  "this device":
      "este dispositivo",
  "Off for everyone on this device":
      "Desactivado para todos en este dispositivo",
  "Change this on that device, or from the mother ship":
      "Cámbialo en ese dispositivo o desde la nave nodriza",
  "{name}'s own {part} on {device} will be replaced by the synced one.":
      "{part} propio de {name} en {device} se sustituirá por el sincronizado.",
  "Remove {name} from this device":
      "Quitar a {name} de este dispositivo",
  "Remove {name} from {device}":
      "Quitar a {name} de {device}",
  "{name} no longer shows on {device}. Their settings stay in the sync and on their other devices.":
      "{name} ya no aparece en {device}. Sus ajustes siguen en la sincronización y en sus otros dispositivos.",
  "{name} on {device}":
      "{name} en {device}",
  "A part that is off keeps {name}'s own copy on {device}: it isn't sent to {name}'s other devices and their changes don't arrive there.":
      "Una parte desactivada conserva la copia propia de {name} en {device}: no se envía a los otros dispositivos de {name} y sus cambios no llegan ahí.",
  // Settings > Sync > Profiles: sharing (2026-12-17).
  "Shared profile":
      "Perfil compartido",
  "Shared from another home":
      "Compartido desde otro hogar",
  "Change {name}'s key":
      "Cambiar la clave de {name}",
  "Every TV {name} was shared to stops getting {name}'s favourites and history. {name}'s own devices keep working.":
      "Cada TV con la que se compartió {name} deja de recibir los favoritos y el historial de {name}. Los dispositivos de {name} siguen funcionando.",
  "Remove from this TV":
      "Quitar de esta TV",
  "{name} leaves this TV. Nothing changes in {name}'s own home.":
      "{name} sale de esta TV. Nada cambia en el hogar de {name}.",
  "Its settings here go with it. Nothing changes in its own home.":
      "Sus ajustes aquí se van con él. Nada cambia en su hogar.",
  "Share on another TV":
      "Compartir en otra TV",
  "Show a code for a TV in another home: only {name} goes there.":
      "Muestra un código para una TV de otro hogar: solo {name} va allí.",
  "Stops sharing with every other home's TV at once.":
      "Deja de compartir con las TV de los demás hogares a la vez.",
  "Remove {name} from that TV":
      "Quitar a {name} de esa TV",
  "That TV stops getting {name}'s favourites and history. Sharing again needs a new code.":
      "Esa TV deja de recibir los favoritos y el historial de {name}. Para volver a compartir hace falta un código nuevo.",
  "Shared to another home":
      "Compartido con otro hogar",
  "Add a profile from another home":
      "Añadir un perfil de otro hogar",
  "Someone shared their profile with this TV: type its code.":
      "Alguien compartió su perfil con esta TV: escribe su código.",
  "On the other TV: Settings > Sync > Add a profile from another home, then type this code.":
      "En la otra TV: Ajustes > Sincronización > Añadir un perfil de otro hogar y escribe este código.",
  "Switch to {name}":
      "Cambiar a {name}",
  "{name} is on this TV now.":
      "{name} ya está en esta TV.",
  "That profile is already on {max} devices. Remove it from one of them first.":
      "Ese perfil ya está en {max} dispositivos. Quítalo primero de uno de ellos.",
  "Your sync is at its limit of {max} devices. Remove one in Devices to make room.":
      "Tu sincronización ha llegado a su límite de {max} dispositivos. Quita uno en Dispositivos para hacer sitio.",
  "That code is wrong or has expired. Ask for a new one on the other TV.":
      "Ese código es incorrecto o ha caducado. Pide uno nuevo en la otra TV.",
  "Add the profile":
      "Añadir el perfil",
  // Settings > Sync > Profiles: Kids PIN and guardians (2026-12-17).
  "Remove {name}'s PIN":
      "Quitar el PIN de {name}",
  "Leaving {name} then asks this home's PIN only.":
      "Salir de {name} pedirá entonces solo el PIN de este hogar.",
  "Give {name} a PIN first: that home doesn't know yours.":
      "Primero da un PIN a {name}: ese hogar no conoce el tuyo.",
  "Change {name}'s PIN":
      "Cambiar el PIN de {name}",
  "Give {name} their own PIN":
      "Dar a {name} su propio PIN",
  "Asked when leaving {name}, on every TV. This home's PIN works too.":
      "Se pide al salir de {name}, en todas las TV. El PIN de este hogar también sirve.",
  "Guardians":
      "Tutores",
  "a profile":
      "un perfil",
  "None yet":
      "Ninguno todavía",
  "Remove {name} as a guardian":
      "Quitar a {name} como tutor",
  "{name} then needs the PIN to open {kid}'s page.":
      "{name} necesitará entonces el PIN para abrir la página de {kid}.",
  "A guardian can change what {name} may see, {name}'s PIN and key, on any TV, without the PIN.":
      "Un tutor puede cambiar lo que {name} puede ver, el PIN y la clave de {name}, en cualquier TV, sin el PIN.",
  "OK: remove":
      "OK: quitar",
  "Add a guardian":
      "Añadir un tutor",
  "Who looks after {name}?":
      "¿Quién cuida de {name}?",
  // Settings > Sync > Profiles: an old device in the way (2026-12-17).
  "Open Sync > Devices":
      "Abrir Sincronización > Dispositivos",
  // A playlist that belongs to one profile (2026-12-17).
  "Everyone in this home":
      "Todos en este hogar",
  "Just me ({name})":
      "Solo yo ({name})",
  "Belongs to":
      "Pertenece a",
  "Who is this playlist for?":
      "¿Para quién es esta lista?",
  "A playlist for one person shows only on their profile, and goes with them to their other devices.":
      "Una lista para una sola persona solo aparece en su perfil y la acompaña a sus otros dispositivos.",
  // Sync words for a person alone (2026-12-17).
  "Syncs with your devices":
      "Se sincroniza con tus dispositivos",
  "Sync {name} with the others again":
      "Volver a sincronizar a {name} con los demás",
  "{name}'s favourites, history and look go back into the main sync. Their own sync ends on every device.":
      "Los favoritos, el historial y el aspecto de {name} vuelven a la sincronización principal. Su propia sincronización termina en todos los dispositivos.",
  "Their settings go back into the main sync.":
      "Sus ajustes vuelven a la sincronización principal.",
  // AI apps add sources (add_source) and keep only some countries.
  'An AI app wants to add the playlist {name} ({host}).': 'Una app de IA quiere añadir la lista {name} ({host}).',
  'An AI app wants to add the media server {host}.': 'Una app de IA quiere añadir el servidor multimedia {host}.',
  'An AI app wants to sign in to Plex on this TV.': 'Una app de IA quiere iniciar sesión en Plex en esta TV.',
  'An AI app wants to add {count} Media Hub add-ons.': 'Una app de IA quiere añadir {count} complementos al Media Hub.',
  'An AI app wants to hide {count} groups of {playlist}.': 'Una app de IA quiere ocultar {count} grupos de {playlist}.',
  // Settings > Appearance > Live TV > Search in hidden groups (2026-12-17).
  "Search in hidden groups": "Buscar en los grupos ocultos",
  "Search also finds the channels, movies and shows of the groups you hid. Channels you hid one by one and groups locked with the PIN stay out. Never on a Kids profile. Saved for this viewer.":
      "La búsqueda también encuentra los canales, películas y series de los grupos que ocultaste. Los canales ocultados uno a uno y los grupos bloqueados con el PIN quedan fuera. Nunca en un perfil Infantil. Se guarda para este perfil.",
  // The Sync page: tabs and cards, How sync works (2026-12-18).
  "Five short slides, for someone new to sync.":
      "Cinco diapositivas cortas, para quien empieza a sincronizar.",
  "Start syncing":
      "Empezar a sincronizar",
  "New to sync? See how it works":
      "¿Nuevo? Mira cómo funciona",
  "Your sync":
      "Tu sincronización",
  "1 device":
      "1 dispositivo",
  "{n} devices":
      "{n} dispositivos",
  "1 profile":
      "1 perfil",
  "Computer":
      "Ordenador",
  "Device":
      "Dispositivo",
  "VesperTV {version}":
      "VesperTV {version}",
  "Needs the newer VesperTV for profile syncs":
      "Necesita la versión nueva de VesperTV para sincronizar perfiles",
  "What it syncs":
      "Lo que sincroniza",
  "No device limit.":
      "Sin límite de dispositivos.",
  "With your devices":
      "Con tus dispositivos",
  "With the household":
      "Con el hogar",
  "It syncs with the home that shared it.":
      "Se sincroniza con el hogar que lo compartió.",
  "Their favourites, history and look sync on their own, to the devices that show this profile.":
      "Sus favoritos, su historial y su aspecto se sincronizan aparte, con los dispositivos que muestran este perfil.",
  "Their favourites, history and look sync to all your devices.":
      "Sus favoritos, su historial y su aspecto se sincronizan en todos tus dispositivos.",
  "Their favourites, history and look sync with the rest of the household.":
      "Sus favoritos, su historial y su aspecto se sincronizan con el resto del hogar.",
  "On {devices}":
      "En {devices}",
  "Change how {name} syncs":
      "Cambiar cómo se sincroniza {name}",
  "Where it's kept":
      "Dónde se guarda",
  "Recovery":
      "Recuperación",
  "How sync works":
      "Cómo funciona la sincronización",
  "One setup on every device":
      "Una sola configuración en cada dispositivo",
  "Your playlists, favourites and where you stopped watching are the same on each of your devices.":
      "Tus listas, tus favoritos y dónde dejaste de ver son los mismos en cada uno de tus dispositivos.",
  "Adding a device":
      "Añadir un dispositivo",
  "On a device that already syncs, choose Add a device. On the new one, choose I have a code, then type it or scan it.":
      "En un dispositivo que ya sincroniza, elige Añadir un dispositivo. En el nuevo, elige Tengo un código y escríbelo o escanéalo.",
  "A device can keep parts to itself":
      "Un dispositivo puede guardar partes para sí",
  "For example, a phone can keep its own look and still get your playlists and favourites.":
      "Por ejemplo, un teléfono puede mantener su propio aspecto y seguir recibiendo tus listas y favoritos.",
  "A profile syncs with the household, gets its own sync, or is shared with another home.":
      "Un perfil se sincroniza con el hogar, tiene su propia sincronización o se comparte con otro hogar.",
  "Private":
      "Privado",
  "Everything is locked on your devices before it leaves, and the server only keeps it locked. No account. It is kept on VesperTV's server (up to {max} devices) or on your own Tuliprox or Dispatcharr.":
      "Todo se bloquea en tus dispositivos antes de salir, y el servidor solo lo guarda bloqueado. Sin cuenta. Se guarda en el servidor de VesperTV (hasta {max} dispositivos) o en tu propio Tuliprox o Dispatcharr.",
  // Sync: the profile path in the Profiles tab, why sharing waits (2026-12-18).
  "Type the 16-digit code shown on the other home's TV (its Settings > Sync > the Profiles tab > Change how … syncs > Share on another TV).":
      "Escribe el código de 16 dígitos que muestra la TV del otro hogar (Ajustes > Sincronización > pestaña Perfiles > Cambiar cómo se sincroniza … > Compartir en otra TV).",
  "Sharing and their own sync wait for: {device} (needs the newer VesperTV). Update it or remove it in Devices.":
      "Compartir y la sincronización propia esperan a: {device} (necesita la versión nueva de VesperTV). Actualízalo o quítalo en Dispositivos.",
  "Sharing and their own sync wait for: {devices} (they need the newer VesperTV). Update them or remove them in Devices.":
      "Compartir y la sincronización propia esperan a: {devices} (necesitan la versión nueva de VesperTV). Actualízalos o quítalos en Dispositivos.",
  // Settings > Backup & devices > Storage.
  "Clearing posters & pictures…":
      "Borrando carteles e imágenes…",
  "Posters & pictures cleared.":
      "Carteles e imágenes borrados.",
  "No turned-off playlist keeps a catalog here.":
      "Ninguna lista desactivada guarda un catálogo aquí.",
  "Free space from turned-off playlists?":
      "¿Liberar el espacio de las listas desactivadas?",
  "The movies, shows and channel lists of playlists that are turned off (about {size}) are deleted. Turn one back on and it downloads them again at its next content update.":
      "Se borran las películas, series y listas de canales de las listas desactivadas (unos {size}). Si vuelves a activar una, los descarga de nuevo en su próxima actualización de contenido.",
  "Free space":
      "Liberar espacio",
  "Freeing space…":
      "Liberando espacio…",
  "Turned-off playlists cleared.":
      "Listas desactivadas vaciadas.",
  "Compacting the databases…":
      "Compactando las bases de datos…",
  "Not enough free space to compact. Free some space first.":
      "No hay espacio libre suficiente para compactar. Libera espacio primero.",
  "The catalog is too big to compact safely on this device. Free space from turned-off playlists instead.":
      "El catálogo es demasiado grande para compactarlo con seguridad en este dispositivo. Libera el espacio de las listas desactivadas en su lugar.",
  "The databases are already compact.":
      "Las bases de datos ya están compactas.",
  "{size} saved.":
      "{size} liberados.",
  "This device is low on space. The options below can help.":
      "Este dispositivo tiene poco espacio. Las opciones de abajo pueden ayudar.",
  "VesperTV uses {size}.":
      "VesperTV usa {size}.",
  "VesperTV uses {size}. Free on this device: {free}.":
      "VesperTV usa {size}. Libre en este dispositivo: {free}.",
  "Movies & shows catalog":
      "Catálogo de películas y series",
  "Posters & pictures":
      "Carteles e imágenes",
  "Channel lists":
      "Listas de canales",
  "Live pause copy (while a channel plays)":
      "Copia de la pausa en directo (mientras se reproduce un canal)",
  "Clear posters & pictures":
      "Borrar carteles e imágenes",
  "{size}. They download again as they show.":
      "{size}. Se descargan de nuevo al mostrarse.",
  "Free space from turned-off playlists":
      "Liberar el espacio de las listas desactivadas",
  "About {size}. Asks first; their catalog downloads again if you turn one back on.":
      "Unos {size}. Pregunta antes; su catálogo se descarga de nuevo si vuelves a activar una.",
  "Compact the databases now":
      "Compactar las bases de datos ahora",
  "Rebuilds the catalog and guide files without their free space ({size} free inside them). On a big catalog it can take a minute or two.":
      "Reconstruye los archivos del catálogo y de la guía sin su espacio libre ({size} libres dentro). Con un catálogo grande puede tardar uno o dos minutos.",
  "For small devices (off unless you turn them on)":
      "Para dispositivos pequeños (desactivadas salvo que las actives)",
  "Smaller picture cache (about 60 MB)":
      "Caché de imágenes más pequeña (unos 60 MB)",
  "Saves up to {size}. Posters you haven't seen in a while download again when they show, so a row can show empty cards for a moment.":
      "Ahorra hasta {size}. Los carteles que no has visto en un tiempo se descargan de nuevo al mostrarse, así que una fila puede mostrar tarjetas vacías un momento.",
  "Compact automatically when idle":
      "Compactar automáticamente en reposo",
  "Keeps the catalog and guide files small. It runs only when VesperTV isn't in use, and only when it takes a few seconds; a longer one is left to Compact the databases now.":
      "Mantiene pequeños los archivos del catálogo y de la guía. Solo se ejecuta cuando VesperTV no está en uso, y solo si tarda unos segundos; uno más largo se deja para Compactar las bases de datos ahora.",
  "Shorter TV guide":
      "Guía de TV más corta",
  "Catch-up channels keep only the last 2 hours of the guide. Their past programmes come back after the next guide update when you turn this off.":
      "Los canales con catch-up solo guardan las últimas 2 horas de la guía. Sus programas pasados vuelven tras la próxima actualización de la guía cuando desactivas esto.",
  "Saves about {size}. Catch-up channels keep only the last 2 hours of the guide, so their past programmes show no names. For people who don't use catch-up.":
      "Ahorra unos {size}. Los canales con catch-up solo guardan las últimas 2 horas de la guía, así que sus programas pasados no muestran nombre. Para quien no usa el catch-up.",
  "This device is low on space. {path} can help.":
      "Este dispositivo tiene poco espacio. {path} puede ayudar.",
  "What VesperTV keeps on this device, and room to free":
      "Lo que VesperTV guarda en este dispositivo y el espacio que puedes liberar",
  // Own Movies / TV Shows groups, the streaming-service sort.
  "An AI app wants to add {count} titles to your group {group}.":
      "Una app de IA quiere añadir {count} títulos a tu grupo {group}.",
  "An AI app wants to remove {count} titles from your group {group}.":
      "Una app de IA quiere quitar {count} títulos de tu grupo {group}.",
  "An AI app wants to sort {count} titles into groups by streaming service.":
      "Una app de IA quiere ordenar {count} títulos en grupos por servicio de streaming.",
  "An AI app wants to hide the provider's categories in {tab}.":
      "Una app de IA quiere ocultar las categorías del proveedor en {tab}.",
  "Sorting titles · {n} of {total}":
      "Ordenando títulos · {n} de {total}",
  "Other services":
      "Otros servicios",
  "Not on a streaming service":
      "En ningún servicio de streaming",
  "Show the provider's categories again":
      "Mostrar de nuevo las categorías del proveedor",
  "Stop sorting titles":
      "Detener la ordenación de títulos",
  "{group} deleted. Its titles stay in their categories.":
      "{group} eliminado. Sus títulos siguen en sus categorías.",
  "Where-to-watch data by JustWatch (via TMDB), not affiliated with VesperTV.":
      "Datos de dónde ver de JustWatch (vía TMDB), sin afiliación con VesperTV.",
  // Settings > Help > Reset VesperTV (2026-12-18).
  "Your backups and your other devices on the sync stay.":
      "Tus copias de seguridad y tus otros dispositivos sincronizados se quedan.",
  "Reset VesperTV":
      "Restablecer VesperTV",
  "Erase this device and start like a fresh install":
      "Borrar este dispositivo y empezar como una instalación nueva",
  "Reset VesperTV isn't available on a Kids profile.":
      "Restablecer VesperTV no está disponible en un perfil Infantil.",
  "Reset VesperTV is off while someone helps you through Remote assistance.":
      "Restablecer VesperTV está desactivado mientras alguien te ayuda por asistencia remota.",
  "Couldn't erase VesperTV. Nothing was changed.":
      "No se pudo borrar VesperTV. No se cambió nada.",
  "Settings, playlists, profiles and their photos":
      "Ajustes, listas, perfiles y sus fotos",
  "The TV guide and the movie and show catalogs":
      "La guía de TV y los catálogos de películas y series",
  "Media Hub sources and every sign-in: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard":
      "Las fuentes de Media Hub y todos los inicios de sesión: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard",
  "Recordings and downloads on this device, also those in VesperTV's folder on a USB drive or SD card":
      "Las grabaciones y descargas de este dispositivo, también las de la carpeta de VesperTV en una memoria USB o tarjeta SD",
  "Recordings and downloads kept in VesperTV's own storage":
      "Las grabaciones y descargas guardadas en el almacenamiento de VesperTV",
  "Saved pictures, caches and the log":
      "Las imágenes guardadas, las cachés y el registro",
  "Your backups ({place})":
      "Tus copias de seguridad ({place})",
  "Files on a network folder":
      "Los archivos en una carpeta de red",
  "Files on a USB drive or SD card":
      "Los archivos en una memoria USB o tarjeta SD",
  "Your other devices on the sync":
      "Tus otros dispositivos sincronizados",
  "Close VesperTV and open it again. It starts like a fresh install.":
      "Cierra VesperTV y vuelve a abrirlo. Empieza como una instalación nueva.",
  "Erases everything VesperTV keeps on this device. It then starts like a fresh install.":
      "Borra todo lo que VesperTV guarda en este dispositivo. Después empieza como una instalación nueva.",
  "What goes":
      "Lo que se borra",
  "What stays":
      "Lo que se queda",
  "Make a backup first":
      "Hacer antes una copia de seguridad",
  "Opens Backup & restore":
      "Abre Copia de seguridad y restauración",
  "Also take this device off the sync":
      "Quitar también este dispositivo de la sincronización",
  "Frees its place for another device. Your other devices keep everything.":
      "Libera su plaza para otro dispositivo. Tus otros dispositivos lo conservan todo.",
  "Erasing...":
      "Borrando...",
  "Erase and start fresh":
      "Borrar y empezar de cero",
  "VesperTV starts again on its own.":
      "VesperTV se vuelve a abrir solo.",
  "VesperTV closes. Open it again to start fresh.":
      "VesperTV se cierra. Vuelve a abrirlo para empezar de cero.",
  "Then close VesperTV and open it again.":
      "Después cierra VesperTV y vuelve a abrirlo.",
  "Erase everything on this device?":
      "¿Borrar todo en este dispositivo?",
  "This can't be undone.":
      "No se puede deshacer.",
  "Erase":
      "Borrar",
  // Settings > Appearance > Look > Deep blue (2026-12-18).
  "Deep blue":
      "Azul profundo",
  "The original look on a deep night-sky blue with golden stars, and now and then a shooting star. Turns Frost theme and OLED black off. Just for this profile.":
      "El aspecto original sobre un azul de cielo nocturno con estrellas doradas y, de vez en cuando, una estrella fugaz. Desactiva Tema escarchado y Negro OLED. Solo para este perfil.",
  "ESPN refused the VPN helper too: in your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "ESPN también rechazó el asistente VPN: en tu app de VPN, deja VesperTV VPN helper fuera del VPN (túnel dividido).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the VPN helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN rechazó esta conexión. Los VPN suelen estar bloqueados: prueba otro servidor VPN, apaga el VPN o añade el asistente VPN (Ajustes > Sports Trak) y déjalo fuera del VPN.",
  "Your VPN's address is blocked by the scores service. Add the free VesperTV VPN helper: it asks for the scores on your own connection, while VesperTV and your channels stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "El servicio de resultados bloquea la dirección de tu VPN. Añade el asistente VPN gratuito de VesperTV: pide los resultados por tu propia conexión, mientras VesperTV y tus canales siguen en el VPN. Luego déjalo fuera del VPN en tu app de VPN.",
  "Your VPN's address is blocked by the music service. Add the free VesperTV VPN helper: it looks songs up on your own connection, while VesperTV and your music stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "El servicio de música bloquea la dirección de tu VPN. Añade el asistente VPN gratuito de VesperTV: busca las canciones por tu propia conexión, mientras VesperTV y tu música siguen en el VPN. Luego déjalo fuera del VPN en tu app de VPN.",
  "Your VPN helper only does scores. Update it so V-Musik can look songs up through it too.":
      "Tu asistente VPN solo hace resultados. Actualízalo para que V-Musik también busque canciones con él.",
  "The VPN helper is installed but still inside the VPN. In your VPN app, leave VesperTV VPN helper out of the VPN: look for split tunneling, apps to bypass or exclude apps.":
      "El asistente VPN está instalado pero sigue dentro del VPN. En tu app de VPN, deja VesperTV VPN helper fuera del VPN: busca túnel dividido, apps excluidas o excluir apps.",
  "Add the VPN helper":
      "Añadir el asistente VPN",
  "Update the VPN helper":
      "Actualizar el asistente VPN",
  "Open VPN settings":
      "Abrir ajustes de VPN",
  "Open your VPN app and look for split tunneling (apps to bypass).":
      "Abre tu app de VPN y busca el túnel dividido (apps excluidas).",
  "Music refused on this VPN":
      "Música rechazada en este VPN",
  "VPN helper installed":
      "Asistente VPN instalado",
  "ESPN, where Sports Trak gets its scores, and V-Musik's song lookups refuse most VPN servers. The free VesperTV VPN helper is a small separate app: leave it out of your VPN (split tunneling) and those requests skip the VPN, while VesperTV, your channels and your music stay in it. It only does that, only for VesperTV.":
      "ESPN, de donde Sports Trak saca los resultados, y las búsquedas de canciones de V-Musik rechazan la mayoría de servidores VPN. El asistente VPN gratuito de VesperTV es una pequeña app aparte: déjalo fuera de tu VPN (túnel dividido) y esas peticiones evitan el VPN, mientras VesperTV, tus canales y tu música siguen en él. Solo hace eso, solo para VesperTV.",
  "The VPN helper is installed. In your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "El asistente VPN está instalado. En tu app de VPN, deja VesperTV VPN helper fuera del VPN (túnel dividido).",
  "A QR code for a phone on the same Wi-Fi: live charts of the stream playing on this TV (download speed against what it needs, buffer, freezes, reconnects, source switches), the last 5, 15 or 60 minutes. The player's Stream info shows the same code.":
      "Un código QR para un teléfono en la misma Wi-Fi: gráficos en directo de la emisión que se reproduce en esta TV (velocidad de descarga frente a lo que necesita, búfer, congelaciones, reconexiones, cambios de fuente), de los últimos 5, 15 o 60 minutos. La información de la emisión del reproductor muestra el mismo código.",
  "Channel":
      "Canal",
  "Connections in use":
      "Conexiones en uso",
  "Delivery vs real time":
      "Entrega frente a tiempo real",
  "Frozen picture":
      "Imagen congelada",
  "Live charts of the stream playing here":
      "Gráficos en directo de la emisión que se reproduce aquí",
  "Live charts on your phone (same Wi-Fi)":
      "Gráficos en directo en tu teléfono (misma Wi-Fi)",
  "Longest wait for data (60 s)":
      "Espera de datos más larga (60 s)",
  "Nothing is playing on the TV.":
      "No se reproduce nada en la TV.",
  "Nothing yet.":
      "Nada todavía.",
  "Picture changed":
      "Imagen cambiada",
  "Rebuffer":
      "Carga en búfer",
  "Reconnect":
      "Reconexión",
  "Restart loop":
      "Bucle de reinicio",
  "Scan the code with a phone on the same Wi-Fi: it shows the stream playing on this TV, live: download speed against what the stream needs, the buffer, waits, freezes, reconnects and source switches, over the last 5, 15 or 60 minutes. Nothing leaves your home network, and it stops by itself 15 minutes after the phone closes it.":
      "Escanea el código con un teléfono en la misma Wi-Fi: muestra la emisión que se reproduce en esta TV, en directo: la velocidad de descarga frente a lo que necesita la emisión, el búfer, las esperas, las congelaciones, las reconexiones y los cambios de fuente, de los últimos 5, 15 o 60 minutos. Nada sale de tu red doméstica, y se detiene solo 15 minutos después de que el teléfono lo cierre.",
  "Screen":
      "Pantalla",
  "Source switch":
      "Cambio de fuente",
  "Source switch in the stream":
      "Cambio de fuente en la emisión",
  "Stop the dashboard":
      "Detener el panel",
  "Stream dashboard":
      "Panel de la emisión",
  "Stream dashboard on your phone":
      "Panel de la emisión en tu teléfono",
  "The TV stopped the dashboard. Open it again on the TV.":
      "La TV detuvo el panel. Ábrelo de nuevo en la TV.",
  "Time jump":
      "Salto de tiempo",
  "Waiting for the TV…":
      "Esperando a la TV…",
  "What happened":
      "Lo que pasó",
  "Average":
      "Media",
  "Highest":
      "Máximo",
  "Lowest":
      "Mínimo",
  "Compare":
      "Comparar",
  "Live charts":
      "Gráficos en directo",
  "Longest wait for data":
      "Espera más larga de datos",
  "Played for {time}":
      "Reproducido durante {time}",
  "Switch to another source of this channel to compare them here.":
      "Cambia a otra fuente de este canal para compararlas aquí.",
  "Bits per pixel":
      "Bits por píxel",
  "Copy {n}":
      "Copia {n}",
  "Data per pixel per frame: higher = less compressed. Compare it between copies with the same frame rate, or read it with fps.":
      "Datos por píxel y fotograma: más alto = menos comprimido. Compáralo entre copias con la misma frecuencia de fotogramas, o léelo junto a los fps.",
  "{n} min":
      "{n} min",
  "Add {name} to":
      "Añadir {name} a",
  "Added to {group}":
      "Añadido a {group}",
  "Already in {group}":
      "Ya está en {group}",
  "Your own groups are full: remove some titles first.":
      "Tus propios grupos están llenos: quita algunos títulos primero.",
  "{group} created. Hold OK on a movie or show > Add to group… to add titles.":
      "{group} creado. Mantén OK sobre una película o serie > Añadir a un grupo… para añadir títulos.",
  "These channels can't be moved here.":
      "Estos canales no se pueden mover aquí.",
  "Favourites are sorted A–Z: pick Revert to original order to move.":
      "Los favoritos están ordenados de la A a la Z: elige Restaurar el orden original para moverlos.",
  "The ticked channels aren't in this group.":
      "Los canales marcados no están en este grupo.",
  "Move {count} channels to":
      "Mover {count} canales a",
  "{count} moved to {group}":
      "{count} movidos a {group}",
  "Hide these groups":
      "Ocultar estos grupos",
  "{count} groups hidden":
      "{count} grupos ocultos",
  "Groups are sorted A–Z: switch to Provider order to move.":
      "Los grupos están ordenados de la A a la Z: cambia a Orden del proveedor para moverlos.",
  "Switch {tv} to your profile first, then try again.":
      "Cambia primero {tv} a tu perfil y vuelve a intentarlo.",
  "{phone} wants to play for {profile}. Switch to {profile} first.":
      "{phone} quiere reproducir algo para {profile}. Cambia primero a {profile}.",
  "another profile":
      "otro perfil",
};

/// The texts that name debrid, torrent, usenet or Stremio-style add-on
/// services: never in an App Store build (`kAppStoreBinary`, lib/l10n/l10n.dart;
/// App Review 2.5.19, 2026-12-03).
const Map<String, String> kEsStreams = {
  "Catalogs from Cinemeta": "Catálogos de Cinemeta",
  "Posters and episode details may still use Cinemeta when this is off.":
      "Los carteles y detalles de episodios pueden seguir usando Cinemeta con esta opción desactivada.",
  'The Media Hub tab shows films and series from sources you add here. Any source that follows the catalog/stream add-on format works; a source that only offers streams by IMDb id gets its posters and episodes from Cinemeta. Only direct video links are played; torrent links are ignored.':
      'La pestaña Media Hub muestra películas y series de las fuentes que añadas aquí. Funciona cualquier fuente que siga el formato de complemento catálogo/flujo; una fuente que solo ofrece flujos por id de IMDb toma sus carátulas y episodios de Cinemeta. Solo se reproducen enlaces de vídeo directos; los enlaces torrent se ignoran.',
  "Debrid accounts": "Cuentas debrid",
  "To watch with your Real-Debrid or TorBox account, add a Media Hub source that uses it, such as Torrentio or AIOStreams set up with your debrid key. Its movies and shows then appear in the Media Hub.":
      "Para ver con tu cuenta de Real-Debrid o TorBox, añade una fuente de Media Hub que la use, como Torrentio o AIOStreams configurado con tu clave debrid. Sus películas y series aparecerán entonces en el Media Hub.",
  "Optional. Some debrid sources answer Play with a short \"being downloaded\" video while your account fetches the title. With your key here, VesperTV asks your account directly and puts a \"Ready\" tag on the poster as soon as the title is there. Without a key it still works: VesperTV asks the source again every minute.":
      "Opcional. Algunas fuentes debrid responden a Reproducir con un video corto de «descargando» mientras tu cuenta trae el título. Con tu clave aquí, VesperTV pregunta directamente a tu cuenta y pone la etiqueta «Listo» en el póster en cuanto el título está. Sin clave también funciona: VesperTV vuelve a preguntar a la fuente cada minuto.",
  "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Kept in VesperTV and only used to read your downloads list.":
      "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (clave API). Se guarda en VesperTV y solo se usa para leer tu lista de descargas.",
  "Real-Debrid API token": "Token API de Real-Debrid",
  "TorBox API key": "Clave API de TorBox",
  "Check your source or debrid account (plan limits, active downloads), or pick another stream.":
      "Revisa tu fuente o tu cuenta debrid (límites del plan, descargas activas) o elige otra transmisión.",
  "Import from Stremio": "Importar desde Stremio",
  "Couldn't reach Stremio. Check your internet connection.":
      "No se pudo conectar con Stremio. Revisa tu conexión a Internet.",
  "Couldn't read your Stremio add-ons. Try again.":
      "No se pudieron leer tus add-ons de Stremio. Inténtalo de nuevo.",
  "Copy the add-ons from your Stremio account. Nothing is changed on your Stremio account.":
      "Copia los add-ons de tu cuenta de Stremio. No se cambia nada en tu cuenta de Stremio.",
  "Then sign in to Stremio there. This page continues on its own.":
      "Luego inicia sesión en Stremio allí. Esta página continúa sola.",
  "Your Stremio account has no add-ons VesperTV can copy.":
      "Tu cuenta de Stremio no tiene add-ons que VesperTV pueda copiar.",
  "Your Stremio add-ons. Untick any you don't want.":
      "Tus add-ons de Stremio. Desmarca los que no quieras.",
  "Show Cinemeta catalog": "Mostrar el catálogo de Cinemeta",
  "Show the default Popular, New and Featured rows and Cinemeta search results. Turn off to browse only your own catalogs. Posters and episode details may still use Cinemeta.":
      "Mostrar las filas predeterminadas Populares, Novedades y Destacados y los resultados de búsqueda de Cinemeta. Desactívalo para explorar solo tus propios catálogos. Los pósteres y los detalles de episodios pueden seguir usando Cinemeta.",
  "A link, Stremio, a media server or Trakt / Simkl":
      "Un enlace, Stremio, un servidor o Trakt / Simkl",
  "By luckynumb3rs (stremio-perfect-setup). Its tiles show once your AIOMetadata has the same catalogs.":
      "De luckynumb3rs (stremio-perfect-setup). Sus mosaicos aparecen cuando tu AIOMetadata tiene los mismos catálogos.",
  "Torrents only": "Solo torrents",
  "Only torrent links were found, and {app} can't play torrents. Turn on a debrid service (Real-Debrid, TorBox…) in the add-on's settings so it sends direct links.":
      "Solo se encontraron enlaces torrent y {app} no reproduce torrents. Activa un servicio debrid (Real-Debrid, TorBox…) en los ajustes del complemento para que dé enlaces directos.",
  "Usenet only": "Solo usenet",
  "Only usenet streams were found, and {app} plays usenet on Android only for now. Here, set the add-on to a usenet service that sends links (TorBox, Easynews, NzbDAV…).":
      "Solo se encontraron streams de usenet, y {app} reproduce usenet solo en Android por ahora. Aquí, configura el complemento con un servicio de usenet que envíe enlaces (TorBox, Easynews, NzbDAV…).",
  "Opening the usenet file…": "Abriendo el archivo de usenet…",
  "New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta's catalog.":
      "Los nuevos estrenos digitales de películas y series en el Media Hub, con cualquier complemento que reproduzca títulos de IMDb. Funciona con o sin el catálogo de Cinemeta.",
  // V-Musik's account and import, and Android-only YouTube texts.
  "On Fire TV sticks, a trailer that needs YouTube's own player plays full screen.":
      "En los Fire TV Stick, un tráiler que necesita el reproductor de YouTube se reproduce a pantalla completa.",
  "On: {app} can learn buttons like TV, YouTube or Prime. They keep their usual job outside {app}.":
      "Activado: {app} puede aprender botones como TV, YouTube o Prime. Fuera de {app} siguen haciendo lo de siempre.",
  "Off: to use buttons like TV, YouTube or Prime, turn on \"{name}\" in Android's Accessibility settings.":
      "Desactivado: para usar botones como TV, YouTube o Prime, activa «{name}» en los ajustes de accesibilidad de Android.",
  "To use buttons like TV, YouTube or Prime, add the free \"{name}\" add-on, a small separate app. Press OK to download and install it.":
      "Para usar botones como TV, YouTube o Prime, añade el complemento gratuito «{name}», una pequeña app aparte. Pulsa OK para descargarlo e instalarlo.",
  "YouTube won't play trailers on this connection: it asks to confirm you're not a bot. Using a VPN? Try another server, or turn it off.":
      "YouTube no reproduce tráilers en esta conexión: pide confirmar que no eres un bot. ¿Usas una VPN? Prueba otro servidor o desactívala.",
  "Import from Spotify":
      "Importar desde Spotify",
  "A public Spotify playlist or album: its songs are found on YouTube Music and saved as your playlist.":
      "Una lista o un álbum público de Spotify: sus canciones se buscan en YouTube Music y se guardan como tu lista.",
  "Spotify link":
      "Enlace de Spotify",
  "Spotify playlist or album link":
      "Enlace de una lista o un álbum de Spotify",
  "That isn't a Spotify playlist or album link.":
      "Eso no es un enlace de una lista o un álbum de Spotify.",
  "Couldn't read that Spotify link. Is the playlist public?":
      "No se pudo leer ese enlace de Spotify. ¿La lista es pública?",
  "Turns loud songs down to YouTube Music's level.":
      "Baja las canciones más fuertes al nivel de YouTube Music.",
  "From YouTube Music.":
      "De YouTube Music.",
  "YouTube Music didn't answer. Check the connection and try again.":
      "YouTube Music no respondió. Comprueba la conexión y vuelve a intentarlo.",
  "YouTube Music didn't answer. Try again.":
      "YouTube Music no respondió. Vuelve a intentarlo.",
  "The music service is refusing this network: it asks to confirm you're not a bot. Try another network, like your phone's hotspot or a VPN. Already on a VPN? Try another server.":
      "El servicio de música rechaza esta red: pide confirmar que no eres un bot. Prueba otra red, como el punto de acceso de tu teléfono o una VPN. ¿Ya usas una VPN? Prueba otro servidor.",
  "Removes the V-Musik tab (music from YouTube Music).":
      "Quita la pestaña V-Musik (música de YouTube Music).",
  "Spotify shows a playlist's first 100 songs: the rest weren't imported.":
      "Spotify muestra las primeras 100 canciones de una lista: el resto no se importó.",
  "Signed out of YouTube Music on this device.":
      "Sesión cerrada en YouTube Music en este dispositivo.",
  "YouTube Music account":
      "Cuenta de YouTube Music",
  "Signed in to YouTube Music":
      "Sesión iniciada en YouTube Music",
  "Add songs played here to my YouTube history":
      "Añadir las canciones reproducidas aquí a mi historial de YouTube",
  "YouTube Music's own Quick picks then learn from what you play in V-Musik.":
      "Las Selecciones rápidas de YouTube Music aprenden entonces de lo que reproduces en V-Musik.",
  "YouTube Music signed this device out. Sign in again to see your own music.":
      "YouTube Music cerró la sesión de este dispositivo. Vuelve a iniciar sesión para ver tu propia música.",
  "Optional: sign in to see your own Quick picks and mixes, liked songs, playlists, albums and artists from YouTube Music.":
      "Opcional: inicia sesión para ver tus propias Selecciones rápidas y mixes, canciones que te gustan, listas, álbumes y artistas de YouTube Music.",
  "Checking with YouTube Music…":
      "Comprobando con YouTube Music…",
  "Sign in to YouTube Music for {tv}":
      "Inicia sesión en YouTube Music para {tv}",
  "Link YouTube Music on {tv}":
      "Vincular YouTube Music en {tv}",
  "Your YouTube Music playlists":
      "Tus listas de YouTube Music",
  "Your YouTube Music albums":
      "Tus álbumes de YouTube Music",
  "Artists you follow on YouTube Music":
      "Artistas que sigues en YouTube Music",
  "YouTube Music account, bars, sound":
      "Cuenta de YouTube Music, barras, sonido",
  "Your whole library, one playlist, or through YouTube Music":
      "Toda tu biblioteca, una sola lista o a través de YouTube Music",
  "Importing from Spotify: {n} of {total}":
      "Importando desde Spotify: {n} de {total}",
  "Your whole Spotify library":
      "Toda tu biblioteca de Spotify",
  "Liked Songs, every playlist, saved albums and artists, from Spotify's own data download.":
      "Canciones que te gustan, todas las listas, álbumes guardados y artistas, de la descarga de datos de Spotify.",
  "Through your YouTube Music account":
      "A través de tu cuenta de YouTube Music",
  "A transfer service copies Spotify to YouTube Music; sign in here and it shows in Library.":
      "Un servicio de transferencia copia Spotify a YouTube Music; inicia sesión aquí y aparece en la Biblioteca.",
  "That isn't Spotify's data download. Pick the ZIP from Spotify's email.":
      "Eso no es la descarga de datos de Spotify. Elige el ZIP del correo de Spotify.",
  "V-Musik finds every song on YouTube Music and fills your Library: Liked Songs, playlists, saved albums and artists. Nothing is sent to VesperTV, and no Spotify sign-in is needed.":
      "V-Musik encuentra cada canción en YouTube Music y rellena tu Biblioteca: canciones que te gustan, listas, álbumes guardados y artistas. No se envía nada a VesperTV y no hace falta iniciar sesión en Spotify.",
  "1. Ask Spotify for your data":
      "1. Pide tus datos a Spotify",
  "On spotify.com: Account > Privacy > Download your data. Tick Account data and ask for it. Spotify emails you a link when it's ready; it can take a few days.":
      "En spotify.com: Account > Privacy > Download your data. Marca Account data y pídelos. Spotify te envía un enlace por correo cuando estén listos; puede tardar unos días.",
  "Spotify's privacy page":
      "Página de privacidad de Spotify",
  "Scan this with your phone, on the same Wi-Fi, and pick the ZIP from Spotify's email.":
      "Escanea esto con tu teléfono, en el mismo Wi-Fi, y elige el ZIP del correo de Spotify.",
  "The ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "El ZIP del correo de Spotify (my_spotify_data.zip), o los archivos JSON que contiene.",
  "Start my Quick picks from what I played on Spotify":
      "Basar mis Selecciones rápidas en lo que escuché en Spotify",
  "Also add them to my YouTube Music account":
      "Añadirlos también a mi cuenta de YouTube Music",
  "Liked Songs and playlists, so the YouTube Music app has them too.":
      "Canciones que te gustan y listas, para que la app de YouTube Music también las tenga.",
  "Each song is looked up on YouTube Music, so a big library takes a while ({n} songs). You can leave this page: it carries on while VesperTV is open.":
      "Cada canción se busca en YouTube Music, así que una biblioteca grande tarda un rato ({n} canciones). Puedes salir de esta página: sigue mientras VesperTV esté abierto.",
  "Finding your songs on YouTube Music: {n} of {total}":
      "Buscando tus canciones en YouTube Music: {n} de {total}",
  "Adding to your YouTube Music account: {n} of {total}":
      "Añadiendo a tu cuenta de YouTube Music: {n} de {total}",
  "{found} of {total} songs found on YouTube Music.":
      "{found} de {total} canciones encontradas en YouTube Music.",
  "Your Quick picks start from what you played on Spotify.":
      "Tus Selecciones rápidas parten de lo que escuchaste en Spotify.",
  "On your YouTube Music account: {liked} liked songs, {playlists} playlists.":
      "En tu cuenta de YouTube Music: {liked} canciones que te gustan, {playlists} listas.",
  "YouTube Music stopped answering part way. Import the same file again later: only what's missing is added.":
      "YouTube Music dejó de responder a medias. Importa el mismo archivo más tarde: solo se añade lo que falta.",
  "Not found on YouTube Music ({n})":
      "No encontradas en YouTube Music ({n})",
  "1. Copy Spotify to YouTube Music":
      "1. Copia Spotify a YouTube Music",
  "A transfer service such as TuneMyMusic or Soundiiz copies your Spotify playlists and liked songs to your YouTube Music account. Do it on your phone or computer. Their free plans copy a limited number of songs.":
      "Un servicio de transferencia como TuneMyMusic o Soundiiz copia tus listas de Spotify y canciones que te gustan a tu cuenta de YouTube Music. Hazlo en tu teléfono u ordenador. Sus planes gratuitos copian un número limitado de canciones.",
  "2. Sign in to YouTube Music here":
      "2. Inicia sesión aquí en YouTube Music",
  "Your YouTube Music playlists, albums and artists show in Library, with Liked Music among the playlists.":
      "Tus listas, álbumes y artistas de YouTube Music aparecen en la Biblioteca, con las canciones que te gustan entre las listas.",
  "Send your Spotify data to {tv}":
      "Enviar tus datos de Spotify a {tv}",
  "Pick the ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Elige el ZIP del correo de Spotify (my_spotify_data.zip), o los archivos JSON que contiene.",
  "Signed out by YouTube Music: sign in again":
      "YouTube Music ha cerrado tu sesión: vuelve a iniciarla",
  "V-Musik downloads no songs: they play from YouTube Music.":
      "V-Musik no descarga canciones: se reproducen desde YouTube Music.",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Add-ons, by their link (it ends with manifest.json). Several links at once work too.":
      "Add-ons, por su enlace (termina en manifest.json). También puedes pegar varios enlaces a la vez.",
  "Import from Stremio: sign in once, then pick your add-ons.":
      "Importar desde Stremio: inicia sesión una vez y elige tus add-ons.",
  "V-Musik is the music tab. Sign in for your own quick picks, playlists and library, or bring your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik es la pestaña de música. Inicia sesión para tus selecciones rápidas, listas y biblioteca, o trae tus listas de Spotify. Ambas cosas son opcionales y se quedan en los ajustes de V-Musik.",
  "V-Musik is the music tab. Connect your YouTube Music account to bring in your quick picks, playlists, likes and library, or import your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik es la pestaña de música. Conecta tu cuenta de YouTube Music para traer tus selecciones rápidas, listas, canciones que te gustan y biblioteca, o importa tus listas de Spotify. Ambas cosas son opcionales y se quedan en los ajustes de V-Musik.",
  "Connect YouTube Music":
      "Conectar YouTube Music",
};
