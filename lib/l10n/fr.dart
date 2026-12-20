/// French UI strings, keyed by the English text in the code (see l10n.dart).
///
/// Québec-friendly French. Labels on the TV are often narrow, so common
/// abbreviations are used on purpose (MAJ, PJ/V/D for standings, etc.).
/// Keep every `{placeholder}` exactly as in the key. `{s}` is the plural "s"
/// the code fills in ("chaîne{s}").
const Map<String, String> kFr = {
  'Show password': "Afficher le mot de passe",
  'Signing in…': "Connexion…",
  'Sign in to start watching.': "Connectez-vous pour commencer à regarder.",
  'Enter your username and password.': "Entrez votre nom d'utilisateur et votre mot de passe.",
  'Device blocked': "Appareil bloqué",
  'Subscription expired': "Abonnement expiré",
  'Checking…': "Vérification…",
  'Signed in to the panel': "Connecté au panneau",
  'Channel link':
      'Lien de la chaîne',
  'Copy link':
      'Copier le lien',
  'Link copied':
      'Lien copié',
  'Channel not found for this link':
      'Aucune chaîne trouvée pour ce lien',
  'Title not found for this link':
      'Aucun titre trouvé pour ce lien',
  "Titles opened from other apps":
      "Titres ouverts par d'autres applis",
  "When another app (a launcher such as Vesper Home) opens a movie or show that both Media Hub and your playlists have: ask each time, or open its Media Hub page or its playlist page right away. A title only one of them has opens there.":
      "Quand une autre appli (un lanceur comme Vesper Home) ouvre un film ou une série que Media Hub et vos playlists ont tous les deux : demander chaque fois, ou ouvrir tout de suite sa page Media Hub ou sa page dans la playlist. Un titre qu'un seul des deux a s'ouvre là.",
  "My playlists":
      "Mes playlists",
  'Opening this link on an Android device with VesperTV plays this channel. Use it in a remote or automation app.':
      'Ouvrir ce lien sur un appareil Android avec VesperTV lance cette chaîne. Utilisez-le dans une application de télécommande ou d\'automatisation.',
  "New episodes": "Nouveaux épisodes",
  "Notify me": "M'avertir",
  "NEW": "NOUVEAU",
  "Airs today": "Diffusé aujourd'hui",
  "Airs tomorrow": "Diffusé demain",
  "Airs in {count} days": "Diffusé dans {count} jours",
  "{code} is available": "{code} est disponible",
  "{count} new episodes - {code} is available":
      "{count} nouveaux épisodes - {code} est disponible",
  "You'll be told when a new episode is out":
      "Vous serez averti à la sortie d'un nouvel épisode",
  "New episode alerts off for this show":
      "Alertes de nouveaux épisodes désactivées pour cette série",
  "This show's Media Hub source was removed.":
      "La source Media Hub de cette série a été retirée.",
  "Discord": "Discord",
  "Direct support through Discord": "Aide directe sur Discord",
  "Questions, help with setup, feature ideas and release news: join the VesperTV community on Discord.":
      "Questions, aide à la configuration, idées et nouvelles versions : rejoignez la communauté VesperTV sur Discord.",
  "VesperTV is free, with no ads. See how you can help keep it running.":
      "VesperTV est gratuit, sans publicité. Découvrez comment aider à le faire vivre.",
  "Show a test popup": "Afficher une fenêtre test",
  "A sample goal alert for 8 seconds.":
      "Un exemple d'alerte de but pendant 8 secondes.",
  "Guide": "Guide",
  "Live TV guide layout, full-screen video, compact rows":
      "Disposition du guide, vidéo plein écran, lignes compactes",
  "{n} titles": "{n} titres",
  "No game at this time": "Pas de match à cette heure",
  "Wide cards": "Cartes larges",
  "Movies and TV Shows rows show bigger 16:9 cards with the backdrop. A title without one shows its poster until the provider sends it.":
      "Les rangées Films et Séries affichent de plus grandes cartes 16:9 avec l'image de fond. Un titre sans image de fond montre son affiche jusqu'à ce que le fournisseur l'envoie.",
  "Open groups as expanded catalog": "Ouvrir les groupes en catalogue étendu",
  "Movies and TV Shows groups open the full poster grid instead of the rows.":
      "Les groupes Films et Séries s'ouvrent en grille d'affiches complète plutôt qu'en rangées.",
  "Compact guide": "Guide compact",
  "Shorter Timeline rows so more channels fit in the same space.":
      "Lignes de la grille plus courtes pour afficher plus de chaînes.",
  "Preview on highlight": "Aperçu au survol",
  "The channel you stop on plays in the preview and in Home's mini player, without pressing OK. OK again opens it full screen.":
      "La chaîne sur laquelle vous vous arrêtez joue dans l'aperçu et dans le mini lecteur de l’accueil, sans appuyer sur OK. OK une deuxième fois l'ouvre en plein écran.",
  "Transparent popups": "Fenêtres transparentes",
  "Reminders and goal alerts lose their background and outline, keeping only the logo and text.":
      "Les rappels et alertes de but perdent leur fond et leur contour, il ne reste que le logo et le texte.",
  "Use with playlist": "Utiliser avec la playlist",
  "Save EPG URL": "Enregistrer l'URL du guide",
  "Custom EPG URL saved.": "URL du guide perso enregistrée.",
  "Custom EPG URL cleared.": "URL du guide perso supprimée.",
  "Pick a playlist, then paste a third-party XMLTV link. Leave it blank to use the guide of that playlist. A channel is only filled in when the ids in the feed match the playlist.":
      "Choisissez une playlist, puis collez un lien XMLTV tiers. Laissez vide pour utiliser le guide de la playlist. Une chaîne n'est remplie que si les identifiants de la source correspondent à ceux de la playlist.",
  // Sports Trak quality preference (moved from the league bar).
  "Prefer higher-quality channels among game matches":
      "Privilégier les chaînes de meilleure qualité parmi les correspondances du match",
  "On by default. Your saved channel choices still come first. Turn this off to keep the usual match order. Saved for this viewer.":
      "Activé par défaut. Vos choix de chaînes enregistrés restent prioritaires. Désactivez cette option pour conserver l’ordre habituel des correspondances. Enregistré pour ce profil.",
  // Android phone player touch lock.
  "Lock touch controls": "Verrouiller les commandes tactiles",
  "Unlock touch controls": "Déverrouiller les commandes tactiles",
  "Touch controls locked": "Commandes tactiles verrouillées",
  // Media Hub custom posters.
  "Add {imdb_id} or {tmdb_id} where the title goes.":
      "Ajoutez {imdb_id} ou {tmdb_id} à l'endroit du titre.",
  "Custom posters": "Affiches personnalisées",
  "Custom posters off: Media Hub shows the sources' posters.":
      "Affiches personnalisées désactivées : le Media Hub montre les affiches des sources.",
  "Example: {url}": "Exemple : {url}",
  "Media Hub posters from a poster service":
      "Affiches du Media Hub d'un service d'affiches",
  "Poster address": "Adresse des affiches",
  "Saved. Media Hub posters now come from this address.":
      "Enregistré. Les affiches du Media Hub viennent maintenant de cette adresse.",
  "Show Media Hub posters from a poster service of your choice, for example one that adds ratings. Paste its poster address with {imdb_id} (or {tmdb_id}) where the title goes; include your own key if the service needs one.":
      "Affichez les affiches du Media Hub depuis le service de votre choix, par exemple un service qui ajoute les cotes. Collez son adresse d'affiche avec {imdb_id} (ou {tmdb_id}) à l'endroit du titre; incluez votre propre clé si le service en demande une.",
  "Turn off": "Désactiver",
  "When a title has no matching ID, its normal poster is shown. Leave empty to turn it off.":
      "Si un titre n'a pas l'identifiant voulu, son affiche habituelle est montrée. Laissez vide pour désactiver.",
  // Media Hub experience (progressive sources, rows, discovery).
  "Add your TMDB key for collections and cast credits":
      "Ajoutez votre clé TMDB pour les collections et la distribution",
  "Airs {date}": "Diffusion {date}",
  "All sources": "Toutes les sources",
  "Any source": "N'importe quelle source",
  "Auto-play preferred stream": "Lire automatiquement le flux préféré",
  "Cast and credits": "Distribution et crédits",
  "Collection": "Collection",
  "Continue series": "Continuer la série",
  "Could not load credits.": "Impossible de charger les crédits.",
  "Could not load this title. Try again.":
      "Impossible de charger ce titre. Réessayez.",
  "Customize": "Personnaliser",
  "Customize Media Hub": "Personnaliser le Media Hub",
  "Customize rows": "Personnaliser les rangées",
  "Explore more": "Explorer plus",
  "Explore this genre": "Explorer ce genre",
  "Hide a row without disabling its playback source.":
      "Masquez une rangée sans désactiver sa source de lecture.",
  "Hide row": "Masquer la rangée",
  "If no stream matches, choose one manually. Format and language information comes from your sources.":
      "Si aucun flux ne correspond, choisissez-en un manuellement. Le format et la langue proviennent de vos sources.",
  "Leave empty to reset": "Laissez vide pour réinitialiser",
  "Loading": "Chargement",
  "Loading recommendations…": "Chargement des recommandations…",
  "Looking for streams…": "Recherche de flux…",
  "Maximum quality": "Qualité maximale",
  "Any language": "Toutes les langues",
  "Any quality": "Toute qualité",
  "Media Hub audio language": "Langue audio du Media Hub",
  "More like this": "Dans le même genre",
  "No compatible source for this title. Add a playback source in Media Hub settings.":
      "Aucune source compatible pour ce titre. Ajoutez une source de lecture dans les paramètres du Media Hub.",
  "No credits found.": "Aucun crédit trouvé.",
  "No results": "Aucun résultat",
  "No streams": "Aucun flux",
  "Pin row": "Épingler la rangée",
  "Playback preferences": "Préférences de lecture",
  "Prefer SDR": "Préférer le SDR",
  "Preferred source": "Source préférée",
  "Rename row": "Renommer la rangée",
  "Results": "Résultats",
  "Retry recommendations": "Réessayer les recommandations",
  "Search sources": "Sources de recherche",
  "Show row": "Afficher la rangée",
  "Sources": "Sources",
  "Servers": "Serveurs",
  "Sources · searching…": "Sources · recherche…",
  "Unavailable": "Indisponible",
  "subtitles": "sous-titres",
  // Sports matchup information and activation.
  "Key stats": "Stats clés",
  "Latest goal": "Dernier but",
  "Last play": "Dernière action",
  "Game situation": "Situation du match",
  "OK: watch here  ·  Hold: pick the channel":
      "OK : regarder ici  ·  Maintenir : choisir la chaîne",
  "Click: watch here  ·  Hold: pick the channel":
      "Cliquer : regarder ici  ·  Maintenir : choisir la chaîne",
  "Open full Live TV": "Ouvrir Télé en direct complète",
  // Startup profile selector.
  "Launch with profiles selector": "Lancer avec le sélecteur de profils",
  'Also behind "Who is watching?"': 'Aussi derrière « Qui regarde? »',
  'Shows while your profile is highlighted. Needs Launch with profiles selector (Settings > Profiles & startup).':
      "S'affiche quand votre profil est sélectionné. Nécessite Lancer avec le sélecteur de profils (Paramètres > Profils et démarrage).",
  "Choose a profile after the splash, before the app opens. Applies from the next start.":
      "Choisissez un profil après l’écran de démarrage, avant l’ouverture de l’application. S’applique au prochain démarrage.",
  "Lock": "Verrouillage",
  "Lock with PIN": "Verrouiller avec le NIP",
  "Opening this profile asks for the parental PIN. After VesperTV starts or was left for a while, it shows \"Who is watching?\" instead.":
      "Ouvrir ce profil demande le NIP parental. Quand VesperTV démarre ou a été quitté un moment, il affiche plutôt « Qui regarde? ».",
  "Lock profiles again": "Reverrouiller les profils",
  "For profiles with Lock with PIN on: how long VesperTV can be left before it shows \"Who is watching?\" again.":
      "Pour les profils avec « Verrouiller avec le NIP » : combien de temps VesperTV peut être quitté avant de réafficher « Qui regarde? ».",
  "Every time VesperTV is left": "Chaque fois qu'on quitte VesperTV",
  "After 1 minute": "Après 1 minute",
  "After {n} minutes": "Après {n} minutes",
  "After 1 hour": "Après 1 heure",
  "Who is watching?": "Qui regarde?",
  "Choose your profile to get started.":
      "Choisissez votre profil pour commencer.",
  "Welcome, {name}": "Bienvenue, {name}",
  "Could not switch profile. Please try again.":
      "Impossible de changer de profil. Veuillez réessayer.",

  "Sports Mode": "Mode Sports",
  "Make Sports Trak your home, with your top five leagues at the side.":
      "Faites de Sports Trak votre accueil, avec vos cinq premières ligues sur le côté.",
  "Could not change Sports Mode. Try again.":
      "Impossible de changer le mode Sports. Réessayez.",
  // Media Hub source cards.
  "Enabled": "Activée",
  "Media server": "Serveur multimédia",
  "Tracker lists": "Listes de suivi",
  "Catalogs only": "Catalogues seulement",
  "Streams only": "Flux seulement",
  "Catalogs + streams": "Catalogues + flux",
  "Provides video playback": "Fournit la lecture vidéo",
  "Refresh Media Hub after changing Other.":
      "Actualisez Media Hub après avoir modifié Autres.",
  "Playback sources": "Sources de lecture",
  "These sources provide the video when you press Play.":
      "Ces sources fournissent la vidéo quand vous appuyez sur Lire.",
  "No playback sources yet.": "Aucune source de lecture pour le moment.",
  "Catalogs & lists": "Catalogues et listes",
  "Discover titles here; playback comes from your sources above.":
      "Découvrez des titres ici; la lecture utilise vos sources ci-dessus.",
  "Popular · New · Featured": "Populaires · Nouveautés · En vedette",
  "Catalogs for stream-only sources":
      "Catalogues pour les sources de flux seulement",
  "Hold OK on Enabled to remove a source.":
      "Maintenez OK sur Activée pour retirer une source.",
  "Show under Other keeps a source behind the Other genre filter in Movies and TV Shows.":
      "Afficher dans Autres place une source derrière le filtre de genre Autres dans Films et Séries.",

  "Remove from history": "Retirer de l’historique",
  "Automatically play the largest file":
      "Lire automatiquement le plus gros fichier",
  "Use the largest known file size when starting a title. Resume keeps your selected stream.":
      "Choisir le plus gros fichier connu au démarrage. La reprise conserve le flux sélectionné.",
  "IPTV copies in Sources": "Copies IPTV dans les sources",
  "Faster downloads for big files":
      "Téléchargement plus rapide des gros fichiers",
  "Big movie files (4K remuxes) download over up to 3 connections at once when one connection is slower than the movie needs, so a slow server doesn't freeze the picture.":
      "Les gros fichiers de film (remux 4K) se téléchargent sur jusqu'à 3 connexions à la fois quand une seule est plus lente que ce que le film demande, pour qu'un serveur lent ne fige pas l'image.",
  "When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.":
      "Quand vous lancez un film ou un épisode du Media Hub, sa liste de sources propose aussi le même titre depuis vos listes IPTV (associé par nom et année, ou par id TMDB). Désactivé par défaut.",
  "Prefer highest quality": "Préférer la meilleure qualité",
  "Remind me for every game: {team}": "Me rappeler chaque match : {team}",
  "Stop team reminders: {team}": "Désactiver les rappels : {team}",
  "Remind me": "Me rappeler",
  "Cancel reminder": "Annuler le rappel",
  "15 minutes before and at game time (while VesperTV is open)":
      "15 minutes avant et au début du match (VesperTV doit être ouvert)",
  "Reminder set": "Rappel activé",
  "Reminder cancelled": "Rappel annulé",
  "Could not save reminder.": "Impossible d’enregistrer le rappel.",
  "This game has already started.": "Ce match a déjà commencé.",
  "Your team: {home} vs {away}": "Votre équipe : {home} contre {away}",
  "Starts in 15 minutes": "Commence dans 15 minutes",
  "Is about to start": "Le match va commencer",

  "Display": "Affichage",
  "Match the TV to the video's frame rate and resolution":
      "Adapter le téléviseur à la fréquence d’images et à la résolution de la vidéo",
  "Match frame rate": "Adapter la fréquence d’images",
  "Switches the TV to the video's frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again. Leaving the app gives the TV its own setting back.":
      "Passe le téléviseur à la fréquence d’images de la vidéo quelques secondes après le début (50 Hz pour les chaînes britanniques et européennes, 24 Hz pour les films), pour un mouvement fluide. L’écran devient noir une ou deux secondes pendant le changement; les chaînes à la même fréquence ne changent plus. En quittant l’app, le téléviseur reprend son propre réglage.",
  "Only switch between 50 and 60 Hz": "Changer seulement entre 50 et 60 Hz",
  "Films at 24 frames per second keep the current rate, so fewer switches.":
      "Les films à 24 images par seconde gardent la fréquence actuelle : moins de changements.",
  "Match resolution": "Adapter la résolution",
  "Switches the TV to the video's resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.":
      "Passe le téléviseur à la résolution de la vidéo (1080p, 4K…) pour que le téléviseur fasse la mise à l’échelle. Désactivé : cet appareil met chaque vidéo à sa résolution actuelle.",
  "Stream HDR": "HDR du flux",
  "No (SDR)": "Non (SDR)",
  "Home": "Accueil",
  "Today's games": "Matchs du jour",
  "Recent channels": "Chaînes récentes",
  "Recent recordings": "Enregistrements récents",
  "Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.":
      "Vos derniers enregistrements dans une rangée à l'Accueil. OK en lit un, maintenez OK pour le lire ou le supprimer. Pour ce profil seulement.",
  "Favourite channels": "Chaînes favorites",
  "New movies": "Nouveaux films",
  "New TV shows": "Nouvelles séries",
  'Series': "Série",
  "Series{tab}": "Séries{tab}",
  "Open by default": "Ouvrir par défaut",
  "Move": "Déplacer",
  "Move to More": "Déplacer dans Plus",
  "Move to tabs": "Déplacer dans les onglets",
  "Open by default…": "Ouvrir par défaut…",
  "Reset tab order": "Rétablir l'ordre des onglets",
  "Tab order": "Ordre des onglets",
  "Tab order (left column)": "Ordre des onglets (colonne de gauche)",
  "On Demand": "À la demande",
  "On Demand opens on": "À la demande s'ouvre sur",
  "Movie": "Film",
  "Move row up": "Monter la rangée",
  "Move row down": "Descendre la rangée",
  "Hide this row": "Masquer cette rangée",
  "Edit Home rows…": "Modifier les rangées de l’accueil…",
  "Home rows": "Rangées de l’accueil",
  "Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.":
      "Rien pour l’instant. Regardez une chaîne, un film ou une série et ils apparaîtront ici.",
  "Native video surface (beta)": "Surface vidéo native (bêta)",
  "Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.":
      "Affiche l’image comme les applications TV natives, pour un HDR délavé ou des éclairs verts sous le guide (Fire TV Cube, NVIDIA Shield). Redémarrez l’application après l’avoir modifié. Si l’image manque, est mal placée ou si les menus s’affichent mal, désactivez-le et envoyez-nous un journal.",
  "Close the app completely and open it again to apply this change.":
      "Fermez complètement l’application et rouvrez-la pour appliquer ce changement.",
  "Green flicker fix (test)": "Correctif du scintillement vert (test)",
  "For green flashes on the picture while the guide or a menu is over it (NVIDIA Shield). Unlike Compatibility video it keeps HDR. Applies from the next channel. If the guide or menus disappear behind the video, turn it off.":
      "Pour les éclairs verts sur l’image quand le guide ou un menu est par-dessus (NVIDIA Shield). Contrairement à Vidéo compatible, le HDR est conservé. S’applique à la prochaine chaîne. Si le guide ou les menus disparaissent derrière la vidéo, désactivez-le.",
  'Automatic: on for this device.': 'Automatique : activé pour cet appareil.',
  '1 hour': '1 heure',
  '{h} hours': '{h} heures',

  'Sort groups': 'Trier les groupes',
  'Provider order': 'Ordre du fournisseur',
  'Name A–Z': 'Nom A–Z',
  'Name Z–A': 'Nom Z–A',

  // ── Startup / catalog sync ───────────────────────────────────────────
  'Starting...': "Démarrage…",
  'Content updated': "Contenu mis à jour",
  'Startup failed:\n{bootstrapError}': "Échec du démarrage :\n{bootstrapError}",
  'Retry': "Réessayer",
  'Your catalog has never been fully synced.':
      "Votre catalogue n'a jamais été entièrement synchronisé.",
  'Your catalog was last fully synced earlier today.':
      "Dernière synchro complète du catalogue : plus tôt aujourd'hui.",
  'Your catalog was last fully synced {days} day{s} ago.':
      "Dernière synchro complète du catalogue : il y a {days} jour{s}.",
  'Update content now?': "Mettre à jour le contenu?",
  'This can take a few minutes on a large catalog. Skipping opens the app with what\'s already cached.':
      "Ça peut prendre quelques minutes avec un gros catalogue. Si vous passez, l'appli s'ouvre avec ce qui est déjà en cache.",
  'Skip for now': "Plus tard",
  'Update': "Mettre à jour",
  'Loading movies & TV shows...': "Chargement des films et séries…",
  'Connecting to server...': "Connexion au serveur…",
  'Updating Content': "Mise à jour du contenu",
  '{done} / {total} categories': "{done} / {total} catégories",
  'This happens every few days to keep your catalog current — everyday launches open straight in.':
      "Ça se fait aux quelques jours pour garder votre catalogue à jour — les autres jours, l'appli s'ouvre directement.",
  'Re-checks every visible category for new content. This can take a few minutes on a large catalog.':
      "Revérifie chaque catégorie visible pour du nouveau contenu. Ça peut prendre quelques minutes avec un gros catalogue.",
  'Cancel': "Annuler",

  // ── Multiview ────────────────────────────────────────────────────────
  'Multiview': "Multivue",
  'Layout': "Disposition",
  '2 channels': "2 chaînes",
  '4 channels': "4 chaînes",
  '= audio — click a channel to switch':
      "= audio — cliquez sur une chaîne pour changer",
  'Reload': "Recharger",
  'Change channel': "Changer de chaîne",
  'Remove': "Retirer",
  'Search channels...': "Rechercher des chaînes…",
  'Before you start': "Avant de commencer",
  'Every screen in Multiview is its own connection to your provider. Your playlist must allow at least as many connections as screens you open (see Max connections in Playlist Manager).\n\nIf two screens share an account that allows only one connection, they keep kicking each other off and will freeze or buffer. Tip: use channels from different playlists, one per account.\n\nA screen that freezes restarts on its own. If it doesn\'t, press OK on it and choose Reload.':
      "Chaque écran de la Multivue est une connexion distincte à votre fournisseur. Votre liste doit permettre au moins autant de connexions que d'écrans ouverts (voir Connexions max. dans Gestion des listes).\n\nSi deux écrans partagent un compte qui ne permet qu'une connexion, ils se déconnectent l'un l'autre et vont figer ou charger sans arrêt. Astuce : prenez des chaînes de listes différentes, une par compte.\n\nUn écran figé redémarre tout seul. Sinon, appuyez sur OK dessus et choisissez Recharger.",
  'Don\'t show this again': "Ne plus afficher",
  'OK': "OK",
  'Couldn\'t start that channel': "Impossible de lancer cette chaîne",
  'This box can\'t decode this many full-HD screens at once. Close a screen, or pick an HD or SD version of a channel.':
      "Cet appareil ne peut pas décoder autant d'écrans Full HD à la fois. Fermez un écran, ou choisissez une version HD ou SD d'une chaîne.",
  'For 3 or 4 screens, 720p channels play smoothest.':
      "Avec 3 ou 4 écrans, les chaînes en 720p sont les plus fluides.",
  'Screen {n} now plays a 720p copy: {name}':
      "L'écran {n} passe à une copie en 720p : {name}",
  'Multiview frame saver': "Économiseur d'images Multiview",
  'Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can\'t keep up.':
      "Les écrans Multiview sans son sautent une image sur deux (une chaîne à 50 i/s passe à 25), pour que l'appareil puisse décoder plus d'écrans à la fois. L'écran avec le son garde toutes ses images. Auto : seulement quand l'appareil n'arrive plus à suivre.",
  'Always': "Toujours",
  'Auto (on)': "Auto (actif)",
  'Frame saver': "Économiseur d'images",
  'Frame saver on: silent screens skip every other frame so this box can keep up.':
      "Économiseur d'images actif : les écrans sans son sautent une image sur deux pour que l'appareil suive.",
  'Full screen': "Plein écran",
  'Windowed': "Fenêtré",
  '4 screens': "4 écrans",
  '1 + 3 screens': "1 + 3 écrans",
  'Move to the big screen': "Mettre sur le grand écran",
  'Swap mode': "Mode échange",
  'SWAP': "ÉCHANGE",
  'Arrows swap · OK or Back to finish':
      "Flèches : échanger · OK ou Retour : terminer",
  '2 screens': "2 écrans",
  '= audio — Select to switch, hold Select for options':
      "= audio — OK pour changer, maintenir OK pour les options",
  'Pick a channel': "Choisir une chaîne",
  'No channels found': "Aucune chaîne trouvée",
  'Open in Multiview': "Ouvrir en Multivue",

  // ── Player ───────────────────────────────────────────────────────────
  'Recall — recently watched': "Rappel — chaînes récentes",
  'No other live channels watched yet this session.':
      "Aucune autre chaîne en direct regardée pendant cette session.",
  'Recall — go back to a recent channel':
      "Rappel — revenir à une chaîne récente",
  'Remove from favorites': "Retirer des favoris",
  'Add to favorites': "Ajouter aux favoris",
  'Reload channel': "Recharger la chaîne",
  'Previous episode': "Épisode précédent",
  'Next episode': "Épisode suivant",
  'Ending now': "Fin imminente",
  '{minutes} min left': "Encore {minutes} min",
  'Back': "Retour",
  'Fit to screen': "Ajuster à l'écran",
  'Fill screen': "Remplir l'écran",
  'Closed captions (CC) — if the channel broadcasts them':
      "Sous-titres codés (CC) — si la chaîne les diffuse",
  'Up Next': "À suivre",
  'Playing in {countdown}s': "Lecture dans {countdown} s",
  'Playing now...': "Lecture…",
  'Play now': "Lire maintenant",
  'Dismiss': "Ignorer",
  'Select a channel to start watching': "Choisissez une chaîne pour commencer",
  'Switch to {p}: {name}': "Passer à {p} : {name}",
  'Switch to {playlistName}: {name}': "Passer à {playlistName} : {name}",
  'Technical details': "Détails techniques",
  "This is a Dolby Vision video, and this device can't play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.":
      "Cette vidéo est en Dolby Vision, et cet appareil ne peut pas lire ce type de Dolby Vision. Choisissez une version sans DV (HDR10 ou SDR) si votre source en propose une.",
  "This channel is protected (DRM) and couldn't be unlocked. The keys in your playlist may be out of date, or this device can't play this kind of protection.":
      "Cette chaîne est protégée (DRM) et n'a pas pu être déverrouillée. Les clés de votre liste de lecture sont peut-être périmées, ou cet appareil ne prend pas en charge ce type de protection.",
  "The server sent an empty answer instead of the video. This channel may only play in its own country.":
      "Le serveur a renvoyé une réponse vide au lieu de la vidéo. Cette chaîne n'est peut-être disponible que dans son pays.",
  "This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.":
      "Ce flux n'arrêtait pas de se couper et de redémarrer, la lecture a donc été arrêtée. Réessayez la chaîne dans un instant ou choisissez-en une autre.",
  'This device\'s video decoder couldn\'t play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.':
      "Le décodeur vidéo de cet appareil n'a pas pu lire ce flux — probablement du 4K HDR (HEVC 10 bits). Si votre fournisseur offre une version HD (non 4K) de cette chaîne ou de ce titre, essayez-la. Si une autre appli lit ce flux sur cet appareil, signalez-le avec une photo des détails techniques ci-dessous.",
  'Playback error:\n{raw}': "Erreur de lecture :\n{raw}",
  "Server error {code}": "Erreur serveur {code}",
  "The provider's server had a problem. Try again in a moment.":
      "Le serveur du fournisseur a rencontré un problème. Réessayez dans un instant.",
  "The provider refused the stream: check that your account is active and not already in use on another device.":
      "Le fournisseur a refusé le flux : vérifiez que votre compte est actif et pas déjà utilisé sur un autre appareil.",
  "The provider has no stream at this address: the channel or title may have been removed.":
      "Le fournisseur n'a aucun flux à cette adresse : la chaîne ou le titre a peut-être été retiré.",
  "The provider rejected the request.": "Le fournisseur a rejeté la demande.",
  "Couldn't reach the provider's server. Check your internet connection, or the server may be down.":
      "Impossible de joindre le serveur du fournisseur. Vérifiez votre connexion Internet, ou le serveur est peut-être hors service.",
  "Couldn't find the provider's server address. Check your internet connection or DNS settings, or try again later.":
      "Impossible de trouver l'adresse du serveur du fournisseur. Vérifiez votre connexion Internet ou vos paramètres DNS, ou réessayez plus tard.",
  'Subtitles': "Sous-titres",
  "1 game": "1 match",
  "{live} live": "{live} en direct",
  "Leagues with games": "Ligues avec des matchs",
  "All leagues": "Toutes les ligues",
  "{n} games": "{n} matchs",
  "{n} games · {live} live": "{n} matchs · {live} en direct",
  "No games": "Aucun match",
  "Favourite networks": "Réseaux favoris",
  "Favourite this network": "Ajouter ce réseau aux favoris",
  "Remove from favourite networks": "Retirer des réseaux favoris",
  "Networks": "Réseaux",
  "Other sports channels": "Autres chaînes sportives",
  "On now": "En ce moment",
  "Programmes": "Émissions",
  "No channel matches these filters.":
      "Aucune chaîne ne correspond à ces filtres.",
  "No sports channels found in your playlists.":
      "Aucune chaîne sportive trouvée dans vos listes.",
  "Empty list: hold OK on any channel card to add it here.":
      "Liste vide : maintenez OK sur une carte de chaîne pour l'ajouter ici.",
  "OK · Full screen   Hold OK · Pick a channel   Back · Stop":
      "OK · Plein écran   Maintenir OK · Choisir une chaîne   Retour · Arrêter",
  "OK · Preview   Hold OK · Pick a channel or add to a list":
      "OK · Aperçu   Maintenir OK · Choisir une chaîne ou l'ajouter à une liste",
  "See all": "Tout voir",
  "Update automatically": "Mettre à jour automatiquement",
  "Live stream format: HLS": "Format des flux en direct : HLS",
  "Off: MPEG-TS (default, fastest start). On: HLS, like the HLS option in TiviMate. Plays about 10 seconds further behind live, but hides servers that send live TV in bursts. Applies from the next channel.":
      "Désactivé : MPEG-TS (par défaut, démarrage le plus rapide). Activé : HLS, comme l'option HLS de TiviMate. Joue environ 10 secondes plus loin du direct, mais masque les serveurs qui envoient la télé en direct par à-coups. S'applique à partir de la prochaine chaîne.",
  "On: when an update is due, it runs at launch without asking. Off: the app asks \"Update content now?\" first.":
      "Activé : quand une mise à jour est due, elle se lance au démarrage sans demander. Désactivé : l'appli demande d'abord « Mettre à jour le contenu maintenant ? ».",
  "Open on": "Ouvrir sur",
  "{section}. Where the app opens after starting. With \"Resume last channel in full screen\" on, the channel then plays in the background instead.":
      "{section}. L'écran où l'appli s'ouvre au démarrage. Si « Reprendre la dernière chaîne en plein écran » est activé, la chaîne joue alors en arrière-plan.",
  "Subtitle size": "Taille des sous-titres",
  "Enter a name first": "Saisissez d’abord un nom",
  "Dolby Vision (profile {p}, no HDR10 fallback)":
      "Dolby Vision (profil {p}, sans repli HDR10)",
  "Dolby Vision (profile {p}, HDR10 compatible)":
      "Dolby Vision (profil {p}, compatible HDR10)",
  "Dolby Vision (profile {p}, HLG compatible)":
      "Dolby Vision (profil {p}, compatible HLG)",
  "Dolby Vision (profile {p})": "Dolby Vision (profil {p})",
  "Extra small": "Très petite",
  "Small": "Petite",
  "Normal": "Normale",
  "Large": "Grande",
  "Extra large": "Très grande",
  'Off': "Désactivés",
  'Forced': "Forcés",
  'Online': 'En ligne',
  'Search online subtitles': 'Chercher des sous-titres en ligne',
  'From your add-ons (Settings > Playlists & sources > Online subtitles)':
      'Avec vos modules (Paramètres > Listes et sources > Sous-titres en ligne)',
  'Online subtitles': 'Sous-titres en ligne',
  'No subtitles found for this title.':
      'Aucun sous-titre trouvé pour ce titre.',
  "Couldn't download that subtitle. Try another.":
      'Impossible de télécharger ce sous-titre. Essayez-en un autre.',
  'Add-ons': 'Modules',
  'Online subtitles in more languages':
      'Sous-titres en ligne dans plus de langues',
  'Remove {name}?': 'Retirer {name} ?',
  "That link isn't a subtitle add-on (only subtitle add-ons are supported).":
      "Ce lien n'est pas un module de sous-titres (seuls ceux-ci sont pris en charge).",
  'That add-on is already in the list.': 'Ce module est déjà dans la liste.',
  '{name} added.': '{name} ajouté.',
  "Add-ons find subtitles online for movies and episodes, in many languages. They are free community services, separate from your provider — VesperTV only uses them for subtitles. Turn one on, then pick \"Search online subtitles\" in the player's Subtitles button.":
      'Les modules trouvent des sous-titres en ligne pour les films et les épisodes, dans de nombreuses langues. Ce sont des services communautaires gratuits, distincts de votre fournisseur — VesperTV ne les utilise que pour les sous-titres. Activez-en un, puis choisissez « Chercher des sous-titres en ligne » dans le bouton Sous-titres du lecteur.',
  'Subtitle add-ons': 'Modules de sous-titres',
  'Subtitles in 60+ languages from OpenSubtitles.org':
      'Sous-titres en plus de 60 langues depuis OpenSubtitles.org',
  'Hold OK to remove': 'Maintenir OK pour retirer',
  'Add an add-on': 'Ajouter un module',
  'Add-on link (ends with manifest.json)':
      'Lien du module (se termine par manifest.json)',
  'Only subtitle add-ons work here. When one is on, the title and episode you are watching are sent to it to find subtitles; nothing else is shared.':
      "Seuls les modules de sous-titres fonctionnent ici. Quand l'un est activé, le titre et l'épisode que vous regardez lui sont envoyés pour trouver des sous-titres ; rien d'autre n'est partagé.",
  'Looking for {language} subtitles…':
      "Recherche de sous-titres en {language}…",
  'No {language} subtitles for this title.':
      "Aucun sous-titre en {language} pour ce titre.",
  'No {language} subtitles online for this title.':
      "Aucun sous-titre en {language} en ligne pour ce titre.",
  'Track {id}': "Piste {id}",
  'Audio {n}': "Audio {n}",
  'Audio Track': "Piste audio",
  'Audio track': "Piste audio",

  // ── Catalog / browse ─────────────────────────────────────────────────
  'Sort': "Trier",
  'Default': "Par défaut",
  'A to Z': "A à Z",
  'Z to A': "Z à A",
  'Rating (high to low)': "Note (décroissante)",
  'Date added/updated': "Date d'ajout/MAJ",
  'Fetching TMDB release dates... {done}/{total}':
      "Récupération des dates de sortie TMDB… {done}/{total}",
  'Added to Favorites': "Ajouté aux favoris",
  'Removed from Favorites': "Retiré des favoris",
  'No items in this group.': "Rien dans ce groupe.",
  'Re-checks your M3U playlist URL(s) for new content.':
      "Revérifie l'URL de vos listes M3U pour du nouveau contenu.",
  'Set your playlist source in Settings first.':
      "Configurez d'abord votre liste dans les Paramètres.",
  'Continue Watching': "Reprendre l'écoute",
  'Search': "Recherche",
  'Update content': "MAJ du contenu",
  'Update EPG now': "MAJ du guide",
  'Settings': "Paramètres",
  'No TV shows found. Pick a category on the left.':
      "Aucune série trouvée. Choisissez une catégorie à gauche.",
  'No channels found.': "Aucune chaîne trouvée.",
  'Loading playlist...': "Chargement de la liste…",
  'Failed to load playlist.': "Échec du chargement de la liste.",
  'Open Settings': "Ouvrir les paramètres",
  '{p}% watched': "{p} % vu",
  'Resume': "Reprendre",
  'Play': "Lire",
  'Restart': "Recommencer",
  'Failed to load episodes.': "Échec du chargement des épisodes.",
  "Your provider has no episodes for this show. If it is also in Movies, play it from there.":
      "Votre fournisseur n'a aucun épisode pour cette série. Si elle est aussi dans Films, lancez-la de là.",
  'No episodes found.': "Aucun épisode trouvé.",
  'Season {season}': "Saison {season}",
  'Expand catalog': "Catalogue complet",
  'Expand collection': "Collection complète",
  'Draw the menus inside the app window':
      "Dessiner les menus dans la fenêtre de l'app",
  'On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.':
      "Activé par défaut. Désactivé, les menus ont leur propre couche, que certains boîtiers dessinent plus fluidement, mais d'autres affichent alors des images à moitié dessinées (le bas noir avec un bord en escalier) pendant qu'une chaîne joue dans le guide ou sur l'Accueil. Redémarrez l'app après le changement.",
  'Keep groups open': "Garder les groupes ouverts",
  'The TV tab\'s groups stay open beside the channels after you pick one.':
      "Les groupes de l'onglet TV restent ouverts à côté des chaînes après votre choix.",
  'Show channels while moving through groups':
      "Afficher les chaînes en parcourant les groupes",
  'The channels of the group you move onto show right away, without pressing OK.':
      "Les chaînes du groupe sur lequel vous passez s'affichent tout de suite, sans appuyer sur OK.",
  'Quality on the preview': "Qualité sur l'aperçu",
  'HD, FHD or 4K and the frame rate in a corner of the guide\'s preview.':
      "HD, FHD ou 4K et la fréquence d'images dans un coin de l'aperçu du guide.",
  'Keep the side panel open': "Garder le panneau latéral ouvert",
  'Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.':
      "Gauche dans le lecteur plein écran ouvre le panneau latéral (Dernières chaînes, Mes équipes, En direct). Activé : il reste ouvert après le choix d'une chaîne. Retour le ferme.",
  'Switch channels while moving in the side panel':
      "Changer de chaîne en parcourant le panneau latéral",
  'The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.':
      "La chaîne change quand la sélection s'arrête dessus, sans appuyer sur OK. Le panneau latéral reste ouvert.",
  'NFL RedZone button': "Bouton NFL RedZone",
  'The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.':
      "Le bouton RedZone à côté de Classement, affiché quand une liste a une chaîne NFL RedZone. Enregistré pour ce profil.",
  'Hide this button': "Masquer ce bouton",
  'Settings > {tab} brings it back.': "Paramètres > {tab} le fait revenir.",
  'Enter a full http(s):// link to an XMLTV file.':
      "Entrez un lien http(s):// complet vers un fichier XMLTV.",
  'This guide is already in the list.': "Ce guide est déjà dans la liste.",
  'Five extra guides at most.': "Cinq guides supplémentaires au maximum.",
  'Guide added. Updating the guide…': "Guide ajouté. Mise à jour du guide…",
  'Guide removed.': "Guide retiré.",
  'More guides for this playlist': "Autres guides pour cette liste",
  'They load after the guide of the playlist, in this order. A channel an earlier guide already fills keeps it, so these only fill the gaps. A channel is filled when the ids in the feed match it, or once you assign it a guide channel.':
      "Ils se chargent après le guide de la liste, dans cet ordre. Une chaîne déjà remplie par un guide précédent le garde : ceux-ci ne comblent que les trous. Une chaîne est remplie quand les identifiants du flux lui correspondent, ou une fois que vous lui attribuez une chaîne de guide.",
  'Another guide (XMLTV) URL': "URL d'un autre guide (XMLTV)",
  'Add guide': "Ajouter le guide",
  'Oldest': "Plus anciens",
  'Most popular': "Les plus populaires",
  'Filter': "Filtrer",
  'Catalog': "Catalogue",
  'Decade': "Décennie",
  'Clear filters': "Effacer les filtres",
  'Loading every title…': "Chargement de tous les titres…",
  'These titles carry nothing to filter by.':
      "Ces titres n'ont rien pour filtrer.",
  "Finding years…": "Recherche des années…",
  'No titles match these filters.': "Aucun titre ne correspond à ces filtres.",
  '{n}s': "Années {n}",
  'Year': "Année",
  'All years': "Toutes les années",
  'Browse': "Parcourir",
  'Playlist': "Liste",
  'Previous': "Précédent",
  'Next': "Suivant",
  'Loading...': "Chargement…",
  'Loading…': "Chargement…",
  'No recently added movies yet': "Aucun film ajouté récemment",
  'Loading movie categories...': "Chargement des catégories de films…",
  'No recently added shows yet': "Aucune série ajoutée récemment",
  'Loading TV show categories...': "Chargement des catégories de séries…",
  "What's New": "Nouveautés",

  // ── Search ───────────────────────────────────────────────────────────
  'Switch Profile': "Changer de profil",
  'Restricted': "Restreint",
  'Search everything...': "Tout rechercher…",
  'Search everything... (press OK to type)':
      "Tout rechercher… (OK pour écrire)",
  'Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.':
      "Le catalogue complet charge encore en arrière-plan ({warmCatalogDone}/{warmCatalogTotal} catégories) — certains résultats peuvent manquer.",
  'Search Live TV, Movies & TV Shows':
      "Rechercher télé en direct, films et séries",
  'Recent searches': "Recherches récentes",
  'Clear': "Effacer",
  'Live TV': "Télé en direct",
  'Movies': "Films",
  'TV Shows': "Séries",
  'Nothing found': "Aucun résultat",

  // ── Sports ───────────────────────────────────────────────────────────
  'Sports': "Sports",
  'this team': "cette équipe",
  'My Teams': "Mes équipes",
  'Last channels': "Dernières chaînes",
  'No other source found for this game.':
      "Aucune autre source trouvée pour ce match.",
  '◀ ▶ tabs  ·  OK to watch  ·  Back to close':
      "◀ ▶ onglets  ·  OK pour regarder  ·  Retour pour fermer",
  'None of your teams play today.':
      "Aucune de vos équipes ne joue aujourd'hui.",
  'Follow teams from {tab} > Standings to see them here.':
      "Suivez des équipes dans {tab} > Classement pour les voir ici.",
  'No games from your leagues are live right now.':
      "Aucun match de vos ligues n'est en direct pour l'instant.",
  'Hold OK on a team to unfollow · on a game to pick the channel':
      "Maintenir OK sur une équipe pour ne plus la suivre · sur un match pour choisir la chaîne",
  'Add team': "Ajouter une équipe",
  'Follow one from Standings': "Suivre depuis le classement",
  'Could not load': "Chargement impossible",
  'Follow your teams to see them here': "Suivez vos équipes pour les voir ici",
  'Follow another team': "Suivre une autre équipe",
  'Add team opens Standings: hold OK on a team to follow it.':
      "« Ajouter une équipe » ouvre le classement : maintenez OK sur une équipe pour la suivre.",
  'This team could not be loaded. Check the connection.':
      "Impossible de charger cette équipe. Vérifiez la connexion.",
  'Next 2 weeks': "2 prochaines semaines",
  'No games in the next two weeks.':
      "Aucun match dans les deux prochaines semaines.",
  'vs': "c.",
  'at': "@",
  'Today {time}': "Auj. {time}",
  'Tomorrow {time}': "Demain {time}",
  'Last game: {opponent} · Final': "Dern. match : {opponent} · Fin",
  'Last game: {result} {mine}-{other} {opponent}':
      "Dern. match : {result} {mine}-{other} {opponent}",
  'LIVE': "EN DIRECT",
  'Looking…': "Recherche…",
  'TEAM': "ÉQUIPE",
  'Later today': "Plus tard aujourd'hui",
  'Tomorrow': "Demain",
  'Not played': "Non joués",
  'Scheduled': "À venir",
  'Live now': "En direct",
  'Final': "Fin",
  'All': "Tout",
  'Edit leagues': "Ligues",
  'Scores hidden': "Pointages cachés",
  'Scores shown': "Pointages affichés",
  'Yesterday': "Hier",
  'Today': "Aujourd'hui",
  'Day': "Jour",
  'OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games':
      "OK : regarder  ·  OK de nouveau : plein écran  ·  Maintenir OK : stats  ·  ▼ tous les matchs",
  'OK again on a game: full screen  ·  ▶❚❚: stop':
      "OK de nouveau sur un match : plein écran  ·  ▶❚❚ : arrêter",
  'Standings': "Classement",
  '{name} standings': "Classement {name}",
  '{name} championship': "Championnat {name}",
  'No games on this day for your leagues':
      "Aucun match ce jour-là dans vos ligues",
  'Try another day, or add leagues with Edit leagues.':
      "Essayez un autre jour ou ajoutez des ligues avec le bouton Ligues.",
  'Live now  {count}': "En direct  {count}",
  'Live': "En direct",
  'Starts in {p}{p2}m': "Dans {p}{p2} min",
  'Looking for the channel…': "Recherche de la chaîne…",
  'No channel found — OK to pick one':
      "Aucune chaîne trouvée — OK pour en choisir une",
  'Hold OK to pick or swap the channel':
      "Maintenir OK : choisir/changer la chaîne",
  'Hold OK: pick the channel  ·  ▶❚❚: watch here':
      "Maintenir OK : choisir la chaîne  ·  ▶❚❚ : regarder ici",
  'Tap the game again: full screen  ·  Back: stop':
      "Touchez le match à nouveau : plein écran  ·  Retour : arrêter",
  'Tap: watch here  ·  Hold: pick the channel':
      "Toucher : regarder ici  ·  Maintenir : choisir la chaîne",
  'Play here': "Lire ici",
  '{channel} · plays at the top of {tab}': "{channel} · joue en haut de {tab}",
  '▶❚❚: watch this game  ·  Back: playing game':
      "▶❚❚ : regarder ce match  ·  Retour : match en cours",
  'OK: full screen  ·  ▶❚❚ or Back: stop':
      "OK : plein écran  ·  ▶❚❚ ou Retour : arrêter",
  'Still looking for channels…': "Recherche de chaînes en cours…",
  'No channel found for this game': "Aucune chaîne trouvée pour ce match",
  'On {matches} channel{s}': "Sur {matches} chaîne{s}",
  'Pick the channel': "Choisir la chaîne",
  'Choose a different channel': "Choisir une autre chaîne",
  'Search your channels — it can be remembered for this game or team':
      "Cherchez dans vos chaînes — le choix peut être retenu pour ce match ou cette équipe",
  'Forget my pick': "Oublier mon choix",
  'Go back to the automatic match': "Revenir au choix automatique",
  'Remember this channel?': "Retenir cette chaîne?",
  'Just this game': "Ce match seulement",
  'Best for channels named after one game':
      "Idéal pour les chaînes nommées d'après un match",
  'Always for the {shortName}': "Toujours pour les {shortName}",
  'Best for a regular channel, like a regional network':
      "Idéal pour une chaîne régulière, comme un réseau régional",
  'Leagues': "Ligues",
  'Save': "Enregistrer",
  'Pick the channel for {title}': "Choisir la chaîne pour {title}",
  'Search channels': "Rechercher des chaînes",
  'No channels match "{query}"': "Aucune chaîne ne correspond à « {query} »",
  '{results}{p} channels': "{results}{p} chaînes",
  '{group} · Now: {now}': "{group} · En cours : {now}",
  'Preseason': "Présaison",
  'Pick a league above, then hold OK on a team to follow it. Back returns to My Teams.':
      "Choisissez une ligue en haut, puis maintenez OK sur une équipe pour la suivre. Retour ramène à Mes équipes.",
  'Standings could not be loaded. Check the connection.':
      "Impossible de charger le classement. Vérifiez la connexion.",
  'switch conference': "changer d'association",
  'switch table': "changer de tableau",
  'Hold OK on a team to follow it (My Teams)':
      "Maintenir OK sur une équipe pour la suivre (Mes équipes)",
  'Your pick': "Votre choix",
  'Found by its name': "Trouvée par son nom",
  'Found in the guide': "Trouvée dans le guide",
  "Team's channel, no guide listing": "Chaîne de l'équipe, pas dans le guide",
  "Broadcaster, no guide listing": "Diffuseur, pas dans le guide",
  "Only on a hidden channel": "Seulement sur une chaîne masquée",
  "Not in your guide yet": "Pas encore dans votre guide",
  "On a hidden channel — OK to pick one":
      "Sur une chaîne masquée — OK pour en choisir une",
  "Not in your guide yet — OK to pick one":
      "Pas encore dans votre guide — OK pour en choisir une",
  "Only found on {channel}, which is hidden in your lists.":
      "Trouvé seulement sur {channel}, qui est masquée dans vos listes.",
  "Your guide doesn't cover this game's time yet. Update the guide closer to the game.":
      "Votre guide ne couvre pas encore l'heure de ce match. Mettez le guide à jour plus près du match.",
  "No channel name or guide listing names this game.":
      "Aucun nom de chaîne ni programme du guide ne mentionne ce match.",
  'Some scores could not be loaded. Check the connection.':
      "Certains pointages n'ont pas pu être chargés. Vérifiez la connexion.",
  'Unfollow': "Ne plus suivre",
  'Follow': "Suivre",
  'Remove from My Teams': "Retirer de Mes équipes",
  'Add to My Teams — their games show first in {tab}':
      "Ajouter à Mes équipes — leurs matchs s'affichent en premier dans {tab}",
  // Results (W/L/D = victory/defeat/draw) and standings columns.
  'W': "V",
  'L': "D",
  'D': "N",
  'T': "N",
  'GP': "PJ",
  'GD': "DIFF",
  'PTS': "PTS",
  'OTL': "DP",
  'DIFF': "DIFF",
  'STRK': "SÉQ",
  'L10': "10 DER",
  'REC': "V-D",
  'PF': "PP",
  'PA': "PC",
  'HOME': "DOM",
  'AWAY': "ÉTR",
  'PCT': "PCT",
  'GB': "DIFF",

  // ── TV home ──────────────────────────────────────────────────────────
  'TV': "Télé",
  'Favorites': "Favoris",
  'Favourites': "Favoris",
  'Remove from Favourites': "Retirer des favoris",
  'Add to Favourites': "Ajouter aux favoris",
  'Cancel Hide': "Annuler le masquage",
  'Hide Group': "Masquer le groupe",
  'Move Up / Down': "Monter / descendre",
  "Show": "Afficher",
  "Hide": "Masquer",
  "Hidden here · {n} groups": "Masquée ici · {n} groupes",
  "At least one playlist stays shown.": "Au moins une playlist reste affichée.",
  "{name} hidden in {tab}": "{name} masquée dans {tab}",
  "{name} shown in {tab}": "{name} affichée dans {tab}",
  "Playlists": "Playlists",
  "Jump to playlist": "Aller à la playlist",
  "{n} groups": "{n} groupes",
  "Background video": "Vidéo en arrière-plan",
  "Mute": "Couper le son",
  "Unmute": "Rétablir le son",
  "Show under Other": "Afficher dans Autre",
  "On: this source only appears behind the Other genre filter (Movies and TV Shows). Off: in the main rows. Press Refresh in Media Hub after changing this.":
      "Activé : cette source n'apparaît que derrière le filtre de genre Autre (Films et Séries). Désactivé : dans les rangées principales. Appuyez sur Actualiser dans Media Hub après un changement.",
  "Use the Other filter in Media Hub > Movies / TV Shows > Genre to see this source.":
      "Utilisez le filtre Autre dans Media Hub > Films / Séries > Genre pour voir cette source.",
  "Back to main": "Retour au principal",
  "Compatibility video": "Vidéo compatible",
  "Turn this on if the picture shows twice, in the wrong size or as coloured stripes (older Fire TV sticks). Applies from the next channel. On by default on Android 7 and older.":
      "Activez ceci si l'image s'affiche en double, à la mauvaise taille ou en rayures de couleur (anciennes clés Fire TV). S'applique à partir de la chaîne suivante. Activé par défaut sur Android 7 et versions antérieures.",
  "Hide the live picture behind other pages":
      "Masquer l'image en direct derrière les autres pages",
  "A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device's software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.":
      "Une chaîne en direct continue derrière {tab}, Paramètres et Recherche. Certaines clés Fire TV continuent d'afficher son image par-dessus ces pages. Activez cette option si cela arrive : le son continue, seule l'image est masquée jusqu'à votre retour. Mettre à jour le logiciel de l'appareil (Fire TV : Paramètres > Ma Fire TV > À propos > Rechercher des mises à jour) peut aussi régler le problème.",
  'Go to row': "Aller à la rangée",
  "Typing a server address and password with a remote is painful. Scan this code with your phone camera and sign in there — the details appear here for you to check and connect.":
      "Taper une adresse de serveur et un mot de passe avec une télécommande est pénible. Scannez ce code avec l'appareil photo de votre téléphone et connectez-vous là-bas — les informations apparaissent ici pour que vous les vérifiiez.",
  "Check the details here, then press Connect.":
      "Vérifiez les informations ici, puis appuyez sur Connecter.",
  "{n} other catalogs": "{n} autres catalogues",
  "Use the Other filter in Media Hub > Movies > Genre to see this content.":
      "Utilisez le filtre Autres dans Media Hub > Films > Genre pour voir ce contenu.",
  "Backup & restore": "Sauvegarde et restauration",
  "Save everything to a file on this device":
      "Tout enregistrer dans un fichier sur cet appareil",
  "Back up now": "Sauvegarder maintenant",
  "Playlists, favourites, profiles, progress and settings, saved to {path}":
      "Playlists, favoris, profils, progression et réglages, enregistrés dans {path}",
  "Automatic backup": "Sauvegarde automatique",
  "When VesperTV starts. Keeps the last {n}.":
      "Au démarrage de VesperTV. Garde les {n} dernières.",
  "How often": "Fréquence",
  "Every day": "Tous les jours",
  "Every 3 days": "Tous les 3 jours",
  "Every week": "Toutes les semaines",
  "Every 2 weeks": "Toutes les 2 semaines",
  "Every month": "Tous les mois",
  "Restore from a file": "Restaurer depuis un fichier",
  "Pick a backup file, e.g. after reinstalling VesperTV":
      "Choisissez un fichier de sauvegarde, par exemple après avoir réinstallé VesperTV",
  "Backups": "Sauvegardes",
  "No backups yet.": "Aucune sauvegarde pour l'instant.",
  "Backups include your playlist logins. Keep the files private.":
      "Les sauvegardes contiennent les identifiants de vos playlists. Gardez ces fichiers privés.",
  "Manual": "Manuelle",
  "Restore this backup": "Restaurer cette sauvegarde",
  "Restore": "Restaurer",
  "Restore backup?": "Restaurer la sauvegarde ?",
  "Everything on this device (playlists, favourites, profiles, settings) is replaced by the backup from {from}. Your current setup is saved as an automatic backup first. VesperTV closes afterwards.":
      "Tout ce qui est sur cet appareil (playlists, favoris, profils, réglages) est remplacé par la sauvegarde du {from}. Votre configuration actuelle est d'abord enregistrée comme sauvegarde automatique. VesperTV se ferme ensuite.",
  "the chosen file": "le fichier choisi",
  "Backup restored": "Sauvegarde restaurée",
  "Backup saved to {path}": "Sauvegarde enregistrée dans {path}",
  "Backup failed: {error}": "Échec de la sauvegarde : {error}",
  "VesperTV needs storage access to save backups.":
      "VesperTV a besoin de l'accès au stockage pour enregistrer les sauvegardes.",
  "Couldn't read the backup folder: {error}":
      "Impossible de lire le dossier de sauvegarde : {error}",
  "Couldn't read this backup: {error}":
      "Impossible de lire cette sauvegarde : {error}",
  "Couldn't delete this backup.": "Impossible de supprimer cette sauvegarde.",
  "This device has no file picker. Copy the backup into {path} on this device instead.":
      "Cet appareil n'a pas de sélecteur de fichiers. Copiez plutôt la sauvegarde dans {path} sur cet appareil.",
  "This file is not a VesperTV backup.":
      "Ce fichier n'est pas une sauvegarde VesperTV.",
  "Up / Down moves {name}. OK when done.":
      "Haut / Bas déplace {name}. OK pour terminer.",
  "Mix playlists in Favourites": "Mélanger les playlists dans les favoris",
  "Mix playlists in groups": "Mélanger les playlists dans les groupes",
  "The TV tab's groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.":
      "Les groupes de l'onglet TV de toutes les playlists en une seule liste que vous ordonnez librement (Monter / Descendre, Trier les groupes), au lieu d'un bloc par playlist. Chaque profil a la sienne.",
  "All playlists": "Toutes les playlists",
  "TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.":
      "Les favoris TV, Films et Séries de toutes les playlists dans une seule liste de A à Z, au lieu d'une liste par playlist.",
  'Move to Top': "Mettre en haut",
  'Unhide this channel': "Réafficher cette chaîne",
  'Hide this channel': "Masquer cette chaîne",
  'Double': "Double",
  'for groups': "pour les groupes",
  'Exit': "Quitter",
  'Exit {appName}?': "Quitter {appName}?",
  'Are you sure you want to exit {appName}?':
      "Voulez-vous vraiment quitter {appName}?",
  'Stay': "Rester",
  'History': "Historique",
  'No channels watched yet.': "Aucune chaîne regardée pour l'instant.",
  'Update Content': "MAJ du contenu",
  'Minimize': "Réduire",
  'Close': "Fermer",
  'Exit {appName}': "Quitter {appName}",
  'Long-press a group elsewhere to favorite the whole thing.':
      "Maintenez OK sur un groupe ailleurs pour l'ajouter en entier aux favoris.",
  'Nothing playing': "Rien en lecture",
  'Click to resume': "Cliquer pour reprendre",
  'Filter channels in this group...': "Filtrer les chaînes de ce groupe…",
  'Close filter': "Fermer le filtre",
  'Hidden — find it again in Settings > Playlist Manager > Hidden Channels':
      "Masquée — retrouvez-la dans Paramètres > Gestion des listes > Chaînes masquées",
  'Unhidden': "Réaffichée",
  'No favorited movies or TV shows yet.\nHold Select on a poster to add one.':
      "Aucun film ni série en favoris.\nMaintenez OK sur une affiche pour en ajouter.",
  'No favorited movies yet.': "Aucun film en favoris.",
  'No favorited TV shows yet.': "Aucune série en favoris.",
  'No favorite channels yet — press Down while watching one to add it.':
      "Aucune chaîne favorite — appuyez sur Bas pendant l'écoute pour en ajouter une.",
  'Updating…': "MAJ en cours…",
  'No program data': "Aucun horaire",
  'No program data available': "Aucun horaire disponible",
  'Next: {title} ({p})': "Ensuite : {title} ({p})",
  'Focus a program to see details':
      "Sélectionnez une émission pour voir les détails",
  'Space': "Espace",
  'Loading EPG…': "Chargement du guide…",

  // ── Welcome ──────────────────────────────────────────────────────────
  'Hey beautiful Human,': "Salut, bel humain,",
  'Hey beautiful Human': "Salut, bel humain",
  'Welcome to VesperTV': "Bienvenue dans VesperTV",
  'Add your first playlist?': "Ajouter votre première liste?",
  'Add a playlist to kick things off, or skip for now if you just want to browse and discover the app without content.':
      "Ajoutez une liste pour commencer, ou passez pour l'instant si vous voulez juste découvrir l'appli sans contenu.",

  // ── Add playlist ─────────────────────────────────────────────────────
  'Add Playlist': "Ajouter une liste",
  'Paste some text first.': "Collez d'abord du texte.",
  "Couldn't find anything usable in that text.":
      "Rien d'utilisable dans ce texte.",
  'Received from your phone — check the details, then press Add Playlist.':
      "Reçu de votre téléphone — vérifiez les infos, puis appuyez sur « Ajouter une liste ».",
  'Scan the code with your phone and send the form first.':
      "Scannez d'abord le code avec votre téléphone et envoyez le formulaire.",
  'Playlist name is required.': "Le nom de la liste est requis.",
  'Server, username, and password are all required.':
      "Serveur, utilisateur et mot de passe sont requis.",
  'M3U playlist URL is required.': "L'URL de la liste M3U est requise.",
  'Playlist updated.': "Liste mise à jour.",
  'Playlist added.': "Liste ajoutée.",
  'Download content': "Télécharger le contenu",
  'This provider has a large catalog. Download everything in the background, or choose which groups to include first?':
      "Ce fournisseur a un gros catalogue. Tout télécharger en arrière-plan, ou choisir d'abord les groupes à inclure?",
  'Choose Groups First': "Choisir les groupes",
  'Download All': "Tout télécharger",
  'Edit Playlist': "Modifier la liste",
  'Playlist source': "Source de la liste",
  'M3U URL': "URL M3U",
  'Xtream Codes': "Xtream Codes",
  'Smart Add': "Ajout intelligent",
  'From phone': "Du téléphone",
  'Playlist name': "Nom de la liste",
  'Name': "Nom",
  'e.g. My Provider, or 8kStrong': "p. ex. Mon fournisseur, ou 8kStrong",
  'M3U Playlist URL': "URL de la liste M3U",
  'EPG (XMLTV) URL': "URL du guide (XMLTV)",
  'Paste the message your provider sent you — we\'ll pull out the server, username, and password.':
      "Collez le message envoyé par votre fournisseur — on en tire le serveur, l'utilisateur et le mot de passe.",
  'Paste provider message': "Coller le message du fournisseur",
  'Parse': "Analyser",
  'Confirm the server': "Confirmer le serveur",
  'No server URL found in that text — enter it below.':
      "Aucune URL de serveur dans ce texte — entrez-la ci-dessous.",
  'Server URL (e.g. http://host:port)':
      "URL du serveur (p. ex. http://hote:port)",
  'Username': "Utilisateur",
  'Password': "Mot de passe",
  'Custom EPG (XMLTV) URL — optional':
      "URL de guide perso (XMLTV) — facultatif",
  'Leave blank to use the panel\'s own xmltv.php. Set this if your provider\'s EPG is empty or unreliable (e.g. a third-party feed like EPGgenius) — it only fills in a channel if that feed\'s ids match this panel\'s.':
      "Laissez vide pour utiliser le xmltv.php du panneau. À remplir si le guide de votre fournisseur est vide ou peu fiable (p. ex. une source tierce comme EPGgenius) — une chaîne n'est remplie que si les identifiants de cette source correspondent à ceux du panneau.",
  'Paste different text': "Coller un autre texte",
  'Status': "État",
  'Failed to add playlist: {p}': "Échec de l'ajout de la liste : {p}",
  'Save Changes': "Enregistrer",
  'Fill in the form on the left, then press {p} above.':
      "Remplissez le formulaire à gauche, puis appuyez sur « {p} » en haut.",
  'Unexpected Xtream API response': "Réponse inattendue de l'API Xtream",
  'Invalid Xtream username/password':
      "Utilisateur ou mot de passe Xtream invalide",
  'Xtream account is not active (status: {status})':
      "Le compte Xtream n'est pas actif (état : {status})",

  // ── Phone pairing ────────────────────────────────────────────────────
  'Code expired': "Code expiré",
  'Add from your phone': "Ajouter avec votre téléphone",
  'Typing a long password with a remote is painful. Scan this code with your phone camera and fill in the form there — it appears here for you to check and add.':
      "Taper un long mot de passe avec une télécommande, c'est pénible. Scannez ce code avec l'appareil photo de votre téléphone et remplissez le formulaire — il apparaît ici pour vérification et ajout.",
  'Scan with your phone (mobile data is fine).':
      "Scannez avec votre téléphone (les données mobiles fonctionnent).",
  'Connect your phone to the same Wi-Fi as this TV, then scan.':
      "Connectez votre téléphone au même Wi-Fi que cette télé, puis scannez.",
  'Fill in the form and tap Send to TV.':
      "Remplissez le formulaire et touchez « Send to TV ».",
  'Check the details here, then press Add Playlist.':
      "Vérifiez les infos ici, puis appuyez sur « Ajouter une liste ».",
  'Waiting for your phone…': "En attente de votre téléphone…",
  'Or open on the phone:': "Ou ouvrez sur le téléphone :",
  'Your details are encrypted on the phone; the relay only passes along scrambled data and deletes it.':
      "Vos infos sont chiffrées sur le téléphone; le relais ne fait que transmettre des données brouillées, puis les supprime.",
  'New code': "Nouveau code",
  'Phone on this Wi-Fi? Use the Wi-Fi code':
      "Téléphone sur ce Wi-Fi? Utilisez le code Wi-Fi",
  'Phone not on this Wi-Fi? Use the other code':
      "Téléphone pas sur ce Wi-Fi? Utilisez l'autre code",

  // ── Channel linking / EPG matching ───────────────────────────────────
  'Add and enable a second playlist first — a link connects a channel on one playlist to its equivalent on another.':
      "Ajoutez et activez d'abord une 2e liste — un lien relie une chaîne d'une liste à son équivalent dans une autre.",
  'Auto-Pair Channels': "Associer auto.",
  'Unpair Channels': "Dissocier",
  'Reviewing {reviewFilter} auto-paired channel{s} — type to search all instead':
      "Révision de {reviewFilter} chaîne{s} associée{s} auto. — tapez pour tout chercher",
  'Search your channels': "Rechercher vos chaînes",
  'Not linked': "Non liée",
  'Linked channel no longer available': "La chaîne liée n'est plus disponible",
  'Linked to {p}: {name}': "Liée à {p} : {name}",
  'Clear link': "Retirer le lien",
  'Link "{name}"': "Lier « {name} »",
  'Search other playlists\' channels':
      "Chercher dans les chaînes des autres listes",
  'No matches.': "Aucune correspondance.",
  'No EPG feed has been loaded yet this session — run "Update EPG Now" first so there\'s a channel directory to match against.':
      "Aucun guide chargé pendant cette session — lancez d'abord « MAJ du guide » pour avoir un répertoire de chaînes.",
  'No EPG feed has been loaded yet this session — run "Update EPG Now" above first so there\'s a channel directory to search.':
      "Aucun guide chargé pendant cette session — lancez d'abord « MAJ du guide » plus haut pour avoir un répertoire de chaînes.",
  'Assigned: {p}': "Assignée : {p}",
  'Matched automatically': "Associée automatiquement",
  'Clear assignment': "Retirer l'assignation",
  'Assign "{channelName}"': "Assigner « {channelName} »",
  'Search the EPG feed\'s channels': "Chercher dans les chaînes du guide",
  'No EPG feed has been loaded yet this app session — go back and run "Update EPG Now" first.':
      "Aucun guide chargé pendant cette session — revenez en arrière et lancez d'abord « MAJ du guide ».",
  'Now: {title}': "En cours : {title}",
  'No current program data': "Aucune émission en cours",
  'Channels are pairing, please wait…':
      "Association des chaînes, veuillez patienter…",
  'No new matches found — anything still unmatched needs a manual pick.':
      "Aucune nouvelle correspondance — le reste doit être choisi à la main.",
  'Paired {paired} channel{s} automatically.':
      "{paired} chaîne{s} associée{s} automatiquement.",
  'Review': "Réviser",
  'Continue': "Continuer",
  'Nothing was auto-paired — there\'s nothing to undo.':
      "Rien n'a été associé auto. — rien à annuler.",
  'Undo {autoPairedCount} automatic pairing{s}? Anything you\'ve set by hand is kept.':
      "Annuler {autoPairedCount} association{s} automatique{s}? Ce que vous avez fait à la main est conservé.",
  'Unpair': "Dissocier",

  // ── Check for updates ────────────────────────────────────────────────
  'Couldn\'t open the download link.':
      "Impossible d'ouvrir le lien de téléchargement.",
  'Allow installing updates': "Autoriser l'installation des MAJ",
  'Android needs one-time permission for VesperTV to install an update it downloaded. The next screen is Android\'s own settings — turn the toggle on, then come back here and press Install again.':
      "Android doit autoriser une fois VesperTV à installer une MAJ téléchargée. L'écran suivant est dans les paramètres d'Android — activez l'option, puis revenez ici et appuyez de nouveau sur Installer.",
  'Check for Updates': "Vérifier les MAJ",
  'Current version: —': "Version actuelle : —",
  'Current version: {currentVersion}': "Version actuelle : {currentVersion}",
  'Checking...': "Vérification…",
  'You\'re on the latest version.': "Vous avez la dernière version.",
  'Check Again': "Revérifier",
  'Version {version} is available': "La version {version} est disponible",
  'Open Download Page': "Ouvrir la page de téléchargement",
  'Opens in your browser — unzip the download and run VesperTV.exe to update, replacing the old folder.':
      "S'ouvre dans votre navigateur — décompressez le fichier et lancez VesperTV.exe pour mettre à jour, en remplaçant l'ancien dossier.",
  "Opens in your browser — open the downloaded file and drag VesperTV into Applications, replacing the old one.":
      "S'ouvre dans votre navigateur — ouvrez le fichier téléchargé et glissez VesperTV dans Applications, en remplaçant l'ancienne version.",
  'Download & Install': "Télécharger et installer",
  'Downloading update... {p}%': "Téléchargement de la MAJ… {p} %",
  'Download complete.': "Téléchargement terminé.",
  'Install': "Installer",
  'Android will ask you to confirm the install — that\'s normal, not every app can skip it.':
      "Android va vous demander de confirmer l'installation — c'est normal, toutes les applis ne peuvent pas l'éviter.",
  'Something went wrong: {p}': "Un problème est survenu : {p}",
  'unknown error': "erreur inconnue",
  'Try Again': "Réessayer",
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minute.':
      "GitHub limite temporairement les vérifications de MAJ depuis ce réseau — réessayez dans environ {n} minute.",
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minutes.':
      "GitHub limite temporairement les vérifications de MAJ depuis ce réseau — réessayez dans environ {n} minutes.",
  'GitHub is temporarily rate-limiting update checks from this network — try again shortly.':
      "GitHub limite temporairement les vérifications de MAJ depuis ce réseau — réessayez bientôt.",

  // ── EPG settings ─────────────────────────────────────────────────────
  'No EPG URL set yet — add a playlist first.':
      "Aucune URL de guide — ajoutez d'abord une liste.",
  'Cache cleared.': "Cache vidé.",
  'EPG': "Guide (EPG)",
  'General': "Général",
  'EPG Matching': "Assoc. du guide",
  'Channel Pairing': "Assoc. de chaînes",
  'Auto-refresh interval': "Intervalle de MAJ auto.",
  '{p} hours': "{p} heures",
  'EPG never updated': "Guide jamais mis à jour",
  'EPG last updated: {p}': "Dernière MAJ du guide : {p}",
  'Update EPG Now': "MAJ du guide",
  'Clear Cache': "Vider le cache",
  'Clears the cached EPG and catalog data — playlist source, favorites, and group visibility are kept.':
      "Vide le guide et le catalogue en cache — la source des listes, les favoris et la visibilité des groupes sont gardés.",
  'Fixes a channel with no program data by manually assigning it to an entry in the loaded EPG feed — useful when a provider\'s own id doesn\'t match a third-party source.':
      "Corrige une chaîne sans horaire en l'assignant à la main à une entrée du guide chargé — utile quand l'identifiant du fournisseur ne correspond pas à une source tierce.",
  'Links a channel on one playlist to its equivalent on another. If a live channel fails to load, or you switch to it yourself from the player, playback can fall back to the paired channel on the other playlist instead.':
      "Relie une chaîne d'une liste à son équivalent dans une autre. Si une chaîne en direct ne charge pas, ou si vous changez vous-même depuis le lecteur, la lecture peut basculer sur la chaîne associée de l'autre liste.",

  // ── General settings ─────────────────────────────────────────────────
  'Clear search & channel history?':
      "Effacer l'historique de recherche et des chaînes?",
  'Removes your recent searches and the History list of live channels.':
      "Supprime vos recherches récentes et l'historique des chaînes en direct.",
  'Search and channel history cleared.':
      "Historique de recherche et des chaînes effacé.",
  'Clear Movies & TV Shows history?':
      "Effacer l'historique des films et séries?",
  'Removes Continue Watching and the saved progress of every movie and episode.':
      "Supprime Reprendre l'écoute et la progression de chaque film et épisode.",
  'Movies & TV Shows history cleared.':
      "Historique des films et séries effacé.",
  'Language': "Langue",
  'Follows the device language': "Suit la langue de l'appareil",
  'Automatic': "Automatique",
  "Fallback": "Secours",
  'Startup': "Démarrage",
  'Resume last channel in full screen':
      "Reprendre la dernière chaîne en plein écran",
  'Opens the last live channel full screen after the splash.':
      "Ouvre la dernière chaîne en direct en plein écran après le démarrage.",
  'Resume last channel with the guide open':
      "Reprendre la dernière chaîne avec le guide ouvert",
  'Plays the last live channel in the small preview, with the channel list.':
      "Lit la dernière chaîne en direct dans le petit aperçu, avec la liste des chaînes.",
  'Both off: nothing plays at startup (a "Hold > to resume" reminder instead).':
      "Les deux désactivés : rien ne joue au démarrage (un rappel « Maintenir > pour reprendre » à la place).",
  'Tabs': "Onglets",
  'Hide Movies and TV Shows': "Masquer Films et Séries",
  'Removes both tabs and their search results, e.g. if you watch movies and shows elsewhere.':
      "Retire les deux onglets et leurs résultats de recherche, par ex. si vous regardez films et séries ailleurs.",
  'Favorite channels are in the TV tab, under Favourites.':
      "Les chaînes favorites sont dans l'onglet TV, sous Favoris.",
  'Show the Multiview tip': "Afficher le conseil Multivue",
  'The connections reminder shown when opening Multiview.':
      "Le rappel sur les connexions à l'ouverture de la Multivue.",
  'Resume reminder': "Rappel de reprise",
  'Show the "Hold > to resume" reminder':
      "Afficher le rappel « Maintenir > pour reprendre »",
  'The pill at the bottom while a channel plays in the background. Off: hidden.':
      "La pastille en bas quand une chaîne joue en arrière-plan. Désactivé : cachée.",
  'The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.':
      "La pastille en bas quand une chaîne joue en arrière-plan. Désactivé : cachée — maintenir Droite reprend quand même.",
  'Clear search & channel history':
      "Effacer l'historique de recherche et des chaînes",
  'Recent searches and the live channel History':
      "Recherches récentes et historique des chaînes en direct",
  'Clear Movies & TV Shows history': "Effacer l'historique des films et séries",
  'Continue Watching and saved progress':
      "« Reprendre l'écoute » et progression sauvegardée",

  // ── Group management / hidden channels ───────────────────────────────
  'Leave group selection?': "Quitter la sélection des groupes?",
  'Your show/hide choices are saved, and anything still visible will start downloading — same as pressing Done.':
      "Vos choix afficher/masquer sont gardés et tout ce qui reste visible commence à télécharger — comme en appuyant sur Terminé.",
  'Leave': "Quitter",
  'Save playlist?': "Enregistrer la liste?",
  'Your playlist will be saved with the selected groups. You can always add or remove groups later in Settings > Group Management.':
      "Votre liste sera enregistrée avec les groupes choisis. Vous pourrez toujours en ajouter ou en retirer dans Paramètres > Gestion des groupes.",
  'Confirm': "Confirmer",
  'Group Management': "Gestion des groupes",
  'Done': "Terminé",
  'If you are done selecting your groups, press Confirm below.\n\nIf you are not done yet, press Left to go back to your categories.':
      "Si vous avez fini de choisir vos groupes, appuyez sur Confirmer ci-dessous.\n\nSinon, appuyez sur Gauche pour revenir à vos catégories.",
  'No categories yet — load a playlist first.':
      "Aucune catégorie — chargez d'abord une liste.",
  'Search groups': 'Rechercher des groupes',
  "Countries": "Pays",
  "Countries and prefixes": "Pays et préfixes",
  "{count} hidden": "{count} masqués",
  "Shown groups": "Groupes affichés",
  "Hidden groups": "Groupes masqués",
  "No groups here.": "Aucun groupe ici.",
  "Hide every group": "Masquer tous les groupes",
  "Then select the countries to keep.":
      "Ensuite, choisissez les pays à garder.",
  "All hidden. Select the countries to keep.":
      "Tout est masqué. Choisissez les pays à garder.",
  "Found at the start of the group names. Select one to show or hide all its groups at once.":
      "Trouvés au début des noms de groupes. Choisissez-en un pour afficher ou masquer tous ses groupes d'un coup.",
  "1 group": "1 groupe",
  "{count} groups": "{count} groupes",
  "{shown} of {total} shown": "{shown} sur {total} affichés",
  "Groups without a country": "Groupes sans pays",
  '{shown} of {total} groups': '{shown} groupes sur {total}',
  'Show results': 'Afficher les résultats',
  'Hide results': 'Masquer les résultats',
  'No groups start with "{query}".':
      'Aucun groupe ne commence par « {query} ».',
  'Show All': "Tout afficher",
  'Hide All': "Tout masquer",
  'Hidden channels': "Chaînes masquées",
  'No channels are individually hidden. Hide one from its row in the Live TV list.':
      "Aucune chaîne masquée individuellement. Masquez-en une depuis sa ligne dans la liste Télé en direct.",
  'Unhide': "Réafficher",
  'Show group': "Afficher le groupe",
  'Hide group': "Masquer le groupe",

  // ── Playlist manager / priority ──────────────────────────────────────
  'Playlist Manager': "Gestion des listes",
  'Playlist Priority': "Priorité des listes",
  'Which playlist\'s groups show first, per tab':
      "Quelle liste affiche ses groupes en premier, par onglet",
  'No playlists yet — tap "Add Playlist" above to get started.':
      "Aucune liste — appuyez sur « Ajouter une liste » plus haut pour commencer.",
  'Delete playlist?': "Supprimer la liste?",
  'This removes "{name}"\'s login and cached catalog from this device. Its favorited channels/movies stay in your shared Favorites list, but will no longer play unless you add this playlist back.':
      "Ça retire la connexion et le catalogue en cache de « {name} » de cet appareil. Ses chaînes et films favoris restent dans vos Favoris, mais ne joueront plus tant que vous n'aurez pas rajouté cette liste.",
  'Delete': "Supprimer",
  'Add backup server': "Ajouter un serveur de secours",
  'The full address, exactly like the main one — for example http://backup.example.com:8080':
      "L'adresse complète, comme la principale — par exemple http://backup.example.com:8080",
  'Server address': "Adresse du serveur",
  'Add': "Ajouter",
  'Edit login': "Modifier la connexion",
  'Delete playlist': "Supprimer la liste",
  'This Playlist': "Cette liste",
  'Playlist enabled': "Liste activée",
  'Frees up this account\'s stream slot for another device — stops playback here immediately, keeps everything else intact.':
      "Libère la connexion de ce compte pour un autre appareil — arrête la lecture ici tout de suite et garde tout le reste.",
  'Login Details': "Infos de connexion",
  'Server': "Serveur",
  'Expires': "Expiration",
  'Max connections': "Connexions max.",
  'Backup Servers': "Serveurs de secours",
  'None yet. If your provider gave you more than one server address for this same account, add them here and this playlist will try them in order whenever the main one can\'t be reached.':
      "Aucun. Si votre fournisseur vous a donné plus d'une adresse de serveur pour ce compte, ajoutez-les ici : la liste les essaiera dans l'ordre quand la principale ne répond pas.",
  'Same username and password as above — only the address differs. Tried in order, a few seconds apart, and whichever answers is used first next time.':
      "Mêmes utilisateur et mot de passe que plus haut — seule l'adresse change. Les serveurs sont essayés dans l'ordre, à quelques secondes d'intervalle; celui qui répond passe en premier la fois suivante.",
  'Content Overview': "Aperçu du contenu",
  'Not loaded yet.': "Pas encore chargé.",
  '{p} live channels · {p2} movie categories · {p3} TV show categories':
      "{p} chaînes en direct · {p2} catégories de films · {p3} catégories de séries",
  '{p} live · {p2} movies · {p3} TV shows':
      "{p} en direct · {p2} films · {p3} séries",
  'Last updated: {p}': "Dernière MAJ : {p}",
  'Added: {p}': "Ajoutée : {p}",
  'Hidden Channels': "Chaînes masquées",
  'Hide a group here and it\'s excluded from the background download too, not just the browse tabs.':
      "Un groupe masqué ici est aussi exclu du téléchargement en arrière-plan, pas seulement des onglets.",
  'Full Catalog Sync': "Synchro complète du catalogue",
  'Update content every': "Intervalle de MAJ du contenu",
  '1 day': "1 jour",
  '{d} days': "{d} jours",
  'A stale sync prompts "Update content now?" on launch instead of running automatically.':
      "Une synchro trop vieille affiche « Mettre à jour le contenu? » au lancement au lieu de se faire automatiquement.",
  'in use': "utilisé",
  'Remove {server}': "Retirer {server}",
  'Which playlist\'s groups show first — set independently for each tab below.':
      "Quelle liste affiche ses groupes en premier — réglé séparément pour chaque onglet ci-dessous.",
  'Add another enabled playlist to set a priority between them.':
      "Ajoutez une autre liste activée pour choisir une priorité entre elles.",
  'Live TV order': "Ordre Télé en direct",
  'Movies order': "Ordre Films",
  'TV Shows order': "Ordre Séries",
  'Move up': "Monter",
  'Move down': "Descendre",
  'Move left': "Déplacer à gauche",
  'Move right': "Déplacer à droite",
  'Playlist added': "Liste ajoutée",
  'This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.':
      "Cette liste est désactivée sur cet appareil — activez-la dans Paramètres > Gestion des listes pour regarder.",

  // ── Profiles / PIN ───────────────────────────────────────────────────
  'Profiles': "Profils",
  'Add Profile': "Ajouter un profil",
  'Rename profile': "Renommer le profil",
  'Delete "{name}"?': "Supprimer « {name} »?",
  'Their favorites, hidden groups, and watch history are deleted too. This can\'t be undone.':
      "Ses favoris, groupes masqués et historique sont aussi supprimés. C'est irréversible.",
  'Switch to another profile before deleting this one':
      "Passez à un autre profil avant de supprimer celui-ci",
  'Delete profile': "Supprimer le profil",
  'This is the active profile': "C'est le profil actif",
  'Switch to this profile': "Passer à ce profil",
  'Rename': "Renommer",
  'What this profile can see': "Ce que ce profil peut voir",
  'Groups — {name}': "Groupes — {name}",
  'Hidden channels — {name}': "Chaînes masquées — {name}",
  'For a child — hides every group, including adult content, by default. A parent unhides specific categories per playlist afterward in Group Management. A PIN is required to switch away from this profile or to open Settings while it\'s active.':
      "Pour un enfant — masque tous les groupes par défaut, y compris le contenu adulte. Un parent réaffiche ensuite des catégories précises par liste dans Gestion des groupes. Un NIP est requis pour quitter ce profil ou ouvrir les Paramètres quand il est actif.",
  'Create': "Créer",
  'Incorrect PIN': "NIP incorrect",
  "PINs didn't match — try again": "Les NIP ne correspondent pas — réessayez",
  'Enter PIN': "Entrez le NIP",
  'Confirm PIN': "Confirmez le NIP",
  'Set a PIN': "Choisissez un NIP",
  'Too many attempts — try again in {p}s':
      "Trop d'essais — réessayez dans {p} s",

  // ── Settings menu ────────────────────────────────────────────────────
  'M3U URL or Xtream Codes login': "URL M3U ou connexion Xtream Codes",
  'Every playlist: login, groups, enable/disable':
      "Toutes les listes : connexion, groupes, activer/désactiver",
  'Separate favorites, history & hidden groups per viewer':
      "Favoris, historique et groupes masqués distincts par personne",
  'Language and history': "Langue et historique",
  'Language, startup, Multiview and history':
      "Langue, démarrage, Multivue et historique",
  'Theme': "Thème",
  'Clock, accent color, layout': "Horloge, couleur, disposition",
  'Auto-refresh, channel matching & pairing, clear cache':
      "MAJ auto., association des chaînes, vider le cache",
  'TMDB (Release Dates)': "TMDB (dates de sortie)",
  'Optional key for sorting by real release date':
      "Clé facultative pour trier par vraie date de sortie",
  'Download and install the latest release':
      "Télécharger et installer la dernière version",
  'Version —': "Version —",
  'Version {version}': "Version {version}",
  'Report any bugs or glitches to noxqcx@gmail.com':
      "Signalez les bogues ou problèmes à noxqcx@gmail.com",

  // ── Theme ────────────────────────────────────────────────────────────
  'Show clock': "Afficher l'horloge",
  'Displays the current time in the top bar':
      "Affiche l'heure dans la barre du haut",
  "Clock in full screen": "Horloge en plein écran",
  "A small clock in the top-right corner of the full-screen player":
      "Une petite horloge en haut à droite du lecteur plein écran",
  'Theme color': "Couleur du thème",
  'Auto picks phone vs TV layout by screen size — force one if your box isn\'t detected correctly.':
      "« Auto » choisit la disposition téléphone ou télé selon l'écran — forcez-en une si votre boîtier est mal détecté.",
  'Live TV guide': "Guide télé en direct",
  'Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel\'s now/next at a time.':
      "« Horaire » affiche toutes les chaînes en même temps dans une grille défilante, au lieu de l'en cours/ensuite d'une seule chaîne.",
  'Full-screen video behind the guide': "Vidéo plein écran derrière le guide",
  'The live channel fills the screen behind a see-through guide showing 3 rows':
      "La chaîne en direct remplit l'écran derrière un guide transparent de 3 rangées",
  'Auto': "Auto",
  'Phone': "Téléphone",
  'Timeline': "Horaire",
  'Platinum': "Platine",
  'Rosé': "Rosé",
  'Neon Purple': "Violet néon",
  'Neon Green': "Vert néon",
  'Aqua': "Aqua",
  'Red': "Rouge",
  'Blue': "Bleu",
  'Dark / Gold': "Noir / Or",
  "Graphite": "Graphite",
  "Focus style": "Style du focus",
  "Standard": "Standard",
  "Quiet": "Discret",
  "How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.":
      "Comment l'élément sélectionné apparaît. Discret : un léger relief avec un contour fin et une teinte légère, sans halo ni anneau doré, et sans Finition raffinée. Pour ce profil seulement.",

  // ── TMDB ─────────────────────────────────────────────────────────────
  'Cleared — TMDB sorting is now off': "Effacée — le tri TMDB est désactivé",
  'Saved — key verified with TMDB ✓': "Enregistrée — clé vérifiée avec TMDB ✓",
  'Saved, but TMDB rejected this key — double-check it\'s correct':
      "Enregistrée, mais TMDB a refusé cette clé — vérifiez-la",
  'What\'s New refreshed from TMDB': "Nouveautés actualisées depuis TMDB",
  'TMDB (The Movie Database) is a free, independent movie and TV database — not your IPTV provider. Adding your own free TMDB key lets VesperTV look up a title\'s actual real-world release date, which powers two things: a "TMDB" sort option on any group\'s "Expand catalog" screen, and a more accurate "What\'s New" row (ordered by real release date instead of just when your provider added the title).':
      "TMDB (The Movie Database) est une base de données gratuite et indépendante de films et séries — ce n'est pas votre fournisseur IPTV. Avec votre propre clé TMDB gratuite, VesperTV trouve la vraie date de sortie d'un titre, ce qui sert à deux choses : un tri « TMDB » dans l'écran « Catalogue complet » de chaque groupe, et une rangée « Nouveautés » plus juste (classée par vraie date de sortie plutôt que par date d'ajout chez votre fournisseur).",
  'This is completely optional and free — VesperTV works 100% without it. Without a key, sorting just falls back to whenever your provider added or updated each title, which is still available and works fine on its own.':
      "C'est entièrement facultatif et gratuit — VesperTV fonctionne à 100 % sans. Sans clé, le tri se fait selon la date d'ajout ou de MAJ chez votre fournisseur, ce qui fonctionne très bien aussi.",
  'To get one: create a free account at themoviedb.org, then generate an API key under Settings > API (choose "Personal use" when asked) and paste it below. VesperTV never collects or shares it — it\'s stored only on this device.':
      "Pour en avoir une : créez un compte gratuit sur themoviedb.org, puis générez une clé API dans Settings > API (choisissez « Personal use ») et collez-la ci-dessous. VesperTV ne la collecte ni ne la partage jamais — elle reste sur cet appareil.",
  'TMDB API Key': "Clé API TMDB",
  'What\'s New only re-checks TMDB about once a week on its own. Use this to force it right now instead of waiting — useful right after saving a key for the first time.':
      "Nouveautés ne revérifie TMDB qu'environ une fois par semaine. Utilisez ceci pour le forcer tout de suite — pratique juste après avoir enregistré une clé.",
  'Refresh What\'s New Now': "Actualiser les Nouveautés",
  'This product uses the TMDB API but is not endorsed or certified by TMDB.':
      "Ce produit utilise l'API TMDB, mais n'est ni approuvé ni certifié par TMDB.",

  // ── Loading phases / connection ──────────────────────────────────────
  'No Title': "Sans titre",
  'Reconnecting...': "Reconnexion…",
  'Trying another copy: {name}': "Essai d'une autre copie : {name}",
  'Trying to reconnect on backup servers ({p}/{candidates})...':
      "Reconnexion sur les serveurs de secours ({p}/{candidates})…",
  'Finding live channels... ({p} found)':
      "Recherche des chaînes en direct… ({p} trouvées)",
  'Finding movies... ({p} found)': "Recherche des films… ({p} trouvés)",
  'Finding TV shows... ({p} found)': "Recherche des séries… ({p} trouvées)",
  'Connecting to {label} ({p}/{candidates})...':
      "Connexion à {label} ({p}/{candidates})…",
  'Connected to {label}': "Connecté à {label}",
  'Connecting to {label} ({p}/{candidates})... failed':
      "Connexion à {label} ({p}/{candidates})… échec",
  'Finding live channels...': "Recherche des chaînes en direct…",
  'Finding live channels... ({loadedLive} found)':
      "Recherche des chaînes en direct… ({loadedLive} trouvées)",
  'Finding movie categories...': "Recherche des catégories de films…",
  'Finding movies... ({vodCategories} categories found)':
      "Recherche des films… ({vodCategories} catégories trouvées)",
  'Finding TV show categories...': "Recherche des catégories de séries…",
  'Finding TV shows... ({seriesCategories} categories found)':
      "Recherche des séries… ({seriesCategories} catégories trouvées)",
  'Loading full catalog in the background — {p}':
      "Chargement du catalogue en arrière-plan — {p}",
  'Ready': "Prêt",
  '{done}/{total} categories': "{done}/{total} catégories",

  'Failed to load EPG (HTTP {code})':
      "Échec du chargement du guide (HTTP {code})",
  'Failed to load playlist from {host} (HTTP {code})':
      "Échec du chargement de la liste depuis {host} (HTTP {code})",
  'Xtream request to {server} failed: {action} (HTTP {code})':
      "Échec de la requête Xtream à {server} : {action} (HTTP {code})",
  'Main': "Principal",
  '{h}h ': "{h} h ",

  // ── Small widgets ────────────────────────────────────────────────────
  'Unpin': "Retirer des favoris",
  'Pin as favorite': "Épingler aux favoris",
  'Next: {p}': "Ensuite : {p}",
  'NOW: {title} ({p}-{p2})': "EN COURS : {title} ({p}-{p2})",
  'NEXT: {title} ({p})': "ENSUITE : {title} ({p})",
  'Hold ': "Maintenir ",
  ' to resume': " pour reprendre",
  'Expand sidebar': "Agrandir le panneau",
  'Collapse sidebar': "Réduire le panneau",
  'Pinned channels': "Chaînes épinglées",
  'League manager': "Gestion des ligues",
  'Your leagues': "Vos ligues",
  'League bank': "Banque de ligues",
  'Every league is added.': "Toutes les ligues sont ajoutées.",
  'Added · hold to send back': "Ajoutée · maintenir pour la retirer",
  '{name} is back in the league bank':
      "{name} est de retour dans la banque de ligues",
  'England': "Angleterre",
  'Spain': "Espagne",
  'Germany': "Allemagne",
  'Italy': "Italie",
  'France': "France",
  'Europe': "Europe",
  'Cups': "Coupes",
  'Americas': "Amériques",
  'World': "Monde",
  'Women': "Féminin",
  'Basketball': "Basketball",
  'Hockey': "Hockey",
  'Baseball': "Baseball",
  'Other': "Autres",
  'Golf': "Golf",
  'Tennis': "Tennis",
  'Rugby': "Rugby",
  'Cricket': "Cricket",
  'Darts': "Fléchettes",
  'Fighting': "Combat",
  'Motorsport': "Sport automobile",
  'Always for {name}': "Toujours pour {name}",
  'Best for a channel that carries the whole series':
      "Idéal pour une chaîne qui diffuse toute la série",
  'Next game: {date}': "Prochain match : {date}",
  'No upcoming games listed yet for this league.':
      "Aucun match à venir pour cette ligue pour l'instant.",
  'Transfer to another device': "Transférer vers un autre appareil",
  'Copy all of your data to another device':
      "Copier toutes vos données sur un autre appareil",
  'Copies your playlists, favorites, hidden groups, profiles, watch progress, {tab} (leagues, favourite league, My Teams) and settings to another device. On the same Wi-Fi it goes straight across; anywhere else it goes through an encrypted upload only the code can open. Channels, movies and the guide download again on the new device.':
      "Copie vos listes, favoris, groupes masqués, profils, progression, {tab} (ligues, ligue favorite, Mes équipes) et réglages vers un autre appareil. Sur le même Wi-Fi, ça passe directement; ailleurs, ça passe par un envoi chiffré que seul le code peut ouvrir. Les chaînes, films et le guide se téléchargent de nouveau sur le nouvel appareil.",
  'This setup is too big to upload. Use the same-Wi-Fi transfer instead.':
      "Cette configuration est trop grosse pour l'envoi. Utilisez plutôt le transfert par le même Wi-Fi.",
  'Couldn\'t reach the VesperTV transfer server. Check this device\'s internet connection and try again.':
      "Impossible de joindre le serveur de transfert VesperTV. Vérifiez la connexion Internet de cet appareil et réessayez.",
  '{n} hour': "{n} heure",
  '{n} hours': "{n} heures",
  '{n} day': "{n} jour",
  '{n} days': "{n} jours",
  'Your setup is encrypted on this device and uploaded. Any device that enters the code can copy it until it expires — even with this device turned off. How long should it stay available?':
      "Votre configuration est chiffrée sur cet appareil puis envoyée. Tout appareil qui entre le code peut la copier jusqu'à son expiration — même si cet appareil est éteint. Combien de temps doit-elle rester disponible?",
  'Encrypting and uploading…': "Chiffrement et envoi…",
  'Works on any network until {time}':
      "Valide sur tout réseau jusqu'à : {time}",
  'Anyone with this code can copy your setup, playlist logins included. Changes made after this upload aren\'t in it — upload again to update it.':
      "Toute personne qui a ce code peut copier votre configuration, identifiants de listes compris. Les changements faits après cet envoi n'y sont pas — renvoyez-la pour la mettre à jour.",
  'Upload again': "Renvoyer",
  'Delete now': "Supprimer maintenant",
  'Nothing was found for that code. Check it — the upload may also have expired or been deleted.':
      "Rien n'a été trouvé pour ce code. Vérifiez-le — l'envoi a peut-être aussi expiré ou été supprimé.",
  '9 digits on the same Wi-Fi, 16 digits over the internet':
      "9 chiffres sur le même Wi-Fi, 16 chiffres par Internet",
  '24-hour clock': "Horloge 24 heures",
  'Times show as 21:30': "Les heures s'affichent ainsi : 21:30",
  'Times show as 9:30 PM': "Les heures s'affichent ainsi : 9:30 PM",
  'Welcome back, legend': "Bon retour, légende",
  'No favourites yet. Hold Select on a poster or a group to add one.':
      "Aucun favori pour l'instant. Maintiens OK sur une affiche ou un groupe pour en ajouter.",
  'Rotate': "Pivoter",
  'You have great taste': "Tu as vraiment bon goût",
  'Looking sharp today': "Tu as fière allure aujourd'hui",
  'You make this place better': "Tu rends cet endroit meilleur",
  'Hey superstar': "Salut, superstar",
  'You deserve this break': "Tu mérites cette pause",
  'You\'re doing amazing': "Tu fais un travail incroyable",
  'Hello, wonderful you': "Bonjour, toi la merveille",
  'Smart choice, as always': "Bon choix, comme toujours",
  'You light up the room': "Tu illumines la pièce",
  'Keep shining, you\'ve got this': "Continue de briller, tu gères",
  'You earned some fun today': "Tu as mérité un peu de plaisir aujourd'hui",
  'The world is better with you in it': "Le monde est meilleur avec toi",
  'Hey champ, welcome in': "Salut champion, entre donc",
  'Send from this device': "Envoyer depuis cet appareil",
  'Shows a code to enter on the other device':
      "Affiche un code à entrer sur l'autre appareil",
  'Both devices on the same Wi-Fi?': "Les deux appareils sur le même Wi-Fi?",
  'Send directly, without uploading': "Envoyer directement, sans téléversement",
  'Receive on this device': "Recevoir sur cet appareil",
  'Replaces this device\'s setup with the other one\'s':
      "Remplace la configuration de cet appareil par celle de l'autre",
  'This device isn\'t on a Wi-Fi or wired home network.':
      "Cet appareil n'est pas sur un réseau Wi-Fi ou filaire.",
  'Sent! Finish on the other device.': "Envoyé! Terminez sur l'autre appareil.",
  'This code has expired. Go back and start again.':
      "Ce code a expiré. Revenez en arrière et recommencez.",
  'On the other device, open Settings > Backup & devices > Transfer to another device > Receive, and enter:':
      "Sur l'autre appareil, ouvrez Paramètres > Sauvegarde et appareils > Transférer vers un autre appareil > Recevoir, et entrez :",
  'This device: {address} · the code works once, for 10 minutes':
      "Cet appareil : {address} · le code sert une fois, pendant 10 minutes",
  'Couldn\'t find the other device. Check the code, and that both devices are on the same Wi-Fi with the code still showing.':
      "Impossible de trouver l'autre appareil. Vérifiez le code, et que les deux appareils sont sur le même Wi-Fi avec le code encore affiché.",
  'That code isn\'t right. Check it on the other device.':
      "Ce code n'est pas bon. Vérifiez-le sur l'autre appareil.",
  'That code has expired or was already used. Start again on the other device.':
      "Ce code a expiré ou a déjà servi. Recommencez sur l'autre appareil.",
  'The transfer didn\'t go through. Try again.':
      "Le transfert n'a pas fonctionné. Réessayez.",
  'Transfer complete': "Transfert terminé",
  '{app} will close now. Open it again to load your playlists.':
      "{app} va se fermer. Rouvrez-le pour charger vos listes.",
  'Enter the code shown on the other device':
      "Entrez le code affiché sur l'autre appareil",
  'Ready to copy': "Prêt à copier",
  '{playlists} playlists · {profiles} profiles · {favorites} favorites':
      "{playlists} listes · {profiles} profils · {favorites} favoris",
  'This replaces the playlists, favorites and settings on this device.':
      "Ceci remplace les listes, favoris et réglages de cet appareil.",
  'Replace my data': "Remplacer mes données",
  'Enter the address shown under the code on the other device (This device: …)':
      "Entrez l'adresse affichée sous le code sur l'autre appareil (Cet appareil : …)",
  'Code: {code}': "Code : {code}",
  'Type the address instead': "Entrer l'adresse à la place",
  '{n} playlist': "{n} liste",
  '{n} playlists': "{n} listes",
  '{n} profile': "{n} profil",
  '{n} profiles': "{n} profils",
  '{n} favorite': "{n} favori",
  '{n} favorites': "{n} favoris",
  'Clear favourites?': "Effacer les favoris?",
  "Removes every starred item and favourite group from this tab's Favourites.":
      "Retire tous les éléments étoilés et groupes favoris des Favoris de cet onglet.",
  'Favourites cleared.': "Favoris effacés.",
  'Delete watched history?': "Supprimer l'historique de visionnage?",
  'Removes the History list of live channels.':
      "Efface la liste Historique des chaînes en direct.",
  'Watched history deleted.': "Historique de visionnage supprimé.",
  'NFL RedZone channel': "Chaîne NFL RedZone",
  // Series detail screen
  'Resume {code}': "Reprendre {code}",
  'Play {code}': "Lire {code}",
  '{n} seasons': "{n} saisons",
  '{n} episodes': "{n} épisodes",
  '1 episode': "1 épisode",
  '{m} min': "{m} min",
  '{h} h {m} min': "{h} h {m}",
  'Episode {n}': "Épisode {n}",
  'Watched': "Vu",
  'More': "Plus",
  'Watching': "En lecture",
  'Marked as watched': "Marqué comme vu",
  'Marked as unwatched': "Marqué comme non vu",
  'Hold to mark as watched': "Maintenir pour marquer comme vu",
  'Hold to mark as unwatched': "Maintenir pour marquer comme non vu",
  'Cast: {names}': "Avec : {names}",
  'Director: {names}': "Réalisation : {names}",
  'Specials': "Épisodes spéciaux",
  'Movie and TV artwork and data may come from TMDB (The Movie Database).':
      "Les affiches et données des films et séries peuvent provenir de TMDB (The Movie Database).",
  '{appName} {version} is available': "{appName} {version} est disponible",
  "What's new:": "Nouveautés :",
  'A new version is ready to install.':
      "Une nouvelle version est prête à être installée.",
  'Skip this version': "Ignorer cette version",
  'Later': "Plus tard",
  'See all · stats': "Tout voir · stats",
  'Live games': "Matchs en direct",
  'Click a game for its stats': "Cliquez sur un match pour ses stats",
  'No games are live right now': "Aucun match en direct pour le moment",
  'RED ZONE': "ZONE ROUGE",
  'No channel': "Aucune chaîne",
  'Watch on {channel}': "Regarder sur {channel}",
  'No channel found. Hold OK on the game in {tab} to pick one.':
      "Aucune chaîne trouvée. Maintenez OK sur le match dans {tab} pour en choisir une.",
  '▲▼ scroll · Back closes': "▲▼ défiler · Retour ferme",
  'Passing': "Passes",
  'Rushing': "Course",
  'Receiving': "Réception",
  'Defense': "Défense",
  'Kicking': "Botté",
  'Forwards': "Attaquants",
  'Defensemen': "Défenseurs",
  'Goalies': "Gardiens",
  'Batting': "Au bâton",
  'Pitching': "Lanceurs",
  'Players': "Joueurs",
  'No stats for this game yet.': "Pas encore de stats pour ce match.",
  "No stats for tennis matches.": "Pas de stats pour les matchs de tennis.",
  'Top performers': "Meilleurs joueurs",
  'Injuries': "Blessures",
  'Goals': "Buts",
  'pen.': "pén.",
  'Team stats': "Stats d'équipe",
  'OK = stats · hold OK = channels · ▶❚❚ = watch':
      "OK = stats · maintenir OK = chaînes · ▶❚❚ = regarder",
  '{channel} · full screen': "{channel} · plein écran",
  // ── Archive tab ──────────────────────────────────────────────────────
  "Add a source": "Ajouter une source",
  "Couldn't load the catalog: {error}":
      "Impossible de charger le catalogue : {error}",
  "Couldn't reach that link.": "Impossible de joindre ce lien.",
  "This link failed at the provider. Choose another stream.":
      "Ce lien a échoué chez le fournisseur. Choisissez un autre flux.",
  "Menu": "Menu",
  "No playable stream for this title.": "Aucun flux lisible pour ce titre.",
  "No sources yet.": "Aucune source pour l'instant.",
  "None of your sources has TV shows.": "Aucune de vos sources n'a de séries.",
  "None of your sources has movies.": "Aucune de vos sources n'a de films.",
  "Nothing here yet.": "Rien ici pour l'instant.",
  "Refresh": "Actualiser",
  "Source link (ends with manifest.json)":
      "Lien de la source (se termine par manifest.json)",
  "That source is already in the list.": "Cette source est déjà dans la liste.",
  "This source lists no episodes for this show.":
      "Cette source n'indique aucun épisode pour cette série.",
  "VesperTV ships no sources. The titles you open are requested from the source you added; nothing else is shared.":
      "VesperTV n'inclut aucune source. Les titres que vous ouvrez sont demandés à la source ajoutée; rien d'autre n'est partagé.",
  "Your sources": "Vos sources",
  "{n} TV show catalogs": "{n} catalogues de séries",
  "{n} movie catalogs": "{n} catalogues de films",
  "Check the link here, then press Add.":
      "Vérifiez le lien ici, puis appuyez sur Ajouter.",
  "Hide Movies": "Masquer Films",
  "Hide TV Shows": "Masquer Séries",
  "Hide What's New": "Masquer Nouveautés",
  "Hide Recordings": "Masquer les enregistrements",
  "Typing a key with a remote is painful. Scan this code with your phone camera and paste the key there — it appears here for you to check and save.":
      "Taper une clé avec une télécommande, c'est pénible. Scannez ce code avec l'appareil photo de votre téléphone et collez-y la clé — elle apparaît ici pour que vous la vérifiiez et l'enregistriez.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and save.":
      "Taper un long lien avec une télécommande, c'est pénible. Scannez ce code avec l'appareil photo de votre téléphone et collez-y le lien — il apparaît ici pour que vous le vérifiiez et l'enregistriez.",
  "Paste the key and tap Send to TV.":
      "Collez la clé et touchez Envoyer à la télé.",
  "Check it here, then press Save.":
      "Vérifiez-le ici, puis appuyez sur Enregistrer.",
  "Paste the link and tap Send to TV.":
      "Collez le lien et touchez Envoyer à la télé.",
  "Removes the Movies tab and movie search results.":
      "Retire l'onglet Films et les films des résultats de recherche.",
  "Removes the TV Shows tab and show search results.":
      "Retire l'onglet Séries et les séries des résultats de recherche.",
  "Removes What's New from Movies and TV Shows: they open on All.":
      "Retire les Nouveautés des Films et Séries : ils s'ouvrent sur Tout.",
  "Removes the Recordings tab.": "Retire l’onglet Enregistrements.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and add.":
      "Taper un long lien avec une télécommande, c'est pénible. Scannez ce code avec l'appareil photo de votre téléphone et collez-y le lien — il apparaît ici pour que vous le vérifiiez et l'ajoutiez.",
  // Archive: rows, search, stream picker
  'Popular': 'Populaires',
  'New': 'Nouveautés',
  'Featured': 'En vedette',
  'Search movies': 'Rechercher des films',
  'Search TV shows': 'Rechercher des séries',
  'Title': 'Titre',
  'Searching…': 'Recherche…',
  'Clear search': 'Effacer la recherche',
  'Results for "{query}"': 'Résultats pour « {query} »',
  'No results for "{query}"': 'Aucun résultat pour « {query} »',
  'Choose a stream': 'Choisir un flux',
  "Couldn't replay the stream you picked. Choose one to resume.":
      "Impossible de relancer le flux choisi. Choisissez-en un pour reprendre.",
  'Stream {n}': 'Flux {n}',
  // Transfer: Archive tab data
  // Media Hub tab (was Extras, before that Archive) + Multiview toggle
  // Trakt & Simkl (trackers_screen.dart, tracker rows)
  'Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.':
      "Suivi de visionnage fourni par Trakt et Simkl; VesperTV n'est ni affilié à l'un ni approuvé par l'un ou l'autre.",
  "Sports scores, schedules and standings come from ESPN's and TheSportsDB's public data; VesperTV is not affiliated with or endorsed by either.":
      "Les scores, horaires et classements sportifs viennent des données publiques d'ESPN et de TheSportsDB; VesperTV n'est ni affilié à l'un ni approuvé par l'un ou l'autre.",
  'Powered by Trakt (trakt.tv) and Simkl (simkl.com).':
      "Fourni par Trakt (trakt.tv) et Simkl (simkl.com).",
  'VesperTV is not affiliated with or endorsed by Trakt or Simkl.':
      "VesperTV n'est ni affilié à Trakt ou Simkl, ni approuvé par eux.",
  'Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.':
      "Données sportives d'ESPN et de TheSportsDB, repères pour passer l'intro d'IntroDB. VesperTV n'est ni affilié à ces services ni aux ligues ou équipes affichées, ni approuvé par eux.",
  'The scores provider asked us to slow down. Scores will be back in a few minutes.':
      "Le fournisseur des scores nous a demandé de ralentir. Les scores reviendront dans quelques minutes.",
  'ESPN refused this connection. VPNs are often blocked: try another VPN server or turn the VPN off.':
      "ESPN a refusé cette connexion. Les VPN sont souvent bloqués : essayez un autre serveur VPN ou désactivez le VPN.",
  "ESPN refused the Sports helper too: in your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "ESPN a aussi refusé l'assistant Sports : dans votre application VPN, excluez VesperTV Sports helper du VPN (tunnel fractionné).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN a refusé cette connexion. Les VPN sont souvent bloqués : essayez un autre serveur VPN, désactivez le VPN, ou ajoutez l'assistant Sports (Paramètres > Sports Trak) et excluez-le du VPN.",
  "Scores with a VPN":
      "Scores avec un VPN",
  "Sports helper installed":
      "Assistant Sports installé",
  "Add the Sports helper":
      "Ajouter l'assistant Sports",
  "ESPN, where Sports Trak gets its scores, refuses most VPN servers. The free Sports helper is a small separate app: leave it out of your VPN (split tunneling) and Sports Trak's score requests skip the VPN, while VesperTV and your channels stay in it. It only fetches scores, only for VesperTV.":
      "ESPN, d'où Sports Trak tire ses scores, refuse la plupart des serveurs VPN. L'assistant Sports gratuit est une petite application à part : excluez-la de votre VPN (tunnel fractionné) et les demandes de scores de Sports Trak contournent le VPN, tandis que VesperTV et vos chaînes y restent. Il ne récupère que des scores, uniquement pour VesperTV.",
  "Leave it out of your VPN":
      "Excluez-le de votre VPN",
  "The Sports helper is installed. In your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "L'assistant Sports est installé. Dans votre application VPN, excluez VesperTV Sports helper du VPN (tunnel fractionné).",
  'Trakt & Simkl': 'Trakt et Simkl',
  'Track what you watch, lists in the Media Hub':
      'Suivi de ce que vous regardez, listes dans le Media Hub',
  'Connected as {name} — press OK to disconnect':
      'Connecté en tant que {name} — OK pour déconnecter',
  'Not available in this build yet': 'Pas encore disponible dans cette version',
  'Connect a watch tracker: what you watch in the Media Hub is marked as watched on your account, and your lists show up as Media Hub rows. Nothing is sent unless you connect an account.':
      'Connectez un service de suivi : ce que vous regardez dans le Media Hub est marqué comme vu sur votre compte, et vos listes apparaissent en rangées dans le Media Hub. Rien n\'est envoyé si vous ne connectez pas de compte.',
  'Watchlist and trending rows, scrobbling':
      'Rangées watchlist et tendances, scrobbling',
  'Watching and plan-to-watch rows, scrobbling':
      'Rangées en cours et à voir, scrobbling',
  'Titles from your lists play through your stream add-ons (Media Hub sources), by IMDb id. Only titles with an IMDb id are reported.':
      'Les titres de vos listes sont lus par vos add-ons de flux (sources Media Hub), par identifiant IMDb. Seuls les titres avec un identifiant IMDb sont signalés.',
  '{name} connected.': '{name} connecté.',
  'Disconnect {name}?': 'Déconnecter {name}?',
  'Its rows leave the Media Hub and plays are no longer reported. Your account itself is untouched.':
      'Ses rangées quittent le Media Hub et les lectures ne sont plus signalées. Votre compte lui-même n\'est pas modifié.',
  'Disconnect': 'Déconnecter',
  'Couldn\'t reach {name}. Check the connection.':
      'Impossible de joindre {name}. Vérifiez la connexion.',
  'The code expired. Try again.': 'Le code a expiré. Réessayez.',
  'Sign-in was not completed. Try again.':
      'La connexion n\'a pas abouti. Réessayez.',
  'Connect {name}': 'Connecter {name}',
  'On your phone or computer, open':
      'Sur votre téléphone ou ordinateur, ouvrez',
  'and enter this code:': 'et entrez ce code :',
  'Waiting for you to approve…': 'En attente de votre approbation…',
  'Try again': 'Réessayer',
  'Trakt watchlist': 'Watchlist Trakt',
  'Trending on Trakt': 'Tendances sur Trakt',
  'Watching on Simkl': 'En cours sur Simkl',
  'Simkl plan to watch': 'À voir sur Simkl',
  // Multiview picker: Live now / Sports shortcuts
  '{n} channels': '{n} chaînes',
  'No live games on your channels right now':
      'Aucun match en direct sur vos chaînes pour le moment',
  // Media Hub: Connect Jellyfin / Emby (media_server_screen.dart)
  'Connect Jellyfin / Emby': 'Connecter Jellyfin / Emby',
  'User name': 'Nom d\'utilisateur',
  'Connect': 'Connecter',
  'Enter the server address and your user name.':
      'Entrez l\'adresse du serveur et votre nom d\'utilisateur.',
  'Wrong user name or password.':
      'Nom d\'utilisateur ou mot de passe incorrect.',
  'This account has no movie or TV library.':
      'Ce compte n\'a aucune bibliothèque de films ou de séries.',
  'Couldn\'t find a Jellyfin or Emby server at that address.':
      'Aucun serveur Jellyfin ou Emby trouvé à cette adresse.',
  'Sign in to your own Jellyfin or Emby server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server (no transcoding).':
      'Connectez-vous à votre propre serveur Jellyfin ou Emby : ses bibliothèques de films et de séries apparaissent dans le Media Hub. Les fichiers sont lus tels qu\'ils sont stockés sur le serveur (sans transcodage).',
  'Your password is only sent to your server. VesperTV keeps the sign-in token the server gives back, not the password.':
      'Votre mot de passe n\'est envoyé qu\'à votre serveur. VesperTV garde le jeton de connexion que le serveur renvoie, pas le mot de passe.',
  'Media Hub': 'Media Hub',
  'Media Hub sources': 'Sources Media Hub',
  'Add-on sources for the Media Hub tab':
      'Sources d\'add-ons pour l\'onglet Media Hub',
  'Clear Media Hub?': 'Effacer le Media Hub?',
  'Clear Media Hub': 'Effacer le Media Hub',
  'Media Hub cleared.': 'Media Hub effacé.',
  'Include Media Hub tab data': 'Inclure les données de l\'onglet Media Hub',
  'Media Hub sources and their watch progress are sent too':
      'Les sources Media Hub et leur progression sont aussi envoyées',
  'The other device keeps its own Media Hub sources':
      'L\'autre appareil garde ses propres sources Media Hub',
  'Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.':
      'Ajoutez une source pour parcourir des films et des séries. Toute source qui suit le format d\'add-on catalogue/flux fonctionne.',
  'That link isn\'t a Media Hub source (it needs movie or series streams).':
      'Ce lien n\'est pas une source Media Hub (il lui faut des flux de films ou de séries).',
  'Removes every Media Hub source and its saved catalog from this device.':
      'Retire toutes les sources Media Hub et leur catalogue enregistré de cet appareil.',
  'Hide Media Hub': 'Masquer Media Hub',
  'Removes the Media Hub tab.': 'Retire l\'onglet Media Hub.',
  'Hide Multiview': 'Masquer Multivue',
  'Removes the Multiview row and the player\'s Open in Multiview button.':
      'Retire la ligne Multivue et le bouton Ouvrir en Multivue du lecteur.',
  // Extras genre filter
  'Genre': 'Genre',
  'All genres': 'Tous les genres',
  'genre.Action': 'Action',
  'genre.Adventure': 'Aventure',
  'genre.Animation': 'Animation',
  'genre.Biography': 'Biographie',
  'genre.Comedy': 'Comédie',
  'genre.Crime': 'Policier',
  'genre.Documentary': 'Documentaire',
  'genre.Drama': 'Drame',
  'genre.Family': 'Famille',
  'genre.Fantasy': 'Fantastique',
  'genre.History': 'Histoire',
  'genre.Horror': 'Horreur',
  'genre.Mystery': 'Mystère',
  'genre.Romance': 'Romance',
  'genre.Sci-Fi': 'Science-fiction',
  'genre.Sport': 'Sport',
  'genre.Thriller': 'Thriller',
  'genre.War': 'Guerre',
  'genre.Western': 'Western',
  'genre.Reality-TV': 'Téléréalité',
  'genre.Talk-Show': 'Talk-show',
  'genre.Game-Show': 'Jeu télévisé',
  // Sports: favourite league
  'OK: show/hide or add · Hold OK: favourite league, or send an added league back to the bank':
      'OK : afficher/masquer ou ajouter · Maintenir OK : ligue favorite, ou renvoyer une ligue ajoutée à la banque',
  'Make favourite league': 'En faire la ligue favorite',
  'Remove from favourite': 'Retirer des favoris',
  '{tab} opens on it and its games come first in Live now':
      '{tab} s\'ouvre dessus et ses matchs passent en premier dans En direct',
  'Send back to the league bank': 'Renvoyer à la banque de ligues',
  'Favourite league': 'Ligue favorite',
  // Player side panel: Pull stats
  '◀ ▶ tabs  ·  OK to watch  ·  Hold OK for stats  ·  Back to close':
      '◀ ▶ onglets  ·  OK pour regarder  ·  Maintenir OK : stats  ·  Retour pour fermer',
  // Sports hero on Windows
  'Click the game again or Enter: full screen  ·  Esc: stop':
      'Cliquez à nouveau sur le match ou Entrée : plein écran  ·  Échap : arrêter',
  'Click again: watch here  ·  Hold: pick the channel':
      'Cliquer à nouveau : regarder ici  ·  Maintenir : choisir la chaîne',
  // Extras floating Search / Genre bar
  'Movie genres': 'Genres de films',
  'TV show genres': 'Genres de séries',
  // Extras: watched history + recent searches
  'Recently watched': 'Regardés récemment',
  'Clear recent searches': 'Effacer les recherches récentes',
  // Data pool (player stream details, Settings > General)
  "Data pool": "Data pool",
  "Data pool display": "Affichage du Data pool",
  "Press OK while a live channel plays to open a second card under the channel info with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Appuyez sur OK pendant une chaîne en direct pour ouvrir une deuxième carte sous les infos de la chaîne, avec les détails du flux : résolution, images par seconde, codecs, débit, variantes de qualité, pistes audio, mémoire tampon et HDR. Désactivé : OK n'affiche que les infos de la chaîne.",
  "Reading the stream…": "Lecture du flux…",
  "Video": "Vidéo",
  "Video bitrate": "Débit vidéo",
  "Picture": "Image",
  "Quality variants": "Variantes de qualité",
  "One (not adaptive)": "Une seule (non adaptatif)",
  "Audio": "Audio",
  "Audio tracks": "Pistes audio",
  "Stream": "Flux",
  "Buffered": "En mémoire tampon",
  "{seconds} s": "{seconds} s",
  "State": "État",
  "Buffering…": "Mise en mémoire tampon…",
  "Playing for {time}": "Lecture depuis {time}",
  "Paused": "En pause",
  "Device HDR": "HDR de l'appareil",
  "Not reported by the stream": "Non indiqué par le flux",
  "Mono": "Mono",
  "Stereo": "Stéréo",
  "Direct stream": "Flux direct",
  "Yes": "Oui",
  "No": "Non",
  "Stream bitrate": "Débit du flux",
  "Declared bitrate": "Débit déclaré",
  "Dropped frames": "Images perdues",
  "(measured)": "(mesuré)",
  "Measuring…": "Mesure…",
  // Settings categories (left panel)
  "Playlists & guide": "Listes et guide",
  "Your playlists and their logins, the TV guide (EPG) and the viewer profiles.":
      "Vos listes et leurs identifiants, le guide TV (EPG) et les profils.",
  "Everything the Media Hub uses: its add-on sources, online subtitles, Trakt & Simkl watch tracking and the optional TMDB key.":
      "Tout ce que le Media Hub utilise : ses sources d’add-ons, les sous-titres en ligne, le suivi Trakt et Simkl et la clé TMDB facultative.",
  "Interface": "Interface",
  "How the app looks and what it shows: theme, tabs, matching the TV's frame rate, the player's extras and reminders.":
      "L’apparence et ce qui s’affiche : thème, onglets, fréquence d’images du téléviseur, extras du lecteur et rappels.",
  "Hide Movies, TV Shows, Media Hub, Recordings or Multiview":
      "Masquer Films, Séries, Media Hub, Enregistrements ou Multiview",
  "Fixes for the picture on some Fire TV sticks":
      "Correctifs pour l’image sur certaines clés Fire TV",
  "Dolby Atmos to your soundbar or receiver":
      "Dolby Atmos vers votre barre de son ou ampli",
  "Surround passthrough (Dolby Atmos)": "Son surround direct (Dolby Atmos)",
  "Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.":
      "Envoie le son Dolby Digital, Dolby Atmos et DTS tel quel à votre barre de son ou ampli (passthrough HDMI), pour qu'il puisse jouer l'Atmos. Désactivé : cet appareil convertit d'abord ce son en stéréo/5.1 simple, et l'Atmos est perdu. Activé, le volume de ce son se règle uniquement sur votre téléviseur ou ampli, et si vous n'entendez rien sur une chaîne, désactivez-le. Le Multiview utilise toujours le son simple (le passthrough y laissait le son des écrans coupés). S'applique à partir de la chaîne suivante.",
  "Stream details when you press OK on a channel":
      "Détails du flux quand vous appuyez sur OK sur une chaîne",
  "One list for every playlist, or one per playlist":
      "Une liste pour toutes les listes, ou une par liste",
  "The connections tip when opening Multiview":
      "L’astuce sur les connexions à l’ouverture du Multiview",
  "The \"Hold > to resume\" pill": "La pastille « Maintenir > pour reprendre »",
  "Language and clock, what plays when the app starts, Fast startup, and clearing your history.":
      "Langue et horloge, ce qui joue au démarrage, Démarrage rapide, et l’effacement de l’historique.",
  "App language and 24-hour clock": "Langue de l’app et horloge 24 h",
  "Resume the last channel, Fast startup":
      "Reprendre la dernière chaîne, Démarrage rapide",
  "Clear searches, channels, Continue Watching":
      "Effacer recherches, chaînes, Reprendre la lecture",
  "Device & data": "Appareil et données",
  "Move your whole setup to another device, keep a backup of it, and update VesperTV.":
      "Copiez toute votre configuration sur un autre appareil, gardez-en une sauvegarde et mettez VesperTV à jour.",
  // Own live groups (Move to group)
  "Move to group…": "Déplacer vers un groupe…",
  "Move {name} to": "Déplacer {name} vers",
  "New group…": "Nouveau groupe…",
  "Back to {group}": "Retour dans {group}",
  "New group": "Nouveau groupe",
  "Group name": "Nom du groupe",
  "{name} is now in {group}": "{name} est maintenant dans {group}",
  "Delete this group": "Supprimer ce groupe",
  "{group} deleted. Its channels are back in their groups.":
      "{group} supprimé. Ses chaînes sont revenues dans leurs groupes.",
  // Fast startup
  "Press Back to use the app now. Movies and TV Shows keep updating behind it.":
      "Appuyez sur Retour pour utiliser l’app maintenant. Les Films et Séries continuent de se mettre à jour en arrière-plan.",
  "Update while VesperTV is closed": "Mettre à jour quand VesperTV est fermé",
  "The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Le guide et vos playlists se mettent à jour à leur rythme habituel même quand l’app est fermée, pour être prêts à l’ouverture. Certains boîtiers mettent cela en pause en veille. Aussi quand VesperTV reste à l’écran sans que personne ne l’utilise : jamais pendant une lecture, un enregistrement ou V-Musik, ni dans les 30 minutes après la télécommande.",
  "Update in the background": "Mise à jour en arrière-plan",
  "When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.":
      "Quand une mise à jour du contenu est due, ouvre directement la TV en direct et met à jour les Films et Séries en arrière-plan. Ils se remplissent au fil des prochaines minutes, et la télécommande peut sembler plus lente jusqu’à la fin. S’applique au prochain démarrage.",
  "Fast startup": "Démarrage rapide",
  "Ask before exiting": "Demander avant de quitter",
  "Back on the first screen asks before leaving, so one Back too many doesn't close the app.":
      "Retour sur le premier écran demande avant de quitter : un Retour de trop ne ferme pas l’application.",
  "Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn't close the app.":
      "Menu sur le premier écran affiche un rappel, et un deuxième Menu va à l’écran d’accueil de l’Apple TV : un Menu de trop ne ferme pas l’application.",
  "Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.":
      "Ouvre l’app sans attendre le chargement des Films et Séries ; ils se remplissent quelques secondes plus tard. Pour les appareils rapides — laissez-le désactivé sur un boîtier plus ancien si l’app se ferme toute seule juste après le démarrage. S’applique au prochain démarrage.",
  // Group hold menu: New group
  "{group} created. Hold OK on a channel > Move to group… to add channels.":
      "{group} créé. Maintenez OK sur une chaîne > Déplacer vers un groupe… pour y ajouter des chaînes.",
  // Channel menu: Remove from group
  "Remove from {group}": "Retirer de {group}",
  // Settings > Device & data > Send log
  "Send log": "Envoyer le journal",
  "Send the app's log to the developer":
      "Envoyer le journal de l'app au développeur",
  "Sending...": "Envoi...",
  "Send again": "Envoyer à nouveau",
  "Log sent. Your code:": "Journal envoyé. Votre code :",
  "Mention this code on Reddit or Discord with what happened, so the developer can find your log.":
      "Indiquez ce code sur Reddit ou Discord avec ce qui s'est passé, pour que le développeur trouve votre journal.",
  "Something not working? Send the app's log to the VesperTV developer. It holds what the app did recently (this session and the last one) and your device model, nothing else.":
      "Quelque chose ne marche pas ? Envoyez le journal de l'app au développeur de VesperTV. Il contient ce que l'app a fait récemment (cette session et la précédente) et le modèle de votre appareil, rien d'autre.",
  "Server addresses, user names, passwords and other private details are removed before sending.":
      "Les adresses de serveur, noms d'utilisateur, mots de passe et autres détails privés sont retirés avant l'envoi.",
  "Too many logs sent from here. Try again in an hour.":
      "Trop de journaux envoyés d'ici. Réessayez dans une heure.",
  "Couldn't send the log. Check the internet connection and try again.":
      "Impossible d'envoyer le journal. Vérifiez la connexion Internet et réessayez.",
  // Recordings (Sports Trak recording, Recordings tab)
  "Watch live": "Regarder en direct",
  "Play from the start": "Lire depuis le début",
  "What has been recorded so far": "Ce qui a été enregistré jusqu'ici",
  "Stop recording": "Arrêter l'enregistrement",
  "Keeps what has been recorded": "Garde ce qui a été enregistré",
  "Cancel recording": "Annuler l'enregistrement",
  "Delete recording": "Supprimer l'enregistrement",
  "Frees {size}": "Libère {size}",
  "Removes it from the list": "Le retire de la liste",
  "Recordings": "Enregistrements",
  "Recording every {team} game": "Enregistre chaque match de {team}",
  "Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.":
      "Aucun enregistrement pour l'instant. Maintenez OK sur un match dans {tab} et choisissez Enregistrer, ou maintenez OK sur une chaîne en direct.",
  "Recording now": "En cours d'enregistrement",
  "Recorded": "Enregistrés",
  "{used} of {cap} GB used": "{used} utilisés sur {cap} Go",
  "{size} in the network folder": "{size} dans le dossier réseau",
  "Copy to this device": "Copier sur cet appareil",
  "{size}, to watch without the network": "{size}, pour regarder sans réseau",
  "Play from the network folder": "Lire depuis le dossier réseau",
  "Copying to this device. It shows under Downloading.":
      "Copie vers cet appareil. Elle s'affiche sous Téléchargement en cours.",
  "On the network folder": "Dans le dossier réseau",
  "Looking in the network folder…": "Recherche dans le dossier réseau…",
  "The network folder can't be reached: {reason}":
      "Le dossier réseau est inaccessible : {reason}",
  "Nothing new there. Downloads and recordings that another device saves there show up here.":
      "Rien de nouveau. Les téléchargements et enregistrements qu'un autre appareil y enregistre s'affichent ici.",
  "Save only": "Enregistrer seulement",
  "Saved. Its files show in Recordings; this device keeps saving to itself.":
      "Enregistré. Ses fichiers s'affichent dans Enregistrements; cet appareil continue d'enregistrer sur lui-même.",
  "Taking a tablet on a trip? Set up the same folder on it with Save only, then copy what the TV saved there: Recordings > On the network folder.":
      "Une tablette en voyage? Configurez-y le même dossier avec Enregistrer seulement, puis copiez ce que la TV y a enregistré : Enregistrements > Dans le dossier réseau.",
  "The file is no longer in the network folder":
      "Le fichier n'est plus dans le dossier réseau",
  "REC · {size}": "ENR · {size}",
  "Waiting for a channel": "En attente d'une chaîne",
  "Interrupted · {size}": "Interrompu · {size}",
  "Missed": "Manqué",
  "Failed": "Échec",
  "Live channel": "Chaîne en direct",
  "Start early: {min} min": "Commencer en avance : {min} min",
  "Before a show's or game's scheduled start":
      "Avant l'heure prévue d'une émission ou d'un match",
  "Keep recording: {min} min": "Continuer : {min} min",
  "After a show's or game's scheduled end, for overtime and late programmes. Ends sooner when another recording needs the connection.":
      "Après la fin prévue d'une émission ou d'un match, pour les prolongations et les retards. S'arrête plus tôt quand un autre enregistrement a besoin de la connexion.",
  "Space for recordings: {gb} GB": "Espace pour les enregistrements : {gb} Go",
  "{used} used. Recording stops when this is full or the storage has less than 1 GB left.":
      "{used} utilisés. L'enregistrement s'arrête quand cet espace est plein ou qu'il reste moins de 1 Go.",
  "Save recordings to": "Enregistrer dans",
  "USB drive / SD card": "Clé USB / carte SD",
  "This device": "Cet appareil",
  "{free} free of {total}": "{free} libres sur {total}",
  "Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.":
      "Branchez une clé USB ou une carte SD pour y enregistrer. Les enregistrements sur cet appareil sont supprimés si VesperTV est désinstallé.",
  "Recording in progress": "Enregistrement en cours",
  "{title} is recording on {channel}. Your playlist allows one connection, so playing another of its channels stops the recording.":
      "{title} est en cours d'enregistrement sur {channel}. Votre playlist n'autorise qu'une connexion : lire une autre de ses chaînes arrête l'enregistrement.",
  "Recording cancelled": "Enregistrement annulé",
  "Not enough free space to record":
      "Pas assez d'espace libre pour enregistrer",
  "Recording {title}": "Enregistrement de {title}",
  "{title} will be recorded": "{title} sera enregistré",
  "No longer recording every {team} game":
      "Les matchs de {team} ne sont plus enregistrés",
  "Every {team} game will be recorded":
      "Chaque match de {team} sera enregistré",
  "Waiting for a channel in the guide": "En attente d'une chaîne dans le guide",
  "Record": "Enregistrer",
  "{channel} · starts now": "{channel} · commence maintenant",
  "{channel} · from {time}": "{channel} · à partir de {time}",
  "Stop recording every {team} game":
      "Ne plus enregistrer chaque match de {team}",
  "Record every {team} game": "Enregistrer chaque match de {team}",
  "Recordings already made are kept":
      "Les enregistrements déjà faits sont conservés",
  "One team at a time, on the channel {tab} picks":
      "Une équipe à la fois, sur la chaîne choisie par {tab}",
  "Replaces {team}": "Remplace {team}",
  "Recording stopped": "Enregistrement arrêté",
  "Margins, space and where recordings are saved":
      "Marges, espace et emplacement des enregistrements",
  "Record until the show ends": "Enregistrer jusqu'à la fin de l'émission",
  "Record until I stop it": "Enregistrer jusqu'à ce que je l'arrête",
  "Keeps going across shows (4 hours at most)":
      "Continue d'une émission à l'autre (4 heures au plus)",
  "{title} · stops at {time}": "{title} · s'arrête à {time}",
  "No guide for this channel: stops after 2 hours":
      "Pas de guide pour cette chaîne : s'arrête après 2 heures",
  // Media Hub: Ready tag / Debrid accounts
  "Cleared": "Effacé",
  "Saved — key verified ✓": "Enregistré — clé vérifiée ✓",
  "Saved, but {service} rejected the key — double-check it":
      "Enregistré, mais {service} a refusé la clé — vérifiez-la",
  "This page doesn't add movies or shows":
      "Cette page n'ajoute pas de films ni de séries",
  "Open Media Hub sources": "Ouvrir les sources Media Hub",
  "What these keys do": "À quoi servent ces clés",
  "Only for the \"Ready\" tag. Add content in Media Hub sources":
      "Seulement pour l'étiquette « Prêt ». Le contenu s'ajoute dans Sources Media Hub",
  // Sports Trak: League bank heading for college conferences
  "College": "Universitaire",
  // Settings > General > Support VesperTV
  "Support VesperTV": "Soutenir VesperTV",
  "How you can help": "Comment aider",
  "VesperTV is free and always will be: no ads, no tracking, no paid features. The support page shows how you can help pay for the server, the website and development.":
      "VesperTV est gratuit et le restera : sans publicité, sans pistage, sans fonctions payantes. La page de soutien explique comment aider à payer le serveur, le site et le développement.",
  "Supporting is a thank-you, never a paywall: everyone gets the same app.":
      "Soutenir est un merci, jamais un accès payant : tout le monde a la même application.",
  // Settings > General > Remote tips
  "Language and clock, what plays when the app starts, Fast startup, your Home wallpaper, clearing your history, and remote tips.":
      "Langue et horloge, ce qui joue au démarrage, Démarrage rapide, votre fond d’écran de l’accueil, l'effacement de l'historique et les astuces télécommande.",
  "Remote tips": "Astuces télécommande",
  "Every hold menu and shortcut, on your phone":
      "Chaque menu « maintenir » et raccourci, sur votre téléphone",
  "Every hold menu and remote shortcut, on one page: hold OK on channels, groups and posters, the side panel on ← in full screen, Multiview, Sports Trak and more.":
      "Chaque menu « maintenir » et raccourci de la télécommande sur une seule page : maintenir OK sur les chaînes, groupes et affiches, le panneau latéral avec ← en plein écran, Multiview, Sports Trak et plus.",
  "Scan with your phone, or open": "Scannez avec votre téléphone, ou ouvrez",
  "Open": "Ouvrir",
  "The basics: hold OK (about half a second) opens a menu almost everywhere. Back always steps out one level. OK twice on a channel = full screen.":
      "L'essentiel : maintenir OK (environ une demi-seconde) ouvre un menu presque partout. Retour recule toujours d'un niveau. OK deux fois sur une chaîne = plein écran.",
  "Fetching…": "Récupération…",
  // Media Hub: list-only sources
  "Plays through your other sources": "Joue via vos autres sources",
  // Search: Media Hub results
  "Search Live TV, Movies, TV Shows & the Media Hub":
      "Rechercher la télé en direct, les films, les séries et le Media Hub",
  // Player: what an unreadable link really served
  "This file's format can't be played here. Try another stream (an MKV or MP4 one).":
      "Le format de ce fichier ne peut pas être lu ici. Essayez un autre flux (MKV ou MP4).",
  "Your source sent a message instead of the video:":
      "Votre source a envoyé un message au lieu de la vidéo :",
  "Check your source (plan limits, active downloads), or pick another stream.":
      "Vérifiez votre source (limites du forfait, téléchargements actifs), ou choisissez un autre flux.",
  // Media Hub: import add-ons (pasted links, Stremio)
  "Added to the Media Hub: {names}": "Ajouté au Media Hub : {names}",
  "Added to subtitle add-ons: {names}":
      "Ajouté aux add-ons de sous-titres : {names}",
  "Already added: {names}": "Déjà ajouté : {names}",
  "Not usable in VesperTV: {names}": "Inutilisable dans VesperTV : {names}",
  "Couldn't reach: {names}": "Inaccessible : {names}",
  "On your phone, scan the code or open":
      "Sur votre téléphone, scannez le code ou ouvrez",
  "Code": "Code",
  "Add {n} add-ons": "Ajouter {n} add-ons",
  "Already added": "Déjà ajouté",
  "Can't play in VesperTV": "Impossible à lire dans VesperTV",
  "Several links at once work too.":
      "Plusieurs liens à la fois, ça marche aussi.",
  "{n} links checked": "{n} liens vérifiés",
  // Data pool on movies / episodes
  "Press OK while a channel, movie or episode plays to open a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Appuyez sur OK pendant la lecture d'une chaîne, d'un film ou d'un épisode pour ouvrir une carte avec les détails du flux : résolution, images par seconde, codecs, débit, variantes de qualité, pistes audio, mémoire tampon et HDR. Désactivé : OK affiche seulement les infos de la chaîne.",
  "Stream details when you press OK while watching":
      "Détails du flux quand vous appuyez sur OK en regardant",
  // CFL official feed
  'East Division': 'Division Est',
  'West Division': 'Division Ouest',
  'Score unavailable': 'Score indisponible',
  'Passing yards': 'Verges par la passe',
  'Rushing yards': 'Verges au sol',
  'Net offence': 'Attaque nette',
  'First downs': 'Premiers essais',
  'Sacks': 'Sacs du quart',
  '2nd down conversions': 'Conversions au 2e essai',
  'Turnovers': 'Revirements',
  'Penalties (yards)': 'Pénalités (verges)',
  'Field goals': 'Bottés de placement',
  'Time of possession': 'Temps de possession',
  'Punting': 'Dégagements',
  'Kickoffs': 'Bottés d’envoi',
  'Kickoff returns': 'Retours de botté d’envoi',
  'Punt returns': 'Retours de dégagement',

  "Pick channels myself": "Choisir mes chaînes",
  "All groups": "Tous les groupes",
  "{count} selected": "{count} sélectionnées",
  "Select results": "Sélectionner les résultats",
  "Clear results": "Désélectionner les résultats",
  "Browse all channels": "Voir toutes les chaînes",
  "My sports channels": "Mes chaînes de sport",
  "List name": "Nom de la liste",
  "Add to list": "Ajouter à la liste",
  "Create list": "Créer une liste",
  "Edit list": "Modifier la liste",
  "Versions": "Versions",
  "My lists": "Mes listes",
  "League networks": "Chaînes de ligues",
  "Sports networks": "Chaînes de sport",
  "Regional channels": "Chaînes régionales",
  "Channels": "Chaînes",
  "Games": "Matchs",
  "Use a playlist group": "Utiliser un groupe de liste",
  "Rename list": "Renommer la liste",
  "Delete list": "Supprimer la liste",

  "Filters": "Filtres",
  "Edit tags": "Modifier les étiquettes",
  "Country": "Pays",
  "Network": "Réseau",
  "Sport": "Sport",
  "League": "Ligue",
  "Group": "Groupe",
  "Unknown": "Inconnu",
  "Clear all": "Tout effacer",
  "Keep this list updated": "Garder cette liste à jour",
  "Comma-separated tags": "Étiquettes séparées par des virgules",
  "Add sources": "Ajouter des sources",
  "More sources": "Plus de sources",
  "Your added source": "Votre source ajoutée",
  "This game": "Ce match",
  "hockey": "Hockey",
  "basketball": "Basketball",
  "football": "Football américain",
  "soccer": "Football",
  "baseball": "Baseball",
  "tennis": "Tennis",
  "golf": "Golf",
  "racing": "Course automobile",

  "Trailer": "Bande-annonce",
  "Cast": "Distribution",
  "Unable to open trailer": "Impossible d’ouvrir la bande-annonce",
  "Next episode airs {date}": "Le prochain épisode sera diffusé le {date}",
  "Next episode: {code} · {date}": "Prochain épisode : {code} · {date}",
  "YouTube playback needs Android System WebView or Microsoft Edge WebView2.":
      "La lecture YouTube nécessite Android System WebView ou Microsoft Edge WebView2.",
  "YouTube could not play this video ({code}).":
      "YouTube ne peut pas lire cette vidéo ({code}).",
  "Open in YouTube": "Ouvrir dans YouTube",
  "Back 10 seconds": "Reculer de 10 secondes",
  "Forward 10 seconds": "Avancer de 10 secondes",
  "Play / pause": "Lecture / pause",
  "Mark season watched": "Marquer la saison comme vue",
  "Mark season unwatched": "Marquer la saison comme non vue",
  "Season {season} marked as watched": "Saison {season} marquée comme vue",
  "Season {season} marked as unwatched":
      "Saison {season} marquée comme non vue",
  "Colour": "Couleur",
  "Kids profile": "Profil enfant",
  "Photo": "Photo",
  "Profile": "Profil",
  "Actions": "Actions",
  "Active": "Actif",
  "Kids & PIN": "Enfants et code PIN",
  "Scan with your phone to add a photo":
      "Scannez avec votre téléphone pour ajouter une photo",
  "Choose a photo": "Choisir une photo",
  "Remove photo": "Supprimer la photo",
  "Choose a photo and tap Send to TV.":
      "Choisissez une photo et appuyez sur Envoyer à la TV.",
  "Your photo appears here automatically.":
      "Votre photo apparaît ici automatiquement.",
  "Could not read photo. Choose a JPEG or PNG under 2 MB.":
      "Photo illisible. Choisissez un JPEG ou PNG de moins de 2 Mo.",
  "Could not save profile. Try again.":
      "Impossible de sauvegarder le profil. Réessayez.",
  "Watch history": "Historique de visionnage",
  "Hidden groups and channels": "Groupes et chaînes masqués",
  "Home rows layout": "Disposition des rangées d’accueil",
  "What should this profile get from Main?":
      "Que doit recevoir ce profil de Principal ?",
  "Copies are independent. Playlists, accounts and device settings stay shared.":
      "Les copies sont indépendantes. Listes, comptes et réglages de l’appareil restent partagés.",
  "Everything": "Tout",
  "None": "Rien",
  "Save name": "Enregistrer le nom",
  "Saving…": "Enregistrement…",
  "Profile restrictions are fixed when the profile is created.":
      "Les restrictions sont fixées à la création du profil.",
  "{n} groups allowed": "{n} groupes autorisés",
  "{groups} groups hidden · {channels} channels hidden":
      "{groups} groupes masqués · {channels} chaînes masquées",
  "Main cannot be deleted": "Le profil Principal ne peut pas être supprimé",
  "Hold OK on a profile to edit it. Hold OK on a season to mark it watched or unwatched.":
      "Maintenez OK sur un profil pour le modifier, ou sur une saison pour la marquer vue ou non vue.",
  'Coming soon': 'Bientôt disponible',
  "Expand": "Agrandir",
  "Fill the screen with the Timeline guide":
      "Afficher le guide horaire sur tout l’écran",
  "Channel numbers": "Numéros de chaîne",
  "Show a number before each channel in the guide.":
      "Afficher un numéro devant chaque chaîne dans le guide.",
  "Long channel names on two lines": "Noms de chaînes longs sur deux lignes",
  "Channel names that don't fit go on a second line in the guide.":
      "Les noms de chaînes trop longs passent sur une deuxième ligne dans le guide.",
  "Programme details in the guide": "Détails du programme dans le guide",
  "Stay on a programme for 1 second to see its description under it.":
      "Restez 1 seconde sur un programme pour voir sa description en dessous.",
  "The live channel fills the screen behind a see-through guide":
      "La chaîne en direct remplit l’écran derrière un guide transparent",
  "Source: {source}": "Source : {source}",
  "File size: {size}": "Taille du fichier : {size}",
  "File size unavailable": "Taille du fichier indisponible",

  // Automatic detail trailers.
  "Automatic trailers": "Bandes-annonces automatiques",
  "Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.":
      "Lire automatiquement avec le son les bandes-annonces disponibles sur les pages des films et séries IPTV et Media Hub.",
  "Trailers": "Bandes-annonces",
  "Play trailers automatically on movie and show pages":
      "Lecture automatique des bandes-annonces sur les pages de films et séries",
  "Trailers on Media Hub cards": "Bandes-annonces sur les cartes du Media Hub",
  "Resting on a title in Media Hub's rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide).":
      "En restant sur un titre dans les rangées et collections du Media Hub, sa carte s'élargit et la bande-annonce y joue, avec le son (Collection complète : avec Affiches sur Larges).",
  "Remove \"{title}\" from history?": "Retirer « {title} » de l’historique ?",
  "Import from storage": "Importer depuis un stockage",
  "Add M3U playlists and Media Hub sources from USB or external storage":
      "Ajouter des listes M3U et sources Media Hub depuis USB ou un stockage externe",
  "Choose a folder": "Choisir un dossier",
  // Add Playlist > File (2026-12-05).
  "This file is empty.": "Ce fichier est vide.",
  "This file is too big (over {mb} MB).":
      "Ce fichier est trop gros (plus de {mb} Mo).",
  "This file is one stream (HLS), not a list of channels.":
      "Ce fichier est un seul flux (HLS), pas une liste de chaînes.",
  "This is not a channel playlist. Choose an M3U file.":
      "Ce n'est pas une liste de chaînes. Choisissez un fichier M3U.",
  "All files": "Tous les fichiers",
  "Send it from your phone": "Envoyez-le depuis votre téléphone",
  "Scan this code with your phone on the same Wi-Fi as this TV and pick the playlist file there (Downloads, Google Drive, iCloud…). It comes straight to this TV, not through the internet.":
      "Scannez ce code avec votre téléphone sur le même Wi-Fi que ce téléviseur et choisissez-y le fichier de la liste (Téléchargements, Google Drive, iCloud…). Il arrive directement sur ce téléviseur, sans passer par Internet.",
  "No network address found. Connect this TV to your Wi-Fi or network, then try again.":
      "Aucune adresse réseau trouvée. Connectez ce téléviseur à votre Wi-Fi ou à votre réseau, puis réessayez.",
  "Pick the playlist file and tap Send to TV.":
      "Choisissez le fichier de la liste et touchez « Send to TV ».",
  "Check the name here, then press Add Playlist.":
      "Vérifiez le nom ici, puis appuyez sur Ajouter une liste.",
  "Receiving… {size}": "Réception… {size}",
  "Received {name}. Send another file to replace it.":
      "{name} reçu. Envoyez un autre fichier pour le remplacer.",
  "This device has no file picker. Send the file from your phone instead.":
      "Cet appareil n'a pas de sélecteur de fichiers. Envoyez plutôt le fichier depuis votre téléphone.",
  "Could not read this file.": "Impossible de lire ce fichier.",
  "Received {name} from your phone. Check the name, then press Add Playlist.":
      "{name} reçu de votre téléphone. Vérifiez le nom, puis appuyez sur Ajouter une liste.",
  "Playlist file": "Fichier de la liste",
  "Copying the file…": "Copie du fichier…",
  "Current file: {name}": "Fichier actuel : {name}",
  "No file chosen yet.": "Aucun fichier choisi.",
  "Choose a file": "Choisir un fichier",
  "Choose another file": "Choisir un autre fichier",
  "The playlist stays on this device: Sync leaves it out, Transfer and backups take it along. Update Content reads this copy again; for a newer file, choose it again.":
      "La liste reste sur cet appareil : la synchronisation l'ignore, le transfert et les sauvegardes l'emportent. MAJ du contenu relit cette copie; pour un fichier plus récent, choisissez-le de nouveau.",
  "Choose a playlist file first.": "Choisissez d'abord un fichier de liste.",
  "The file is gone. Choose it again.":
      "Le fichier n'existe plus. Choisissez-le de nouveau.",
  "File": "Fichier",
  "On this device only: Sync leaves it out. Update Content reads this copy again; for a newer file, choose it again.":
      "Sur cet appareil seulement : la synchronisation l'ignore. MAJ du contenu relit cette copie; pour un fichier plus récent, choisissez-le de nouveau.",
  "Choose the file again": "Choisir le fichier de nouveau",
  "The playlist file is no longer on this device. Choose it again in Playlist Manager.":
      "Le fichier de la liste n'est plus sur cet appareil. Choisissez-le de nouveau dans Gestion des listes.",
  "Page does not open on the phone? A VPN on this TV can block it: turn the VPN off while you send the file.":
      "La page ne s'ouvre pas sur le téléphone ? Un VPN sur cette télé peut la bloquer : désactivez le VPN le temps d'envoyer le fichier.",
  "Import from storage?": "Importer depuis ce stockage ?",
  "Import": "Importer",
  "Import \"{name}\"? M3U playlists and included Media Hub sources are added without replacing your current setup.":
      "Importer « {name} » ? Les listes M3U et les sources Media Hub incluses sont ajoutées sans remplacer votre configuration.",
  "Import M3U playlists and Media Hub source links from USB, SD card or external storage. Choose M3U/M3U8 playlists or TXT/JSON source files.":
      "Importez des listes M3U et liens de sources Media Hub depuis USB, carte SD ou stockage externe. Choisissez des listes M3U/M3U8 ou des fichiers de sources TXT/JSON.",
  "Could not read this storage location. Use Choose a folder to grant access.":
      "Impossible de lire ce stockage. Utilisez Choisir un dossier pour autoriser l’accès.",
  "No folder picker on this device. Browse the storage devices below instead.":
      "Aucun sélecteur de dossier sur cet appareil. Parcourez les stockages ci-dessous.",
  "No playlists or source files in this folder.":
      "Aucune liste ni fichier de sources dans ce dossier.",
  "Imported {items} playlist items and {sources} Media Hub sources. {existing} sources already existed; {failed} could not be reached.":
      "{items} éléments de liste et {sources} sources Media Hub importés. {existing} sources existaient déjà ; {failed} étaient injoignables.",
  "Could not import this file. Choose an M3U channel playlist or a TXT/JSON file containing Media Hub manifest links.":
      "Importation impossible. Choisissez une liste de chaînes M3U ou un fichier TXT/JSON contenant des liens de manifestes Media Hub.",
  "Hide profiles": "Masquer les profils",
  "Hides the profiles row on Home.":
      "Masque la rangée des profils sur l’accueil.",
  "Mini player on Home": "Mini lecteur sur l’accueil",
  "OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.":
      "OK sur une carte en direct la lance en haut à droite de l’accueil, OK une deuxième fois l’ouvre en plein écran (avec Aperçu au survol activé, la carte où vous vous arrêtez joue toute seule). Lecture/Pause ou OK maintenu l’arrête.",
  "Stop mini player": "Arrêter le mini lecteur",
  "Turn off the mini player": "Désactiver le mini lecteur",
  "Turn on the mini player": "Activer le mini lecteur",
  "Preferred audio language": "Langue audio préférée",
  "Preferred subtitle language": "Langue de sous-titres préférée",
  "Source default": "Par défaut de la source",
  "Movies and episodes use these languages when available. Your manual track choices take priority when resuming.":
      "Les films et épisodes utilisent ces langues si elles sont disponibles. Vos choix manuels de pistes sont prioritaires à la reprise.",
  "Playback": "Lecture",
  "Frame rate & resolution": "Fréquence d’images et résolution",
  "Video, audio, subtitles, trailers and player behaviour.":
      "Vidéo, audio, sous-titres, bandes-annonces et comportement du lecteur.",
  "Theme, tabs, favourites and how the app looks.":
      "Thème, onglets, favoris et apparence de l’application.",
  "Audio languages, subtitles and surround sound":
      "Langues audio, sous-titres et son ambiophonique",
  "Media Hub playback": "Lecture du Media Hub",
  "Default stream selection for movies and episodes":
      "Sélection du flux par défaut pour les films et épisodes",
  "Boxing": "Boxe",
  "Stream sources": "Sources du flux",
  "Up/Down: browse · OK: switch · Back: close":
      "Haut/Bas : parcourir · OK : changer · Retour : fermer",
  "Could not load stream sources.":
      "Impossible de charger les sources du flux.",
  "Could not switch stream. Try another source.":
      "Impossible de changer de flux. Essayez une autre source.",
  "Current stream": "Flux actuel",
  "Size unknown": "Taille inconnue",
  "View source URL": "Voir l’URL de la source",
  "Source URL": "URL de la source",
  "Copy URL": "Copier l’URL",
  "URL copied": "URL copiée",
  "Goals alert": "Alerte de buts",
  "Score alerts for My Teams on any screen":
      "Alertes de score de Mes équipes sur tous les écrans",
  "Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.":
      "Afficher une notification en haut à gauche lorsqu’une équipe de Mes équipes marque. Les alertes suivent les mises à jour du score et s’arrêtent quand les scores sont masqués.",
  "{team} scored!": "{team} a marqué !",
  "{first} {firstScore} – {secondScore} {second}":
      "{first} {firstScore} – {secondScore} {second}",
  'Catch-up is not available for this channel.':
      'Le rattrapage n’est pas disponible pour cette chaîne.',
  'This programme is not available in catch-up.':
      'Cette émission n’est pas disponible en rattrapage.',
  "Hide Catch-up group": "Masquer le groupe Rattrapage",
  "Removes the TV tab's Catch-up row (every channel you can replay).":
      "Retire la ligne Rattrapage de l'onglet TV (toutes les chaînes à revoir).",
  "No channels with catch-up.": "Aucune chaîne avec rattrapage.",
  "Catch-up playlists": "Playlists du rattrapage",
  "Hidden here · {n} channels": "Masquée ici · {n} chaînes",
  'Catch-up': 'Rattrapage',
  'Previous programme': 'Émission précédente',
  'Next programme': 'Émission suivante',
  'Watch from the start': 'Regarder depuis le début',
  '{time} behind live': '{time} de retard sur le direct',
  'Back to live': 'Retour au direct',
  'Catch-up {time}': 'Rattrapage {time}',
  'Now': 'Maintenant',
  "Refined finish": "Finition raffinée",
  "Glossy surfaces, reflections and blur. Uses more graphics resources.":
      "Surfaces brillantes, reflets et flou. Utilise davantage de ressources graphiques.",
  "Video HDR": "HDR vidéo",
  "Decoder HDR": "HDR décodé",
  "Unknown / not reported": "Inconnu / non indiqué",
  "{format} (stream)": "{format} (flux)",
  "{format} (decoder)": "{format} (décodeur)",
  "File size": "Taille du fichier",

  // Match-specific score alerts.
  "Remove goals alert for {league}":
      "Désactiver les alertes de buts pour {league}",
  "Goals alert for all of {league}": "Alertes de buts pour toute la {league}",
  "Notify me of every goal in this league (while VesperTV is open). Hide scores pauses alerts.":
      "M'avertir de chaque but de cette ligue (quand VesperTV est ouvert). Masquer les scores met les alertes en pause.",
  "Watch game button": "Bouton Regarder le match",
  "A reminded game offers Watch game in the player at kickoff":
      "Un match avec rappel propose Regarder le match dans le lecteur au coup d'envoi",
  "When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.":
      "Quand un match avec rappel va commencer, un bouton Regarder le match s'affiche dans le lecteur pendant 10 minutes. Appuyez sur Haut depuis la barre du lecteur pour l'atteindre, puis OK pour passer au match sur sa meilleure chaîne. Ajoutez un rappel en maintenant OK sur le match. {app} doit être ouvert. Enregistré pour ce profil.",
  "Watch game": "Regarder le match",
  // The player's Game stats option and Sports Trak's game menu (2026-12-05).
  "Game stats": "Stats du match",
  "When the next episode starts by itself":
      "Quand l'épisode suivant démarre tout seul",
  "Play the next episode": "Lancer l'épisode suivant",
  "30 seconds before the end": "30 secondes avant la fin",
  "When the episode ends": "À la fin de l'épisode",
  "Never": "Jamais",
  "{when}. On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "{when}. Sur les épisodes de séries, la carte À suivre fait un compte à rebours puis l'épisode suivant démarre tout seul. Jamais : pas de compte à rebours, l'épisode joue jusqu'à la fin.",
  "Set goals alert for this match": "Activer les alertes de buts pour ce match",
  "Remove goals alert for this match":
      "Supprimer les alertes de buts pour ce match",
  "Notify me when either team scores (while VesperTV is open). Hide scores pauses alerts.":
      "Me prévenir quand une des deux équipes marque (pendant que VesperTV est ouvert). Masquer les scores suspend les alertes.",
  "Could not save score alert.": "Impossible d’enregistrer l’alerte de score.",
  // Game reminder timing.
  "1 hour before": "1 heure avant",
  "1 day before": "1 jour avant",
  "1 week before": "1 semaine avant",
  "At game time only": "Uniquement au début du match",
  "15 minutes before": "15 minutes avant",
  "Reminder timing": "Horaire du rappel",
  "Advance reminders also notify at game time. VesperTV must be open.":
      "Les rappels anticipés préviennent aussi au début du match. VesperTV doit être ouvert.",
  "This reminder time has passed": "L’heure de ce rappel est déjà passée",
  "Choose when to be reminded (while VesperTV is open)":
      "Choisissez quand recevoir le rappel (pendant que VesperTV est ouvert)",
  "Starts in 1 hour": "Commence dans 1 heure",
  "Starts in 1 day": "Commence dans 1 jour",
  "Starts in 1 week": "Commence dans 1 semaine",
  "Schedule": "Calendrier",
  "Every game of the season, cups included":
      "Tous les matchs de la saison, coupes comprises",
  "Could not load the schedule.": "Impossible de charger le calendrier.",
  "OK: stats, watch or game menu · Hold OK: game menu · CH+/CH-: month":
      "OK : stats, regarder ou menu du match · Maintenir OK : menu du match · CH+/CH- : mois",
  "No game this day.": "Aucun match ce jour-là.",
  "Next game": "Prochain match",
  "Newest": "Nouveautés",
  'What happens when a catch-up programme ends':
      "Ce qui se passe à la fin d'un programme en rattrapage",
  'Keep playing after the programme': "Continuer après le programme",
  "Off: catch-up pauses when the programme you picked ends, so the next one doesn't start on its own; press Play to carry on. On: it keeps going like the channel did.":
      "Désactivé : le rattrapage se met en pause à la fin du programme choisi, le suivant ne démarre pas tout seul ; appuyez sur Lecture pour continuer. Activé : la lecture continue comme sur la chaîne.",
  "Channel schedule": "Programme de la chaîne",
  "▲ ▼ programmes  ·  OK to watch  ·  Back to close":
      "▲ ▼ émissions  ·  OK pour regarder  ·  Retour pour fermer",
  "On now  ·  OK to watch live": "En cours  ·  OK pour regarder en direct",
  "Catch-up  ·  OK to watch from the start":
      "Rattrapage  ·  OK pour regarder depuis le début",
  "Upcoming": "À venir",
  "Show group counts": "Afficher le nombre par groupe",
  "How many channels, movies or shows each group holds, beside its name.":
      "Le nombre de chaînes, films ou séries de chaque groupe, à côté de son nom.",
  "{m} min back": "{m} min en arrière",

  // Upcoming TV programmes
  "Starts in 5 minutes": "Commence dans 5 minutes",
  "5 minutes before and at programme time (while VesperTV is open)":
      "5 minutes avant et au début de l’émission (lorsque VesperTV est ouvert)",
  "Overlaps {title}. Your playlist has no free recording connection.":
      "Chevauche {title}. Votre playlist n’a plus de connexion libre pour enregistrer.",
  "Records the programme start to end. Manage it in Recordings.":
      "Enregistre l’émission du début à la fin. Gérez-la dans Enregistrements.",
  "Could not schedule recording. Check recording storage and try again.":
      "Impossible de programmer l’enregistrement. Vérifiez le stockage et réessayez.",
  "▲ ▼ programmes  ·  OK for options  ·  Back to close":
      "▲ ▼ émissions  ·  OK pour les options  ·  Retour pour fermer",
  "Upcoming  ·  OK to remind or record":
      "À venir  ·  OK pour un rappel ou un enregistrement",
  "Recording scheduled. Android may delay the start without exact alarm access.":
      "Enregistrement programmé. Android peut retarder le début sans autorisation d’alarme exacte.",

  // Plex media-server connector.
  "Connect Jellyfin / Emby / Plex": "Connecter Jellyfin / Emby / Plex",
  "Connect Plex": "Connecter Plex",
  "Sign in on your phone and choose a Plex server":
      "Connectez-vous sur votre téléphone et choisissez un serveur Plex",
  "Sign in with Plex on your phone, then choose a server. Your movie and TV libraries appear in the Media Hub. Files play directly, without transcoding.":
      "Connectez-vous à Plex sur votre téléphone, puis choisissez un serveur. Vos bibliothèques de films et séries apparaissent dans le Media Hub. Les fichiers sont lus directement, sans transcodage.",
  "Could not connect to Plex. Try again.":
      "Connexion à Plex impossible. Réessayez.",
  "Plex sign-in expired. Try again.": "La connexion Plex a expiré. Réessayez.",
  "Plex access was denied. Sign in again.":
      "Accès à Plex refusé. Reconnectez-vous.",
  "Could not reach this Plex server. Check that it is online and accessible from this device.":
      "Serveur Plex inaccessible. Vérifiez qu’il est en ligne et accessible depuis cet appareil.",
  "Choose a Plex server": "Choisissez un serveur Plex",
  "No Plex servers are available on this account.":
      "Aucun serveur Plex disponible sur ce compte.",
  "Sign in again": "Se reconnecter",
  "Scan the QR code or visit {url} and enter this code:":
      "Scannez le code QR ou visitez {url} et saisissez ce code :",

  // Title page row order.
  "Customize title page": "Personnaliser la fiche",
  "Choose the order of rows below title details. Saved for this viewer.":
      "Choisissez l’ordre des rangées sous les détails du titre. Enregistré pour ce profil.",

  // My Teams preferred channel.
  "Set preferred channel": "Choisir la chaîne préférée",
  "Automatic channel": "Chaîne automatique",
  "Preferred channel for {team}": "Chaîne préférée pour {team}",
  "Saved channel is unavailable": "La chaîne enregistrée est indisponible",
  "Hold OK on a team for schedule, preferred channel or unfollow · on a game to pick the channel":
      "Maintenir OK sur une équipe : calendrier, chaîne préférée ou ne plus suivre · sur un match : choisir la chaîne",

  // Sports channel country preferences.
  "Channel preferences and settings for {tab}.":
      "Préférences de chaînes et réglages de {tab}.",
  "Preferred channel countries": "Pays préférés pour les chaînes",
  "Prefer local channels while keeping other matches available":
      "Privilégier les chaînes locales tout en gardant les autres correspondances",
  "Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.":
      "Privilégiez ces pays parmi les chaînes correspondant au match. Les autres pays restent disponibles. Vos choix de chaîne pour un match ou une équipe restent prioritaires.",
  "Selected countries have equal priority. Match evidence comes before country, then video quality within each group. Saved for this viewer.":
      "Les pays sélectionnés ont la même priorité. Les indices du match passent avant le pays, puis la qualité vidéo dans chaque groupe. Enregistré pour ce profil.",
  "No country preference": "Aucune préférence de pays",
  "Keep the current automatic ranking":
      "Conserver le classement automatique actuel",
  "Canada": "Canada",
  "United States": "États-Unis",
  "United Kingdom": "Royaume-Uni",
  "Portugal": "Portugal",
  "Greece": "Grèce",
  "Ireland": "Irlande",
  "Netherlands": "Pays-Bas",
  "Belgium": "Belgique",
  "Switzerland": "Suisse",
  "Austria": "Autriche",
  "Denmark": "Danemark",
  "Sweden": "Suède",
  "Norway": "Norvège",
  "Finland": "Finlande",
  "Poland": "Pologne",
  "Czechia": "Tchéquie",
  "Slovakia": "Slovaquie",
  "Hungary": "Hongrie",
  "Romania": "Roumanie",
  "Bulgaria": "Bulgarie",
  "Croatia": "Croatie",
  "Serbia": "Serbie",
  "Slovenia": "Slovénie",
  "Bosnia and Herzegovina": "Bosnie-Herzégovine",
  "Albania": "Albanie",
  "Türkiye": "Turquie",
  "Ukraine": "Ukraine",
  "Australia": "Australie",
  "New Zealand": "Nouvelle-Zélande",
  "Brazil": "Brésil",
  "Mexico": "Mexique",
  "Argentina": "Argentine",
  "Cyprus": "Chypre",
  "Estonia": "Estonie",
  "Latvia": "Lettonie",
  "Lithuania": "Lituanie",
  "Luxembourg": "Luxembourg",
  "Malta": "Malte",
  "Iceland": "Islande",
  // Sports preferred playlist.
  "Preferred playlist": "Playlist préférée",
  "Try matching channels from this playlist first":
      "Essayer les chaînes correspondantes de cette playlist en premier",
  "Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.":
      "Parmi les correspondances comparables, privilégiez cette playlist, puis vos pays préférés, puis la qualité vidéo. Vos choix de chaîne pour un match ou une équipe restent prioritaires. Les autres playlists restent disponibles.",
  "Your preferred playlist is unavailable or disabled. Other matching playlists will be used.":
      "Votre playlist préférée est indisponible ou désactivée. Les autres playlists correspondantes seront utilisées.",
  "No playlist preference": "Aucune préférence de playlist",
  "Disabled": "Désactivée",
  "No playlists yet": "Aucune playlist pour le moment",
  "Selected countries have equal priority. Match evidence comes first, then preferred playlist, country and video quality. Saved for this viewer.":
      "Les pays sélectionnés ont la même priorité. Les preuves du match passent en premier, puis la playlist préférée, le pays et la qualité vidéo. Enregistré pour ce profil.",
  "Rank countries equally": "Donner la même priorité à tous les pays",
  // Hide empty sports leagues.
  "Hide leagues with no games": "Masquer les ligues sans match",
  "Show only leagues with games on the selected day":
      "Afficher seulement les ligues avec des matchs le jour sélectionné",
  "Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.":
      "Suit le jour sélectionné dans Sports Trak. Les ligues restent visibles pendant le chargement ou si les horaires sont indisponibles. Vos ligues et leur ordre sont conservés dans Modifier les ligues. Enregistré pour ce profil.",
  // Updater storage and download checks.
  "Free about {mb} MB and try again.": "Libérez environ {mb} Mo et réessayez.",
  "Could not check free storage. Restart VesperTV and try again.":
      "Impossible de vérifier l’espace libre. Redémarrez VesperTV et réessayez.",
  "Could not check the update size. Check for updates and try again.":
      "Impossible de vérifier la taille de la mise à jour. Recherchez les mises à jour et réessayez.",
  "Download failed. Please try again.":
      "Le téléchargement a échoué. Veuillez réessayer.",
  // IPTV cast portraits.
  "Metadata provided by TMDB.": "Métadonnées fournies par TMDB.",
  "No matching title found in your playlists.":
      "Aucun titre correspondant trouvé dans vos playlists.",
  "Skip intro": "Passer l'intro",
  "Skip recap": "Passer le résumé",
  "Skip credits": "Passer le générique",
  "Skip intro and credits button": "Bouton pour passer l'intro et le générique",
  "Skip intros and credits on TV show episodes":
      "Passer l'intro et le générique des épisodes",
  "On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show's IMDb id, season and episode number, nothing else.":
      "Sur les épisodes de séries, un bouton passe l'intro, le résumé et le générique (ou lance l'épisode suivant). Appuyez sur OK quand il s'affiche. Les temps viennent d'IntroDB (introdb.app), une base communautaire gratuite : on lui envoie seulement l'identifiant IMDb de la série, la saison et le numéro d'épisode.",
  "Betting odds": "Cotes de paris",
  "Show betting odds": "Afficher les cotes",
  "The line and over/under on game cards, more in the game stats":
      "La ligne et le total (over/under) sur les cartes de match, plus de détails dans les stats",
  "Show the line and over/under on games":
      "Afficher la ligne et le total des matchs",
  "Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.":
      "Les cotes arrivent avec les scores (un seul bookmaker, surtout les ligues nord-américaines) et s'affichent avant et pendant un match. Affichage seulement : {app} ne prend aucun pari et ne renvoie vers aucun bookmaker. Enregistré pour ce profil.",
  "Moneyline": "Vainqueur",
  "Spread": "Écart",
  "Over": "Plus",
  "Under": "Moins",
  "Draw": "Nul",
  "Favourite": "Favori",
  "Total": "Total",
  "Betting odds · {book}": "Cotes · {book}",
  "Playlist editor": "Éditeur de playlist",
  "Rename, hide copies, fallbacks and stream test, from your phone or PC":
      "Renommer, masquer les copies, chaînes de secours et test des flux, depuis votre téléphone ou PC",
  "Rename, change logos, hide copies and dead streams, set fallback channels and clean up the guide, from your phone or PC. Your provider's playlist is never changed: edits are kept on this device and run again on every content update.":
      "Renommez des chaînes, changez les logos, masquez les copies et les flux morts, choisissez des chaînes de secours et allégez le guide, depuis votre téléphone ou PC. La playlist de votre fournisseur n'est jamais modifiée : les changements restent sur cet appareil et s'appliquent à chaque mise à jour du contenu.",
  "Could not open the editor: {e}": "Impossible d'ouvrir l'éditeur : {e}",
  "Phone: scan the code.": "Téléphone : scannez le code.",
  "PC: open this address in a browser":
      "PC : ouvrez cette adresse dans un navigateur",
  "and enter the code": "et entrez le code",
  "Same Wi-Fi or network as this device. The editor closes when you leave this screen.":
      "Même Wi-Fi ou réseau que cet appareil. L'éditeur se ferme quand vous quittez cet écran.",
  "Open in browser": "Ouvrir dans le navigateur",
  "Saved from your phone or PC: {name}":
      "Enregistré depuis votre téléphone ou PC : {name}",
  "Stream test {done}/{total}: {name}": "Test des flux {done}/{total} : {name}",
  "Stream test: {done}/{total} tested.":
      "Test des flux : {done}/{total} testés.",
  "Switch to another copy when a channel fails":
      "Passer à une autre copie quand une chaîne échoue",
  "If a channel doesn't start or keeps dropping, play its next copy (FHD, then HD…) or your fallback channels, without an error screen.":
      "Si une chaîne ne démarre pas ou coupe sans cesse, sa copie suivante (FHD, puis HD…) ou vos chaînes de secours sont lues, sans écran d'erreur.",
  "Hide lower-quality copies": "Masquer les copies de moindre qualité",
  "Only the best copy of each channel is listed; the others stay as automatic fallbacks.":
      "Seule la meilleure copie de chaque chaîne est listée ; les autres restent en secours automatique.",
  "Hide separator rows": "Masquer les lignes de séparation",
  "Rows like ##### SPORTS #####": "Lignes comme ##### SPORTS #####",
  "{n} channels hidden by the editor": "{n} chaînes masquées par l'éditeur",
  "Rename channel": "Renommer la chaîne",
  "Channel name": "Nom de la chaîne",
  "Rename…": "Renommer…",
  "Use the provider's name": "Utiliser le nom du fournisseur",
  "Previous month": "Mois précédent",
  "Next month": "Mois suivant",
  "Pause": "Pause",
  "No guide information": "Pas d'information de guide",
  "Playing {name}": "Lecture : {name}",
  "Up": "Haut",
  "Down": "Bas",
  "Recently added": "Ajoutées récemment",
  "Recently added channels": "Chaînes ajoutées récemment",
  "Adds a TV tab group with the channels your playlists added in the last 14 days.":
      "Ajoute un groupe à l'onglet TV avec les chaînes ajoutées par vos playlists ces 14 derniers jours.",
  "No channels added in the last 14 days.":
      "Aucune chaîne ajoutée ces 14 derniers jours.",
  "Live buffer": "Tampon du direct",
  "Buffer": "Tampon",
  "Gradual": "Progressif",
  "Hide short dropouts on live channels":
      "Masque les courtes coupures sur les chaînes en direct",
  "Small (1.5 seconds)": "Petit (1,5 seconde)",
  "Gradual (starts fast, builds up)": "Progressif (démarre vite, se constitue)",
  "building at 96 % speed": "constitution à 96 % de la vitesse",
  "4 seconds": "4 secondes",
  "8 seconds": "8 secondes",
  "12 seconds": "12 secondes",
  "{size}. Live channels store this much before playing, so short dropouts from the server don't show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.":
      "{size}. Les chaînes en direct mettent cette durée en réserve avant de jouer, pour que les courtes coupures du serveur ne se voient pas. Plus grand masque des coupures plus longues, mais les chaînes démarrent plus tard et jouent avec ce retard sur le direct. S'applique à la prochaine chaîne.",
  "Seasons": "Saisons",
  "Playlist editor (Test flight)": "Éditeur de playlist (Test flight)",
  "Add screen": "Ajouter un écran",
  "Enlarge screen": "Agrandir l'écran",
  "Equal screens": "Écrans égaux",
  "Exit full screen": "Quitter le plein écran",
  "Remove screen": "Retirer l'écran",
  "= audio follows the selected screen · OK for options · hold OK to enlarge":
      "= le son suit l'écran choisi · OK pour les options · maintenir OK pour agrandir",
  "Search and add": "Rechercher et ajouter",
  "Hide league names": "Masquer les noms des ligues",
  "Show league names": "Afficher les noms des ligues",
  "Check up to 4 live games, then choose Open Multiview":
      "Cochez jusqu'à 4 matchs en direct, puis choisissez Ouvrir le Multiview",
  "Only live games can be added":
      "Seuls les matchs en direct peuvent être ajoutés",
  "Multiview shows up to 4 screens": "Le Multiview affiche jusqu'à 4 écrans",
  "Check at least one live game": "Cochez au moins un match en direct",
  "Open Multiview ({n})": "Ouvrir le Multiview ({n})",
  "Play in Multiview": "Regarder en Multiview",
  "Check other live games to watch together":
      "Cochez d'autres matchs en direct à regarder ensemble",
  "{n} sources": "{n} sources",
  "Not listed yet": "Pas encore répertorié",
  "The newest episode may not be in the catalog yet. Press Play to ask your sources.":
      "Le dernier épisode n'est peut-être pas encore au catalogue. Appuyez sur Lecture pour interroger vos sources.",
  "The channel stopped. Still trying to reconnect...":
      "La chaîne s'est arrêtée. Nouvelle tentative de connexion…",
  "Software video": "Vidéo logicielle",
  "Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.":
      "Activez si les chaînes ou les films restent noirs alors que le son ou le flux joue. Affiche la vidéo sans passer par la carte graphique. Utilise plus le processeur en 4K. S'applique à la prochaine vidéo.",
  "For PCs where video stays black": "Pour les PC où la vidéo reste noire",

  // Cloud sync settings.
  "Sync": "Synchronisation",
  "Keep your setup and watch progress together across devices":
      "Retrouvez votre configuration et votre progression sur tous vos appareils",
  "Keep your setup and watch progress together across devices. No account needed.":
      "Retrouvez votre configuration et votre progression sur tous vos appareils. Aucun compte nécessaire.",
  "Restart now": "Redémarrer maintenant",
  "Your playlists and sources from your other devices are ready. Restart VesperTV to load them.":
      "Vos playlists et sources de vos autres appareils sont prêtes. Redémarrez VesperTV pour les charger.",
  "Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.":
      "Certains changements apparaissent après le redémarrage de VesperTV. Les photos de profil restent sur chaque appareil. Les playlists importées depuis un fichier (clé USB, carte SD ou dossier) ne sont pas synchronisées : importez le fichier sur chaque appareil. Les playlists ajoutées avec un lien ou un compte Xtream se synchronisent normalement.",
  "The sync code was reset on another device. Link this device again.":
      "Le code de synchronisation a été réinitialisé sur un autre appareil. Associez à nouveau cet appareil.",
  "Not synced yet": "Pas encore synchronisé",
  "Last sync: {time}": "Dernière synchronisation : {time}",
  "Sync now": "Synchroniser maintenant",
  "Link a device": "Associer un appareil",
  "Show recovery code": "Afficher le code de récupération",
  "Reset sync code": "Réinitialiser le code de synchronisation",

  "Stop syncing on this device": "Arrêter la synchronisation sur cet appareil",
  "Your data stays on this device. Other devices keep syncing.":
      "Vos données restent sur cet appareil. Les autres appareils continuent la synchronisation.",
  "Set up sync": "Configurer la synchronisation",
  "I have a code": "J’ai un code",
  "Recovery code": "Code de récupération",
  "Save this code. It's the only way back in if you lose all your devices. We can't recover it.":
      "Conservez ce code. C’est le seul moyen de retrouver vos données si vous perdez tous vos appareils. Nous ne pouvons pas le récupérer.",
  "On the other device, open Settings > Backup & devices > Sync > I have a code.":
      "Sur l’autre appareil, ouvrez Paramètres > Sauvegarde et appareils > Synchronisation > J’ai un code.",
  "Expires in {time}": "Expire dans {time}",
  "I saved my recovery code": "J’ai conservé mon code de récupération",
  "Enter your 26-character recovery code":
      "Saisissez votre code de récupération de 26 caractères",
  "Enter the 16-digit link code shown on the other device":
      "Saisissez le code d’association de 16 chiffres affiché sur l’autre appareil",
  "Use a link code": "Utiliser un code d’association",
  "Use a recovery code": "Utiliser un code de récupération",
  "Link code": "Code d’association",
  "Join sync": "Rejoindre la synchronisation",

  // Sync device limit and reset.
  "This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.":
      "Cette synchronisation compte déjà {max} appareils. Arrêtez la synchronisation sur l’un d’eux, puis réessayez. Un appareil inutilisé pendant 30 jours libère sa place automatiquement.",
  "Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.":
      "La réinitialisation du code de synchronisation supprime toutes vos données chiffrées du serveur. Tous les autres appareils cessent la synchronisation et doivent être réassociés avec un nouveau code. Conservez le nouveau code de récupération.",
  "This code works for one device, once. Create a new code to link another device.":
      "Ce code fonctionne une seule fois, pour un seul appareil. Créez un nouveau code pour associer un autre appareil.",
  "Sync a phone? Scan the QR code":
      "Synchroniser un téléphone ? Scannez le code QR",
  "This device already syncs. To link it with the scanned code, stop syncing here first.":
      "Cet appareil est déjà synchronisé. Pour l'associer avec le code scanné, arrêtez d'abord la synchronisation ici.",
  "Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.":
      "Rejoindre la synchronisation de l'appareil qui a affiché ce code ? Ensuite, les deux gardent les mêmes playlists, favoris et réglages.",
  "Guide transparency": "Transparence du guide",
  "{percent}%": "{percent} %",
  "0% is solid; 100% is clear.": "0 % est opaque ; 100 % est transparent.",

  // Collapsible league bank sports.
  "Football 🏈": "Football 🏈",
  "Football ⚽": "Football ⚽",
  "Hockey 🏒": "Hockey 🏒",
  "Basketball 🏀": "Basketball 🏀",
  "Baseball ⚾": "Baseball ⚾",
  "Golf ⛳": "Golf ⛳",
  "Fighting 🥊": "Combat 🥊",
  "Motorsport 🏎️": "Sports mécaniques 🏎️",
  "Tennis 🎾": "Tennis 🎾",
  "Rugby 🏉": "Rugby 🏉",
  "Cricket 🏏": "Cricket 🏏",
  "Darts 🎯": "Fléchettes 🎯",
  "Volleyball 🏐": "Volley-ball 🏐",
  "Australian football 🏉": "Football australien 🏉",
  "Hide Live TV": "Masquer la télé en direct",
  "Removes the Live TV tab.": "Retire l'onglet Télé en direct.",
  "Hide Sports Trak": "Masquer Sports Trak",
  "Removes Sports Trak from navigation and turns off Sports Mode.":
      "Retire Sports Trak de la navigation et désactive le mode Sports.",
  "Choose which tabs to show.": "Choisissez les onglets à afficher.",

  // Native outside-app overlay capability test.
  "Alerts over other apps (beta)":
      "Alertes par-dessus les autres applis (bêta)",
  "Checking overlay access…": "Vérification de l’accès à la superposition…",
  "Overlay access granted": "Superposition autorisée",
  "Open settings to allow overlays":
      "Ouvrir les paramètres pour autoriser la superposition",
  "Overlay access not available": "Superposition indisponible",
  "Open overlay settings": "Ouvrir les paramètres de superposition",
  "Allow VesperTV to display over other apps, then return here.":
      "Autorisez VesperTV à s’afficher par-dessus les autres applis, puis revenez ici.",
  "Test popup over other apps":
      "Tester la fenêtre par-dessus les autres applis",
  "Overlay test running. Switch to another app.":
      "Test en cours. Passez à une autre appli.",
  "Waits 10 seconds, shows a test card for 6 seconds, then stops.":
      "Attend 10 secondes, affiche une carte de test pendant 6 secondes, puis s’arrête.",
  "Test popup in 10 seconds. Switch to another app.":
      "Fenêtre de test dans 10 secondes. Passez à une autre appli.",
  "The overlay test could not start. Check overlay access and try again.":
      "Le test n’a pas pu démarrer. Vérifiez l’autorisation de superposition et réessayez.",
  "Test finished. Check whether the popup appeared in the other app.":
      "Test terminé. Vérifiez si la fenêtre est apparue dans l’autre appli.",
  "Overlay test cancelled.": "Test de superposition annulé.",
  "The overlay test could not run on this device.":
      "Le test de superposition n’a pas pu fonctionner sur cet appareil.",
  "VesperTV overlay test": "Test de superposition VesperTV",
  "This test closes after 6 seconds.": "Ce test se ferme après 6 secondes.",
  "Overlay tests": "Tests de superposition",
  "No delay": "Aucun décalage",
  "{value} · sound later": "{value} · son plus tard",
  "{value} · sound earlier": "{value} · son plus tôt",
  "Audio sync": "Synchro audio",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. OK when it matches.":
      "Le son est en avance sur l’image ? Appuyez sur Droite. En retard ? Appuyez sur Gauche. OK quand c’est synchro.",
  "Reset": "Réinitialiser",
  "Audio delay": "Décalage audio",
  "For sound that is ahead of or behind the picture. Also in the player: Audio sync.":
      "Pour un son en avance ou en retard sur l’image. Aussi dans le lecteur : Synchro audio.",

  // Android phone sports notifications.
  "Phone notifications": "Notifications du téléphone",
  "Game reminders": "Rappels de matchs",
  "Goal alerts": "Alertes de buts",
  "Following games": "Suivi des matchs",
  "Following goals: {game}": "Suivi des buts : {game}",
  "Starting now": "Commence maintenant",
  "Stop": "Arrêter",
  "Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.":
      "Recevez sur ce téléphone les rappels de matchs et les buts auxquels vous êtes abonné, même quand l’application est fermée. Enregistré pour ce profil.",
  "Game reminders and goal alerts while the app is closed":
      "Rappels de matchs et alertes de buts quand l’application est fermée",
  "{home} vs {away}": "{home} contre {away}",
  "Channels list": "Liste des chaînes",
  "Stream info": "Infos du flux",
  "TV add-on": "Add-on TV",
  "TV add-on lists a source of live channels under Media Hub > Live TV (on by itself for TV-type add-ons).":
      "Add-on TV range une source de chaînes en direct dans Media Hub > TV en direct (activé d'office pour les add-ons de type TV).",
  "No live channels. In Media Hub sources, turn on TV add-on for a source of live channels.":
      "Aucune chaîne en direct. Dans les sources Media Hub, activez Add-on TV pour une source de chaînes en direct.",
  "◀ Catch-up": "◀ Rattrapage",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. Hold to go faster. OK when it matches.":
      "Le son est en avance sur l’image ? Appuyez sur Droite. En retard ? Appuyez sur Gauche. Maintenez pour aller plus vite. OK quand c’est synchro.",
  // Subtitle sync (player, per title).
  "Subtitle sync": "Synchro sous-titres",
  "{value} · subtitles later": "{value} · sous-titres plus tard",
  "{value} · subtitles earlier": "{value} · sous-titres plus tôt",
  "Subtitles too early? Press Right. Too late? Press Left. Hold to go faster. OK when they match.":
      "Les sous-titres sont en avance ? Appuyez sur Droite. En retard ? Appuyez sur Gauche. Maintenez pour aller plus vite. OK quand c’est synchro.",
  "Saved for this channel.": "Enregistré pour cette chaîne.",
  "Saved for this title.": "Enregistré pour ce titre.",
  "Saved for every episode of this show.":
      "Enregistré pour tous les épisodes de cette série.",
  "This removes it for every profile on this device. To hide it for this profile only, turn off Enabled instead.":
      "Cela la retire pour tous les profils de cet appareil. Pour la masquer seulement sur ce profil, désactivez plutôt Activée.",
  "Enabled and Show under Other are your own for each profile; sources are shared on this device.":
      "Activée et Afficher sous Autre sont propres à chaque profil ; les sources sont partagées sur cet appareil.",
  "Downloading playlist... {mb} MB": "Téléchargement de la liste… {mb} Mo",
  "The server stopped sending the playlist after {mb} MB. Try again later.":
      "Le serveur a cessé d'envoyer la liste après {mb} Mo. Réessayez plus tard.",
  "The server did not answer within {s} seconds.":
      "Le serveur n'a pas répondu en {s} secondes.",
  "The server closed the connection without answering.":
      "Le serveur a fermé la connexion sans répondre.",
  "This is a VesperTV backup.": "C'est une sauvegarde VesperTV.",
  "Only add its Media Hub sources": "Ajouter seulement ses sources Media Hub",
  "Add M3U playlists, Media Hub sources or a backup from USB or external storage":
      "Ajouter des listes M3U, des sources Media Hub ou une sauvegarde depuis une clé USB ou un stockage externe",
  "This device has no file picker. Copy the backup onto a USB drive and open it in Import from storage.":
      "Cet appareil n'a pas de sélecteur de fichiers. Copiez la sauvegarde sur une clé USB et ouvrez-la dans Importer depuis un stockage.",
  "Preparing {name} for faster starts. This happens once... {p}%":
      "Préparation de {name} pour des démarrages plus rapides. Une seule fois... {p} %",
  "Goal disallowed after review": "But refusé après révision",
  "Score overturned after review": "Score annulé après révision",
  // Vesper AI
  "I did not hear anything.": "Je n'ai rien entendu.",
  "Listening stopped because another screen opened. Press Talk to try again, or type instead.":
      "L'écoute s'est arrêtée parce qu'un autre écran s'est ouvert. Appuyez sur Parler pour réessayer, ou écrivez.",
  "I did not understand \"{text}\". Try \"play TSN 1\", \"what's on\" or \"open the movies\". Add your own AI in Settings > Vesper AI for anything else.":
      "Je n'ai pas compris « {text} ». Essayez « mets TSN 1 », « qu'est-ce qui joue » ou « ouvre les films ». Ajoutez votre propre IA dans Paramètres > Vesper AI pour tout le reste.",
  "Opened {title}": "{title} ouvert",
  "Playing {title}": "Lecture de {title}",
  "Playing {game} on {title}": "{game} sur {title}",
  "Playing": "Lecture",
  "Stopped": "Arrêté",
  "Nothing is playing.": "Rien ne joue.",
  "now: {title}": "maintenant : {title}",
  "next: {title} at {time}": "ensuite : {title} à {time}",
  "No guide for {title}.": "Pas de guide pour {title}.",
  "That is not in the guide.": "Ce n'est pas dans le guide.",
  "No favourites yet.": "Pas encore de favoris.",
  "Added {title} to Favourites": "{title} ajouté aux favoris",
  "Removed {title} from Favourites": "{title} retiré des favoris",
  "Nothing watched yet.": "Rien de regardé pour l'instant.",
  "No games today.": "Aucun match aujourd'hui.",
  "today": "aujourd'hui",
  "tomorrow": "demain",
  "yesterday": "hier",
  "I could not find \"{title}\" in your playlists.":
      "Je n'ai pas trouvé « {title} » dans vos listes.",
  "I could not find \"{title}\" in Media Hub.":
      "Je n'ai pas trouvé « {title} » dans Media Hub.",
  "No channel shows a {title} game today.":
      "Aucune chaîne ne présente un match de {title} aujourd'hui.",
  "I could not find the channel \"{title}\".":
      "Je n'ai pas trouvé la chaîne « {title} ».",
  "That section is hidden.": "Cette section est masquée.",
  "This channel cannot be rewound.": "Cette chaîne ne peut pas être reculée.",
  "Not available on Windows yet.": "Pas encore offert sur Windows.",
  "No next episode.": "Pas d'épisode suivant.",
  "No previous episode.": "Pas d'épisode précédent.",
  "No subtitles in this file.": "Pas de sous-titres dans ce fichier.",
  "This stream has no audio tracks to choose from.":
      "Ce flux n'a pas de pistes audio à choisir.",
  "That language is not in this stream.":
      "Cette langue n'est pas dans ce flux.",
  "This channel has no closed captions.":
      "Cette chaîne n'a pas de sous-titres codés.",
  "No subtitles in that language.": "Pas de sous-titres dans cette langue.",
  "That did not work.": "Ça n'a pas fonctionné.",
  "Talk from my phone": "Parler depuis mon téléphone",
  "Scan with your phone. Works on any network, and the page has its own microphone button.":
      "Scannez avec votre téléphone. Fonctionne sur n'importe quel réseau, et la page a son propre bouton micro.",
  "Scan with your phone on the same Wi-Fi as this TV, then type or tap the microphone on your phone's keyboard.":
      "Scannez avec votre téléphone sur le même Wi-Fi que cette télé, puis tapez ou touchez le micro du clavier.",
  "This TV is not on a Wi-Fi or wired network.":
      "Cette télé n'est pas sur un réseau Wi-Fi ou filaire.",
  "Same Wi-Fi instead": "Plutôt le même Wi-Fi",
  "Phone not on this Wi-Fi?": "Téléphone pas sur ce Wi-Fi?",
  "AI app": "App d'IA",
  "VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.":
      "VesperTV n'a pas accès au micro. Autorisez-le dans Paramètres Android > Applications > VesperTV, ou tapez plutôt.",
  "Voice needs the internet.": "La voix a besoin d'Internet.",
  "The microphone is busy. Try again.": "Le micro est occupé. Réessayez.",
  "Voice is not available on this device. Type, or talk from your phone.":
      "La voix n'est pas offerte sur cet appareil. Tapez, ou parlez depuis votre téléphone.",
  "Press Talk and say what you want to watch.":
      "Appuyez sur Parler et dites ce que vous voulez regarder.",
  "Type what you want, or talk from your phone.":
      "Tapez ce que vous voulez, ou parlez depuis votre téléphone.",
  "Listening...": "J'écoute...",
  "Thinking...": "Je réfléchis...",
  "Built-in commands": "Commandes intégrées",
  "Or type here": "Ou tapez ici",
  "Talk": "Parler",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\".":
      "Essayez : « mets TSN 1 », « qu'est-ce qui joue », « pause », « recule de 30 secondes », « ouvre les films », « mets le match du Canadien ».",
  "Learned: {key}": "Appris : {key}",
  "Vesper uses its built-in commands only.":
      "Vesper n'utilise que ses commandes intégrées.",
  "Saved. Add the model name (and the key for OpenAI).":
      "Enregistré. Ajoutez le nom du modèle (et la clé pour OpenAI).",
  "Saved. Add your key to use it.":
      "Enregistré. Ajoutez votre clé pour l'utiliser.",
  "Saved — it answered: {text}": "Enregistré — réponse : {text}",
  "Your AI key": "Votre clé d'IA",
  "Tell VesperTV what you want: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"put on the Habs game\". Everyday commands work without any AI. Add your own AI below for anything else (\"make me a movie night list\", \"hide every Turkish group\"), or link the AI app you already use.":
      "Dites à VesperTV ce que vous voulez : « mets TSN 1 », « qu'est-ce qui joue », « pause », « recule de 30 secondes », « mets le match du Canadien ». Les commandes de tous les jours fonctionnent sans IA. Ajoutez votre propre IA ci-dessous pour tout le reste (« fais-moi une liste de films pour vendredi », « masque tous les groupes turcs »), ou reliez l'app d'IA que vous utilisez déjà.",
  "Talk to Vesper now": "Parler à Vesper",
  "Opens the Vesper panel": "Ouvre le panneau Vesper",
  "Voice": "Voix",
  "Remote voice button opens Vesper":
      "Le bouton vocal de la télécommande ouvre Vesper",
  "The microphone / search button of your remote, while VesperTV is open. Off: it opens the device's own assistant.":
      "Le bouton micro / recherche de votre télécommande, quand VesperTV est ouvert. Désactivé : il ouvre l'assistant de l'appareil.",
  "Press your remote's button now...":
      "Appuyez maintenant sur le bouton de la télécommande...",
  "Teach it your remote's button": "Lui apprendre le bouton de la télécommande",
  "For a remote whose button is not found by itself":
      "Pour une télécommande dont le bouton n'est pas reconnu tout seul",
  "Forget the learned button": "Oublier le bouton appris",
  "If nothing happens, your TV keeps that button for its own assistant (Fire TV always does). Use Talk to Vesper, the mic in Search, or your phone.":
      "Si rien ne se passe, votre télé garde ce bouton pour son propre assistant (Fire TV le fait toujours). Utilisez Parler à Vesper, le micro de la Recherche ou votre téléphone.",
  "Read replies aloud": "Lire les réponses à voix haute",
  "A QR code for your phone: type or speak there":
      "Un code QR pour votre téléphone : tapez ou parlez-y",
  "Make Vesper the TV's assistant (advanced)":
      "Faire de Vesper l'assistant de la télé (avancé)",
  "On some Android TV boxes the remote's assistant button can open Vesper even outside VesperTV. From a computer with ADB connected to the box, run:":
      "Sur certains boîtiers Android TV, le bouton assistant de la télécommande peut ouvrir Vesper même hors de VesperTV. Depuis un ordinateur avec ADB connecté au boîtier, lancez :",
  "To undo it, pick your assistant again in the TV's settings (Apps > Default apps > Assistant), or run: adb shell settings delete secure assistant. Google TV and Fire TV may ignore it.":
      "Pour annuler, choisissez de nouveau votre assistant dans les paramètres de la télé (Applications > Applications par défaut > Assistant), ou lancez : adb shell settings delete secure assistant. Google TV et Fire TV peuvent l'ignorer.",
  "Your AI": "Votre IA",
  "Bring your own AI key: VesperTV sends what you say and what it finds in your playlists straight to that AI, never through us. You pay the AI service for what you use.":
      "Apportez votre propre clé d'IA : VesperTV envoie ce que vous dites et ce qu'il trouve dans vos listes directement à cette IA, jamais par nous. Vous payez le service d'IA pour ce que vous utilisez.",
  "OpenAI-compatible": "Compatible OpenAI",
  "Key from console.anthropic.com. Models: {list}.":
      "Clé sur console.anthropic.com. Modèles : {list}.",
  "Key from aistudio.google.com.": "Clé sur aistudio.google.com.",
  "OpenAI, or any service with the same API (OpenRouter, Groq, Mistral, a local Ollama or LM Studio): its address, model name and key.":
      "OpenAI, ou tout service avec la même API (OpenRouter, Groq, Mistral, un Ollama ou LM Studio local) : son adresse, le nom du modèle et la clé.",
  "Model": "Modèle",
  "Default: {model}": "Par défaut : {model}",
  "API key": "Clé d'API",
  "Address": "Adresse",
  "Save and test": "Enregistrer et tester",
  "Key from phone": "Clé depuis le téléphone",
  "AI apps": "Apps d'IA",
  "Use VesperTV from the AI app you already have (Claude, ChatGPT or any app with MCP connectors), on your phone or computer, by voice or text, with your own subscription. Plays and changes are confirmed on the TV.":
      "Utilisez VesperTV depuis l'app d'IA que vous avez déjà (Claude, ChatGPT ou toute app avec des connecteurs MCP), sur votre téléphone ou ordinateur, à la voix ou par écrit, avec votre propre abonnement. Les lectures et changements sont confirmés sur la télé.",
  "Let AI apps control VesperTV": "Laisser les apps d'IA contrôler VesperTV",
  "Requests pass through the VesperTV relay to this TV while the app is open. The relay keeps nothing.":
      "Les requêtes passent par le relais VesperTV jusqu'à cette télé quand l'app est ouverte. Le relais ne garde rien.",
  "Scan with your phone to copy this connector address, then add it in your AI app:":
      "Scannez avec votre téléphone pour copier cette adresse de connecteur, puis ajoutez-la dans votre app d'IA :",
  "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (developer mode, no authentication).":
      "Claude : Paramètres > Connecteurs > Ajouter un connecteur personnalisé. ChatGPT : Paramètres > Connecteurs > Créer (mode développeur, sans authentification).",
  "Connecting to the relay...": "Connexion au relais...",
  "Connected to the relay": "Connecté au relais",
  "Keep this address private: anyone with it can control VesperTV while it is open.":
      "Gardez cette adresse privée : quiconque l'a peut contrôler VesperTV quand il est ouvert.",
  "Ask on the TV first": "Demander d'abord sur la télé",
  "Playing, hiding, changing settings or clearing history from an AI app waits for OK on the TV.":
      "Une lecture, un masquage, un changement de réglage ou un effacement d'historique demandé par une app d'IA attend OK sur la télé.",
  "Reset the address": "Réinitialiser l'adresse",
  "The old address stops working; add the new one":
      "L'ancienne adresse cesse de fonctionner; ajoutez la nouvelle",
  "Recent requests": "Requêtes récentes",
  "Talk to VesperTV with your remote's microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.":
      "Parlez à VesperTV avec le micro de la télécommande, votre téléphone ou en tapant. Apportez votre propre IA pour aller plus loin, ou reliez l'app d'IA que vous utilisez déjà.",
  "Voice, your own AI, AI apps": "Voix, votre IA, apps d'IA",
  "An AI app wants to play {title}.": "Une app d'IA veut lire {title}.",
  "An AI app wants to open {title}.": "Une app d'IA veut ouvrir {title}.",
  "An AI app wants to hide {count} groups ({words}).":
      "Une app d'IA veut masquer {count} groupes ({words}).",
  "An AI app wants to delete your group {group}.":
      "Une app d'IA veut supprimer votre groupe {group}.",
  "An AI app wants to show {count} groups ({words}).":
      "Une app d'IA veut afficher {count} groupes ({words}).",
  "An AI app wants {game} to play on {channel} in {tab}.":
      "Une app d'IA veut que {game} joue sur {channel} dans {tab}.",
  "An AI app wants to set the channels of {count} games in {tab}.":
      "Une app d'IA veut choisir la chaîne de {count} matchs dans {tab}.",
  "An AI app wants to switch to the profile {name}.":
      "Une app d'IA veut passer au profil {name}.",
  "An AI app wants to create the kids profile {name}.":
      "Une app d'IA veut créer le profil enfant {name}.",
  "An AI app wants to create the profile {name}.":
      "Une app d'IA veut créer le profil {name}.",
  "An AI app wants to rename the profile {name} to {new}.":
      "Une app d'IA veut renommer le profil {name} en {new}.",
  "Delete the profile {name}? Its favourites and history are deleted too.":
      "Supprimer le profil {name} ? Ses favoris et son historique seront aussi supprimés.",
  "An AI app wants to let {name} see {count} groups ({words}).":
      "Une app d'IA veut permettre à {name} de voir {count} groupes ({words}).",
  "An AI app wants to block {count} groups ({words}) for {name}.":
      "Une app d'IA veut bloquer {count} groupes ({words}) pour {name}.",
  "An AI app wants to change the parental PIN.":
      "Une app d'IA veut changer le NIP parental.",
  "An AI app wants to edit your playlist: {what}.":
      "Une app d'IA veut modifier votre playlist : {what}.",
  "An AI app wants to undo its playlist change: {what}.":
      "Une app d'IA veut annuler sa modification de playlist : {what}.",
  "{n} channels hidden": "{n} chaînes masquées",
  "{n} channels shown again": "{n} chaînes réaffichées",
  "{n} channels renamed": "{n} chaînes renommées",
  "fallback channels changed": "chaînes de secours modifiées",
  "rules changed": "règles modifiées",
  "settings changed": "réglages modifiés",
  "Nothing found.": "Rien trouvé.",
  "No channel in your playlists carries {game}.":
      "Aucune chaîne de vos playlists ne diffuse {game}.",
  "Main guide": "Guide principal",
  "Extra guide {number}": "Guide supplémentaire {number}",
  "Use EPG logo": "Utiliser le logo EPG",
  "Use provider logo": "Utiliser le logo du fournisseur",
  "All guide sources": "Toutes les sources du guide",
  "No EPG logo": "Aucun logo EPG",
  "Logo selected. Save changes to apply it.":
      "Logo sélectionné. Enregistrez les modifications pour l’appliquer.",
  "Provider logo selected. Save changes to apply it.":
      "Logo du fournisseur sélectionné. Enregistrez les modifications pour l’appliquer.",
  "The viewer changed. Reopen the playlist editor.":
      "Le profil a changé. Rouvrez l’éditeur de playlist.",
  "Logo URLs must be HTTP(S) links of at most 1000 characters.":
      "Les URL des logos doivent être des liens HTTP(S) de 1000 caractères maximum.",
  "Guide sources": "Sources du guide",
  "Guide and logo": "Guide et logo",
  "Using the channel's default guide match.":
      "Correspondance automatique du guide de la chaîne.",
  "The TV is loading the guide. Search again when it finishes.":
      "Le téléviseur charge le guide. Relancez la recherche une fois terminé.",
  "No matching guide channels. Try fewer words or Update EPG Now.":
      "Aucune chaîne correspondante. Essayez moins de mots ou Mettre à jour l’EPG maintenant.",
  "Decoder": "Décodeur",
  "Software": "Logiciel",
  "Hardware ({api})": "Matériel ({api})",
  "Stream details from a button in the player bar":
      "Détails du flux depuis un bouton de la barre du lecteur",
  "Adds a Data pool button to the player bar (or press I) that opens a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.":
      "Ajoute un bouton Data pool à la barre du lecteur (ou appuyez sur I) qui ouvre une carte avec les détails du flux : résolution, fréquence d'images, codecs, débit, variantes de qualité, pistes audio, mémoire tampon, HDR et décodeur.",
  "Arrows or a click swap · Esc to finish":
      "Flèches ou un clic pour échanger · Échap pour terminer",
  "Recent": "Récents",
  "Start over": "Depuis le début",
  "Stretched": "Étiré",
  "Crop": "Recadré",
  "Fit height": "Ajuster la hauteur",
  "Fit width": "Ajuster la largeur",
  "Slight zoom": "Léger zoom",
  "Cinema zoom": "Zoom cinéma",
  "Fit": "Ajuster",
  "Fill": "Remplir",
  // Vesper AI
  "Your watch list is empty.": "Votre liste à regarder est vide.",
  "Added {title} to your watch list": "{title} ajouté à votre liste",
  "{title} is already on your watch list": "{title} est déjà dans votre liste",
  "Ask me anything about what's on: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".":
      "Demandez-moi n'importe quoi sur ce qui joue : « mets TSN 1 », « qu'est-ce qui joue ce soir », « mets le match du Canadien », « fais-moi une liste de films pour vendredi », « masque tous les groupes turcs », « recule de 30 secondes ».",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Add your own AI in Settings > Vesper AI for anything else.":
      "Essayez : « mets TSN 1 », « qu'est-ce qui joue », « pause », « recule de 30 secondes », « ouvre les films », « le match du Canadien », « ajoute ça à ma liste ». Ajoutez votre propre IA dans Paramètres > Vesper AI pour tout le reste.",
  "Vesper shortcut": "Raccourci Vesper",
  "A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).":
      "Une ligne ✨ Vesper 🎙️ dans le menu télé, sous Recherche (un micro dans l'en-tête sur téléphone).",
  "Things to ask": "Quoi demander",
  "Without any AI (remote, typing or phone):":
      "Sans IA (télécommande, clavier ou téléphone) :",
  "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"":
      "« mets TSN 1 » · « pause » · « recule de 30 secondes » · « chaîne suivante » · « épisode suivant » · « retour au direct » · « qu'est-ce qui joue » · « quand joue le Canadien » · « ouvre les films » · « cherche Dune » · « le match du Canadien » · « les matchs d'aujourd'hui » · « ajoute ça à ma liste » · « mes favoris » · « aide »",
  "With your AI, or from Claude / ChatGPT:":
      "Avec votre IA, ou depuis Claude / ChatGPT :",
  "\"make me a movie night list for Friday\" (it goes on your watch list on Home) · \"hide every Turkish group\" · \"what crime shows do I have?\" · \"is the Leafs game on, and on which channel?\" · \"play the newest episode of something like Severance\" · \"pause the TV\" · \"tell the TV dinner is ready\"":
      "« fais-moi une liste de films pour vendredi » (elle va dans votre liste sur l'Accueil) · « masque tous les groupes turcs » · « quelles séries policières j'ai? » · « le match des Leafs joue-t-il, et sur quelle chaîne? » · « mets quelque chose comme Severance » · « mets la télé sur pause » · « dis à la télé que le souper est prêt »",
  "Added to watch list": "Ajouté à la liste à regarder",
  "Removed from watch list": "Retiré de la liste à regarder",
  "This title's Media Hub source is not available.":
      "La source Media Hub de ce titre n'est pas disponible.",
  "Nothing on your watch list yet. Open a movie or show and choose Watch list.":
      "Rien dans votre liste à regarder pour l'instant. Ouvrez un film ou une série et choisissez Liste à regarder.",
  "Hold OK on a title to take it off the list.":
      "Maintenez OK sur un titre pour le retirer de la liste.",
  "Continue Watching · Media Hub": "Reprendre l'écoute · Media Hub",
  "Mark as done": "Marquer comme vu",
  "Mark as not done": "Marquer comme non vu",
  "Hold OK on a title to mark it done or take it off the list.":
      "Maintenez OK sur un titre pour le marquer comme vu ou le retirer de la liste.",
  "Watch list": "Liste à regarder",
  "Remove from watch list": "Retirer de la liste",
  "turn on": "activer",
  "turn off": "désactiver",
  "Hide scores": "Masquer les scores",
  "Clear Media Hub history": "Effacer l'historique Media Hub",
  "An AI app wants to change settings: {what}.":
      "Une app d'IA veut modifier des réglages : {what}.",
  "An AI app wants to: {what}.": "Une app d'IA veut : {what}.",
  "An AI app wants to clear your watch list.":
      "Une app d'IA veut vider votre liste à regarder.",
  "Game card size": "Taille des cartes de match",
  "Smaller cards for sitting closer to the TV":
      "Cartes plus petites pour regarder plus près de la télé",
  "Medium": "Moyenne",
  "The original size, for watching from across the room":
      "La taille d'origine, pour regarder de l'autre bout de la pièce",
  "Smaller cards, more games on screen":
      "Cartes plus petites, plus de matchs à l'écran",
  "The most games on screen, for sitting close to the TV":
      "Le plus de matchs à l'écran, pour regarder près de la télé",
  "Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.":
      "Change les cartes de match dans les rangées de {tab}, Tout voir et En direct. Grande est la taille d'origine. Enregistré pour ce spectateur.",
  "This TV is on a VPN, so this code goes through the internet.":
      "Cette télé est sur un VPN : ce code passe donc par Internet.",
  "Page does not open? A VPN on this TV can block it: use \"Phone not on this Wi-Fi?\" below.":
      "La page ne s'ouvre pas ? Un VPN sur cette télé peut la bloquer : utilisez « Téléphone pas sur ce Wi-Fi? » ci-dessous.",
  "Games layout": "Disposition des matchs",
  "Game cards, or a TV guide-style list":
      "Cartes de match, ou une liste façon guide télé",
  "Cards": "Cartes",
  "Game cards in rows": "Cartes de match en rangées",
  "A TV guide-style list, one game per row":
      "Une liste façon guide télé, un match par ligne",
  "Guide lists the day's games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.":
      "Guide liste les matchs du jour sous l'affiche, un par ligne, avec la ligue, le score ou l'heure et la chaîne. Parcourir les ligues à gauche affiche leurs matchs. OK regarde, OK encore passe en plein écran, maintenir OK ouvre le menu du match. Cartes reste le choix par défaut. Enregistré pour ce spectateur.",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: game menu":
      "OK : regarder  ·  OK encore : plein écran  ·  Maintenir OK : menu du match",
  "Sort favourites": "Trier les favoris",
  "Revert to original order": "Rétablir l’ordre initial",
  "the app's own storage": "le stockage de l'app",
  "Export a backup": "Exporter une sauvegarde",
  "Save a backup file anywhere on this Mac":
      "Enregistrer un fichier de sauvegarde n'importe où sur ce Mac",
  "Backup exported.": "Sauvegarde exportée.",
  "TV home screen": "Écran d'accueil de la TV",
  "Show on the TV home screen": "Afficher sur l'écran d'accueil de la TV",
  "Continue watching and your Watch list in the launcher's Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy.":
      "Reprendre l'écoute et votre liste à regarder dans la rangée Watch Next du lanceur, plus une rangée de vos chaînes favorites. Pour les lanceurs Android TV comme Projectivy.",
  "Continue watching and favourites on the TV launcher":
      "Reprendre l'écoute et favoris sur le lanceur de la TV",
  // iPhone picture-in-picture (2026-11-09).
  "Picture-in-picture": "Image dans l'image",
  "Picture-in-picture isn't available for this stream. It works with live channels from Xtream playlists and MP4 files.":
      "L'image dans l'image n'est pas disponible pour ce flux. Elle fonctionne avec les chaînes en direct des listes Xtream et les fichiers MP4.",
  "Picture-in-picture couldn't open this stream.":
      "L'image dans l'image n'a pas pu ouvrir ce flux.",
  "Opening picture-in-picture…": "Ouverture de l'image dans l'image…",
  "Playing in picture-in-picture": "Lecture en image dans l'image",
  "Watch here": "Regarder ici",
  "VesperTV may not use the microphone. Allow Microphone and Speech Recognition in Settings > VesperTV, or type instead.":
      "VesperTV n'a pas accès au micro. Autorisez Micro et Reconnaissance vocale dans Réglages > VesperTV, ou tapez plutôt.",
  // Downloads and the network folder (recording_service.dart).
  "Like watching": "Comme en visionnement",
  "No limit": "Sans limite",
  "{n} Mbit/s": "{n} Mbit/s",
  "Tonight at {time}": "Cette nuit à {time}",
  "Today at {time}": "Aujourd'hui à {time}",
  "Tomorrow at {time}": "Demain à {time}",
  "Download set for {when}. It shows in Recordings.":
      "Téléchargement prévu {when}. Il s'affiche dans Enregistrements.",
  "Downloading. It shows in Recordings.":
      "Téléchargement en cours. Il s'affiche dans Enregistrements.",
  "About {size}": "Environ {size}",
  "about {time} at your speed limit ({speed})":
      "environ {time} à votre limite de vitesse ({speed})",
  "Network folder": "Dossier réseau",
  "{free} free": "{free} libres",
  "Download \"{title}\"": "Télécharger « {title} »",
  "Download {n} episodes": "Télécharger {n} épisodes",
  "A download uses one connection to your provider. On an account with only one, it waits while you watch. It can slow your stream on Wi-Fi, and some providers don't allow downloads.":
      "Un téléchargement utilise une connexion chez votre fournisseur. Sur un compte qui n'en a qu'une, il attend pendant que vous regardez. Il peut ralentir votre flux en Wi-Fi, et certains fournisseurs n'autorisent pas les téléchargements.",
  "It can slow what you watch on Wi-Fi while it runs.":
      "Il peut ralentir ce que vous regardez en Wi-Fi pendant qu'il roule.",
  "Best: download overnight.": "Idéal : télécharger la nuit.",
  "Saves to {where}": "Enregistré sur : {where}",
  "◀ ▶ change the time": "◀ ▶ changer l'heure",
  "Tap the arrows to change the time":
      "Touchez les flèches pour changer l'heure",
  "Download now": "Télécharger maintenant",
  "Waits while you watch, if your account has one connection":
      "Attend pendant que vous regardez, si votre compte n'a qu'une connexion",
  "Download": "Télécharger",
  "Download at {time}": "Téléchargement à {time}",
  "Waiting to download": "En attente de téléchargement",
  "Downloading {pct}%": "Téléchargement {pct} %",
  "Downloading {size}": "Téléchargement {size}",
  "Downloaded": "Téléchargé",
  "Download stopped": "Téléchargement arrêté",
  "Play what's downloaded": "Lire ce qui est téléchargé",
  "{done} of {total}": "{done} sur {total}",
  "Resume download": "Reprendre le téléchargement",
  "Instead of {time}": "Au lieu de {time}",
  "Cancel download": "Annuler le téléchargement",
  "Stop download": "Arrêter le téléchargement",
  "Keeps what has been downloaded": "Garde ce qui est déjà téléchargé",
  "Delete download": "Supprimer le téléchargement",
  "Not enough storage space": "Pas assez d'espace de stockage",
  "Bigger than the space left for recordings":
      "Plus gros que l'espace qui reste pour les enregistrements",
  "The source sent a short clip, not the file. Try again later or pick another stream.":
      "La source a envoyé un court clip, pas le fichier. Réessayez plus tard ou choisissez un autre flux.",
  "This stream is a playlist (HLS), not a file. It can't be downloaded.":
      "Ce flux est une liste de lecture (HLS), pas un fichier. Il ne peut pas être téléchargé.",
  "Connecting…": "Connexion…",
  "Connected. {free} free.": "Connecté. {free} libres.",
  "Connected.": "Connecté.",
  "Couldn't use this folder: {reason}":
      "Impossible d'utiliser ce dossier : {reason}",
  "Saved. Recordings and downloads go to the network folder.":
      "Enregistré. Les enregistrements et téléchargements vont dans le dossier réseau.",
  "Record and download to a shared folder on a computer or NAS on your network, instead of this device. On Windows: right-click a folder > Properties > Sharing.":
      "Enregistrez et téléchargez dans un dossier partagé sur un ordinateur ou un NAS de votre réseau, au lieu de cet appareil. Sous Windows : clic droit sur un dossier > Propriétés > Partage.",
  "The user name and password stay on this device. Wi-Fi carries the video twice (in, then to the folder), so a wired connection or overnight downloads work best.":
      "Le nom d'utilisateur et le mot de passe restent sur cet appareil. Le Wi-Fi transporte la vidéo deux fois (en entrée, puis vers le dossier) : une connexion filaire ou des téléchargements la nuit fonctionnent le mieux.",
  "Shared folder": "Dossier partagé",
  "Folder inside it (made if missing)":
      "Dossier à l'intérieur (créé au besoin)",
  "User name (empty for a guest share)":
      "Nom d'utilisateur (vide pour un partage invité)",
  "Test": "Tester",
  "Save and use it": "Enregistrer et l'utiliser",
  "Network folders don't work on this device":
      "Les dossiers réseau ne fonctionnent pas sur cet appareil",
  "Wrong user name or password, or no access to this folder":
      "Mauvais nom d'utilisateur ou mot de passe, ou pas d'accès à ce dossier",
  "No shared folder with that name": "Aucun dossier partagé à ce nom",
  "The computer didn't answer": "L'ordinateur n'a pas répondu",
  "Address not found": "Adresse introuvable",
  "Can't reach the computer (is it on, and sharing turned on?)":
      "Impossible de joindre l'ordinateur (est-il allumé, avec le partage activé?)",
  "Address and shared folder are needed":
      "L'adresse et le dossier partagé sont requis",
  "About the video's own bitrate: to the provider it looks like someone watching. The safest choice.":
      "Environ le débit de la vidéo : pour le fournisseur, on dirait quelqu'un qui regarde. Le choix le plus sûr.",
  "As fast as the source sends. Some providers don't allow this.":
      "Aussi vite que la source envoie. Certains fournisseurs ne l'autorisent pas.",
  "At most this speed.": "Au plus cette vitesse.",
  "Downloads": "Téléchargements",
  "Speed limit: {speed}": "Limite de vitesse : {speed}",
  "Always slower while you watch something.":
      "Toujours plus lent pendant que vous regardez quelque chose.",
  "Suggested start: {time}": "Début suggéré : {time}",
  "What Download offers first: overnight, while nobody watches":
      "Ce que Télécharger propose d'abord : la nuit, quand personne ne regarde",
  "Save recordings and downloads to":
      "Enregistrer les enregistrements et téléchargements sur",
  "Set up a network folder": "Configurer un dossier réseau",
  "Network folder settings": "Réglages du dossier réseau",
  "A shared folder on a computer or NAS (SMB)":
      "Un dossier partagé sur un ordinateur ou un NAS (SMB)",
  "Downloads: the Download button on a movie or show page.":
      "Téléchargements : le bouton Télécharger sur la page d'un film ou d'une série.",
  "Downloading": "Téléchargement en cours",
  "Waiting": "En attente",
  "Waits for a free connection": "Attend une connexion libre",
  "Waiting its turn": "Attend son tour",
  "Downloaded · {size}": "Téléchargé · {size}",
  "Interrupted · {pct}": "Interrompu · {pct}",
  "Stopped · {pct}": "Arrêté · {pct}",
  "This episode: {code}": "Cet épisode : {code}",
  "{season}: all {n} episodes": "{season} : les {n} épisodes",
  "{season}: the {n} not downloaded yet":
      "{season} : les {n} pas encore téléchargés",
  "{n} without a downloadable stream, left out.":
      "{n} sans flux téléchargeable, laissés de côté.",
  "Typing a folder address and password with a remote is painful. Scan this code with your phone camera and fill them in there — they appear here for you to check and save.":
      "Taper l'adresse d'un dossier et un mot de passe avec une télécommande, c'est pénible. Scannez ce code avec la caméra de votre téléphone et remplissez-les là-bas — ils apparaissent ici pour que vous les vérifiiez et les enregistriez.",
  "Check the details here, then press Save and use it.":
      "Vérifiez les détails ici, puis appuyez sur Enregistrer et l'utiliser.",
  "Home wallpaper": "Fond d’écran de l’accueil",
  "Shows behind Home when the card you are on has no picture of its own, instead of the live channels' colours.":
      "S’affiche derrière l’accueil quand la carte sélectionnée n’a pas d’image à elle, à la place des couleurs des chaînes en direct.",
  "Could not read the picture. Choose a JPEG or PNG under 15 MB.":
      "Impossible de lire l’image. Choisissez un JPEG ou un PNG de moins de 15 Mo.",
  "On: your picture shows behind Home.":
      "Activé : votre image s’affiche derrière l’accueil.",
  "A picture of your own behind Home.": "Une image à vous derrière l’accueil.",
  "Hide Downloads": "Masquer les téléchargements",
  "Removes the Downloads tab.": "Retire l’onglet Téléchargements.",
  "Speed, space and where downloads are saved":
      "Vitesse, espace et dossier des téléchargements",
  "Space for downloads: {gb} GB": "Espace pour les téléchargements : {gb} Go",
  "{used} used. Downloads stop when this is full or the drive has less than 1 GB left.":
      "{used} utilisés. Les téléchargements s’arrêtent quand c’est plein ou que le disque a moins de 1 Go libre.",
  "Save downloads to": "Enregistrer les téléchargements dans",
  "This computer": "Cet ordinateur",
  "Download set for {when}. It shows in Downloads.":
      "Téléchargement prévu {when}. Il apparaît dans Téléchargements.",
  "Downloading. It shows in Downloads.":
      "Téléchargement en cours. Il apparaît dans Téléchargements.",
  "VesperTV has to be open then (minimized is fine).":
      "VesperTV doit alors être ouvert (réduit, ça va).",
  // Series recording (2026-11-10).
  "Record this show": "Enregistrer cette émission",
  "Record series…": "Enregistrer la série…",
  "Record series": "Enregistrer la série",
  "Every showing of {title} on this channel":
      "Chaque diffusion de {title} sur cette chaîne",
  "Every showing of {title} on {channel}":
      "Chaque diffusion de {title} sur {channel}",
  "Stop series recording": "Arrêter l'enregistrement de la série",
  "Series recording stopped. Recordings made stay.":
      "Enregistrement de la série arrêté. Les enregistrements faits restent.",
  "Recordings made stay.": "Les enregistrements faits restent.",
  "Cancels {count} scheduled. Recordings made stay.":
      "Annule {count} prévu(s). Les enregistrements faits restent.",
  "Every airing": "Chaque diffusion",
  "Skip repeats": "Sauter les reprises",
  "Not an episode it already has (same guide description)":
      "Pas un épisode déjà enregistré (même description dans le guide)",
  "Series recording on. Airings are added as the guide lists them.":
      "Série enregistrée. Les diffusions s'ajoutent à mesure que le guide les affiche.",
  "Series recording on: {count} scheduled":
      "Série enregistrée : {count} prévu(s)",
  "{count} skipped (no free connection)":
      "{count} sauté(s) (aucune connexion libre)",
  "Series recordings": "Séries enregistrées",
  "Waiting for the guide": "En attente du guide",
  "{count} scheduled": "{count} prévu(s)",
  "Next: {when}": "Prochain : {when}",
  "No repeats": "Sans reprises",
  // Compact UI (2026-11-10).
  "Compact UI": "Interface compacte",
  "Smaller tabs, groups and channel rows so more fit on screen. Just for this profile.":
      "Onglets, groupes et rangées de chaînes plus petits pour en voir plus à l'écran. Pour ce profil seulement.",
  // Settings rework (2026-11-10).
  "Playlists & sources": "Listes et sources",
  "Where your channels, movies and shows come from.":
      "D'où viennent vos chaînes, films et séries.",
  "TV guide (EPG)": "Guide télé (EPG)",
  "Appearance": "Apparence",
  "Colours, language, Home, tabs and how lists look.":
      "Couleurs, langue, Accueil, onglets et allure des listes.",
  "Look": "Style",
  "The colour of the focus outline, the selected tab and badges. Each profile has its own.":
      "La couleur du contour de sélection, de l'onglet choisi et des badges. Chaque profil a la sienne.",
  "Language and clock": "Langue et heure",
  "A picture of your own behind Home and Settings, just for this profile.":
      "Une image à vous derrière l'Accueil et les Paramètres, pour ce profil seulement.",
  "Profiles row on Home": "Rangée des profils à l'Accueil",
  "The profile cards at the top of Home.":
      "Les cartes de profil en haut de l'Accueil.",
  "Catch-up group": "Groupe Rattrapage",
  "The TV tab's Catch-up row (every channel you can replay).":
      "La ligne Rattrapage de l'onglet TV (toutes les chaînes à revoir).",
  "Movies & TV Shows": "Films et séries",
  "Audio & subtitles": "Audio et sous-titres",
  "On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "Sur les épisodes de séries, la carte À suivre fait un compte à rebours puis l'épisode suivant démarre tout seul. Jamais : pas de compte à rebours, l'épisode joue jusqu'à la fin.",
  "Profiles & startup": "Profils et démarrage",
  "Who is watching, and what happens when the app opens.":
      "Qui regarde, et ce qui se passe à l'ouverture de l'appli.",
  "Resume last channel": "Reprendre la dernière chaîne",
  "What plays after the splash.": "Ce qui joue après l'écran de démarrage.",
  "What plays after the splash. Off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Ce qui joue après l'écran de démarrage. Désactivé : rien ne joue au démarrage (un rappel « Maintenir > pour reprendre » à la place).",
  "With the guide open": "Avec le guide ouvert",
  "Recordings & downloads": "Enregistrements et téléchargements",
  "Backup & devices": "Sauvegarde et appareils",
  "Help": "Aide",
  "Tips, support and how to reach us.":
      "Astuces, soutien et comment nous joindre.",
  "Advanced": "Avancé",
  "Fixes for some devices and extra tools. Most people never need these.":
      "Correctifs pour certains appareils et outils en plus. La plupart des gens n'en ont jamais besoin.",
  "Device fixes": "Correctifs d'appareil",
  "Hide the picture behind other pages":
      "Masquer l'image derrière les autres pages",
  "Info and tips": "Infos et astuces",
  "Keys and services": "Clés et services",
  "Start here": "Pour commencer",
  "An M3U link or an Xtream Codes login":
      "Un lien M3U ou un compte Xtream Codes",
  "Start early": "Commencer en avance",
  "Keep recording": "Continuer",
  "Speed limit": "Limite de vitesse",
  "Suggested start": "Début suggéré",
  "Storage": "Stockage",
  "Space for recordings": "Espace pour les enregistrements",
  "Space for downloads": "Espace pour les téléchargements",
  "{min} min": "{min} min",
  "Search settings": "Chercher un paramètre",
  "Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.":
      "Tapez un mot, comme sous-titres, heure ou Atmos. OK sur un résultat le change sur place.",
  "No setting matches \"{query}\".":
      "Aucun paramètre ne correspond à « {query} ».",
  "{count} more settings match: keep typing.":
      "{count} autres paramètres correspondent : continuez à taper.",
  // Media Hub sources as one list, Manage from phone, row eye (2026-11-11).
  "Streams": "Flux",
  "Media servers": "Serveurs multimédias",
  "Manage from phone": "Gérer depuis le téléphone",
  "{n} sources · {on} on": "{n} sources · {on} activées",
  "No sources here yet. Add one with Add a source.":
      "Aucune source ici. Ajoutez-en une avec Ajouter une source.",
  "Add, remove, turn on or off and copy links from your phone.":
      "Ajoutez, retirez, activez ou désactivez et copiez des liens depuis votre téléphone.",
  "Show the code": "Afficher le code",
  "Scan it with your phone's camera":
      "Scannez-le avec l'appareil photo du téléphone",
  "Your phone gets this TV's list of sources: add, remove, turn on or off, copy a link. From any network.":
      "Votre téléphone reçoit la liste des sources de cette télé: ajouter, retirer, activer ou désactiver, copier un lien. Depuis n'importe quel réseau.",
  "Not available right now. Try again in a moment.":
      "Indisponible pour le moment. Réessayez dans un instant.",
  "Scan with your phone's camera.":
      "Scannez avec l'appareil photo du téléphone.",
  "Works from any network while VesperTV is open, for an hour after its last use. On and Under Other are for the profile in use here.":
      "Fonctionne depuis n'importe quel réseau tant que VesperTV est ouvert, une heure après le dernier usage. Activée et Sous Autre valent pour le profil utilisé ici.",
  "Order, rename, pin or hide its rows":
      "Ordonner, renommer, épingler ou masquer ses rangées",
  "The rows of the Media Hub tab. Hiding a row keeps its source.":
      "Les rangées de l'onglet Media Hub. Masquer une rangée garde sa source.",
  "Refresh Media Hub": "Actualiser le Media Hub",
  "Reads every add-on again: new catalogs, logos, versions":
      "Relit chaque extension: nouveaux catalogues, logos, versions",
  "Media Hub refreshed.": "Media Hub actualisé.",
  "Catalogs": "Catalogues",
  'Discover': 'Découvrir',
  "More catalogs": "Autres catalogues",
  "Lists": "Listes",
  "Built in": "Intégrée",
  "Under Other": "Sous Autre",
  "On. OK turns it off, Right for its options.":
      "Activée. OK la désactive, Droite pour ses options.",
  "Off. OK turns it on, Right for its options.":
      "Désactivée. OK l’active, Droite pour ses options.",
  "On for this profile. OK turns it off, Right for its options.":
      "Activée pour ce profil. OK la désactive, Droite pour ses options.",
  "Off for this profile. OK turns it on, Right for its options.":
      "Désactivée pour ce profil. OK l’active, Droite pour ses options.",
  "Options for {name}: Show under Other, TV add-on, its link and Remove.":
      "Options de {name}: Afficher sous Autre, extension télé, son lien et Retirer.",
  "This removes it from this device.": "Elle sera retirée de cet appareil.",
  "On this device": "Sur cet appareil",
  "Just for this profile": "Pour ce profil seulement",
  "Its channels in Media Hub > Live TV":
      "Ses chaînes dans Media Hub > Télé en direct",
  "See and copy its link": "Voir et copier son lien",
  "From this device": "De cet appareil",
  "For every profile on this device": "Pour tous les profils de cet appareil",
  "Scan, paste the link on your phone":
      "Scannez, collez le lien sur votre téléphone",
  "Your whole list on your phone": "Toute votre liste sur votre téléphone",
  "Sign in once, pick your add-ons":
      "Connectez-vous une fois, choisissez vos extensions",
  "Your own media server": "Votre propre serveur multimédia",
  "Your lists in the Media Hub": "Vos listes dans le Media Hub",
  "OpenSubtitles, or any subtitle add-on":
      "OpenSubtitles, ou toute extension de sous-titres",
  "An add-on link ends with manifest.json.":
      "Un lien d'extension finit par manifest.json.",
  "Checks the link, then adds it": "Vérifie le lien, puis l’ajoute",
  "Other ways": "Autres façons",
  "Show this row": "Afficher cette rangée",
  "Hidden": "Masquée",
  "OK shows them": "OK les affiche",
  "Tap to show them": "Touchez pour les afficher",
  "Collections": "Collections",
  "Rows of tiles on the Media Hub tab, like Nuvio: each tile opens a page of catalogs from your add-ons.":
      "Des rangées de tuiles dans l'onglet Media Hub, comme Nuvio : chaque tuile ouvre une page de catalogues de vos modules.",
  "Add from a link": "Ajouter à partir d'un lien",
  "A Nuvio collections file (.json)": "Un fichier de collections Nuvio (.json)",
  "Tiles need their catalogs in your add-ons (AIOMetadata with the same catalogs). Missing ones are left out.":
      "Les tuiles ont besoin de leurs catalogues dans vos modules (AIOMetadata avec les mêmes catalogues). Celles qui manquent sont omises.",
  "Send the file link from your phone":
      "Envoyez le lien du fichier à partir de votre téléphone",
  "Community pack: Nuvio Perfect Collections":
      "Pack communautaire : Nuvio Perfect Collections",
  "Streaming, genres, studios, decades… made for the AIOMetadata catalogs of the same setup":
      "Streaming, genres, studios, décennies… fait pour les catalogues AIOMetadata de la même configuration",
  "Hide their catalogs from the rows": "Masquer leurs catalogues des rangées",
  "A catalog in a collection shows only on its tile's page":
      "Un catalogue dans une collection s'affiche seulement sur la page de sa tuile",
  "{found} of {n} tiles found in your add-ons":
      "{found} tuiles sur {n} trouvées dans vos modules",
  "None of its catalogs are in your add-ons: add the AIOMetadata setup it was made for.":
      "Aucun de ses catalogues n'est dans vos modules : ajoutez la configuration AIOMetadata pour laquelle elle a été faite.",
  "OK for its options: on or off, Home, order, update, remove.":
      "OK pour ses options : activer ou désactiver, Accueil, ordre, mise à jour, retrait.",
  "Turn on": "Activer",
  "Update from its link": "Mettre à jour à partir de son lien",
  "{n} collections added. They show on the Media Hub tab.":
      "{n} collections ajoutées. Elles s'affichent dans l'onglet Media Hub.",
  "No collections in that file.": "Aucune collection dans ce fichier.",
  "Collections file link": "Lien du fichier de collections",
  "Rows of tiles, like Nuvio": "Des rangées de tuiles, comme Nuvio",
  "This tile's catalogs aren't in your add-ons. Add the add-on its collection was made for (AIOMetadata) with the same catalogs.":
      "Les catalogues de cette tuile ne sont pas dans vos modules. Ajoutez le module pour lequel sa collection a été faite (AIOMetadata) avec les mêmes catalogues.",
  "{n} catalogs": "{n} catalogues",
  "Show on Home": "Afficher sur Accueil",
  "Remove from Home": "Retirer de l'Accueil",
  "On Home": "Sur Accueil",
  "Turn off this collection": "Désactiver cette collection",
  "{name} is off. Settings > Media Hub sources > Collections turns it back on.":
      "{name} est désactivée. Paramètres > Sources Media Hub > Collections la réactive.",
  "Streaming is on. Turn on the other collections here when you want them.":
      "Streaming est activée. Activez les autres collections ici quand vous les voulez.",
  // Interface size (2026-11-11).
  "Interface size": "Taille de l'interface",
  "Compact": "Compacte",
  "Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.":
      "Compacte affiche plus de lignes à l'écran. Grande agrandit le texte et les lignes pour mieux lire. Pour ce profil seulement.",
  // Remote buttons (Settings > Backup & devices > Remote)
  "Play / Pause": "Lecture / Pause",
  "Stop playback": "Arrêter la lecture",
  "Full screen on the playing channel": "Plein écran sur la chaîne en cours",
  "Previous channel": "Chaîne précédente",
  "Channel up": "Chaîne +",
  "Channel down": "Chaîne -",
  "Channel info": "Infos de la chaîne",
  "Live guide": "Guide en direct",
  "Next audio track": "Piste audio suivante",
  "Subtitles on / off": "Sous-titres activés / désactivés",
  "Picture mode": "Mode d'image",
  "Record this channel": "Enregistrer cette chaîne",
  "Player options": "Options du lecteur",
  "Side drawer": "Panneau latéral",
  "Last channel": "Dernière chaîne",
  "Player bar": "Barre du lecteur",
  "Back to the guide": "Retour au guide",
  "Nothing": "Rien",
  "Fast forward": "Avance rapide",
  "Rewind": "Retour rapide",
  "Last": "Dernier",
  "Info": "Info",
  "Bookmark": "Signet",
  "Assistant": "Assistant",
  "Green": "Vert",
  "Yellow": "Jaune",
  "Input": "Entrée",
  "Not available here": "Pas disponible ici",
  "This stream has one audio track.": "Ce flux n'a qu'une piste audio.",
  "Audio: {name}": "Audio : {name}",
  "Subtitles off": "Sous-titres désactivés",
  "Subtitles on": "Sous-titres activés",
  "No subtitles in this stream": "Aucun sous-titre dans ce flux",
  "Subtitles: {name}": "Sous-titres : {name}",
  "No live channel is playing.": "Aucune chaîne en direct ne joue.",
  "Button {key}": "Bouton {key}",
  "Nothing arrived. If you pressed a button, your device keeps it for itself.":
      "Rien n'est arrivé. Si vous avez appuyé sur un bouton, votre appareil le garde pour lui.",
  "Buttons your box keeps": "Boutons gardés par votre boîtier",
  "If Android says it is a restricted setting":
      "Si Android parle de paramètre restreint",
  "Open {app}'s App info, allow restricted settings, then turn it on again.":
      "Ouvrez les infos de l'appli {app}, autorisez les paramètres restreints, puis réactivez-le.",
  "Nothing arrived. Your device keeps that button for itself: turn on Buttons your box keeps below, then try again.":
      "Rien n'est arrivé. Votre appareil garde ce bouton pour lui : activez Boutons gardés par votre boîtier ci-dessous, puis réessayez.",
  "{button}: short press": "{button} : appui court",
  "{button} set. Hold it too? Open the button below.":
      "{button} est réglé. Aussi un appui long? Ouvrez le bouton plus bas.",
  "{button}: hold": "{button} : appui long",
  "Short press: {action}": "Appui court : {action}",
  "Hold: {action}": "Appui long : {action}",
  "Forget this button": "Oublier ce bouton",
  "Remote buttons": "Boutons de la télécommande",
  "Give your remote's spare buttons a job in {app}: a short press and a hold each. They work while {app} is open, for this profile on this device.":
      "Donnez une tâche dans {app} aux boutons libres de votre télécommande : un appui court et un appui long chacun. Ils fonctionnent quand {app} est ouvert, pour ce profil sur cet appareil.",
  "Press the button on your remote now...":
      "Appuyez maintenant sur le bouton de la télécommande...",
  "Add a button": "Ajouter un bouton",
  "OK cancels": "OK annule",
  "Then choose what it does": "Puis choisissez ce qu'il fait",
  "Press: {action}": "Appui : {action}",
  "OK, Back and the arrows keep their jobs. A button set here only does what you set: a hold you leave on Nothing does nothing.":
      "OK, Retour et les flèches gardent leur rôle. Un bouton réglé ici fait seulement ce que vous avez choisi : un appui long laissé sur Rien ne fait rien.",
  "Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.":
      "Copiez toute votre configuration sur un autre appareil, gardez-en une sauvegarde, mettez VesperTV à jour et réglez votre télécommande.",
  "Remote": "Télécommande",
  "Give spare buttons a job": "Donnez une tâche aux boutons libres",
  "Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.":
      "Appuyez sur un bouton de la télécommande, puis choisissez ce que font un appui court et un appui long : ouvrir les Favoris ou le guide, changer la piste audio, enregistrer... Pour ce profil sur cet appareil.",
  "Left in the player": "Gauche dans le lecteur",
  "Right in the player": "Droite dans le lecteur",
  "Up in the player": "Haut dans le lecteur",
  "Down in the player": "Bas dans le lecteur",
  "Hold Left in the player": "Gauche dans le lecteur (maintenu)",
  "Hold Right in the player": "Droite dans le lecteur (maintenu)",
  "Hold Up in the player": "Haut dans le lecteur (maintenu)",
  "Hold Down in the player": "Bas dans le lecteur (maintenu)",
  "Held about half a second. With one set, the normal press waits until you let go.":
      "Maintenu environ une demi-seconde. Quand une action est choisie, l'appui normal attend que vous relâchiez.",
  "In the full-screen player on a live channel, with nothing on screen.":
      "Dans le lecteur plein écran sur une chaîne en direct, sans rien à l'écran.",
  "Reset remote buttons": "Réinitialiser les boutons de la télécommande",
  "Forget every button and put the arrows back":
      "Oublier tous les boutons et remettre les flèches",
  "Forget every button you set and put the player's arrows back as they were?":
      "Oublier tous les boutons réglés et remettre les flèches du lecteur comme avant?",
  // Vesper AI: TV guide (EPG) matching confirms.
  "An AI app wants to add a TV guide to {playlist}.":
      "Une app d'IA veut ajouter un guide TV à {playlist}.",
  "An AI app wants to remove a TV guide from {playlist}.":
      "Une app d'IA veut retirer un guide TV de {playlist}.",
  "An AI app wants to link {count} channels to the TV guide.":
      "Une app d'IA veut associer {count} chaînes au guide TV.",
  "An AI app wants to unlink {count} channels from the TV guide.":
      "Une app d'IA veut dissocier {count} chaînes du guide TV.",
  "An AI app wants to undo its TV guide change.":
      "Une app d'IA veut annuler sa modification du guide TV.",
  "Goals alert delay": "Délai de l'alerte de buts",
  "Wait before showing a goal, so the popup doesn't come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.":
      "Attendre avant d'afficher un but, pour que l'alerte n'arrive pas avant que vous le voyiez. Les flux en HLS ont souvent 20 à 30 secondes de retard. Enregistré pour ce profil.",
  "{n} seconds": "{n} secondes",
  // Hold menu on movie / show posters (2026-11-13).
  "Mark every episode watched": "Marquer tous les épisodes comme vus",
  "Mark every episode unwatched": "Marquer tous les épisodes comme non vus",
  "Mark as watched": "Marquer comme vu",
  "Mark as unwatched": "Marquer comme non vu",
  "Couldn't load the episodes": "Impossible de charger les épisodes",
  "{count} episodes marked as watched": "{count} épisodes marqués comme vus",
  "{count} episodes marked as unwatched":
      "{count} épisodes marqués comme non vus",
  // Multiview: a recording beside live channels
  "Add a recording": "Ajouter un enregistrement",
  "Play a recording here": "Lire un enregistrement ici",
  "Back 30 s": "Reculer de 30 s",
  "Forward 30 s": "Avancer de 30 s",
  // Vesper AI on the iPhone / computer player
  "Closed captions are not available in this player.":
      "Les sous-titres codés ne sont pas offerts dans ce lecteur.",
  // App Store build (media servers and Trakt / Simkl only)
  "Reads your sources again": "Relit vos sources",
  "A media server or Trakt / Simkl": "Un serveur multimédia ou Trakt / Simkl",
  "Your own media server, or your Trakt / Simkl lists.":
      "Votre propre serveur multimédia, ou vos listes Trakt / Simkl.",
  "Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.":
      "Connectez votre serveur Jellyfin, Emby ou Plex, ou vos listes Trakt / Simkl, dans Paramètres > Sources Media Hub.",
  "Your media server and Trakt / Simkl lists":
      "Votre serveur multimédia et vos listes Trakt / Simkl",
  "Give this code to the developer with what happened, so your log can be found.":
      "Donnez ce code au développeur avec ce qui s’est passé, pour qu’il retrouve votre journal.",
  "From your media server": "Depuis votre serveur multimédia",
  // App Store build: collections for the viewer's server
  "Bring your own collections for your server":
      "Apportez vos propres collections pour votre serveur",
  "Bring your own collections for your server: rows of tiles on the Media Hub tab, each opening a page of your server's libraries.":
      "Apportez vos propres collections pour votre serveur : des rangées de tuiles dans l’onglet Media Hub, chacune ouvrant une page des bibliothèques de votre serveur.",
  "A collections file (.json)": "Un fichier de collections (.json)",
  "Tiles need their catalogs as libraries on your server. Missing ones are left out.":
      "Les tuiles ont besoin que leurs catalogues soient des bibliothèques de votre serveur. Celles qui manquent sont omises.",
  "{found} of {n} tiles found on your server":
      "{found} tuiles sur {n} trouvées sur votre serveur",
  "None of its catalogs are libraries on your server yet.":
      "Aucun de ses catalogues n’est encore une bibliothèque de votre serveur.",
  "This tile's catalogs aren't libraries on your server yet.":
      "Les catalogues de cette tuile ne sont pas encore des bibliothèques de votre serveur.",
  // Minimalist (Settings > Appearance)
  "Minimalist": "Minimaliste",
  "A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.":
      "Un lecteur IPTV simple : le guide classique compact, des groupes qui se replient, pas de Finition raffinée, et ni Accueil, ni profils, ni Sports Trak, ni Media Hub. Désactivez-le pour tout remettre comme avant. Les onglets peuvent aussi être réactivés un par un.",
  "Removes the Home tab.": "Retire l’onglet Accueil.",
  "Press Menu again to go to the Apple TV Home screen.":
      "Appuyez de nouveau sur Menu pour revenir à l’écran d’accueil de l’Apple TV.",
  // Vesper AI settings tool + guide order (2026-11-14).
  "Hide Home": "Masquer l'Accueil",
  "An AI app wants to change the order of the TV guides of {playlist}.":
      "Une app d'IA veut changer l'ordre des guides TV de {playlist}.",
  "No other source for this channel.": "Aucune autre source pour cette chaîne.",
  "Add another source": "Ajouter une autre source",
  "Any channel, any playlist: tried first if this one fails":
      "N'importe quelle chaîne, n'importe quelle playlist : essayée en premier si celle-ci échoue",
  "Another source for {channel}": "Autre source pour {channel}",
  "That source is already on the list.": "Cette source est déjà dans la liste.",
  "Type a channel name.": "Tapez le nom d'une chaîne.",
  "Showing the first {n}. Type more to narrow it down.":
      "Les {n} premières seulement. Tapez-en plus pour préciser.",
  // Stream badges (2026-11-16).
  "Stream badges": "Badges des sources",
  "Picture badges on Media Hub sources (4K, HDR, Atmos…)":
      "Badges en image sur les sources du Media Hub (4K, HDR, Atmos…)",
  "Saved. Media Hub sources now show these badges.":
      "Enregistré. Les sources du Media Hub affichent maintenant ces badges.",
  "This address is not a badge pack.":
      "Cette adresse n'est pas un pack de badges.",
  "Could not download the badge pack ({error}).":
      "Impossible de télécharger le pack de badges ({error}).",
  "Show picture badges such as 4K, Dolby Vision or Atmos on Media Hub sources. Paste the address of a badge pack made for Nuvio or Fusion (their badge URL).":
      "Affichez des badges en image comme 4K, Dolby Vision ou Atmos sur les sources du Media Hub. Collez l'adresse d'un pack de badges fait pour Nuvio ou Fusion (leur URL de badges).",
  "Without a pack, sources show VesperTV's own tags. Leave empty to turn it off.":
      "Sans pack, les sources affichent les étiquettes de VesperTV. Laissez vide pour désactiver.",
  "Badge pack address": "Adresse du pack de badges",
  "{n} badges in this pack": "{n} badges dans ce pack",
  "{n} could not be read and are left out.":
      "{n} n'ont pas pu être lus et sont exclus.",
  "Stream badges saved: {n} badges. Turn them on or off under Stream badges.":
      "Badges des sources enregistrés : {n} badges. Activez-les ou désactivez-les dans Badges des sources.",
  "Badge pack removed: sources show VesperTV's own tags.":
      "Pack de badges retiré : les sources affichent les étiquettes de VesperTV.",
  "Show stream badges": "Afficher les badges des sources",
  "Change badge pack": "Changer de pack de badges",
  "Add a badge pack": "Ajouter un pack de badges",
  "Its address, typed or from your phone":
      "Son adresse, tapée ou depuis votre téléphone",
  "Remove badge pack": "Retirer le pack de badges",
  "Sources show VesperTV's own tags":
      "Les sources affichent les étiquettes de VesperTV",
  "Every stream of a channel in the player's Sources":
      "Tous les flux d'une chaîne dans les Sources du lecteur",
  "Dispatcharr switched the channel to {stream}.":
      "Dispatcharr a basculé la chaîne sur {stream}.",
  "Dispatcharr refused the saved sign-in. Sign in again.":
      "Dispatcharr a refusé la connexion enregistrée. Reconnectez-vous.",
  "Dispatcharr doesn't answer right now.":
      "Dispatcharr ne répond pas pour le moment.",
  "Couldn't find a Dispatcharr server at that address.":
      "Aucun serveur Dispatcharr trouvé à cette adresse.",
  "Connected to {server} as {user}": "Connecté à {server} en tant que {user}",
  "No playlist loads from this server yet.":
      "Aucune liste de lecture ne vient encore de ce serveur.",
  "Playlists on this server: {names}":
      "Listes de lecture sur ce serveur : {names}",
  "In the player, Sources lists every stream Dispatcharr has for the channel. Picking one plays it for you only: other viewers keep theirs.":
      "Dans le lecteur, Sources liste tous les flux que Dispatcharr a pour la chaîne. En choisir un le joue pour vous seulement : les autres spectateurs gardent le leur.",
  "Add as a playlist": "Ajouter comme liste de lecture",
  "Sources in the player": "Sources dans le lecteur",
  "Which streams Sources lists for a Dispatcharr channel":
      "Les flux que Sources affiche pour une chaîne Dispatcharr",
  "Dispatcharr's first": "Ceux de Dispatcharr d'abord",
  "Then VesperTV's matches: quality copies, fallbacks, other playlists":
      "Puis ceux trouvés par VesperTV : copies d'autre qualité, secours, autres listes",
  "Only Dispatcharr's": "Seulement ceux de Dispatcharr",
  "The channel and the streams you assigned to it in Dispatcharr":
      "La chaîne et les flux que vous lui avez assignés dans Dispatcharr",
  "Only VesperTV's": "Seulement ceux de VesperTV",
  "Quality copies, fallbacks and other playlists, as without Dispatcharr":
      "Copies d'autre qualité, secours et autres listes, comme sans Dispatcharr",
  "An AI app wants to save the network folder {folder}.":
      "Une app IA veut enregistrer le dossier réseau {folder}.",
  "An AI app wants to forget the network folder {folder}.":
      "Une app IA veut oublier le dossier réseau {folder}.",
  "Select…": "Sélectionner…",
  "Stop selecting": "Arrêter la sélection",
  "{count} added to Favourites": "{count} ajoutées aux favoris",
  "{count} removed from Favourites": "{count} retirées des favoris",
  "Add to group…": "Ajouter à un groupe…",
  "Add {count} channels to": "Ajouter {count} chaînes à",
  "{count} added to {group}": "{count} ajoutées à {group}",
  "{count} selected · OK: tick · Hold OK: see options · Back: done":
      "{count} sélectionnées · OK : cocher · Maintenir OK : voir les options · Retour : terminé",
  "Subscription ended": "Abonnement terminé",
  "Subscription ends today": "L'abonnement se termine aujourd'hui",
  "Subscription ends tomorrow": "L'abonnement se termine demain",
  "Subscription ends in {days} days":
      "L'abonnement se termine dans {days} jours",
  "Renew with your provider so it keeps playing.":
      "Renouvelez auprès de votre fournisseur pour continuer à regarder.",
  "Add another playlist from it": "Ajouter une autre liste de lecture",
  "Dispatcharr merges several provider streams into each channel. Sign in to load its channels and to pick those streams from the player's Sources.":
      "Dispatcharr regroupe plusieurs flux de fournisseurs dans chaque chaîne. Connectez-vous pour charger ses chaînes et choisir ces flux dans les Sources du lecteur.",
  "Your password is only sent to your server, once. VesperTV keeps your Dispatcharr API key (an existing one is reused, never replaced), not the password.":
      "Votre mot de passe n'est envoyé qu'à votre serveur, une seule fois. VesperTV garde votre clé API Dispatcharr (une clé existante est réutilisée, jamais remplacée), pas le mot de passe.",
  "Too many tries. Wait a minute, then connect again.":
      "Trop d'essais. Attendez une minute, puis reconnectez-vous.",
  "This Dispatcharr user has no XC password, so it would be added as an M3U playlist. For an Xtream playlist (steadier, with catch-up, movies and shows), give the user an XC password in Dispatcharr (Users > Edit), then come back here.":
      "Cet utilisateur Dispatcharr n'a pas de mot de passe XC : il serait ajouté comme liste M3U. Pour une liste Xtream (plus stable, avec rattrapage, films et séries), donnez-lui un mot de passe XC dans Dispatcharr (Users > Edit), puis revenez ici.",
  "Enter the server address, then your user name and password or your API key.":
      "Entrez l'adresse du serveur, puis votre nom d'utilisateur et mot de passe ou votre clé API.",
  "Dispatcharr refused this API key.": "Dispatcharr a refusé cette clé API.",
  "Or your API key": "Ou votre clé API",
  "Instead of the user name and password":
      "Au lieu du nom d'utilisateur et du mot de passe",
  "Your Dispatcharr only allows the password sign-in from some networks. Use your API key instead.":
      "Votre Dispatcharr n'accepte la connexion par mot de passe que depuis certains réseaux. Utilisez plutôt votre clé API.",
  "Dispatcharr refused the sign-in (HTTP {code}).":
      "Dispatcharr a refusé la connexion (HTTP {code}).",
  "Your password works, but your server refused to hand over your API key (HTTP {code}). Paste your API key instead.":
      "Votre mot de passe fonctionne, mais votre serveur a refusé de donner votre clé API (HTTP {code}). Collez plutôt votre clé API.",
  // Tuliprox (2026-11-19)
  "Tuliprox refused the saved sign-in. Sign in again.":
      "Tuliprox a refusé la connexion enregistrée. Reconnectez-vous.",
  "Tuliprox doesn't answer right now.":
      "Tuliprox ne répond pas pour le moment.",
  "This login can't see the server's streams. Sign in with an admin login to list a channel's sources.":
      "Cette connexion ne voit pas les flux du serveur. Connectez-vous avec un compte admin pour lister les sources d'une chaîne.",
  "Enter the Web UI address, your user name and password.":
      "Entrez l'adresse de l'interface Web, votre nom d'utilisateur et votre mot de passe.",
  "Couldn't find a Tuliprox Web UI at that address. Add its path, for example /admin.":
      "Aucune interface Web Tuliprox à cette adresse. Ajoutez son chemin, par exemple /admin.",
  "Tuliprox refused the sign-in (HTTP {code}).":
      "Tuliprox a refusé la connexion (HTTP {code}).",
  "Watching now: {n}": "En visionnement : {n}",
  "Provider connections in use": "Connexions fournisseur utilisées",
  "In the player, Sources lists the providers Tuliprox merged into the channel and the one on air. Picking one switches the stream on the server, for everyone watching that channel.":
      "Dans le lecteur, Sources liste les fournisseurs que Tuliprox a réunis dans la chaîne et celui en ondes. En choisir un change le flux sur le serveur, pour tous ceux qui regardent cette chaîne.",
  "Tuliprox can merge the same channel from several providers into one and switch between them on the server. Sign in with your Tuliprox Web UI login to see and switch those sources from the player's Sources.":
      "Tuliprox peut réunir la même chaîne de plusieurs fournisseurs en une seule et passer de l'un à l'autre sur le serveur. Connectez-vous avec votre compte de l'interface Web Tuliprox pour voir et changer ces sources depuis Sources dans le lecteur.",
  "Web UI address": "Adresse de l'interface Web",
  "Your password is only sent to your server, once. VesperTV keeps a sign-in token, not the password.":
      "Votre mot de passe n'est envoyé qu'une fois, à votre serveur. VesperTV garde un jeton de connexion, pas le mot de passe.",
  "Changing source to {stream}…": "Changement de source vers {stream}…",
  "Source changed to {stream}.": "Source changée : {stream}.",
  "Source {n}": "Source {n}",
  "Not working right now": "Ne fonctionne pas pour le moment",
  "Someone else is watching this channel on the server, so its source can't be switched just for you.":
      "Quelqu'un d'autre regarde cette chaîne sur le serveur, sa source ne peut donc pas être changée seulement pour vous.",
  "Tuliprox is already switching. Try again in a moment.":
      "Tuliprox change déjà de source. Réessayez dans un instant.",
  "Wait a moment before switching again.":
      "Attendez un instant avant de changer à nouveau.",
  "That source didn't start. Still on the one before.":
      "Cette source n'a pas démarré. La précédente continue.",
  "Tuliprox couldn't start this channel from any of its sources. Try again later, or pick another channel.":
      "Tuliprox n'a pu démarrer cette chaîne depuis aucune de ses sources. Réessayez plus tard ou choisissez une autre chaîne.",
  "Your account is already watching on all the screens it allows. Stop one of them, or wait a moment and try again.":
      "Votre compte regarde déjà sur tous les écrans qu'il autorise. Arrêtez-en un, ou attendez un instant et réessayez.",
  "All of the server's provider connections are in use. Try again later, or watch a channel that's already playing.":
      "Toutes les connexions fournisseur du serveur sont utilisées. Réessayez plus tard, ou regardez une chaîne déjà en cours.",
  "A stream or recording with a higher priority took this connection.":
      "Un flux ou un enregistrement plus prioritaire a pris cette connexion.",
  "Your account on this server has expired.":
      "Votre compte sur ce serveur a expiré.",
  "The server is still setting up this account. Try again in a few minutes.":
      "Le serveur configure encore ce compte. Réessayez dans quelques minutes.",
  "The stream session ended. Start the channel again.":
      "La session du flux est terminée. Relancez la chaîne.",
  "This source is in maintenance. Try again later.":
      "Cette source est en maintenance. Réessayez plus tard.",
  "Playing now on the server, ready to join (in Sources): {channels}":
      "En cours sur le serveur, prêtes à rejoindre (dans Sources) : {channels}",
  "Playing now on the server": "En cours sur le serveur",
  "Tuliprox didn't switch the source.": "Tuliprox n'a pas changé la source.",
  "Switch a channel's providers from the player's Sources":
      "Changer les fournisseurs d'une chaîne depuis Sources dans le lecteur",
  "Add a playlist from this server": "Ajouter une liste de ce serveur",
  "Use an existing user": "Utiliser un utilisateur existant",
  "Pick a user, then type its password":
      "Choisissez un utilisateur, puis tapez son mot de passe",
  "Create a user for this TV": "Créer un utilisateur pour ce téléviseur",
  "A new user with 1 connection and a password VesperTV picks":
      "Un nouvel utilisateur avec 1 connexion et un mot de passe choisi par VesperTV",
  "This login can't manage the server's users.":
      "Cette connexion ne peut pas gérer les utilisateurs du serveur.",
  "Pick a user": "Choisir un utilisateur",
  "Which playlist?": "Quelle liste?",
  "Create {user} on {playlist}?": "Créer {user} sur {playlist}?",
  "1 connection, a password VesperTV picks. You can delete the user in the Tuliprox Web UI.":
      "1 connexion, un mot de passe choisi par VesperTV. Vous pouvez supprimer l'utilisateur dans l'interface Web Tuliprox.",
  "Tuliprox didn't create the user (HTTP {code}).":
      "Tuliprox n'a pas créé l'utilisateur (HTTP {code}).",
  "Tuliprox's first": "Tuliprox d'abord",
  "Only Tuliprox's": "Seulement Tuliprox",
  "The channel and the providers Tuliprox merged into it":
      "La chaîne et les fournisseurs que Tuliprox y a réunis",
  "Quality copies, fallbacks and other playlists, as without Tuliprox":
      "Copies de qualité, secours et autres listes, comme sans Tuliprox",
  "Which streams Sources lists for a Tuliprox channel":
      "Les flux que Sources liste pour une chaîne Tuliprox",
  // TV launcher "Live now in Sports" row (2026-11-21).
  "Live games on the TV home screen":
      "Matchs en direct sur l'écran d'accueil de la TV",
  "Live now in Sports": "En direct dans Sports",
  "A \"Live now in Sports\" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game's channel.":
      "Une rangée « En direct dans Sports » avec les matchs en cours dans vos ligues Sports Trak qu'une de vos chaînes diffuse. Une carte lance la chaîne du match.",
  // Update channel (2026-11-21).
  "Test build {version} is available": "Version de test {version} disponible",
  "Update channel": "Canal de mise à jour",
  "Stable": "Stable",
  "Test builds": "Versions de test",
  "One tested update a week.": "Une mise à jour testée par semaine.",
  "Fixes as soon as they are made, before the weekly update. A test build can have new bugs: send a log if something breaks.":
      "Les correctifs dès qu'ils sont prêts, avant la mise à jour de la semaine. Une version de test peut avoir de nouveaux bugs : envoyez un journal si quelque chose ne va pas.",
  "Player": "Lecteur",
  "Player bar transparency": "Transparence de la barre du lecteur",
  "Options row transparency": "Transparence de la rangée d'options",
  "The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear.":
      "La barre d'infos de la chaîne en bas et la barre des films / épisodes. 0 % est opaque, 15 % comme avant, 100 % est transparent.",
  "The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear.":
      "La rangée de boutons ouverte avec Bas (Chaînes, Sous-titres, Multivue...). 0 % est opaque, 15 % comme avant, 100 % est transparent.",
  // Silo connector (2026-11-21).
  "Connect a media server": "Connecter un serveur multimédia",
  "Jellyfin, Emby or Plex": "Jellyfin, Emby ou Plex",
  "Connect Silo": "Connecter Silo",
  "Sign in with a code on this screen, then pick a profile":
      "Connectez-vous avec un code affiché ici, puis choisissez un profil",
  "Sign in to your Silo server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server.":
      "Connectez-vous à votre serveur Silo : ses bibliothèques de films et de séries apparaissent dans le Media Hub. Les fichiers sont lus tels qu'ils sont stockés sur le serveur.",
  "Couldn't find a Silo server at that address.":
      "Aucun serveur Silo trouvé à cette adresse.",
  "On your phone, scan the QR code, or open {url} and enter this code:":
      "Sur votre téléphone, scannez le code QR ou ouvrez {url} et entrez ce code :",
  "Sign in with a password instead": "Se connecter avec un mot de passe",
  "Sign in with a code instead": "Se connecter avec un code",
  "Sign-in was refused on the server.":
      "La connexion a été refusée sur le serveur.",
  "Could not connect to Silo. Try again.":
      "Impossible de se connecter à Silo. Réessayez.",
  "Too many tries. Try again in a few minutes.":
      "Trop d'essais. Réessayez dans quelques minutes.",
  "Choose a profile": "Choisir un profil",
  "PIN for {name}": "NIP de {name}",
  "Wrong PIN.": "NIP incorrect.",
  "Sign in": "Se connecter",
  "The server sign-in has expired. Connect the server again in Settings.":
      "La connexion au serveur a expiré. Reconnectez le serveur dans les Paramètres.",
  "The server can't play this file: {reason}":
      "Le serveur ne peut pas lire ce fichier : {reason}",
  "The server can't play this file right now.":
      "Le serveur ne peut pas lire ce fichier pour le moment.",
  // Apple TV touch surface (2026-11-21).
  "Touch surface": "Surface tactile",
  "How lightly a swipe on the Siri Remote moves the selection. This device only.":
      "Avec quelle légèreté un glissement sur la télécommande Siri déplace la sélection. Cet appareil seulement.",
  "Less sensitive": "Moins sensible",
  "Very sensitive": "Très sensible",
  // First launch > From another device (2026-11-22).
  "From another device": "Depuis un autre appareil",
  "Already use VesperTV on another device? Bring your playlists, favourites and settings here.":
      "Vous utilisez déjà VesperTV sur un autre appareil ? Récupérez ici vos listes, favoris et réglages.",
  "Both devices stay up to date. On the other device: Settings > Backup & devices > Sync > Link a device, then enter its code here.":
      "Les deux appareils restent à jour. Sur l’autre appareil : Paramètres > Sauvegarde et appareils > Synchronisation > Associer un appareil, puis entrez son code ici.",
  "Receive a transfer": "Recevoir un transfert",
  "Copies everything once. On the other device: Settings > Backup & devices > Transfer to another device > Send from this device.":
      "Copie tout en une fois. Sur l’autre appareil : Paramètres > Sauvegarde et appareils > Transférer vers un autre appareil > Envoyer depuis cet appareil.",
  "Restore a backup": "Restaurer une sauvegarde",
  "From a backup file VesperTV saved":
      "Depuis un fichier de sauvegarde créé par VesperTV",
  // Backup folder (iPhone / iPad) + iCloud backups (2026-11-22).
  "this Apple TV": "cette Apple TV",
  "Sign in to iCloud in this device's Settings to keep backups in iCloud.":
      "Connectez-vous à iCloud dans les Réglages de cet appareil pour garder des sauvegardes dans iCloud.",
  "iCloud is restricted on this device.":
      "iCloud est restreint sur cet appareil.",
  "iCloud backups aren't available in this build yet.":
      "Les sauvegardes iCloud ne sont pas encore disponibles dans cette version.",
  "iCloud can't be reached right now. Try again later.":
      "iCloud est injoignable pour le moment. Réessayez plus tard.",
  "Your iCloud storage is full.": "Votre stockage iCloud est plein.",
  "Restore from iCloud": "Restaurer depuis iCloud",
  "Backups your iPhone, iPad or Apple TV saved to iCloud with this Apple ID. Each device keeps its newest one there.":
      "Les sauvegardes que votre iPhone, iPad ou Apple TV a enregistrées dans iCloud avec cet identifiant Apple. Chaque appareil y garde sa plus récente.",
  "No backups in iCloud yet. On the other device: Settings > Backup & devices > Backup & restore > Also save to iCloud.":
      "Aucune sauvegarde dans iCloud pour l’instant. Sur l’autre appareil : Paramètres > Sauvegarde et appareils > Sauvegarde et restauration > Enregistrer aussi dans iCloud.",
  "Backup saved to {path}, but not to iCloud: {error}":
      "Sauvegarde enregistrée dans {path}, mais pas dans iCloud : {error}",
  "Backup folder": "Dossier de sauvegarde",
  "Backups now go to {name}.": "Les sauvegardes vont maintenant dans {name}.",
  "On this device. Choose iCloud Drive, OneDrive or a network share in Files instead.":
      "Sur cet appareil. Choisissez plutôt iCloud Drive, OneDrive ou un partage réseau dans Fichiers.",
  "Also save to iCloud": "Enregistrer aussi dans iCloud",
  "Each backup also goes to your iCloud, so your other Apple devices (Apple TV too) can restore it. iCloud keeps the newest one from this device.":
      "Chaque sauvegarde va aussi dans votre iCloud, pour que vos autres appareils Apple (Apple TV compris) puissent la restaurer. iCloud garde la plus récente de cet appareil.",
  "From a backup your iPhone, iPad or Apple TV saved to iCloud":
      "Depuis une sauvegarde que votre iPhone, iPad ou Apple TV a enregistrée dans iCloud",
  "Switches the TV to the video's frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV's Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again.":
      "Règle le téléviseur sur la fréquence d’images de la vidéo dès qu’elle commence (50 Hz pour les chaînes britanniques et européennes, 24 Hz pour les films), pour des mouvements fluides. Activez aussi Adapter la fréquence d’images dans Réglages > Vidéo et audio > Adapter le contenu de l’Apple TV (tvOS 17 ou plus récent). L’écran devient noir une ou deux secondes pendant le changement ; les chaînes de même fréquence ne changent plus.",
  "Frame rate": "Fréquence d’images",
  "Sound out": "Son envoyé",
  "Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV's home screen when VesperTV is in its top row (Top Shelf).":
      "Reprendre l’écoute, les nouveaux épisodes, votre liste à regarder et vos chaînes favorites au-dessus de l’écran d’accueil de l’Apple TV quand VesperTV est dans la rangée du haut (Top Shelf).",
  "Rename group": "Renommer le groupe",
  "You already have a group named {group}.":
      "Vous avez déjà un groupe nommé {group}.",
  "{group} now holds both groups. Hold OK on it > Use the provider's name to split them.":
      "{group} regroupe maintenant les deux groupes. Maintenez OK dessus > Utiliser le nom du fournisseur pour les séparer.",
  "{group} is now called {name}.": "{group} s’appelle maintenant {name}.",
  "I could not find the group \"{title}\".":
      "Je n’ai pas trouvé le groupe « {title} ».",
  "An AI app wants to rename your group {group} to {name}.":
      "Une app d’IA veut renommer votre groupe {group} en {name}.",
  "No profile": "Aucun profil",
  "Every profile": "Tous les profils",
  "Only this profile ({name})": "Seulement ce profil ({name})",
  "Which profiles get it?": "Quels profils l’auront ?",
  "Only this profile": "Seulement ce profil",
  "This profile": "Ce profil",
  "Already added, now also on for the profiles you picked: {names}":
      "Déjà ajoutés, maintenant activés aussi pour les profils choisis : {names}",
  "Added, off for this profile": "Ajouté, désactivé pour ce profil",
  "{name} was already added for other profiles. It is on for the profiles you picked now.":
      "{name} était déjà ajouté pour d’autres profils. Il est maintenant activé pour les profils choisis.",
  "Always hidden on a Kids profile": "Toujours masqué sur un profil enfant",
  "Groups named XXX, Adult, Porn or 18+ are always hidden on a Kids profile.":
      "Les groupes nommés XXX, Adult, Porn ou 18+ sont toujours masqués sur un profil enfant.",
  "Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player's game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs.":
      "Désactivé, toutes les fonctions sport sont coupées sur cet appareil : l’onglet, le Mode Sports, les matchs sur l’Accueil et sur l’écran d’accueil de la TV, les alertes de buts, les rappels de matchs et les onglets de match du lecteur. Vos ligues, équipes et choix sont conservés. Pour masquer seulement l’onglet, utilisez Paramètres > Interface > Onglets.",
  "Allow {app} to install apps on the next screen, then come back and press this again.":
      "Autorisez {app} à installer des applications sur l’écran suivant, puis revenez et appuyez de nouveau ici.",
  "Downloading…": "Téléchargement…",
  "A recording on the Tuliprox server failed.":
      "Un enregistrement sur le serveur Tuliprox a échoué.",
  "A recording on the Tuliprox server is ready.":
      "Un enregistrement sur le serveur Tuliprox est prêt.",
  "Another device on your account took over this stream.":
      "Un autre appareil de votre compte a repris ce flux.",
  "Channel {id}": "Chaîne {id}",
  "Delete from the server": "Supprimer du serveur",
  "Every {day} at {time}": "Chaque {day} à {time}",
  "Not working right now · tried again in {n} s":
      "Ne fonctionne pas pour l’instant · nouvel essai dans {n} s",
  "On the Tuliprox server": "Sur le serveur Tuliprox",
  "On the Tuliprox server ({server})": "Sur le serveur Tuliprox ({server})",
  "On your own connection now. Pick a source in Sources to switch just for you.":
      "Vous êtes maintenant sur votre propre connexion. Choisissez une source dans Sources pour changer rien que pour vous.",
  "Only a .ts stream can get its own connection. This one plays as HLS.":
      "Seul un flux .ts peut avoir sa propre connexion. Celui-ci est lu en HLS.",
  "Record on the server": "Enregistrer sur le serveur",
  "Record weekly on the server": "Enregistrer chaque semaine sur le serveur",
  "Recording is switched off on this server.":
      "L’enregistrement est désactivé sur ce serveur.",
  "Someone else is watching this channel on the server. Pick \"Your own connection\" in Sources first, then the source.":
      "Quelqu’un d’autre regarde cette chaîne sur le serveur. Choisissez d’abord « Votre propre connexion » dans Sources, puis la source.",
  "Stop it and cancel the ones coming up": "L’arrêter et annuler ceux à venir",
  "Stop weekly recording": "Arrêter l’enregistrement hebdomadaire",
  "Stopping": "Arrêt en cours",
  "The server didn't take the recording.":
      "Le serveur n’a pas accepté l’enregistrement.",
  "The server is already recording as many shows as you are allowed at that time.":
      "Le serveur enregistre déjà autant d’émissions que permis à ce moment-là.",
  "The server is already recording this show.":
      "Le serveur enregistre déjà cette émission.",
  "The server records {title} every week.":
      "Le serveur enregistrera {title} chaque semaine.",
  "The server records {title}.": "Le serveur enregistrera {title}.",
  "The server's disk is full.": "Le disque du serveur est plein.",
  "This Tuliprox version can only record weekly. A one-time recording needs a newer Tuliprox.":
      "Cette version de Tuliprox n’enregistre que chaque semaine. Un enregistrement ponctuel demande un Tuliprox plus récent.",
  "This account may not record on the server.":
      "Ce compte ne peut pas enregistrer sur le serveur.",
  "This show has already ended or has no times in the guide.":
      "Cette émission est déjà terminée ou n’a pas d’horaire dans le guide.",
  "Tuliprox couldn't give this channel its own connection.":
      "Tuliprox n’a pas pu donner sa propre connexion à cette chaîne.",
  "Tuliprox moved this channel to another of its sources.":
      "Tuliprox a passé cette chaîne sur une autre de ses sources.",
  "Tuliprox records it, even with this box off.":
      "Tuliprox l’enregistre, même avec ce boîtier éteint.",
  "Unstable": "Instable",
  "Uses one more provider connection":
      "Utilise une connexion fournisseur de plus",
  "Waiting for a connection": "En attente d’une connexion",
  "Weekly": "Chaque semaine",
  "You have as many weekly recordings on the server as you are allowed.":
      "Vous avez déjà autant d’enregistrements hebdomadaires sur le serveur que permis.",
  "You're the only one watching it on the server: pick the source you want directly.":
      "Vous êtes seul à la regarder sur le serveur : choisissez directement la source voulue.",
  "Your own connection": "Votre propre connexion",
  "Your recording space on the server is full.":
      "Votre espace d’enregistrement sur le serveur est plein.",
  "{n} % reliable": "fiable à {n} %",
  "{title} · every {day} at {time}": "{title} · chaque {day} à {time}",
  "{used} of {cap} used on the server":
      "{used} sur {cap} utilisés sur le serveur",
  "{used} used on the server": "{used} utilisés sur le serveur",
  "Delete from the network folder": "Supprimer du dossier réseau",
  "Gone for every device that uses this folder.":
      "Supprimé pour tous les appareils qui utilisent ce dossier.",
  "Delete {title} from the network folder?":
      "Supprimer {title} du dossier réseau ?",
  "Keep it": "Le garder",
  "Deleted from the network folder.": "Supprimé du dossier réseau.",
  "Couldn't delete it from the network folder.":
      "Impossible de le supprimer du dossier réseau.",
  // Hold OK on a group > Colour… (2026-11-25).
  "Orange": "Orange",
  "Purple": "Violet",
  "Pink": "Rose",
  "No colour": "Aucune couleur",
  "Colour…": "Couleur…",
  "Group colour": "Couleur du groupe",
  // Sports Trak > Find games in hidden groups (2026-11-25).
  "Find games in hidden groups": "Chercher les matchs dans les groupes masqués",
  "Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.":
      "Les chaînes des matchs peuvent aussi venir des groupes en direct que vous avez masqués : un groupe masqué pour garder la télé en ordre garde ses matchs. Les chaînes masquées une à une restent exclues. Jamais sur un profil Enfants. Enregistré pour ce spectateur.",
  // Settings > Appearance > Column lines (2026-11-25).
  "White": "Blanc",
  "Column lines": "Lignes des colonnes",
  // Column lines > Transparent (2026-11-29).
  "Transparent": "Transparent",
  "The colour of the lines between the columns and in the guide. Just for this profile.":
      "La couleur des lignes entre les colonnes et dans le guide. Pour ce profil seulement.",
  // Settings > Appearance > Guide text (2026-12-11).
  "Guide text": "Texte du guide",
  "Theme match": "Comme le thème",
  "The colour of the programme titles and channel names in the Timeline guide. Just for this profile.":
      "La couleur des titres des émissions et des noms de chaînes dans le guide Timeline. Pour ce profil seulement.",
  // Settings > Appearance > Now playing tag (2026-12-11).
  "Now playing tag": "Étiquette « En cours de lecture »",
  "The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.":
      "La couleur de l’étiquette « En cours de lecture » sur l’émission de la chaîne en lecture, dans le guide Timeline. Pour ce profil seulement.",
  "Back {seconds} s": "Reculer de {seconds} s",
  "Ahead {seconds} s": "Avancer de {seconds} s",
  "◀ Rewind": "◀ Reculer",
  "Skip buttons": "Boutons de saut",
  // Player > Speed (movies, episodes, recordings, catch-up).
  "Speed": "Vitesse",
  "Playback speed": "Vitesse de lecture",
  "Surround passthrough sends this sound to your receiver as it is, so the speed can't change. Turn it off in Settings > Playback to change speed.": "La sortie surround transmet ce son tel quel à votre récepteur, la vitesse ne peut donc pas changer. Désactivez-la dans Paramètres > Lecture pour changer la vitesse.",
  "How far one press of the back / ahead buttons and the remote's Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.":
      "Durée d'un saut avec les boutons reculer / avancer et les touches Retour rapide / Avance rapide de la télécommande, sur les films, épisodes, le rattrapage et le direct en pause. En les maintenant, les sauts s'allongent.",
  "Pause & rewind live TV": "Pause et retour en arrière en direct",
  "Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don't have it. Applies from the next channel.":
      "Les chaînes en direct gardent leurs dernières minutes sur cet appareil pendant que vous regardez, sur la même connexion : Pause arrête l'image, pas le flux, et Lecture reprend là où vous étiez. Les boutons reculer / avancer et Retour rapide s'y déplacent (une reprise), EN DIRECT revient au présent. Utilise du stockage pendant le visionnement (environ 2 Go pour 30 minutes d'une chaîne HD, effacé au changement de chaîne); avec peu d'espace libre, environ 30 secondes sont gardées en mémoire. Les chaînes au format HLS (.m3u8) ne l'ont pas. S'applique à partir de la prochaine chaîne.",
  "The update to {version} didn't install: this device still has the version above. Try again; if it fails again, free some storage or install it with the Downloader app.":
      "La mise à jour {version} ne s'est pas installée : cet appareil a toujours la version ci-dessus. Réessayez; si elle échoue encore, libérez de l'espace ou installez-la avec l'application Downloader.",
  "Episodes": "Épisodes",
  "Up/Down: browse · Left/Right: season · OK: play · Back: close":
      "Haut/Bas : parcourir · Gauche/Droite : saison · OK : lire · Retour : fermer",
  "Up/Down: browse · OK: play · Back: close":
      "Haut/Bas : parcourir · OK : lire · Retour : fermer",
  "Select more groups…": "Sélectionner d'autres groupes…",
  "Colour for {count} groups": "Couleur pour {count} groupes",
  "Choose a colour ({count})": "Choisir une couleur ({count})",
  "OK: tick · Back: cancel · Right: choose the colour":
      "OK : cocher · Retour : annuler · Droite : choisir la couleur",
  "My groups": "Mes groupes",
  "Skip": "Saut",

  // Media Hub: a source that found torrent links only (no debrid service).

  // Trailers: YouTube's bot check refused this connection (a VPN).

  // Live group styles + the Favourites / History / Catch-up hold menu (2026-11-26).
  "Live styles…": "Styles animés…",
  "Live styles": "Styles animés",
  "Live style for {count} groups": "Style animé pour {count} groupes",
  "Getting live styles…": "Récupération des styles animés…",
  "Couldn't get the live styles. Check the connection and try again.":
      "Impossible de récupérer les styles animés. Vérifiez la connexion et réessayez.",
  "Seasonal": "Saisons et fêtes",
  "Fun": "Ludique",
  "Clear favourites…": "Vider les favoris…",
  "Delete watched history…": "Supprimer l’historique…",

  // Your live styles (import your own, 2026-11-27).
  "Your live styles": "Vos styles animés",
  "Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….":
      "Des fonds animés pour les groupes, faits par vous : ajoutez-les par un lien ou depuis votre téléphone, puis choisissez-les dans Couleur… > Styles animés….",
  "Scan this code with your phone camera and paste a link to your style file, or the style itself — it appears here for you to check and import.":
      "Scannez ce code avec l’appareil photo de votre téléphone et collez le lien de votre fichier de style, ou le style lui-même — il apparaît ici pour que vous le vérifiiez et l’importiez.",
  "1 style imported. Hold OK on a group > Colour… > Live styles… to use it.":
      "1 style importé. Maintenez OK sur un groupe > Couleur… > Styles animés… pour l’utiliser.",
  "{n} styles imported. Hold OK on a group > Colour… > Live styles… to use them.":
      "{n} styles importés. Maintenez OK sur un groupe > Couleur… > Styles animés… pour les utiliser.",
  "{n} left out: nothing this version can draw.":
      "{n} laissé(s) de côté : rien que cette version sache dessiner.",
  "Could not download the style file ({error}).":
      "Impossible de télécharger le fichier de style ({error}).",
  "This is too big for a style file.":
      "C’est trop gros pour un fichier de style.",
  "No style in it can be drawn: check the shapes and motions it uses.":
      "Aucun style ne peut y être dessiné : vérifiez les formes et les mouvements utilisés.",
  "This is not a live style. Paste a link to a style file or the style itself.":
      "Ce n’est pas un style animé. Collez le lien d’un fichier de style ou le style lui-même.",
  "It came from a link with {n} styles: they all go (the link would bring it back).":
      "Il vient d’un lien qui contient {n} styles : ils partent tous (le lien le ramènerait).",
  "Make your own moving backgrounds for groups and bring them in here: a link to a style file, or the style itself.":
      "Créez vos propres fonds animés pour les groupes et ajoutez-les ici : le lien d’un fichier de style, ou le style lui-même.",
  "How to make one, with a starter file: {address}. An AI app connected to VesperTV can also make one for you.":
      "Comment en faire un, avec un fichier de départ : {address}. Une app d’IA connectée à VesperTV peut aussi en créer un pour vous.",
  "Link or style": "Lien ou style",
  "No styles of your own yet.": "Aucun style à vous pour l’instant.",
  "Your styles": "Vos styles",
  "OK on a style removes it.": "OK sur un style le supprime.",
  "Your own styles…": "Vos propres styles…",
  // Trakt & Simkl: an account per profile; the phone's Connect window.
  "Connected as {name} ({profiles}) — press OK for options":
      "Connecté en tant que {name} ({profiles}) — OK pour les options",
  "Each profile can have its own account: connect it while that profile is in use.":
      "Chaque profil peut avoir son propre compte : connectez-le pendant que ce profil est utilisé.",
  "Use {name} ({profiles})": "Utiliser {name} ({profiles})",
  "Sign in with another account": "Se connecter avec un autre compte",
  "Profiles: {profiles}": "Profils : {profiles}",
  "Use another account on this profile":
      "Utiliser un autre compte sur ce profil",
  "Every profile that uses it is disconnected: {profiles}.":
      "Tous les profils qui l’utilisent sont déconnectés : {profiles}.",
  "Copied":
      "Copié",
  "Copy code":
      "Copier le code",
  "Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.":
      "Rien sur le serveur Tuliprox pour l'instant. Maintenez OK sur une chaîne en direct et choisissez Enregistrer sur le serveur.",
  // Pause & rewind live TV on computers / iPhone / Apple TV (mpv).
  "Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.":
      "Les chaînes en direct gardent leurs dernières minutes sur cet appareil pendant que vous regardez en plein écran, sur la même connexion : Pause arrête l'image, pas le flux, et Lecture reprend là où vous étiez. Les boutons reculer / avancer s'y déplacent, EN DIRECT revient au présent; avec une télécommande, Haut depuis les boutons atteint la ligne du temps (Gauche / Droite, puis OK). Utilise du stockage pendant le visionnement : la copie grossit tant que la chaîne joue (environ 3 Go par heure pour une chaîne HD) jusqu'à {gb} Go sur cet appareil, puis la chaîne se rouvre en direct un instant. Elle est effacée au changement de chaîne ou à l'arrêt. S'applique à partir de la prochaine chaîne.",

  // Multiview presets (2026-11-28).
  "Presets": "Préréglages",
  "Multiview presets": "Préréglages Multivue",
  "Save these screens as a preset": "Enregistrer ces écrans comme préréglage",
  "No presets yet. Save the screens on show to bring them back in one step.":
      "Aucun préréglage. Enregistrez les écrans affichés pour les retrouver en une étape.",
  "Hold a preset to rename, replace or delete it":
      "Maintenez un préréglage pour le renommer, le remplacer ou le supprimer",
  "Replace with these screens": "Remplacer par ces écrans",
  "Rename preset": "Renommer le préréglage",
  "Preset name": "Nom du préréglage",
  "Saved as a preset: {name}": "Enregistré comme préréglage : {name}",
  "Replace which preset?": "Remplacer quel préréglage?",
  "You can keep 5 presets. Pick the one these screens replace.":
      "Vous pouvez garder 5 préréglages. Choisissez celui que ces écrans remplacent.",
  "{n} of this preset's channels weren't found":
      "{n} chaînes de ce préréglage sont introuvables",
  "This preset's channels weren't found":
      "Les chaînes de ce préréglage sont introuvables",
  "1 screen": "1 écran",
  "{n} screens": "{n} écrans",
  // Search: one result per movie / show, its copies in "Choose a source".
  "Choose a source · {n} available":
      "Choisir une source · {n} disponibles",
  // Subtitle style (2026-11-29).
  "Subtitle style":
      "Style des sous-titres",
  "Subtitle background":
      "Fond des sous-titres",
  "Subtitle colour":
      "Couleur des sous-titres",
  "Subtitle font":
      "Police des sous-titres",
  "Black box":
      "Boîte noire",
  "Faded box":
      "Boîte estompée",
  "Outline only":
      "Contour seul",
  "Shadow only":
      "Ombre seule",
  "Serif":
      "Avec empattements",
  "Monospace":
      "Chasse fixe",
  "Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player's Subtitles menu.":
      "Sous-titres texte et sous-titres codés, sur cet appareil. Les sous-titres en image (DVB, PGS) gardent leur propre style. Aussi dans le menu Sous-titres du lecteur.",
  // Media Hub: Search again (Discord, 2026-11-27).
  "Search again":
      "Rechercher à nouveau",
  "Slow add-ons often answer the second time.":
      "Les extensions lentes répondent souvent la deuxième fois.",
  "OK: search again · Back: close":
      "OK : rechercher à nouveau · Retour : fermer",
  // Open by itself (Settings > Startup, 2026-11-27).
  "Open by itself":
      "Ouverture automatique",
  "Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.":
      "Ouvre {app} au démarrage du boîtier, ou aussi à sa sortie de veille. Il s'ouvre comme d'habitude : Ouvrir sur et Reprendre la dernière chaîne décident où.",
  "When the box starts":
      "Au démarrage du boîtier",
  "After a restart or a power cut.":
      "Après un redémarrage ou une coupure de courant.",
  "When the box starts or wakes up":
      "Au démarrage ou à la sortie de veille",
  "Waking up needs the free remote buttons add-on.":
      "La sortie de veille demande le module gratuit des boutons de la télécommande.",
  "Done: {app} opens by itself when the box starts or wakes up.":
      "C'est fait : {app} s'ouvre tout seul au démarrage du boîtier ou à sa sortie de veille.",
  "Done: {app} opens by itself when the box starts.":
      "C'est fait : {app} s'ouvre tout seul au démarrage du boîtier.",
  "Waking up needs the add-on":
      "La sortie de veille demande le module",
  "Android doesn't tell a sleeping app that the box woke up. The free \"{name}\" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android's Accessibility settings.":
      "Android ne prévient pas une appli endormie que le boîtier s'est réveillé. Le module gratuit « {name} », lui, le peut : il ouvre {app} quand le boîtier se réveille ou démarre. Installez-le, puis activez-le dans les paramètres d'accessibilité d'Android.",
  "Install the add-on":
      "Installer le module",
  "Update the add-on":
      "Mettre à jour le module",
  "This needs the newest \"{name}\" add-on: it opens {app} when the box wakes up or starts.":
      "Il faut la dernière version du module « {name} » : il ouvre {app} quand le boîtier se réveille ou démarre.",
  "Turn on the add-on":
      "Activer le module",
  "Turn on \"{name}\" in Android's Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.":
      "Activez « {name} » dans les paramètres d'accessibilité d'Android. Si Android parle de paramètre restreint, autorisez d'abord les paramètres restreints dans les infos de l'appli. Boutons de la télécommande propose les deux.",
  "Open Remote buttons":
      "Ouvrir Boutons de la télécommande",
  "Allow Display over other apps":
      "Autoriser l'affichage par-dessus d'autres applis",
  "To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.":
      "Pour s'ouvrir tout seul après un redémarrage, {app} doit être autorisé à s'afficher par-dessus d'autres applis : activez-le pour {app} sur l'écran suivant. Le module gratuit des boutons de la télécommande peut l'ouvrir à la place.",
  "Open the setting":
      "Ouvrir le réglage",
  "One more step":
      "Encore une étape",
  "This box hides Android's Display over other apps page. The free \"{name}\" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.":
      "Ce boîtier cache la page Android « Afficher par-dessus d'autres applis ». Le module gratuit « {name} » ouvre {app} à la place : Paramètres > Sauvegarde et appareils > Boutons de la télécommande.",
  // Settings > Sync > Devices on this sync (2026-11-29).
  "Devices on this sync":
      "Appareils de cette synchro",
  "{used} of {max} places used. A device unused for 30 days frees its place on its own.":
      "{used} places utilisées sur {max}. Un appareil inutilisé pendant 30 jours libère sa place tout seul.",
  "Remove one to make room for this device.":
      "Retirez-en un pour faire de la place à cet appareil.",
  "A device without a name":
      "Un appareil sans nom",
  "Its name shows once it has VesperTV 1.0.74 or newer.":
      "Son nom s'affiche dès qu'il a VesperTV 1.0.74 ou plus récent.",
  "Remove {name}":
      "Retirer {name}",
  "It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.":
      "Il arrête de synchroniser et sa place se libère. Ce qu'il contient y reste. Pour le synchroniser de nouveau, reliez-le avec un nouveau code.",
  "Another device removed this one from the sync. Link it again to sync.":
      "Un autre appareil a retiré celui-ci de la synchro. Reliez-le de nouveau pour synchroniser.",
  "Last synced: {time}":
      "Dernière synchro : {time}",
  // Settings > Appearance > Look > Main tabs (2026-11-29).
  "Main tabs":
      "Onglets principaux",
  "Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile.":
      "Où se trouvent les onglets principaux : la colonne à gauche, ou une pilule en haut (Paramètres, MAJ du contenu, Vesper AI et Quitter sont dans son Plus). La pilule peut rester affichée ou se replier pendant que vous naviguez : Haut la fait revenir. Pour ce profil seulement.",
  "Left column":
      "Colonne à gauche",
  "Top pill":
      "Pilule en haut",
  "Top pill, slides away":
      "Pilule en haut, se replie",
  // Group Management > Use your phone.
  "Use your phone":
      "Utiliser votre téléphone",
  "Sort the groups on your phone":
      "Classer les groupes sur votre téléphone",
  "Choose on your phone":
      "Choisir sur votre téléphone",
  "Scan the code with your phone: the playlist editor opens on these groups (Live TV, Movies and TV Shows at the top). Hide, show and move them, then press Save groups there: they change here at once.":
      "Scannez le code avec votre téléphone : l'éditeur de liste s'ouvre sur ces groupes (Live TV, Movies et TV Shows en haut). Masquez, affichez et déplacez-les, puis appuyez sur Save groups : ils changent ici aussitôt.",
  "When you are done, press Confirm here to save the playlist and download the groups you kept.":
      "Quand vous avez terminé, appuyez sur Confirmer ici pour enregistrer la liste et télécharger les groupes gardés.",
  "Same Wi-Fi or network as this device. The phone stays connected until you leave Group Management.":
      "Même Wi-Fi ou réseau que cet appareil. Le téléphone reste connecté jusqu'à ce que vous quittiez la Gestion des groupes.",
  // Settings > Faster downloads: any file that comes in slower than it plays (2026-11-29).
  "Unlimited": "Illimité",
  "Faster downloads: Media Hub":
      "Téléchargement plus rapide : Media Hub",
  "Movies and episodes from your Media Hub sources load over up to 3 connections at once when one connection is slower than they play, so a slow server doesn't freeze the picture.":
      "Les films et épisodes de vos sources Media Hub se chargent sur jusqu'à 3 connexions à la fois quand une seule est plus lente que la lecture, pour qu'un serveur lent ne fige pas l'image.",
  "Your provider allows 1 connection. A second one would cut the movie, so this stays off.":
      "Votre fournisseur permet 1 connexion. Une deuxième couperait le film, donc ceci reste désactivé.",
  "A heavy movie can take up to {n} of your provider's connections at once. If someone else uses the same account, a stream can be cut.":
      "Un film lourd peut prendre jusqu'à {n} des connexions de votre fournisseur à la fois. Si quelqu'un d'autre utilise le même compte, un flux peut être coupé.",
  "VesperTV can't see how many connections your provider allows. Only turn it on if it allows more than one.":
      "VesperTV ne peut pas voir combien de connexions votre fournisseur permet. Ne l'activez que s'il en permet plus d'une.",
  "Stays on 1 connection: {names}.":
      "Reste sur 1 connexion : {names}.",
  "Off for {names}: 1 connection":
      "Désactivé pour {names} : 1 connexion",
  "Faster downloads: IPTV":
      "Téléchargement plus rapide : IPTV",
  "Big movies and episodes from your playlists load over up to 3 connections at once. Only turn it on if your provider allows more than one connection: with one, it cuts the movie.":
      "Les gros films et épisodes de vos listes se chargent sur jusqu'à 3 connexions à la fois. Ne l'activez que si votre fournisseur permet plus d'une connexion : avec une seule, il coupe le film.",
  // Data pool overlay (Settings > Advanced).
  "Data pool overlay":
      "Superposition du Data pool",
  "Download speed and stream numbers in a corner":
      "Vitesse de téléchargement et données du flux dans un coin",
  "Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.":
      "Garde les lignes cochées ci-dessous dans un coin du lecteur pendant qu'une chaîne, un film ou un épisode joue : la vitesse réelle à laquelle votre fournisseur envoie le flux, ce dont le flux a besoin, les données utilisées et la mémoire tampon. Quand la vitesse de téléchargement reste sous ce dont le flux a besoin, elle passe à l'ambre : le fournisseur ou la connexion est trop lent pour ce flux, et il va s'arrêter pour charger.",
  "Overlay corner":
      "Coin de la superposition",
  "Top left":
      "En haut à gauche",
  "Top right":
      "En haut à droite",
  "Bottom left":
      "En bas à gauche",
  "Bottom right":
      "En bas à droite",
  "Overlay transparency":
      "Transparence de la superposition",
  "How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.":
      "Quelle part de l'image se voit à travers le fond de la superposition. 100 % : seulement le texte, avec une ombre.",
  "Download speed":
      "Vitesse de téléchargement",
  "How fast the provider sends it (last 5 s)":
      "La vitesse à laquelle le fournisseur l'envoie (5 dernières s)",
  "Bitrate":
      "Débit",
  "The bitrate the stream plays at":
      "Le débit auquel le flux joue",
  "Data used":
      "Données utilisées",
  "Downloaded since the stream started":
      "Téléchargé depuis le début du flux",
  "Seconds of video ready ahead":
      "Secondes de vidéo prêtes d'avance",
  "Resolution, frame rate and codec":
      "Résolution, fréquence d'images et codec",
  "Codec and channels":
      "Codec et canaux",
  "Frames the device could not show in time":
      "Images que l'appareil n'a pas pu afficher à temps",
  "Reconnects":
      "Reconnexions",
  "Dropped connections the player opened again":
      "Connexions perdues que le lecteur a rouvertes",
  "A line of the Data pool overlay.":
      "Une ligne de la superposition du Data pool.",
  "{count} connections":
      "{count} connexions",
  "buffer full":
      "tampon plein",
  "(file average)":
      "(moyenne du fichier)",
  "(declared)":
      "(déclaré)",
  // Data pool overlay: the player's button + size.
  "Hide overlay":
      "Masquer la superposition",
  "Show overlay":
      "Afficher la superposition",
  "While it is on, the player has a Hide overlay / Show overlay button.":
      "Quand elle est activée, le lecteur a un bouton Masquer / Afficher la superposition.",
  "Overlay size":
      "Taille de la superposition",
  "How big the overlay's text is: 100 % is the usual size.":
      "La taille du texte de la superposition : 100 % est la taille habituelle.",
  "Show / hide the Data pool overlay":
      "Afficher / masquer la superposition du Data pool",
  // Media Hub > Movies > What's New (digital releases).
  "Movies out on digital in the last 30 days":
      "Films sortis en numérique ces 30 derniers jours",
  // What's New spotlight (Media Hub / Home).
  "TV Show":
      "Série",
  "New series":
      "Nouvelle série",
  "New season {n}":
      "Nouvelle saison {n}",
  "More info":
      "Plus d'infos",
  "What's New on Home":
      "Nouveautés sur l'Accueil",
  "A slideshow of new movies and shows":
      "Un diaporama de nouveaux films et séries",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons.":
      "Le diaporama Nouveautés du Media Hub en haut de l'Accueil : les films tout juste sortis en numérique (location, achat ou streaming) et les séries avec une nouvelle saison, les plus regardés d'abord. Lire ou Plus d'infos sur chacun ; ils jouent avec vos extensions de flux du Media Hub.",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.":
      "Le diaporama Nouveautés du Media Hub en haut de l'Accueil : les films tout juste sortis en numérique (location, achat ou streaming) et les séries avec une nouvelle saison, les plus regardés d'abord. Lire ou Plus d'infos sur chacun ; ils jouent depuis votre propre serveur multimédia.",
  // Select… > Hide + the History group switch.
  "History group":
      "Groupe Historique",
  "The TV tab's History row (the channels you watched last). Each profile has its own.":
      "La ligne Historique de l'onglet TV (les dernières chaînes regardées). Chaque profil a la sienne.",
  "Hide History group":
      "Masquer le groupe Historique",
  "Hide these channels":
      "Masquer ces chaînes",
  "{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels":
      "{count} masquées — retrouvez-les dans Paramètres > Gestion des listes > Chaînes masquées",
  // Catch-up picked again in the guide: where it was left.
  "Resumed at {time}": "Reprise à {time}",
  // Free guides by country (epgshare01).
  "Up to {count} extra guides per playlist.":
      "Jusqu'à {count} guides supplémentaires par liste.",
  "Remove this guide from the playlist? The channels it filled go back to no guide.":
      "Retirer ce guide de la liste ? Les chaînes qu'il remplissait n'auront plus de guide.",
  "Free guides by country":
      "Guides gratuits par pays",
  "The list of free guides did not answer. Try again later.":
      "La liste des guides gratuits ne répond pas. Réessayez plus tard.",
  "Reading the list of free guides…":
      "Lecture de la liste des guides gratuits…",
  "Added":
      "Ajouté",
  "{count} channels without a guide":
      "{count} chaînes sans guide",
  "Fill the channels that have no guide with free guides from {site}, a free site run on donations. VesperTV links your channels to their channels by name. A guide only fills the channels no earlier guide fills.":
      "Remplissez les chaînes sans guide avec des guides gratuits de {site}, un site gratuit financé par des dons. VesperTV associe vos chaînes aux leurs par leur nom. Un guide ne remplit que les chaînes qu'aucun guide précédent ne remplit.",
  "Add the ticked guides ({count})":
      "Ajouter les guides cochés ({count})",
  "Suggested for this playlist":
      "Suggérés pour cette liste",
  "Added to this playlist":
      "Ajoutés à cette liste",
  "Networks and sports":
      "Réseaux et sports",
  "Linking your channels…":
      "Association de vos chaînes…",
  "Loading the programmes…":
      "Chargement des programmes…",
  "Downloading the guides…":
      "Téléchargement des guides…",
  "This can take a few minutes. You can leave this page: it carries on.":
      "Cela peut prendre quelques minutes. Vous pouvez quitter cette page : ça continue.",
  "Adding the guides did not work: {error}":
      "L'ajout des guides n'a pas fonctionné : {error}",
  "No channel was linked: the names in these guides did not match your channels.":
      "Aucune chaîne n'a été associée : les noms de ces guides ne correspondent pas à vos chaînes.",
  "{count} channels now have a guide.":
      "{count} chaînes ont maintenant un guide.",
  "{count} more might be a match: link them yourself in EPG Matching (the next tab).":
      "{count} autres pourraient correspondre : associez-les vous-même dans Assoc. du guide (l'onglet suivant).",
  "Not downloaded: {names}. They are tried again at the next guide update.":
      "Non téléchargés : {names}. Nouvel essai à la prochaine mise à jour du guide.",
  "An AI app wants to add {count} free guides.":
      "Une app d'IA veut ajouter {count} guides gratuits.",
  "An AI app wants to remove {count} free guides.":
      "Une app d'IA veut retirer {count} guides gratuits.",
  "Your provider refused this channel: too many connections on this account. Still trying to reconnect...":
      "Votre fournisseur a refusé cette chaîne : trop de connexions sur ce compte. Nouvelle tentative de connexion…",
  "Your provider refused this channel (HTTP {code}). The account may be in use on another device, expired or blocked. Still trying to reconnect...":
      "Votre fournisseur a refusé cette chaîne (HTTP {code}). Le compte est peut-être utilisé sur un autre appareil, expiré ou bloqué. Nouvelle tentative de connexion…",
  "Your provider doesn't have this channel any more (HTTP {code}). Still trying to reconnect...":
      "Votre fournisseur n'a plus cette chaîne (HTTP {code}). Nouvelle tentative de connexion…",
  // Speed test (2026-11-30).
  "Speed test":
      "Test de vitesse",
  "How fast your internet and your provider are":
      "La vitesse de votre internet et de votre fournisseur",
  "Tests this device's internet, then your provider on one of your live channels. Whatever is playing stops during the test.":
      "Teste l'internet de cet appareil, puis votre fournisseur sur une de vos chaînes en direct. Ce qui joue s'arrête pendant le test.",
  "See how fast this device's internet is, and how fast your provider sends one of your channels.":
      "Voyez la vitesse de l'internet de cet appareil, et à quelle vitesse votre fournisseur envoie une de vos chaînes.",
  "Whatever is playing stops during the test. The internet part uses Cloudflare's free speed test: about 10 seconds, up to 300 MB on a fast line.":
      "Ce qui joue s'arrête pendant le test. La partie internet utilise le test de vitesse gratuit de Cloudflare : environ 10 secondes, jusqu'à 300 Mo sur une connexion rapide.",
  "Start the test":
      "Lancer le test",
  "Test again":
      "Refaire le test",
  "Channel: {name}":
      "Chaîne : {name}",
  "Choose the channel to test":
      "Choisir la chaîne à tester",
  "Play a live channel once to test your provider too.":
      "Regardez une chaîne en direct une fois pour tester aussi votre fournisseur.",
  "Testing the internet...":
      "Test de l'internet...",
  "Testing {name}...":
      "Test de {name}...",
  "Internet":
      "Internet",
  "Ping {n} ms":
      "Ping {n} ms",
  "Enough for 4K":
      "Assez pour la 4K",
  "Enough for HD, not 4K":
      "Assez pour la HD, pas pour la 4K",
  "Enough for SD only":
      "Assez pour la SD seulement",
  "Too slow for most channels":
      "Trop lent pour la plupart des chaînes",
  "Your provider":
      "Votre fournisseur",
  "Keeps up: this channel comes in faster than it plays.":
      "Suit le rythme : cette chaîne arrive plus vite qu'elle ne joue.",
  "Just keeps up: a busy moment could make it buffer.":
      "Suit tout juste : un moment chargé pourrait la faire mettre en mémoire tampon.",
  "Too slow: this channel comes in slower than it plays, so it will buffer.":
      "Trop lent : cette chaîne arrive moins vite qu'elle ne joue, elle va se mettre en mémoire tampon.",
  "Needs {need} Mbit/s, came in at {got} Mbit/s":
      "Demande {need} Mbit/s, reçue à {got} Mbit/s",
  "Came in at {n} Mbit/s. VesperTV can't tell what this channel needs (not MPEG-TS or HLS).":
      "Reçue à {n} Mbit/s. VesperTV ne peut pas savoir ce dont cette chaîne a besoin (ni MPEG-TS ni HLS).",
  "Started in {s} s":
      "Démarrée en {s} s",
  "The provider refused the channel (HTTP {code}). If your subscription allows one connection, make sure nothing else is playing on it.":
      "Le fournisseur a refusé la chaîne (HTTP {code}). Si votre abonnement permet une seule connexion, vérifiez que rien d'autre ne joue dessus.",
  "The provider answered but sent no picture.":
      "Le fournisseur a répondu mais n'a envoyé aucune image.",
  "The provider didn't answer.":
      "Le fournisseur n'a pas répondu.",
  "Skipped: a recording is using your provider connection.":
      "Ignoré : un enregistrement utilise la connexion de votre fournisseur.",
  "Couldn't reach the speed test server. Check the internet connection.":
      "Impossible de joindre le serveur du test de vitesse. Vérifiez la connexion internet.",
  "All good: your internet and your provider keep up with this channel.":
      "Tout va bien : votre internet et votre fournisseur suivent le rythme de cette chaîne.",
  "Your internet is fast enough: the slow part is your provider (or the way to its server).":
      "Votre internet est assez rapide : c'est votre fournisseur (ou le chemin jusqu'à son serveur) qui est lent.",
  "Your internet is too slow for this channel.":
      "Votre internet est trop lent pour cette chaîne.",
  "Cloudflare's speed test is pausing this connection after too many tests. Try again in {n} min.":
      "Le test de vitesse de Cloudflare met cette connexion en pause après trop de tests. Réessayez dans {n} min.",
  "Media Hub rows": "Rangées du Media Hub",
  "Your categories": "Vos catégories",
  "No trailer found for this title.":
      "Aucune bande-annonce trouvée pour ce titre.",
  "On digital {date}": "En numérique depuis le {date}",
  // What's New slideshow switch (Media Hub, phones too).
  "What's New slideshow":
      "Diaporama Nouveautés",
  "The slideshow of new movies and shows at the top of the Media Hub's Movies and TV Shows. Off: they open on their rows.":
      "Le diaporama des nouveaux films et séries en haut de Films et Séries dans le Media Hub. Désactivé : ils s'ouvrent sur leurs rangées.",
  // Sync on your own Tuliprox (Tuliprox 3.3.215+).
  "Couldn't reach your Tuliprox server ({host}). Check this device's internet connection and try again.":
      "Impossible de joindre votre serveur Tuliprox ({host}). Vérifiez la connexion Internet de cet appareil et réessayez.",
  "Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV's server, or ask the server's owner to turn it on again.":
      "Votre serveur Tuliprox ({host}) a désactivé la synchro Vesper pour cet utilisateur de playlist. Ramenez la synchro sur le serveur de VesperTV, ou demandez au propriétaire du serveur de la réactiver.",
  "Your Tuliprox server ({host}) refused the playlist's sign-in. Check the playlist's user name and password, or move the sync back to VesperTV's server.":
      "Votre serveur Tuliprox ({host}) a refusé la connexion de la playlist. Vérifiez le nom d'utilisateur et le mot de passe de la playlist, ou ramenez la synchro sur le serveur de VesperTV.",
  "Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV's server.":
      "Votre serveur Tuliprox ({host}) n'a plus de place pour la synchro. Libérez de l'espace dessus, ou ramenez la synchro sur le serveur de VesperTV.",
  "Kept on VesperTV's server (up to {max} devices).":
      "Gardée sur le serveur de VesperTV (jusqu'à {max} appareils).",
  "Kept on your Tuliprox server ({host}), no device limit.":
      "Gardée sur votre serveur Tuliprox ({host}), sans limite d'appareils.",
  "Move the sync back to VesperTV's server":
      "Ramener la synchro sur le serveur de VesperTV",
  "Move the sync to your Tuliprox server":
      "Déplacer la synchro sur votre serveur Tuliprox",
  "VesperTV's server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.":
      "Le serveur de VesperTV accepte jusqu'à {max} appareils. Vos appareils suivent à leur prochaine synchro ; au-delà de {max}, un appareil arrête de se synchroniser jusqu'à ce qu'un autre soit retiré.",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can't read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they're updated.":
      "Vos appareils suivent à leur prochaine synchro, sans limite d'appareils. Tout continue de se synchroniser : toutes les playlists, Tuliprox ou non. Votre Tuliprox ({host}) ne stocke que les données scellées : il ne peut pas les lire. Les appareils sous VesperTV 1.0.74 ou plus ancien restent sur l'ancienne copie jusqu'à leur mise à jour.",
  "Where should the sync live?":
      "Où garder la synchro ?",
  "Your Tuliprox server":
      "Votre serveur Tuliprox",
  "{host} · no device limit. It stores your data sealed: it can't read it.":
      "{host} · sans limite d'appareils. Il stocke vos données scellées : il ne peut pas les lire.",
  "VesperTV's server":
      "Le serveur de VesperTV",
  "Up to {max} devices.":
      "Jusqu'à {max} appareils.",
  "{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.":
      "{used} appareils sur cette synchro. Votre serveur Tuliprox n'a pas de limite d'appareils. Un appareil inutilisé pendant 30 jours disparaît tout seul.",
  // Network folder on Apple TV / iPhone (2026-12-01).
  "Watch what another device records or downloads to a shared folder":
      "Regardez ce qu'un autre appareil enregistre ou télécharge dans un dossier partagé",
  "No folder with that name in the shared folder":
      "Aucun dossier à ce nom dans le dossier partagé",
  "This computer only accepts SMB 3, which VesperTV can't use on this device yet":
      "Cet ordinateur n'accepte que SMB 3, que VesperTV ne peut pas encore utiliser sur cet appareil",
  "Saved. Its videos show in Recordings.":
      "Enregistré. Ses vidéos apparaissent dans Enregistrements.",
  "Watch what another VesperTV device (an Android box) records or downloads to a shared folder on a computer or NAS. Use the same folder, user name and password as on that device.":
      "Regardez ce qu'un autre appareil VesperTV (un boîtier Android) enregistre ou télécharge dans un dossier partagé sur un ordinateur ou un NAS. Utilisez le même dossier, nom d'utilisateur et mot de passe que sur cet appareil.",
  "The user name and password stay on this device. The videos show in Recordings > On the network folder.":
      "Le nom d'utilisateur et le mot de passe restent sur cet appareil. Les vidéos apparaissent dans Enregistrements > Dans le dossier réseau.",
  "Folder inside it":
      "Dossier à l'intérieur",

  // Media Hub usenet streams (UsenetStreams).
  // Data pool: Rebuffers (GitHub #32).
  "Rebuffers": "Arrêts de tampon",
  "Times the picture stopped to buffer on this channel, and for how long":
      "Nombre de fois où l’image s’est arrêtée pour se mettre en mémoire tampon sur cette chaîne, et pendant combien de temps",
  "On this profile only ({name}). Each profile has its own switch; off on every profile frees the account's stream slot.":
      "Sur ce profil seulement ({name}). Chaque profil a son propre interrupteur ; désactivée sur tous les profils, elle libère la connexion du compte.",
  "This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.":
      "Cette liste est désactivée pour ce profil — activez-la dans Paramètres > Gestion des listes pour regarder.",
  // Settings > Appearance > Live TV > Your provider's channel numbers.
  "Your provider's channel numbers": "Numéros de chaîne de votre fournisseur",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote's number keys to change channel. A playlist without numbers counts its rows.":
      "Les numéros que votre fournisseur ou serveur (comme Tuliprox ou Dispatcharr) donne à ses chaînes, ou les vôtres depuis l'Éditeur de playlist, dans le guide. Tapez-en un avec les touches numériques de la télécommande pour changer de chaîne. Une liste sans numéros compte ses lignes.",
  "No channel {n}": "Aucune chaîne {n}",
  // Catch-up group: the day button beside the guide's search button.
  "Go to a day": "Aller à un jour",
  "{day}: pick a time": "{day} : choisissez une heure",
  // Radio screen (a channel with sound and no picture).
  "Radio": "Radio",
  // Sync on a Dispatcharr (2026-12-02).
  "Couldn't reach your Dispatcharr server ({host}). Check this device's internet connection and try again.":
      "Impossible de joindre votre serveur Dispatcharr ({host}). Vérifiez la connexion Internet de cet appareil et réessayez.",
  "Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV's server.":
      "Votre serveur Dispatcharr ({host}) n'a pas de stockage de données d'applications : il faut Dispatcharr 0.33 ou plus récent. Mettez Dispatcharr à jour, ou gardez la synchro sur le serveur de VesperTV.",
  "Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV's server, then move it to Dispatcharr again.":
      "Votre serveur Dispatcharr ({host}) a refusé la connexion que VesperTV garde pour la synchro. Ramenez la synchro sur le serveur de VesperTV, puis déplacez-la de nouveau sur Dispatcharr.",
  "Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app's data in Dispatcharr (Users, App Data), or keep the sync on VesperTV's server.":
      "Votre utilisateur Dispatcharr sur {host} n'a plus de place pour les données d'applications ({size} nécessaires, {limit} libres). Effacez les données d'une autre application dans Dispatcharr (Utilisateurs, App Data), ou gardez la synchro sur le serveur de VesperTV.",
  "Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV's server. Dispatcharr's admin may be able to raise the limit.":
      "Votre synchro fait {size}, et votre serveur Dispatcharr ({host}) garde jusqu'à {limit} par application. Elle reste sur le serveur de VesperTV. L'administrateur de Dispatcharr peut peut-être augmenter la limite.",
  "Move the sync to your Dispatcharr server":
      "Déplacer la synchro sur votre serveur Dispatcharr",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can't read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV's server on its own. Devices on an older VesperTV stay on the old copy until they're updated.":
      "Vos appareils suivent à leur prochaine synchro, sans limite d'appareils. Tout continue de se synchroniser : chaque liste de lecture. Votre Dispatcharr ({host}) ne garde que les données scellées dans ses données d'applications : il ne peut pas les lire. Dispatcharr garde une quantité limitée par application (128 Ko sauf si son administrateur l'a augmentée) : si la synchro dépasse cette limite, elle revient d'elle-même sur le serveur de VesperTV. Les appareils avec une ancienne version de VesperTV restent sur l'ancienne copie jusqu'à leur mise à jour.",
  "Kept on your Dispatcharr server ({host}), no device limit.":
      "Gardée sur votre serveur Dispatcharr ({host}), sans limite d'appareils.",
  "The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV's server. Your devices follow at their next sync.":
      "La synchro a dépassé ce que votre serveur Dispatcharr ({host}) garde pour une application ({limit}) : elle est revenue sur le serveur de VesperTV. Vos appareils suivent à leur prochaine synchro.",
  "{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.":
      "{used} appareils sur cette synchro. Votre serveur Dispatcharr n'a pas de limite d'appareils. Chaque appareil indique quand il a envoyé un changement pour la dernière fois.",
  "Your Dispatcharr server ({host}) doesn't let this device's network in (Dispatcharr's Network Access settings). Allow it there, or keep the sync on VesperTV's server.":
      "Votre serveur Dispatcharr ({host}) ne laisse pas entrer le réseau de cet appareil (réglages Network Access de Dispatcharr). Autorisez-le là, ou gardez la synchro sur le serveur de VesperTV.",
  // Settings > Playback > Live TV > Connection check (2026-12-02).
  "Connection check":
      "Vérification des connexions",
  "Before a live channel opens, VesperTV asks your provider how many of the account's connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.":
      "Avant qu'une chaîne en direct s'ouvre, VesperTV demande à votre fournisseur combien de connexions du compte sont utilisées. Quand le compte est plein (une autre télé, un écran Multivue), la même chaîne joue depuis une autre de vos listes au lieu de couper l'autre flux. Listes Xtream seulement, pour les chaînes qu'une autre liste a aussi. Ces chaînes peuvent prendre un instant de plus à démarrer.",
  "{full} is full ({active} of {max} in use): playing from {other}":
      "{full} est plein ({active} sur {max} utilisées) : lecture depuis {other}",
  "In use now":
      "Utilisées",
  "{active} of {max}":
      "{active} sur {max}",
  "{active} (no limit)":
      "{active} (sans limite)",
  // Playlist selector: connections in use (2026-12-02).
  "{active} of {max} connections in use":
      "{active} connexions utilisées sur {max}",
  "{active} connections in use (no limit)":
      "{active} connexions utilisées (sans limite)",
  // Search: Row / List per category (2026-12-02).
  "Row": "Rangée",
  "List": "Liste",
  "Grid": "Grille",
  "Showing {shown} of {total}: type more to narrow it down": "{shown} affichés sur {total} : tapez-en plus pour affiner",
  // Apple TV / App Store builds: What's New + channel numbers help (2026-12-02).
  "New digital releases of movies and shows in the Media Hub. They play from your own media server.":
      "Les nouvelles sorties numériques de films et séries dans le Media Hub. Ils jouent depuis votre propre serveur multimédia.",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.":
      "Les numéros que votre fournisseur ou serveur (comme Tuliprox ou Dispatcharr) donne à ses chaînes, ou les vôtres depuis l'Éditeur de playlist, dans le guide. Une liste sans numéros compte ses lignes.",
  // Settings > Playback > Player app, Open in external player (2026-12-03).
  "Player app": "App de lecture",
  "The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android's list. Once one is chosen, the player's options row has an External player button.":
      "L'app qui ouvre les flux avec Ouvrir dans le lecteur externe (maintenez OK sur une chaîne, un film ou un épisode) : une app de cet appareil qui ouvre les liens vidéo (installez VLC, MX Player... pour la voir ici), ou Demander chaque fois pour la liste d'Android. Une fois choisie, la rangée d'options du lecteur a un bouton Lecteur externe.",
  "Ask each time": "Demander chaque fois",
  "Not set": "Non choisie",
  "Open in the external player automatically":
      "Ouvrir automatiquement dans le lecteur externe",
  "Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player's External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV's player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV's own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don't work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.":
      "Désactivés : seuls les flux que vous choisissez s'ouvrent dans l'app de lecture (Ouvrir dans le lecteur externe en maintenant OK, ou le bouton Lecteur externe du lecteur). Télé en direct, Films et épisodes ou Tout : ceux-là s'y ouvrent d'eux-mêmes au lieu du lecteur de VesperTV. L'aperçu du guide, le mini lecteur de l'accueil, Multiview, les bandes-annonces, les enregistrements et les chaînes protégées (DRM) jouent toujours ici. Les fonctions de VesperTV (pause du direct, commandes de rattrapage, Multiview, enregistrement, Sources, la superposition du Data pool) ne marchent pas dans l'autre app. Les films et épisodes reprennent où vous étiez quand l'app le dit à VesperTV.",
  "Movies & episodes": "Films et épisodes",
  "Open in external player": "Ouvrir dans le lecteur externe",
  "Open in {app}": "Ouvrir dans {app}",
  "Open in another player…": "Ouvrir dans un autre lecteur…",
  "Play in external player": "Lire dans le lecteur externe",
  "VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC's Settings > Audio.":
      "VLC : pour garder votre position, VLC doit avoir l'accès au stockage (Paramètres Android > Applications > VLC > Autorisations). Pas de son ? Activez la sortie audio numérique (passthrough) dans les paramètres de VLC > Audio.",
  "VesperTV couldn't see where VLC stopped. To keep your place, allow VLC's storage access (Android Settings > Apps > VLC > Permissions).":
      "VesperTV n'a pas pu voir où VLC s'est arrêté. Pour garder votre position, autorisez l'accès au stockage de VLC (Paramètres Android > Applications > VLC > Autorisations).",
  "External player": "Lecteur externe",
  "This channel keeps starting over at your provider.":
      "Cette chaîne recommence sans cesse chez votre fournisseur.",
  "This channel keeps starting over at your provider. Try another source.":
      "Cette chaîne recommence sans cesse chez votre fournisseur. Essayez une autre source.",
  "{app} is not installed any more. Playing in VesperTV.":
      "{app} n'est plus installée. Lecture dans VesperTV.",
  "{app} can't open this link. Playing in VesperTV.":
      "{app} ne peut pas ouvrir ce lien. Lecture dans VesperTV.",
  "No other app can play this. Playing in VesperTV.":
      "Aucune autre app ne peut lire ceci. Lecture dans VesperTV.",
  "Play with": "Lire avec",
  // Settings > Appearance > Look > Frosted tab bar (phones, 2026-12-03).
  "Frosted tab bar": "Barre d'onglets givrée",
  "The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.":
      "Les barres d'onglets en bas de l'écran (onglets principaux, Media Hub) deviennent du verre dépoli transparent : la page défile dessous, floutée. Pour ce profil seulement.",
  // Settings > Playback > Video player (AetherEngine, iOS / tvOS 18+).
  "Video player": "Lecteur vidéo",
  "Automatic: full screen goes on with mpv, on the preview's own stream, and uses AetherEngine (through Apple's own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can't open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie.":
      "Automatique : le plein écran continue avec mpv, sur le flux même de l'aperçu, et utilise AetherEngine (par le lecteur vidéo d'Apple) pour le Dolby Vision et le HDR, pour que la télé passe en mode HDR, et pour le son Dolby Atmos ou TrueHD que ses étiquettes ou son nom annoncent, pour que l'Atmos avec hauteur arrive à votre ampli. Une chaîne ou un film déjà lu ainsi s'ouvre directement avec AetherEngine. Un flux qu'AetherEngine ne peut pas ouvrir est lu avec mpv. AetherEngine : tout le plein écran, sans jamais passer à mpv (aussi l'Atmos que rien n'annonce). mpv : le lecteur que VesperTV a toujours eu. L'aperçu, le mini-lecteur et le Multiview utilisent toujours mpv. S'applique à partir de la prochaine chaîne ou du prochain film.",
  "Stream info in Multiview":
      "Infos du flux dans le Multivue",
  "Every Multiview screen shows the lines ticked below for its own stream. Multiview's top bar and each screen's OK menu have a Stream info button that turns it on and off.":
      "Chaque écran du Multivue affiche pour son propre flux les lignes cochées ci-dessous. La barre du haut du Multivue et le menu OK de chaque écran ont un bouton Infos du flux qui l'active et le désactive.",
  "Show stream info":
      "Afficher les infos du flux",
  "Hide stream info":
      "Masquer les infos du flux",
  // V-Musik (2026-12-04).
  "Play next":
      "Lire ensuite",
  "Add to queue":
      "Ajouter à la file d'attente",
  "Start radio":
      "Lancer la radio",
  "Remove from Liked songs":
      "Retirer des titres aimés",
  "Like":
      "J'aime",
  "Add to playlist…":
      "Ajouter à une playlist…",
  "Go to album":
      "Voir l'album",
  "Go to artist":
      "Voir l'artiste",
  "Remove from queue":
      "Retirer de la file d'attente",
  "Remove from this playlist":
      "Retirer de cette playlist",
  "{title} plays next":
      "{title} sera lu ensuite",
  "Added to the queue":
      "Ajouté à la file d'attente",
  "{title} radio":
      "Radio {title}",
  "Add to playlist":
      "Ajouter à une playlist",
  "New playlist…":
      "Nouvelle playlist…",
  "New playlist":
      "Nouvelle playlist",
  "Added to {name}":
      "Ajouté à {name}",
  "Send the link from your phone":
      "Envoyer le lien depuis votre téléphone",
  "Type the link":
      "Saisir le lien",
  "Reading the playlist…":
      "Lecture de la playlist…",
  "Finding songs: {done} of {total}":
      "Recherche des titres : {done} sur {total}",
  "{name}: {found} of {total} songs found":
      "{name} : {found} titres trouvés sur {total}",
  "Playing from":
      "Lecture depuis",
  "Shuffle":
      "Aléatoire",
  "Repeat":
      "Répéter",
  "Repeat all":
      "Tout répéter",
  "Repeat this song":
      "Répéter ce titre",
  "Now playing":
      "En cours de lecture",
  "Lyrics":
      "Paroles",
  "Up next":
      "À suivre",
  "Sound":
      "Son",
  "No lyrics for this song.":
      "Pas de paroles pour ce titre.",
  "Stops in {minutes} min":
      "S'arrête dans {minutes} min",
  "Same loudness for every song":
      "Même volume pour tous les titres",
  "Keep playing similar songs":
      "Continuer avec des titres similaires",
  "When an album or playlist ends, a radio of its last song carries on.":
      "Quand un album ou une playlist se termine, une radio de son dernier titre prend le relais.",
  "Stops at the end of this song":
      "S'arrête à la fin de ce titre",
  "Stop the music":
      "Arrêter la musique",
  "{minutes} minutes":
      "{minutes} minutes",
  "End of this song":
      "Fin de ce titre",
  "Album":
      "Album",
  "Artist":
      "Artiste",
  "Length {time}":
      "Durée {time}",
  "Liked songs":
      "Titres aimés",
  "{name} mix":
      "Mix {name}",
  "Removed from your library":
      "Retiré de votre bibliothèque",
  "Saved to your library":
      "Enregistré dans votre bibliothèque",
  "Rename playlist":
      "Renommer la playlist",
  "Clear history?":
      "Effacer l'historique ?",
  "Quick picks start over from what you play next.":
      "Les sélections rapides repartiront de ce que vous écouterez ensuite.",
  "Clear history":
      "Effacer l'historique",
  "Songs you like show here. Hold OK on a song (or press and hold it) and pick Like.":
      "Les titres que vous aimez s'affichent ici. Maintenez OK sur un titre (ou appuyez longuement dessus) et choisissez J'aime.",
  "Songs you play show here.":
      "Les titres que vous écoutez s'affichent ici.",
  "Add songs with Add to playlist… in a song's menu (hold OK on it, or press and hold it).":
      "Ajoutez des titres avec Ajouter à une playlist… dans le menu d'un titre (maintenez OK dessus, ou appuyez longuement).",
  "{n} song": "{n} titre",
  "{n} songs": "{n} titres",
  "Top songs":
      "Titres phares",
  "Mix":
      "Mix",
  "All songs":
      "Tous les titres",
  "Saved":
      "Enregistré",
  "Library":
      "Bibliothèque",
  "Songs, albums, artists":
      "Titres, albums, artistes",
  "Top results":
      "Meilleurs résultats",
  "Top result":
      "Meilleur résultat",
  "Songs":
      "Titres",
  "Albums":
      "Albums",
  "Artists":
      "Artistes",
  "Videos":
      "Vidéos",
  "Nothing found for \"{query}\".":
      "Aucun résultat pour « {query} ».",
  "{artist} station":
      "Station {artist}",
  "Starting {name}…":
      "Lancement de {name}…",
  "Play a few songs: your quick picks are made from what you listen to.":
      "Écoutez quelques titres : vos sélections rapides sont faites à partir de ce que vous écoutez.",
  "Quick picks":
      "Sélections rapides",
  "Based on what you play":
      "Selon ce que vous écoutez",
  "Listen again":
      "À réécouter",
  "Your stations":
      "Vos stations",
  "Station":
      "Station",
  "Forgotten favourites":
      "Favoris oubliés",
  "Stations of the artists you play most show here. Or pick a mood below.":
      "Les stations des artistes que vous écoutez le plus apparaissent ici. Ou choisissez une ambiance plus bas.",
  "Song radios":
      "Radios de titres",
  "From songs you played":
      "À partir des titres écoutés",
  "Moods & genres":
      "Ambiances et genres",
  "Your music":
      "Votre musique",
  "Your playlists":
      "Vos playlists",
  "Saved albums":
      "Albums enregistrés",
  "Saved playlists":
      "Playlists enregistrées",
  "Couldn't play {title}.":
      "Impossible de lire {title}.",
  "3 songs in a row couldn't play, so the music is paused. Check the connection, then press Play.":
      "Impossible de lire 3 morceaux d'affilée : la musique est en pause. Vérifiez la connexion, puis appuyez sur Lecture.",
  "Hide V-Musik":
      "Masquer V-Musik",
  "Hides V-Musik (music).":
      "Masque V-Musik (la musique).",
  // V-Musik (2026-12-04).
  // V-Musik (2026-12-04).
  "About":
      "À propos",
  "MORE":
      "PLUS",
  "LESS":
      "MOINS",
  "For you":
      "Pour vous",
  "Search your library":
      "Rechercher dans votre bibliothèque",
  "Artists you follow":
      "Artistes suivis",
  // Player > Sleep timer; Settings > TV guide (EPG) > Guide times.
  "Sleep timer": "Minuterie de veille",
  "Timer off": "Pas de minuterie",
  "{n} minutes": "{n} minutes",
  "End of this programme ({time})": "Fin de cette émission ({time})",
  "Sleep": "Veille",
  "Sleep · {n} min": "Veille · {n} min",
  "Still watching?": "Toujours là ?",
  "The sleep timer stops playback in a minute.":
      "La minuterie de veille arrête la lecture dans une minute.",
  "Keep watching ({n} more minutes)": "Continuer ({n} minutes de plus)",
  "Stop now": "Arrêter maintenant",
  "Guide time": "Heure du guide",
  "Guide times": "Heures du guide",
  "If every programme of a guide starts too early or too late, move that guide's times here.":
      "Si toutes les émissions d'un guide commencent trop tôt ou trop tard, décalez ici les heures de ce guide.",
  "Guide time saved. Updating the guide…":
      "Heure du guide enregistrée. Mise à jour du guide…",
  "Guide's own times": "Heures du guide (sans décalage)",
  "{h} h": "{h} h",
  // Hold OK on a group > Lock with PIN (groups locked with the parental PIN).
  "Lock again now": "Verrouiller de nouveau",
  "Remove the PIN lock": "Retirer le verrou NIP",
  "The PIN lock is off for {group}.": "Le verrou NIP est retiré pour {group}.",
  "{group} is locked with the PIN. Its channels show again once the PIN opens it.":
      "{group} est verrouillé avec le NIP. Ses chaînes reviennent une fois le groupe ouvert avec le NIP.",
  "This group is locked with the PIN.": "Ce groupe est verrouillé avec le NIP.",
  "Select the group to enter the PIN.":
      "Sélectionnez le groupe pour entrer le NIP.",
  "Locked with the PIN": "Verrouillé avec le NIP",
  "This channel is in a group locked with the PIN. Open the group with the PIN to watch it.":
      "Cette chaîne fait partie d’un groupe verrouillé avec le NIP. Ouvrez le groupe avec le NIP pour la regarder.",
  "Groups opened with the PIN lock again at the same time.":
      "Les groupes ouverts avec le NIP se verrouillent de nouveau au même moment.",
  // Sports Trak > a finished game > Highlights.
  "Highlights": "Faits saillants",
  "Condensed game": "Match condensé",
  "Recap": "Résumé",
  "Goal": "But",
  "Looking for highlights…": "Recherche des faits saillants…",
  "No highlights yet. The leagues usually post them within a few hours after the game.":
      "Pas encore de faits saillants. Les ligues les publient habituellement dans les heures qui suivent le match.",
  "This video could not be opened.": "Impossible d'ouvrir cette vidéo.",
  // Settings > Playlist Manager > a playlist > DNS.
  "DNS": "DNS",
  "System": "Système",
  "DNS for this provider": "DNS pour ce fournisseur",
  "System: your internet provider's DNS, and Cloudflare / Google when it can't find this provider. Cloudflare or Google: always theirs, for a provider your internet provider blocks. For this provider's lists, guides and channels, on this device only. Applies from the next channel.":
      "Système : le DNS de votre fournisseur Internet, puis Cloudflare / Google s'il ne trouve pas ce fournisseur. Cloudflare ou Google : toujours le leur, pour un fournisseur que votre fournisseur Internet bloque. Pour les listes, guides et chaînes de ce fournisseur, sur cet appareil seulement. S'applique dès la prochaine chaîne.",
  // Settings > Playlist Manager > a playlist > User agent (2026-12-07).
  "User agent": "Agent utilisateur",
  "User agent for this provider": "Agent utilisateur pour ce fournisseur",
  "Sends: {agent}": "Envoie : {agent}",
  "Edit…": "Modifier…",
  "What this playlist's list, guide and channels tell the provider they are. Some providers only play, or only play without ads, in apps they know. A channel's own user agent from the playlist still wins. Applies from the next channel.":
      "Ce que la liste, le guide et les chaînes de cette liste disent être au fournisseur. Certains fournisseurs ne lisent les chaînes, ou ne les lisent sans publicité, que dans les applications qu'ils connaissent. L'agent utilisateur propre à une chaîne dans la liste reste prioritaire. S'applique dès la prochaine chaîne.",
  "Logos only": "Logos seulement",
  "The guide shows each channel's logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name.":
      "Le guide montre le logo de chaque chaîne sans son nom, en plus grand, dans une colonne plus étroite qui laisse plus de place aux émissions. Une chaîne sans logo garde son nom.",
  // Settings > Appearance > Live TV > Channel name width; Release notes.
  "Channel name width": "Largeur des noms de chaînes",
  "How wide the Timeline's channel column is. Wider fits long channel names; the programmes get less room.":
      "La largeur de la colonne des chaînes dans l'Horaire. Plus large, les noms longs tiennent ; les émissions ont moins de place.",
  "Wide": "Large",
  "Wider": "Plus large",
  "Up: read all the notes": "Haut : lire toutes les notes",
  "Release notes": "Notes de version",
  "What changed in each version": "Ce qui a changé dans chaque version",
  "Test build {version}": "Version de test {version}",
  "Installed": "Installée",
  "No release notes found.": "Aucune note de version trouvée.",
  // WireGuard per playlist (2026-12-04).
  "A key in the WireGuard file is not valid.":
      "Une clé du fichier WireGuard n'est pas valide.",
  "A playlist through a WireGuard tunnel (VPN), on this device only":
      "Une liste à travers un tunnel WireGuard (VPN), sur cet appareil seulement",
  "Connected: the WireGuard server answers.":
      "Connecté : le serveur WireGuard répond.",
  "Couldn't download the WireGuard file ({error}).":
      "Impossible de télécharger le fichier WireGuard ({error}).",
  "Couldn't find the WireGuard server's address.":
      "Impossible de trouver l'adresse du serveur WireGuard.",
  "Couldn't read this file.":
      "Impossible de lire ce fichier.",
  "No WireGuard tunnels on this device yet.":
      "Aucun tunnel WireGuard sur cet appareil pour l'instant.",
  "No playlist uses it yet":
      "Aucune liste ne l'utilise encore",
  "OK on a tunnel: test, rename or remove it. A playlist picks its tunnel in Settings > Playlist Manager.":
      "OK sur un tunnel : le tester, le renommer ou le supprimer. Une liste choisit son tunnel dans Paramètres > Gestion des listes.",
  "Pick a file":
      "Choisir un fichier",
  "Play without WireGuard":
      "Lire sans WireGuard",
  "Play without WireGuard?":
      "Lire sans WireGuard ?",
  "Keep the V-Musik server reachable":
      "Garder le serveur V-Musik accessible",
  "This box turns its network off in standby, so phones and Apple TVs can't reach the V-Musik server then. To keep it on, choose Increased energy in the box's energy modes.":
      "Ce boîtier coupe son réseau en veille, donc les téléphones et les Apple TV ne peuvent plus joindre le serveur V-Musik. Pour le garder actif, choisissez « Énergie accrue » dans les modes d’énergie du boîtier.",
  "A Fire TV can stop answering while it sleeps, so phones and Apple TVs may lose the V-Musik server until it wakes up.":
      "Un Fire TV peut cesser de répondre pendant sa veille, donc les téléphones et les Apple TV peuvent perdre le serveur V-Musik jusqu’à son réveil.",
  "Open energy modes":
      "Ouvrir les modes d’énergie",
  "Send a playlist's lists, guides and channels through a WireGuard tunnel: the .conf file from your VPN provider or your own WireGuard server. Nothing else on this device goes through it, and no VPN permission is asked. Kept on this device only: import it on each device.":
      "Faites passer une liste (son chargement, ses guides et ses chaînes) par un tunnel WireGuard : le fichier .conf de votre fournisseur VPN ou de votre propre serveur WireGuard. Rien d'autre sur cet appareil n'y passe, et aucune autorisation VPN n'est demandée. Gardé sur cet appareil seulement : importez-le sur chaque appareil.",
  "Test the tunnel":
      "Tester le tunnel",
  "The WireGuard file has no Address.":
      "Le fichier WireGuard n'a pas d'Address.",
  "The WireGuard file has no AllowedIPs.":
      "Le fichier WireGuard n'a pas d'AllowedIPs.",
  "The WireGuard file has no [Peer] with an Endpoint.":
      "Le fichier WireGuard n'a pas de [Peer] avec un Endpoint.",
  "The WireGuard file's Endpoint should look like server:51820.":
      "L'Endpoint du fichier WireGuard doit ressembler à serveur:51820.",
  "The WireGuard server didn't answer: check the file and this device's internet.":
      "Le serveur WireGuard n'a pas répondu : vérifiez le fichier et la connexion internet de cet appareil.",
  "The WireGuard tunnel didn't start: {reason}":
      "Le tunnel WireGuard n'a pas démarré : {reason}",
  "The WireGuard tunnel stopped.":
      "Le tunnel WireGuard s'est arrêté.",
  "The tunnel is up, but this playlist's server didn't answer through it.":
      "Le tunnel fonctionne, mais le serveur de cette liste n'a pas répondu à travers lui.",
  "This is not a WireGuard file: it has no [Interface] with a PrivateKey.":
      "Ce n'est pas un fichier WireGuard : il n'a pas de [Interface] avec une PrivateKey.",
  "This playlist's lists, guides and channels go through the tunnel, on this device only; its DNS is the tunnel's. Applies from the next channel.":
      "Le chargement, les guides et les chaînes de cette liste passent par le tunnel, sur cet appareil seulement ; son DNS est celui du tunnel. S'applique dès la prochaine chaîne.",
  "Used by {names}":
      "Utilisé par {names}",
  "WireGuard":
      "WireGuard",
  "WireGuard file or a link to it":
      "Fichier WireGuard ou un lien vers celui-ci",
  "WireGuard isn't in this build of VesperTV.":
      "WireGuard n'est pas inclus dans cette version de VesperTV.",
  "WireGuard tunnel":
      "Tunnel WireGuard",
  "WireGuard tunnels…":
      "Tunnels WireGuard…",
  "Without it, this channel connects straight to the provider and your internet provider can see it. VesperTV asks again once the tunnel answers.":
      "Sans lui, cette chaîne se connecte directement au fournisseur et votre fournisseur internet peut le voir. VesperTV redemandera quand le tunnel répondra.",
  "Your tunnels":
      "Vos tunnels",
  "{name} imported. Pick it for a playlist in Playlist Manager.":
      "{name} importé. Choisissez-le pour une liste dans Gestion des listes.",
  "{n} playlists use it: they go back to their usual connection.":
      "{n} listes l'utilisent : elles reprennent leur connexion habituelle.",
  "No tunnel":
      "Aucun tunnel",
  "Scan this code with your phone camera on the same Wi-Fi, then paste or pick the WireGuard file there. It comes straight to this TV over your Wi-Fi, for you to check and import.":
      "Scannez ce code avec l'appareil photo de votre téléphone, sur le même Wi-Fi, puis collez ou choisissez le fichier WireGuard. Il arrive directement sur cette TV par votre Wi-Fi, pour que vous le vérifiiez et l'importiez.",
  // V-Musik settings: the YouTube Music account, merged bars (2026-12-05).
  "Google didn't sign you in. Try again.":
      "Google ne vous a pas connecté. Réessayez.",
  "Signed in as {name}.":
      "Connecté en tant que {name}.",
  "This device has no Wi-Fi address, so a phone can't reach it.":
      "Cet appareil n'a pas d'adresse Wi-Fi, un téléphone ne peut donc pas l'atteindre.",
  "V-Musik settings":
      "Paramètres V-Musik",
  "Merge the bars when scrolling":
      "Fusionner les barres au défilement",
  "Like Square: scrolled down, the player and the tabs become one bar. Its Home button brings the tabs back; the top of the page shows both again.":
      "Comme Square : en faisant défiler vers le bas, le lecteur et les onglets forment une seule barre. Son bouton Accueil ramène les onglets ; en haut de la page, les deux réapparaissent.",
  "Scan this with an Android phone that has VesperTV, on the same Wi-Fi as this TV. Sign in to Google there: the sign-in comes straight here.":
      "Scannez ce code avec un téléphone Android où VesperTV est installé, sur le même Wi-Fi que cette TV. Connectez-vous à Google là-bas : la connexion arrive directement ici.",
  "On an iPhone, use Sign in on this TV.":
      "Sur un iPhone, utilisez Se connecter sur cette TV.",
  "The sign-in stays on this device, for this profile only. It never goes into sync, backups, Transfer or Send log, and never to VesperTV.":
      "La connexion reste sur cet appareil, pour ce profil uniquement. Elle n'entre jamais dans la synchronisation, les sauvegardes, le Transfert ou Envoyer le journal, et n'est jamais envoyée à VesperTV.",
  "Sign out":
      "Se déconnecter",
  "Sign in on this TV":
      "Se connecter sur cette TV",
  "Sign in with Google":
      "Se connecter avec Google",
  "The TV didn't take it. Open Use your phone on the TV again and scan its new QR.":
      "La TV ne l'a pas pris en compte. Rouvrez Utiliser votre téléphone sur la TV et scannez son nouveau QR.",
  "Couldn't reach {tv}. Is this phone on the same Wi-Fi?":
      "Impossible de joindre {tv}. Ce téléphone est-il sur le même Wi-Fi ?",
  "Done: {name} is signed in on {tv}.":
      "Terminé : {name} est connecté sur {tv}.",
  "Your Google sign-in goes straight to the TV over your Wi-Fi. This phone keeps nothing.":
      "Votre connexion Google va directement à la TV via votre Wi-Fi. Ce téléphone ne garde rien.",
  "This device can't show Google's sign-in page.":
      "Cet appareil ne peut pas afficher la page de connexion de Google.",
  "Sending to {tv}…":
      "Envoi vers {tv}…",
  "Open VesperTV on this phone and sign in with Google there. The sign-in goes straight to the TV over your Wi-Fi.":
      "Ouvrez VesperTV sur ce téléphone et connectez-vous à Google là-bas. La connexion va directement à la TV via votre Wi-Fi.",
  "Open VesperTV":
      "Ouvrir VesperTV",
  "VesperTV isn't on this phone. Install it, or use Sign in on this TV.":
      "VesperTV n'est pas sur ce téléphone. Installez-le, ou utilisez Se connecter sur cette TV.",
  // Startup > Open on: V-Musik (2026-12-05).
  "No channel plays at start: music and live TV never play together.":
      "Aucune chaîne ne démarre à l'ouverture : la musique et la télé en direct ne jouent jamais en même temps.",
  // V-Musik: Import from Spotify, Open VesperTV on V-Musik (2026-12-05).
  "Open VesperTV on V-Musik":
      "Ouvrir VesperTV sur V-Musik",
  "This device only (never synced). No channel plays at start.":
      "Cet appareil uniquement (jamais synchronisé). Aucune chaîne ne se lance au démarrage.",
  "One playlist or album":
      "Une playlist ou un album",
  "A public playlist's or album's link.":
      "Le lien d'une playlist ou d'un album public.",
  "This device can't open a file picker.":
      "Cet appareil ne peut pas ouvrir de sélecteur de fichiers.",
  "2. Bring the file here":
      "2. Apportez le fichier ici",
  "Send it from my phone":
      "L'envoyer depuis mon téléphone",
  "Choose the file":
      "Choisir le fichier",
  "In the file:":
      "Dans le fichier :",
  "Liked Songs ({n})":
      "Titres aimés ({n})",
  "Playlists ({n})":
      "Playlists ({n})",
  "Saved albums ({n})":
      "Albums enregistrés ({n})",
  "Artists you follow ({n})":
      "Artistes suivis ({n})",
  "Finding your albums and artists: {n} of {total}":
      "Recherche de vos albums et artistes : {n} sur {total}",
  "Saving to your library…":
      "Enregistrement dans votre bibliothèque…",
  "You can leave this page: it carries on while VesperTV is open.":
      "Vous pouvez quitter cette page : l'import continue tant que VesperTV est ouvert.",
  "Stop (nothing is added)":
      "Arrêter (rien n'est ajouté)",
  "Added: {liked} liked songs, {playlists} playlists, {saved} albums and artists.":
      "Ajouté : {liked} titres aimés, {playlists} playlists, {saved} albums et artistes.",
  "Import another file":
      "Importer un autre fichier",
  "…and {n} more.":
      "…et {n} de plus.",
  "3. Open Library":
      "3. Ouvrez la Bibliothèque",
  "Sending…":
      "Envoi…",
  "Sent. Carry on on the TV.":
      "Envoyé. Continuez sur la TV.",
  "It didn't arrive. Is this phone on the same Wi-Fi?":
      "Il n'est pas arrivé. Ce téléphone est-il sur le même Wi-Fi ?",
  // Settings > Appearance > Tabs > Favourites (2026-12-05).
  "Adds a tab with your favourite movies and shows.":
      "Ajoute un onglet avec vos films et séries favoris.",
  "Favourites tab": "Onglet Favoris",
  // Sports Trak > Highlights page (2026-12-05).
  "Last 3 days": "3 derniers jours",
  "Last 7 days": "7 derniers jours",
  "Last 30 days": "30 derniers jours",
  "This season": "Cette saison",
  "Team": "Équipe",
  "All teams": "Toutes les équipes",
  "No finished games on these days.": "Aucun match terminé ces jours-là.",
  "1 video": "1 vidéo",
  "{n} videos": "{n} vidéos",
  "No videos yet": "Pas encore de vidéos",
  "OK: the videos": "OK : les vidéos",
  "OK: the videos · Hold OK: the game menu": "OK : les vidéos · Maintenir OK : le menu du match",
  "An AI app wants to make the V-Musik playlist \"{name}\" with {count} songs.":
      "Une app d'IA veut créer la playlist V-Musik « {name} » avec {count} chansons.",
  "An AI app wants to add {count} songs to the V-Musik playlist \"{name}\".":
      "Une app d'IA veut ajouter {count} chansons à la playlist V-Musik « {name} ».",
  "An AI app wants to save {count} albums and artists to your V-Musik library.":
      "Une app d'IA veut enregistrer {count} albums et artistes dans votre Bibliothèque V-Musik.",
  "An AI app wants to remove {count} albums and artists from your V-Musik library.":
      "Une app d'IA veut supprimer {count} albums et artistes de votre Bibliothèque V-Musik.",
  "Optional: your own Quick picks, playlists and library":
      "Facultatif : vos Sélections rapides, playlists et bibliothèque",
  "Sound, equalizer and what plays next":
      "Son, égaliseur et morceau suivant",
  "Glass, the bars and Now playing":
      "Verre, barres et En cours de lecture",
  "What V-Musik keeps, and cleaning up":
      "Ce que V-Musik conserve, et le nettoyage",
  "App":
      "Appli",
  "Startup and language":
      "Démarrage et langue",
  "Equalizer, output and quality":
      "Égaliseur, sortie et qualité",
  "Listening":
      "Écoute",
  "What plays when a list ends":
      "Ce qui joue à la fin d’une liste",
  "What VesperTV opens on":
      "Ce sur quoi VesperTV s’ouvre",
  "V-Musik speaks VesperTV's language ({language}). Change it in VesperTV's Settings.":
      "V-Musik parle la langue de VesperTV ({language}). Changez-la dans les réglages de VesperTV.",
  "Glass":
      "Verre",
  "The mini player and the tab bar":
      "Le mini-lecteur et la barre d’onglets",
  "Frost":
      "Flou",
  "See-through: the page shows through, blurred. Off: solid glass, lighter on the phone.":
      "Transparent : la page se voit au travers, floutée. Désactivé : verre opaque, plus léger pour le téléphone.",
  "Frost amount":
      "Intensité du flou",
  "Tint":
      "Teinte",
  "Light along the edge":
      "Lumière sur le bord",
  "A bright rim and a sheen on the glass.":
      "Un liseré lumineux et un reflet sur le verre.",
  "Back to the first look":
      "Revenir au style d’origine",
  "Bars":
      "Barres",
  "The mini player and the tabs while scrolling":
      "Le mini-lecteur et les onglets pendant le défilement",
  "The background behind the song":
      "L’arrière-plan derrière le titre",
  "Background":
      "Arrière-plan",
  "The cover's colours":
      "Les couleurs de la pochette",
  "Lighter":
      "Plus clair",
  "Black":
      "Noir",
  "Covers cleared. They download again when they show.":
      "Pochettes effacées. Elles se retéléchargent à l’affichage.",
  "Clear listening history?":
      "Effacer l’historique d’écoute ?",
  "Quick picks start over from what you play next. Your liked songs and playlists stay.":
      "Les Sélections rapides repartent de ce que vous écoutez ensuite. Vos titres aimés et vos playlists restent.",
  "Listening history cleared.":
      "Historique d’écoute effacé.",
  "Covers":
      "Pochettes",
  "Library: {liked} liked songs, {playlists} playlists":
      "Bibliothèque : {liked} titres aimés, {playlists} playlists",
  "Listening history: {n} plays":
      "Historique d’écoute : {n} lectures",
  "Queue":
      "File d’attente",
  "Cleaning up":
      "Nettoyage",
  "Covers and listening history":
      "Pochettes et historique d’écoute",
  "Clear covers":
      "Effacer les pochettes",
  "They download again when they show.":
      "Elles se retéléchargent à l’affichage.",
  "Clear listening history":
      "Effacer l’historique d’écoute",
  "Quick picks start over. Your library stays.":
      "Les Sélections rapides repartent de zéro. Votre bibliothèque reste.",
  "One per line: English":
      "fr",
  "Equalizer":
      "Égaliseur",
  "Turned off":
      "Désactivé",
  "Custom":
      "Personnalisé",
  "Preamp":
      "Préampli",
  "Reset to flat":
      "Remettre à plat",
  "Save as preset":
      "Enregistrer comme préréglage",
  "Saved as {name}":
      "Enregistré sous {name}",
  "Delete preset":
      "Supprimer le préréglage",
  "Delete the preset {name}?":
      "Supprimer le préréglage {name} ?",
  "Touch and drag the bands":
      "Touchez et faites glisser les bandes",
  "Left / Right picks a band, Up / Down moves it":
      "Gauche / Droite : choisir une bande, Haut / Bas : la régler",
  "Flat":
      "Plat",
  "Bass boost":
      "Renfort des graves",
  "Bass reducer":
      "Atténuation des graves",
  "Treble boost":
      "Renfort des aigus",
  "Treble reducer":
      "Atténuation des aigus",
  "Vocal":
      "Voix",
  "Spoken word":
      "Voix parlée",
  "Loudness":
      "Loudness",
  "Rock":
      "Rock",
  "Pop":
      "Pop",
  "Hip-hop":
      "Hip-hop",
  "Electronic":
      "Électronique",
  "Classical":
      "Classique",
  "Jazz":
      "Jazz",
  "Acoustic":
      "Acoustique",
  "Output":
      "Sortie",
  "The system's choice":
      "Le choix du système",
  "Not connected":
      "Non connecté",
  "Not connected: the system's choice plays until it's back":
      "Non connecté : le choix du système joue jusqu'à son retour",
  "Phone speaker":
      "Haut-parleur du téléphone",
  "Built-in speaker":
      "Haut-parleur intégré",
  "Wired headphones":
      "Écouteurs filaires",
  "Bluetooth":
      "Bluetooth",
  "Hearing aid":
      "Aide auditive",
  "USB audio":
      "Audio USB",
  "HDMI":
      "HDMI",
  "HDMI ARC (soundbar or receiver)":
      "HDMI ARC (barre de son ou ampli)",
  "Optical / digital out":
      "Sortie optique / numérique",
  "Line out":
      "Sortie ligne",
  "Dock":
      "Station d'accueil",
  "High":
      "Haute",
  "Data saver":
      "Économie de données",
  "AAC, about 130 kbit/s":
      "AAC, environ 130 kbit/s",
  "HE-AAC, about 50 kbit/s: less than half the data":
      "HE-AAC, environ 50 kbit/s : moins de la moitié des données",
  "Sound quality":
      "Qualité du son",
  "Watch the video":
      "Regarder la vidéo",
  "Couldn't play the video.":
      "Impossible de lire la vidéo.",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "V-Musik server is on":
      "Le serveur V-Musik est activé",
  "Phones and Apple TVs can play V-Musik from this device.":
      "Les téléphones et les Apple TV peuvent lire V-Musik depuis cet appareil.",
  "V-Musik server":
      "Serveur V-Musik",
  "Devices signed in with the old password have to sign in again.":
      "Les appareils connectés avec l’ancien mot de passe doivent se reconnecter.",
  "Share V-Musik":
      "Partager V-Musik",
  "On":
      "Activé",
  "Use this device as a V-Musik server":
      "Utiliser cet appareil comme serveur V-Musik",
  "VesperTV on an iPhone, iPad or Apple TV plays V-Musik from this device.":
      "VesperTV sur un iPhone, un iPad ou une Apple TV lit V-Musik depuis cet appareil.",
  "Keep this device on and VesperTV open: Back keeps the server running, Exit VesperTV stops it.":
      "Gardez cet appareil allumé et VesperTV ouvert : Retour laisse le serveur actif, Quitter VesperTV l’arrête.",
  "Your login":
      "Votre identifiant",
  "For the profile in use. Each profile has its own.":
      "Pour le profil en cours. Chaque profil a le sien.",
  "Away from home (Tailscale)":
      "Hors de chez vous (Tailscale)",
  "User":
      "Utilisateur",
  "Signed in":
      "Connectés",
  "A device":
      "Un appareil",
  "New password":
      "Nouveau mot de passe",
  "How to":
      "Mode d’emploi",
  "On the iPhone, iPad or Apple TV":
      "Sur l’iPhone, l’iPad ou l’Apple TV",
  "On the iPhone, iPad or Apple TV: VesperTV > Settings > Media Hub sources > Media servers > Jellyfin, Emby or Plex. Type the address, your profile name and this password. The V-Musik tab then appears.":
      "Sur l’iPhone, l’iPad ou l’Apple TV : VesperTV > Paramètres > Sources Media Hub > Serveurs multimédias > Jellyfin, Emby ou Plex. Saisissez l’adresse, le nom de votre profil et ce mot de passe. L’onglet V-Musik apparaît alors.",
  "Away from home (the car, the gym): install Tailscale on this device and on the iPhone, sign in to the same account, then use the Tailscale address.":
      "Hors de chez vous (voiture, salle de sport) : installez Tailscale sur cet appareil et sur l’iPhone, connectez-vous au même compte, puis utilisez l’adresse Tailscale.",
  "The server couldn't start: port {port} is in use.":
      "Le serveur n’a pas pu démarrer : le port {port} est déjà utilisé.",
  "Play this V-Musik on an iPhone, iPad or Apple TV":
      "Lire ce V-Musik sur un iPhone, un iPad ou une Apple TV",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "The V-Musik server signed this device out. Add it again in Media Hub with its new password.":
      "Le serveur V-Musik a déconnecté cet appareil. Ajoutez-le de nouveau dans Media Hub avec son nouveau mot de passe.",
  "The V-Musik server didn't answer. Check that it's on and reachable, then try again.":
      "Le serveur V-Musik n'a pas répondu. Vérifiez qu'il est allumé et accessible, puis réessayez.",
  "Turns loud songs down to the same level.":
      "Baisse les titres trop forts pour les ramener au même niveau.",
  "From your V-Musik server.":
      "Depuis votre serveur V-Musik.",
  "V-Musik downloads no songs: they play from your V-Musik server.":
      "V-Musik ne télécharge aucun titre : ils sont lus depuis votre serveur V-Musik.",
  "Playlists from your account":
      "Playlists de votre compte",
  "Albums from your account":
      "Albums de votre compte",
  "The V-Musik server didn't answer. Try again.":
      "Le serveur V-Musik n'a pas répondu. Réessayez.",
  "This is a V-Musik server: V-Musik is already in this device's tabs.":
      "Ceci est un serveur V-Musik : V-Musik est déjà dans les onglets de cet appareil.",
  "Removes the V-Musik tab (music from your V-Musik server).":
      "Retire l'onglet V-Musik (la musique de votre serveur V-Musik).",
  "Sound, look and storage":
      "Son, style et stockage",
  // Settings > Interface > Search from the TV home screen (2026-12-07).
  "Search from the TV home screen": "Rechercher depuis l'écran d'accueil de la TV",
  "The TV's own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners' apps.":
      "La recherche de la TV trouve vos chaînes, films et séries et les ouvre dans VesperTV. Les chaînes et groupes masqués, les groupes verrouillés avec le NIP et les groupes pour adultes n'y apparaissent jamais. Écrans d'accueil Android TV seulement : la recherche de Google TV et de Fire TV ne montre que les applications de leurs partenaires.",
  // Moved out of the Streams map (2026-12-07): App Store builds never read it.
  // Dispatcharr DVR (2026-12-03)
  "Dispatcharr records it, even with this box off.":
      "Dispatcharr l’enregistre, même avec ce boîtier éteint.",
  "Record every episode on the server":
      "Enregistrer chaque épisode sur le serveur",
  "New episodes only":
      "Nouveaux épisodes seulement",
  "Only the ones the guide marks as new":
      "Seulement ceux que le guide indique comme nouveaux",
  "The server records every episode of {title}.":
      "Le serveur enregistrera chaque épisode de {title}.",
  "The server records the new episodes of {title}.":
      "Le serveur enregistrera les nouveaux épisodes de {title}.",
  "Dispatcharr has no guide for this channel, so it can't find the episodes.":
      "Dispatcharr n'a pas de guide pour cette chaîne, il ne peut donc pas trouver les épisodes.",
  "On the Dispatcharr server":
      "Sur le serveur Dispatcharr",
  "Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.":
      "Rien sur le serveur Dispatcharr pour l'instant. Maintenez OK sur une chaîne en direct et choisissez Enregistrer sur le serveur.",
  "A recording on the Dispatcharr server is ready.":
      "Un enregistrement sur le serveur Dispatcharr est prêt.",
  "A recording on the Dispatcharr server stopped early. What it recorded is in Recordings.":
      "Un enregistrement sur le serveur Dispatcharr s'est arrêté avant la fin. Ce qu'il a enregistré est dans Enregistrements.",
  "A recording on the Dispatcharr server failed.":
      "Un enregistrement sur le serveur Dispatcharr a échoué.",
  // Dispatcharr weekly recording + DVR Access (2026-12-03)
  "For 1 month":
      "Pendant 1 mois",
  "For 3 months":
      "Pendant 3 mois",
  "For 6 months":
      "Pendant 6 mois",
  "Until {date}":
      "Jusqu'au {date}",
  "The server records {title} every {day} at {time} until {date}.":
      "Le serveur enregistrera {title} chaque {day} à {time} jusqu'au {date}.",
  "The server's clock doesn't match this device's, so a weekly recording would start at the wrong time.":
      "L'horloge du serveur ne correspond pas à celle de cet appareil : un enregistrement hebdomadaire commencerait à la mauvaise heure.",
  "Recording on the Dispatcharr server needs DVR Access: Manage. Ask your Dispatcharr admin.":
      "Enregistrer sur le serveur Dispatcharr demande « DVR Access: Manage ». Demandez-le à l'administrateur de votre Dispatcharr.",
  // TV guide: Every hour + the Updating cue (2026-12-03).
  "Updating TV guide…": "Mise à jour du guide télé…",
  "Updating TV guide… {n} of {total}":
      "Mise à jour du guide télé… {n} sur {total}",
  "Loading guide…": "Chargement du guide…",
  "Each update downloads and reads the whole guide again, so every hour uses more of the box. On a slow box, pick 3 hours or more. While VesperTV is closed, the guide updates every 3 hours at most.":
      "Chaque mise à jour télécharge et relit tout le guide : toutes les heures, l'appareil travaille davantage. Sur un appareil lent, choisissez 3 heures ou plus. Quand VesperTV est fermé, le guide se met à jour toutes les 3 heures au plus.",
  // Play on TV (2026-12-07).
  "Play on TV": "Lire sur la télé",
  "Looking for TVs…": "Recherche de télés…",
  "No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.":
      "Aucune télé trouvée. Ouvrez VesperTV sur votre télé, sur le même Wi-Fi ou liée par Synchronisation.",
  "Same Wi-Fi": "Même Wi-Fi",
  "Through Sync": "Par Synchronisation",
  "Not open now": "Pas ouverte en ce moment",
  "Playing on {tv}": "Lecture sur {tv}",
  "VesperTV isn't open on {tv}": "VesperTV n'est pas ouvert sur {tv}",
  "{tv} doesn't have this": "{tv} n'a pas ceci",
  "{tv} asks for the PIN": "{tv} demande le NIP",
  "{tv} said no": "{tv} a refusé",
  "Press OK on {tv} to allow this phone":
      "Appuyez sur OK sur {tv} pour autoriser ce téléphone",
  "Couldn't reach {tv}": "Impossible de joindre {tv}",
  "Couldn't play on {tv}": "Impossible de lire sur {tv}",
  "Allow {phone} to play on this TV?":
      "Autoriser {phone} à lire sur cette télé ?",
  "Allow": "Autoriser",
  "Don't allow": "Ne pas autoriser",
  "From {phone}: {title}": "De {phone} : {title}",
  "{phone} sent {title}: not on this TV":
      "{phone} a envoyé {title} : introuvable sur cette télé",
  "Phones can send what to play here":
      "Les téléphones peuvent envoyer ce qu'il faut lire ici",
  "A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.":
      "Un téléphone avec VesperTV sur le même Wi-Fi demande une seule fois : OK sur cet écran l'autorise. Vos appareils liés par Synchronisation fonctionnent de partout. Seulement quand VesperTV est ouvert.",
  "Forget allowed phones": "Oublier les téléphones autorisés",
  "Each phone asks again next time":
      "Chaque téléphone redemandera la prochaine fois",
  // Multiview 9 screens (2026-12-07).
  "9 screens":
      "9 écrans",
  "9 screens means 9 video decoders and 9 connections to your providers at once: your playlists must allow that many (see Max connections in Playlist Manager).\n\nChannels in 720p or 1080p work best. A weaker box may not keep up: screens can stutter, and some take a moment to reconnect.":
      "9 écrans, c'est 9 décodeurs vidéo et 9 connexions à vos fournisseurs en même temps : vos listes doivent en permettre autant (voir Connexions max. dans le Gestionnaire de listes).\n\nLes chaînes en 720p ou 1080p fonctionnent le mieux. Un boîtier moins puissant peut ne pas suivre : des écrans peuvent saccader, et certains mettent un moment à se reconnecter.",
  "No video decoder left for this screen. Close a screen, or pick a 720p channel.":
      "Plus aucun décodeur vidéo pour cet écran. Fermez un écran, ou choisissez une chaîne en 720p.",
  "This screen couldn't play. Press OK for Reload or Change channel.":
      "Cet écran n'a pas pu lire. Appuyez sur OK pour Recharger ou Changer de chaîne.",
  "Only 4 screens fit this layout: the others were closed.":
      "Seuls 4 écrans tiennent dans cette disposition : les autres ont été fermés.",
  // V-Musik server: Second address (Media Hub sources).
  "Second address": "Deuxième adresse",
  "Used when the first address doesn't answer, like the box's Tailscale address away from home. The box adds it by itself when it can.": "Utilisée quand la première adresse ne répond pas, comme l'adresse Tailscale du boîtier hors de la maison. Le boîtier l'ajoute lui-même quand il le peut.",
  "That isn't a server address.": "Ce n'est pas une adresse de serveur.",
  "{tv} can't play music": "{tv} ne peut pas lire de musique",
  "Can't play music": "Ne peut pas lire de musique",
  "Update VesperTV on this TV": "Mettez à jour VesperTV sur ce téléviseur",
  'Pick a profile on the TV first, then try again.':
      "Choisissez d'abord un profil sur le téléviseur, puis réessayez.",
  '{phone} wants to play something. Pick a profile first.':
      "{phone} veut lancer quelque chose. Choisissez d'abord un profil.",
  // Programme pictures from TMDB (2026-12-07).
  "Programme pictures from TMDB": "Images des émissions de TMDB",
  "The preview box shows the programme's picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme's exact title.":
      "La fenêtre d'aperçu montre l'image de l'émission au lieu du logo de la chaîne quand rien ne joue, tout comme les enregistrements sur le serveur Dispatcharr. Trouvées avec votre clé TMDB, par le titre exact de l'émission.",
  'One row': 'Une rangée',
  'Playlists and Media Hub apart': 'Listes de lecture et Media Hub séparés',
  "Your playlists' movies and shows and the Media Hub's together in one row, or in two rows you can move or hide on their own. Just for this profile.":
      'Les films et séries de vos listes de lecture et ceux du Media Hub ensemble dans une rangée, ou dans deux rangées que vous pouvez déplacer ou masquer séparément. Seulement pour ce profil.',
  'Best match': 'Meilleure correspondance',
  'Newest first': 'Plus récents',
  'Oldest first': 'Plus anciens',
  // V-Musik settings > App > Music only (2026-12-09).
  "Music only":
      "Musique seulement",
  "VesperTV opens on V-Musik alone: no live TV, movies, shows or guide updates. Profiles, sync and the V-Musik server keep working.":
      "VesperTV s'ouvre sur V-Musik seul : pas de télé en direct, de films, de séries ni de mises à jour du guide. Les profils, la synchronisation et le serveur V-Musik continuent de fonctionner.",
  "Turn on Music only?":
      "Activer Musique seulement?",
  "Turn off Music only?":
      "Désactiver Musique seulement?",
  "VesperTV restarts to apply it. Music playing now stops.":
      "VesperTV redémarre pour l'appliquer. La musique en cours s'arrête.",
  "VesperTV settings":
      "Paramètres de VesperTV",
  "Profiles, sync, backups and updates":
      "Profils, synchronisation, sauvegardes et mises à jour",
  // V-Musik server: keep running on Windows (2026-12-09).
  "V-Musik server: playing":
      "Serveur V-Musik : en lecture",
  "V-Musik server: on":
      "Serveur V-Musik : activé",
  "Quit":
      "Quitter",
  "On this PC":
      "Sur ce PC",
  "Keep running when VesperTV is closed":
      "Continuer quand VesperTV est fermé",
  "Closing VesperTV leaves it in the notification area (beside the clock), so iPhones and Apple TVs can still play. Quit it from that icon.":
      "Fermer VesperTV le laisse dans la zone de notification (près de l'horloge), pour que les iPhone et Apple TV puissent encore jouer. Quittez-le depuis cette icône.",
  "Start with Windows":
      "Démarrer avec Windows",
  "VesperTV starts in the notification area when you sign in to Windows, without a window.":
      "VesperTV démarre dans la zone de notification à l'ouverture de votre session Windows, sans fenêtre.",
  "While an iPhone or Apple TV plays, this PC doesn't go to sleep.":
      "Pendant qu'un iPhone ou une Apple TV joue, ce PC ne se met pas en veille.",
  "If Windows asks, allow VesperTV on private networks.":
      "Si Windows le demande, autorisez VesperTV sur les réseaux privés.",
  "Windows didn't allow it. Try again.":
      "Windows ne l'a pas permis. Réessayez.",
  // Remote assistance: the helper (Help someone).
  'Help someone': "Aider quelqu'un",
  'See their VesperTV and press its buttons for them': 'Voir son VesperTV et appuyer sur ses boutons à sa place',
  'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.': 'La personne ouvre Paramètres > Aide > Assistance à distance et vous lit le code. Vous voyez alors son VesperTV et appuyez sur ses boutons avec votre télécommande, téléphone ou ordinateur.',
  'Enter the code shown on their screen': 'Entrez le code affiché sur son écran',
  'They open Settings > Help > Remote assistance on their box and read you the code.': 'La personne ouvre Paramètres > Aide > Assistance à distance sur son appareil et vous lit le code.',
  'Read this number to them:': 'Lisez-lui ce numéro :',
  'Waiting for them to press OK…': 'En attente de son OK…',
  "That code isn't open. Check it with them, or ask them for a new one.": "Ce code n'est pas ouvert. Vérifiez-le avec la personne ou demandez-lui un nouveau code.",
  'They said no.': 'La personne a refusé.',
  'They ended remote assistance.': "La personne a mis fin à l'assistance à distance.",
  'Too many tries from this network. Try again later.': "Trop d'essais depuis ce réseau. Réessayez plus tard.",
  'Remote assistance is busy right now. Try again in a minute.': "L'assistance à distance est occupée. Réessayez dans une minute.",
  'Remote assistance timed out.': "L'assistance à distance a expiré.",
  'You left.': 'Vous êtes parti.',
  'The connection was lost.': 'La connexion a été perdue.',
  'Waiting for their screen…': 'En attente de son écran…',
  'Your remote presses their buttons · Hold Back for options': 'Votre télécommande appuie sur ses boutons · Maintenez Retour pour les options',
  'Helping {name}': 'Vous aidez {name}',
  'Playing: {name}': 'En lecture : {name}',
  'Back to helping': "Revenir à l'aide",
  'Type text': 'Taper du texte',
  'Send their log': 'Envoyer son journal',
  'Reload their channel': 'Recharger sa chaîne',
  'Their log was sent: {code}': 'Son journal a été envoyé : {code}',
  "Their log couldn't be sent.": "Son journal n'a pas pu être envoyé.",
  'Their channel is reloading.': 'Sa chaîne se recharge.',
  "Their channel couldn't be reloaded.": "Sa chaîne n'a pas pu être rechargée.",
  'Sending their log…': 'Envoi de son journal…',
  'Reloading their channel…': 'Rechargement de sa chaîne…',
  'It goes into the field they have selected.': 'Le texte va dans le champ sélectionné sur son appareil.',
  'Left': 'Gauche',
  'Right': 'Droite',
  'Send': 'Envoyer',
  // Remote assistance: Mom's side (Settings > Help > Remote assistance).
  "The helper left.": "La personne qui vous aidait est partie.",
  "You said no. Nobody was connected.": "Vous avez refusé. Personne n'était connecté.",
  "Nobody used the code in time.": "Personne n'a utilisé le code à temps.",
  "Too many codes asked from here. Try again later.": "Trop de codes demandés depuis ce réseau. Réessayez plus tard.",
  "Remote assistance is busy. Try again in a minute.": "L'assistance à distance est occupée. Réessayez dans une minute.",
  "The connection was lost. Check the internet connection.": "La connexion a été perdue. Vérifiez la connexion Internet.",
  "Remote assistance stopped when VesperTV was closed.": "L'assistance à distance s'est arrêtée à la fermeture de VesperTV.",
  "Remote assistance stopped.": "L'assistance à distance s'est arrêtée.",
  "Getting a code...": "Obtention d'un code...",
  "Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.": "Donnez ce code à la personne qui vous aide. Elle ouvre VesperTV > Paramètres > Aide > Assistance à distance > Aider quelqu'un, ou pair.vespertv.app/help sur un téléphone ou un ordinateur.",
  "Waiting for them to type it...": "En attente de la saisie du code...",
  "Someone": "Quelqu'un",
  "Let {name} help you?": "Autoriser {name} à vous aider?",
  "They will see VesperTV's screen and press its buttons until you stop it. Only say yes if they read you this number:": "La personne verra l'écran de VesperTV et appuiera sur ses boutons jusqu'à ce que vous l'arrêtiez. Ne répondez oui que si elle vous lit ce numéro :",
  "Yes, let them help": "Oui, autoriser",
  "{name} is helping you": "{name} vous aide",
  "They see VesperTV's screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.": "Cette personne voit l'écran de VesperTV et peut appuyer sur ses boutons. Vous pouvez aussi continuer à utiliser la télécommande. Pour arrêter : appuyez sur Arrêter ici, ou maintenez Retour pendant 3 secondes n'importe où.",
  "Get a new code": "Obtenir un nouveau code",
  "Remote assistance": "Assistance à distance",
  "Let someone you trust help from their phone or TV": "Laissez une personne de confiance vous aider depuis son téléphone ou sa télé",
  "Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.": "« Obtenir de l'aide » affiche un code. La personne qui vous aide le saisit dans VesperTV (Paramètres > Aide > Assistance à distance > Aider quelqu'un) ou sur pair.vespertv.app/help, puis voit cet écran et appuie sur ses boutons. Vous dites oui d'abord, et vous pouvez l'arrêter à tout moment. « Aider quelqu'un » est l'inverse : vous voyez son VesperTV et appuyez sur ses boutons.",
  "{name} is helping you · Hold Back to stop": "{name} vous aide · Maintenez Retour pour arrêter",
  "{name} is helping you · Stop it in Settings > Help": "{name} vous aide · Arrêtez dans Paramètres > Aide",
  // Settings > Appearance > Look > OLED black (2026-12-09).
  "OLED black": "Noir OLED",
  "A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.":
      "Un fond noir pur, sans cases derrière les lignes : juste l'icône et le texte, jusqu'à ce que la télécommande soit sur une ligne. Seulement pour ce profil.",
  // Sports Trak: open on All leagues instead of the favourite league.
  "Open on my favourite league": "Ouvrir sur ma ligue favorite",
  "Off: Sports Trak opens on All leagues. Your favourite league keeps its star.":
      "Désactivé : Sports Trak s'ouvre sur Toutes les ligues. Votre ligue favorite garde son étoile.",
  // Continue Watching: hold OK > Details (the title's page).
  "Details": "Détails",
  "An AI app wants to mark {title} as watched.":
      "Une app d'IA veut marquer {title} comme vu.",
  "An AI app wants to mark {title} as unwatched.":
      "Une app d'IA veut marquer {title} comme non vu.",
  // Playlist Manager: the pane's tabs.
  "Overview": "Aperçu",
  "Updates": "Mises à jour",
  "Connection": "Connexion",
  "Login": "Identifiants",
  'This list has no movies or TV shows. They come with an Xtream Codes login (server, username and password).':
      "Cette liste n'a ni films ni séries. Ils viennent avec une connexion Xtream Codes (serveur, nom d'utilisateur et mot de passe).",
  'The link did not give a playlist: a web page or an empty list came back. Try again later.':
      "Le lien n'a pas donné de playlist : une page web ou une liste vide est revenue. Réessayez plus tard.",
  'Last update refused ({date}): the link gave {n} entries, the saved list has {m}. Update Content applies the new list anyway.':
      "Dernière mise à jour refusée ({date}) : le lien a donné {n} entrées, la liste enregistrée en a {m}. MAJ du contenu applique quand même la nouvelle liste.",
  'Last update refused ({date}): the link did not give a playlist (a web page or an empty list). The saved list stays.':
      "Dernière mise à jour refusée ({date}) : le lien n'a pas donné de playlist (une page web ou une liste vide). La liste enregistrée est conservée.",
  "By league": "Par ligue",
  'Album art':
      "Pochette de l'album",
  // VesperTV's own on-screen keyboard (TvTextFieldGate).
  "On-screen keyboard":
      "Clavier à l'écran",
  "The keyboard that comes up when you press OK on a text field. VesperTV's keyboard: for a TV whose own keyboard doesn't move with the remote. This device only.":
      "Le clavier qui s'ouvre quand vous appuyez sur OK dans un champ de texte. Clavier de VesperTV : pour un téléviseur dont le clavier ne bouge pas avec la télécommande. Cet appareil seulement.",
  "The keyboard that comes up when you click a text field. Apple's full-screen keyboard is the default. VesperTV's keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone's keyboard notification. This device only.":
      "Le clavier qui s'ouvre quand vous cliquez sur un champ de texte. Le clavier plein écran d'Apple est celui par défaut. Le clavier de VesperTV tape avec la télécommande par-dessus la page, sans dictée (Siri) ni saisie depuis la notification de clavier de votre iPhone. Cet appareil seulement.",
  "TV keyboard":
      "Clavier du téléviseur",
  "VesperTV's keyboard":
      "Clavier de VesperTV",
  "Letters, numbers and symbols; no voice typing":
      "Lettres, chiffres et symboles ; pas de saisie vocale",
  "The TV's keyboard isn't taking the remote.":
      "Le clavier du téléviseur ne répond pas à la télécommande.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.":
      "Le clavier de VesperTV s'utilise avec la télécommande : lettres, chiffres et symboles. Vous pouvez le changer dans Paramètres > Avancé > Correctifs d'appareil.",
  "Use VesperTV's keyboard":
      "Utiliser le clavier de VesperTV",
  "Keep the TV keyboard":
      "Garder le clavier du téléviseur",
  "OK types · hold OK: capital · Back closes":
      "OK écrit · maintenir OK : majuscule · Retour ferme",
  "Go":
      "OK",
  // Remote assistance: one row with a menu (Settings > Help).
  "Get help, or help someone from your phone or TV": "Recevez de l'aide, ou aidez quelqu'un depuis votre téléphone ou votre télé",
  "Get help": "Obtenir de l'aide",
  "Shows a code for someone you trust to type in": "Affiche un code que la personne de confiance saisit",
  "Keep playing on Home and Sports Trak":
      "Continuer la lecture sur Accueil et Sports Trak",
  "A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.":
      "Une chaîne en direct lue dans le guide continue quand vous ouvrez Accueil (dans son mini-lecteur) ou {tab}. Désactivé : elle s'arrête quand vous quittez le guide et reprend quand vous y revenez. Pour ce profil seulement.",
  "Keep playing after leaving V-Musik":
      "Continuer la lecture après avoir quitté V-Musik",
  "Off: the music pauses when you go back from V-Musik.":
      "Désactivé : la musique se met en pause quand vous revenez de V-Musik.",
  // Movies / TV Shows: History group, Remove from watch history.
  "History in Movies and TV Shows":
      "Historique dans Films et Séries",
  "A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.":
      "Un groupe Historique dans Films et Séries : les titres que vous avez regardés, du plus récent au plus ancien. Chaque profil a le sien.",
  "Hide History in Movies and TV Shows":
      "Masquer l'Historique dans Films et Séries",
  "Remove from watch history":
      "Retirer de l'historique de visionnage",
  "Removes this tab's titles from History and Continue Watching. Where you stopped in each is kept.":
      "Retire les titres de cet onglet de l'Historique et de Continuer à regarder. L'endroit où vous vous êtes arrêté dans chacun est conservé.",
  "Reminder position":
      "Position du rappel",
  "Bottom middle":
      "En bas au centre",
  "Where the resume reminder sits on the screen.":
      "Où le rappel de reprise s'affiche à l'écran.",
  // Setup walkthrough (2026-12-11).
  'If asked, allow VesperTV to find devices on your network.':
      'Si on vous le demande, autorisez VesperTV à trouver les appareils de votre réseau.',
  'Yes, walk me through it': "Oui, guidez-moi",
  'No, I know my way': "Non, je me débrouille",
  'First time on VesperTV?': "Première fois sur VesperTV ?",
  'A short walkthrough helps you add your playlist, tidy it up and set up the app the way you like. Every part can be skipped.':
      "Un court guide vous aide à ajouter votre liste, à la mettre en ordre et à régler l'app à votre goût. Chaque étape peut être passée.",
  'Back: return to the setup walkthrough':
      "Retour : revenir au guide de configuration",
  'Welcome': "Bienvenue",
  'Groups': "Groupes",
  'TV guide': "Guide TV",
  'Devices': "Appareils",
  'All set': "Tout est prêt",
  'Leave the walkthrough?': "Quitter le guide ?",
  'You can run it again any time: Settings > Help > Setup walkthrough.':
      "Vous pouvez le relancer à tout moment : Paramètres > Aide > Guide de configuration.",
  'Everything you set here is in Settings, to change any time.':
      "Tout ce que vous réglez ici se trouve dans les Paramètres, pour le changer à tout moment.",
  'Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).':
      "Tous les menus de maintien et raccourcis de la télécommande : Paramètres > Aide > Astuces télécommande (un code à ouvrir sur votre téléphone).",
  'Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.':
      "Demandez à Vesper : dites ou tapez ce que vous voulez, comme « lance le match de hockey » ou « agrandis le texte ». Vesper AI se trouve avec les onglets.",
  'Run this again: Settings > Help > Setup walkthrough.':
      "Pour le refaire : Paramètres > Aide > Guide de configuration.",
  "You're all set": "Tout est prêt",
  'Enjoy VesperTV.': "Bon visionnage avec VesperTV.",
  'Tidy up your groups': "Mettez vos groupes en ordre",
  'Most providers send hundreds of groups: countries, languages, sports, adult. Group Management hides the ones you never watch, so the guide is shorter, easier to browse and faster on small boxes. Nothing is deleted: you can show them again any time.\n\nA small playlist with a few groups? You can skip this.':
      "La plupart des fournisseurs envoient des centaines de groupes : pays, langues, sports, adulte. La Gestion des groupes masque ceux que vous ne regardez jamais : le guide est plus court, plus simple à parcourir et plus rapide sur les petits boîtiers. Rien n'est supprimé : vous pouvez les réafficher à tout moment.\n\nUne petite liste avec quelques groupes ? Vous pouvez passer cette étape.",
  'Open Group Management': "Ouvrir la Gestion des groupes",
  'Skip this part': "Passer cette étape",
  'Want to use your phone? Go all the way right on the top bar and pick Use your phone. Done when you are finished.':
      "Envie d'utiliser votre téléphone ? Allez tout à droite de la barre du haut et choisissez Utiliser votre téléphone. Terminé quand vous avez fini.",
  'Untick the groups you never watch, then Done.':
      "Décochez les groupes que vous ne regardez jamais, puis Terminé.",
  'Hide the groups you never watch. Later: Settings > Playlist Manager > your playlist > Group Management.':
      "Masquez les groupes que vous ne regardez jamais. Plus tard : Paramètres > Gestion des listes > votre liste > Gestion des groupes.",
  'Where do you want the tabs?': "Où voulez-vous les onglets ?",
  'Live TV, Movies, TV Shows and the other tabs: in a column on the left, or in a pill along the top. The pill can also slide away while you browse (Up brings it back).':
      "Télé en direct, Films, Séries et les autres onglets : dans une colonne à gauche, ou dans une pilule en haut. La pilule peut aussi disparaître pendant que vous parcourez (Haut la ramène).",
  'How big should things be?': "Quelle taille pour l'affichage ?",
  'Compact fits more on screen. Large has bigger text and rows, easier to read from the couch.':
      "Compact en met plus à l'écran. Grand a un texte et des lignes plus gros, plus faciles à lire depuis le canapé.",
  'Pick a colour': "Choisissez une couleur",
  'News': "Les infos",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File. From phone lets you type it all on your phone.':
      "Choisissez ce que votre fournisseur vous a donné : Xtream Codes (serveur, nom d'utilisateur, mot de passe), une M3U URL ou un Fichier. Du téléphone permet de tout saisir sur votre téléphone.",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File.':
      "Choisissez ce que votre fournisseur vous a donné : Xtream Codes (serveur, nom d'utilisateur, mot de passe), une M3U URL ou un Fichier.",
  'Add your playlist': "Ajoutez votre liste",
  'A playlist is what your TV provider gave you: an Xtream login (server, username and password), an M3U link, or a file. VesperTV comes with no channels of its own: everything you watch comes from your playlist.':
      "Une liste, c'est ce que votre fournisseur TV vous a donné : une connexion Xtream (serveur, nom d'utilisateur et mot de passe), un lien M3U ou un fichier. VesperTV n'a aucune chaîne en propre : tout ce que vous regardez vient de votre liste.",
  'Add another playlist': "Ajouter une autre liste",
  'Add a playlist': "Ajouter une liste",
  'You already have 1 playlist.': "Vous avez déjà 1 liste.",
  'You already have {n} playlists.': "Vous avez déjà {n} listes.",
  'No playlist was added. Try again, or skip this part and add one later in Settings > Playlist Manager.':
      "Aucune liste n'a été ajoutée. Réessayez, ou passez cette étape et ajoutez-en une plus tard dans Paramètres > Gestion des listes.",
  "I'll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before.":
      "Je vous guide pour ajouter votre liste, la régler et configurer l'app. Chaque étape peut être passée, et Retour revient à la page précédente.",
  "Let's start": "C'est parti",
  'Not now': "Pas maintenant",
  'Setup walkthrough': "Guide de configuration",
  'Playlist, groups, the look and more, step by step':
      "Liste, groupes, apparence et plus, pas à pas",
  // First-setup walkthrough: profile, home and Sports Trak pages.
  "A kids profile only shows the groups you allow, and its settings ask for your PIN.":
      "Un profil enfant n'affiche que les groupes que vous autorisez, et ses réglages demandent votre code PIN.",
  "Add a kids profile":
      "Ajouter un profil enfant",
  "Add a team, then hold OK on a team in the standings to follow it. Back when you are done.":
      "Ajoutez une équipe, puis maintenez OK sur une équipe du classement pour la suivre. Retour quand vous avez terminé.",
  "Add another kids profile":
      "Ajouter un autre profil enfant",
  "Add another profile":
      "Ajouter un autre profil",
  "Add leagues from the bank. OK shows or hides one of yours; hold OK to make it your favourite or send it back. Back when you are done.":
      "Ajoutez des ligues depuis la banque. OK affiche ou masque l'une des vôtres ; maintenez OK pour en faire votre favorite ou la renvoyer. Retour quand vous avez terminé.",
  "Choose a wallpaper":
      "Choisir un fond d'écran",
  "Choose leagues":
      "Choisir les ligues",
  "Choose my teams":
      "Choisir mes équipes",
  "Choose rows":
      "Choisir les rangées",
  "Choose what you see when VesperTV opens.":
      "Choisissez ce que vous voyez à l'ouverture de VesperTV.",
  "Edit my profile":
      "Modifier mon profil",
  "Follow your teams to see their next games and scores first, and get a reminder when they play.":
      "Suivez vos équipes pour voir d'abord leurs prochains matchs et scores, et recevoir un rappel quand elles jouent.",
  "Give your profile a name and a picture. Each profile keeps its own favourites, history and settings.":
      "Donnez un nom et une image à votre profil. Chaque profil garde ses propres favoris, son historique et ses réglages.",
  "Give yourself a name and a picture, and choose what VesperTV shows first when it opens.":
      "Donnez-vous un nom et une image, et choisissez ce que VesperTV affiche en premier à l'ouverture.",
  "Home shows rows: your recent channels, favourites, movies and more. Choose the ones you want to see.":
      "Accueil affiche des rangées : vos chaînes récentes, favoris, films et plus. Choisissez celles que vous voulez voir.",
  "How VesperTV starts":
      "Démarrage de VesperTV",
  "Is there a child watching?":
      "Un enfant regarde-t-il aussi ?",
  "Live scores, schedules and standings for the leagues you follow, with the channel showing each game. Choose the leagues you want to see.":
      "Scores en direct, calendriers et classements des ligues que vous suivez, avec la chaîne qui diffuse chaque match. Choisissez les ligues que vous voulez voir.",
  "Name the kids profile and pick a colour, then create it. Back when you are done.":
      "Nommez le profil enfant et choisissez une couleur, puis créez-le. Retour quand vous avez terminé.",
  "Name the new profile and create it. Back when you are done.":
      "Nommez le nouveau profil et créez-le. Retour quand vous avez terminé.",
  "Open Sports Trak on":
      "Ouvrir Sports Trak sur",
  "Open VesperTV on":
      "Ouvrir VesperTV sur",
  "Pick a picture, or send one from your phone. Back when you are done.":
      "Choisissez une image, ou envoyez-en une depuis votre téléphone. Retour quand vous avez terminé.",
  "Put a picture of your own behind Home. You can send it from your phone. This is optional.":
      "Mettez une image à vous derrière Accueil. Vous pouvez l'envoyer depuis votre téléphone. C'est facultatif.",
  "Set up a profile and a home screen?":
      "Configurer un profil et un écran d'accueil ?",
  "Set up my profile":
      "Configurer mon profil",
  "Skip it":
      "Passer",
  "Skip the profile setup?":
      "Passer la configuration du profil ?",
  "Start on all your leagues, or on one favourite league. You can change this any time in Settings.":
      "Démarrez sur toutes vos ligues, ou sur une ligue favorite. Vous pouvez le changer à tout moment dans les Réglages.",
  "Switch off the rows you do not want. Back when you are done.":
      "Désactivez les rangées dont vous ne voulez pas. Retour quand vous avez terminé.",
  "Type your name and save it, then pick a picture: send one from your phone or choose a photo. Back when you are done.":
      "Saisissez votre nom et enregistrez-le, puis choisissez une image : envoyez-en une depuis votre téléphone ou choisissez une photo. Retour quand vous avez terminé.",
  "You can do this later in Settings > Profiles.":
      "Vous pourrez le faire plus tard dans Réglages > Profils.",
  "Your profile":
      "Votre profil",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Start a sync here, or join one with its link code. Press Back to go on.":
      "Lancez une synchronisation ici, ou rejoignez-en une avec son code de liaison. Appuyez sur Retour pour continuer.",
  "VesperTV on another device too?":
      "VesperTV sur un autre appareil aussi ?",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Link one later with its code in Settings > Backup & devices > Sync.":
      "La synchronisation garde vos playlists, favoris, réglages et votre progression identiques sur chaque appareil lié. Liez-en un plus tard avec son code dans Paramètres > Sauvegarde et appareils > Synchronisation.",
  "Set up Sync":
      "Configurer la synchronisation",
  "Skip devices":
      "Passer les appareils",
  "Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.":
      "Lire sur la télé : maintenez un canal, un film ou un épisode sur ce téléphone et choisissez Lire sur la télé pour le lancer sur une télé avec VesperTV.",
  "Your remote":
      "Votre télécommande",
  "A few things that make the remote nicer. All of them are optional and stay in Settings.":
      "Quelques réglages pour rendre la télécommande plus agréable. Tous sont facultatifs et restent dans les Paramètres.",
  "Scan the code with your phone for every remote move. Press Back to go on.":
      "Scannez le code avec votre téléphone pour voir toutes les actions de la télécommande. Appuyez sur Retour pour continuer.",
  "Give a spare button on your remote a job. Press Back to go on.":
      "Donnez une fonction à un bouton libre de votre télécommande. Appuyez sur Retour pour continuer.",
  "How full the guide is shows here once your channels load.":
      "Le taux de remplissage du guide s'affiche ici une fois vos chaînes chargées.",
  "{n} of {m} channels have a guide.":
      "{n} chaînes sur {m} ont un guide.",
  "Your playlist's own guide loads by itself and updates on its own. It shows what is on now and next on each channel.":
      "Le guide de votre playlist se charge et se met à jour tout seul. Il montre ce qui passe maintenant et ensuite sur chaque chaîne.",
  "Skip TV guide":
      "Passer le guide télé",
  "Tick the countries you want, pick Add, then press Back to go on.":
      "Cochez les pays voulus, choisissez Ajouter, puis appuyez sur Retour pour continuer.",
  "Only {p} % of your channels have a guide. Free guides by country can fill many of the others: the countries your groups name are ticked already.":
      "Seulement {p} % de vos chaînes ont un guide. Les guides gratuits par pays peuvent combler beaucoup d'autres : les pays nommés par vos groupes sont déjà cochés.",
  "Add free guides":
      "Ajouter des guides gratuits",
  "Guide updates":
      "Mises à jour du guide",
  "How often the guide downloads again. Every 12 hours suits most playlists; a slow box is happier with fewer updates.":
      "Fréquence de téléchargement du guide. Toutes les 12 heures convient à la plupart des playlists ; un boîtier lent préfère moins de mises à jour.",
  "The guide and your playlists stay fresh overnight, ready when you open the app.":
      "Le guide et vos playlists restent à jour pendant la nuit, prêts à l'ouverture de l'app.",
  "Your own media server: Jellyfin, Emby, Plex or Silo.":
      "Votre propre serveur multimédia : Jellyfin, Emby, Plex ou Silo.",
  "A V-Musik server: an Android box or computer with VesperTV shares its V-Musik. Add its address like a Jellyfin server.":
      "Un serveur V-Musik : un boîtier Android ou un ordinateur avec VesperTV partage son V-Musik. Ajoutez son adresse comme un serveur Jellyfin.",
  "Trakt or Simkl: your watch list and what you watched, as rows.":
      "Trakt ou Simkl : votre liste à voir et ce que vous avez regardé, en rangées.",
  "Media Hub plays films and shows from sources you add yourself. VesperTV comes with no content of its own. You can add them now or later in Settings > Media Hub sources.":
      "Media Hub lit des films et séries issus de sources que vous ajoutez vous-même. VesperTV n'inclut aucun contenu. Vous pouvez les ajouter maintenant ou plus tard dans Paramètres > Sources Media Hub.",
  "Skip Media Hub":
      "Passer Media Hub",
  "Add a source, then press Back to go on.":
      "Ajoutez une source, puis appuyez sur Retour pour continuer.",
  "When you are done here, press Back to go on.":
      "Quand vous avez terminé ici, appuyez sur Retour pour continuer.",
  "Skip V-Musik":
      "Passer V-Musik",
  "A longer swipe moves the selection: a light touch does nothing.":
      "Il faut un glissement plus long pour déplacer la sélection : un effleurement ne fait rien.",
  "Right for most people. VesperTV starts on this one.":
      "Convient à la plupart des gens. VesperTV démarre sur ce réglage.",
  "The lightest touch moves the selection.":
      "Le moindre effleurement déplace la sélection.",
  "Try a swipe after picking: it changes at once.":
      "Essayez un glissement après votre choix : le changement est immédiat.",
  // Walkthrough: Basic or Advanced (2026-12-12).
  "How do you want to use VesperTV?":
      "Comment voulez-vous utiliser VesperTV?",
  "Keep it simple, or have everything VesperTV can do. Both play your playlists the same way.":
      "Restez simple, ou profitez de tout ce que VesperTV peut faire. Les deux lisent vos playlists de la même façon.",
  "Basic":
      "De base",
  "Your typical basic IPTV player":
      "Le lecteur IPTV de base, tout simplement",
  "The Universal Media Player":
      "Le lecteur multimédia universel",
  "Live TV with the classic compact guide":
      "La télé en direct avec le guide compact classique",
  "Groups that fold away":
      "Des groupes qui se replient",
  "Movies and TV Shows from your playlist":
      "Les films et séries de votre playlist",
  "A plain look, without Refined finish":
      "Un look sobre, sans Finition raffinée",
  "No Home, profiles, {sports}, Media Hub or V-Musik":
      "Pas d'Accueil, de profils, de {sports}, de Media Hub ni de V-Musik",
  "No Home, profiles, {sports} or Media Hub":
      "Pas d'Accueil, de profils, de {sports} ni de Media Hub",
  "Home with your own rows and profiles":
      "L'Accueil avec vos propres rangées et profils",
  "{sports}: live scores and the channel for each game":
      "{sports} : les scores en direct et la chaîne de chaque match",
  "The Media Hub: your own media servers and sources":
      "Le Media Hub : vos propres serveurs multimédias et sources",
  "Multiview: several channels at once":
      "Multiview : plusieurs chaînes à la fois",
  "V-Musik: your music, in its own tab":
      "V-Musik : votre musique, dans son propre onglet",
  "You can switch any time in {place}.":
      "Vous pouvez changer à tout moment dans {place}.",
  // Playback > Live TV (HVACMike, 2026-12-12).
  "Free the connection when you leave":
      "Libérer la connexion quand vous quittez",
  "With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.":
      "Avec une chaîne en direct, VesperTV libère sa connexion à votre fournisseur 2 minutes après que vous avez quitté l'application avec le bouton Accueil, pour qu'une autre télé ou application puisse utiliser votre compte. Au retour, la chaîne reprend en direct, un peu plus lentement que d'habitude.",
  "With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.":
      "Quand une chaîne en direct joue, VesperTV libère sa connexion à votre fournisseur dès que vous quittez l'app (le bouton TV, une autre app, l'économiseur d'écran), pour qu'une autre télé ou app puisse utiliser votre compte. Au retour, la chaîne reprend en direct.",
  // Apple parity: on-screen updates, network recordings on Home (2026-12-12).
  "Update while VesperTV is not in use":
      "Mettre à jour quand VesperTV n'est pas utilisé",
  "While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Quand VesperTV reste à l'écran sans que personne ne l'utilise, le guide et vos playlists se mettent à jour selon leur calendrier habituel, prêts à votre retour. Jamais pendant une lecture, un enregistrement ou de la musique V-Musik, ni dans les 30 minutes après la télécommande.",
  "The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.":
      "Les derniers enregistrements de votre dossier réseau, dans une rangée de l'Accueil. OK en lit un. Pour ce profil seulement.",
  // Posters > Make it your own (2026-12-12).
  "Posters":
      "Affiches",
  "Vertical":
      "Verticales",
  "Wide (16:9)":
      "Larges (16:9)",
  "Make it your own…":
      "Personnaliser…",
  "Card size, rounded corners, spacing and titles":
      "Taille des cartes, coins arrondis, espacement et titres",
  "How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.":
      "L'affichage des films et séries dans les rangées et les grilles. Larges : des cartes 16:9 plus grandes avec l'image de fond; un titre qui n'en a pas montre son affiche jusqu'à ce que le fournisseur l'envoie. Pour ce profil seulement.",
  "Card size":
      "Taille des cartes",
  "Rounded corners":
      "Coins arrondis",
  "Card width":
      "Largeur des cartes",
  "Card height":
      "Hauteur des cartes",
  "Card spacing":
      "Espacement des cartes",
  "Show titles":
      "Afficher les titres",
  "Reset to default":
      "Rétablir par défaut",
  "Apply":
      "Appliquer",
  "Discard":
      "Annuler les changements",
  "Apply your changes?":
      "Appliquer vos changements?",
  "Title {n}":
      "Titre {n}",
  "{count} per row · {gap} px between cards":
      "{count} par rangée · {gap} px entre les cartes",
  "Square":
      "Carrés",
  "{n} px":
      "{n} px",
  "Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.":
      "Les changements s'affichent d'abord ici. Appliquer les met sur chaque rangée et grille de films et séries, pour ce profil.",
  // V-Musik: Personalize (2026-12-12).
  "Personalize":
      "Personnaliser",
  "Make V-Musik yours":
      "Faites de V-Musik le vôtre",
  "Step {n} of {total}":
      "Étape {n} sur {total}",
  "Genres":
      "Genres",
  "Pick the kinds of music you like.":
      "Choisissez les styles de musique que vous aimez.",
  "Optional: countries whose charts and artists you want to see.":
      "Facultatif : les pays dont vous voulez voir les classements et les artistes.",
  "Pick artists you like: their songs and stations fill your Home.":
      "Choisissez des artistes que vous aimez : leurs chansons et leurs stations remplissent votre Accueil.",
  "Search for an artist":
      "Rechercher un artiste",
  "{n} picked":
      "{n} choisis",
  "No artists found.":
      "Aucun artiste trouvé.",
  "Search for an artist you like.":
      "Recherchez un artiste que vous aimez.",
  "Pick genres, artists and countries you like: Home starts from them.":
      "Choisissez des genres, des artistes et des pays que vous aimez : l'Accueil part de là.",
  "Your artists":
      "Vos artistes",
  "From your picks":
      "D'après vos choix",
  "Based on your picks":
      "D'après vos choix",
  "Top in {country}":
      "Top {country}",
  "Pick genres, artists and countries you like":
      "Choisissez des genres, des artistes et des pays que vous aimez",
  "Genres: {n}":
      "Genres : {n}",
  "Artists: {n}":
      "Artistes : {n}",
  "{range} (shown as SDR)": "{range} (affiché en SDR)",
  // V-Musik Home chips switch (2026-12-12).
  "My genres":
      "Mes genres",
  // Stream sources: Same show (2026-12-12).
  "Also on":
      "Aussi sur",
  "Up/Down: browse · OK: watch · Left: sources":
      "Haut/Bas : parcourir · OK : regarder · Gauche : sources",
  "No other channel shows this now.":
      "Aucune autre chaîne ne la diffuse en ce moment.",
  "Load more ({n} more)":
      "Afficher plus ({n} de plus)",
  "Same episode":
      "Même épisode",
  // Movies / TV Shows: their own search (2026-12-12).
  'Show results in a grid': 'Afficher les résultats en grille',
  'Show results in rows': 'Afficher les résultats en rangées',
  "Search Movies":
      "Rechercher des films",
  "Search TV Shows":
      "Rechercher des séries",
  // Movies / TV Shows: search in the section (2026-12-12).
  "{n} movies":
      "{n} films",
  "{n} shows":
      "{n} séries",
  "No movies match this search.":
      "Aucun film ne correspond à cette recherche.",
  "No shows match this search.":
      "Aucune série ne correspond à cette recherche.",
  // TV PiP (2026-12-13)
  "PiP couldn't start on this box.":
      "Le PiP n'a pas pu démarrer sur ce boîtier.",
  "Back to VesperTV":
      "Retour à VesperTV",
  "Close PiP":
      "Fermer le PiP",
  "Move to another corner":
      "Déplacer dans un autre coin",
  "Open the page":
      "Ouvrir la page",
  "PiP closed: another app took the video decoder.":
      "PiP fermé : une autre appli a pris le décodeur vidéo.",
  "PiP keeps the picture in a corner over your other apps, which Android only allows once VesperTV has \"Display over other apps\": turn it on for VesperTV on the next page, then press PiP again.":
      "Le PiP garde l'image dans un coin par-dessus vos autres applis, ce qu'Android ne permet qu'une fois que VesperTV a « l'affichage par-dessus d'autres applis » : activez-le pour VesperTV sur la page suivante, puis appuyez de nouveau sur PiP.",
  "PiP window":
      "Fenêtre PiP",
  "Playing in PiP":
      "Lecture en PiP",
  "Press Home to leave VesperTV. OK on the channel brings it back to full screen.":
      "Appuyez sur Accueil pour quitter VesperTV. OK sur la chaîne la remet en plein écran.",
  "Size":
      "Taille",
  "Sound off":
      "Son coupé",
  "Sound on":
      "Son activé",
  "This box has no page to allow Display over other apps, so PiP can't work on it.":
      "Ce boîtier n'a pas de page pour autoriser l'affichage par-dessus d'autres applis, donc le PiP ne peut pas y fonctionner.",
  "VesperTV PiP":
      "VesperTV PiP",
  "Voice typing didn't work. Try again, or type.":
      "La saisie vocale n'a pas fonctionné. Réessayez, ou tapez.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols, and its microphone key types what you say. You can change it in Settings > Advanced > Device fixes.":
      "Le clavier de VesperTV s'utilise avec la télécommande : lettres, chiffres et symboles, et sa touche micro tape ce que vous dites. Vous pouvez le changer dans Paramètres > Avancé > Correctifs d'appareil.",
  "Letters, numbers, symbols, and a microphone key where the box can type by voice":
      "Lettres, chiffres, symboles, et une touche micro si l'appareil permet la saisie vocale",
  "Letters, numbers and symbols. Fire TV gives apps no voice typing: for the remote's microphone, keep the TV keyboard":
      "Lettres, chiffres et symboles. Fire TV n'offre pas la saisie vocale aux applications : pour le micro de la télécommande, gardez le clavier de la télé",
  // Frost theme (2026-12-14).
  "Frost theme": "Thème givré",
  "Frosted glass panels over a soft glow in your theme colours, or over your Home wallpaper. Just for this profile.":
      "Des panneaux en verre dépoli sur une lueur douce aux couleurs de votre thème, ou sur votre fond d’écran de l’accueil. Pour ce profil seulement.",
  "Remote: {phone}":
      "Télécommande : {phone}",
  "Allow {phone} to control VesperTV on this TV?":
      "Autoriser {phone} à contrôler VesperTV sur ce téléviseur ?",
  "Connecting to {tv}…":
      "Connexion à {tv}…",
  "{tv} didn't allow this phone":
      "{tv} n'a pas autorisé ce téléphone",
  "{tv} is asking about another phone. Try again.":
      "{tv} pose déjà la question pour un autre téléphone. Réessayez.",
  "Pick a profile on {tv} first":
      "Choisissez d'abord un profil sur {tv}",
  "Turn on Play on TV on {tv}":
      "Activez « Lire sur la télé » sur {tv}",
  "Not on the same Wi-Fi as {tv}":
      "Pas sur le même Wi-Fi que {tv}",
  "Add to Home screen":
      "Ajouter à l'écran d'accueil",
  "This phone's home screen doesn't take shortcuts":
      "L'écran d'accueil de ce téléphone n'accepte pas les raccourcis",
  "Choose a TV":
      "Choisir une TV",
  "No TV found on this Wi-Fi. Open VesperTV on your TV.":
      "Aucune TV trouvée sur ce Wi-Fi. Ouvrez VesperTV sur votre TV.",
  "Sections":
      "Sections",
  "Edit order":
      "Modifier l'ordre",
  "Options":
      "Options",
  "Recall":
      "Rappel",
  "Round trip":
      "Aller-retour",
  "Press to TV":
      "Appui → TV",
  "Keep at least two tabs":
      "Gardez au moins deux onglets",
  "The same order as the tabs on the TV. Drag a tab under \"In More\" to put it in More.":
      "Le même ordre que les onglets de la TV. Faites glisser un onglet sous « Dans Plus » pour le mettre dans Plus.",
  "In More":
      "Dans Plus",
  "Nothing is playing on the TV":
      "Rien n'est en lecture sur la TV",
  "Arrows and OK":
      "Flèches et OK",
  "Type for the TV":
      "Saisir pour la TV",
  "Typing on the TV":
      "Saisie sur la TV",
  "Drive VesperTV on your TV from this phone":
      "Pilotez VesperTV sur votre TV depuis ce téléphone",
  "Enter the TV's address":
      "Saisir l'adresse de la TV",
  "Full screen on the TV":
      "Plein écran sur la TV",
  "Add this page to your Home screen to keep the remote one tap away.":
      "Ajoutez cette page à votre écran d'accueil pour garder la télécommande à portée de doigt.",
  "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.":
      "Impossible de joindre la TV. VesperTV y est-il ouvert ? Si son adresse a changé, scannez à nouveau son code QR.",
  "Scan the QR code on your TV: Settings > Backup & devices > Vesper Remote.":
      "Scannez le code QR sur votre TV : Paramètres > Sauvegarde et appareils > Vesper Remote.",
  "This TV no longer knows this phone. Scan the QR code on the TV again.":
      "Cette TV ne reconnaît plus ce téléphone. Scannez à nouveau le code QR sur la TV.",
  "This is another TV. Scan the QR code on the TV you want to use.":
      "C'est une autre TV. Scannez le code QR sur la TV que vous voulez utiliser.",
  "Vesper Remote uses the Play on TV switch, which is off on this TV.":
      "Vesper Remote utilise l'interrupteur Lire sur la télé, désactivé sur cette TV.",
  "Turn on Play on TV":
      "Activer Lire sur la télé",
  "Connect this TV to Wi-Fi to use Vesper Remote.":
      "Connectez cette TV au Wi-Fi pour utiliser Vesper Remote.",
  "Scan with your phone's camera: it becomes this TV's remote, no app needed.":
      "Scannez avec l'appareil photo de votre téléphone : il devient la télécommande de cette TV, sans application.",
  "Your phone and this TV on the same Wi-Fi. Add the page to the phone's Home screen to keep it.":
      "Votre téléphone et cette TV sur le même Wi-Fi. Ajoutez la page à l'écran d'accueil du téléphone pour la garder.",
  "Vesper Remote uses the Play on TV switch, which is off on this computer.":
      "Vesper Remote utilise l'interrupteur Lire sur la télé, désactivé sur cet ordinateur.",
  "Connect this computer to your home network to use Vesper Remote.":
      "Connectez cet ordinateur à votre réseau domestique pour utiliser Vesper Remote.",
  "Scan with your phone's camera: it becomes this computer's remote, no app needed.":
      "Scannez avec l'appareil photo de votre téléphone : il devient la télécommande de cet ordinateur, sans application.",
  "Your phone and this computer on the same home network. Add the page to the phone's Home screen to keep it.":
      "Votre téléphone et cet ordinateur sur le même réseau domestique. Ajoutez la page à l'écran d'accueil du téléphone pour la garder.",
  "Windows may ask the first time: allow VesperTV on private networks.":
      "Windows peut le demander la première fois : autorisez VesperTV sur les réseaux privés.",
  "Each code is new: every phone keeps its own. Play on TV > Forget allowed phones removes them.":
      "Chaque code est nouveau : chaque téléphone garde le sien. Lire sur la télé > Oublier les téléphones autorisés les supprime.",
  "Your phone as the remote: scan a code, no app needed":
      "Votre téléphone comme télécommande : scannez un code, sans application",
  // Setup through a phone (General).
  "A PIN for the TV (4 digits): it keeps the kids profile closed":
      "Un code PIN pour la télé (4 chiffres) : il garde le profil enfant fermé",
  "A child watches too: add a kids profile":
      "Un enfant regarde aussi : ajoutez un profil enfant",
  "Add a playlist first.":
      "Ajoutez d'abord une liste de lecture.",
  "Add the playlist":
      "Ajouter la liste de lecture",
  "All set!":
      "Tout est prêt !",
  "Basic or Advanced":
      "Basique ou avancé",
  "Checking the playlist…":
      "Vérification de la liste de lecture…",
  "Checking with your provider…":
      "Vérification auprès de votre fournisseur…",
  "Connect this TV to Wi-Fi first.":
      "Connectez d'abord cette télé au Wi-Fi.",
  "Done with groups":
      "Groupes terminés",
  "EPG (XMLTV) URL (optional)":
      "URL EPG (XMLTV) (facultatif)",
  "Each choice shows on the TV at once.":
      "Chaque choix s'affiche tout de suite sur la télé.",
  "Enjoy VesperTV. Everything is in Settings on the TV.":
      "Profitez de VesperTV. Tout se trouve dans les Paramètres, sur la télé.",
  "Finish":
      "Terminer",
  "Finish closes the setup on the TV. Everything stays in Settings there.":
      "Terminer ferme la configuration sur la télé. Tout reste dans les Paramètres.",
  "Hide the groups you never watch: a shorter guide, faster on small boxes. Nothing is deleted.":
      "Masquez les groupes que vous ne regardez jamais : un guide plus court, plus rapide sur les petits boîtiers. Rien n'est supprimé.",
  "It opens in a new tab. Come back to this one when you are done.":
      "Elle s'ouvre dans un nouvel onglet. Revenez à celui-ci quand vous avez terminé.",
  "M3U playlist URL":
      "URL de la liste M3U",
  "Open the groups page":
      "Ouvrir la page des groupes",
  "Pick at least one league.":
      "Choisissez au moins une ligue.",
  "Scan the QR code on the TV: its setup walkthrough > Set up through my phone.":
      "Scannez le code QR sur la télé : son guide de configuration > Configurer avec mon téléphone.",
  "Scan with your phone's camera, on the same Wi-Fi. The whole setup is on the phone, and each step happens here at once.":
      "Scannez avec l'appareil photo de votre téléphone, sur le même Wi-Fi. Toute la configuration se fait sur le téléphone, et chaque étape s'applique ici tout de suite.",
  "Set up through my phone":
      "Configurer avec mon téléphone",
  "Set up through your phone":
      "Configurer avec votre téléphone",
  "Setup through your phone uses the Play on TV switch, which is off on this device.":
      "La configuration avec votre téléphone utilise l'option Lire sur la télé, qui est désactivée sur cet appareil.",
  "Something went wrong. Try again.":
      "Une erreur s'est produite. Réessayez.",
  "The PIN is 4 digits.":
      "Le code PIN comporte 4 chiffres.",
  "The TV and this page change at once.":
      "La télé et cette page changent en même temps.",
  "The TV did not answer. Try again.":
      "La télé n'a pas répondu. Réessayez.",
  "The TV's PIN":
      "Le code PIN de la télé",
  "The child's name":
      "Le nom de l'enfant",
  "The leagues you follow: live scores and the channel for each game.":
      "Les ligues que vous suivez : scores en direct et la chaîne de chaque match.",
  "The setup is closed on {tv}. Pick Set up through my phone on its first setup page to go on.":
      "La configuration est fermée sur {tv}. Choisissez Configurer avec mon téléphone sur sa première page de configuration pour continuer.",
  "Type a name.":
      "Saisissez un nom.",
  "Use the remote instead":
      "Utiliser plutôt la télécommande",
  "What VesperTV shows when it starts.":
      "Ce que VesperTV affiche au démarrage.",
  "What the kids profile can watch is picked on the TV: Settings > Profiles.":
      "Ce que le profil enfant peut regarder se choisit sur la télé : Paramètres > Profils.",
  "What your provider gave you: an Xtream Codes login or an M3U link. VesperTV comes with no channels.":
      "Ce que votre fournisseur vous a remis : des identifiants Xtream Codes ou un lien M3U. VesperTV n'inclut aucune chaîne.",
  "Your name":
      "Votre nom",
  "Your phone":
      "Votre téléphone",
  "skipped":
      "ignoré",
  "{phone} is setting up this TV. Each step shows here.":
      "{phone} configure cette télé. Chaque étape s'affiche ici.",
  // News (lib/services/news/).
  "Adds a News tab: headlines from public news feeds for your country and region (Settings > News).":
      "Ajoute un onglet Nouvelles : les manchettes des fils de nouvelles publics de votre pays et région (Réglages > Nouvelles).",
  "Adds a News tab: headlines, summaries and pictures from public news feeds (no full articles). OK on a story shows a code to read it on your phone and the live channels from your playlists that carry it.":
      "Ajoute un onglet Nouvelles : manchettes, résumés et images des fils de nouvelles publics (pas d'articles complets). OK sur une nouvelle montre un code pour la lire sur votre téléphone et les chaînes en direct de vos listes qui en parlent.",
  "Adds your state, province or region's local news. A region with no outlet of its own reads Google News for that place.":
      "Ajoute les nouvelles locales de votre état, province ou région. Une région sans média à elle lit Google Actualités pour cet endroit.",
  "BREAKING":
      "DERNIÈRE HEURE",
  "Breaking news":
      "Dernière heure",
  "Climate":
      "Climat",
  "Economy":
      "Économie",
  "Entertainment":
      "Divertissement",
  "Gaming":
      "Jeux vidéo",
  "Headlines from public news feeds, by country and region.":
      "Les manchettes des fils de nouvelles publics, par pays et région.",
  "Health":
      "Santé",
  "Play/Pause: read it or watch it live":
      "Lecture/Pause : la lire ou la regarder en direct",
  "National":
      "National",
  "News tab":
      "Onglet Nouvelles",
  "No channel for this story in your playlists.":
      "Aucune chaîne pour cette nouvelle dans vos listes.",
  "No stories here right now.":
      "Aucune nouvelle ici pour le moment.",
  "Not on a Kids profile":
      "Pas sur un profil Enfants",
  "OK: read the story · Hold OK: hide this outlet · Outlets and region: Settings > News":
      "OK : lire la nouvelle · OK maintenu : masquer ce média · Médias et région : Réglages > Nouvelles",
  "Outlets":
      "Médias",
  "Politics":
      "Politique",
  "Region":
      "Région",
  "Scan to read the whole story on your phone":
      "Scannez pour lire la nouvelle complète sur votre téléphone",
  "Science":
      "Science",
  "Tech":
      "Techno",
  "This device's country":
      "Le pays de cet appareil",
  "Top stories":
      "À la une",
  "Topics":
      "Sujets",
  "Where":
      "Où",
  "While VesperTV is open, a small pop-up at the top left when three or more of your outlets put the same story at the top within half an hour. It never takes the remote.":
      "Pendant que VesperTV est ouvert, une petite fenêtre en haut à gauche quand trois de vos médias ou plus mettent la même nouvelle en tête en moins d'une demi-heure. Elle ne prend jamais la télécommande.",
  "Whole country":
      "Tout le pays",
  "just now":
      "à l'instant",
  "{n} h ago":
      "il y a {n} h",
  "{n} min ago":
      "il y a {n} min",
  "{outlet} hidden. Settings > News brings it back.":
      "{outlet} masqué. Réglages > Nouvelles le remet.",
  // The App Store subscription (lib/services/app_purchase.dart).
  "VesperTV subscription":
      "Abonnement VesperTV",
  "Watch your own playlists, guide, Media Hub and Sports Trak on your iPhone, iPad and Apple TV.":
      "Regardez vos propres listes, le guide, le Media Hub et Sports Trak sur votre iPhone, iPad et Apple TV.",
  "Loading prices…":
      "Chargement des prix…",
  "The App Store didn't answer. Check the network and try again.":
      "L'App Store n'a pas répondu. Vérifiez le réseau et réessayez.",
  "Start the free trial":
      "Commencer l'essai gratuit",
  "{trial}, then {renewal}.":
      "{trial}, puis {renewal}.",
  "Subscribe for {renewal}":
      "S'abonner pour {renewal}",
  "Lifetime for {price}":
      "À vie pour {price}",
  "Lifetime: pay once, no renewals.":
      "À vie : un seul paiement, aucun renouvellement.",
  "Restore Purchases":
      "Restaurer les achats",
  "Manage subscription":
      "Gérer l'abonnement",
  "Terms of Use":
      "Conditions d'utilisation",
  "Privacy Policy":
      "Politique de confidentialité",
  "Thank you! Enjoy VesperTV.":
      "Merci! Bon visionnement avec VesperTV.",
  "Waiting for approval. VesperTV opens up once it is approved.":
      "En attente d'approbation. VesperTV s'ouvre dès que c'est approuvé.",
  "Nothing to restore on this Apple Account.":
      "Rien à restaurer sur ce compte Apple.",
  "On Apple TV: Settings > Users and Accounts > your account > Subscriptions.":
      "Sur l'Apple TV : Réglages > Utilisateurs et comptes > votre compte > Abonnements.",
  "Scan to read it on your phone":
      "Scannez pour le lire sur votre téléphone",
  "Payment is charged to your Apple Account. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the period. Manage or cancel it in your Apple Account settings.":
      "Le paiement est facturé à votre compte Apple. L'abonnement se renouvelle automatiquement sauf s'il est annulé au moins 24 heures avant la fin de la période. Gérez-le ou annulez-le dans les réglages de votre compte Apple.",
  "{n}-day free trial":
      "Essai gratuit de {n} jours",
  "{n}-week free trial":
      "Essai gratuit de {n} semaines",
  "{n}-month free trial":
      "Essai gratuit de {n} mois",
  "{n}-year free trial":
      "Essai gratuit de {n} ans",
  "{price} a year":
      "{price} par année",
  "{price} a month":
      "{price} par mois",
  "{price} a week":
      "{price} par semaine",
  "Not subscribed":
      "Non abonné",
  "Lifetime: thank you!":
      "À vie : merci!",
  "Subscribed":
      "Abonné",
  "Free trial until {date}":
      "Essai gratuit jusqu'au {date}",
  "Subscribed until {date}":
      "Abonné jusqu'au {date}",
  "Videos play with the VesperTV subscription. Start the free trial with Subscription below, or later from Settings > Help.":
      "Les vidéos jouent avec l'abonnement VesperTV. Commencez l'essai gratuit avec Abonnement ci-dessous, ou plus tard dans Réglages > Aide.",
  "Subscription":
      "Abonnement",
  "Purchases are turned off on this device (Screen Time).":
      "Les achats sont désactivés sur cet appareil (Temps d'écran).",
  "Open Settings > your name > Subscriptions.":
      "Ouvrez Réglages > votre nom > Abonnements.",
  "Regions in {country}":
      "Régions : {country}",
  "Adds this state, province or region's local news. Pick as many as you like. A region with no outlet of its own reads Google News for that place.":
      "Ajoute les nouvelles locales de cet état, province ou région. Choisissez-en autant que vous voulez. Une région sans média à elle lit Google Actualités pour cet endroit.",
  "Regions in other countries":
      "Régions d'autres pays",
  "Add a region from another country":
      "Ajouter une région d'un autre pays",
  "For a region across a border: its local news joins your feed, your country stays the main one.":
      "Pour une région de l'autre côté d'une frontière : ses nouvelles locales s'ajoutent, votre pays reste le principal.",
  "Read the full story":
      "Lire la nouvelle complète",
  "This story can't be shown here, scan to read it on your phone.":
      "Cette nouvelle ne peut pas s'afficher ici, scannez pour la lire sur votre téléphone.",
  "Read on {outlet}":
      "Lire sur {outlet}",
  "PiP window style":
      "Style de la fenêtre PiP",
  "How the player's PiP plays over other apps. Automatic: VesperTV's own window when the box allows Display over other apps, else Android's picture in picture. Google TV's home screen hides VesperTV's window: pick Android's picture in picture there.":
      "Comment le PiP du lecteur joue par-dessus les autres applis. Automatique : la fenêtre de VesperTV quand le boîtier autorise Superposition sur d'autres applis, sinon le picture-in-picture d'Android. L'écran d'accueil de Google TV cache la fenêtre de VesperTV : choisissez alors le picture-in-picture d'Android.",
  "VesperTV's window":
      "La fenêtre de VesperTV",
  "Android's picture in picture":
      "Le picture-in-picture d'Android",
  "This box doesn't offer it":
      "Ce boîtier ne le propose pas",
  "On this box: {style}.":
      "Sur ce boîtier : {style}.",
  "No PiP":
      "Pas de PiP",
  "Profiles on this device":
      "Profils sur cet appareil",
  "The profile in use stays on this device. Switch to another one first.":
      "Le profil utilisé reste sur cet appareil. Passez d'abord à un autre.",
  "At least one profile stays on this device.":
      "Au moins un profil reste sur cet appareil.",
  "Choose the profiles this device offers in \"Who is watching?\" and on Home. The others stay in the sync: their favourites and watch history keep syncing, and they can be shown here again at any time. A profile made on another device shows here from the next start.":
      "Choisissez les profils que cet appareil propose dans « Qui regarde? » et sur l'Accueil. Les autres restent dans la synchro : leurs favoris et leur historique continuent de se synchroniser, et ils peuvent revenir ici à tout moment. Un profil créé sur un autre appareil apparaît ici au prochain démarrage.",
  "Not on this device":
      "Pas sur cet appareil",
  "Show here":
      "Afficher ici",
  "It is deleted on every device in sync, also where it is not shown.":
      "Il est supprimé sur tous les appareils synchronisés, même là où il n'est pas affiché.",
  "Show \"{name}\" on this device?":
      "Afficher « {name} » sur cet appareil?",
  "This profile is not on this device. Show it here to switch to it.":
      "Ce profil n'est pas sur cet appareil. Affichez-le ici pour y passer.",
  "Show on this device":
      "Afficher sur cet appareil",
  "The profile in use stays on this device.":
      "Le profil utilisé reste sur cet appareil.",
  "Off: not in \"Who is watching?\" or on Home here. It keeps syncing.":
      "Désactivé : pas dans « Qui regarde? » ni sur l'Accueil ici. Il continue de se synchroniser.",
  "Read it":
      "Lire à voix haute",
  "Stop reading":
      "Arrêter la lecture",
  "Volume up":
      "Volume +",
  "Volume down":
      "Volume -",
  "Muted":
      "Son coupé",
  'Box volume':
      "Volume du boîtier",
  'VesperTV volume':
      "Volume de VesperTV",
  "VesperTV's volume: {n}%":
      "Volume de VesperTV : {n} %",
  "VesperTV's sound is off":
      "Le son de VesperTV est coupé",
  'Show on its own row': 'Afficher sur sa propre rangée',
  'Its games of the next 7 days in {tab}, every competition':
      'Ses matchs des 7 prochains jours dans {tab}, toutes compétitions',
  'Touch pad': 'Pavé tactile',
  'D-pad': 'Croix directionnelle',
  'Swipe to move, tap for OK': 'Glissez pour bouger, touchez pour OK',
  "This channel's protection (DRM) couldn't be opened on this device, so its picture can't play. Check that your playlist's keys for it are current; if another app plays it here, please report it with a photo of the technical details below.":
      "La protection (DRM) de cette chaîne n'a pas pu être ouverte sur cet appareil, son image ne peut donc pas s'afficher. Vérifiez que les clés de votre playlist pour cette chaîne sont à jour; si une autre app la lit sur cet appareil, signalez-le avec une photo des détails techniques ci-dessous.",
  'This event starts at {time}.': 'Cet événement commence à {time}.',
  'This event starts tomorrow at {time}.': 'Cet événement commence demain à {time}.',
  'This event starts on {date} at {time}.': 'Cet événement commence le {date} à {time}.',
  // Update content at a set time (ContentUpdateTime).
  'Update content at a set time': 'Mettre à jour à une heure fixe',
  'Every playlist and the guide update at this time each day, on every device of your sync (a few minutes apart). Off: only on the schedule above.': 'Chaque liste et le guide se mettent à jour à cette heure chaque jour, sur tous les appareils de votre synchronisation (à quelques minutes d\'intervalle). Désactivé : seulement selon le calendrier ci-dessus.',
  'No set time': 'Pas d\'heure fixe',
  // Sync: what each device syncs, the mother ship.
  "Its profiles show here once it has synced with this version of VesperTV.": "Ses profils s'affichent ici dès qu'il s'est synchronisé avec cette version de VesperTV.",
  "Your playlists, their guides, channel links and content updates.": "Vos listes, leurs guides, les liens de chaînes et les mises à jour du contenu.",
  "Favourites & groups": "Favoris et groupes",
  "Favourites, hidden and own groups, group colours and channel order.": "Favoris, groupes masqués et personnels, couleurs des groupes et ordre des chaînes.",
  "Where you stopped, Continue Watching, the watch list and recent searches.": "Où vous vous êtes arrêté, Continuer à regarder, la liste à voir et les recherches récentes.",
  "The look, tabs, Home rows, the guide and every setting not listed here.": "L'apparence, les onglets, les rangées de l'accueil, le guide et tout réglage non listé ici.",
  "Audio and subtitle choices, the player, Multiview and startup.": "Choix audio et sous-titres, le lecteur, la Multivue et le démarrage.",
  "Media Hub sources, rows and favourites, and your TMDB key.": "Sources, rangées et favoris du Media Hub, et votre clé TMDB.",
  "Leagues, My Teams, channel picks and alerts.": "Ligues, Mes équipes, choix de chaînes et alertes.",
  "Your music library and V-Musik settings.": "Votre bibliothèque musicale et les réglages de V-Musik.",
  "Locked by the mother ship.": "Verrouillé par le vaisseau mère.",
  "Locked by the mother ship ({name}).": "Verrouillé par le vaisseau mère ({name}).",
  "Only the mother ship can change another device.": "Seul le vaisseau mère peut modifier un autre appareil.",
  "Sync {part} again": "Synchroniser à nouveau : {part}",
  "This device's own {part} will be replaced by the synced one.": "Ce que cet appareil a dans « {part} » sera remplacé par la version synchronisée.",
  "The own {part} of {device} will be replaced by the synced one.": "Ce que {device} a dans « {part} » sera remplacé par la version synchronisée.",
  "At least one profile stays on {device}.": "Au moins un profil reste sur {device}.",
  "Make this the mother ship": "En faire le vaisseau mère",
  "The mother ship can change what every device syncs and lock it. Each device can still change its own unless it is locked.": "Le vaisseau mère peut modifier ce que chaque appareil synchronise et le verrouiller. Chaque appareil peut encore modifier le sien, sauf s'il est verrouillé.",
  "What this device syncs": "Ce que cet appareil synchronise",
  "What {device} syncs": "Ce que {device} synchronise",
  "A part that is off keeps the device's own copy: it isn't sent to your other devices and their changes don't arrive there. Profiles, the parental PIN and sync itself always sync.": "Une partie désactivée garde la copie propre à l'appareil : elle n'est pas envoyée à vos autres appareils et leurs changements n'y arrivent pas. Les profils, le code parental et la synchronisation elle-même se synchronisent toujours.",
  "This device is the mother ship": "Cet appareil est le vaisseau mère",
  "Favourites, groups and history then only match playlists added the same way on each device.": "Les favoris, groupes et l'historique ne correspondent alors qu'aux listes ajoutées de la même façon sur chaque appareil.",
  "Profiles on {device}": "Profils sur {device}",
  "Lock this device's choices": "Verrouiller les choix de cet appareil",
  "It can't change them itself.": "Il ne peut pas les modifier lui-même.",
  "Mother ship": "Vaisseau mère",
  "Keeps its own: {parts}": "Garde les siens : {parts}",
  // Settings > Sync, its own category (2026-12-17).
  "Sync is off":
      "La synchronisation est désactivée",
  "Sync is full":
      "La synchronisation est complète",
  "Syncing…":
      "Synchronisation…",
  "The last sync didn't go through":
      "La dernière synchronisation n'a pas abouti",
  "Waiting for the internet":
      "En attente d'Internet",
  "In sync · {time}":
      "Synchronisé · {time}",
  "Every device on this sync. Remove one you no longer use.":
      "Tous les appareils de cette synchronisation. Retirez celui que vous n'utilisez plus.",
  "Who uses VesperTV on this device?":
      "Qui utilise VesperTV sur cet appareil ?",
  "Send this device's changes and get the others' now.":
      "Envoyer les changements de cet appareil et recevoir ceux des autres maintenant.",
  "Add a device":
      "Ajouter un appareil",
  "Show a code to type or scan on the other device.":
      "Afficher un code à saisir ou à scanner sur l'autre appareil.",
  "What this device syncs and which profiles it shows.":
      "Ce que cet appareil synchronise et les profils qu'il affiche.",
  "Where the sync is stored, the recovery code, reset and stop.":
      "L'endroit où la synchronisation est conservée, le code de récupération, la réinitialisation et l'arrêt.",
  "Answer one question to start syncing.":
      "Répondez à une question pour commencer la synchronisation.",
  "Just me":
      "Moi seulement",
  "Only you use VesperTV here. Your setup follows you to your other devices.":
      "Vous êtes seul à utiliser VesperTV ici. Votre configuration vous suit sur vos autres appareils.",
  "My household":
      "Mon foyer",
  "Several people use VesperTV here. Everyone's profiles follow to your other devices.":
      "Plusieurs personnes utilisent VesperTV ici. Les profils de chacun suivent sur vos autres appareils.",
  "Turn off a part this device keeps to itself.":
      "Désactivez une partie que cet appareil garde pour lui.",
  "Which profiles this device shows.":
      "Les profils affichés sur cet appareil.",
  "Where the sync is stored":
      "Où la synchronisation est conservée",
  "The way back in if you lose all your devices. Keep it somewhere safe.":
      "Le moyen de revenir si vous perdez tous vos appareils. Gardez-le en lieu sûr.",
  "Every other device stops syncing until you add it again.":
      "Tous les autres appareils arrêtent la synchronisation jusqu'à ce que vous les ajoutiez de nouveau.",
  "I have a code from another device":
      "J'ai un code d'un autre appareil",
  "Another device already syncs: join it with its code.":
      "Un autre appareil se synchronise déjà : rejoignez-le avec son code.",
  "On the other device, open Settings > Sync > I have a code from another device.":
      "Sur l'autre appareil, ouvrez Paramètres > Synchronisation > J'ai un code d'un autre appareil.",
  "This code works for one device, once. Create a new code to add another device.":
      "Ce code fonctionne pour un seul appareil, une seule fois. Créez un nouveau code pour ajouter un autre appareil.",
  "Sync is on. Your recovery code is in Settings > Sync > Advanced.":
      "La synchronisation est activée. Votre code de récupération se trouve dans Paramètres > Synchronisation > Avancé.",
  "This device can change what every device syncs.":
      "Cet appareil peut changer ce que chaque appareil synchronise.",
  "Keep your playlists, favourites, settings and where you stopped the same on every device. No account needed.":
      "Gardez vos listes, favoris, réglages et l'endroit où vous vous êtes arrêté identiques sur chaque appareil. Aucun compte requis.",
  "Press OK to sync now.":
      "Appuyez sur OK pour synchroniser maintenant.",
  "Both devices stay up to date. On the other device: Settings > Sync > Add a device, then enter its code here.":
      "Les deux appareils restent à jour. Sur l'autre appareil : Paramètres > Synchronisation > Ajouter un appareil, puis saisissez son code ici.",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Add one later with its code in Settings > Sync.":
      "La synchronisation garde vos listes, favoris, réglages et l'endroit où vous vous êtes arrêté identiques sur chaque appareil associé. Ajoutez-en un plus tard avec son code dans Paramètres > Synchronisation.",
  // Settings > Sync > Profiles (2026-12-17).
  "a device":
      "un appareil",
  "Update VesperTV on {names} first":
      "Mettez d'abord VesperTV à jour sur {names}",
  "Syncs with the household":
      "Se synchronise avec le foyer",
  "Its own sync · not synced yet on this device":
      "Sa propre synchronisation · pas encore synchronisé sur cet appareil",
  "Its own sync · {time}":
      "Sa propre synchronisation · {time}",
  "Its own sync":
      "Sa propre synchronisation",
  "Its own sync · on 1 device":
      "Sa propre synchronisation · sur 1 appareil",
  "Its own sync · on {n} devices":
      "Sa propre synchronisation · sur {n} appareils",
  "Each person's favourites, history and look, and the devices they use.":
      "Les favoris, l'historique et l'apparence de chaque personne, et les appareils qu'elle utilise.",
  "Sync {name} with the household again":
      "Synchroniser de nouveau {name} avec le foyer",
  "{name}'s favourites, history and look go back into the household's sync. Their own sync ends on every device.":
      "Les favoris, l'historique et l'apparence de {name} reviennent dans la synchronisation du foyer. Sa propre synchronisation prend fin sur chaque appareil.",
  "Give {name} their own sync":
      "Donner à {name} sa propre synchronisation",
  "{name}'s favourites, history and look will sync on their own. {name}'s devices join it by themselves.":
      "Les favoris, l'historique et l'apparence de {name} se synchroniseront à part. Les appareils de {name} la rejoignent d'eux-mêmes.",
  "The devices {name} uses, and what each one syncs for them.":
      "Les appareils qu'utilise {name}, et ce que chacun synchronise pour cette personne.",
  "Their settings go back into the household's sync.":
      "Ses réglages reviennent dans la synchronisation du foyer.",
  "Their favourites, history and look sync on their own.":
      "Ses favoris, son historique et son apparence se synchronisent à part.",
  "{name}'s devices":
      "Appareils de {name}",
  "The devices that show {name}. OK on one: what it syncs for {name}.":
      "Les appareils qui affichent {name}. OK sur l'un d'eux : ce qu'il synchronise pour {name}.",
  "this device":
      "cet appareil",
  "Off for everyone on this device":
      "Désactivé pour tout le monde sur cet appareil",
  "Change this on that device, or from the mother ship":
      "Modifiez-le sur cet appareil-là, ou depuis le vaisseau mère",
  "{name}'s own {part} on {device} will be replaced by the synced one.":
      "{part} de {name} sur {device} sera remplacé par la version synchronisée.",
  "Remove {name} from this device":
      "Retirer {name} de cet appareil",
  "Remove {name} from {device}":
      "Retirer {name} de {device}",
  "{name} no longer shows on {device}. Their settings stay in the sync and on their other devices.":
      "{name} ne s'affiche plus sur {device}. Ses réglages restent dans la synchronisation et sur ses autres appareils.",
  "{name} on {device}":
      "{name} sur {device}",
  "A part that is off keeps {name}'s own copy on {device}: it isn't sent to {name}'s other devices and their changes don't arrive there.":
      "Une partie désactivée garde la copie de {name} sur {device} : elle n'est pas envoyée aux autres appareils de {name} et leurs changements n'y arrivent pas.",
  // Settings > Sync > Profiles: sharing (2026-12-17).
  "Shared profile":
      "Profil partagé",
  "Shared from another home":
      "Partagé depuis un autre foyer",
  "Change {name}'s key":
      "Changer la clé de {name}",
  "Every TV {name} was shared to stops getting {name}'s favourites and history. {name}'s own devices keep working.":
      "Chaque téléviseur avec lequel {name} a été partagé ne reçoit plus les favoris et l'historique de {name}. Les appareils de {name} continuent de fonctionner.",
  "Remove from this TV":
      "Retirer de ce téléviseur",
  "{name} leaves this TV. Nothing changes in {name}'s own home.":
      "{name} quitte ce téléviseur. Rien ne change dans le foyer de {name}.",
  "Its settings here go with it. Nothing changes in its own home.":
      "Ses réglages ici partent avec lui. Rien ne change dans son foyer.",
  "Share on another TV":
      "Partager sur un autre téléviseur",
  "Show a code for a TV in another home: only {name} goes there.":
      "Afficher un code pour un téléviseur d'un autre foyer : seul {name} y va.",
  "Stops sharing with every other home's TV at once.":
      "Arrête d'un coup le partage avec les téléviseurs des autres foyers.",
  "Remove {name} from that TV":
      "Retirer {name} de ce téléviseur-là",
  "That TV stops getting {name}'s favourites and history. Sharing again needs a new code.":
      "Ce téléviseur ne reçoit plus les favoris et l'historique de {name}. Pour partager de nouveau, il faut un nouveau code.",
  "Shared to another home":
      "Partagé avec un autre foyer",
  "Add a profile from another home":
      "Ajouter un profil d'un autre foyer",
  "Someone shared their profile with this TV: type its code.":
      "Quelqu'un a partagé son profil avec ce téléviseur : saisissez son code.",
  "On the other TV: Settings > Sync > Add a profile from another home, then type this code.":
      "Sur l'autre téléviseur : Paramètres > Synchronisation > Ajouter un profil d'un autre foyer, puis saisissez ce code.",
  "Switch to {name}":
      "Passer à {name}",
  "{name} is on this TV now.":
      "{name} est maintenant sur ce téléviseur.",
  "That profile is already on {max} devices. Remove it from one of them first.":
      "Ce profil est déjà sur {max} appareils. Retirez-le d'abord de l'un d'eux.",
  "Your sync is at its limit of {max} devices. Remove one in Devices to make room.":
      "Votre synchronisation a atteint sa limite de {max} appareils. Retirez-en un dans Appareils pour faire de la place.",
  "That code is wrong or has expired. Ask for a new one on the other TV.":
      "Ce code est erroné ou a expiré. Demandez-en un nouveau sur l'autre téléviseur.",
  "Add the profile":
      "Ajouter le profil",
  // Settings > Sync > Profiles: Kids PIN and guardians (2026-12-17).
  "Remove {name}'s PIN":
      "Supprimer le code de {name}",
  "Leaving {name} then asks this home's PIN only.":
      "Quitter {name} demandera alors seulement le code de ce foyer.",
  "Give {name} a PIN first: that home doesn't know yours.":
      "Donnez d'abord un code à {name} : ce foyer ne connaît pas le vôtre.",
  "Change {name}'s PIN":
      "Changer le code de {name}",
  "Give {name} their own PIN":
      "Donner à {name} son propre code",
  "Asked when leaving {name}, on every TV. This home's PIN works too.":
      "Demandé pour quitter {name}, sur chaque téléviseur. Le code de ce foyer fonctionne aussi.",
  "Guardians":
      "Tuteurs",
  "a profile":
      "un profil",
  "None yet":
      "Aucun pour l'instant",
  "Remove {name} as a guardian":
      "Retirer {name} des tuteurs",
  "{name} then needs the PIN to open {kid}'s page.":
      "{name} aura alors besoin du code pour ouvrir la page de {kid}.",
  "A guardian can change what {name} may see, {name}'s PIN and key, on any TV, without the PIN.":
      "Un tuteur peut changer ce que {name} peut voir, le code et la clé de {name}, sur n'importe quel téléviseur, sans le code.",
  "OK: remove":
      "OK : retirer",
  "Add a guardian":
      "Ajouter un tuteur",
  "Who looks after {name}?":
      "Qui s'occupe de {name} ?",
  // Settings > Sync > Profiles: an old device in the way (2026-12-17).
  "Open Sync > Devices":
      "Ouvrir Synchronisation > Appareils",
  // A playlist that belongs to one profile (2026-12-17).
  "Everyone in this home":
      "Tout le monde dans ce foyer",
  "Just me ({name})":
      "Moi seulement ({name})",
  "Belongs to":
      "Appartient à",
  "Who is this playlist for?":
      "Pour qui est cette liste ?",
  "A playlist for one person shows only on their profile, and goes with them to their other devices.":
      "Une liste pour une seule personne n'apparaît que sur son profil, et la suit sur ses autres appareils.",
  // Sync words for a person alone (2026-12-17).
  "Syncs with your devices":
      "Se synchronise avec vos appareils",
  "Sync {name} with the others again":
      "Synchroniser de nouveau {name} avec les autres",
  "{name}'s favourites, history and look go back into the main sync. Their own sync ends on every device.":
      "Les favoris, l'historique et l'apparence de {name} reviennent dans la synchronisation principale. Sa propre synchronisation prend fin sur chaque appareil.",
  "Their settings go back into the main sync.":
      "Ses réglages reviennent dans la synchronisation principale.",
  // AI apps add sources (add_source) and keep only some countries.
  'An AI app wants to add the playlist {name} ({host}).': 'Une app d\'IA veut ajouter la liste {name} ({host}).',
  'An AI app wants to add the media server {host}.': 'Une app d\'IA veut ajouter le serveur multimédia {host}.',
  'An AI app wants to sign in to Plex on this TV.': 'Une app d\'IA veut se connecter à Plex sur cette télé.',
  'An AI app wants to add {count} Media Hub add-ons.': 'Une app d\'IA veut ajouter {count} extensions au Media Hub.',
  'An AI app wants to hide {count} groups of {playlist}.': 'Une app d\'IA veut masquer {count} groupes de {playlist}.',
  // Settings > Appearance > Live TV > Search in hidden groups (2026-12-17).
  "Search in hidden groups": "Chercher dans les groupes masqués",
  "Search also finds the channels, movies and shows of the groups you hid. Channels you hid one by one and groups locked with the PIN stay out. Never on a Kids profile. Saved for this viewer.":
      "La recherche trouve aussi les chaînes, films et séries des groupes que vous avez masqués. Les chaînes masquées une à une et les groupes verrouillés par le NIP restent exclus. Jamais sur un profil Enfants. Enregistré pour ce profil.",
  // The Sync page: tabs and cards, How sync works (2026-12-18).
  "Five short slides, for someone new to sync.":
      "Cinq courtes diapositives, pour découvrir la synchronisation.",
  "Start syncing":
      "Commencer la synchronisation",
  "New to sync? See how it works":
      "Nouveau ? Voyez comment ça marche",
  "Your sync":
      "Votre synchronisation",
  "1 device":
      "1 appareil",
  "{n} devices":
      "{n} appareils",
  "1 profile":
      "1 profil",
  "Computer":
      "Ordinateur",
  "Device":
      "Appareil",
  "VesperTV {version}":
      "VesperTV {version}",
  "Needs the newer VesperTV for profile syncs":
      "Il faut la nouvelle version de VesperTV pour la synchronisation des profils",
  "What it syncs":
      "Ce qu'il synchronise",
  "No device limit.":
      "Aucune limite d'appareils.",
  "With your devices":
      "Avec vos appareils",
  "With the household":
      "Avec le foyer",
  "It syncs with the home that shared it.":
      "Il se synchronise avec le foyer qui l'a partagé.",
  "Their favourites, history and look sync on their own, to the devices that show this profile.":
      "Ses favoris, son historique et son apparence se synchronisent à part, vers les appareils qui affichent ce profil.",
  "Their favourites, history and look sync to all your devices.":
      "Ses favoris, son historique et son apparence se synchronisent sur tous vos appareils.",
  "Their favourites, history and look sync with the rest of the household.":
      "Ses favoris, son historique et son apparence se synchronisent avec le reste du foyer.",
  "On {devices}":
      "Sur {devices}",
  "Change how {name} syncs":
      "Changer la synchronisation de {name}",
  "Where it's kept":
      "Où elle est gardée",
  "Recovery":
      "Récupération",
  "How sync works":
      "Comment marche la synchronisation",
  "One setup on every device":
      "Une seule configuration sur chaque appareil",
  "Your playlists, favourites and where you stopped watching are the same on each of your devices.":
      "Vos listes, vos favoris et l'endroit où vous vous êtes arrêté sont les mêmes sur chacun de vos appareils.",
  "Adding a device":
      "Ajouter un appareil",
  "On a device that already syncs, choose Add a device. On the new one, choose I have a code, then type it or scan it.":
      "Sur un appareil déjà synchronisé, choisissez Ajouter un appareil. Sur le nouveau, choisissez J'ai un code, puis tapez-le ou scannez-le.",
  "A device can keep parts to itself":
      "Un appareil peut garder des choses pour lui",
  "For example, a phone can keep its own look and still get your playlists and favourites.":
      "Par exemple, un téléphone peut garder sa propre apparence et recevoir quand même vos listes et vos favoris.",
  "A profile syncs with the household, gets its own sync, or is shared with another home.":
      "Un profil se synchronise avec le foyer, a sa propre synchronisation, ou est partagé avec un autre foyer.",
  "Private":
      "Privé",
  "Everything is locked on your devices before it leaves, and the server only keeps it locked. No account. It is kept on VesperTV's server (up to {max} devices) or on your own Tuliprox or Dispatcharr.":
      "Tout est verrouillé sur vos appareils avant de partir, et le serveur ne garde que la version verrouillée. Aucun compte. C'est gardé sur le serveur de VesperTV (jusqu'à {max} appareils) ou sur votre propre Tuliprox ou Dispatcharr.",
  // Sync: the profile path in the Profiles tab, why sharing waits (2026-12-18).
  "Type the 16-digit code shown on the other home's TV (its Settings > Sync > the Profiles tab > Change how … syncs > Share on another TV).":
      "Saisissez le code à 16 chiffres affiché sur le téléviseur de l'autre foyer (Paramètres > Synchronisation > onglet Profils > Changer la synchronisation de … > Partager sur un autre téléviseur).",
  "Sharing and their own sync wait for: {device} (needs the newer VesperTV). Update it or remove it in Devices.":
      "Le partage et la synchronisation à part attendent : {device} (il faut la nouvelle version de VesperTV). Mettez-le à jour ou retirez-le dans Appareils.",
  "Sharing and their own sync wait for: {devices} (they need the newer VesperTV). Update them or remove them in Devices.":
      "Le partage et la synchronisation à part attendent : {devices} (il leur faut la nouvelle version de VesperTV). Mettez-les à jour ou retirez-les dans Appareils.",
  // Settings > Backup & devices > Storage.
  "Clearing posters & pictures…":
      "Suppression des affiches et images…",
  "Posters & pictures cleared.":
      "Affiches et images supprimées.",
  "No turned-off playlist keeps a catalog here.":
      "Aucune liste désactivée ne garde de catalogue ici.",
  "Free space from turned-off playlists?":
      "Libérer l'espace des listes désactivées ?",
  "The movies, shows and channel lists of playlists that are turned off (about {size}) are deleted. Turn one back on and it downloads them again at its next content update.":
      "Les films, séries et listes de chaînes des listes désactivées (environ {size}) sont supprimés. Réactivez-en une et elle les télécharge à nouveau à sa prochaine mise à jour du contenu.",
  "Free space":
      "Libérer l'espace",
  "Freeing space…":
      "Libération de l'espace…",
  "Turned-off playlists cleared.":
      "Listes désactivées vidées.",
  "Compacting the databases…":
      "Compactage des bases de données…",
  "Not enough free space to compact. Free some space first.":
      "Pas assez d'espace libre pour compacter. Libérez d'abord de l'espace.",
  "The catalog is too big to compact safely on this device. Free space from turned-off playlists instead.":
      "Le catalogue est trop gros pour être compacté sans risque sur cet appareil. Libérez plutôt l'espace des listes désactivées.",
  "The databases are already compact.":
      "Les bases de données sont déjà compactes.",
  "{size} saved.":
      "{size} libérés.",
  "This device is low on space. The options below can help.":
      "Cet appareil manque d'espace. Les options ci-dessous peuvent aider.",
  "VesperTV uses {size}.":
      "VesperTV utilise {size}.",
  "VesperTV uses {size}. Free on this device: {free}.":
      "VesperTV utilise {size}. Libre sur cet appareil : {free}.",
  "Movies & shows catalog":
      "Catalogue des films et séries",
  "Posters & pictures":
      "Affiches et images",
  "Channel lists":
      "Listes de chaînes",
  "Live pause copy (while a channel plays)":
      "Copie de la pause du direct (pendant qu'une chaîne joue)",
  "Clear posters & pictures":
      "Supprimer les affiches et images",
  "{size}. They download again as they show.":
      "{size}. Elles se téléchargent à nouveau quand elles s'affichent.",
  "Free space from turned-off playlists":
      "Libérer l'espace des listes désactivées",
  "About {size}. Asks first; their catalog downloads again if you turn one back on.":
      "Environ {size}. Demande d'abord ; leur catalogue se télécharge à nouveau si vous en réactivez une.",
  "Compact the databases now":
      "Compacter les bases de données",
  "Rebuilds the catalog and guide files without their free space ({size} free inside them). On a big catalog it can take a minute or two.":
      "Reconstruit les fichiers du catalogue et du guide sans leur espace libre ({size} libres à l'intérieur). Sur un gros catalogue, cela peut prendre une minute ou deux.",
  "For small devices (off unless you turn them on)":
      "Pour les petits appareils (désactivés sauf si vous les activez)",
  "Smaller picture cache (about 60 MB)":
      "Cache d'images réduit (environ 60 Mo)",
  "Saves up to {size}. Posters you haven't seen in a while download again when they show, so a row can show empty cards for a moment.":
      "Libère jusqu'à {size}. Les affiches que vous n'avez pas vues depuis un moment se téléchargent à nouveau quand elles s'affichent : une rangée peut montrer des cartes vides un instant.",
  "Compact automatically when idle":
      "Compacter automatiquement au repos",
  "Keeps the catalog and guide files small. It runs only when VesperTV isn't in use, and only when it takes a few seconds; a longer one is left to Compact the databases now.":
      "Garde les fichiers du catalogue et du guide petits. Ne s'exécute que quand VesperTV n'est pas utilisé, et seulement si cela prend quelques secondes ; un compactage plus long est laissé à Compacter les bases de données.",
  "Shorter TV guide":
      "Guide TV plus court",
  "Catch-up channels keep only the last 2 hours of the guide. Their past programmes come back after the next guide update when you turn this off.":
      "Les chaînes de rattrapage ne gardent que les 2 dernières heures du guide. Leurs émissions passées reviennent après la prochaine mise à jour du guide quand vous désactivez ceci.",
  "Saves about {size}. Catch-up channels keep only the last 2 hours of the guide, so their past programmes show no names. For people who don't use catch-up.":
      "Libère environ {size}. Les chaînes de rattrapage ne gardent que les 2 dernières heures du guide : leurs émissions passées n'ont plus de nom. Pour ceux qui n'utilisent pas le rattrapage.",
  "This device is low on space. {path} can help.":
      "Cet appareil manque d'espace. {path} peut aider.",
  "What VesperTV keeps on this device, and room to free":
      "Ce que VesperTV garde sur cet appareil, et l'espace à libérer",
  // Own Movies / TV Shows groups, the streaming-service sort.
  "An AI app wants to add {count} titles to your group {group}.":
      "Une app d'IA veut ajouter {count} titres à votre groupe {group}.",
  "An AI app wants to remove {count} titles from your group {group}.":
      "Une app d'IA veut retirer {count} titres de votre groupe {group}.",
  "An AI app wants to sort {count} titles into groups by streaming service.":
      "Une app d'IA veut classer {count} titres dans des groupes par service de streaming.",
  "An AI app wants to hide the provider's categories in {tab}.":
      "Une app d'IA veut masquer les catégories du fournisseur dans {tab}.",
  "Sorting titles · {n} of {total}":
      "Tri des titres · {n} sur {total}",
  "Other services":
      "Autres services",
  "Not on a streaming service":
      "Sur aucun service de streaming",
  "Show the provider's categories again":
      "Afficher à nouveau les catégories du fournisseur",
  "Stop sorting titles":
      "Arrêter le tri des titres",
  "{group} deleted. Its titles stay in their categories.":
      "{group} supprimé. Ses titres restent dans leurs catégories.",
  "Where-to-watch data by JustWatch (via TMDB), not affiliated with VesperTV.":
      "Données « où regarder » de JustWatch (via TMDB), non affilié à VesperTV.",
  // Settings > Help > Reset VesperTV (2026-12-18).
  "Your backups and your other devices on the sync stay.":
      "Vos sauvegardes et vos autres appareils synchronisés restent.",
  "Reset VesperTV":
      "Réinitialiser VesperTV",
  "Erase this device and start like a fresh install":
      "Effacer cet appareil et repartir comme une nouvelle installation",
  "Reset VesperTV isn't available on a Kids profile.":
      "La réinitialisation de VesperTV n'est pas disponible sur un profil Enfants.",
  "Reset VesperTV is off while someone helps you through Remote assistance.":
      "La réinitialisation de VesperTV est désactivée pendant que quelqu'un vous aide par l'assistance à distance.",
  "Couldn't erase VesperTV. Nothing was changed.":
      "Impossible d'effacer VesperTV. Rien n'a été modifié.",
  "Settings, playlists, profiles and their photos":
      "Paramètres, listes, profils et leurs photos",
  "The TV guide and the movie and show catalogs":
      "Le guide TV et les catalogues de films et de séries",
  "Media Hub sources and every sign-in: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard":
      "Les sources du Media Hub et toutes les connexions : Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard",
  "Recordings and downloads on this device, also those in VesperTV's folder on a USB drive or SD card":
      "Les enregistrements et téléchargements sur cet appareil, aussi ceux du dossier de VesperTV sur une clé USB ou une carte SD",
  "Recordings and downloads kept in VesperTV's own storage":
      "Les enregistrements et téléchargements gardés dans le stockage de VesperTV",
  "Saved pictures, caches and the log":
      "Les images enregistrées, les caches et le journal",
  "Your backups ({place})":
      "Vos sauvegardes ({place})",
  "Files on a network folder":
      "Les fichiers sur un dossier réseau",
  "Files on a USB drive or SD card":
      "Les fichiers sur une clé USB ou une carte SD",
  "Your other devices on the sync":
      "Vos autres appareils synchronisés",
  "Close VesperTV and open it again. It starts like a fresh install.":
      "Fermez VesperTV et rouvrez-le. Il démarre comme une nouvelle installation.",
  "Erases everything VesperTV keeps on this device. It then starts like a fresh install.":
      "Efface tout ce que VesperTV garde sur cet appareil. Il démarre ensuite comme une nouvelle installation.",
  "What goes":
      "Ce qui part",
  "What stays":
      "Ce qui reste",
  "Make a backup first":
      "Faire d'abord une sauvegarde",
  "Opens Backup & restore":
      "Ouvre Sauvegarde et restauration",
  "Also take this device off the sync":
      "Retirer aussi cet appareil de la synchronisation",
  "Frees its place for another device. Your other devices keep everything.":
      "Libère sa place pour un autre appareil. Vos autres appareils gardent tout.",
  "Erasing...":
      "Effacement...",
  "Erase and start fresh":
      "Effacer et repartir à zéro",
  "VesperTV starts again on its own.":
      "VesperTV redémarre tout seul.",
  "VesperTV closes. Open it again to start fresh.":
      "VesperTV se ferme. Rouvrez-le pour repartir à zéro.",
  "Then close VesperTV and open it again.":
      "Fermez ensuite VesperTV et rouvrez-le.",
  "Erase everything on this device?":
      "Tout effacer sur cet appareil ?",
  "This can't be undone.":
      "Cette action est irréversible.",
  "Erase":
      "Effacer",
  // Settings > Appearance > Look > Deep blue (2026-12-18).
  "Deep blue":
      "Bleu nuit",
  "The original look on a deep night-sky blue with golden stars, and now and then a shooting star. Turns Frost theme and OLED black off. Just for this profile.":
      "L'apparence d'origine sur un bleu de ciel nocturne avec des étoiles dorées et, de temps en temps, une étoile filante. Désactive Thème givré et Noir OLED. Pour ce profil seulement.",
  "ESPN refused the VPN helper too: in your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "ESPN a aussi refusé l’assistant VPN : dans votre app VPN, laissez VesperTV VPN helper hors du VPN (tunnel fractionné).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the VPN helper (Settings > Sports Trak) and leave it out of the VPN.":
      "ESPN a refusé cette connexion. Les VPN sont souvent bloqués : essayez un autre serveur VPN, désactivez le VPN, ou ajoutez l’assistant VPN (Paramètres > Sports Trak) et laissez-le hors du VPN.",
  "Your VPN's address is blocked by the scores service. Add the free VesperTV VPN helper: it asks for the scores on your own connection, while VesperTV and your channels stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "L’adresse de votre VPN est bloquée par le service des scores. Ajoutez l’assistant VPN VesperTV gratuit : il demande les scores sur votre propre connexion, pendant que VesperTV et vos chaînes restent dans le VPN. Laissez-le ensuite hors du VPN dans votre app VPN.",
  "Your VPN's address is blocked by the music service. Add the free VesperTV VPN helper: it looks songs up on your own connection, while VesperTV and your music stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "L’adresse de votre VPN est bloquée par le service de musique. Ajoutez l’assistant VPN VesperTV gratuit : il cherche les chansons sur votre propre connexion, pendant que VesperTV et votre musique restent dans le VPN. Laissez-le ensuite hors du VPN dans votre app VPN.",
  "Your VPN helper only does scores. Update it so V-Musik can look songs up through it too.":
      "Votre assistant VPN ne fait que les scores. Mettez-le à jour pour que V-Musik cherche aussi les chansons par lui.",
  "The VPN helper is installed but still inside the VPN. In your VPN app, leave VesperTV VPN helper out of the VPN: look for split tunneling, apps to bypass or exclude apps.":
      "L’assistant VPN est installé mais encore dans le VPN. Dans votre app VPN, laissez VesperTV VPN helper hors du VPN : cherchez tunnel fractionné, apps à contourner ou exclure des apps.",
  "Add the VPN helper":
      "Ajouter l’assistant VPN",
  "Update the VPN helper":
      "Mettre à jour l’assistant VPN",
  "Open VPN settings":
      "Ouvrir les paramètres VPN",
  "Open your VPN app and look for split tunneling (apps to bypass).":
      "Ouvrez votre app VPN et cherchez le tunnel fractionné (apps à contourner).",
  "Music refused on this VPN":
      "Musique refusée sur ce VPN",
  "VPN helper installed":
      "Assistant VPN installé",
  "ESPN, where Sports Trak gets its scores, and V-Musik's song lookups refuse most VPN servers. The free VesperTV VPN helper is a small separate app: leave it out of your VPN (split tunneling) and those requests skip the VPN, while VesperTV, your channels and your music stay in it. It only does that, only for VesperTV.":
      "ESPN, d’où Sports Trak tire ses scores, et les recherches de chansons de V-Musik refusent la plupart des serveurs VPN. L’assistant VPN VesperTV gratuit est une petite app à part : laissez-le hors de votre VPN (tunnel fractionné) et ces requêtes contournent le VPN, pendant que VesperTV, vos chaînes et votre musique y restent. Il ne fait que ça, seulement pour VesperTV.",
  "The VPN helper is installed. In your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "L’assistant VPN est installé. Dans votre app VPN, laissez VesperTV VPN helper hors du VPN (tunnel fractionné).",
  "A QR code for a phone on the same Wi-Fi: live charts of the stream playing on this TV (download speed against what it needs, buffer, freezes, reconnects, source switches), the last 5, 15 or 60 minutes. The player's Stream info shows the same code.":
      "Un code QR pour un téléphone sur le même Wi-Fi : des graphiques en direct du flux qui joue sur cette TV (vitesse de téléchargement face à ce qu’il demande, mémoire tampon, gels, reconnexions, changements de source), sur les 5, 15 ou 60 dernières minutes. Les infos du flux du lecteur montrent le même code.",
  "Channel":
      "Chaîne",
  "Connections in use":
      "Connexions utilisées",
  "Delivery vs real time":
      "Livraison vs temps réel",
  "Frozen picture":
      "Image figée",
  "Live charts of the stream playing here":
      "Graphiques en direct du flux qui joue ici",
  "Live charts on your phone (same Wi-Fi)":
      "Graphiques en direct sur votre téléphone (même Wi-Fi)",
  "Longest wait for data (60 s)":
      "Plus longue attente de données (60 s)",
  "Nothing is playing on the TV.":
      "Rien ne joue sur la TV.",
  "Nothing yet.":
      "Rien pour l’instant.",
  "Picture changed":
      "Image changée",
  "Rebuffer":
      "Mise en mémoire tampon",
  "Reconnect":
      "Reconnexion",
  "Restart loop":
      "Boucle de redémarrage",
  "Scan the code with a phone on the same Wi-Fi: it shows the stream playing on this TV, live: download speed against what the stream needs, the buffer, waits, freezes, reconnects and source switches, over the last 5, 15 or 60 minutes. Nothing leaves your home network, and it stops by itself 15 minutes after the phone closes it.":
      "Scannez le code avec un téléphone sur le même Wi-Fi : il montre le flux qui joue sur cette TV, en direct : la vitesse de téléchargement face à ce que le flux demande, la mémoire tampon, les attentes, les gels, les reconnexions et les changements de source, sur les 5, 15 ou 60 dernières minutes. Rien ne quitte votre réseau, et il s’arrête tout seul 15 minutes après que le téléphone le ferme.",
  "Screen":
      "Écran",
  "Source switch":
      "Changement de source",
  "Source switch in the stream":
      "Changement de source dans le flux",
  "Stop the dashboard":
      "Arrêter le tableau de bord",
  "Stream dashboard":
      "Tableau de bord du flux",
  "Stream dashboard on your phone":
      "Tableau de bord du flux sur votre téléphone",
  "The TV stopped the dashboard. Open it again on the TV.":
      "La TV a arrêté le tableau de bord. Rouvrez-le sur la TV.",
  "Time jump":
      "Saut dans le temps",
  "Waiting for the TV…":
      "En attente de la TV…",
  "What happened":
      "Ce qui s’est passé",
  "Average":
      "Moyenne",
  "Highest":
      "Maximum",
  "Lowest":
      "Minimum",
  "Compare":
      "Comparer",
  "Live charts":
      "Graphiques en direct",
  "Longest wait for data":
      "Plus longue attente de données",
  "Played for {time}":
      "Lu pendant {time}",
  "Switch to another source of this channel to compare them here.":
      "Passez à une autre source de cette chaîne pour les comparer ici.",
  "Bits per pixel":
      "Bits par pixel",
  "Copy {n}":
      "Copie {n}",
  "Data per pixel per frame: higher = less compressed. Compare it between copies with the same frame rate, or read it with fps.":
      "Données par pixel et par image : plus haut = moins compressé. Comparez-le entre copies à la même fréquence d’images, ou lisez-le avec les fps.",
  "{n} min":
      "{n} min",
  "Add {name} to":
      "Ajouter {name} à",
  "Added to {group}":
      "Ajouté à {group}",
  "Already in {group}":
      "Déjà dans {group}",
  "Your own groups are full: remove some titles first.":
      "Vos propres groupes sont pleins : retirez d'abord des titres.",
  "{group} created. Hold OK on a movie or show > Add to group… to add titles.":
      "{group} créé. Maintenez OK sur un film ou une série > Ajouter à un groupe… pour y ajouter des titres.",
  "These channels can't be moved here.":
      "Ces chaînes ne peuvent pas être déplacées ici.",
  "Favourites are sorted A–Z: pick Revert to original order to move.":
      "Les favoris sont triés de A à Z : choisissez Rétablir l’ordre initial pour déplacer.",
  "The ticked channels aren't in this group.":
      "Les chaînes cochées ne sont pas dans ce groupe.",
  "Move {count} channels to":
      "Déplacer {count} chaînes vers",
  "{count} moved to {group}":
      "{count} déplacées vers {group}",
  "Hide these groups":
      "Masquer ces groupes",
  "{count} groups hidden":
      "{count} groupes masqués",
  "Groups are sorted A–Z: switch to Provider order to move.":
      "Les groupes sont triés de A à Z : passez à Ordre du fournisseur pour déplacer.",
  "Switch {tv} to your profile first, then try again.":
      "Mettez d'abord {tv} sur votre profil, puis réessayez.",
  "{phone} wants to play for {profile}. Switch to {profile} first.":
      "{phone} veut lire quelque chose pour {profile}. Passez d'abord sur {profile}.",
  "another profile":
      "un autre profil",
};

/// The texts that name debrid, torrent, usenet or Stremio-style add-on
/// services: never in an App Store build (`kAppStoreBinary`, lib/l10n/l10n.dart;
/// App Review 2.5.19, 2026-12-03).
const Map<String, String> kFrStreams = {
  "Catalogs from Cinemeta": "Catalogues de Cinemeta",
  "Posters and episode details may still use Cinemeta when this is off.":
      "Les affiches et détails des épisodes peuvent utiliser Cinemeta même si cette option est désactivée.",
  'The Media Hub tab shows films and series from sources you add here. Any source that follows the catalog/stream add-on format works; a source that only offers streams by IMDb id gets its posters and episodes from Cinemeta. Only direct video links are played; torrent links are ignored.':
      'L\'onglet Media Hub montre des films et des séries des sources ajoutées ici. Toute source qui suit le format d\'add-on catalogue/flux fonctionne; une source qui n\'offre que des flux par identifiant IMDb prend ses affiches et ses épisodes chez Cinemeta. Seuls les liens vidéo directs sont lus; les liens torrent sont ignorés.',
  "Debrid accounts": "Comptes debrid",
  "To watch with your Real-Debrid or TorBox account, add a Media Hub source that uses it, such as Torrentio or AIOStreams set up with your debrid key. Its movies and shows then appear in the Media Hub.":
      "Pour regarder avec votre compte Real-Debrid ou TorBox, ajoutez une source Media Hub qui l'utilise, comme Torrentio ou AIOStreams configuré avec votre clé debrid. Ses films et séries apparaissent alors dans le Media Hub.",
  "Optional. Some debrid sources answer Play with a short \"being downloaded\" video while your account fetches the title. With your key here, VesperTV asks your account directly and puts a \"Ready\" tag on the poster as soon as the title is there. Without a key it still works: VesperTV asks the source again every minute.":
      "Optionnel. Certaines sources debrid répondent à Lecture par une courte vidéo « en cours de téléchargement » pendant que votre compte récupère le titre. Avec votre clé ici, VesperTV interroge directement votre compte et ajoute l'étiquette « Prêt » sur l'affiche dès que le titre est là. Sans clé, ça fonctionne aussi : VesperTV redemande à la source chaque minute.",
  "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Kept in VesperTV and only used to read your downloads list.":
      "Real-Debrid : real-debrid.com/apitoken. TorBox : torbox.app/settings (clé API). Conservée dans VesperTV et utilisée seulement pour lire votre liste de téléchargements.",
  "Real-Debrid API token": "Jeton API Real-Debrid",
  "TorBox API key": "Clé API TorBox",
  "Check your source or debrid account (plan limits, active downloads), or pick another stream.":
      "Vérifiez votre source ou votre compte debrid (limites du forfait, téléchargements actifs), ou choisissez un autre flux.",
  "Import from Stremio": "Importer depuis Stremio",
  "Couldn't reach Stremio. Check your internet connection.":
      "Impossible de joindre Stremio. Vérifiez votre connexion Internet.",
  "Couldn't read your Stremio add-ons. Try again.":
      "Impossible de lire vos add-ons Stremio. Réessayez.",
  "Copy the add-ons from your Stremio account. Nothing is changed on your Stremio account.":
      "Copiez les add-ons de votre compte Stremio. Rien n'est modifié sur votre compte Stremio.",
  "Then sign in to Stremio there. This page continues on its own.":
      "Puis connectez-vous à Stremio. Cette page continue toute seule.",
  "Your Stremio account has no add-ons VesperTV can copy.":
      "Votre compte Stremio n'a aucun add-on que VesperTV peut copier.",
  "Your Stremio add-ons. Untick any you don't want.":
      "Vos add-ons Stremio. Décochez ceux que vous ne voulez pas.",
  "Show Cinemeta catalog": "Afficher le catalogue Cinemeta",
  "Show the default Popular, New and Featured rows and Cinemeta search results. Turn off to browse only your own catalogs. Posters and episode details may still use Cinemeta.":
      "Afficher les lignes par défaut Populaires, Nouveautés et À la une et les résultats de recherche Cinemeta. Désactivez pour parcourir uniquement vos propres catalogues. Les affiches et les détails des épisodes peuvent toujours provenir de Cinemeta.",
  "A link, Stremio, a media server or Trakt / Simkl":
      "Un lien, Stremio, un serveur multimédia ou Trakt / Simkl",
  "By luckynumb3rs (stremio-perfect-setup). Its tiles show once your AIOMetadata has the same catalogs.":
      "Par luckynumb3rs (stremio-perfect-setup). Ses tuiles s'affichent quand votre AIOMetadata a les mêmes catalogues.",
  "Torrents only": "Torrents seulement",
  "Only torrent links were found, and {app} can't play torrents. Turn on a debrid service (Real-Debrid, TorBox…) in the add-on's settings so it sends direct links.":
      "Seuls des liens torrent ont été trouvés, et {app} ne lit pas les torrents. Activez un service debrid (Real-Debrid, TorBox…) dans les réglages du module pour qu’il donne des liens directs.",
  "Usenet only": "Usenet seulement",
  "Only usenet streams were found, and {app} plays usenet on Android only for now. Here, set the add-on to a usenet service that sends links (TorBox, Easynews, NzbDAV…).":
      "Seuls des flux usenet ont été trouvés, et {app} ne lit l’usenet que sur Android pour l’instant. Ici, réglez le module sur un service usenet qui donne des liens (TorBox, Easynews, NzbDAV…).",
  "Opening the usenet file…": "Ouverture du fichier usenet…",
  "New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta's catalog.":
      "Les nouvelles sorties numériques de films et séries dans le Media Hub, avec tout add-on qui lit les titres IMDb. Fonctionne avec ou sans le catalogue Cinemeta.",
  // V-Musik's account and import, and Android-only YouTube texts.
  "On Fire TV sticks, a trailer that needs YouTube's own player plays full screen.":
      "Sur les Fire TV Stick, une bande-annonce qui a besoin du lecteur de YouTube s'affiche en plein écran.",
  "On: {app} can learn buttons like TV, YouTube or Prime. They keep their usual job outside {app}.":
      "Activé : {app} peut apprendre des boutons comme TV, YouTube ou Prime. Hors de {app}, ils gardent leur fonction habituelle.",
  "Off: to use buttons like TV, YouTube or Prime, turn on \"{name}\" in Android's Accessibility settings.":
      "Désactivé : pour utiliser des boutons comme TV, YouTube ou Prime, activez « {name} » dans les paramètres d'accessibilité d'Android.",
  "To use buttons like TV, YouTube or Prime, add the free \"{name}\" add-on, a small separate app. Press OK to download and install it.":
      "Pour utiliser des boutons comme TV, YouTube ou Prime, ajoutez le module gratuit « {name} », une petite application à part. Appuyez sur OK pour le télécharger et l’installer.",
  "YouTube won't play trailers on this connection: it asks to confirm you're not a bot. Using a VPN? Try another server, or turn it off.":
      "YouTube refuse les bandes-annonces sur cette connexion : il demande de confirmer que vous n’êtes pas un robot. Vous utilisez un VPN ? Essayez un autre serveur ou désactivez-le.",
  "Import from Spotify":
      "Importer depuis Spotify",
  "A public Spotify playlist or album: its songs are found on YouTube Music and saved as your playlist.":
      "Une playlist ou un album Spotify public : ses titres sont trouvés sur YouTube Music et enregistrés comme votre playlist.",
  "Spotify link":
      "Lien Spotify",
  "Spotify playlist or album link":
      "Lien d'une playlist ou d'un album Spotify",
  "That isn't a Spotify playlist or album link.":
      "Ce n'est pas un lien de playlist ou d'album Spotify.",
  "Couldn't read that Spotify link. Is the playlist public?":
      "Impossible de lire ce lien Spotify. La playlist est-elle publique ?",
  "Turns loud songs down to YouTube Music's level.":
      "Baisse les titres trop forts au niveau de YouTube Music.",
  "From YouTube Music.":
      "Depuis YouTube Music.",
  "YouTube Music didn't answer. Check the connection and try again.":
      "YouTube Music n'a pas répondu. Vérifiez la connexion et réessayez.",
  "YouTube Music didn't answer. Try again.":
      "YouTube Music n'a pas répondu. Réessayez.",
  "The music service is refusing this network: it asks to confirm you're not a bot. Try another network, like your phone's hotspot or a VPN. Already on a VPN? Try another server.":
      "Le service de musique refuse ce réseau : il demande de confirmer que vous n'êtes pas un robot. Essayez un autre réseau, comme le partage de connexion de votre téléphone ou un VPN. Déjà sur un VPN ? Essayez un autre serveur.",
  "Removes the V-Musik tab (music from YouTube Music).":
      "Retire l'onglet V-Musik (la musique de YouTube Music).",
  "Spotify shows a playlist's first 100 songs: the rest weren't imported.":
      "Spotify n'affiche que les 100 premiers titres d'une playlist : les autres n'ont pas été importés.",
  "Signed out of YouTube Music on this device.":
      "Déconnecté de YouTube Music sur cet appareil.",
  "YouTube Music account":
      "Compte YouTube Music",
  "Signed in to YouTube Music":
      "Connecté à YouTube Music",
  "Add songs played here to my YouTube history":
      "Ajouter les titres écoutés ici à mon historique YouTube",
  "YouTube Music's own Quick picks then learn from what you play in V-Musik.":
      "Les Sélections rapides de YouTube Music apprennent alors de ce que vous écoutez dans V-Musik.",
  "YouTube Music signed this device out. Sign in again to see your own music.":
      "YouTube Music a déconnecté cet appareil. Reconnectez-vous pour voir votre propre musique.",
  "Optional: sign in to see your own Quick picks and mixes, liked songs, playlists, albums and artists from YouTube Music.":
      "Facultatif : connectez-vous pour voir vos propres Sélections rapides et mix, titres aimés, playlists, albums et artistes de YouTube Music.",
  "Checking with YouTube Music…":
      "Vérification auprès de YouTube Music…",
  "Sign in to YouTube Music for {tv}":
      "Se connecter à YouTube Music pour {tv}",
  "Link YouTube Music on {tv}":
      "Associer YouTube Music sur {tv}",
  "Your YouTube Music playlists":
      "Vos playlists YouTube Music",
  "Your YouTube Music albums":
      "Vos albums YouTube Music",
  "Artists you follow on YouTube Music":
      "Artistes que vous suivez sur YouTube Music",
  "YouTube Music account, bars, sound":
      "Compte YouTube Music, barres, son",
  "Your whole library, one playlist, or through YouTube Music":
      "Toute votre bibliothèque, une seule playlist, ou via YouTube Music",
  "Importing from Spotify: {n} of {total}":
      "Import depuis Spotify : {n} sur {total}",
  "Your whole Spotify library":
      "Toute votre bibliothèque Spotify",
  "Liked Songs, every playlist, saved albums and artists, from Spotify's own data download.":
      "Titres aimés, toutes les playlists, albums enregistrés et artistes, issus du téléchargement de données de Spotify.",
  "Through your YouTube Music account":
      "Via votre compte YouTube Music",
  "A transfer service copies Spotify to YouTube Music; sign in here and it shows in Library.":
      "Un service de transfert copie Spotify vers YouTube Music ; connectez-vous ici et tout apparaît dans la Bibliothèque.",
  "That isn't Spotify's data download. Pick the ZIP from Spotify's email.":
      "Ce n'est pas le téléchargement de données de Spotify. Choisissez le ZIP de l'e-mail de Spotify.",
  "V-Musik finds every song on YouTube Music and fills your Library: Liked Songs, playlists, saved albums and artists. Nothing is sent to VesperTV, and no Spotify sign-in is needed.":
      "V-Musik trouve chaque titre sur YouTube Music et remplit votre Bibliothèque : titres aimés, playlists, albums enregistrés et artistes. Rien n'est envoyé à VesperTV, et aucune connexion à Spotify n'est nécessaire.",
  "1. Ask Spotify for your data":
      "1. Demandez vos données à Spotify",
  "On spotify.com: Account > Privacy > Download your data. Tick Account data and ask for it. Spotify emails you a link when it's ready; it can take a few days.":
      "Sur spotify.com : Account > Privacy > Download your data. Cochez Account data et faites la demande. Spotify vous envoie un lien par e-mail quand c'est prêt ; cela peut prendre quelques jours.",
  "Spotify's privacy page":
      "Page de confidentialité de Spotify",
  "Scan this with your phone, on the same Wi-Fi, and pick the ZIP from Spotify's email.":
      "Scannez ceci avec votre téléphone, sur le même Wi-Fi, et choisissez le ZIP de l'e-mail de Spotify.",
  "The ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Le ZIP de l'e-mail de Spotify (my_spotify_data.zip), ou les fichiers JSON qu'il contient.",
  "Start my Quick picks from what I played on Spotify":
      "Baser mes Sélections rapides sur ce que j'ai écouté sur Spotify",
  "Also add them to my YouTube Music account":
      "Les ajouter aussi à mon compte YouTube Music",
  "Liked Songs and playlists, so the YouTube Music app has them too.":
      "Titres aimés et playlists, pour que l'application YouTube Music les ait aussi.",
  "Each song is looked up on YouTube Music, so a big library takes a while ({n} songs). You can leave this page: it carries on while VesperTV is open.":
      "Chaque titre est recherché sur YouTube Music, donc une grande bibliothèque prend du temps ({n} titres). Vous pouvez quitter cette page : l'import continue tant que VesperTV est ouvert.",
  "Finding your songs on YouTube Music: {n} of {total}":
      "Recherche de vos titres sur YouTube Music : {n} sur {total}",
  "Adding to your YouTube Music account: {n} of {total}":
      "Ajout à votre compte YouTube Music : {n} sur {total}",
  "{found} of {total} songs found on YouTube Music.":
      "{found} titres sur {total} trouvés sur YouTube Music.",
  "Your Quick picks start from what you played on Spotify.":
      "Vos Sélections rapides se basent sur ce que vous avez écouté sur Spotify.",
  "On your YouTube Music account: {liked} liked songs, {playlists} playlists.":
      "Sur votre compte YouTube Music : {liked} titres aimés, {playlists} playlists.",
  "YouTube Music stopped answering part way. Import the same file again later: only what's missing is added.":
      "YouTube Music a cessé de répondre en cours de route. Importez de nouveau le même fichier plus tard : seul ce qui manque est ajouté.",
  "Not found on YouTube Music ({n})":
      "Introuvables sur YouTube Music ({n})",
  "1. Copy Spotify to YouTube Music":
      "1. Copiez Spotify vers YouTube Music",
  "A transfer service such as TuneMyMusic or Soundiiz copies your Spotify playlists and liked songs to your YouTube Music account. Do it on your phone or computer. Their free plans copy a limited number of songs.":
      "Un service de transfert comme TuneMyMusic ou Soundiiz copie vos playlists et titres aimés Spotify vers votre compte YouTube Music. Faites-le sur votre téléphone ou ordinateur. Leurs offres gratuites copient un nombre limité de titres.",
  "2. Sign in to YouTube Music here":
      "2. Connectez-vous ici à YouTube Music",
  "Your YouTube Music playlists, albums and artists show in Library, with Liked Music among the playlists.":
      "Vos playlists, albums et artistes YouTube Music apparaissent dans la Bibliothèque, avec les titres aimés parmi les playlists.",
  "Send your Spotify data to {tv}":
      "Envoyer vos données Spotify à {tv}",
  "Pick the ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Choisissez le ZIP de l'e-mail de Spotify (my_spotify_data.zip), ou les fichiers JSON qu'il contient.",
  "Signed out by YouTube Music: sign in again":
      "YouTube Music vous a déconnecté : reconnectez-vous",
  "V-Musik downloads no songs: they play from YouTube Music.":
      "V-Musik ne télécharge aucun titre : ils sont lus depuis YouTube Music.",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Add-ons, by their link (it ends with manifest.json). Several links at once work too.":
      "Add-ons, par leur lien (il se termine par manifest.json). Plusieurs liens à la fois fonctionnent aussi.",
  "Import from Stremio: sign in once, then pick your add-ons.":
      "Importer depuis Stremio : connectez-vous une fois, puis choisissez vos add-ons.",
  "V-Musik is the music tab. Sign in for your own quick picks, playlists and library, or bring your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik est l'onglet musique. Connectez-vous pour vos sélections rapides, playlists et bibliothèque, ou apportez vos playlists Spotify. Les deux sont facultatifs et restent dans les réglages de V-Musik.",
  "V-Musik is the music tab. Connect your YouTube Music account to bring in your quick picks, playlists, likes and library, or import your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "V-Musik est l'onglet musique. Connectez votre compte YouTube Music pour retrouver vos sélections rapides, playlists, titres aimés et bibliothèque, ou importez vos playlists Spotify. Les deux sont facultatifs et restent dans les réglages de V-Musik.",
  "Connect YouTube Music":
      "Connecter YouTube Music",
};
