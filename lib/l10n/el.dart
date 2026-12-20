/// Greek UI strings, keyed by the English text in the code (see l10n.dart).
///
/// Standard Greek, polite plural (Πατήστε, Επιλέξτε). TV labels are often
/// narrow, so short forms are used on purpose (Ν/Η/Ι for standings, λεπ.).
/// Keep every `{placeholder}` exactly as in the key. `{s}` is an
/// English-style plural "s" filled in by the code; Greek plurals don't
/// work that way, so those strings are phrased without it.
const Map<String, String> kEl = {
  'Channel link':
      'Σύνδεσμος καναλιού',
  'Copy link':
      'Αντιγραφή συνδέσμου',
  'Link copied':
      'Ο σύνδεσμος αντιγράφηκε',
  'Channel not found for this link':
      'Δεν βρέθηκε κανάλι για αυτόν τον σύνδεσμο',
  'Title not found for this link':
      'Δεν βρέθηκε τίτλος για αυτόν τον σύνδεσμο',
  "Titles opened from other apps":
      "Τίτλοι που ανοίγουν από άλλες εφαρμογές",
  "When another app (a launcher such as Vesper Home) opens a movie or show that both Media Hub and your playlists have: ask each time, or open its Media Hub page or its playlist page right away. A title only one of them has opens there.":
      "Όταν μια άλλη εφαρμογή (ένας launcher όπως το Vesper Home) ανοίγει μια ταινία ή σειρά που έχουν και το Media Hub και οι λίστες σας: ερώτηση κάθε φορά, ή άνοιγμα αμέσως της σελίδας της στο Media Hub ή της σελίδας της στη λίστα. Ένας τίτλος που τον έχει μόνο το ένα από τα δύο ανοίγει εκεί.",
  "My playlists":
      "Οι λίστες μου",
  'Opening this link on an Android device with VesperTV plays this channel. Use it in a remote or automation app.':
      'Αν ανοίξετε αυτόν τον σύνδεσμο σε συσκευή Android με VesperTV, παίζει αυτό το κανάλι. Χρησιμοποιήστε τον σε εφαρμογή τηλεχειρισμού ή αυτοματισμού.',
  "New episodes": "Νέα επεισόδια",
  "Notify me": "Ειδοποίησέ με",
  "NEW": "ΝΕΟ",
  "Airs today": "Προβάλλεται σήμερα",
  "Airs tomorrow": "Προβάλλεται αύριο",
  "Airs in {count} days": "Προβάλλεται σε {count} ημέρες",
  "{code} is available": "Το {code} είναι διαθέσιμο",
  "{count} new episodes - {code} is available":
      "{count} νέα επεισόδια - Το {code} είναι διαθέσιμο",
  "You'll be told when a new episode is out":
      "Θα ειδοποιηθείτε όταν βγει νέο επεισόδιο",
  "New episode alerts off for this show":
      "Οι ειδοποιήσεις νέων επεισοδίων απενεργοποιήθηκαν για αυτή τη σειρά",
  "This show's Media Hub source was removed.":
      "Η πηγή Media Hub αυτής της σειράς αφαιρέθηκε.",
  "Discord": "Discord",
  "Direct support through Discord": "Άμεση υποστήριξη μέσω Discord",
  "Questions, help with setup, feature ideas and release news: join the VesperTV community on Discord.":
      "Ερωτήσεις, βοήθεια με τη ρύθμιση, ιδέες και νέα εκδόσεων: μπες στην κοινότητα του VesperTV στο Discord.",
  "VesperTV is free, with no ads. See how you can help keep it running.":
      "Το VesperTV είναι δωρεάν, χωρίς διαφημίσεις. Δείτε πώς μπορείτε να βοηθήσετε.",
  "Show a test popup": "Δοκιμαστικό αναδυόμενο",
  "A sample goal alert for 8 seconds.":
      "Ένα δείγμα ειδοποίησης γκολ για 8 δευτερόλεπτα.",
  "Guide": "Οδηγός",
  "Live TV guide layout, full-screen video, compact rows":
      "Διάταξη οδηγού, βίντεο πλήρους οθόνης, συμπαγείς γραμμές",
  "{n} titles": "{n} τίτλοι",
  "No game at this time": "Κανένας αγώνας αυτή την ώρα",
  "Wide cards": "Φαρδιές κάρτες",
  "Movies and TV Shows rows show bigger 16:9 cards with the backdrop. A title without one shows its poster until the provider sends it.":
      "Οι σειρές Ταινιών και Σειρών δείχνουν μεγαλύτερες κάρτες 16:9 με την εικόνα φόντου. Ένας τίτλος χωρίς φόντο δείχνει την αφίσα του μέχρι να το στείλει ο πάροχος.",
  "Open groups as expanded catalog": "Άνοιγμα ομάδων ως εκτεταμένος κατάλογος",
  "Movies and TV Shows groups open the full poster grid instead of the rows.":
      "Οι ομάδες Ταινιών και Σειρών ανοίγουν το πλήρες πλέγμα αφισών αντί για σειρές.",
  "Compact guide": "Συμπαγής οδηγός",
  "Shorter Timeline rows so more channels fit in the same space.":
      "Πιο χαμηλές γραμμές στο χρονοδιάγραμμα για περισσότερα κανάλια.",
  "Preview on highlight": "Προεπισκόπηση με επισήμανση",
  "The channel you stop on plays in the preview and in Home's mini player, without pressing OK. OK again opens it full screen.":
      "Το κανάλι στο οποίο σταματάτε παίζει στην προεπισκόπηση και στο μίνι player της αρχικής, χωρίς να πατήσετε OK. Με OK ξανά ανοίγει σε πλήρη οθόνη.",
  "Transparent popups": "Διάφανα αναδυόμενα",
  "Reminders and goal alerts lose their background and outline, keeping only the logo and text.":
      "Οι υπενθυμίσεις και οι ειδοποιήσεις γκολ χάνουν φόντο και περίγραμμα, κρατώντας μόνο το λογότυπο και το κείμενο.",
  "Use with playlist": "Χρήση με τη λίστα",
  "Save EPG URL": "Αποθήκευση URL οδηγού",
  "Custom EPG URL saved.": "Το προσαρμοσμένο URL οδηγού αποθηκεύτηκε.",
  "Custom EPG URL cleared.": "Το προσαρμοσμένο URL οδηγού αφαιρέθηκε.",
  "Pick a playlist, then paste a third-party XMLTV link. Leave it blank to use the guide of that playlist. A channel is only filled in when the ids in the feed match the playlist.":
      "Διάλεξε μια λίστα και επικόλλησε έναν σύνδεσμο XMLTV τρίτου. Άφησέ το κενό για τον οδηγό της λίστας. Ένα κανάλι συμπληρώνεται μόνο αν τα ids της πηγής ταιριάζουν με της λίστας.",
  // Sports Trak quality preference (moved from the league bar).
  "Prefer higher-quality channels among game matches":
      "Προτίμηση καναλιών υψηλότερης ποιότητας που αντιστοιχούν στον αγώνα",
  "On by default. Your saved channel choices still come first. Turn this off to keep the usual match order. Saved for this viewer.":
      "Ενεργό από προεπιλογή. Οι αποθηκευμένες επιλογές καναλιών σας παραμένουν πρώτες. Απενεργοποιήστε το για να διατηρήσετε τη συνήθη σειρά αντιστοίχισης. Αποθηκεύεται για αυτό το προφίλ.",
  // Android phone player touch lock.
  "Lock touch controls": "Κλείδωμα χειριστηρίων αφής",
  "Unlock touch controls": "Ξεκλείδωμα χειριστηρίων αφής",
  "Touch controls locked": "Τα χειριστήρια αφής είναι κλειδωμένα",
  // Media Hub custom posters.
  "Add {imdb_id} or {tmdb_id} where the title goes.":
      "Προσθέστε {imdb_id} ή {tmdb_id} στη θέση του τίτλου.",
  "Custom posters": "Προσαρμοσμένες αφίσες",
  "Custom posters off: Media Hub shows the sources' posters.":
      "Οι προσαρμοσμένες αφίσες απενεργοποιήθηκαν: το Media Hub δείχνει τις αφίσες των πηγών.",
  "Example: {url}": "Παράδειγμα: {url}",
  "Media Hub posters from a poster service":
      "Αφίσες Media Hub από υπηρεσία αφισών",
  "Poster address": "Διεύθυνση αφισών",
  "Saved. Media Hub posters now come from this address.":
      "Αποθηκεύτηκε. Οι αφίσες του Media Hub προέρχονται πλέον από αυτή τη διεύθυνση.",
  "Show Media Hub posters from a poster service of your choice, for example one that adds ratings. Paste its poster address with {imdb_id} (or {tmdb_id}) where the title goes; include your own key if the service needs one.":
      "Εμφανίστε τις αφίσες του Media Hub από υπηρεσία της επιλογής σας, π.χ. μία που προσθέτει βαθμολογίες. Επικολλήστε τη διεύθυνση αφίσας με {imdb_id} (ή {tmdb_id}) στη θέση του τίτλου· προσθέστε το δικό σας κλειδί αν το ζητά η υπηρεσία.",
  "Turn off": "Απενεργοποίηση",
  "When a title has no matching ID, its normal poster is shown. Leave empty to turn it off.":
      "Αν ένας τίτλος δεν έχει το αντίστοιχο αναγνωριστικό, εμφανίζεται η κανονική του αφίσα. Αφήστε κενό για απενεργοποίηση.",
  // Media Hub experience (progressive sources, rows, discovery).
  "Add your TMDB key for collections and cast credits":
      "Προσθέστε το κλειδί TMDB για συλλογές και ηθοποιούς",
  "Airs {date}": "Προβολή {date}",
  "All sources": "Όλες οι πηγές",
  "Any source": "Οποιαδήποτε πηγή",
  "Auto-play preferred stream": "Αυτόματη αναπαραγωγή προτιμώμενης ροής",
  "Cast and credits": "Ηθοποιοί και συντελεστές",
  "Collection": "Συλλογή",
  "Continue series": "Συνέχεια σειράς",
  "Could not load credits.": "Δεν ήταν δυνατή η φόρτωση των συντελεστών.",
  "Could not load this title. Try again.":
      "Δεν ήταν δυνατή η φόρτωση του τίτλου. Δοκιμάστε ξανά.",
  "Customize": "Προσαρμογή",
  "Customize Media Hub": "Προσαρμογή Media Hub",
  "Customize rows": "Προσαρμογή σειρών",
  "Explore more": "Εξερευνήστε περισσότερα",
  "Explore this genre": "Εξερευνήστε αυτό το είδος",
  "Hide a row without disabling its playback source.":
      "Απόκρυψη σειράς χωρίς απενεργοποίηση της πηγής αναπαραγωγής της.",
  "Hide row": "Απόκρυψη σειράς",
  "If no stream matches, choose one manually. Format and language information comes from your sources.":
      "Αν καμία ροή δεν ταιριάζει, επιλέξτε μία χειροκίνητα. Οι πληροφορίες μορφής και γλώσσας προέρχονται από τις πηγές σας.",
  "Leave empty to reset": "Αφήστε κενό για επαναφορά",
  "Loading": "Φόρτωση",
  "Loading recommendations…": "Φόρτωση προτάσεων…",
  "Looking for streams…": "Αναζήτηση ροών…",
  "Maximum quality": "Μέγιστη ποιότητα",
  "Any language": "Οποιαδήποτε γλώσσα",
  "Any quality": "Οποιαδήποτε ποιότητα",
  "Media Hub audio language": "Γλώσσα ήχου Media Hub",
  "More like this": "Παρόμοια",
  "No compatible source for this title. Add a playback source in Media Hub settings.":
      "Καμία συμβατή πηγή για αυτόν τον τίτλο. Προσθέστε πηγή αναπαραγωγής στις ρυθμίσεις του Media Hub.",
  "No credits found.": "Δεν βρέθηκαν συντελεστές.",
  "No results": "Κανένα αποτέλεσμα",
  "No streams": "Καμία ροή",
  "Pin row": "Καρφίτσωμα σειράς",
  "Playback preferences": "Προτιμήσεις αναπαραγωγής",
  "Prefer SDR": "Προτίμηση SDR",
  "Preferred source": "Προτιμώμενη πηγή",
  "Rename row": "Μετονομασία σειράς",
  "Results": "Αποτελέσματα",
  "Retry recommendations": "Επανάληψη προτάσεων",
  "Search sources": "Πηγές αναζήτησης",
  "Show row": "Εμφάνιση σειράς",
  "Sources": "Πηγές",
  "Servers": "Διακομιστές",
  "Sources · searching…": "Πηγές · αναζήτηση…",
  "Unavailable": "Μη διαθέσιμο",
  "subtitles": "υπότιτλοι",
  // Sports matchup information and activation.
  "Key stats": "Βασικά στατιστικά",
  "Latest goal": "Τελευταίο γκολ",
  "Last play": "Τελευταία φάση",
  "Game situation": "Εξέλιξη αγώνα",
  "OK: watch here  ·  Hold: pick the channel":
      "OK: προβολή εδώ  ·  Παρατεταμένα: επιλογή καναλιού",
  "Click: watch here  ·  Hold: pick the channel":
      "Κλικ: προβολή εδώ  ·  Παρατεταμένα: επιλογή καναλιού",
  "Open full Live TV": "Άνοιγμα πλήρους Live TV",
  // Startup profile selector.
  "Launch with profiles selector": "Εκκίνηση με επιλογή προφίλ",
  'Also behind "Who is watching?"': 'Και πίσω από το «Ποιος παρακολουθεί;»',
  'Shows while your profile is highlighted. Needs Launch with profiles selector (Settings > Profiles & startup).':
      'Εμφανίζεται όταν το προφίλ σας είναι επιλεγμένο. Χρειάζεται την Εκκίνηση με επιλογή προφίλ (Ρυθμίσεις > Προφίλ και εκκίνηση).',
  "Choose a profile after the splash, before the app opens. Applies from the next start.":
      "Επιλέξτε προφίλ μετά την οθόνη εκκίνησης, πριν ανοίξει η εφαρμογή. Ισχύει από την επόμενη εκκίνηση.",
  "Lock": "Κλείδωμα",
  "Lock with PIN": "Κλείδωμα με PIN",
  "Opening this profile asks for the parental PIN. After VesperTV starts or was left for a while, it shows \"Who is watching?\" instead.":
      "Το άνοιγμα αυτού του προφίλ ζητά το γονικό PIN. Όταν το VesperTV ξεκινά ή έμεινε ανενεργό για λίγο, εμφανίζεται αντί γι' αυτό το «Ποιος παρακολουθεί;».",
  "Lock profiles again": "Επανακλείδωμα προφίλ",
  "For profiles with Lock with PIN on: how long VesperTV can be left before it shows \"Who is watching?\" again.":
      "Για προφίλ με ενεργό το «Κλείδωμα με PIN»: πόση ώρα μπορεί να μείνει το VesperTV πριν εμφανίσει ξανά το «Ποιος παρακολουθεί;».",
  "Every time VesperTV is left": "Κάθε φορά που κλείνει το VesperTV",
  "After 1 minute": "Μετά από 1 λεπτό",
  "After {n} minutes": "Μετά από {n} λεπτά",
  "After 1 hour": "Μετά από 1 ώρα",
  "Who is watching?": "Ποιος παρακολουθεί;",
  "Choose your profile to get started.":
      "Επιλέξτε το προφίλ σας για να ξεκινήσετε.",
  "Welcome, {name}": "Καλώς ήρθες, {name}",
  "Could not switch profile. Please try again.":
      "Δεν ήταν δυνατή η αλλαγή προφίλ. Δοκιμάστε ξανά.",

  "Sports Mode": "Λειτουργία αθλητικών",
  "Make Sports Trak your home, with your top five leagues at the side.":
      "Ορίστε το Sports Trak ως αρχική οθόνη, με τις πέντε πρώτες λίγκες σας στο πλάι.",
  "Could not change Sports Mode. Try again.":
      "Δεν ήταν δυνατή η αλλαγή της λειτουργίας αθλητικών. Δοκιμάστε ξανά.",
  // Media Hub source cards.
  "Enabled": "Ενεργή",
  "Media server": "Διακομιστής πολυμέσων",
  "Tracker lists": "Λίστες παρακολούθησης",
  "Catalogs only": "Μόνο κατάλογοι",
  "Streams only": "Μόνο ροές",
  "Catalogs + streams": "Κατάλογοι + ροές",
  "Provides video playback": "Παρέχει αναπαραγωγή βίντεο",
  "Refresh Media Hub after changing Other.":
      "Ανανεώστε το Media Hub αφού αλλάξετε το Άλλα.",
  "Playback sources": "Πηγές αναπαραγωγής",
  "These sources provide the video when you press Play.":
      "Αυτές οι πηγές παρέχουν το βίντεο όταν πατάτε Αναπαραγωγή.",
  "No playback sources yet.": "Δεν υπάρχουν ακόμη πηγές αναπαραγωγής.",
  "Catalogs & lists": "Κατάλογοι και λίστες",
  "Discover titles here; playback comes from your sources above.":
      "Ανακαλύψτε τίτλους εδώ· η αναπαραγωγή γίνεται από τις παραπάνω πηγές σας.",
  "Popular · New · Featured": "Δημοφιλή · Νέα · Προτεινόμενα",
  "Catalogs for stream-only sources":
      "Κατάλογοι για πηγές που προσφέρουν μόνο ροές",
  "Hold OK on Enabled to remove a source.":
      "Κρατήστε πατημένο το OK στο Ενεργή για να αφαιρέσετε μια πηγή.",
  "Show under Other keeps a source behind the Other genre filter in Movies and TV Shows.":
      "Η Εμφάνιση στα Άλλα τοποθετεί μια πηγή στο φίλτρο είδους Άλλα στις Ταινίες και Σειρές.",

  "Remove from history": "Αφαίρεση από το ιστορικό",
  "Automatically play the largest file":
      "Αυτόματη αναπαραγωγή του μεγαλύτερου αρχείου",
  "Use the largest known file size when starting a title. Resume keeps your selected stream.":
      "Επιλέγει το μεγαλύτερο γνωστό αρχείο στην έναρξη. Η συνέχιση διατηρεί την επιλεγμένη ροή.",
  "IPTV copies in Sources": "Αντίγραφα IPTV στις Πηγές",
  "Faster downloads for big files": "Ταχύτερη λήψη μεγάλων αρχείων",
  "Big movie files (4K remuxes) download over up to 3 connections at once when one connection is slower than the movie needs, so a slow server doesn't freeze the picture.":
      "Τα μεγάλα αρχεία ταινιών (4K remux) κατεβαίνουν από έως 3 συνδέσεις μαζί όταν μία είναι πιο αργή από όσο χρειάζεται η ταινία, ώστε ένας αργός διακομιστής να μην παγώνει την εικόνα.",
  "When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.":
      "Όταν ξεκινάς μια ταινία ή ένα επεισόδιο του Media Hub, η λίστα Πηγών προσφέρει και τον ίδιο τίτλο από τις λίστες IPTV σου (ταίριασμα με όνομα και έτος ή TMDB id). Απενεργοποιημένο από προεπιλογή.",
  "Prefer highest quality": "Προτίμηση υψηλότερης ποιότητας",
  "Remind me for every game: {team}": "Υπενθύμιση για κάθε αγώνα: {team}",
  "Stop team reminders: {team}": "Διακοπή υπενθυμίσεων: {team}",
  "Remind me": "Υπενθύμιση αγώνα",
  "Cancel reminder": "Ακύρωση υπενθύμισης",
  "15 minutes before and at game time (while VesperTV is open)":
      "15 λεπτά πριν και στην έναρξη (με το VesperTV ανοιχτό)",
  "Reminder set": "Η υπενθύμιση ορίστηκε",
  "Reminder cancelled": "Η υπενθύμιση ακυρώθηκε",
  "Could not save reminder.": "Δεν ήταν δυνατή η αποθήκευση της υπενθύμισης.",
  "This game has already started.": "Αυτός ο αγώνας έχει ήδη ξεκινήσει.",
  "Your team: {home} vs {away}": "Η ομάδα σας: {home} εναντίον {away}",
  "Starts in 15 minutes": "Ξεκινά σε 15 λεπτά",
  "Is about to start": "Πρόκειται να ξεκινήσει",

  "Display": "Οθόνη",
  "Match the TV to the video's frame rate and resolution":
      "Προσαρμογή της τηλεόρασης στον ρυθμό καρέ και την ανάλυση του βίντεο",
  "Match frame rate": "Προσαρμογή ρυθμού καρέ",
  "Switches the TV to the video's frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again. Leaving the app gives the TV its own setting back.":
      "Αλλάζει την τηλεόραση στον ρυθμό καρέ του βίντεο λίγα δευτερόλεπτα μετά την έναρξη (50 Hz για βρετανικά και ευρωπαϊκά κανάλια, 24 Hz για ταινίες), για ομαλή κίνηση. Η οθόνη μαυρίζει για ένα-δυο δευτερόλεπτα κατά την αλλαγή· κανάλια με τον ίδιο ρυθμό δεν αλλάζουν ξανά. Όταν βγαίνετε από την εφαρμογή, η τηλεόραση επιστρέφει στη δική της ρύθμιση.",
  "Only switch between 50 and 60 Hz": "Αλλαγή μόνο μεταξύ 50 και 60 Hz",
  "Films at 24 frames per second keep the current rate, so fewer switches.":
      "Οι ταινίες στα 24 καρέ ανά δευτερόλεπτο κρατούν τον τρέχοντα ρυθμό, άρα λιγότερες αλλαγές.",
  "Match resolution": "Προσαρμογή ανάλυσης",
  "Switches the TV to the video's resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.":
      "Αλλάζει την τηλεόραση στην ανάλυση του βίντεο (1080p, 4K…) ώστε την κλιμάκωση να την κάνει η τηλεόραση. Ανενεργό: αυτή η συσκευή κλιμακώνει κάθε βίντεο στην τρέχουσα ανάλυσή της.",
  "Stream HDR": "HDR ροής",
  "No (SDR)": "Όχι (SDR)",
  "Home": "Αρχική",
  "Today's games": "Σημερινοί αγώνες",
  "Recent channels": "Πρόσφατα κανάλια",
  "Recent recordings": "Πρόσφατες εγγραφές",
  "Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.":
      "Οι πιο πρόσφατες εγγραφές σας σε μια σειρά στην Αρχική. Το OK παίζει μία, κρατήστε πατημένο το OK για αναπαραγωγή ή διαγραφή. Μόνο για αυτό το προφίλ.",
  "Favourite channels": "Αγαπημένα κανάλια",
  "New movies": "Νέες ταινίες",
  "New TV shows": "Νέες σειρές",
  'Series': "Σειρά",
  "Series{tab}": "Σειρές{tab}",
  "Open by default": "Άνοιγμα από προεπιλογή",
  "Move": "Μετακίνηση",
  "Move to More": "Μετακίνηση στο Περισσότερα",
  "Move to tabs": "Μετακίνηση στις καρτέλες",
  "Open by default…": "Άνοιγμα από προεπιλογή…",
  "Reset tab order": "Επαναφορά σειράς καρτελών",
  "Tab order": "Σειρά καρτελών",
  "Tab order (left column)": "Σειρά καρτελών (αριστερή στήλη)",
  "On Demand": "Κατ' απαίτηση",
  "On Demand opens on": "Το Κατ' απαίτηση ανοίγει",
  "Movie": "Ταινία",
  "Move row up": "Μετακίνηση σειράς πάνω",
  "Move row down": "Μετακίνηση σειράς κάτω",
  "Hide this row": "Απόκρυψη σειράς",
  "Edit Home rows…": "Επεξεργασία σειρών Αρχικής…",
  "Home rows": "Σειρές Αρχικής",
  "Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.":
      "Τίποτα ακόμα. Δείτε ένα κανάλι, μια ταινία ή μια σειρά και θα εμφανιστεί στην Αρχική.",
  "Native video surface (beta)": "Εγγενής επιφάνεια βίντεο (beta)",
  "Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.":
      "Εμφανίζει την εικόνα όπως οι εγγενείς εφαρμογές TV, για HDR που φαίνεται ξεθωριασμένο ή πράσινες αναλαμπές κάτω από τον οδηγό (Fire TV Cube, NVIDIA Shield). Επανεκκινήστε την εφαρμογή μετά την αλλαγή. Αν η εικόνα λείπει, είναι σε λάθος θέση ή τα μενού φαίνονται λάθος, απενεργοποιήστε το και στείλτε μας ένα αρχείο καταγραφής.",
  "Close the app completely and open it again to apply this change.":
      "Κλείστε εντελώς την εφαρμογή και ανοίξτε την ξανά για να εφαρμοστεί η αλλαγή.",
  "Green flicker fix (test)": "Διόρθωση πράσινου τρεμοπαίγματος (δοκιμή)",
  "For green flashes on the picture while the guide or a menu is over it (NVIDIA Shield). Unlike Compatibility video it keeps HDR. Applies from the next channel. If the guide or menus disappear behind the video, turn it off.":
      "Για πράσινες αναλαμπές στην εικόνα όταν ο οδηγός ή ένα μενού είναι από πάνω (NVIDIA Shield). Σε αντίθεση με το Συμβατό βίντεο, διατηρεί το HDR. Ισχύει από το επόμενο κανάλι. Αν ο οδηγός ή τα μενού χαθούν πίσω από το βίντεο, απενεργοποιήστε το.",
  'Automatic: on for this device.': 'Αυτόματο: ενεργό για αυτή τη συσκευή.',
  '1 hour': '1 ώρα',
  '{h} hours': '{h} ώρες',

  'Sort groups': 'Ταξινόμηση ομάδων',
  'Provider order': 'Σειρά παρόχου',
  'Name A–Z': 'Όνομα Α–Ω',
  'Name Z–A': 'Όνομα Ω–Α',

  "Starting...": "Εκκίνηση…",
  "Content updated": "Το περιεχόμενο ενημερώθηκε",
  "Startup failed:\n{bootstrapError}": "Η εκκίνηση απέτυχε:\n{bootstrapError}",
  "Retry": "Ξανά",
  "Your catalog has never been fully synced.":
      "Ο κατάλογος δεν έχει συγχρονιστεί ποτέ πλήρως.",
  "Your catalog was last fully synced earlier today.":
      "Ο κατάλογος συγχρονίστηκε πλήρως νωρίτερα σήμερα.",
  "Your catalog was last fully synced {days} day{s} ago.":
      "Τελευταίος πλήρης συγχρονισμός καταλόγου: πριν από {days} ημ.",
  "Update content now?": "Ενημέρωση περιεχομένου τώρα;",
  "This can take a few minutes on a large catalog. Skipping opens the app with what's already cached.":
      "Σε μεγάλο κατάλογο μπορεί να πάρει λίγα λεπτά. Αν το παραλείψετε, η εφαρμογή ανοίγει με ό,τι είναι ήδη αποθηκευμένο.",
  "Skip for now": "Όχι τώρα",
  "Update": "Ενημέρωση",
  "Loading movies & TV shows...": "Φόρτωση ταινιών και σειρών…",
  "Connecting to server...": "Σύνδεση με τον διακομιστή…",
  "Updating Content": "Ενημέρωση περιεχομένου",
  "{done} / {total} categories": "{done} / {total} κατηγορίες",
  "This happens every few days to keep your catalog current — everyday launches open straight in.":
      "Γίνεται κάθε λίγες μέρες για να μένει ο κατάλογος ενημερωμένος — τις άλλες μέρες η εφαρμογή ανοίγει αμέσως.",
  "Re-checks every visible category for new content. This can take a few minutes on a large catalog.":
      "Ελέγχει ξανά κάθε ορατή κατηγορία για νέο περιεχόμενο. Σε μεγάλο κατάλογο μπορεί να πάρει λίγα λεπτά.",
  "Cancel": "Άκυρο",
  "Multiview": "Multiview",
  "Layout": "Διάταξη",
  "2 channels": "2 κανάλια",
  "4 channels": "4 κανάλια",
  "= audio — click a channel to switch": "= ήχος · κλικ σε κανάλι για αλλαγή",
  "Reload": "Επαναφόρτωση",
  "Change channel": "Αλλαγή καναλιού",
  "Remove": "Αφαίρεση",
  "Search channels...": "Αναζήτηση καναλιών…",
  "Before you start": "Πριν ξεκινήσετε",
  "Every screen in Multiview is its own connection to your provider. Your playlist must allow at least as many connections as screens you open (see Max connections in Playlist Manager).\n\nIf two screens share an account that allows only one connection, they keep kicking each other off and will freeze or buffer. Tip: use channels from different playlists, one per account.\n\nA screen that freezes restarts on its own. If it doesn't, press OK on it and choose Reload.":
      "Κάθε οθόνη του Multiview είναι ξεχωριστή σύνδεση με τον πάροχό σας. Η λίστα σας πρέπει να επιτρέπει τουλάχιστον τόσες συνδέσεις όσες οθόνες ανοίγετε (δείτε Μέγιστες συνδέσεις στη Διαχείριση λιστών).\n\nΑν δύο οθόνες μοιράζονται λογαριασμό που επιτρέπει μόνο μία σύνδεση, διώχνουν η μία την άλλη και παγώνουν ή φορτώνουν συνέχεια. Συμβουλή: χρησιμοποιήστε κανάλια από διαφορετικές λίστες, μία ανά λογαριασμό.\n\nΜια οθόνη που παγώνει ξεκινά ξανά μόνη της. Αν όχι, πατήστε OK πάνω της και επιλέξτε Επαναφόρτωση.",
  "Don't show this again": "Να μην εμφανιστεί ξανά",
  "OK": "OK",
  "Couldn't start that channel": "Δεν ήταν δυνατή η έναρξη του καναλιού",
  'This box can\'t decode this many full-HD screens at once. Close a screen, or pick an HD or SD version of a channel.':
      "Αυτή η συσκευή δεν μπορεί να αποκωδικοποιήσει τόσες οθόνες Full HD ταυτόχρονα. Κλείστε μια οθόνη ή επιλέξτε μια έκδοση HD ή SD ενός καναλιού.",
  'For 3 or 4 screens, 720p channels play smoothest.':
      "Με 3 ή 4 οθόνες, τα κανάλια 720p παίζουν πιο ομαλά.",
  'Screen {n} now plays a 720p copy: {name}':
      "Η οθόνη {n} παίζει τώρα ένα αντίγραφο 720p: {name}",
  'Multiview frame saver': "Εξοικονόμηση καρέ Multiview",
  'Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can\'t keep up.':
      "Οι οθόνες Multiview χωρίς ήχο παραλείπουν ένα καρέ στα δύο (ένα κανάλι 50 fps παίζει στα 25), ώστε η συσκευή να αποκωδικοποιεί περισσότερες οθόνες ταυτόχρονα. Η οθόνη με τον ήχο δείχνει πάντα όλα τα καρέ. Αυτόματο: μόνο όταν η συσκευή δεν προλαβαίνει.",
  'Always': "Πάντα",
  'Auto (on)': "Αυτόματο (ενεργό)",
  'Frame saver': "Εξοικονόμηση καρέ",
  'Frame saver on: silent screens skip every other frame so this box can keep up.':
      "Εξοικονόμηση καρέ ενεργή: οι οθόνες χωρίς ήχο παραλείπουν ένα καρέ στα δύο για να προλαβαίνει η συσκευή.",
  "Full screen": "Πλήρης οθόνη",
  "Windowed": "Σε παράθυρο",
  "4 screens": "4 οθόνες",
  "1 + 3 screens": "1 + 3 οθόνες",
  "Move to the big screen": "Στη μεγάλη οθόνη",
  "Swap mode": "Λειτουργία εναλλαγής",
  "SWAP": "ΕΝΑΛΛΑΓΗ",
  "Arrows swap · OK or Back to finish": "Βέλη: εναλλαγή · OK ή Πίσω: τέλος",
  "2 screens": "2 οθόνες",
  "= audio — Select to switch, hold Select for options":
      "= ήχος · OK για αλλαγή, κρατήστε το OK για επιλογές",
  "Pick a channel": "Επιλέξτε κανάλι",
  "No channels found": "Δεν βρέθηκαν κανάλια",
  "Open in Multiview": "Άνοιγμα σε Multiview",
  "Recall — recently watched": "Πρόσφατα — όσα είδατε πρόσφατα",
  "No other live channels watched yet this session.":
      "Δεν έχετε δει άλλα ζωντανά κανάλια σε αυτή τη συνεδρία.",
  "Recall — go back to a recent channel":
      "Πρόσφατα — επιστροφή σε πρόσφατο κανάλι",
  "Remove from favorites": "Αφαίρεση από τα αγαπημένα",
  "Add to favorites": "Προσθήκη στα αγαπημένα",
  "Reload channel": "Επαναφόρτωση καναλιού",
  "Previous episode": "Προηγούμενο επεισόδιο",
  "Next episode": "Επόμενο επεισόδιο",
  "Ending now": "Τελειώνει τώρα",
  "{minutes} min left": "Απομένουν {minutes} λεπτά",
  "Back": "Πίσω",
  "Fit to screen": "Προσαρμογή στην οθόνη",
  "Fill screen": "Γέμισμα οθόνης",
  "Closed captions (CC) — if the channel broadcasts them":
      "Υπότιτλοι για κωφούς (CC) — αν τους μεταδίδει το κανάλι",
  "Up Next": "Στη συνέχεια",
  "Playing in {countdown}s": "Αναπαραγωγή σε {countdown} δ",
  "Playing now...": "Αναπαραγωγή τώρα…",
  "Play now": "Αναπαραγωγή τώρα",
  "Dismiss": "Απόρριψη",
  "Select a channel to start watching": "Επιλέξτε ένα κανάλι για να ξεκινήσετε",
  "Switch to {p}: {name}": "Αλλαγή σε {p}: {name}",
  "Switch to {playlistName}: {name}": "Αλλαγή σε {playlistName}: {name}",
  "Technical details": "Τεχνικές λεπτομέρειες",
  "This is a Dolby Vision video, and this device can't play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.":
      "Αυτό το βίντεο είναι Dolby Vision και αυτή η συσκευή δεν μπορεί να παίξει αυτό το είδος Dolby Vision. Διάλεξε μια έκδοση χωρίς DV (HDR10 ή SDR) αν την προσφέρει η πηγή σου.",
  "This channel is protected (DRM) and couldn't be unlocked. The keys in your playlist may be out of date, or this device can't play this kind of protection.":
      "Αυτό το κανάλι είναι προστατευμένο (DRM) και δεν ήταν δυνατό να ξεκλειδωθεί. Τα κλειδιά στη λίστα σας μπορεί να είναι παλιά ή αυτή η συσκευή δεν υποστηρίζει αυτό το είδος προστασίας.",
  "The server sent an empty answer instead of the video. This channel may only play in its own country.":
      "Ο διακομιστής έστειλε κενή απάντηση αντί για το βίντεο. Αυτό το κανάλι ίσως παίζει μόνο στη χώρα του.",
  "This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.":
      "Αυτή η ροή διακοπτόταν και ξεκινούσε ξανά συνεχώς, οπότε η αναπαραγωγή σταμάτησε. Δοκιμάστε ξανά το κανάλι σε λίγο ή επιλέξτε άλλο.",
  "This device's video decoder couldn't play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.":
      "Ο αποκωδικοποιητής βίντεο της συσκευής δεν μπόρεσε να παίξει αυτή τη ροή — πιθανότατα 4K HDR (HEVC 10-bit). Αν ο πάροχος έχει έκδοση HD (όχι 4K) αυτού του καναλιού ή τίτλου, δοκιμάστε την. Αν άλλη εφαρμογή παίζει αυτή τη ροή σε αυτή τη συσκευή, αναφέρετέ το με φωτογραφία των τεχνικών λεπτομερειών παρακάτω.",
  "Playback error:\n{raw}": "Σφάλμα αναπαραγωγής:\n{raw}",
  "Server error {code}": "Σφάλμα διακομιστή {code}",
  "The provider's server had a problem. Try again in a moment.":
      "Ο διακομιστής του παρόχου είχε πρόβλημα. Δοκιμάστε ξανά σε λίγο.",
  "The provider refused the stream: check that your account is active and not already in use on another device.":
      "Ο πάροχος αρνήθηκε τη ροή: ελέγξτε ότι ο λογαριασμός σας είναι ενεργός και δεν χρησιμοποιείται ήδη σε άλλη συσκευή.",
  "The provider has no stream at this address: the channel or title may have been removed.":
      "Ο πάροχος δεν έχει ροή σε αυτή τη διεύθυνση: το κανάλι ή ο τίτλος μπορεί να έχει αφαιρεθεί.",
  "The provider rejected the request.": "Ο πάροχος απέρριψε το αίτημα.",
  "Couldn't reach the provider's server. Check your internet connection, or the server may be down.":
      "Δεν ήταν δυνατή η σύνδεση με τον διακομιστή του παρόχου. Ελέγξτε τη σύνδεσή σας στο διαδίκτυο, ή ο διακομιστής μπορεί να είναι εκτός λειτουργίας.",
  "Couldn't find the provider's server address. Check your internet connection or DNS settings, or try again later.":
      "Δεν ήταν δυνατός ο εντοπισμός της διεύθυνσης του διακομιστή του παρόχου. Ελέγξτε τη σύνδεσή σας στο διαδίκτυο ή τις ρυθμίσεις DNS και δοκιμάστε ξανά αργότερα.",
  "Subtitles": "Υπότιτλοι",
  "1 game": "1 αγώνας",
  "{live} live": "{live} ζωντανά",
  "Leagues with games": "Πρωταθλήματα με αγώνες",
  "All leagues": "Όλα τα πρωταθλήματα",
  "{n} games": "{n} αγώνες",
  "{n} games · {live} live": "{n} αγώνες · {live} ζωντανά",
  "No games": "Χωρίς αγώνες",
  "Favourite networks": "Αγαπημένα δίκτυα",
  "Favourite this network": "Προσθήκη δικτύου στα αγαπημένα",
  "Remove from favourite networks": "Αφαίρεση από τα αγαπημένα δίκτυα",
  "Networks": "Δίκτυα",
  "Other sports channels": "Άλλα αθλητικά κανάλια",
  "On now": "Τώρα",
  "Programmes": "Προγράμματα",
  "No channel matches these filters.":
      "Κανένα κανάλι δεν ταιριάζει με αυτά τα φίλτρα.",
  "No sports channels found in your playlists.":
      "Δεν βρέθηκαν αθλητικά κανάλια στις λίστες σας.",
  "Empty list: hold OK on any channel card to add it here.":
      "Κενή λίστα: κρατήστε OK σε μια κάρτα καναλιού για να την προσθέσετε εδώ.",
  "OK · Full screen   Hold OK · Pick a channel   Back · Stop":
      "OK · Πλήρης οθόνη   Κράτημα OK · Επιλογή καναλιού   Πίσω · Διακοπή",
  "OK · Preview   Hold OK · Pick a channel or add to a list":
      "OK · Προεπισκόπηση   Κράτημα OK · Επιλογή καναλιού ή προσθήκη σε λίστα",
  "See all": "Όλα",
  "Update automatically": "Αυτόματη ενημέρωση",
  "Live stream format: HLS": "Μορφή ζωντανής ροής: HLS",
  "Off: MPEG-TS (default, fastest start). On: HLS, like the HLS option in TiviMate. Plays about 10 seconds further behind live, but hides servers that send live TV in bursts. Applies from the next channel.":
      "Ανενεργό: MPEG-TS (προεπιλογή, γρηγορότερη εκκίνηση). Ενεργό: HLS, όπως η επιλογή HLS του TiviMate. Παίζει περίπου 10 δευτερόλεπτα πιο πίσω από το ζωντανό, αλλά κρύβει διακομιστές που στέλνουν τη ζωντανή TV κατά ριπές. Ισχύει από το επόμενο κανάλι.",
  "On: when an update is due, it runs at launch without asking. Off: the app asks \"Update content now?\" first.":
      "Ενεργό: όταν οφείλεται ενημέρωση, γίνεται στην εκκίνηση χωρίς ερώτηση. Ανενεργό: η εφαρμογή ρωτά πρώτα «Ενημέρωση περιεχομένου τώρα;».",
  "Open on": "Άνοιγμα σε",
  "{section}. Where the app opens after starting. With \"Resume last channel in full screen\" on, the channel then plays in the background instead.":
      "{section}. Πού ανοίγει η εφαρμογή στην εκκίνηση. Με ενεργή τη «Συνέχιση τελευταίου καναλιού σε πλήρη οθόνη», το κανάλι παίζει τότε στο παρασκήνιο.",
  "Subtitle size": "Μέγεθος υποτίτλων",
  "Enter a name first": "Γράψτε πρώτα ένα όνομα",
  "Dolby Vision (profile {p}, no HDR10 fallback)":
      "Dolby Vision (προφίλ {p}, χωρίς εναλλακτικό HDR10)",
  "Dolby Vision (profile {p}, HDR10 compatible)":
      "Dolby Vision (προφίλ {p}, συμβατό με HDR10)",
  "Dolby Vision (profile {p}, HLG compatible)":
      "Dolby Vision (προφίλ {p}, συμβατό με HLG)",
  "Dolby Vision (profile {p})": "Dolby Vision (προφίλ {p})",
  "Extra small": "Πολύ μικρό",
  "Small": "Μικρό",
  "Normal": "Κανονικό",
  "Large": "Μεγάλο",
  "Extra large": "Πολύ μεγάλο",
  "Off": "Ανενεργό",
  "Forced": "Υποχρεωτικοί",
  "Online": "Online",
  "Search online subtitles": "Αναζήτηση υποτίτλων online",
  "From your add-ons (Settings > Playlists & sources > Online subtitles)":
      "Από τα πρόσθετά σας (Ρυθμίσεις > Λίστες και πηγές > Υπότιτλοι online)",
  "Online subtitles": "Υπότιτλοι online",
  "No subtitles found for this title.":
      "Δεν βρέθηκαν υπότιτλοι για αυτόν τον τίτλο.",
  "Couldn't download that subtitle. Try another.":
      "Δεν ήταν δυνατή η λήψη αυτών των υποτίτλων. Δοκιμάστε άλλους.",
  "Add-ons": "Πρόσθετα",
  "Online subtitles in more languages":
      "Υπότιτλοι online σε περισσότερες γλώσσες",
  "Remove {name}?": "Αφαίρεση του {name};",
  "That link isn't a subtitle add-on (only subtitle add-ons are supported).":
      "Αυτός ο σύνδεσμος δεν είναι πρόσθετο υποτίτλων (υποστηρίζονται μόνο πρόσθετα υποτίτλων).",
  "That add-on is already in the list.":
      "Αυτό το πρόσθετο είναι ήδη στη λίστα.",
  "{name} added.": "Προστέθηκε το {name}.",
  "Add-ons find subtitles online for movies and episodes, in many languages. They are free community services, separate from your provider — VesperTV only uses them for subtitles. Turn one on, then pick \"Search online subtitles\" in the player's Subtitles button.":
      "Τα πρόσθετα βρίσκουν υπότιτλους online για ταινίες και επεισόδια, σε πολλές γλώσσες. Είναι δωρεάν υπηρεσίες της κοινότητας, ανεξάρτητες από τον πάροχό σας — το VesperTV τα χρησιμοποιεί μόνο για υπότιτλους. Ενεργοποιήστε ένα και μετά επιλέξτε «Αναζήτηση υποτίτλων online» στο κουμπί Υπότιτλοι του player.",
  "Subtitle add-ons": "Πρόσθετα υποτίτλων",
  "Subtitles in 60+ languages from OpenSubtitles.org":
      "Υπότιτλοι σε 60+ γλώσσες από το OpenSubtitles.org",
  "Hold OK to remove": "Κρατήστε το OK για αφαίρεση",
  "Add an add-on": "Προσθήκη πρόσθετου",
  "Add-on link (ends with manifest.json)":
      "Σύνδεσμος πρόσθετου (τελειώνει σε manifest.json)",
  "Only subtitle add-ons work here. When one is on, the title and episode you are watching are sent to it to find subtitles; nothing else is shared.":
      "Εδώ λειτουργούν μόνο πρόσθετα υποτίτλων. Όταν ένα είναι ενεργό, του στέλνεται ο τίτλος και το επεισόδιο που βλέπετε για να βρει υπότιτλους· τίποτα άλλο δεν κοινοποιείται.",
  "Looking for {language} subtitles…": "Αναζήτηση υποτίτλων {language}…",
  "No {language} subtitles for this title.":
      "Δεν υπάρχουν υπότιτλοι {language} για αυτόν τον τίτλο.",
  "No {language} subtitles online for this title.":
      "Δεν υπάρχουν υπότιτλοι {language} online για αυτόν τον τίτλο.",
  "Track {id}": "Κομμάτι {id}",
  "Audio {n}": "Ήχος {n}",
  "Audio Track": "Κομμάτι ήχου",
  "Audio track": "Κομμάτι ήχου",
  "Sort": "Ταξινόμηση",
  "Default": "Προεπιλογή",
  "A to Z": "Α έως Ω",
  "Z to A": "Ω έως Α",
  "Rating (high to low)": "Βαθμολογία (από υψηλή)",
  "Date added/updated": "Ημερομηνία προσθήκης/ενημέρωσης",
  "Fetching TMDB release dates... {done}/{total}":
      "Λήψη ημερομηνιών κυκλοφορίας από TMDB… {done}/{total}",
  "Added to Favorites": "Προστέθηκε στα Αγαπημένα",
  "Removed from Favorites": "Αφαιρέθηκε από τα Αγαπημένα",
  "No items in this group.": "Δεν υπάρχουν στοιχεία σε αυτή την ομάδα.",
  "Re-checks your M3U playlist URL(s) for new content.":
      "Ελέγχει ξανά τα URL της λίστας M3U για νέο περιεχόμενο.",
  "Set your playlist source in Settings first.":
      "Ορίστε πρώτα την πηγή της λίστας σας στις Ρυθμίσεις.",
  "Continue Watching": "Συνέχεια παρακολούθησης",
  "Search": "Αναζήτηση",
  "Update content": "Ενημέρωση περιεχομένου",
  "Update EPG now": "Ενημέρωση EPG τώρα",
  "Settings": "Ρυθμίσεις",
  "No TV shows found. Pick a category on the left.":
      "Δεν βρέθηκαν σειρές. Επιλέξτε κατηγορία αριστερά.",
  "No channels found.": "Δεν βρέθηκαν κανάλια.",
  "Loading playlist...": "Φόρτωση λίστας…",
  "Failed to load playlist.": "Η φόρτωση της λίστας απέτυχε.",
  "Open Settings": "Άνοιγμα Ρυθμίσεων",
  "{p}% watched": "Παρακολουθήθηκε {p}%",
  "Resume": "Συνέχεια",
  "Play": "Αναπαραγωγή",
  "Restart": "Από την αρχή",
  "Failed to load episodes.": "Η φόρτωση των επεισοδίων απέτυχε.",
  "Your provider has no episodes for this show. If it is also in Movies, play it from there.":
      "Ο πάροχός σας δεν έχει επεισόδια για αυτή τη σειρά. Αν υπάρχει και στις Ταινίες, παίξτε την από εκεί.",
  "No episodes found.": "Δεν βρέθηκαν επεισόδια.",
  "Season {season}": "Σεζόν {season}",
  "Expand catalog": "Επέκταση καταλόγου",
  "Expand collection": "Επέκταση συλλογής",
  "Draw the menus inside the app window":
      "Σχεδίαση των μενού μέσα στο παράθυρο της εφαρμογής",
  "On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.":
      "Ενεργό από προεπιλογή. Απενεργοποιημένο, τα μενού έχουν δικό τους επίπεδο, που κάποιες συσκευές σχεδιάζουν πιο ομαλά, αλλά άλλες δείχνουν τότε μισοσχεδιασμένα καρέ (μαύρο κάτω μέρος με οδοντωτή άκρη) ενώ παίζει κανάλι στον οδηγό ή στην Αρχική. Επανεκκινήστε την εφαρμογή μετά την αλλαγή.",
  "Keep groups open": "Οι ομάδες μένουν ανοιχτές",
  "The TV tab's groups stay open beside the channels after you pick one.":
      "Οι ομάδες της καρτέλας TV μένουν ανοιχτές δίπλα στα κανάλια αφού επιλέξετε μία.",
  "Show channels while moving through groups":
      "Εμφάνιση καναλιών καθώς περνάτε από τις ομάδες",
  "The channels of the group you move onto show right away, without pressing OK.":
      "Τα κανάλια της ομάδας στην οποία φτάνετε εμφανίζονται αμέσως, χωρίς να πατήσετε OK.",
  "Quality on the preview": "Ποιότητα στην προεπισκόπηση",
  "HD, FHD or 4K and the frame rate in a corner of the guide's preview.":
      "HD, FHD ή 4K και ο ρυθμός καρέ σε μια γωνία της προεπισκόπησης του οδηγού.",
  "Keep the side panel open": "Το πλαϊνό πάνελ μένει ανοιχτό",
  "Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.":
      "Το Αριστερά στο πρόγραμμα αναπαραγωγής πλήρους οθόνης ανοίγει το πλαϊνό πάνελ (Τελευταία κανάλια, Οι ομάδες μου, Ζωντανά τώρα). Ενεργό: μένει ανοιχτό αφού επιλέξετε κανάλι. Το Πίσω το κλείνει.",
  "Switch channels while moving in the side panel":
      "Αλλαγή καναλιού καθώς κινείστε στο πλαϊνό πάνελ",
  "The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.":
      "Το κανάλι αλλάζει όταν η επιλογή σταματά πάνω του, χωρίς να πατήσετε OK. Το πλαϊνό πάνελ μένει ανοιχτό.",
  "NFL RedZone button": "Κουμπί NFL RedZone",
  "The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.":
      "Το κουμπί RedZone δίπλα στις Βαθμολογίες, όταν μια λίστα έχει κανάλι NFL RedZone. Αποθηκεύεται για αυτό το προφίλ.",
  "Hide this button": "Απόκρυψη αυτού του κουμπιού",
  "Settings > {tab} brings it back.": "Οι Ρυθμίσεις > {tab} το επαναφέρουν.",
  "Enter a full http(s):// link to an XMLTV file.":
      "Εισαγάγετε πλήρη σύνδεσμο http(s):// προς αρχείο XMLTV.",
  "This guide is already in the list.": "Αυτός ο οδηγός είναι ήδη στη λίστα.",
  "Five extra guides at most.": "Έως πέντε επιπλέον οδηγοί.",
  "Guide added. Updating the guide…":
      "Ο οδηγός προστέθηκε. Ενημέρωση του οδηγού…",
  "Guide removed.": "Ο οδηγός αφαιρέθηκε.",
  "More guides for this playlist": "Περισσότεροι οδηγοί για αυτή τη λίστα",
  "They load after the guide of the playlist, in this order. A channel an earlier guide already fills keeps it, so these only fill the gaps. A channel is filled when the ids in the feed match it, or once you assign it a guide channel.":
      "Φορτώνονται μετά τον οδηγό της λίστας, με αυτή τη σειρά. Ένα κανάλι που ήδη καλύπτει προηγούμενος οδηγός τον κρατά, οπότε αυτοί καλύπτουν μόνο τα κενά. Ένα κανάλι καλύπτεται όταν τα αναγνωριστικά του αρχείου του αντιστοιχούν ή μόλις του αντιστοιχίσετε κανάλι οδηγού.",
  "Another guide (XMLTV) URL": "URL άλλου οδηγού (XMLTV)",
  "Add guide": "Προσθήκη οδηγού",
  "Oldest": "Παλαιότερα",
  "Most popular": "Πιο δημοφιλή",
  "Filter": "Φίλτρο",
  "Catalog": "Κατάλογος",
  "Decade": "Δεκαετία",
  "Clear filters": "Καθαρισμός φίλτρων",
  "Loading every title…": "Φόρτωση όλων των τίτλων…",
  "These titles carry nothing to filter by.":
      "Αυτοί οι τίτλοι δεν έχουν τίποτα για φιλτράρισμα.",
  "Finding years…": "Αναζήτηση ετών…",
  "No titles match these filters.":
      "Κανένας τίτλος δεν ταιριάζει με αυτά τα φίλτρα.",
  "{n}s": "Δεκαετία {n}",
  "Year": "Έτος",
  "All years": "Όλα τα έτη",
  "Browse": "Περιήγηση",
  "Playlist": "Λίστα",
  "Previous": "Προηγούμενο",
  "Next": "Επόμενο",
  "Loading...": "Φόρτωση…",
  "Loading…": "Φόρτωση…",
  "No recently added movies yet": "Δεν υπάρχουν ακόμη πρόσφατες ταινίες",
  "Loading movie categories...": "Φόρτωση κατηγοριών ταινιών…",
  "No recently added shows yet": "Δεν υπάρχουν ακόμη πρόσφατες σειρές",
  "Loading TV show categories...": "Φόρτωση κατηγοριών σειρών…",
  "What's New": "Τι νέο υπάρχει",
  "Switch Profile": "Αλλαγή προφίλ",
  "Restricted": "Περιορισμένο",
  "Search everything...": "Αναζήτηση παντού…",
  "Search everything... (press OK to type)":
      "Αναζήτηση παντού… (πατήστε OK για πληκτρολόγηση)",
  "Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.":
      "Ο πλήρης κατάλογος φορτώνει ακόμη στο παρασκήνιο ({warmCatalogDone}/{warmCatalogTotal} κατηγορίες) — ορισμένα αποτελέσματα μπορεί να μην εμφανίζονται ακόμη.",
  "Search Live TV, Movies & TV Shows":
      "Αναζήτηση σε Ζωντανή TV, Ταινίες και Σειρές",
  "Recent searches": "Πρόσφατες αναζητήσεις",
  "Clear": "Καθαρισμός",
  "Live TV": "Ζωντανή TV",
  "Movies": "Ταινίες",
  "TV Shows": "Σειρές",
  "Nothing found": "Δεν βρέθηκε τίποτα",
  "Sports": "Αθλητικά",
  "this team": "αυτή η ομάδα",
  "My Teams": "Οι ομάδες μου",
  "Last channels": "Τελευταία κανάλια",
  "No other source found for this game.":
      "Δεν βρέθηκε άλλη πηγή για αυτόν τον αγώνα.",
  "◀ ▶ tabs  ·  OK to watch  ·  Back to close":
      "◀ ▶ καρτέλες  ·  OK για προβολή  ·  Πίσω για κλείσιμο",
  "None of your teams play today.":
      "Καμία από τις ομάδες σας δεν παίζει σήμερα.",
  "Follow teams from {tab} > Standings to see them here.":
      "Ακολουθήστε ομάδες από {tab} > Βαθμολογίες για να εμφανίζονται εδώ.",
  "No games from your leagues are live right now.":
      "Κανένα παιχνίδι από τα πρωταθλήματά σας δεν είναι ζωντανά τώρα.",
  "Hold OK on a team to unfollow · on a game to pick the channel":
      "Κρατήστε το OK σε ομάδα για κατάργηση παρακολούθησης · σε παιχνίδι για επιλογή καναλιού",
  "Add team": "Προσθήκη ομάδας",
  "Follow one from Standings": "Ακολουθήστε μία από τις Βαθμολογίες",
  "Could not load": "Δεν φορτώθηκε",
  "Follow your teams to see them here":
      "Ακολουθήστε τις ομάδες σας για να εμφανίζονται εδώ",
  "Follow another team": "Ακολουθήστε άλλη ομάδα",
  "Add team opens Standings: hold OK on a team to follow it.":
      "Η Προσθήκη ομάδας ανοίγει τις Βαθμολογίες: κρατήστε το OK σε μια ομάδα για να την ακολουθήσετε.",
  "This team could not be loaded. Check the connection.":
      "Δεν ήταν δυνατή η φόρτωση της ομάδας. Ελέγξτε τη σύνδεση.",
  "Next 2 weeks": "Επόμενες 2 εβδομάδες",
  "No games in the next two weeks.":
      "Κανένα παιχνίδι τις επόμενες δύο εβδομάδες.",
  "vs": "vs",
  "at": "στην έδρα της",
  "Today {time}": "Σήμερα {time}",
  "Tomorrow {time}": "Αύριο {time}",
  "Last game: {opponent} · Final": "Τελευταίο παιχνίδι: {opponent} · Τελικό",
  "Last game: {result} {mine}-{other} {opponent}":
      "Τελευταίο παιχνίδι: {result} {mine}-{other} {opponent}",
  "LIVE": "ΖΩΝΤΑΝΑ",
  "Looking…": "Αναζήτηση…",
  "TEAM": "ΟΜΑΔΑ",
  "Later today": "Αργότερα σήμερα",
  "Tomorrow": "Αύριο",
  "Not played": "Δεν έγινε",
  "Scheduled": "Προγραμματισμένο",
  "Live now": "Ζωντανά τώρα",
  "Final": "Τελικό",
  "All": "Όλα",
  "Edit leagues": "Επεξεργασία πρωταθλημάτων",
  "Scores hidden": "Σκορ κρυφά",
  "Scores shown": "Σκορ ορατά",
  "Yesterday": "Χθες",
  "Today": "Σήμερα",
  "Day": "Ημέρα",
  'OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games':
      "OK: παρακολούθηση  ·  OK ξανά: πλήρης οθόνη  ·  Κράτημα OK: στατιστικά  ·  ▼ όλοι οι αγώνες",
  'OK again on a game: full screen  ·  ▶❚❚: stop':
      "OK ξανά σε αγώνα: πλήρης οθόνη  ·  ▶❚❚: διακοπή",
  "Standings": "Βαθμολογίες",
  "{name} standings": "Βαθμολογία {name}",
  "{name} championship": "Πρωτάθλημα {name}",
  "No games on this day for your leagues":
      "Κανένα παιχνίδι αυτή τη μέρα στα πρωταθλήματά σας",
  "Try another day, or add leagues with Edit leagues.":
      "Δοκιμάστε άλλη μέρα ή προσθέστε πρωταθλήματα από την Επεξεργασία πρωταθλημάτων.",
  "Live now  {count}": "Ζωντανά τώρα  {count}",
  "Live": "Ζωντανά",
  "Starts in {p}{p2}m": "Ξεκινά σε {p}{p2}λ",
  "Looking for the channel…": "Αναζήτηση καναλιού…",
  "No channel found — OK to pick one": "Δεν βρέθηκε κανάλι — OK για επιλογή",
  "Hold OK to pick or swap the channel":
      "Κρατήστε το OK για επιλογή ή αλλαγή καναλιού",
  "Hold OK: pick the channel  ·  ▶❚❚: watch here":
      "Κρατήστε το OK: επιλογή καναλιού  ·  ▶❚❚: προβολή εδώ",
  "Tap the game again: full screen  ·  Back: stop":
      "Πατήστε ξανά το παιχνίδι: πλήρης οθόνη  ·  Πίσω: διακοπή",
  "Tap: watch here  ·  Hold: pick the channel":
      "Πάτημα: προβολή εδώ  ·  Παρατεταμένο: επιλογή καναλιού",
  "Play here": "Προβολή εδώ",
  "{channel} · plays at the top of {tab}":
      "{channel} · παίζει στην κορυφή του {tab}",
  "▶❚❚: watch this game  ·  Back: playing game":
      "▶❚❚: δείτε αυτό το παιχνίδι  ·  Πίσω: το παιχνίδι που παίζει",
  "OK: full screen  ·  ▶❚❚ or Back: stop":
      "OK: πλήρης οθόνη  ·  ▶❚❚ ή Πίσω: διακοπή",
  "Still looking for channels…": "Αναζήτηση καναλιών ακόμη…",
  "No channel found for this game": "Δεν βρέθηκε κανάλι για αυτό το παιχνίδι",
  "On {matches} channel{s}": "Σε {matches} κανάλια",
  "Pick the channel": "Επιλογή καναλιού",
  "Choose a different channel": "Επιλέξτε άλλο κανάλι",
  "Search your channels — it can be remembered for this game or team":
      "Αναζητήστε στα κανάλια σας — μπορεί να απομνημονευτεί για αυτό το παιχνίδι ή την ομάδα",
  "Forget my pick": "Ξεχάστε την επιλογή μου",
  "Go back to the automatic match": "Επιστροφή στην αυτόματη αντιστοίχιση",
  "Remember this channel?": "Να απομνημονευτεί αυτό το κανάλι;",
  "Just this game": "Μόνο για αυτό το παιχνίδι",
  "Best for channels named after one game":
      "Καλύτερο για κανάλια με όνομα ενός παιχνιδιού",
  "Always for the {shortName}": "Πάντα για {shortName}",
  "Best for a regular channel, like a regional network":
      "Καλύτερο για κανονικό κανάλι, όπως ένα περιφερειακό δίκτυο",
  "Leagues": "Πρωταθλήματα",
  "Save": "Αποθήκευση",
  "Pick the channel for {title}": "Επιλέξτε το κανάλι για {title}",
  "Search channels": "Αναζήτηση καναλιών",
  "No channels match \"{query}\"": "Κανένα κανάλι δεν ταιριάζει με «{query}»",
  "{results}{p} channels": "{results}{p} κανάλια",
  "{group} · Now: {now}": "{group} · Τώρα: {now}",
  "Preseason": "Προετοιμασία",
  "Pick a league above, then hold OK on a team to follow it. Back returns to My Teams.":
      "Επιλέξτε ένα πρωτάθλημα παραπάνω και κρατήστε το OK σε μια ομάδα για να την ακολουθήσετε. Το Πίσω επιστρέφει στις Ομάδες μου.",
  "Standings could not be loaded. Check the connection.":
      "Δεν ήταν δυνατή η φόρτωση των βαθμολογιών. Ελέγξτε τη σύνδεση.",
  "switch conference": "αλλαγή περιφέρειας",
  "switch table": "αλλαγή πίνακα",
  "Hold OK on a team to follow it (My Teams)":
      "Κρατήστε το OK σε μια ομάδα για να την ακολουθήσετε (Οι ομάδες μου)",
  "Your pick": "Η επιλογή σας",
  "Found by its name": "Βρέθηκε από το όνομα",
  "Found in the guide": "Βρέθηκε στον οδηγό",
  "Team's channel, no guide listing":
      "Κανάλι της ομάδας, χωρίς καταχώριση στον οδηγό",
  "Broadcaster, no guide listing":
      "Κανάλι μετάδοσης, χωρίς καταχώριση στον οδηγό",
  "Only on a hidden channel": "Μόνο σε κρυφό κανάλι",
  "Not in your guide yet": "Δεν είναι ακόμα στον οδηγό σου",
  "On a hidden channel — OK to pick one":
      "Σε κρυφό κανάλι — OK για να διαλέξεις ένα",
  "Not in your guide yet — OK to pick one":
      "Δεν είναι ακόμα στον οδηγό σου — OK για να διαλέξεις ένα",
  "Only found on {channel}, which is hidden in your lists.":
      "Βρέθηκε μόνο στο {channel}, που είναι κρυφό στις λίστες σου.",
  "Your guide doesn't cover this game's time yet. Update the guide closer to the game.":
      "Ο οδηγός σου δεν καλύπτει ακόμα την ώρα αυτού του αγώνα. Ενημέρωσε τον οδηγό πιο κοντά στον αγώνα.",
  "No channel name or guide listing names this game.":
      "Κανένα όνομα καναλιού ή πρόγραμμα του οδηγού δεν αναφέρει αυτόν τον αγώνα.",
  "Some scores could not be loaded. Check the connection.":
      "Ορισμένα σκορ δεν φορτώθηκαν. Ελέγξτε τη σύνδεση.",
  "Unfollow": "Κατάργηση παρακολούθησης",
  "Follow": "Παρακολούθηση",
  "Remove from My Teams": "Αφαίρεση από τις Ομάδες μου",
  "Add to My Teams — their games show first in {tab}":
      "Προσθήκη στις Ομάδες μου — τα παιχνίδια τους εμφανίζονται πρώτα στο {tab}",
  "W": "Ν",
  "L": "Η",
  "D": "Ι",
  "T": "Ι",
  "GP": "ΑΓ",
  "GD": "ΔΤ",
  "PTS": "ΒΑΘ",
  "OTL": "ΗΠ",
  "DIFF": "ΔΙΑΦ",
  "STRK": "ΣΕΡΙ",
  "L10": "Τ10",
  "REC": "ΡΕΚ",
  "PF": "ΥΠ",
  "PA": "ΚΑΤ",
  "HOME": "ΕΝΤΟΣ",
  "AWAY": "ΕΚΤΟΣ",
  "PCT": "%",
  "GB": "ΠΙΣΩ",
  "TV": "TV",
  "Favorites": "Αγαπημένα",
  "Favourites": "Αγαπημένα",
  "Remove from Favourites": "Αφαίρεση από τα Αγαπημένα",
  "Add to Favourites": "Προσθήκη στα Αγαπημένα",
  "Cancel Hide": "Ακύρωση απόκρυψης",
  "Hide Group": "Απόκρυψη ομάδας",
  "Move Up / Down": "Μετακίνηση πάνω / κάτω",
  "Show": "Εμφάνιση",
  "Hide": "Απόκρυψη",
  "Hidden here · {n} groups": "Κρυμμένες εδώ · {n} ομάδες",
  "At least one playlist stays shown.": "Τουλάχιστον μία λίστα μένει ορατή.",
  "{name} hidden in {tab}": "Η {name} κρύφτηκε στο {tab}",
  "{name} shown in {tab}": "Η {name} εμφανίζεται στο {tab}",
  "Playlists": "Λίστες",
  "Jump to playlist": "Μετάβαση σε λίστα",
  "{n} groups": "{n} ομάδες",
  "Background video": "Βίντεο στο παρασκήνιο",
  "Mute": "Σίγαση",
  "Unmute": "Κατάργηση σίγασης",
  "Show under Other": "Εμφάνιση στο Άλλο",
  "On: this source only appears behind the Other genre filter (Movies and TV Shows). Off: in the main rows. Press Refresh in Media Hub after changing this.":
      "Ενεργό: αυτή η πηγή εμφανίζεται μόνο πίσω από το φίλτρο είδους Άλλο (Ταινίες και Σειρές). Ανενεργό: στις κύριες σειρές. Πατήστε Ανανέωση στο Media Hub μετά την αλλαγή.",
  "Use the Other filter in Media Hub > Movies / TV Shows > Genre to see this source.":
      "Χρησιμοποιήστε το φίλτρο Άλλο στο Media Hub > Ταινίες / Σειρές > Είδος για να δείτε αυτή την πηγή.",
  "Back to main": "Επιστροφή στα κύρια",
  "Compatibility video": "Συμβατό βίντεο",
  "Turn this on if the picture shows twice, in the wrong size or as coloured stripes (older Fire TV sticks). Applies from the next channel. On by default on Android 7 and older.":
      "Ενεργοποιήστε το αν η εικόνα εμφανίζεται διπλή, σε λάθος μέγεθος ή με χρωματιστές ρίγες (παλαιότερα Fire TV stick). Ισχύει από το επόμενο κανάλι. Ενεργό από προεπιλογή σε Android 7 και παλαιότερα.",
  "Hide the live picture behind other pages":
      "Απόκρυψη της ζωντανής εικόνας πίσω από άλλες σελίδες",
  "A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device's software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.":
      "Ένα ζωντανό κανάλι συνεχίζει να παίζει πίσω από {tab}, Ρυθμίσεις και Αναζήτηση. Ορισμένα Fire TV stick συνεχίζουν να δείχνουν την εικόνα του πάνω από αυτές τις σελίδες. Ενεργοποιήστε το αν συμβαίνει αυτό: ο ήχος συνεχίζει, μόνο η εικόνα κρύβεται μέχρι να επιστρέψετε. Η ενημέρωση του λογισμικού της συσκευής (Fire TV: Ρυθμίσεις > My Fire TV > About > Check for Updates) μπορεί επίσης να το διορθώσει.",
  "Go to row": "Μετάβαση σε σειρά",
  "Typing a server address and password with a remote is painful. Scan this code with your phone camera and sign in there — the details appear here for you to check and connect.":
      "Η πληκτρολόγηση διεύθυνσης διακομιστή και κωδικού με τηλεχειριστήριο είναι κουραστική. Σαρώστε αυτόν τον κωδικό με την κάμερα του κινητού σας και συνδεθείτε εκεί — τα στοιχεία εμφανίζονται εδώ για έλεγχο και σύνδεση.",
  "Check the details here, then press Connect.":
      "Ελέγξτε τα στοιχεία εδώ και πατήστε Σύνδεση.",
  "{n} other catalogs": "{n} άλλοι κατάλογοι",
  "Use the Other filter in Media Hub > Movies > Genre to see this content.":
      "Χρησιμοποιήστε το φίλτρο Άλλο στο Media Hub > Ταινίες > Είδος για να δείτε αυτό το περιεχόμενο.",
  "Backup & restore": "Αντίγραφα ασφαλείας και επαναφορά",
  "Save everything to a file on this device":
      "Αποθήκευση όλων σε αρχείο σε αυτή τη συσκευή",
  "Back up now": "Αντίγραφο ασφαλείας τώρα",
  "Playlists, favourites, profiles, progress and settings, saved to {path}":
      "Λίστες, αγαπημένα, προφίλ, πρόοδος και ρυθμίσεις, αποθηκευμένα στο {path}",
  "Automatic backup": "Αυτόματο αντίγραφο ασφαλείας",
  "When VesperTV starts. Keeps the last {n}.":
      "Όταν ξεκινά το VesperTV. Κρατά τα τελευταία {n}.",
  "How often": "Πόσο συχνά",
  "Every day": "Κάθε μέρα",
  "Every 3 days": "Κάθε 3 μέρες",
  "Every week": "Κάθε εβδομάδα",
  "Every 2 weeks": "Κάθε 2 εβδομάδες",
  "Every month": "Κάθε μήνα",
  "Restore from a file": "Επαναφορά από αρχείο",
  "Pick a backup file, e.g. after reinstalling VesperTV":
      "Επιλέξτε ένα αρχείο αντιγράφου, π.χ. μετά από επανεγκατάσταση του VesperTV",
  "Backups": "Αντίγραφα ασφαλείας",
  "No backups yet.": "Δεν υπάρχουν ακόμη αντίγραφα.",
  "Backups include your playlist logins. Keep the files private.":
      "Τα αντίγραφα περιέχουν τα στοιχεία σύνδεσης των λιστών σας. Κρατήστε τα αρχεία ιδιωτικά.",
  "Manual": "Χειροκίνητο",
  "Restore this backup": "Επαναφορά αυτού του αντιγράφου",
  "Restore": "Επαναφορά",
  "Restore backup?": "Επαναφορά αντιγράφου;",
  "Everything on this device (playlists, favourites, profiles, settings) is replaced by the backup from {from}. Your current setup is saved as an automatic backup first. VesperTV closes afterwards.":
      "Όλα σε αυτή τη συσκευή (λίστες, αγαπημένα, προφίλ, ρυθμίσεις) αντικαθίστανται από το αντίγραφο της {from}. Η τρέχουσα ρύθμιση αποθηκεύεται πρώτα ως αυτόματο αντίγραφο. Το VesperTV κλείνει μετά.",
  "the chosen file": "το επιλεγμένο αρχείο",
  "Backup restored": "Το αντίγραφο επαναφέρθηκε",
  "Backup saved to {path}": "Το αντίγραφο αποθηκεύτηκε στο {path}",
  "Backup failed: {error}": "Το αντίγραφο ασφαλείας απέτυχε: {error}",
  "VesperTV needs storage access to save backups.":
      "Το VesperTV χρειάζεται πρόσβαση στον αποθηκευτικό χώρο για να αποθηκεύει αντίγραφα.",
  "Couldn't read the backup folder: {error}":
      "Δεν ήταν δυνατή η ανάγνωση του φακέλου αντιγράφων: {error}",
  "Couldn't read this backup: {error}":
      "Δεν ήταν δυνατή η ανάγνωση αυτού του αντιγράφου: {error}",
  "Couldn't delete this backup.":
      "Δεν ήταν δυνατή η διαγραφή αυτού του αντιγράφου.",
  "This device has no file picker. Copy the backup into {path} on this device instead.":
      "Αυτή η συσκευή δεν έχει επιλογέα αρχείων. Αντιγράψτε το αντίγραφο στο {path} αυτής της συσκευής.",
  "This file is not a VesperTV backup.":
      "Αυτό το αρχείο δεν είναι αντίγραφο ασφαλείας του VesperTV.",
  "Up / Down moves {name}. OK when done.":
      "Πάνω / Κάτω μετακινεί το {name}. OK όταν τελειώσετε.",
  "Mix playlists in Favourites": "Ανάμειξη λιστών στα Αγαπημένα",
  "Mix playlists in groups": "Ανάμειξη λιστών στις ομάδες",
  "The TV tab's groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.":
      "Οι ομάδες της καρτέλας TV από όλες τις λίστες σε μία λίστα που ταξινομείτε ελεύθερα (Μετακίνηση πάνω / κάτω, Ταξινόμηση ομάδων), αντί για ένα μπλοκ ανά λίστα. Κάθε προφίλ έχει τη δική του.",
  "All playlists": "Όλες οι λίστες",
  "TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.":
      "Αγαπημένα TV, Ταινιών και Σειρών από κάθε λίστα σε μία λίστα Α-Ω, αντί για μία λίστα ανά λίστα.",
  "Move to Top": "Μετακίνηση στην κορυφή",
  "Unhide this channel": "Επανεμφάνιση αυτού του καναλιού",
  "Hide this channel": "Απόκρυψη αυτού του καναλιού",
  "Double": "Διπλό",
  "for groups": "για ομάδες",
  "Exit": "Έξοδος",
  "Exit {appName}?": "Έξοδος από το {appName};",
  "Are you sure you want to exit {appName}?":
      "Θέλετε σίγουρα να βγείτε από το {appName};",
  "Stay": "Παραμονή",
  "History": "Ιστορικό",
  "No channels watched yet.": "Δεν έχετε δει ακόμη κανάλια.",
  "Update Content": "Ενημέρωση περιεχομένου",
  "Minimize": "Ελαχιστοποίηση",
  "Close": "Κλείσιμο",
  "Exit {appName}": "Έξοδος από το {appName}",
  "Long-press a group elsewhere to favorite the whole thing.":
      "Κρατήστε πατημένη μια ομάδα αλλού για να την προσθέσετε ολόκληρη στα αγαπημένα.",
  "Nothing playing": "Δεν παίζει τίποτα",
  "Click to resume": "Κλικ για συνέχεια",
  "Filter channels in this group...": "Φιλτράρισμα καναλιών σε αυτή την ομάδα…",
  "Close filter": "Κλείσιμο φίλτρου",
  "Hidden — find it again in Settings > Playlist Manager > Hidden Channels":
      "Κρυμμένο — θα το βρείτε ξανά στις Ρυθμίσεις > Διαχείριση λιστών > Κρυμμένα κανάλια",
  "Unhidden": "Επανεμφανίστηκε",
  "No favorited movies or TV shows yet.\nHold Select on a poster to add one.":
      "Δεν υπάρχουν ακόμη αγαπημένες ταινίες ή σειρές.\nΚρατήστε το OK σε μια αφίσα για να προσθέσετε.",
  "No favorited movies yet.": "Δεν υπάρχουν ακόμη αγαπημένες ταινίες.",
  "No favorited TV shows yet.": "Δεν υπάρχουν ακόμη αγαπημένες σειρές.",
  "No favorite channels yet — press Down while watching one to add it.":
      "Δεν υπάρχουν ακόμη αγαπημένα κανάλια — πατήστε Κάτω ενώ βλέπετε ένα για να το προσθέσετε.",
  "Updating…": "Ενημέρωση…",
  "No program data": "Χωρίς δεδομένα προγράμματος",
  "No program data available": "Δεν υπάρχουν δεδομένα προγράμματος",
  "Next: {title} ({p})": "Επόμενο: {title} ({p})",
  "Focus a program to see details": "Επιλέξτε ένα πρόγραμμα για λεπτομέρειες",
  "Space": "Κενό",
  "Loading EPG…": "Φόρτωση EPG…",
  "Hey beautiful Human,": "Γεια σου, όμορφε άνθρωπε,",
  "Hey beautiful Human": "Γεια σου, όμορφε άνθρωπε",
  "Welcome to VesperTV": "Καλώς ήρθατε στο VesperTV",
  "Add your first playlist?": "Να προσθέσετε την πρώτη σας λίστα;",
  "Add a playlist to kick things off, or skip for now if you just want to browse and discover the app without content.":
      "Προσθέστε μια λίστα για να ξεκινήσετε ή παραλείψτε το αν θέλετε απλώς να εξερευνήσετε την εφαρμογή χωρίς περιεχόμενο.",
  "Add Playlist": "Προσθήκη λίστας",
  "Paste some text first.": "Επικολλήστε πρώτα κάποιο κείμενο.",
  "Couldn't find anything usable in that text.":
      "Δεν βρέθηκε κάτι χρήσιμο σε αυτό το κείμενο.",
  "Received from your phone — check the details, then press Add Playlist.":
      "Ελήφθη από το κινητό σας — ελέγξτε τα στοιχεία και πατήστε Προσθήκη λίστας.",
  "Scan the code with your phone and send the form first.":
      "Σαρώστε πρώτα τον κωδικό με το κινητό σας και στείλτε τη φόρμα.",
  "Playlist name is required.": "Απαιτείται όνομα λίστας.",
  "Server, username, and password are all required.":
      "Απαιτούνται διακομιστής, όνομα χρήστη και κωδικός.",
  "M3U playlist URL is required.": "Απαιτείται URL λίστας M3U.",
  "Playlist updated.": "Η λίστα ενημερώθηκε.",
  "Playlist added.": "Η λίστα προστέθηκε.",
  "Download content": "Λήψη περιεχομένου",
  "This provider has a large catalog. Download everything in the background, or choose which groups to include first?":
      "Αυτός ο πάροχος έχει μεγάλο κατάλογο. Λήψη όλων στο παρασκήνιο ή επιλογή των ομάδων πρώτα;",
  "Choose Groups First": "Επιλογή ομάδων πρώτα",
  "Download All": "Λήψη όλων",
  "Edit Playlist": "Επεξεργασία λίστας",
  "Playlist source": "Πηγή λίστας",
  "M3U URL": "URL M3U",
  "Xtream Codes": "Xtream Codes",
  "Smart Add": "Έξυπνη προσθήκη",
  "From phone": "Από το κινητό",
  "Playlist name": "Όνομα λίστας",
  "Name": "Όνομα",
  "e.g. My Provider, or 8kStrong": "π.χ. Ο πάροχός μου ή 8kStrong",
  "M3U Playlist URL": "URL λίστας M3U",
  "EPG (XMLTV) URL": "URL EPG (XMLTV)",
  "Paste the message your provider sent you — we'll pull out the server, username, and password.":
      "Επικολλήστε το μήνυμα που σας έστειλε ο πάροχος — θα βρούμε τον διακομιστή, το όνομα χρήστη και τον κωδικό.",
  "Paste provider message": "Επικόλληση μηνύματος παρόχου",
  "Parse": "Ανάλυση",
  "Confirm the server": "Επιβεβαίωση διακομιστή",
  "No server URL found in that text — enter it below.":
      "Δεν βρέθηκε URL διακομιστή σε αυτό το κείμενο — εισαγάγετέ το παρακάτω.",
  "Server URL (e.g. http://host:port)":
      "URL διακομιστή (π.χ. http://host:port)",
  "Username": "Όνομα χρήστη",
  "Password": "Κωδικός",
  "Custom EPG (XMLTV) URL — optional":
      "Προσαρμοσμένο URL EPG (XMLTV) — προαιρετικό",
  "Leave blank to use the panel's own xmltv.php. Set this if your provider's EPG is empty or unreliable (e.g. a third-party feed like EPGgenius) — it only fills in a channel if that feed's ids match this panel's.":
      "Αφήστε το κενό για να χρησιμοποιηθεί το xmltv.php του πάνελ. Ορίστε το αν το EPG του παρόχου είναι κενό ή αναξιόπιστο (π.χ. τρίτη πηγή όπως το EPGgenius) — συμπληρώνει ένα κανάλι μόνο αν τα αναγνωριστικά της πηγής ταιριάζουν με αυτά του πάνελ.",
  "Paste different text": "Επικόλληση άλλου κειμένου",
  "Status": "Κατάσταση",
  "Failed to add playlist: {p}": "Η προσθήκη της λίστας απέτυχε: {p}",
  "Save Changes": "Αποθήκευση αλλαγών",
  "Fill in the form on the left, then press {p} above.":
      "Συμπληρώστε τη φόρμα αριστερά και πατήστε {p} παραπάνω.",
  "Unexpected Xtream API response": "Μη αναμενόμενη απάντηση Xtream API",
  "Invalid Xtream username/password": "Λάθος όνομα χρήστη/κωδικός Xtream",
  "Xtream account is not active (status: {status})":
      "Ο λογαριασμός Xtream δεν είναι ενεργός (κατάσταση: {status})",
  "Code expired": "Ο κωδικός έληξε",
  "Add from your phone": "Προσθήκη από το κινητό σας",
  "Typing a long password with a remote is painful. Scan this code with your phone camera and fill in the form there — it appears here for you to check and add.":
      "Η πληκτρολόγηση ενός μεγάλου κωδικού με τηλεχειριστήριο είναι κουραστική. Σαρώστε αυτόν τον κωδικό με την κάμερα του κινητού σας και συμπληρώστε τη φόρμα εκεί — εμφανίζεται εδώ για έλεγχο και προσθήκη.",
  "Scan with your phone (mobile data is fine).":
      "Σαρώστε με το κινητό σας (τα δεδομένα κινητής αρκούν).",
  "Connect your phone to the same Wi-Fi as this TV, then scan.":
      "Συνδέστε το κινητό σας στο ίδιο Wi-Fi με αυτή την τηλεόραση και σαρώστε.",
  "Fill in the form and tap Send to TV.":
      "Συμπληρώστε τη φόρμα και πατήστε Αποστολή στην TV.",
  "Check the details here, then press Add Playlist.":
      "Ελέγξτε τα στοιχεία εδώ και πατήστε Προσθήκη λίστας.",
  "Waiting for your phone…": "Αναμονή για το κινητό σας…",
  "Or open on the phone:": "Ή ανοίξτε στο κινητό:",
  "Your details are encrypted on the phone; the relay only passes along scrambled data and deletes it.":
      "Τα στοιχεία σας κρυπτογραφούνται στο κινητό· ο αναμεταδότης περνά μόνο κρυπτογραφημένα δεδομένα και τα διαγράφει.",
  "New code": "Νέος κωδικός",
  "Phone on this Wi-Fi? Use the Wi-Fi code":
      "Κινητό σε αυτό το Wi-Fi; Χρησιμοποιήστε τον κωδικό Wi-Fi",
  "Phone not on this Wi-Fi? Use the other code":
      "Κινητό εκτός αυτού του Wi-Fi; Χρησιμοποιήστε τον άλλο κωδικό",
  "Add and enable a second playlist first — a link connects a channel on one playlist to its equivalent on another.":
      "Προσθέστε και ενεργοποιήστε πρώτα μια δεύτερη λίστα — μια σύνδεση συνδέει ένα κανάλι μιας λίστας με το αντίστοιχό του σε άλλη.",
  "Auto-Pair Channels": "Αυτόματη αντιστοίχιση καναλιών",
  "Unpair Channels": "Κατάργηση αντιστοίχισης καναλιών",
  "Reviewing {reviewFilter} auto-paired channel{s} — type to search all instead":
      "Έλεγχος {reviewFilter} αυτόματα αντιστοιχισμένων καναλιών — πληκτρολογήστε για αναζήτηση σε όλα",
  "Search your channels": "Αναζήτηση στα κανάλια σας",
  "Not linked": "Χωρίς σύνδεση",
  "Linked channel no longer available":
      "Το συνδεδεμένο κανάλι δεν είναι πλέον διαθέσιμο",
  "Linked to {p}: {name}": "Συνδεδεμένο με {p}: {name}",
  "Clear link": "Κατάργηση σύνδεσης",
  "Link \"{name}\"": "Σύνδεση «{name}»",
  "Search other playlists' channels": "Αναζήτηση στα κανάλια άλλων λιστών",
  "No matches.": "Καμία αντιστοιχία.",
  "No EPG feed has been loaded yet this session — run \"Update EPG Now\" first so there's a channel directory to match against.":
      "Δεν έχει φορτωθεί ακόμη πηγή EPG σε αυτή τη συνεδρία — εκτελέστε πρώτα «Ενημέρωση EPG τώρα» ώστε να υπάρχει κατάλογος καναλιών για αντιστοίχιση.",
  "No EPG feed has been loaded yet this session — run \"Update EPG Now\" above first so there's a channel directory to search.":
      "Δεν έχει φορτωθεί ακόμη πηγή EPG σε αυτή τη συνεδρία — εκτελέστε πρώτα «Ενημέρωση EPG τώρα» παραπάνω ώστε να υπάρχει κατάλογος καναλιών για αναζήτηση.",
  "Assigned: {p}": "Ανατέθηκε: {p}",
  "Matched automatically": "Αντιστοιχίστηκε αυτόματα",
  "Clear assignment": "Κατάργηση ανάθεσης",
  "Assign \"{channelName}\"": "Ανάθεση «{channelName}»",
  "Search the EPG feed's channels": "Αναζήτηση στα κανάλια της πηγής EPG",
  "No EPG feed has been loaded yet this app session — go back and run \"Update EPG Now\" first.":
      "Δεν έχει φορτωθεί ακόμη πηγή EPG σε αυτή τη συνεδρία — επιστρέψτε και εκτελέστε πρώτα «Ενημέρωση EPG τώρα».",
  "Now: {title}": "Τώρα: {title}",
  "No current program data": "Χωρίς δεδομένα τρέχοντος προγράμματος",
  "Channels are pairing, please wait…":
      "Γίνεται αντιστοίχιση καναλιών, περιμένετε…",
  "No new matches found — anything still unmatched needs a manual pick.":
      "Δεν βρέθηκαν νέες αντιστοιχίες — όσα μένουν χρειάζονται χειροκίνητη επιλογή.",
  "Paired {paired} channel{s} automatically.":
      "Αντιστοιχίστηκαν αυτόματα {paired} κανάλια.",
  "Review": "Έλεγχος",
  "Continue": "Συνέχεια",
  "Nothing was auto-paired — there's nothing to undo.":
      "Δεν έγινε καμία αυτόματη αντιστοίχιση — δεν υπάρχει κάτι να αναιρεθεί.",
  "Undo {autoPairedCount} automatic pairing{s}? Anything you've set by hand is kept.":
      "Αναίρεση {autoPairedCount} αυτόματων αντιστοιχίσεων; Ό,τι ορίσατε χειροκίνητα διατηρείται.",
  "Unpair": "Κατάργηση αντιστοίχισης",
  "Couldn't open the download link.":
      "Δεν ήταν δυνατό το άνοιγμα του συνδέσμου λήψης.",
  "Allow installing updates": "Να επιτρέπεται η εγκατάσταση ενημερώσεων",
  "Android needs one-time permission for VesperTV to install an update it downloaded. The next screen is Android's own settings — turn the toggle on, then come back here and press Install again.":
      "Το Android χρειάζεται εφάπαξ άδεια ώστε το VesperTV να εγκαταστήσει μια ενημέρωση που κατέβασε. Η επόμενη οθόνη είναι οι ρυθμίσεις του Android — ενεργοποιήστε τον διακόπτη, επιστρέψτε εδώ και πατήστε ξανά Εγκατάσταση.",
  "Check for Updates": "Έλεγχος για ενημερώσεις",
  "Current version: —": "Τρέχουσα έκδοση: —",
  "Current version: {currentVersion}": "Τρέχουσα έκδοση: {currentVersion}",
  "Checking...": "Έλεγχος…",
  "You're on the latest version.": "Έχετε την τελευταία έκδοση.",
  "Check Again": "Έλεγχος ξανά",
  "Version {version} is available": "Η έκδοση {version} είναι διαθέσιμη",
  "Open Download Page": "Άνοιγμα σελίδας λήψης",
  "Opens in your browser — unzip the download and run VesperTV.exe to update, replacing the old folder.":
      "Ανοίγει στον browser — αποσυμπιέστε τη λήψη και εκτελέστε το VesperTV.exe για ενημέρωση, αντικαθιστώντας τον παλιό φάκελο.",
  "Opens in your browser — open the downloaded file and drag VesperTV into Applications, replacing the old one.":
      "Ανοίγει στον browser — ανοίξτε το αρχείο που κατεβάσατε και σύρετε το VesperTV στις Εφαρμογές, αντικαθιστώντας την παλιά έκδοση.",
  "Download & Install": "Λήψη και εγκατάσταση",
  "Downloading update... {p}%": "Λήψη ενημέρωσης… {p}%",
  "Download complete.": "Η λήψη ολοκληρώθηκε.",
  "Install": "Εγκατάσταση",
  "Android will ask you to confirm the install — that's normal, not every app can skip it.":
      "Το Android θα ζητήσει επιβεβαίωση της εγκατάστασης — είναι φυσιολογικό, δεν μπορούν όλες οι εφαρμογές να το παραλείψουν.",
  "Something went wrong: {p}": "Κάτι πήγε στραβά: {p}",
  "unknown error": "άγνωστο σφάλμα",
  "Try Again": "Ξανά",
  "GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minute.":
      "Το GitHub περιορίζει προσωρινά τους ελέγχους ενημερώσεων από αυτό το δίκτυο — δοκιμάστε ξανά σε περίπου {n} λεπτό.",
  "GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minutes.":
      "Το GitHub περιορίζει προσωρινά τους ελέγχους ενημερώσεων από αυτό το δίκτυο — δοκιμάστε ξανά σε περίπου {n} λεπτά.",
  "GitHub is temporarily rate-limiting update checks from this network — try again shortly.":
      "Το GitHub περιορίζει προσωρινά τους ελέγχους ενημερώσεων από αυτό το δίκτυο — δοκιμάστε ξανά σε λίγο.",
  "No EPG URL set yet — add a playlist first.":
      "Δεν έχει οριστεί ακόμη URL EPG — προσθέστε πρώτα μια λίστα.",
  "Cache cleared.": "Η προσωρινή μνήμη καθαρίστηκε.",
  "EPG": "EPG",
  "General": "Γενικά",
  "EPG Matching": "Αντιστοίχιση EPG",
  "Channel Pairing": "Αντιστοίχιση καναλιών",
  "Auto-refresh interval": "Διάστημα αυτόματης ανανέωσης",
  "{p} hours": "{p} ώρες",
  "EPG never updated": "Το EPG δεν έχει ενημερωθεί ποτέ",
  "EPG last updated: {p}": "Τελευταία ενημέρωση EPG: {p}",
  "Update EPG Now": "Ενημέρωση EPG τώρα",
  "Clear Cache": "Καθαρισμός προσωρινής μνήμης",
  "Clears the cached EPG and catalog data — playlist source, favorites, and group visibility are kept.":
      "Καθαρίζει τα αποθηκευμένα δεδομένα EPG και καταλόγου — η πηγή της λίστας, τα αγαπημένα και η ορατότητα ομάδων διατηρούνται.",
  "Fixes a channel with no program data by manually assigning it to an entry in the loaded EPG feed — useful when a provider's own id doesn't match a third-party source.":
      "Διορθώνει ένα κανάλι χωρίς δεδομένα προγράμματος αναθέτοντάς το χειροκίνητα σε μια εγγραφή της φορτωμένης πηγής EPG — χρήσιμο όταν το αναγνωριστικό του παρόχου δεν ταιριάζει με τρίτη πηγή.",
  "Links a channel on one playlist to its equivalent on another. If a live channel fails to load, or you switch to it yourself from the player, playback can fall back to the paired channel on the other playlist instead.":
      "Συνδέει ένα κανάλι μιας λίστας με το αντίστοιχό του σε άλλη. Αν ένα ζωντανό κανάλι δεν φορτώσει ή αλλάξετε σε αυτό από τον player, η αναπαραγωγή μπορεί να περάσει στο αντιστοιχισμένο κανάλι της άλλης λίστας.",
  "Clear search & channel history?":
      "Καθαρισμός ιστορικού αναζήτησης και καναλιών;",
  "Removes your recent searches and the History list of live channels.":
      "Αφαιρεί τις πρόσφατες αναζητήσεις και τη λίστα Ιστορικού των ζωντανών καναλιών.",
  "Search and channel history cleared.":
      "Το ιστορικό αναζήτησης και καναλιών καθαρίστηκε.",
  "Clear Movies & TV Shows history?":
      "Καθαρισμός ιστορικού Ταινιών και Σειρών;",
  "Removes Continue Watching and the saved progress of every movie and episode.":
      "Αφαιρεί τη Συνέχεια παρακολούθησης και την αποθηκευμένη πρόοδο κάθε ταινίας και επεισοδίου.",
  "Movies & TV Shows history cleared.":
      "Το ιστορικό Ταινιών και Σειρών καθαρίστηκε.",
  "Language": "Γλώσσα",
  "Follows the device language": "Ακολουθεί τη γλώσσα της συσκευής",
  "Automatic": "Αυτόματα",
  "Startup": "Εκκίνηση",
  "Resume last channel in full screen":
      "Συνέχεια τελευταίου καναλιού σε πλήρη οθόνη",
  "Opens the last live channel full screen after the splash.":
      "Ανοίγει το τελευταίο ζωντανό κανάλι σε πλήρη οθόνη μετά την οθόνη εκκίνησης.",
  "Resume last channel with the guide open":
      "Συνέχεια τελευταίου καναλιού με ανοιχτό τον οδηγό",
  "Plays the last live channel in the small preview, with the channel list.":
      "Παίζει το τελευταίο ζωντανό κανάλι στη μικρή προεπισκόπηση, με τη λίστα καναλιών.",
  "Both off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Και τα δύο ανενεργά: τίποτα δεν παίζει στην εκκίνηση (αντί γι' αυτό, υπενθύμιση «Κρατήστε > για συνέχεια»).",
  "Tabs": "Καρτέλες",
  "Hide Movies and TV Shows": "Απόκρυψη Ταινιών και Σειρών",
  "Removes both tabs and their search results, e.g. if you watch movies and shows elsewhere.":
      "Αφαιρεί και τις δύο καρτέλες και τα αποτελέσματα αναζήτησής τους, π.χ. αν βλέπετε ταινίες και σειρές αλλού.",
  "Favorite channels are in the TV tab, under Favourites.":
      "Τα αγαπημένα κανάλια βρίσκονται στην καρτέλα TV, στα Αγαπημένα.",
  "Show the Multiview tip": "Εμφάνιση της συμβουλής Multiview",
  "The connections reminder shown when opening Multiview.":
      "Η υπενθύμιση για τις συνδέσεις που εμφανίζεται όταν ανοίγει το Multiview.",
  "Resume reminder": "Υπενθύμιση συνέχειας",
  "Show the \"Hold > to resume\" reminder":
      "Εμφάνιση της υπενθύμισης «Κρατήστε > για συνέχεια»",
  "The pill at the bottom while a channel plays in the background. Off: hidden.":
      "Η ένδειξη στο κάτω μέρος όσο ένα κανάλι παίζει στο παρασκήνιο. Ανενεργό: κρυφή.",
  "The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.":
      "Η ένδειξη στο κάτω μέρος όσο ένα κανάλι παίζει στο παρασκήνιο. Ανενεργό: κρυφή — κρατώντας το Δεξιά γίνεται ακόμη συνέχεια.",
  "Clear search & channel history":
      "Καθαρισμός ιστορικού αναζήτησης και καναλιών",
  "Recent searches and the live channel History":
      "Πρόσφατες αναζητήσεις και Ιστορικό ζωντανών καναλιών",
  "Clear Movies & TV Shows history": "Καθαρισμός ιστορικού Ταινιών και Σειρών",
  "Continue Watching and saved progress":
      "Συνέχεια παρακολούθησης και αποθηκευμένη πρόοδος",
  "Leave group selection?": "Έξοδος από την επιλογή ομάδων;",
  "Your show/hide choices are saved, and anything still visible will start downloading — same as pressing Done.":
      "Οι επιλογές εμφάνισης/απόκρυψης αποθηκεύονται και ό,τι μένει ορατό ξεκινά να κατεβαίνει — όπως με το Τέλος.",
  "Leave": "Έξοδος",
  "Save playlist?": "Αποθήκευση λίστας;",
  "Your playlist will be saved with the selected groups. You can always add or remove groups later in Settings > Group Management.":
      "Η λίστα θα αποθηκευτεί με τις επιλεγμένες ομάδες. Μπορείτε πάντα να προσθέσετε ή να αφαιρέσετε ομάδες αργότερα στις Ρυθμίσεις > Διαχείριση ομάδων.",
  "Confirm": "Επιβεβαίωση",
  "Group Management": "Διαχείριση ομάδων",
  "Done": "Τέλος",
  "If you are done selecting your groups, press Confirm below.\n\nIf you are not done yet, press Left to go back to your categories.":
      "Αν τελειώσατε την επιλογή ομάδων, πατήστε Επιβεβαίωση παρακάτω.\n\nΑν όχι ακόμη, πατήστε Αριστερά για να επιστρέψετε στις κατηγορίες.",
  "No categories yet — load a playlist first.":
      "Δεν υπάρχουν ακόμη κατηγορίες — φορτώστε πρώτα μια λίστα.",
  'Search groups': 'Αναζήτηση ομάδων',
  "Countries": "Χώρες",
  "Countries and prefixes": "Χώρες και προθέματα",
  "{count} hidden": "{count} κρυφές",
  "Shown groups": "Εμφανείς ομάδες",
  "Hidden groups": "Κρυφές ομάδες",
  "No groups here.": "Δεν υπάρχουν ομάδες εδώ.",
  "Hide every group": "Απόκρυψη όλων των ομάδων",
  "Then select the countries to keep.":
      "Μετά επιλέξτε τις χώρες που θα κρατήσετε.",
  "All hidden. Select the countries to keep.":
      "Όλα κρυφά. Επιλέξτε τις χώρες που θα κρατήσετε.",
  "Found at the start of the group names. Select one to show or hide all its groups at once.":
      "Βρέθηκαν στην αρχή των ονομάτων των ομάδων. Επιλέξτε μία για να εμφανίσετε ή να κρύψετε όλες τις ομάδες της μαζί.",
  "1 group": "1 ομάδα",
  "{count} groups": "{count} ομάδες",
  "{shown} of {total} shown": "{shown} από {total} εμφανίζονται",
  "Groups without a country": "Ομάδες χωρίς χώρα",
  '{shown} of {total} groups': '{shown} από {total} ομάδες',
  'Show results': 'Εμφάνιση αποτελεσμάτων',
  'Hide results': 'Απόκρυψη αποτελεσμάτων',
  'No groups start with "{query}".': 'Καμία ομάδα δεν αρχίζει με «{query}».',
  "Show All": "Εμφάνιση όλων",
  "Hide All": "Απόκρυψη όλων",
  "Hidden channels": "Κρυμμένα κανάλια",
  "No channels are individually hidden. Hide one from its row in the Live TV list.":
      "Κανένα κανάλι δεν είναι κρυμμένο μεμονωμένα. Κρύψτε ένα από τη γραμμή του στη λίστα Ζωντανής TV.",
  "Unhide": "Επανεμφάνιση",
  "Show group": "Εμφάνιση ομάδας",
  "Hide group": "Απόκρυψη ομάδας",
  "Playlist Manager": "Διαχείριση λιστών",
  "Playlist Priority": "Προτεραιότητα λιστών",
  "Which playlist's groups show first, per tab":
      "Ποιας λίστας οι ομάδες εμφανίζονται πρώτες, ανά καρτέλα",
  "No playlists yet — tap \"Add Playlist\" above to get started.":
      "Δεν υπάρχουν ακόμη λίστες — πατήστε «Προσθήκη λίστας» παραπάνω για να ξεκινήσετε.",
  "Delete playlist?": "Διαγραφή λίστας;",
  "This removes \"{name}\"'s login and cached catalog from this device. Its favorited channels/movies stay in your shared Favorites list, but will no longer play unless you add this playlist back.":
      "Αφαιρεί τη σύνδεση και τον αποθηκευμένο κατάλογο της «{name}» από αυτή τη συσκευή. Τα αγαπημένα κανάλια/ταινίες της μένουν στα κοινά Αγαπημένα, αλλά δεν θα παίζουν μέχρι να προσθέσετε ξανά τη λίστα.",
  "Delete": "Διαγραφή",
  "Add backup server": "Προσθήκη εφεδρικού διακομιστή",
  "The full address, exactly like the main one — for example http://backup.example.com:8080":
      "Η πλήρης διεύθυνση, όπως η κύρια — για παράδειγμα http://backup.example.com:8080",
  "Server address": "Διεύθυνση διακομιστή",
  "Add": "Προσθήκη",
  "Edit login": "Επεξεργασία σύνδεσης",
  "Delete playlist": "Διαγραφή λίστας",
  "This Playlist": "Αυτή η λίστα",
  "Playlist enabled": "Η λίστα είναι ενεργή",
  "Frees up this account's stream slot for another device — stops playback here immediately, keeps everything else intact.":
      "Ελευθερώνει τη θέση ροής αυτού του λογαριασμού για άλλη συσκευή — σταματά αμέσως την αναπαραγωγή εδώ, όλα τα άλλα μένουν ανέπαφα.",
  "Login Details": "Στοιχεία σύνδεσης",
  "Server": "Διακομιστής",
  "Expires": "Λήγει",
  "Max connections": "Μέγιστες συνδέσεις",
  "Backup Servers": "Εφεδρικοί διακομιστές",
  "None yet. If your provider gave you more than one server address for this same account, add them here and this playlist will try them in order whenever the main one can't be reached.":
      "Κανένας ακόμη. Αν ο πάροχος σας έδωσε περισσότερες από μία διευθύνσεις διακομιστή για τον ίδιο λογαριασμό, προσθέστε τις εδώ και η λίστα θα τις δοκιμάζει με τη σειρά όταν ο κύριος δεν απαντά.",
  "Same username and password as above — only the address differs. Tried in order, a few seconds apart, and whichever answers is used first next time.":
      "Ίδιο όνομα χρήστη και κωδικός με παραπάνω — αλλάζει μόνο η διεύθυνση. Δοκιμάζονται με τη σειρά, με λίγα δευτερόλεπτα διαφορά, και όποιος απαντήσει χρησιμοποιείται πρώτος την επόμενη φορά.",
  "Content Overview": "Επισκόπηση περιεχομένου",
  "Not loaded yet.": "Δεν έχει φορτωθεί ακόμη.",
  "{p} live channels · {p2} movie categories · {p3} TV show categories":
      "{p} ζωντανά κανάλια · {p2} κατηγορίες ταινιών · {p3} κατηγορίες σειρών",
  "{p} live · {p2} movies · {p3} TV shows":
      "{p} ζωντανά · {p2} ταινίες · {p3} σειρές",
  "Last updated: {p}": "Τελευταία ενημέρωση: {p}",
  "Added: {p}": "Προστέθηκε: {p}",
  "Hidden Channels": "Κρυμμένα κανάλια",
  "Hide a group here and it's excluded from the background download too, not just the browse tabs.":
      "Μια ομάδα που κρύβετε εδώ εξαιρείται και από τη λήψη στο παρασκήνιο, όχι μόνο από τις καρτέλες περιήγησης.",
  "Full Catalog Sync": "Πλήρης συγχρονισμός καταλόγου",
  "Update content every": "Ενημέρωση περιεχομένου κάθε",
  "1 day": "1 ημέρα",
  "{d} days": "{d} ημέρες",
  "A stale sync prompts \"Update content now?\" on launch instead of running automatically.":
      "Ένας παλιός συγχρονισμός εμφανίζει «Ενημέρωση περιεχομένου τώρα;» στην εκκίνηση αντί να γίνεται αυτόματα.",
  "in use": "σε χρήση",
  "Remove {server}": "Αφαίρεση {server}",
  "Which playlist's groups show first — set independently for each tab below.":
      "Ποιας λίστας οι ομάδες εμφανίζονται πρώτες — ορίζεται χωριστά για κάθε καρτέλα παρακάτω.",
  "Add another enabled playlist to set a priority between them.":
      "Προσθέστε άλλη ενεργή λίστα για να ορίσετε προτεραιότητα μεταξύ τους.",
  "Live TV order": "Σειρά Ζωντανής TV",
  "Movies order": "Σειρά Ταινιών",
  "TV Shows order": "Σειρά Σειρών",
  "Move up": "Μετακίνηση πάνω",
  "Move down": "Μετακίνηση κάτω",
  "Move left": "Μετακίνηση αριστερά",
  "Move right": "Μετακίνηση δεξιά",
  "Playlist added": "Η λίστα προστέθηκε",
  "This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.":
      "Αυτή η λίστα είναι ανενεργή σε αυτή τη συσκευή — ενεργοποιήστε την στις Ρυθμίσεις > Διαχείριση λιστών για να τη δείτε.",
  "Profiles": "Προφίλ",
  "Add Profile": "Προσθήκη προφίλ",
  "Rename profile": "Μετονομασία προφίλ",
  "Delete \"{name}\"?": "Διαγραφή του «{name}»;",
  "Their favorites, hidden groups, and watch history are deleted too. This can't be undone.":
      "Διαγράφονται επίσης τα αγαπημένα, οι κρυμμένες ομάδες και το ιστορικό του. Δεν αναιρείται.",
  "Switch to another profile before deleting this one":
      "Αλλάξτε σε άλλο προφίλ πριν διαγράψετε αυτό",
  "Delete profile": "Διαγραφή προφίλ",
  "This is the active profile": "Αυτό είναι το ενεργό προφίλ",
  "Switch to this profile": "Αλλαγή σε αυτό το προφίλ",
  "Rename": "Μετονομασία",
  "What this profile can see": "Τι μπορεί να βλέπει αυτό το προφίλ",
  "Groups — {name}": "Ομάδες — {name}",
  "Hidden channels — {name}": "Κρυμμένα κανάλια — {name}",
  "For a child — hides every group, including adult content, by default. A parent unhides specific categories per playlist afterward in Group Management. A PIN is required to switch away from this profile or to open Settings while it's active.":
      "Για παιδί — κρύβει από προεπιλογή κάθε ομάδα, μαζί με το περιεχόμενο για ενήλικες. Ένας γονιός επανεμφανίζει μετά συγκεκριμένες κατηγορίες ανά λίστα στη Διαχείριση ομάδων. Απαιτείται PIN για αλλαγή από αυτό το προφίλ ή για άνοιγμα των Ρυθμίσεων όσο είναι ενεργό.",
  "Create": "Δημιουργία",
  "Incorrect PIN": "Λάθος PIN",
  "PINs didn't match — try again": "Τα PIN δεν ταιριάζουν — δοκιμάστε ξανά",
  "Enter PIN": "Εισαγάγετε PIN",
  "Confirm PIN": "Επιβεβαίωση PIN",
  "Set a PIN": "Ορισμός PIN",
  "Too many attempts — try again in {p}s":
      "Πάρα πολλές προσπάθειες — δοκιμάστε ξανά σε {p} δ",
  "M3U URL or Xtream Codes login": "URL M3U ή σύνδεση Xtream Codes",
  "Every playlist: login, groups, enable/disable":
      "Κάθε λίστα: σύνδεση, ομάδες, ενεργοποίηση/απενεργοποίηση",
  "Separate favorites, history & hidden groups per viewer":
      "Ξεχωριστά αγαπημένα, ιστορικό και κρυμμένες ομάδες ανά θεατή",
  "Language and history": "Γλώσσα και ιστορικό",
  "Language, startup, Multiview and history":
      "Γλώσσα, εκκίνηση, Multiview και ιστορικό",
  "Theme": "Θέμα",
  "Clock, accent color, layout": "Ρολόι, χρώμα έμφασης, διάταξη",
  "Auto-refresh, channel matching & pairing, clear cache":
      "Αυτόματη ανανέωση, αντιστοίχιση και ζεύξη καναλιών, καθαρισμός προσωρινής μνήμης",
  "TMDB (Release Dates)": "TMDB (ημερομηνίες κυκλοφορίας)",
  "Optional key for sorting by real release date":
      "Προαιρετικό κλειδί για ταξινόμηση κατά πραγματική ημερομηνία κυκλοφορίας",
  "Download and install the latest release":
      "Λήψη και εγκατάσταση της τελευταίας έκδοσης",
  "Version —": "Έκδοση —",
  "Version {version}": "Έκδοση {version}",
  "Report any bugs or glitches to noxqcx@gmail.com":
      "Αναφέρετε σφάλματα ή προβλήματα στο noxqcx@gmail.com",
  "Show clock": "Εμφάνιση ρολογιού",
  "Displays the current time in the top bar":
      "Δείχνει την τρέχουσα ώρα στην πάνω μπάρα",
  "Clock in full screen": "Ρολόι σε πλήρη οθόνη",
  "A small clock in the top-right corner of the full-screen player":
      "Ένα μικρό ρολόι στην πάνω δεξιά γωνία της αναπαραγωγής σε πλήρη οθόνη",
  "Theme color": "Χρώμα θέματος",
  "Auto picks phone vs TV layout by screen size — force one if your box isn't detected correctly.":
      "Το Αυτόματο επιλέγει διάταξη κινητού ή TV ανάλογα με την οθόνη — επιβάλετε μία αν η συσκευή σας δεν αναγνωρίζεται σωστά.",
  "Live TV guide": "Οδηγός ζωντανής TV",
  "Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel's now/next at a time.":
      "Το Χρονολόγιο δείχνει όλα τα κανάλια μαζί, σε ένα πλέγμα προγράμματος με κύλιση, αντί για το τώρα/επόμενο ενός καναλιού κάθε φορά.",
  "Full-screen video behind the guide":
      "Βίντεο πλήρους οθόνης πίσω από τον οδηγό",
  "The live channel fills the screen behind a see-through guide showing 3 rows":
      "Το ζωντανό κανάλι γεμίζει την οθόνη πίσω από έναν διάφανο οδηγό με 3 σειρές",
  "Auto": "Αυτόματα",
  "Phone": "Κινητό",
  "Timeline": "Χρονολόγιο",
  "Platinum": "Πλατινένιο",
  "Rosé": "Ροζέ",
  "Neon Purple": "Νέον μωβ",
  "Neon Green": "Νέον πράσινο",
  "Aqua": "Ακουαμαρίνα",
  "Red": "Κόκκινο",
  "Blue": "Μπλε",
  "Dark / Gold": "Σκούρο / Χρυσό",
  "Graphite": "Γραφίτης",
  "Focus style": "Στυλ εστίασης",
  "Standard": "Κανονικό",
  "Quiet": "Διακριτικό",
  "How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.":
      "Πώς εμφανίζεται το επιλεγμένο στοιχείο. Διακριτικό: ελαφριά ανύψωση με λεπτό περίγραμμα και ανοιχτή απόχρωση, χωρίς λάμψη ή χρυσό δαχτυλίδι και χωρίς Εκλεπτυσμένο φινίρισμα. Μόνο για αυτό το προφίλ.",
  "Cleared — TMDB sorting is now off":
      "Καθαρίστηκε — η ταξινόμηση TMDB είναι πλέον ανενεργή",
  "Saved — key verified with TMDB ✓":
      "Αποθηκεύτηκε — το κλειδί επαληθεύτηκε με το TMDB ✓",
  "Saved, but TMDB rejected this key — double-check it's correct":
      "Αποθηκεύτηκε, αλλά το TMDB απέρριψε το κλειδί — ελέγξτε ότι είναι σωστό",
  "What's New refreshed from TMDB": "Το Τι νέο υπάρχει ανανεώθηκε από το TMDB",
  "TMDB (The Movie Database) is a free, independent movie and TV database — not your IPTV provider. Adding your own free TMDB key lets VesperTV look up a title's actual real-world release date, which powers two things: a \"TMDB\" sort option on any group's \"Expand catalog\" screen, and a more accurate \"What's New\" row (ordered by real release date instead of just when your provider added the title).":
      "Το TMDB (The Movie Database) είναι μια δωρεάν, ανεξάρτητη βάση δεδομένων ταινιών και σειρών — όχι ο πάροχος IPTV σας. Με το δικό σας δωρεάν κλειδί TMDB, το VesperTV βρίσκει την πραγματική ημερομηνία κυκλοφορίας ενός τίτλου, που χρησιμοποιείται σε δύο σημεία: μια επιλογή ταξινόμησης «TMDB» στην οθόνη «Επέκταση καταλόγου» κάθε ομάδας και μια πιο ακριβή σειρά «Τι νέο υπάρχει» (κατά πραγματική ημερομηνία κυκλοφορίας αντί για το πότε πρόσθεσε τον τίτλο ο πάροχος).",
  "This is completely optional and free — VesperTV works 100% without it. Without a key, sorting just falls back to whenever your provider added or updated each title, which is still available and works fine on its own.":
      "Είναι εντελώς προαιρετικό και δωρεάν — το VesperTV λειτουργεί 100% και χωρίς αυτό. Χωρίς κλειδί, η ταξινόμηση βασίζεται στο πότε ο πάροχος πρόσθεσε ή ενημέρωσε κάθε τίτλο, που είναι πάντα διαθέσιμο και λειτουργεί μια χαρά.",
  "To get one: create a free account at themoviedb.org, then generate an API key under Settings > API (choose \"Personal use\" when asked) and paste it below. VesperTV never collects or shares it — it's stored only on this device.":
      "Για να πάρετε ένα: δημιουργήστε δωρεάν λογαριασμό στο themoviedb.org, δημιουργήστε ένα κλειδί API στις Settings > API (επιλέξτε «Personal use» όταν ερωτηθείτε) και επικολλήστε το παρακάτω. Το VesperTV δεν το συλλέγει ούτε το κοινοποιεί — αποθηκεύεται μόνο σε αυτή τη συσκευή.",
  "TMDB API Key": "Κλειδί API TMDB",
  "What's New only re-checks TMDB about once a week on its own. Use this to force it right now instead of waiting — useful right after saving a key for the first time.":
      "Το Τι νέο υπάρχει ελέγχει ξανά το TMDB μόνο του περίπου μία φορά την εβδομάδα. Χρησιμοποιήστε αυτό για να το κάνετε τώρα — χρήσιμο αμέσως μετά την πρώτη αποθήκευση κλειδιού.",
  "Refresh What's New Now": "Ανανέωση του Τι νέο υπάρχει τώρα",
  "This product uses the TMDB API but is not endorsed or certified by TMDB.":
      "Αυτό το προϊόν χρησιμοποιεί το TMDB API αλλά δεν έχει εγκριθεί ή πιστοποιηθεί από το TMDB.",
  "No Title": "Χωρίς τίτλο",
  "Reconnecting...": "Επανασύνδεση…",
  "Trying to reconnect on backup servers ({p}/{candidates})...":
      "Προσπάθεια επανασύνδεσης σε εφεδρικούς διακομιστές ({p}/{candidates})…",
  "Finding live channels... ({p} found)":
      "Αναζήτηση ζωντανών καναλιών… (βρέθηκαν {p})",
  "Finding movies... ({p} found)": "Αναζήτηση ταινιών… (βρέθηκαν {p})",
  "Finding TV shows... ({p} found)": "Αναζήτηση σειρών… (βρέθηκαν {p})",
  "Connecting to {label} ({p}/{candidates})...":
      "Σύνδεση με {label} ({p}/{candidates})…",
  "Connected to {label}": "Συνδέθηκε με {label}",
  "Connecting to {label} ({p}/{candidates})... failed":
      "Σύνδεση με {label} ({p}/{candidates})… απέτυχε",
  "Finding live channels...": "Αναζήτηση ζωντανών καναλιών…",
  "Finding live channels... ({loadedLive} found)":
      "Αναζήτηση ζωντανών καναλιών… (βρέθηκαν {loadedLive})",
  "Finding movie categories...": "Αναζήτηση κατηγοριών ταινιών…",
  "Finding movies... ({vodCategories} categories found)":
      "Αναζήτηση ταινιών… (βρέθηκαν {vodCategories} κατηγορίες)",
  "Finding TV show categories...": "Αναζήτηση κατηγοριών σειρών…",
  "Finding TV shows... ({seriesCategories} categories found)":
      "Αναζήτηση σειρών… (βρέθηκαν {seriesCategories} κατηγορίες)",
  "Loading full catalog in the background — {p}":
      "Φόρτωση πλήρους καταλόγου στο παρασκήνιο — {p}",
  "Ready": "Έτοιμο",
  "{done}/{total} categories": "{done}/{total} κατηγορίες",
  "Failed to load EPG (HTTP {code})": "Η φόρτωση του EPG απέτυχε (HTTP {code})",
  "Failed to load playlist from {host} (HTTP {code})":
      "Η φόρτωση της λίστας από {host} απέτυχε (HTTP {code})",
  "Xtream request to {server} failed: {action} (HTTP {code})":
      "Το αίτημα Xtream προς {server} απέτυχε: {action} (HTTP {code})",
  "Main": "Κύριο",
  "{h}h ": "{h}ω",
  "Unpin": "Ξεκαρφίτσωμα",
  "Pin as favorite": "Καρφίτσωμα ως αγαπημένο",
  "Next: {p}": "Επόμενο: {p}",
  "NOW: {title} ({p}-{p2})": "ΤΩΡΑ: {title} ({p}-{p2})",
  "NEXT: {title} ({p})": "ΕΠΟΜΕΝΟ: {title} ({p})",
  "Hold ": "Κρατήστε",
  " to resume": " για συνέχεια",
  "Expand sidebar": "Ανάπτυξη πλευρικής στήλης",
  "Collapse sidebar": "Σύμπτυξη πλευρικής στήλης",
  "Pinned channels": "Καρφιτσωμένα κανάλια",
  "League manager": "Διαχείριση πρωταθλημάτων",
  "Your leagues": "Τα πρωταθλήματά σας",
  "League bank": "Τράπεζα πρωταθλημάτων",
  "Every league is added.": "Όλα τα πρωταθλήματα έχουν προστεθεί.",
  "Added · hold to send back": "Προστέθηκε · κρατήστε για επιστροφή",
  "{name} is back in the league bank":
      "Το {name} επέστρεψε στην τράπεζα πρωταθλημάτων",
  "England": "Αγγλία",
  "Spain": "Ισπανία",
  "Germany": "Γερμανία",
  "Italy": "Ιταλία",
  "France": "Γαλλία",
  "Europe": "Ευρώπη",
  "Cups": "Κύπελλα",
  "Americas": "Αμερική",
  "World": "Κόσμος",
  "Women": "Γυναίκες",
  "Basketball": "Μπάσκετ",
  "Hockey": "Χόκεϊ",
  "Baseball": "Μπέιζμπολ",
  "Other": "Άλλο",
  "Golf": "Γκολφ",
  "Tennis": "Τένις",
  'Rugby': "Ράγκμπι",
  'Cricket': "Κρίκετ",
  'Darts': "Βελάκια",
  "Fighting": "Μάχες",
  "Motorsport": "Μηχανοκίνητα",
  "Always for {name}": "Πάντα για {name}",
  "Best for a channel that carries the whole series":
      "Καλύτερο για κανάλι που μεταδίδει όλη τη διοργάνωση",
  "Next game: {date}": "Επόμενο παιχνίδι: {date}",
  "No upcoming games listed yet for this league.":
      "Δεν υπάρχουν ακόμη επερχόμενα παιχνίδια για αυτό το πρωτάθλημα.",
  "Transfer to another device": "Μεταφορά σε άλλη συσκευή",
  "Copy all of your data to another device":
      "Αντιγραφή όλων των δεδομένων σας σε άλλη συσκευή",
  "Copies your playlists, favorites, hidden groups, profiles, watch progress, {tab} (leagues, favourite league, My Teams) and settings to another device. On the same Wi-Fi it goes straight across; anywhere else it goes through an encrypted upload only the code can open. Channels, movies and the guide download again on the new device.":
      "Αντιγράφει τις λίστες, τα αγαπημένα, τις κρυμμένες ομάδες, τα προφίλ, την πρόοδο παρακολούθησης, το {tab} (πρωταθλήματα, αγαπημένο πρωτάθλημα, Οι ομάδες μου) και τις ρυθμίσεις σε άλλη συσκευή. Στο ίδιο Wi-Fi περνούν απευθείας· αλλού μέσω κρυπτογραφημένης μεταφόρτωσης που ανοίγει μόνο με τον κωδικό. Τα κανάλια, οι ταινίες και ο οδηγός κατεβαίνουν ξανά στη νέα συσκευή.",
  "This setup is too big to upload. Use the same-Wi-Fi transfer instead.":
      "Αυτή η ρύθμιση είναι πολύ μεγάλη για μεταφόρτωση. Χρησιμοποιήστε τη μεταφορά στο ίδιο Wi-Fi.",
  "Couldn't reach the VesperTV transfer server. Check this device's internet connection and try again.":
      "Δεν ήταν δυνατή η σύνδεση με τον διακομιστή μεταφοράς του VesperTV. Ελέγξτε τη σύνδεση της συσκευής στο διαδίκτυο και δοκιμάστε ξανά.",
  "{n} hour": "{n} ώρα",
  "{n} hours": "{n} ώρες",
  "{n} day": "{n} ημέρα",
  "{n} days": "{n} ημέρες",
  "Your setup is encrypted on this device and uploaded. Any device that enters the code can copy it until it expires — even with this device turned off. How long should it stay available?":
      "Η ρύθμισή σας κρυπτογραφείται σε αυτή τη συσκευή και μεταφορτώνεται. Κάθε συσκευή που εισάγει τον κωδικό μπορεί να την αντιγράψει μέχρι να λήξει — ακόμη κι αν αυτή η συσκευή είναι κλειστή. Για πόσο να μείνει διαθέσιμη;",
  "Encrypting and uploading…": "Κρυπτογράφηση και μεταφόρτωση…",
  "Works on any network until {time}":
      "Λειτουργεί σε οποιοδήποτε δίκτυο έως {time}",
  "Anyone with this code can copy your setup, playlist logins included. Changes made after this upload aren't in it — upload again to update it.":
      "Όποιος έχει αυτόν τον κωδικό μπορεί να αντιγράψει τη ρύθμισή σας, μαζί με τις συνδέσεις των λιστών. Αλλαγές μετά τη μεταφόρτωση δεν περιλαμβάνονται — μεταφορτώστε ξανά για ενημέρωση.",
  "Upload again": "Μεταφόρτωση ξανά",
  "Delete now": "Διαγραφή τώρα",
  "Nothing was found for that code. Check it — the upload may also have expired or been deleted.":
      "Δεν βρέθηκε τίποτα για αυτόν τον κωδικό. Ελέγξτε τον — η μεταφόρτωση μπορεί επίσης να έχει λήξει ή διαγραφεί.",
  "9 digits on the same Wi-Fi, 16 digits over the internet":
      "9 ψηφία στο ίδιο Wi-Fi, 16 ψηφία μέσω διαδικτύου",
  "24-hour clock": "24ωρο ρολόι",
  "Times show as 21:30": "Οι ώρες εμφανίζονται ως 21:30",
  "Times show as 9:30 PM": "Οι ώρες εμφανίζονται ως 9:30 μ.μ.",
  "Welcome back, legend": "Καλώς ήρθες ξανά, θρύλε",
  "No favourites yet. Hold Select on a poster or a group to add one.":
      "Δεν υπάρχουν ακόμη αγαπημένα. Κρατήστε το OK σε μια αφίσα ή ομάδα για να προσθέσετε.",
  "Rotate": "Περιστροφή",
  "You have great taste": "Έχεις εξαιρετικό γούστο",
  "Looking sharp today": "Είσαι εντυπωσιακός σήμερα",
  "You make this place better": "Κάνεις αυτό το μέρος καλύτερο",
  "Hey superstar": "Γεια σου, σούπερ σταρ",
  "You deserve this break": "Σου αξίζει αυτό το διάλειμμα",
  "You're doing amazing": "Τα πας καταπληκτικά",
  "Hello, wonderful you": "Γεια σου, υπέροχε άνθρωπε",
  "Smart choice, as always": "Έξυπνη επιλογή, όπως πάντα",
  "You light up the room": "Φωτίζεις τον χώρο",
  "Keep shining, you've got this": "Συνέχισε να λάμπεις, τα καταφέρνεις",
  "You earned some fun today": "Σου αξίζει λίγη διασκέδαση σήμερα",
  "The world is better with you in it": "Ο κόσμος είναι καλύτερος μαζί σου",
  "Hey champ, welcome in": "Γεια σου, πρωταθλητή, καλώς ήρθες",
  "Send from this device": "Αποστολή από αυτή τη συσκευή",
  "Shows a code to enter on the other device":
      "Εμφανίζει έναν κωδικό για εισαγωγή στην άλλη συσκευή",
  "Both devices on the same Wi-Fi?": "Και οι δύο συσκευές στο ίδιο Wi-Fi;",
  "Send directly, without uploading": "Απευθείας αποστολή, χωρίς μεταφόρτωση",
  "Receive on this device": "Λήψη σε αυτή τη συσκευή",
  "Replaces this device's setup with the other one's":
      "Αντικαθιστά τη ρύθμιση αυτής της συσκευής με εκείνη της άλλης",
  "This device isn't on a Wi-Fi or wired home network.":
      "Αυτή η συσκευή δεν είναι σε Wi-Fi ή ενσύρματο οικιακό δίκτυο.",
  "Sent! Finish on the other device.":
      "Στάλθηκε! Ολοκληρώστε στην άλλη συσκευή.",
  "This code has expired. Go back and start again.":
      "Αυτός ο κωδικός έληξε. Επιστρέψτε και ξεκινήστε ξανά.",
  "On the other device, open Settings > Backup & devices > Transfer to another device > Receive, and enter:":
      "Στην άλλη συσκευή, ανοίξτε Ρυθμίσεις > Αντίγραφα και συσκευές > Μεταφορά σε άλλη συσκευή > Λήψη και εισαγάγετε:",
  "This device: {address} · the code works once, for 10 minutes":
      "Αυτή η συσκευή: {address} · ο κωδικός λειτουργεί μία φορά, για 10 λεπτά",
  "Couldn't find the other device. Check the code, and that both devices are on the same Wi-Fi with the code still showing.":
      "Δεν βρέθηκε η άλλη συσκευή. Ελέγξτε τον κωδικό και ότι και οι δύο συσκευές είναι στο ίδιο Wi-Fi με τον κωδικό ακόμη στην οθόνη.",
  "That code isn't right. Check it on the other device.":
      "Ο κωδικός δεν είναι σωστός. Ελέγξτε τον στην άλλη συσκευή.",
  "That code has expired or was already used. Start again on the other device.":
      "Ο κωδικός έληξε ή χρησιμοποιήθηκε ήδη. Ξεκινήστε ξανά στην άλλη συσκευή.",
  "The transfer didn't go through. Try again.":
      "Η μεταφορά δεν ολοκληρώθηκε. Δοκιμάστε ξανά.",
  "Transfer complete": "Η μεταφορά ολοκληρώθηκε",
  "{app} will close now. Open it again to load your playlists.":
      "Το {app} θα κλείσει τώρα. Ανοίξτε το ξανά για να φορτώσουν οι λίστες σας.",
  "Enter the code shown on the other device":
      "Εισαγάγετε τον κωδικό που εμφανίζεται στην άλλη συσκευή",
  "Ready to copy": "Έτοιμο για αντιγραφή",
  "{playlists} playlists · {profiles} profiles · {favorites} favorites":
      "{playlists} λίστες · {profiles} προφίλ · {favorites} αγαπημένα",
  "This replaces the playlists, favorites and settings on this device.":
      "Αντικαθιστά τις λίστες, τα αγαπημένα και τις ρυθμίσεις σε αυτή τη συσκευή.",
  "Replace my data": "Αντικατάσταση των δεδομένων μου",
  "Enter the address shown under the code on the other device (This device: …)":
      "Εισαγάγετε τη διεύθυνση που εμφανίζεται κάτω από τον κωδικό στην άλλη συσκευή (Αυτή η συσκευή: …)",
  "Code: {code}": "Κωδικός: {code}",
  "Type the address instead": "Πληκτρολόγηση της διεύθυνσης",
  "{n} playlist": "{n} λίστα",
  "{n} playlists": "{n} λίστες",
  "{n} profile": "{n} προφίλ",
  "{n} profiles": "{n} προφίλ",
  "{n} favorite": "{n} αγαπημένο",
  "{n} favorites": "{n} αγαπημένα",
  "Clear favourites?": "Καθαρισμός αγαπημένων;",
  "Removes every starred item and favourite group from this tab's Favourites.":
      "Αφαιρεί κάθε αγαπημένο στοιχείο και αγαπημένη ομάδα από τα Αγαπημένα αυτής της καρτέλας.",
  "Favourites cleared.": "Τα αγαπημένα καθαρίστηκαν.",
  "Delete watched history?": "Διαγραφή ιστορικού παρακολούθησης;",
  "Removes the History list of live channels.":
      "Αφαιρεί τη λίστα Ιστορικού των ζωντανών καναλιών.",
  "Watched history deleted.": "Το ιστορικό παρακολούθησης διαγράφηκε.",
  "NFL RedZone channel": "Κανάλι NFL RedZone",
  "Resume {code}": "Συνέχεια {code}",
  "Play {code}": "Αναπαραγωγή {code}",
  "{n} seasons": "{n} σεζόν",
  "{n} episodes": "{n} επεισόδια",
  "1 episode": "1 επεισόδιο",
  "{m} min": "{m} λεπ.",
  "{h} h {m} min": "{h} ώ {m} λεπ.",
  "Episode {n}": "Επεισόδιο {n}",
  "Watched": "Παρακολουθήθηκε",
  "More": "Περισσότερα",
  "Watching": "Παρακολουθείτε",
  "Marked as watched": "Σημειώθηκε ως παρακολουθημένο",
  "Marked as unwatched": "Σημειώθηκε ως μη παρακολουθημένο",
  "Hold to mark as watched": "Κρατήστε για σήμανση ως παρακολουθημένο",
  "Hold to mark as unwatched": "Κρατήστε για σήμανση ως μη παρακολουθημένο",
  "Cast: {names}": "Ηθοποιοί: {names}",
  "Director: {names}": "Σκηνοθεσία: {names}",
  "Specials": "Ειδικά επεισόδια",
  "Movie and TV artwork and data may come from TMDB (The Movie Database).":
      "Εικόνες και δεδομένα ταινιών και σειρών μπορεί να προέρχονται από το TMDB (The Movie Database).",
  "{appName} {version} is available": "Το {appName} {version} είναι διαθέσιμο",
  "What's new:": "Τι νέο υπάρχει:",
  "A new version is ready to install.":
      "Μια νέα έκδοση είναι έτοιμη για εγκατάσταση.",
  "Skip this version": "Παράλειψη αυτής της έκδοσης",
  "Later": "Αργότερα",
  "See all · stats": "Όλα · στατιστικά",
  "Live games": "Ζωντανά παιχνίδια",
  "Click a game for its stats": "Κλικ σε παιχνίδι για στατιστικά",
  "No games are live right now": "Κανένα παιχνίδι δεν είναι ζωντανά τώρα",
  "RED ZONE": "RED ZONE",
  "No channel": "Χωρίς κανάλι",
  "Watch on {channel}": "Δείτε στο {channel}",
  "No channel found. Hold OK on the game in {tab} to pick one.":
      "Δεν βρέθηκε κανάλι. Κρατήστε το OK στο παιχνίδι στο {tab} για να επιλέξετε ένα.",
  "▲▼ scroll · Back closes": "▲▼ κύλιση · Πίσω για κλείσιμο",
  "Passing": "Πάσες",
  "Rushing": "Τρεξίματα",
  "Receiving": "Υποδοχές",
  "Defense": "Άμυνα",
  "Kicking": "Λακτίσματα",
  "Forwards": "Επιθετικοί",
  "Defensemen": "Αμυντικοί",
  "Goalies": "Τερματοφύλακες",
  "Batting": "Χτύπημα",
  "Pitching": "Pitching",
  "Players": "Παίκτες",
  "No stats for this game yet.":
      "Δεν υπάρχουν ακόμη στατιστικά για αυτό το παιχνίδι.",
  "No stats for tennis matches.": "Δεν υπάρχουν στατιστικά για αγώνες τένις.",
  "Top performers": "Κορυφαίοι",
  "Injuries": "Τραυματισμοί",
  "Goals": "Γκολ",
  "pen.": "πέν.",
  "Team stats": "Στατιστικά ομάδων",
  "OK = stats · hold OK = channels · ▶❚❚ = watch":
      "OK = στατιστικά · κρατήστε OK = κανάλια · ▶❚❚ = προβολή",
  "{channel} · full screen": "{channel} · πλήρης οθόνη",
  "Add a source": "Προσθήκη πηγής",
  "Couldn't load the catalog: {error}":
      "Δεν ήταν δυνατή η φόρτωση του καταλόγου: {error}",
  "Couldn't reach that link.":
      "Δεν ήταν δυνατή η πρόσβαση σε αυτόν τον σύνδεσμο.",
  "This link failed at the provider. Choose another stream.":
      "Αυτός ο σύνδεσμος απέτυχε στον πάροχο. Επιλέξτε άλλη ροή.",
  "Menu": "Μενού",
  "No playable stream for this title.":
      "Δεν υπάρχει ροή για αναπαραγωγή αυτού του τίτλου.",
  "No sources yet.": "Δεν υπάρχουν ακόμη πηγές.",
  "None of your sources has TV shows.":
      "Καμία από τις πηγές σας δεν έχει σειρές.",
  "None of your sources has movies.":
      "Καμία από τις πηγές σας δεν έχει ταινίες.",
  "Nothing here yet.": "Δεν υπάρχει τίποτα εδώ ακόμη.",
  "Refresh": "Ανανέωση",
  "Source link (ends with manifest.json)":
      "Σύνδεσμος πηγής (τελειώνει σε manifest.json)",
  "That source is already in the list.": "Αυτή η πηγή είναι ήδη στη λίστα.",
  "This source lists no episodes for this show.":
      "Αυτή η πηγή δεν έχει επεισόδια για αυτή τη σειρά.",
  "VesperTV ships no sources. The titles you open are requested from the source you added; nothing else is shared.":
      "Το VesperTV δεν περιέχει πηγές. Οι τίτλοι που ανοίγετε ζητούνται από την πηγή που προσθέσατε· τίποτα άλλο δεν κοινοποιείται.",
  "Your sources": "Οι πηγές σας",
  "{n} TV show catalogs": "{n} κατάλογοι σειρών",
  "{n} movie catalogs": "{n} κατάλογοι ταινιών",
  "Check the link here, then press Add.":
      "Ελέγξτε τον σύνδεσμο εδώ και πατήστε Προσθήκη.",
  "Hide Movies": "Απόκρυψη Ταινιών",
  "Hide TV Shows": "Απόκρυψη Σειρών",
  "Hide What's New": "Απόκρυψη «Τι νέο υπάρχει»",
  "Hide Recordings": "Απόκρυψη εγγραφών",
  "Typing a key with a remote is painful. Scan this code with your phone camera and paste the key there — it appears here for you to check and save.":
      "Η πληκτρολόγηση ενός κλειδιού με τηλεχειριστήριο είναι κουραστική. Σαρώστε αυτόν τον κωδικό με την κάμερα του κινητού σας και επικολλήστε το κλειδί εκεί — εμφανίζεται εδώ για έλεγχο και αποθήκευση.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and save.":
      "Η πληκτρολόγηση ενός μεγάλου συνδέσμου με τηλεχειριστήριο είναι κουραστική. Σαρώστε αυτόν τον κωδικό με την κάμερα του κινητού σας και επικολλήστε τον σύνδεσμο εκεί — εμφανίζεται εδώ για έλεγχο και αποθήκευση.",
  "Paste the key and tap Send to TV.":
      "Επικολλήστε το κλειδί και πατήστε Αποστολή στην TV.",
  "Check it here, then press Save.": "Ελέγξτε το εδώ και πατήστε Αποθήκευση.",
  "Paste the link and tap Send to TV.":
      "Επικολλήστε τον σύνδεσμο και πατήστε Αποστολή στην TV.",
  "Removes the Movies tab and movie search results.":
      "Αφαιρεί την καρτέλα Ταινίες και τα αποτελέσματα αναζήτησης ταινιών.",
  "Removes the TV Shows tab and show search results.":
      "Αφαιρεί την καρτέλα Σειρές και τα αποτελέσματα αναζήτησης σειρών.",
  "Removes What's New from Movies and TV Shows: they open on All.":
      "Αφαιρεί το «Τι νέο υπάρχει» από Ταινίες και Σειρές: ανοίγουν στο Όλα.",
  "Removes the Recordings tab.": "Αφαιρεί την καρτέλα Εγγραφές.",
  "Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and add.":
      "Η πληκτρολόγηση ενός μεγάλου συνδέσμου με τηλεχειριστήριο είναι κουραστική. Σαρώστε αυτόν τον κωδικό με την κάμερα του κινητού σας και επικολλήστε τον σύνδεσμο εκεί — εμφανίζεται εδώ για έλεγχο και προσθήκη.",
  "Popular": "Δημοφιλή",
  "New": "Νέα",
  "Featured": "Προτεινόμενα",
  "Search movies": "Αναζήτηση ταινιών",
  "Search TV shows": "Αναζήτηση σειρών",
  "Title": "Τίτλος",
  "Searching…": "Αναζήτηση…",
  "Clear search": "Καθαρισμός αναζήτησης",
  "Results for \"{query}\"": "Αποτελέσματα για «{query}»",
  "No results for \"{query}\"": "Κανένα αποτέλεσμα για «{query}»",
  "Choose a stream": "Επιλέξτε ροή",
  "Couldn't replay the stream you picked. Choose one to resume.":
      "Δεν ήταν δυνατή η αναπαραγωγή της ροής που επιλέξατε. Επιλέξτε μία για συνέχεια.",
  "Stream {n}": "Ροή {n}",
  "Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.":
      "Η παρακολούθηση γίνεται μέσω Trakt και Simkl· το VesperTV δεν συνδέεται ούτε εγκρίνεται από καμία από τις δύο.",
  "Sports scores, schedules and standings come from ESPN's and TheSportsDB's public data; VesperTV is not affiliated with or endorsed by either.":
      "Τα αθλητικά σκορ, τα προγράμματα και οι βαθμολογίες προέρχονται από τα δημόσια δεδομένα του ESPN και του TheSportsDB· το VesperTV δεν συνδέεται ούτε εγκρίνεται από κανένα από τα δύο.",
  "Powered by Trakt (trakt.tv) and Simkl (simkl.com).":
      "Με την υποστήριξη του Trakt (trakt.tv) και του Simkl (simkl.com).",
  "VesperTV is not affiliated with or endorsed by Trakt or Simkl.":
      "Το VesperTV δεν συνδέεται ούτε εγκρίνεται από το Trakt ή το Simkl.",
  "Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.":
      "Αθλητικά δεδομένα από το ESPN και το TheSportsDB, χρόνοι παράλειψης intro από το IntroDB. Το VesperTV δεν συνδέεται ούτε εγκρίνεται από αυτούς ή από οποιοδήποτε πρωτάθλημα ή ομάδα εμφανίζεται.",
  "The scores provider asked us to slow down. Scores will be back in a few minutes.":
      "Ο πάροχος των αποτελεσμάτων μάς ζήτησε να επιβραδύνουμε. Τα αποτελέσματα θα επανέλθουν σε λίγα λεπτά.",
  'ESPN refused this connection. VPNs are often blocked: try another VPN server or turn the VPN off.':
      "Το ESPN απέρριψε αυτή τη σύνδεση. Τα VPN συχνά μπλοκάρονται: δοκιμάστε άλλον διακομιστή VPN ή απενεργοποιήστε το VPN.",
  "ESPN refused the Sports helper too: in your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "Το ESPN απέρριψε και τη βοηθητική εφαρμογή αθλημάτων: στην εφαρμογή VPN, εξαιρέστε το VesperTV Sports helper από το VPN (split tunneling).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN.":
      "Το ESPN απέρριψε αυτή τη σύνδεση. Τα VPN συχνά μπλοκάρονται: δοκιμάστε άλλον διακομιστή VPN, απενεργοποιήστε το VPN ή προσθέστε τη βοηθητική εφαρμογή αθλημάτων (Ρυθμίσεις > Sports Trak) και εξαιρέστε την από το VPN.",
  "Scores with a VPN":
      "Σκορ με VPN",
  "Sports helper installed":
      "Η βοηθητική εφαρμογή αθλημάτων είναι εγκατεστημένη",
  "Add the Sports helper":
      "Προσθήκη βοηθητικής εφαρμογής αθλημάτων",
  "ESPN, where Sports Trak gets its scores, refuses most VPN servers. The free Sports helper is a small separate app: leave it out of your VPN (split tunneling) and Sports Trak's score requests skip the VPN, while VesperTV and your channels stay in it. It only fetches scores, only for VesperTV.":
      "Το ESPN, από όπου το Sports Trak παίρνει τα σκορ, απορρίπτει τους περισσότερους διακομιστές VPN. Η δωρεάν βοηθητική εφαρμογή αθλημάτων είναι μια μικρή ξεχωριστή εφαρμογή: εξαιρέστε την από το VPN (split tunneling) και τα αιτήματα σκορ του Sports Trak παρακάμπτουν το VPN, ενώ το VesperTV και τα κανάλια σας μένουν σε αυτό. Φέρνει μόνο σκορ, μόνο για το VesperTV.",
  "Leave it out of your VPN":
      "Εξαιρέστε την από το VPN",
  "The Sports helper is installed. In your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).":
      "Η βοηθητική εφαρμογή αθλημάτων είναι εγκατεστημένη. Στην εφαρμογή VPN, εξαιρέστε το VesperTV Sports helper από το VPN (split tunneling).",
  "Trakt & Simkl": "Trakt & Simkl",
  "Track what you watch, lists in the Media Hub":
      "Καταγραφή όσων βλέπετε, λίστες στο Media Hub",
  "Connected as {name} — press OK to disconnect":
      "Συνδέθηκε ως {name} — πατήστε OK για αποσύνδεση",
  "Not available in this build yet":
      "Δεν είναι ακόμη διαθέσιμο σε αυτή την έκδοση",
  "Connect a watch tracker: what you watch in the Media Hub is marked as watched on your account, and your lists show up as Media Hub rows. Nothing is sent unless you connect an account.":
      "Συνδέστε μια υπηρεσία καταγραφής: ό,τι βλέπετε στο Media Hub σημειώνεται ως παρακολουθημένο στον λογαριασμό σας και οι λίστες σας εμφανίζονται ως σειρές στο Media Hub. Τίποτα δεν αποστέλλεται αν δεν συνδέσετε λογαριασμό.",
  "Watchlist and trending rows, scrobbling":
      "Σειρές λίστας παρακολούθησης και τάσεων, scrobbling",
  "Watching and plan-to-watch rows, scrobbling":
      "Σειρές «Παρακολουθώ» και «Θα δω», scrobbling",
  "Titles from your lists play through your stream add-ons (Media Hub sources), by IMDb id. Only titles with an IMDb id are reported.":
      "Οι τίτλοι των λιστών σας παίζουν μέσω των πρόσθετων ροών σας (πηγές Media Hub), με βάση το IMDb id. Αναφέρονται μόνο τίτλοι με IMDb id.",
  "{name} connected.": "Το {name} συνδέθηκε.",
  "Disconnect {name}?": "Αποσύνδεση του {name};",
  "Its rows leave the Media Hub and plays are no longer reported. Your account itself is untouched.":
      "Οι σειρές του φεύγουν από το Media Hub και οι αναπαραγωγές δεν αναφέρονται πλέον. Ο λογαριασμός σας δεν επηρεάζεται.",
  "Disconnect": "Αποσύνδεση",
  "Couldn't reach {name}. Check the connection.":
      "Δεν ήταν δυνατή η σύνδεση με το {name}. Ελέγξτε τη σύνδεση.",
  "The code expired. Try again.": "Ο κωδικός έληξε. Δοκιμάστε ξανά.",
  "Sign-in was not completed. Try again.":
      "Η σύνδεση δεν ολοκληρώθηκε. Δοκιμάστε ξανά.",
  "Connect {name}": "Σύνδεση {name}",
  "On your phone or computer, open":
      "Στο κινητό ή τον υπολογιστή σας, ανοίξτε το",
  "and enter this code:": "και εισαγάγετε αυτόν τον κωδικό:",
  "Waiting for you to approve…": "Αναμονή για την έγκρισή σας…",
  "Try again": "Δοκιμάστε ξανά",
  "Trakt watchlist": "Λίστα παρακολούθησης Trakt",
  "Trending on Trakt": "Τάσεις στο Trakt",
  "Watching on Simkl": "Παρακολουθώ στο Simkl",
  "Simkl plan to watch": "Θα δω στο Simkl",
  "{n} channels": "{n} κανάλια",
  "No live games on your channels right now":
      "Κανένα ζωντανό παιχνίδι στα κανάλια σας αυτή τη στιγμή",
  "Connect Jellyfin / Emby": "Σύνδεση Jellyfin / Emby",
  "User name": "Όνομα χρήστη",
  "Connect": "Σύνδεση",
  "Enter the server address and your user name.":
      "Εισαγάγετε τη διεύθυνση του διακομιστή και το όνομα χρήστη σας.",
  "Wrong user name or password.": "Λάθος όνομα χρήστη ή κωδικός.",
  "This account has no movie or TV library.":
      "Αυτός ο λογαριασμός δεν έχει βιβλιοθήκη ταινιών ή σειρών.",
  "Couldn't find a Jellyfin or Emby server at that address.":
      "Δεν βρέθηκε διακομιστής Jellyfin ή Emby σε αυτή τη διεύθυνση.",
  "Sign in to your own Jellyfin or Emby server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server (no transcoding).":
      "Συνδεθείτε στον δικό σας διακομιστή Jellyfin ή Emby: οι βιβλιοθήκες ταινιών και σειρών του εμφανίζονται στο Media Hub. Τα αρχεία παίζουν όπως είναι αποθηκευμένα στον διακομιστή (χωρίς μετακωδικοποίηση).",
  "Your password is only sent to your server. VesperTV keeps the sign-in token the server gives back, not the password.":
      "Ο κωδικός σας στέλνεται μόνο στον διακομιστή σας. Το VesperTV κρατά το διακριτικό σύνδεσης που επιστρέφει ο διακομιστής, όχι τον κωδικό.",
  "Media Hub": "Media Hub",
  "Media Hub sources": "Πηγές Media Hub",
  "Add-on sources for the Media Hub tab":
      "Πηγές πρόσθετων για την καρτέλα Media Hub",
  "Clear Media Hub?": "Καθαρισμός Media Hub;",
  "Clear Media Hub": "Καθαρισμός Media Hub",
  "Media Hub cleared.": "Το Media Hub καθαρίστηκε.",
  "Include Media Hub tab data": "Συμπερίληψη δεδομένων της καρτέλας Media Hub",
  "Media Hub sources and their watch progress are sent too":
      "Στέλνονται επίσης οι πηγές Media Hub και η πρόοδος παρακολούθησής τους",
  "The other device keeps its own Media Hub sources":
      "Η άλλη συσκευή κρατά τις δικές της πηγές Media Hub",
  "Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.":
      "Προσθέστε μια πηγή για περιήγηση σε ταινίες και σειρές. Λειτουργεί κάθε πηγή που ακολουθεί τη μορφή πρόσθετων κατάλογος/ροή.",
  "That link isn't a Media Hub source (it needs movie or series streams).":
      "Αυτός ο σύνδεσμος δεν είναι πηγή Media Hub (χρειάζεται ροές ταινιών ή σειρών).",
  "Removes every Media Hub source and its saved catalog from this device.":
      "Αφαιρεί κάθε πηγή Media Hub και τον αποθηκευμένο κατάλογό της από αυτή τη συσκευή.",
  "Hide Media Hub": "Απόκρυψη Media Hub",
  "Removes the Media Hub tab.": "Αφαιρεί την καρτέλα Media Hub.",
  "Hide Multiview": "Απόκρυψη Multiview",
  "Removes the Multiview row and the player's Open in Multiview button.":
      "Αφαιρεί τη σειρά Multiview και το κουμπί «Άνοιγμα σε Multiview» του player.",
  "Genre": "Είδος",
  "All genres": "Όλα τα είδη",
  "genre.Action": "Δράση",
  "genre.Adventure": "Περιπέτεια",
  "genre.Animation": "Κινούμενα σχέδια",
  "genre.Biography": "Βιογραφία",
  "genre.Comedy": "Κωμωδία",
  "genre.Crime": "Έγκλημα",
  "genre.Documentary": "Ντοκιμαντέρ",
  "genre.Drama": "Δράμα",
  "genre.Family": "Οικογενειακή",
  "genre.Fantasy": "Φαντασίας",
  "genre.History": "Ιστορική",
  "genre.Horror": "Τρόμου",
  "genre.Mystery": "Μυστηρίου",
  "genre.Romance": "Ρομαντική",
  "genre.Sci-Fi": "Επιστημονική φαντασία",
  "genre.Sport": "Αθλητική",
  "genre.Thriller": "Θρίλερ",
  "genre.War": "Πολεμική",
  "genre.Western": "Γουέστερν",
  "genre.Reality-TV": "Ριάλιτι",
  "genre.Talk-Show": "Talk show",
  "genre.Game-Show": "Τηλεπαιχνίδι",
  "OK: show/hide or add · Hold OK: favourite league, or send an added league back to the bank":
      "OK: εμφάνιση/απόκρυψη ή προσθήκη · Κρατήστε OK: αγαπημένο πρωτάθλημα ή επιστροφή ενός προστιθέμενου πρωταθλήματος στην τράπεζα",
  "Make favourite league": "Ορισμός ως αγαπημένο πρωτάθλημα",
  "Remove from favourite": "Αφαίρεση από αγαπημένο",
  "{tab} opens on it and its games come first in Live now":
      "Το {tab} ανοίγει σε αυτό και τα παιχνίδια του έρχονται πρώτα στα Ζωντανά τώρα",
  "Send back to the league bank": "Επιστροφή στην τράπεζα πρωταθλημάτων",
  "Favourite league": "Αγαπημένο πρωτάθλημα",
  "◀ ▶ tabs  ·  OK to watch  ·  Hold OK for stats  ·  Back to close":
      "◀ ▶ καρτέλες  ·  OK για προβολή  ·  Κρατήστε OK για στατιστικά  ·  Πίσω για κλείσιμο",
  "Click the game again or Enter: full screen  ·  Esc: stop":
      "Κλικ ξανά στο παιχνίδι ή Enter: πλήρης οθόνη  ·  Esc: διακοπή",
  "Click again: watch here  ·  Hold: pick the channel":
      "Κλικ ξανά: προβολή εδώ  ·  Παρατεταμένο: επιλογή καναλιού",
  "Movie genres": "Είδη ταινιών",
  "TV show genres": "Είδη σειρών",
  "Recently watched": "Πρόσφατα",
  "Clear recent searches": "Καθαρισμός πρόσφατων αναζητήσεων",
  // Data pool (player stream details, Settings > General)
  "Data pool": "Data pool",
  "Data pool display": "Εμφάνιση Data pool",
  "Press OK while a live channel plays to open a second card under the channel info with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Πατήστε OK ενώ παίζει ένα ζωντανό κανάλι για να ανοίξει μια δεύτερη κάρτα κάτω από τις πληροφορίες του καναλιού με τα στοιχεία της ροής: ανάλυση, καρέ ανά δευτερόλεπτο, codecs, bitrate, εκδόσεις ποιότητας, κομμάτια ήχου, buffer και HDR. Απενεργοποιημένο: το OK δείχνει μόνο τις πληροφορίες του καναλιού.",
  "Reading the stream…": "Ανάγνωση της ροής…",
  "Video": "Βίντεο",
  "Video bitrate": "Bitrate βίντεο",
  "Picture": "Εικόνα",
  "Quality variants": "Εκδόσεις ποιότητας",
  "One (not adaptive)": "Μία (όχι προσαρμοστική)",
  "Audio": "Ήχος",
  "Audio tracks": "Κομμάτια ήχου",
  "Stream": "Ροή",
  "Buffered": "Στο buffer",
  "{seconds} s": "{seconds} δ",
  "State": "Κατάσταση",
  "Buffering…": "Φόρτωση buffer…",
  "Playing for {time}": "Παίζει εδώ και {time}",
  "Paused": "Σε παύση",
  "Device HDR": "HDR συσκευής",
  "Not reported by the stream": "Δεν αναφέρεται από τη ροή",
  "Mono": "Μονοφωνικό",
  "Stereo": "Στερεοφωνικό",
  "Direct stream": "Άμεση ροή",
  "Yes": "Ναι",
  "No": "Όχι",
  "Stream bitrate": "Bitrate ροής",
  "Declared bitrate": "Δηλωμένο bitrate",
  "Dropped frames": "Χαμένα καρέ",
  "(measured)": "(μετρημένο)",
  "Measuring…": "Μέτρηση…",
  // Settings categories (left panel)
  "Playlists & guide": "Λίστες και οδηγός",
  "Your playlists and their logins, the TV guide (EPG) and the viewer profiles.":
      "Οι λίστες σας και τα στοιχεία σύνδεσής τους, ο οδηγός TV (EPG) και τα προφίλ.",
  "Everything the Media Hub uses: its add-on sources, online subtitles, Trakt & Simkl watch tracking and the optional TMDB key.":
      "Ό,τι χρησιμοποιεί το Media Hub: πηγές add-on, online υπότιτλοι, παρακολούθηση Trakt και Simkl και το προαιρετικό κλειδί TMDB.",
  "Interface": "Διεπαφή",
  "How the app looks and what it shows: theme, tabs, matching the TV's frame rate, the player's extras and reminders.":
      "Η εμφάνιση της εφαρμογής και τι δείχνει: θέμα, καρτέλες, ρυθμός καρέ της τηλεόρασης, έξτρα του player και υπενθυμίσεις.",
  "Hide Movies, TV Shows, Media Hub, Recordings or Multiview":
      "Απόκρυψη Ταινιών, Σειρών, Media Hub, Εγγραφών ή Multiview",
  "Fixes for the picture on some Fire TV sticks":
      "Διορθώσεις για την εικόνα σε ορισμένα Fire TV stick",
  "Dolby Atmos to your soundbar or receiver":
      "Dolby Atmos στο soundbar ή στον δέκτη σας",
  "Surround passthrough (Dolby Atmos)": "Απευθείας surround ήχος (Dolby Atmos)",
  "Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.":
      "Στέλνει τον ήχο Dolby Digital, Dolby Atmos και DTS αυτούσιο στο soundbar ή στον δέκτη σας (HDMI passthrough), ώστε να παίζει Atmos. Ανενεργό: η συσκευή μετατρέπει πρώτα αυτόν τον ήχο σε απλό στερεοφωνικό/5.1 και το Atmos χάνεται. Όταν είναι ενεργό, η ένταση αυτού του ήχου ρυθμίζεται μόνο από την τηλεόραση ή τον δέκτη, και αν δεν ακούτε τίποτα σε ένα κανάλι, απενεργοποιήστε το. Το Multiview χρησιμοποιεί πάντα απλό ήχο (εκεί το passthrough άφηνε τις σιγασμένες οθόνες να παίζουν). Ισχύει από το επόμενο κανάλι.",
  "Stream details when you press OK on a channel":
      "Λεπτομέρειες ροής όταν πατάτε OK σε ένα κανάλι",
  "One list for every playlist, or one per playlist":
      "Μία λίστα για όλες τις λίστες, ή μία ανά λίστα",
  "The connections tip when opening Multiview":
      "Η συμβουλή για τις συνδέσεις όταν ανοίγει το Multiview",
  "The \"Hold > to resume\" pill": "Η ένδειξη «Κρατήστε > για συνέχεια»",
  "Language and clock, what plays when the app starts, Fast startup, and clearing your history.":
      "Γλώσσα και ρολόι, τι παίζει στην εκκίνηση, Γρήγορη εκκίνηση και διαγραφή ιστορικού.",
  "App language and 24-hour clock": "Γλώσσα εφαρμογής και ρολόι 24 ωρών",
  "Resume the last channel, Fast startup":
      "Συνέχεια του τελευταίου καναλιού, Γρήγορη εκκίνηση",
  "Clear searches, channels, Continue Watching":
      "Διαγραφή αναζητήσεων, καναλιών, Συνέχεια παρακολούθησης",
  "Device & data": "Συσκευή και δεδομένα",
  "Move your whole setup to another device, keep a backup of it, and update VesperTV.":
      "Μεταφέρετε όλη τη ρύθμισή σας σε άλλη συσκευή, κρατήστε αντίγραφο ασφαλείας και ενημερώστε το VesperTV.",
  // Own live groups (Move to group)
  "Move to group…": "Μετακίνηση σε ομάδα…",
  "Move {name} to": "Μετακίνηση του {name} σε",
  "New group…": "Νέα ομάδα…",
  "Back to {group}": "Επιστροφή στο {group}",
  "New group": "Νέα ομάδα",
  "Group name": "Όνομα ομάδας",
  "{name} is now in {group}": "Το {name} είναι τώρα στο {group}",
  "Delete this group": "Διαγραφή αυτής της ομάδας",
  "{group} deleted. Its channels are back in their groups.":
      "Η ομάδα {group} διαγράφηκε. Τα κανάλια της επέστρεψαν στις ομάδες τους.",
  // Fast startup
  "Press Back to use the app now. Movies and TV Shows keep updating behind it.":
      "Πατήστε Πίσω για να χρησιμοποιήσετε την εφαρμογή τώρα. Οι Ταινίες και οι Σειρές συνεχίζουν να ενημερώνονται στο παρασκήνιο.",
  "Update while VesperTV is closed": "Ενημέρωση όταν το VesperTV είναι κλειστό",
  "The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Ο οδηγός και οι λίστες σας ενημερώνονται με το συνηθισμένο πρόγραμμα ακόμα και με την εφαρμογή κλειστή, ώστε να είναι έτοιμα όταν την ανοίξετε. Ορισμένες συσκευές το διακόπτουν σε αναμονή. Επίσης όταν το VesperTV μένει στην οθόνη χωρίς να το χρησιμοποιεί κανείς: ποτέ ενώ κάτι παίζει, εγγράφεται ή παίζει το V-Musik, ούτε για 30 λεπτά μετά το τηλεχειριστήριο.",
  "Update in the background": "Ενημέρωση στο παρασκήνιο",
  "When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.":
      "Όταν πρέπει να ενημερωθεί το περιεχόμενο, ανοίγει αμέσως η Ζωντανή τηλεόραση και οι Ταινίες και οι Σειρές ενημερώνονται στο παρασκήνιο. Συμπληρώνονται τα επόμενα λεπτά και το τηλεχειριστήριο μπορεί να φαίνεται πιο αργό μέχρι να τελειώσει. Ισχύει από την επόμενη εκκίνηση.",
  "Fast startup": "Γρήγορη εκκίνηση",
  "Ask before exiting": "Ερώτηση πριν την έξοδο",
  "Back on the first screen asks before leaving, so one Back too many doesn't close the app.":
      "Το Πίσω στην πρώτη οθόνη ρωτά πριν την έξοδο, ώστε ένα Πίσω παραπάνω να μην κλείνει την εφαρμογή.",
  "Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn't close the app.":
      "Το Menu στην πρώτη οθόνη δείχνει μια υπενθύμιση και ένα δεύτερο Menu πηγαίνει στην αρχική οθόνη του Apple TV, ώστε ένα Menu παραπάνω να μην κλείνει την εφαρμογή.",
  "Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.":
      "Ανοίγει την εφαρμογή χωρίς να περιμένει να φορτώσουν οι Ταινίες και οι Σειρές· συμπληρώνονται λίγα δευτερόλεπτα αργότερα. Για γρήγορες συσκευές — αφήστε το κλειστό σε παλιότερο αποκωδικοποιητή αν η εφαρμογή κλείνει μόνη της αμέσως μετά την εκκίνηση. Ισχύει από την επόμενη εκκίνηση.",
  // Group hold menu: New group
  "{group} created. Hold OK on a channel > Move to group… to add channels.":
      "Η ομάδα {group} δημιουργήθηκε. Κρατήστε OK σε ένα κανάλι > Μετακίνηση σε ομάδα… για να προσθέσετε κανάλια.",
  // Channel menu: Remove from group
  "Remove from {group}": "Αφαίρεση από το {group}",
  // Settings > Device & data > Send log
  "Send log": "Αποστολή αρχείου καταγραφής",
  "Send the app's log to the developer":
      "Στείλτε το αρχείο καταγραφής της εφαρμογής στον προγραμματιστή",
  "Sending...": "Αποστολή...",
  "Send again": "Αποστολή ξανά",
  "Log sent. Your code:": "Το αρχείο στάλθηκε. Ο κωδικός σας:",
  "Mention this code on Reddit or Discord with what happened, so the developer can find your log.":
      "Αναφέρετε αυτόν τον κωδικό στο Reddit ή στο Discord μαζί με ό,τι συνέβη, ώστε ο προγραμματιστής να βρει το αρχείο σας.",
  "Something not working? Send the app's log to the VesperTV developer. It holds what the app did recently (this session and the last one) and your device model, nothing else.":
      "Κάτι δεν λειτουργεί; Στείλτε το αρχείο καταγραφής της εφαρμογής στον προγραμματιστή του VesperTV. Περιέχει τι έκανε πρόσφατα η εφαρμογή (αυτή και την προηγούμενη συνεδρία) και το μοντέλο της συσκευής σας, τίποτα άλλο.",
  "Server addresses, user names, passwords and other private details are removed before sending.":
      "Διευθύνσεις διακομιστών, ονόματα χρήστη, κωδικοί και άλλα προσωπικά στοιχεία αφαιρούνται πριν την αποστολή.",
  "Too many logs sent from here. Try again in an hour.":
      "Στάλθηκαν πάρα πολλά αρχεία από εδώ. Δοκιμάστε ξανά σε μία ώρα.",
  "Couldn't send the log. Check the internet connection and try again.":
      "Δεν ήταν δυνατή η αποστολή. Ελέγξτε τη σύνδεση στο Internet και δοκιμάστε ξανά.",
  // Recordings (Sports Trak recording, Recordings tab)
  "Watch live": "Παρακολούθηση ζωντανά",
  "Play from the start": "Αναπαραγωγή από την αρχή",
  "What has been recorded so far": "Ό,τι έχει εγγραφεί μέχρι τώρα",
  "Stop recording": "Διακοπή εγγραφής",
  "Keeps what has been recorded": "Κρατά ό,τι έχει εγγραφεί",
  "Cancel recording": "Ακύρωση εγγραφής",
  "Delete recording": "Διαγραφή εγγραφής",
  "Frees {size}": "Ελευθερώνει {size}",
  "Removes it from the list": "Την αφαιρεί από τη λίστα",
  "Recordings": "Εγγραφές",
  "Recording every {team} game": "Εγγράφεται κάθε αγώνας της {team}",
  "Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.":
      "Δεν υπάρχουν εγγραφές ακόμα. Κρατήστε OK σε έναν αγώνα στο {tab} και επιλέξτε Εγγραφή, ή κρατήστε OK σε ένα ζωντανό κανάλι.",
  "Recording now": "Εγγράφεται τώρα",
  "Recorded": "Εγγεγραμμένα",
  "{used} of {cap} GB used": "{used} από {cap} GB σε χρήση",
  "{size} in the network folder": "{size} στον φάκελο δικτύου",
  "Copy to this device": "Αντιγραφή σε αυτή τη συσκευή",
  "{size}, to watch without the network": "{size}, για προβολή χωρίς δίκτυο",
  "Play from the network folder": "Αναπαραγωγή από τον φάκελο δικτύου",
  "Copying to this device. It shows under Downloading.":
      "Αντιγραφή σε αυτή τη συσκευή. Εμφανίζεται στην ενότητα «Γίνεται λήψη».",
  "On the network folder": "Στον φάκελο δικτύου",
  "Looking in the network folder…": "Αναζήτηση στον φάκελο δικτύου…",
  "The network folder can't be reached: {reason}":
      "Ο φάκελος δικτύου δεν είναι προσβάσιμος: {reason}",
  "Nothing new there. Downloads and recordings that another device saves there show up here.":
      "Τίποτα νέο. Οι λήψεις και οι εγγραφές που αποθηκεύει εκεί άλλη συσκευή εμφανίζονται εδώ.",
  "Save only": "Μόνο αποθήκευση",
  "Saved. Its files show in Recordings; this device keeps saving to itself.":
      "Αποθηκεύτηκε. Τα αρχεία του εμφανίζονται στις Εγγραφές· αυτή η συσκευή συνεχίζει να αποθηκεύει στον εαυτό της.",
  "Taking a tablet on a trip? Set up the same folder on it with Save only, then copy what the TV saved there: Recordings > On the network folder.":
      "Tablet σε ταξίδι; Ρυθμίστε τον ίδιο φάκελο με Μόνο αποθήκευση και αντιγράψτε ό,τι αποθήκευσε εκεί η TV: Εγγραφές > Στον φάκελο δικτύου.",
  "The file is no longer in the network folder":
      "Το αρχείο δεν υπάρχει πια στον φάκελο δικτύου",
  "REC · {size}": "REC · {size}",
  "Waiting for a channel": "Αναμονή για κανάλι",
  "Interrupted · {size}": "Διακόπηκε · {size}",
  "Missed": "Χάθηκε",
  "Failed": "Απέτυχε",
  "Live channel": "Ζωντανό κανάλι",
  "Start early: {min} min": "Έναρξη νωρίτερα: {min} λεπτά",
  "Before a show's or game's scheduled start":
      "Πριν από την προγραμματισμένη έναρξη μιας εκπομπής ή ενός αγώνα",
  "Keep recording: {min} min": "Συνέχιση εγγραφής: {min} λεπτά",
  "After a show's or game's scheduled end, for overtime and late programmes. Ends sooner when another recording needs the connection.":
      "Μετά την προγραμματισμένη λήξη μιας εκπομπής ή ενός αγώνα, για παρατάσεις και καθυστερήσεις. Τελειώνει νωρίτερα όταν μια άλλη εγγραφή χρειάζεται τη σύνδεση.",
  "Space for recordings: {gb} GB": "Χώρος για εγγραφές: {gb} GB",
  "{used} used. Recording stops when this is full or the storage has less than 1 GB left.":
      "{used} σε χρήση. Η εγγραφή σταματά όταν γεμίσει ή μείνει λιγότερο από 1 GB.",
  "Save recordings to": "Αποθήκευση εγγραφών σε",
  "USB drive / SD card": "USB / κάρτα SD",
  "This device": "Αυτή η συσκευή",
  "{free} free of {total}": "{free} ελεύθερα από {total}",
  "Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.":
      "Συνδέστε USB ή κάρτα SD για εγγραφή εκεί. Οι εγγραφές σε αυτή τη συσκευή διαγράφονται αν απεγκατασταθεί το VesperTV.",
  "Recording in progress": "Εγγραφή σε εξέλιξη",
  "{title} is recording on {channel}. Your playlist allows one connection, so playing another of its channels stops the recording.":
      "Το {title} εγγράφεται στο {channel}. Η λίστα σας επιτρέπει μία σύνδεση, οπότε η αναπαραγωγή άλλου καναλιού της σταματά την εγγραφή.",
  "Recording cancelled": "Η εγγραφή ακυρώθηκε",
  "Not enough free space to record": "Δεν υπάρχει αρκετός χώρος για εγγραφή",
  "Recording {title}": "Εγγραφή: {title}",
  "{title} will be recorded": "Το {title} θα εγγραφεί",
  "No longer recording every {team} game":
      "Οι αγώνες της {team} δεν εγγράφονται πια",
  "Every {team} game will be recorded": "Κάθε αγώνας της {team} θα εγγράφεται",
  "Waiting for a channel in the guide": "Αναμονή για κανάλι στον οδηγό",
  "Record": "Εγγραφή",
  "{channel} · starts now": "{channel} · ξεκινά τώρα",
  "{channel} · from {time}": "{channel} · από τις {time}",
  "Stop recording every {team} game": "Διακοπή εγγραφής κάθε αγώνα της {team}",
  "Record every {team} game": "Εγγραφή κάθε αγώνα της {team}",
  "Recordings already made are kept": "Οι εγγραφές που έγιναν διατηρούνται",
  "One team at a time, on the channel {tab} picks":
      "Μία ομάδα τη φορά, στο κανάλι που επιλέγει το {tab}",
  "Replaces {team}": "Αντικαθιστά την {team}",
  "Recording stopped": "Η εγγραφή σταμάτησε",
  "Margins, space and where recordings are saved":
      "Περιθώρια, χώρος και θέση αποθήκευσης",
  "Record until the show ends": "Εγγραφή μέχρι το τέλος της εκπομπής",
  "Record until I stop it": "Εγγραφή μέχρι να τη σταματήσω",
  "Keeps going across shows (4 hours at most)":
      "Συνεχίζει από εκπομπή σε εκπομπή (έως 4 ώρες)",
  "{title} · stops at {time}": "{title} · σταματά στις {time}",
  "No guide for this channel: stops after 2 hours":
      "Χωρίς οδηγό για αυτό το κανάλι: σταματά μετά από 2 ώρες",
  // Media Hub: Ready tag / Debrid accounts
  "Cleared": "Διαγράφηκε",
  "Saved — key verified ✓": "Αποθηκεύτηκε — το κλειδί επαληθεύτηκε ✓",
  "Saved, but {service} rejected the key — double-check it":
      "Αποθηκεύτηκε, αλλά το {service} απέρριψε το κλειδί — ελέγξτε το",
  "This page doesn't add movies or shows":
      "Αυτή η σελίδα δεν προσθέτει ταινίες ή σειρές",
  "Open Media Hub sources": "Άνοιγμα πηγών Media Hub",
  "What these keys do": "Τι κάνουν αυτά τα κλειδιά",
  "Only for the \"Ready\" tag. Add content in Media Hub sources":
      "Μόνο για την ετικέτα «Έτοιμο». Περιεχόμενο προσθέτετε στις Πηγές Media Hub",
  // Sports Trak: League bank heading for college conferences
  "College": "Κολεγιακά",
  // Settings > General > Support VesperTV
  "Support VesperTV": "Υποστηρίξτε το VesperTV",
  "How you can help": "Πώς μπορείτε να βοηθήσετε",
  "VesperTV is free and always will be: no ads, no tracking, no paid features. The support page shows how you can help pay for the server, the website and development.":
      "Το VesperTV είναι δωρεάν και θα είναι πάντα: χωρίς διαφημίσεις, χωρίς παρακολούθηση, χωρίς επί πληρωμή λειτουργίες. Η σελίδα υποστήριξης δείχνει πώς μπορείτε να βοηθήσετε να καλυφθούν ο διακομιστής, ο ιστότοπος και η ανάπτυξη.",
  "Supporting is a thank-you, never a paywall: everyone gets the same app.":
      "Η υποστήριξη είναι ένα ευχαριστώ, ποτέ πληρωμή για πρόσβαση: όλοι έχουν την ίδια εφαρμογή.",
  // Settings > General > Remote tips
  "Language and clock, what plays when the app starts, Fast startup, your Home wallpaper, clearing your history, and remote tips.":
      "Γλώσσα και ρολόι, τι παίζει στην εκκίνηση, Γρήγορη εκκίνηση, η ταπετσαρία της αρχικής σας, διαγραφή ιστορικού και συμβουλές τηλεχειριστηρίου.",
  "Remote tips": "Συμβουλές τηλεχειριστηρίου",
  "Every hold menu and shortcut, on your phone":
      "Κάθε μενού παρατεταμένου πατήματος και συντόμευση, στο κινητό σας",
  "Every hold menu and remote shortcut, on one page: hold OK on channels, groups and posters, the side panel on ← in full screen, Multiview, Sports Trak and more.":
      "Κάθε μενού παρατεταμένου πατήματος και συντόμευση του τηλεχειριστηρίου σε μία σελίδα: κρατήστε πατημένο το OK σε κανάλια, ομάδες και αφίσες, το πλαϊνό πάνελ με ← σε πλήρη οθόνη, Multiview, Sports Trak και άλλα.",
  "Scan with your phone, or open": "Σαρώστε με το κινητό σας ή ανοίξτε",
  "Open": "Άνοιγμα",
  "The basics: hold OK (about half a second) opens a menu almost everywhere. Back always steps out one level. OK twice on a channel = full screen.":
      "Τα βασικά: κρατώντας πατημένο το OK (περίπου μισό δευτερόλεπτο) ανοίγει μενού σχεδόν παντού. Το Πίσω βγαίνει πάντα ένα επίπεδο. OK δύο φορές σε κανάλι = πλήρης οθόνη.",
  "Fetching…": "Λήψη…",
  // Media Hub: list-only sources
  "Plays through your other sources": "Αναπαράγεται μέσω των άλλων πηγών σας",
  // Search: Media Hub results
  "Search Live TV, Movies, TV Shows & the Media Hub":
      "Αναζήτηση σε ζωντανή TV, ταινίες, σειρές και στο Media Hub",
  // Player: what an unreadable link really served
  "This file's format can't be played here. Try another stream (an MKV or MP4 one).":
      "Η μορφή αυτού του αρχείου δεν μπορεί να αναπαραχθεί εδώ. Δοκιμάστε άλλη ροή (MKV ή MP4).",
  "Your source sent a message instead of the video:":
      "Η πηγή σας έστειλε μήνυμα αντί για το βίντεο:",
  "Check your source (plan limits, active downloads), or pick another stream.":
      "Ελέγξτε την πηγή (όρια πακέτου, ενεργές λήψεις) ή επιλέξτε άλλη ροή.",
  // Media Hub: import add-ons (pasted links, Stremio)
  "Added to the Media Hub: {names}": "Προστέθηκε στο Media Hub: {names}",
  "Added to subtitle add-ons: {names}":
      "Προστέθηκε στα πρόσθετα υποτίτλων: {names}",
  "Already added: {names}": "Έχει ήδη προστεθεί: {names}",
  "Not usable in VesperTV: {names}":
      "Δεν χρησιμοποιείται στο VesperTV: {names}",
  "Couldn't reach: {names}": "Δεν ήταν δυνατή η πρόσβαση: {names}",
  "On your phone, scan the code or open":
      "Στο κινητό σας, σαρώστε τον κωδικό ή ανοίξτε",
  "Code": "Κωδικός",
  "Add {n} add-ons": "Προσθήκη {n} πρόσθετων",
  "Already added": "Έχει ήδη προστεθεί",
  "Can't play in VesperTV": "Δεν μπορεί να αναπαραχθεί στο VesperTV",
  "Several links at once work too.": "Λειτουργούν και πολλοί σύνδεσμοι μαζί.",
  "{n} links checked": "Ελέγχθηκαν {n} σύνδεσμοι",
  // Data pool on movies / episodes
  "Press OK while a channel, movie or episode plays to open a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.":
      "Πατήστε OK ενώ παίζει κανάλι, ταινία ή επεισόδιο για να ανοίξει μια κάρτα με τις λεπτομέρειες της ροής: ανάλυση, καρέ ανά δευτερόλεπτο, codecs, bitrate, παραλλαγές ποιότητας, κομμάτια ήχου, buffer και HDR. Απενεργοποιημένο: το OK δείχνει μόνο τις πληροφορίες του καναλιού.",
  "Stream details when you press OK while watching":
      "Λεπτομέρειες ροής όταν πατάτε OK κατά την προβολή",
  // CFL official feed
  'East Division': 'Ανατολική περιφέρεια',
  'West Division': 'Δυτική περιφέρεια',
  'Score unavailable': 'Μη διαθέσιμο σκορ',
  'Passing yards': 'Γιάρδες πάσας',
  'Rushing yards': 'Γιάρδες τρεξίματος',
  'Net offence': 'Καθαρή επίθεση',
  'First downs': 'Πρώτα down',
  'Sacks': 'Sack',
  '2nd down conversions': 'Μετατροπές 2ου down',
  'Turnovers': 'Απώλειες κατοχής',
  'Penalties (yards)': 'Ποινές (γιάρδες)',
  'Field goals': 'Field goals',
  'Time of possession': 'Χρόνος κατοχής',
  'Punting': 'Punt',
  'Kickoffs': 'Kickoff',
  'Kickoff returns': 'Επιστροφές kickoff',
  'Punt returns': 'Επιστροφές punt',

  "Pick channels myself": "Επιλογή καναλιών",
  "All groups": "Όλες οι ομάδες",
  "{count} selected": "{count} επιλεγμένα",
  "Select results": "Επιλογή αποτελεσμάτων",
  "Clear results": "Αποεπιλογή αποτελεσμάτων",
  "Browse all channels": "Περιήγηση σε όλα τα κανάλια",
  "My sports channels": "Τα αθλητικά μου κανάλια",
  "List name": "Όνομα λίστας",
  "Add to list": "Προσθήκη στη λίστα",
  "Create list": "Δημιουργία λίστας",
  "Edit list": "Επεξεργασία λίστας",
  "Versions": "Εκδόσεις",
  "My lists": "Οι λίστες μου",
  "League networks": "Κανάλια πρωταθλημάτων",
  "Sports networks": "Αθλητικά κανάλια",
  "Regional channels": "Περιφερειακά κανάλια",
  "Channels": "Κανάλια",
  "Games": "Αγώνες",
  "Use a playlist group": "Χρήση ομάδας λίστας αναπαραγωγής",
  "Rename list": "Μετονομασία λίστας",
  "Delete list": "Διαγραφή λίστας",

  "Filters": "Φίλτρα",
  "Edit tags": "Επεξεργασία ετικετών",
  "Country": "Χώρα",
  "Network": "Δίκτυο",
  "Sport": "Άθλημα",
  "League": "Πρωτάθλημα",
  "Group": "Ομάδα",
  "Unknown": "Άγνωστο",
  "Clear all": "Εκκαθάριση όλων",
  "Keep this list updated": "Διατήρηση ενημερωμένης λίστας",
  "Comma-separated tags": "Ετικέτες χωρισμένες με κόμματα",
  "Add sources": "Προσθήκη πηγών",
  "More sources": "Περισσότερες πηγές",
  "Your added source": "Η πηγή που προσθέσατε",
  "This game": "Αυτός ο αγώνας",
  "hockey": "Χόκεϊ",
  "basketball": "Μπάσκετ",
  "football": "Αμερικανικό ποδόσφαιρο",
  "soccer": "Ποδόσφαιρο",
  "baseball": "Μπέιζμπολ",
  "tennis": "Τένις",
  "golf": "Γκολφ",
  "racing": "Μηχανοκίνητος αθλητισμός",

  "Trailer": "Τρέιλερ",
  "Cast": "Ηθοποιοί",
  "Unable to open trailer": "Δεν ήταν δυνατό το άνοιγμα του τρέιλερ",
  "Next episode airs {date}": "Το επόμενο επεισόδιο προβάλλεται στις {date}",
  "Next episode: {code} · {date}": "Επόμενο επεισόδιο: {code} · {date}",
  "YouTube playback needs Android System WebView or Microsoft Edge WebView2.":
      "Η αναπαραγωγή YouTube απαιτεί Android System WebView ή Microsoft Edge WebView2.",
  "YouTube could not play this video ({code}).":
      "Το YouTube δεν μπορεί να αναπαράγει αυτό το βίντεο ({code}).",
  "Open in YouTube": "Άνοιγμα στο YouTube",
  "Back 10 seconds": "Πίσω 10 δευτερόλεπτα",
  "Forward 10 seconds": "Μπροστά 10 δευτερόλεπτα",
  "Play / pause": "Αναπαραγωγή / παύση",
  "Mark season watched": "Σήμανση σεζόν ως προβληθείσας",
  "Mark season unwatched": "Σήμανση σεζόν ως μη προβληθείσας",
  "Season {season} marked as watched":
      "Η σεζόν {season} σημάνθηκε ως προβληθείσα",
  "Season {season} marked as unwatched":
      "Η σεζόν {season} σημάνθηκε ως μη προβληθείσα",
  "Colour": "Χρώμα",
  "Kids profile": "Παιδικό προφίλ",
  "Photo": "Φωτογραφία",
  "Profile": "Προφίλ",
  "Actions": "Ενέργειες",
  "Active": "Ενεργό",
  "Kids & PIN": "Παιδιά και PIN",
  "Scan with your phone to add a photo":
      "Σαρώστε με το τηλέφωνό σας για προσθήκη φωτογραφίας",
  "Choose a photo": "Επιλογή φωτογραφίας",
  "Remove photo": "Αφαίρεση φωτογραφίας",
  "Choose a photo and tap Send to TV.":
      "Επιλέξτε φωτογραφία και πατήστε Αποστολή στην TV.",
  "Your photo appears here automatically.":
      "Η φωτογραφία εμφανίζεται εδώ αυτόματα.",
  "Could not read photo. Choose a JPEG or PNG under 2 MB.":
      "Αδυναμία ανάγνωσης φωτογραφίας. Επιλέξτε JPEG ή PNG μικρότερο από 2 MB.",
  "Could not save profile. Try again.":
      "Αδυναμία αποθήκευσης προφίλ. Δοκιμάστε ξανά.",
  "Watch history": "Ιστορικό προβολής",
  "Hidden groups and channels": "Κρυφές ομάδες και κανάλια",
  "Home rows layout": "Διάταξη σειρών αρχικής",
  "What should this profile get from Main?":
      "Τι να αντιγραφεί από το Κύριο προφίλ;",
  "Copies are independent. Playlists, accounts and device settings stay shared.":
      "Τα αντίγραφα είναι ανεξάρτητα. Λίστες, λογαριασμοί και ρυθμίσεις συσκευής παραμένουν κοινά.",
  "Everything": "Όλα",
  "None": "Κανένα",
  "Save name": "Αποθήκευση ονόματος",
  "Saving…": "Αποθήκευση…",
  "Profile restrictions are fixed when the profile is created.":
      "Οι περιορισμοί ορίζονται κατά τη δημιουργία του προφίλ.",
  "{n} groups allowed": "{n} επιτρεπόμενες ομάδες",
  "{groups} groups hidden · {channels} channels hidden":
      "{groups} κρυφές ομάδες · {channels} κρυφά κανάλια",
  "Main cannot be deleted": "Το Κύριο προφίλ δεν μπορεί να διαγραφεί",
  "Hold OK on a profile to edit it. Hold OK on a season to mark it watched or unwatched.":
      "Κρατήστε OK σε προφίλ για επεξεργασία ή σε σεζόν για σήμανση ως προβληθείσας ή μη.",
  'Coming soon': 'Προσεχώς',
  "Expand": "Ανάπτυξη",
  "Fill the screen with the Timeline guide":
      "Γεμίστε την οθόνη με τον οδηγό προγράμματος",
  "Channel numbers": "Αριθμοί καναλιών",
  "Show a number before each channel in the guide.":
      "Εμφάνιση αριθμού πριν από κάθε κανάλι στον οδηγό.",
  "Long channel names on two lines": "Μεγάλα ονόματα καναλιών σε δύο γραμμές",
  "Channel names that don't fit go on a second line in the guide.":
      "Τα ονόματα καναλιών που δεν χωράνε συνεχίζουν σε δεύτερη γραμμή στον οδηγό.",
  "Programme details in the guide": "Λεπτομέρειες προγράμματος στον οδηγό",
  "Stay on a programme for 1 second to see its description under it.":
      "Μείνετε 1 δευτερόλεπτο σε ένα πρόγραμμα για να δείτε την περιγραφή του από κάτω.",
  "The live channel fills the screen behind a see-through guide":
      "Το ζωντανό κανάλι γεμίζει την οθόνη πίσω από έναν ημιδιαφανή οδηγό",
  "Source: {source}": "Πηγή: {source}",
  "File size: {size}": "Μέγεθος αρχείου: {size}",
  "File size unavailable": "Μη διαθέσιμο μέγεθος αρχείου",

  // Automatic detail trailers.
  "Automatic trailers": "Αυτόματα τρέιλερ",
  "Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.":
      "Αυτόματη αναπαραγωγή με ήχο των διαθέσιμων τρέιλερ στις σελίδες ταινιών και σειρών IPTV και Media Hub.",
  "Trailers": "Τρέιλερ",
  "Play trailers automatically on movie and show pages":
      "Αυτόματη αναπαραγωγή τρέιλερ στις σελίδες ταινιών και σειρών",
  "Trailers on Media Hub cards": "Τρέιλερ στις κάρτες του Media Hub",
  "Resting on a title in Media Hub's rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide).":
      "Όταν μένετε σε έναν τίτλο στις σειρές και τις συλλογές του Media Hub, η κάρτα του μεγαλώνει και παίζει το τρέιλερ, με ήχο (Επέκταση συλλογής: με τις Αφίσες στο Φαρδιές).",
  "Remove \"{title}\" from history?":
      "Να αφαιρεθεί το «{title}» από το ιστορικό;",
  "Import from storage": "Εισαγωγή από αποθηκευτικό μέσο",
  "Add M3U playlists and Media Hub sources from USB or external storage":
      "Προσθήκη λιστών M3U και πηγών Media Hub από USB ή εξωτερικό μέσο",
  "Choose a folder": "Επιλογή φακέλου",
  // Add Playlist > File (2026-12-05).
  "This file is empty.": "Αυτό το αρχείο είναι κενό.",
  "This file is too big (over {mb} MB).":
      "Αυτό το αρχείο είναι πολύ μεγάλο (πάνω από {mb} MB).",
  "This file is one stream (HLS), not a list of channels.":
      "Αυτό το αρχείο είναι μία ροή (HLS), όχι λίστα καναλιών.",
  "This is not a channel playlist. Choose an M3U file.":
      "Αυτή δεν είναι λίστα καναλιών. Επιλέξτε ένα αρχείο M3U.",
  "All files": "Όλα τα αρχεία",
  "Send it from your phone": "Στείλτε το από το κινητό σας",
  "Scan this code with your phone on the same Wi-Fi as this TV and pick the playlist file there (Downloads, Google Drive, iCloud…). It comes straight to this TV, not through the internet.":
      "Σαρώστε αυτόν τον κωδικό με το κινητό σας στο ίδιο Wi-Fi με αυτή την τηλεόραση και διαλέξτε εκεί το αρχείο της λίστας (Λήψεις, Google Drive, iCloud…). Έρχεται κατευθείαν σε αυτή την τηλεόραση, όχι μέσω διαδικτύου.",
  "No network address found. Connect this TV to your Wi-Fi or network, then try again.":
      "Δεν βρέθηκε διεύθυνση δικτύου. Συνδέστε αυτή την τηλεόραση στο Wi-Fi ή στο δίκτυό σας και δοκιμάστε ξανά.",
  "Pick the playlist file and tap Send to TV.":
      "Διαλέξτε το αρχείο της λίστας και πατήστε Send to TV.",
  "Check the name here, then press Add Playlist.":
      "Ελέγξτε εδώ το όνομα και μετά πατήστε Προσθήκη λίστας.",
  "Receiving… {size}": "Λήψη… {size}",
  "Received {name}. Send another file to replace it.":
      "Λήφθηκε το {name}. Στείλτε άλλο αρχείο για να το αντικαταστήσετε.",
  "This device has no file picker. Send the file from your phone instead.":
      "Αυτή η συσκευή δεν έχει επιλογέα αρχείων. Στείλτε το αρχείο από το κινητό σας.",
  "Could not read this file.": "Δεν ήταν δυνατή η ανάγνωση αυτού του αρχείου.",
  "Received {name} from your phone. Check the name, then press Add Playlist.":
      "Λήφθηκε το {name} από το κινητό σας. Ελέγξτε το όνομα και μετά πατήστε Προσθήκη λίστας.",
  "Playlist file": "Αρχείο λίστας",
  "Copying the file…": "Αντιγραφή του αρχείου…",
  "Current file: {name}": "Τρέχον αρχείο: {name}",
  "No file chosen yet.": "Δεν έχει επιλεγεί αρχείο ακόμη.",
  "Choose a file": "Επιλογή αρχείου",
  "Choose another file": "Επιλογή άλλου αρχείου",
  "The playlist stays on this device: Sync leaves it out, Transfer and backups take it along. Update Content reads this copy again; for a newer file, choose it again.":
      "Η λίστα μένει σε αυτή τη συσκευή: ο Συγχρονισμός την αφήνει έξω, η Μεταφορά και τα αντίγραφα ασφαλείας την παίρνουν μαζί τους. Η Ενημέρωση περιεχομένου διαβάζει ξανά αυτό το αντίγραφο· για νεότερο αρχείο, επιλέξτε το ξανά.",
  "Choose a playlist file first.": "Επιλέξτε πρώτα ένα αρχείο λίστας.",
  "The file is gone. Choose it again.":
      "Το αρχείο δεν υπάρχει πια. Επιλέξτε το ξανά.",
  "File": "Αρχείο",
  "On this device only: Sync leaves it out. Update Content reads this copy again; for a newer file, choose it again.":
      "Μόνο σε αυτή τη συσκευή: ο Συγχρονισμός την αφήνει έξω. Η Ενημέρωση περιεχομένου διαβάζει ξανά αυτό το αντίγραφο· για νεότερο αρχείο, επιλέξτε το ξανά.",
  "Choose the file again": "Επιλογή του αρχείου ξανά",
  "The playlist file is no longer on this device. Choose it again in Playlist Manager.":
      "Το αρχείο της λίστας δεν είναι πια σε αυτή τη συσκευή. Επιλέξτε το ξανά στη Διαχείριση λιστών.",
  "Page does not open on the phone? A VPN on this TV can block it: turn the VPN off while you send the file.":
      "Η σελίδα δεν ανοίγει στο κινητό; Ένα VPN σε αυτή την τηλεόραση μπορεί να τη μπλοκάρει: απενεργοποίησε το VPN όσο στέλνεις το αρχείο.",
  "Import from storage?": "Εισαγωγή από αποθηκευτικό μέσο;",
  "Import": "Εισαγωγή",
  "Import \"{name}\"? M3U playlists and included Media Hub sources are added without replacing your current setup.":
      "Εισαγωγή του «{name}»; Οι λίστες M3U και οι πηγές Media Hub προστίθενται χωρίς αντικατάσταση της τρέχουσας διαμόρφωσης.",
  "Import M3U playlists and Media Hub source links from USB, SD card or external storage. Choose M3U/M3U8 playlists or TXT/JSON source files.":
      "Εισαγάγετε λίστες M3U και συνδέσμους πηγών Media Hub από USB, κάρτα SD ή εξωτερικό μέσο. Επιλέξτε λίστες M3U/M3U8 ή αρχεία πηγών TXT/JSON.",
  "Could not read this storage location. Use Choose a folder to grant access.":
      "Δεν ήταν δυνατή η ανάγνωση. Χρησιμοποιήστε Επιλογή φακέλου για παραχώρηση πρόσβασης.",
  "No folder picker on this device. Browse the storage devices below instead.":
      "Αυτή η συσκευή δεν διαθέτει επιλογέα φακέλων. Περιηγηθείτε στα παρακάτω αποθηκευτικά μέσα.",
  "No playlists or source files in this folder.":
      "Δεν υπάρχουν λίστες ή αρχεία πηγών σε αυτόν τον φάκελο.",
  "Imported {items} playlist items and {sources} Media Hub sources. {existing} sources already existed; {failed} could not be reached.":
      "Εισήχθησαν {items} στοιχεία λιστών και {sources} πηγές Media Hub. {existing} πηγές υπήρχαν ήδη· δεν ήταν δυνατή η σύνδεση με {failed}.",
  "Could not import this file. Choose an M3U channel playlist or a TXT/JSON file containing Media Hub manifest links.":
      "Δεν ήταν δυνατή η εισαγωγή. Επιλέξτε λίστα καναλιών M3U ή αρχείο TXT/JSON με συνδέσμους manifest του Media Hub.",
  "Hide profiles": "Απόκρυψη προφίλ",
  "Hides the profiles row on Home.":
      "Αποκρύπτει τη σειρά προφίλ στην αρχική σελίδα.",
  "Mini player on Home": "Μίνι player στην αρχική",
  "OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.":
      "Το OK σε μια ζωντανή κάρτα την παίζει πάνω δεξιά στην αρχική, το OK ξανά την ανοίγει σε πλήρη οθόνη (με την Προεπισκόπηση με επισήμανση ενεργή, η κάρτα όπου σταματάτε παίζει μόνη της). Το Αναπαραγωγή/Παύση ή το παρατεταμένο OK τη σταματά.",
  "Stop mini player": "Διακοπή μίνι player",
  "Turn off the mini player": "Απενεργοποίηση μίνι player",
  "Turn on the mini player": "Ενεργοποίηση μίνι player",
  "Preferred audio language": "Προτιμώμενη γλώσσα ήχου",
  "Preferred subtitle language": "Προτιμώμενη γλώσσα υποτίτλων",
  "Source default": "Προεπιλογή πηγής",
  "Movies and episodes use these languages when available. Your manual track choices take priority when resuming.":
      "Οι ταινίες και τα επεισόδια χρησιμοποιούν αυτές τις γλώσσες όταν είναι διαθέσιμες. Οι χειροκίνητες επιλογές κομματιών έχουν προτεραιότητα στη συνέχιση.",
  "Playback": "Αναπαραγωγή",
  "Frame rate & resolution": "Ρυθμός καρέ και ανάλυση",
  "Video, audio, subtitles, trailers and player behaviour.":
      "Βίντεο, ήχος, υπότιτλοι, τρέιλερ και συμπεριφορά του προγράμματος αναπαραγωγής.",
  "Theme, tabs, favourites and how the app looks.":
      "Θέμα, καρτέλες, αγαπημένα και εμφάνιση της εφαρμογής.",
  "Audio languages, subtitles and surround sound":
      "Γλώσσες ήχου, υπότιτλοι και ήχος surround",
  "Media Hub playback": "Αναπαραγωγή Media Hub",
  "Default stream selection for movies and episodes":
      "Προεπιλεγμένη επιλογή ροής για ταινίες και επεισόδια",
  "Boxing": "Πυγμαχία",
  "Stream sources": "Πηγές ροής",
  "Up/Down: browse · OK: switch · Back: close":
      "Πάνω/Κάτω: περιήγηση · OK: αλλαγή · Πίσω: κλείσιμο",
  "Could not load stream sources.": "Δεν ήταν δυνατή η φόρτωση των πηγών ροής.",
  "Could not switch stream. Try another source.":
      "Δεν ήταν δυνατή η αλλαγή ροής. Δοκιμάστε άλλη πηγή.",
  "Current stream": "Τρέχουσα ροή",
  "Size unknown": "Άγνωστο μέγεθος",
  "View source URL": "Προβολή URL πηγής",
  "Source URL": "URL πηγής",
  "Copy URL": "Αντιγραφή URL",
  "URL copied": "Το URL αντιγράφηκε",
  "Goals alert": "Ειδοποίηση γκολ",
  "Score alerts for My Teams on any screen":
      "Ειδοποιήσεις σκορ για τις Ομάδες μου σε κάθε οθόνη",
  "Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.":
      "Εμφάνιση ειδοποίησης πάνω αριστερά όταν σκοράρει ομάδα στις Ομάδες μου. Οι ειδοποιήσεις ακολουθούν τις ενημερώσεις σκορ και παύουν όταν τα σκορ είναι κρυφά.",
  "{team} scored!": "Η ομάδα {team} σκόραρε!",
  "{first} {firstScore} – {secondScore} {second}":
      "{first} {firstScore} – {secondScore} {second}",
  'Catch-up is not available for this channel.':
      'Το catch-up δεν είναι διαθέσιμο για αυτό το κανάλι.',
  'This programme is not available in catch-up.':
      'Αυτή η εκπομπή δεν είναι διαθέσιμη σε catch-up.',
  "Hide Catch-up group": "Απόκρυψη ομάδας Catch-up",
  "Removes the TV tab's Catch-up row (every channel you can replay).":
      "Αφαιρεί τη γραμμή Catch-up από την καρτέλα TV (όλα τα κανάλια με επανάληψη).",
  "No channels with catch-up.": "Κανένα κανάλι με catch-up.",
  "Catch-up playlists": "Λίστες catch-up",
  "Hidden here · {n} channels": "Κρυφή εδώ · {n} κανάλια",
  'Catch-up': 'Catch-up',
  'Previous programme': 'Προηγούμενη εκπομπή',
  'Next programme': 'Επόμενη εκπομπή',
  'Watch from the start': 'Παρακολούθηση από την αρχή',
  '{time} behind live': '{time} πίσω από το ζωντανό',
  'Back to live': 'Επιστροφή στο ζωντανό',
  'Catch-up {time}': 'Catch-up {time}',
  'Now': 'Τώρα',
  "Refined finish": "Εκλεπτυσμένο φινίρισμα",
  "Glossy surfaces, reflections and blur. Uses more graphics resources.":
      "Γυαλιστερές επιφάνειες, αντανακλάσεις και θόλωση. Χρησιμοποιεί περισσότερους πόρους γραφικών.",
  "Video HDR": "HDR βίντεο",
  "Decoder HDR": "HDR αποκωδικοποιητή",
  "Unknown / not reported": "Άγνωστο / δεν αναφέρεται",
  "{format} (stream)": "{format} (ροή)",
  "{format} (decoder)": "{format} (αποκωδικοποιητής)",
  "File size": "Μέγεθος αρχείου",

  // Match-specific score alerts.
  "Remove goals alert for {league}": "Κατάργηση ειδοποιήσεων γκολ για {league}",
  "Goals alert for all of {league}": "Ειδοποιήσεις γκολ για όλη τη {league}",
  "Notify me of every goal in this league (while VesperTV is open). Hide scores pauses alerts.":
      "Ειδοποίησέ με για κάθε γκολ αυτής της λίγκας (όταν το VesperTV είναι ανοιχτό). Η απόκρυψη σκορ θέτει σε παύση τις ειδοποιήσεις.",
  "Watch game button": "Κουμπί Δες τον αγώνα",
  "A reminded game offers Watch game in the player at kickoff":
      "Ένας αγώνας με υπενθύμιση προσφέρει Δες τον αγώνα στο πρόγραμμα αναπαραγωγής στην έναρξη",
  "When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.":
      "Όταν ένας αγώνας με υπενθύμιση πρόκειται να ξεκινήσει, ένα κουμπί Δες τον αγώνα εμφανίζεται στο πρόγραμμα αναπαραγωγής για 10 λεπτά. Πατήστε Πάνω από τη γραμμή αναπαραγωγής για να το φτάσετε και OK για να αλλάξετε στον αγώνα στο καλύτερο κανάλι του. Ορίστε υπενθύμιση κρατώντας OK στον αγώνα. Το {app} πρέπει να είναι ανοιχτό. Αποθηκεύεται για αυτό το προφίλ.",
  "Watch game": "Δες τον αγώνα",
  // The player's Game stats option and Sports Trak's game menu (2026-12-05).
  "Game stats": "Στατιστικά αγώνα",
  "When the next episode starts by itself":
      "Πότε ξεκινά μόνο του το επόμενο επεισόδιο",
  "Play the next episode": "Αναπαραγωγή επόμενου επεισοδίου",
  "30 seconds before the end": "30 δευτερόλεπτα πριν το τέλος",
  "When the episode ends": "Στο τέλος του επεισοδίου",
  "Never": "Ποτέ",
  "{when}. On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "{when}. Στα επεισόδια σειρών, η κάρτα Επόμενο μετρά αντίστροφα και το επόμενο επεισόδιο ξεκινά μόνο του. Ποτέ: χωρίς αντίστροφη μέτρηση, το επεισόδιο παίζει ως το τέλος.",
  "Set goals alert for this match":
      "Ενεργοποίηση ειδοποιήσεων γκολ για αυτόν τον αγώνα",
  "Remove goals alert for this match":
      "Κατάργηση ειδοποιήσεων γκολ για αυτόν τον αγώνα",
  "Notify me when either team scores (while VesperTV is open). Hide scores pauses alerts.":
      "Ειδοποίηση όταν σκοράρει οποιαδήποτε ομάδα (όσο το VesperTV είναι ανοιχτό). Η απόκρυψη σκορ αναστέλλει τις ειδοποιήσεις.",
  "Could not save score alert.":
      "Δεν ήταν δυνατή η αποθήκευση της ειδοποίησης σκορ.",
  // Game reminder timing.
  "1 hour before": "1 ώρα πριν",
  "1 day before": "1 ημέρα πριν",
  "1 week before": "1 εβδομάδα πριν",
  "At game time only": "Μόνο στην έναρξη του αγώνα",
  "15 minutes before": "15 λεπτά πριν",
  "Reminder timing": "Χρόνος υπενθύμισης",
  "Advance reminders also notify at game time. VesperTV must be open.":
      "Οι πρόωρες υπενθυμίσεις ειδοποιούν και στην έναρξη του αγώνα. Το VesperTV πρέπει να είναι ανοιχτό.",
  "This reminder time has passed": "Η ώρα αυτής της υπενθύμισης έχει περάσει",
  "Choose when to be reminded (while VesperTV is open)":
      "Επιλέξτε πότε θα ειδοποιηθείτε (όσο το VesperTV είναι ανοιχτό)",
  "Starts in 1 hour": "Ξεκινά σε 1 ώρα",
  "Starts in 1 day": "Ξεκινά σε 1 ημέρα",
  "Starts in 1 week": "Ξεκινά σε 1 εβδομάδα",
  "Schedule": "Πρόγραμμα",
  "Every game of the season, cups included":
      "Όλοι οι αγώνες της σεζόν, μαζί με τα κύπελλα",
  "Could not load the schedule.": "Δεν ήταν δυνατή η φόρτωση του προγράμματος.",
  "OK: stats, watch or game menu · Hold OK: game menu · CH+/CH-: month":
      "OK: στατιστικά, παρακολούθηση ή μενού αγώνα · Κράτημα OK: μενού αγώνα · CH+/CH-: μήνας",
  "No game this day.": "Κανένας αγώνας αυτή την ημέρα.",
  "Next game": "Επόμενος αγώνας",
  "Newest": "Νέες κυκλοφορίες",
  'What happens when a catch-up programme ends':
      "Τι γίνεται όταν τελειώνει ένα πρόγραμμα catch-up",
  'Keep playing after the programme': "Συνέχεια μετά το πρόγραμμα",
  "Off: catch-up pauses when the programme you picked ends, so the next one doesn't start on its own; press Play to carry on. On: it keeps going like the channel did.":
      "Ανενεργό: το catch-up κάνει παύση στο τέλος του προγράμματος που διάλεξες, ώστε το επόμενο να μην ξεκινά μόνο του· πάτα Αναπαραγωγή για συνέχεια. Ενεργό: συνεχίζει όπως το κανάλι.",
  "Channel schedule": "Πρόγραμμα καναλιού",
  "▲ ▼ programmes  ·  OK to watch  ·  Back to close":
      "▲ ▼ εκπομπές  ·  OK για προβολή  ·  Πίσω για κλείσιμο",
  "On now  ·  OK to watch live": "Τώρα  ·  OK για ζωντανή προβολή",
  "Catch-up  ·  OK to watch from the start":
      "Catch-up  ·  OK για προβολή από την αρχή",
  "Upcoming": "Προσεχώς",
  "Show group counts": "Εμφάνιση πλήθους ανά ομάδα",
  "How many channels, movies or shows each group holds, beside its name.":
      "Πόσα κανάλια, ταινίες ή σειρές έχει κάθε ομάδα, δίπλα στο όνομά της.",
  "{m} min back": "{m} λεπτά πίσω",

  // Upcoming TV programmes
  "Starts in 5 minutes": "Ξεκινά σε 5 λεπτά",
  "5 minutes before and at programme time (while VesperTV is open)":
      "5 λεπτά πριν και στην έναρξη της εκπομπής (με το VesperTV ανοιχτό)",
  "Overlaps {title}. Your playlist has no free recording connection.":
      "Συμπίπτει με το {title}. Η λίστα σας δεν έχει ελεύθερη σύνδεση εγγραφής.",
  "Records the programme start to end. Manage it in Recordings.":
      "Εγγράφει την εκπομπή από την αρχή ως το τέλος. Διαχείριση στις Εγγραφές.",
  "Could not schedule recording. Check recording storage and try again.":
      "Δεν ήταν δυνατός ο προγραμματισμός εγγραφής. Ελέγξτε τον αποθηκευτικό χώρο και δοκιμάστε ξανά.",
  "▲ ▼ programmes  ·  OK for options  ·  Back to close":
      "▲ ▼ εκπομπές  ·  OK για επιλογές  ·  Πίσω για κλείσιμο",
  "Upcoming  ·  OK to remind or record":
      "Προσεχώς  ·  OK για υπενθύμιση ή εγγραφή",
  "Recording scheduled. Android may delay the start without exact alarm access.":
      "Η εγγραφή προγραμματίστηκε. Το Android μπορεί να καθυστερήσει την έναρξη χωρίς άδεια ακριβών ειδοποιήσεων.",

  // Plex media-server connector.
  "Connect Jellyfin / Emby / Plex": "Σύνδεση Jellyfin / Emby / Plex",
  "Connect Plex": "Σύνδεση Plex",
  "Sign in on your phone and choose a Plex server":
      "Συνδεθείτε από το τηλέφωνό σας και επιλέξτε διακομιστή Plex",
  "Sign in with Plex on your phone, then choose a server. Your movie and TV libraries appear in the Media Hub. Files play directly, without transcoding.":
      "Συνδεθείτε στο Plex από το τηλέφωνό σας και επιλέξτε διακομιστή. Οι βιβλιοθήκες ταινιών και σειρών εμφανίζονται στο Media Hub. Τα αρχεία αναπαράγονται απευθείας, χωρίς μετατροπή.",
  "Could not connect to Plex. Try again.":
      "Αδυναμία σύνδεσης στο Plex. Δοκιμάστε ξανά.",
  "Plex sign-in expired. Try again.": "Η σύνδεση Plex έληξε. Δοκιμάστε ξανά.",
  "Plex access was denied. Sign in again.":
      "Η πρόσβαση στο Plex απορρίφθηκε. Συνδεθείτε ξανά.",
  "Could not reach this Plex server. Check that it is online and accessible from this device.":
      "Αδυναμία επικοινωνίας με τον διακομιστή Plex. Ελέγξτε ότι είναι συνδεδεμένος και προσβάσιμος από αυτή τη συσκευή.",
  "Choose a Plex server": "Επιλέξτε διακομιστή Plex",
  "No Plex servers are available on this account.":
      "Δεν υπάρχουν διαθέσιμοι διακομιστές Plex σε αυτόν τον λογαριασμό.",
  "Sign in again": "Σύνδεση ξανά",
  "Scan the QR code or visit {url} and enter this code:":
      "Σαρώστε τον κωδικό QR ή επισκεφτείτε το {url} και εισαγάγετε αυτόν τον κωδικό:",

  // Title page row order.
  "Customize title page": "Προσαρμογή σελίδας τίτλου",
  "Choose the order of rows below title details. Saved for this viewer.":
      "Επιλέξτε τη σειρά των γραμμών κάτω από τις λεπτομέρειες του τίτλου. Αποθηκεύεται για αυτό το προφίλ.",

  // My Teams preferred channel.
  "Set preferred channel": "Ορισμός προτιμώμενου καναλιού",
  "Automatic channel": "Αυτόματο κανάλι",
  "Preferred channel for {team}": "Προτιμώμενο κανάλι για {team}",
  "Saved channel is unavailable": "Το αποθηκευμένο κανάλι δεν είναι διαθέσιμο",
  "Hold OK on a team for schedule, preferred channel or unfollow · on a game to pick the channel":
      "Κρατήστε OK σε ομάδα για πρόγραμμα, προτιμώμενο κανάλι ή διακοπή παρακολούθησης · σε αγώνα για επιλογή καναλιού",

  // Sports channel country preferences.
  "Channel preferences and settings for {tab}.":
      "Προτιμήσεις καναλιών και ρυθμίσεις για το {tab}.",
  "Preferred channel countries": "Προτιμώμενες χώρες καναλιών",
  "Prefer local channels while keeping other matches available":
      "Προτεραιότητα στα τοπικά κανάλια με διαθέσιμες και τις άλλες αντιστοιχίσεις",
  "Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.":
      "Δώστε προτεραιότητα σε αυτές τις χώρες μεταξύ των καναλιών που αντιστοιχούν στον αγώνα. Οι άλλες χώρες παραμένουν διαθέσιμες. Οι επιλογές καναλιών για αγώνες και ομάδες έχουν πάντα προτεραιότητα.",
  "Selected countries have equal priority. Match evidence comes before country, then video quality within each group. Saved for this viewer.":
      "Οι επιλεγμένες χώρες έχουν ίση προτεραιότητα. Τα στοιχεία αντιστοίχισης προηγούνται της χώρας και ακολουθεί η ποιότητα βίντεο σε κάθε ομάδα. Αποθηκεύεται για αυτό το προφίλ.",
  "No country preference": "Χωρίς προτίμηση χώρας",
  "Keep the current automatic ranking":
      "Διατήρηση της τρέχουσας αυτόματης κατάταξης",
  "Canada": "Καναδάς",
  "United States": "Ηνωμένες Πολιτείες",
  "United Kingdom": "Ηνωμένο Βασίλειο",
  "Portugal": "Πορτογαλία",
  "Greece": "Ελλάδα",
  "Ireland": "Ιρλανδία",
  "Netherlands": "Ολλανδία",
  "Belgium": "Βέλγιο",
  "Switzerland": "Ελβετία",
  "Austria": "Αυστρία",
  "Denmark": "Δανία",
  "Sweden": "Σουηδία",
  "Norway": "Νορβηγία",
  "Finland": "Φινλανδία",
  "Poland": "Πολωνία",
  "Czechia": "Τσεχία",
  "Slovakia": "Σλοβακία",
  "Hungary": "Ουγγαρία",
  "Romania": "Ρουμανία",
  "Bulgaria": "Βουλγαρία",
  "Croatia": "Κροατία",
  "Serbia": "Σερβία",
  "Slovenia": "Σλοβενία",
  "Bosnia and Herzegovina": "Βοσνία και Ερζεγοβίνη",
  "Albania": "Αλβανία",
  "Türkiye": "Τουρκία",
  "Ukraine": "Ουκρανία",
  "Australia": "Αυστραλία",
  "New Zealand": "Νέα Ζηλανδία",
  "Brazil": "Βραζιλία",
  "Mexico": "Μεξικό",
  "Argentina": "Αργεντινή",
  "Cyprus": "Κύπρος",
  "Estonia": "Εσθονία",
  "Latvia": "Λετονία",
  "Lithuania": "Λιθουανία",
  "Luxembourg": "Λουξεμβούργο",
  "Malta": "Μάλτα",
  "Iceland": "Ισλανδία",
  // Sports preferred playlist.
  "Preferred playlist": "Προτιμώμενη λίστα αναπαραγωγής",
  "Try matching channels from this playlist first":
      "Αναζήτηση αντίστοιχων καναλιών πρώτα σε αυτή τη λίστα",
  "Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.":
      "Μεταξύ συγκρίσιμων αντιστοιχίσεων αγώνων, προτιμάται αυτή η λίστα, μετά οι προτιμώμενες χώρες και τέλος η ποιότητα βίντεο. Οι επιλογές καναλιών σας για αγώνες και ομάδες παραμένουν πρώτες. Οι άλλες λίστες παραμένουν διαθέσιμες.",
  "Your preferred playlist is unavailable or disabled. Other matching playlists will be used.":
      "Η προτιμώμενη λίστα δεν είναι διαθέσιμη ή είναι απενεργοποιημένη. Θα χρησιμοποιηθούν άλλες λίστες με αντίστοιχα κανάλια.",
  "No playlist preference": "Χωρίς προτίμηση λίστας",
  "Disabled": "Απενεργοποιημένη",
  "No playlists yet": "Δεν υπάρχουν ακόμα λίστες",
  "Selected countries have equal priority. Match evidence comes first, then preferred playlist, country and video quality. Saved for this viewer.":
      "Οι επιλεγμένες χώρες έχουν ίση προτεραιότητα. Προηγείται η αντιστοίχιση αγώνα, μετά η προτιμώμενη λίστα, η χώρα και η ποιότητα βίντεο. Αποθηκεύεται για αυτό το προφίλ.",
  "Rank countries equally": "Ίση προτεραιότητα σε όλες τις χώρες",
  // Hide empty sports leagues.
  "Hide leagues with no games": "Απόκρυψη διοργανώσεων χωρίς αγώνες",
  "Show only leagues with games on the selected day":
      "Εμφάνιση μόνο διοργανώσεων με αγώνες την επιλεγμένη ημέρα",
  "Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.":
      "Ακολουθεί την επιλεγμένη ημέρα στο Sports Trak. Οι διοργανώσεις παραμένουν ορατές κατά τη φόρτωση ή όταν τα προγράμματα δεν είναι διαθέσιμα. Οι αποθηκευμένες διοργανώσεις και η σειρά τους διατηρούνται στην Επεξεργασία διοργανώσεων. Αποθηκεύεται για αυτό το προφίλ.",
  // Updater storage and download checks.
  "Free about {mb} MB and try again.":
      "Ελευθερώστε περίπου {mb} MB και δοκιμάστε ξανά.",
  "Could not check free storage. Restart VesperTV and try again.":
      "Δεν ήταν δυνατός ο έλεγχος του ελεύθερου χώρου. Επανεκκινήστε το VesperTV και δοκιμάστε ξανά.",
  "Could not check the update size. Check for updates and try again.":
      "Δεν ήταν δυνατός ο έλεγχος του μεγέθους της ενημέρωσης. Ελέγξτε για ενημερώσεις και δοκιμάστε ξανά.",
  "Download failed. Please try again.": "Η λήψη απέτυχε. Δοκιμάστε ξανά.",
  // IPTV cast portraits.
  "Metadata provided by TMDB.": "Τα μεταδεδομένα παρέχονται από το TMDB.",
  "No matching title found in your playlists.":
      "Δεν βρέθηκε αντίστοιχος τίτλος στις λίστες αναπαραγωγής σας.",
  "Skip intro": "Παράλειψη εισαγωγής",
  "Skip recap": "Παράλειψη ανακεφαλαίωσης",
  "Skip credits": "Παράλειψη τίτλων τέλους",
  "Skip intro and credits button":
      "Κουμπί παράλειψης εισαγωγής και τίτλων τέλους",
  "Skip intros and credits on TV show episodes":
      "Παράλειψη εισαγωγής και τίτλων τέλους στα επεισόδια",
  "On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show's IMDb id, season and episode number, nothing else.":
      "Στα επεισόδια σειρών, ένα κουμπί παραλείπει την εισαγωγή, την ανακεφαλαίωση και τους τίτλους τέλους (ή παίζει το επόμενο επεισόδιο). Πατήστε OK όσο εμφανίζεται. Οι χρόνοι προέρχονται από το IntroDB (introdb.app), μια δωρεάν κοινοτική βάση: του στέλνεται μόνο το IMDb id της σειράς, η σεζόν και ο αριθμός επεισοδίου.",
  "Betting odds": "Αποδόσεις στοιχημάτων",
  "Show betting odds": "Εμφάνιση αποδόσεων",
  "The line and over/under on game cards, more in the game stats":
      "Η γραμμή και το over/under στις κάρτες αγώνων, περισσότερα στα στατιστικά",
  "Show the line and over/under on games":
      "Εμφάνιση γραμμής και over/under στους αγώνες",
  "Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.":
      "Οι αποδόσεις έρχονται μαζί με τα σκορ (ένα πρακτορείο, κυρίως λίγκες της Βόρειας Αμερικής) και εμφανίζονται πριν και κατά τη διάρκεια ενός αγώνα. Μόνο προβολή: το {app} δεν δέχεται στοιχήματα ούτε παραπέμπει σε πρακτορείο. Αποθηκεύεται για αυτόν τον θεατή.",
  "Moneyline": "Νικητής",
  "Spread": "Χάντικαπ",
  "Over": "Over",
  "Under": "Under",
  "Draw": "Ισοπαλία",
  "Favourite": "Φαβορί",
  "Total": "Σύνολο",
  "Betting odds · {book}": "Αποδόσεις · {book}",
  "Playlist editor": "Επεξεργασία λίστας",
  "Rename, hide copies, fallbacks and stream test, from your phone or PC":
      "Μετονομασία, απόκρυψη αντιγράφων, εφεδρικά κανάλια και δοκιμή ροών, από κινητό ή υπολογιστή",
  "Rename, change logos, hide copies and dead streams, set fallback channels and clean up the guide, from your phone or PC. Your provider's playlist is never changed: edits are kept on this device and run again on every content update.":
      "Μετονομάστε κανάλια, αλλάξτε λογότυπα, κρύψτε αντίγραφα και νεκρές ροές, ορίστε εφεδρικά κανάλια και καθαρίστε τον οδηγό, από κινητό ή υπολογιστή. Η λίστα του παρόχου σας δεν αλλάζει ποτέ: οι αλλαγές μένουν σε αυτή τη συσκευή και εφαρμόζονται ξανά σε κάθε ενημέρωση.",
  "Could not open the editor: {e}": "Δεν ήταν δυνατό το άνοιγμα: {e}",
  "Phone: scan the code.": "Κινητό: σαρώστε τον κωδικό.",
  "PC: open this address in a browser":
      "Υπολογιστής: ανοίξτε αυτή τη διεύθυνση σε φυλλομετρητή",
  "and enter the code": "και πληκτρολογήστε τον κωδικό",
  "Same Wi-Fi or network as this device. The editor closes when you leave this screen.":
      "Ίδιο Wi-Fi ή δίκτυο με αυτή τη συσκευή. Ο επεξεργαστής κλείνει όταν φύγετε από αυτή την οθόνη.",
  "Open in browser": "Άνοιγμα στον φυλλομετρητή",
  "Saved from your phone or PC: {name}":
      "Αποθηκεύτηκε από κινητό ή υπολογιστή: {name}",
  "Stream test {done}/{total}: {name}": "Δοκιμή ροών {done}/{total}: {name}",
  "Stream test: {done}/{total} tested.":
      "Δοκιμή ροών: {done}/{total} ελέγχθηκαν.",
  "Switch to another copy when a channel fails":
      "Αλλαγή σε άλλο αντίγραφο όταν ένα κανάλι αποτυγχάνει",
  "If a channel doesn't start or keeps dropping, play its next copy (FHD, then HD…) or your fallback channels, without an error screen.":
      "Αν ένα κανάλι δεν ξεκινά ή κόβεται συνέχεια, παίζει το επόμενο αντίγραφο (FHD, μετά HD…) ή τα εφεδρικά σας κανάλια, χωρίς οθόνη σφάλματος.",
  "Hide lower-quality copies": "Απόκρυψη αντιγράφων χαμηλότερης ποιότητας",
  "Only the best copy of each channel is listed; the others stay as automatic fallbacks.":
      "Εμφανίζεται μόνο το καλύτερο αντίγραφο κάθε καναλιού· τα άλλα μένουν ως αυτόματη εφεδρεία.",
  "Hide separator rows": "Απόκρυψη γραμμών διαχωρισμού",
  "Rows like ##### SPORTS #####": "Γραμμές όπως ##### SPORTS #####",
  "{n} channels hidden by the editor":
      "{n} κανάλια κρυμμένα από τον επεξεργαστή",
  "Rename channel": "Μετονομασία καναλιού",
  "Channel name": "Όνομα καναλιού",
  "Rename…": "Μετονομασία…",
  "Use the provider's name": "Χρήση του ονόματος του παρόχου",
  "Trying another copy: {name}": "Δοκιμή άλλου αντιγράφου: {name}",
  "Previous month": "Προηγούμενος μήνας",
  "Next month": "Επόμενος μήνας",
  "Pause": "Παύση",
  "No guide information": "Χωρίς πληροφορίες οδηγού",
  "Playing {name}": "Αναπαραγωγή: {name}",
  "Up": "Πάνω",
  "Down": "Κάτω",
  "Recently added": "Προστέθηκαν πρόσφατα",
  "Recently added channels": "Κανάλια που προστέθηκαν πρόσφατα",
  "Adds a TV tab group with the channels your playlists added in the last 14 days.":
      "Προσθέτει μια ομάδα στην καρτέλα TV με τα κανάλια που πρόσθεσαν οι λίστες σας τις τελευταίες 14 ημέρες.",
  "No channels added in the last 14 days.":
      "Κανένα κανάλι δεν προστέθηκε τις τελευταίες 14 ημέρες.",
  "Live buffer": "Buffer ζωντανής μετάδοσης",
  "Buffer": "Buffer",
  "Gradual": "Σταδιακό",
  "Hide short dropouts on live channels":
      "Κρύβει τις σύντομες διακοπές στα ζωντανά κανάλια",
  "Small (1.5 seconds)": "Μικρό (1,5 δευτερόλεπτο)",
  "Gradual (starts fast, builds up)": "Σταδιακό (ξεκινά γρήγορα, χτίζεται)",
  "building at 96 % speed": "χτίζεται στο 96 % της ταχύτητας",
  "4 seconds": "4 δευτερόλεπτα",
  "8 seconds": "8 δευτερόλεπτα",
  "12 seconds": "12 δευτερόλεπτα",
  "{size}. Live channels store this much before playing, so short dropouts from the server don't show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.":
      "{size}. Τα ζωντανά κανάλια αποθηκεύουν τόσο πριν παίξουν, ώστε οι σύντομες διακοπές του διακομιστή να μη φαίνονται. Μεγαλύτερο κρύβει μεγαλύτερες διακοπές, αλλά τα κανάλια ξεκινούν αργότερα και παίζουν τόσο πίσω από το ζωντανό. Ισχύει από το επόμενο κανάλι.",
  "Seasons": "Σεζόν",
  "Playlist editor (Test flight)": "Επεξεργασία λίστας (Test flight)",
  "Add screen": "Προσθήκη οθόνης",
  "Enlarge screen": "Μεγέθυνση οθόνης",
  "Equal screens": "Ίσες οθόνες",
  "Exit full screen": "Έξοδος από πλήρη οθόνη",
  "Remove screen": "Αφαίρεση οθόνης",
  "= audio follows the selected screen · OK for options · hold OK to enlarge":
      "= ο ήχος ακολουθεί την επιλεγμένη οθόνη · OK για επιλογές · κρατήστε OK για μεγέθυνση",
  "Search and add": "Αναζήτηση και προσθήκη",
  "Hide league names": "Απόκρυψη ονομάτων πρωταθλημάτων",
  "Show league names": "Εμφάνιση ονομάτων πρωταθλημάτων",
  "Check up to 4 live games, then choose Open Multiview":
      "Επιλέξτε έως 4 ζωντανούς αγώνες και μετά Άνοιγμα Multiview",
  "Only live games can be added": "Μπορούν να προστεθούν μόνο ζωντανοί αγώνες",
  "Multiview shows up to 4 screens": "Το Multiview δείχνει έως 4 οθόνες",
  "Check at least one live game": "Επιλέξτε τουλάχιστον έναν ζωντανό αγώνα",
  "Open Multiview ({n})": "Άνοιγμα Multiview ({n})",
  "Play in Multiview": "Παρακολούθηση σε Multiview",
  "Check other live games to watch together":
      "Επιλέξτε κι άλλους ζωντανούς αγώνες για να τους δείτε μαζί",
  "{n} sources": "{n} πηγές",
  "Not listed yet": "Δεν έχει καταχωριστεί ακόμη",
  "The newest episode may not be in the catalog yet. Press Play to ask your sources.":
      "Το νεότερο επεισόδιο ίσως δεν είναι ακόμη στον κατάλογο. Πατήστε Αναπαραγωγή για να ρωτήσετε τις πηγές σας.",
  "The channel stopped. Still trying to reconnect...":
      "Το κανάλι σταμάτησε. Συνεχίζουμε να προσπαθούμε να επανασυνδεθούμε…",
  "Software video": "Βίντεο λογισμικού",
  "Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.":
      "Ενεργοποιήστε το αν τα κανάλια ή οι ταινίες μένουν μαύρα ενώ παίζει ο ήχος ή η ροή. Εμφανίζει το βίντεο χωρίς την κάρτα γραφικών. Χρησιμοποιεί περισσότερο τον επεξεργαστή στα 4K. Ισχύει από το επόμενο βίντεο.",
  "For PCs where video stays black":
      "Για υπολογιστές όπου το βίντεο μένει μαύρο",

  // Cloud sync settings.
  "Sync": "Συγχρονισμός",
  "Keep your setup and watch progress together across devices":
      "Κρατήστε τη ρύθμιση και την πρόοδο προβολής σε όλες τις συσκευές",
  "Keep your setup and watch progress together across devices. No account needed.":
      "Κρατήστε τη ρύθμιση και την πρόοδο προβολής σε όλες τις συσκευές. Δεν χρειάζεται λογαριασμός.",
  "Restart now": "Επανεκκίνηση τώρα",
  "Your playlists and sources from your other devices are ready. Restart VesperTV to load them.":
      "Οι λίστες και οι πηγές από τις άλλες συσκευές σας είναι έτοιμες. Επανεκκινήστε το VesperTV για να φορτωθούν.",
  "Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.":
      "Ορισμένες αλλαγές εμφανίζονται μετά την επανεκκίνηση του VesperTV. Οι φωτογραφίες προφίλ μένουν σε κάθε συσκευή. Οι λίστες που εισήχθησαν από αρχείο (USB, κάρτα SD ή φάκελο) δεν συγχρονίζονται: εισαγάγετε το αρχείο σε κάθε συσκευή. Οι λίστες που προστέθηκαν με σύνδεσμο ή λογαριασμό Xtream συγχρονίζονται κανονικά.",
  "The sync code was reset on another device. Link this device again.":
      "Έγινε επαναφορά του κωδικού συγχρονισμού σε άλλη συσκευή. Συνδέστε ξανά αυτή τη συσκευή.",
  "Not synced yet": "Δεν έχει συγχρονιστεί ακόμα",
  "Last sync: {time}": "Τελευταίος συγχρονισμός: {time}",
  "Sync now": "Συγχρονισμός τώρα",
  "Link a device": "Σύνδεση συσκευής",
  "Show recovery code": "Εμφάνιση κωδικού ανάκτησης",
  "Reset sync code": "Επαναφορά κωδικού συγχρονισμού",

  "Stop syncing on this device": "Διακοπή συγχρονισμού σε αυτή τη συσκευή",
  "Your data stays on this device. Other devices keep syncing.":
      "Τα δεδομένα σας παραμένουν σε αυτή τη συσκευή. Οι άλλες συσκευές συνεχίζουν να συγχρονίζονται.",
  "Set up sync": "Ρύθμιση συγχρονισμού",
  "I have a code": "Έχω κωδικό",
  "Recovery code": "Κωδικός ανάκτησης",
  "Save this code. It's the only way back in if you lose all your devices. We can't recover it.":
      "Αποθηκεύστε αυτόν τον κωδικό. Είναι ο μόνος τρόπος να αποκτήσετε ξανά πρόσβαση αν χάσετε όλες τις συσκευές σας. Δεν μπορούμε να τον ανακτήσουμε.",
  "On the other device, open Settings > Backup & devices > Sync > I have a code.":
      "Στην άλλη συσκευή, ανοίξτε Ρυθμίσεις > Αντίγραφα και συσκευές > Συγχρονισμός > Έχω κωδικό.",
  "Expires in {time}": "Λήγει σε {time}",
  "I saved my recovery code": "Αποθήκευσα τον κωδικό ανάκτησης",
  "Enter your 26-character recovery code":
      "Εισαγάγετε τον κωδικό ανάκτησης 26 χαρακτήρων",
  "Enter the 16-digit link code shown on the other device":
      "Εισαγάγετε τον 16ψήφιο κωδικό σύνδεσης που εμφανίζεται στην άλλη συσκευή",
  "Use a link code": "Χρήση κωδικού σύνδεσης",
  "Use a recovery code": "Χρήση κωδικού ανάκτησης",
  "Link code": "Κωδικός σύνδεσης",
  "Join sync": "Σύνδεση στον συγχρονισμό",

  // Sync device limit and reset.
  "This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.":
      "Αυτός ο συγχρονισμός έχει ήδη {max} συσκευές. Διακόψτε τον συγχρονισμό σε μία από αυτές και δοκιμάστε ξανά. Μια συσκευή που δεν χρησιμοποιείται για 30 ημέρες ελευθερώνει αυτόματα τη θέση της.",
  "Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.":
      "Η επαναφορά του κωδικού συγχρονισμού αφαιρεί όλα τα κρυπτογραφημένα δεδομένα σας από τον διακομιστή. Όλες οι άλλες συσκευές σταματούν να συγχρονίζονται και πρέπει να συνδεθούν ξανά με νέο κωδικό. Αποθηκεύστε τον νέο κωδικό ανάκτησης.",
  "This code works for one device, once. Create a new code to link another device.":
      "Αυτός ο κωδικός λειτουργεί μία φορά, για μία συσκευή. Δημιουργήστε νέο κωδικό για να συνδέσετε άλλη συσκευή.",
  "Sync a phone? Scan the QR code":
      "Συγχρονισμός κινητού; Σαρώστε τον κωδικό QR",
  "This device already syncs. To link it with the scanned code, stop syncing here first.":
      "Αυτή η συσκευή συγχρονίζεται ήδη. Για να τη συνδέσετε με τον κωδικό που σαρώσατε, σταματήστε πρώτα τον συγχρονισμό εδώ.",
  "Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.":
      "Συμμετοχή στον συγχρονισμό της συσκευής που έδειξε αυτόν τον κωδικό; Από εκεί και πέρα και οι δύο θα έχουν τις ίδιες λίστες, αγαπημένα και ρυθμίσεις.",
  "Guide transparency": "Διαφάνεια οδηγού",
  "{percent}%": "{percent}%",
  "0% is solid; 100% is clear.": "0% είναι αδιαφανές· 100% είναι διαφανές.",

  // Collapsible league bank sports.
  "Football 🏈": "Αμερικανικό ποδόσφαιρο 🏈",
  "Football ⚽": "Ποδόσφαιρο ⚽",
  "Hockey 🏒": "Χόκεϊ 🏒",
  "Basketball 🏀": "Μπάσκετ 🏀",
  "Baseball ⚾": "Μπέιζμπολ ⚾",
  "Golf ⛳": "Γκολφ ⛳",
  "Fighting 🥊": "Μαχητικά αθλήματα 🥊",
  "Motorsport 🏎️": "Μηχανοκίνητος αθλητισμός 🏎️",
  "Tennis 🎾": "Τένις 🎾",
  "Rugby 🏉": "Ράγκμπι 🏉",
  "Cricket 🏏": "Κρίκετ 🏏",
  "Darts 🎯": "Βελάκια 🎯",
  "Volleyball 🏐": "Βόλεϊ 🏐",
  "Australian football 🏉": "Αυστραλιανό ποδόσφαιρο 🏉",
  "Hide Live TV": "Απόκρυψη ζωντανής τηλεόρασης",
  "Removes the Live TV tab.": "Αφαιρεί την καρτέλα ζωντανής τηλεόρασης.",
  "Hide Sports Trak": "Απόκρυψη Sports Trak",
  "Removes Sports Trak from navigation and turns off Sports Mode.":
      "Αφαιρεί το Sports Trak από την πλοήγηση και απενεργοποιεί την αθλητική λειτουργία.",
  "Choose which tabs to show.": "Επιλέξτε ποιες καρτέλες θα εμφανίζονται.",

  // Native outside-app overlay capability test.
  "Alerts over other apps (beta)":
      "Ειδοποιήσεις πάνω από άλλες εφαρμογές (beta)",
  "Checking overlay access…": "Έλεγχος άδειας επικάλυψης…",
  "Overlay access granted": "Η επικάλυψη επιτρέπεται",
  "Open settings to allow overlays":
      "Ανοίξτε τις ρυθμίσεις για να επιτρέψετε την επικάλυψη",
  "Overlay access not available": "Η επικάλυψη δεν είναι διαθέσιμη",
  "Open overlay settings": "Άνοιγμα ρυθμίσεων επικάλυψης",
  "Allow VesperTV to display over other apps, then return here.":
      "Επιτρέψτε στο VesperTV να εμφανίζεται πάνω από άλλες εφαρμογές και επιστρέψτε εδώ.",
  "Test popup over other apps": "Δοκιμή αναδυόμενου πάνω από άλλες εφαρμογές",
  "Overlay test running. Switch to another app.":
      "Η δοκιμή εκτελείται. Μεταβείτε σε άλλη εφαρμογή.",
  "Waits 10 seconds, shows a test card for 6 seconds, then stops.":
      "Περιμένει 10 δευτερόλεπτα, εμφανίζει μια κάρτα δοκιμής για 6 δευτερόλεπτα και σταματά.",
  "Test popup in 10 seconds. Switch to another app.":
      "Αναδυόμενο δοκιμής σε 10 δευτερόλεπτα. Μεταβείτε σε άλλη εφαρμογή.",
  "The overlay test could not start. Check overlay access and try again.":
      "Η δοκιμή δεν ξεκίνησε. Ελέγξτε την άδεια επικάλυψης και δοκιμάστε ξανά.",
  "Test finished. Check whether the popup appeared in the other app.":
      "Η δοκιμή ολοκληρώθηκε. Ελέγξτε αν το αναδυόμενο εμφανίστηκε στην άλλη εφαρμογή.",
  "Overlay test cancelled.": "Η δοκιμή επικάλυψης ακυρώθηκε.",
  "The overlay test could not run on this device.":
      "Η δοκιμή επικάλυψης δεν μπόρεσε να εκτελεστεί σε αυτή τη συσκευή.",
  "VesperTV overlay test": "Δοκιμή επικάλυψης VesperTV",
  "This test closes after 6 seconds.":
      "Αυτή η δοκιμή κλείνει μετά από 6 δευτερόλεπτα.",
  "Overlay tests": "Δοκιμές επικάλυψης",
  "No delay": "Χωρίς καθυστέρηση",
  "{value} · sound later": "{value} · ήχος αργότερα",
  "{value} · sound earlier": "{value} · ήχος νωρίτερα",
  "Audio sync": "Συγχρονισμός ήχου",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. OK when it matches.":
      "Ο ήχος προηγείται της εικόνας; Πατήστε Δεξιά. Καθυστερεί; Πατήστε Αριστερά. OK όταν ταιριάζει.",
  "Reset": "Επαναφορά",
  "Audio delay": "Καθυστέρηση ήχου",
  "For sound that is ahead of or behind the picture. Also in the player: Audio sync.":
      "Για ήχο που προηγείται ή καθυστερεί σε σχέση με την εικόνα. Επίσης στο πρόγραμμα αναπαραγωγής: Συγχρονισμός ήχου.",

  // Android phone sports notifications.
  "Phone notifications": "Ειδοποιήσεις τηλεφώνου",
  "Game reminders": "Υπενθυμίσεις αγώνων",
  "Goal alerts": "Ειδοποιήσεις γκολ",
  "Following games": "Παρακολούθηση αγώνων",
  "Following goals: {game}": "Παρακολούθηση γκολ: {game}",
  "Starting now": "Ξεκινά τώρα",
  "Stop": "Διακοπή",
  "Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.":
      "Λάβετε σε αυτό το τηλέφωνο υπενθυμίσεις αγώνων και ειδοποιήσεις γκολ που ακολουθείτε, ακόμη και με κλειστή την εφαρμογή. Αποθηκεύεται για αυτό το προφίλ.",
  "Game reminders and goal alerts while the app is closed":
      "Υπενθυμίσεις αγώνων και ειδοποιήσεις γκολ με κλειστή την εφαρμογή",
  "{home} vs {away}": "{home} εναντίον {away}",
  "Channels list": "Λίστα καναλιών",
  "Stream info": "Πληροφορίες ροής",
  "TV add-on": "Πρόσθετο TV",
  "TV add-on lists a source of live channels under Media Hub > Live TV (on by itself for TV-type add-ons).":
      "Το Πρόσθετο TV εμφανίζει μια πηγή ζωντανών καναλιών στο Media Hub > Ζωντανή TV (ενεργό από μόνο του για πρόσθετα τύπου TV).",
  "No live channels. In Media Hub sources, turn on TV add-on for a source of live channels.":
      "Δεν υπάρχουν ζωντανά κανάλια. Στις πηγές του Media Hub, ενεργοποιήστε το Πρόσθετο TV για μια πηγή ζωντανών καναλιών.",
  "◀ Catch-up": "◀ Catch-up",
  "Sound ahead of the picture? Press Right. Sound late? Press Left. Hold to go faster. OK when it matches.":
      "Ο ήχος προηγείται της εικόνας; Πατήστε Δεξιά. Καθυστερεί; Πατήστε Αριστερά. Κρατήστε πατημένο για πιο γρήγορα. OK όταν ταιριάζει.",
  // Subtitle sync (player, per title).
  "Subtitle sync": "Συγχρονισμός υποτίτλων",
  "{value} · subtitles later": "{value} · υπότιτλοι αργότερα",
  "{value} · subtitles earlier": "{value} · υπότιτλοι νωρίτερα",
  "Subtitles too early? Press Right. Too late? Press Left. Hold to go faster. OK when they match.":
      "Οι υπότιτλοι προηγούνται; Πατήστε Δεξιά. Καθυστερούν; Πατήστε Αριστερά. Κρατήστε πατημένο για πιο γρήγορα. OK όταν ταιριάζουν.",
  "Saved for this channel.": "Αποθηκεύτηκε για αυτό το κανάλι.",
  "Saved for this title.": "Αποθηκεύτηκε για αυτόν τον τίτλο.",
  "Saved for every episode of this show.":
      "Αποθηκεύτηκε για όλα τα επεισόδια αυτής της σειράς.",
  "This removes it for every profile on this device. To hide it for this profile only, turn off Enabled instead.":
      "Αυτό την αφαιρεί για όλα τα προφίλ αυτής της συσκευής. Για να την κρύψετε μόνο σε αυτό το προφίλ, απενεργοποιήστε το Ενεργό.",
  "Enabled and Show under Other are your own for each profile; sources are shared on this device.":
      "Τα Ενεργό και Εμφάνιση στα Άλλα είναι δικά σας για κάθε προφίλ· οι πηγές είναι κοινές σε αυτή τη συσκευή.",
  "Downloading playlist... {mb} MB": "Λήψη λίστας… {mb} MB",
  "The server stopped sending the playlist after {mb} MB. Try again later.":
      "Ο διακομιστής σταμάτησε να στέλνει τη λίστα μετά από {mb} MB. Δοκιμάστε ξανά αργότερα.",
  "The server did not answer within {s} seconds.":
      "Ο διακομιστής δεν απάντησε μέσα σε {s} δευτερόλεπτα.",
  "The server closed the connection without answering.":
      "Ο διακομιστής έκλεισε τη σύνδεση χωρίς να απαντήσει.",
  "This is a VesperTV backup.": "Αυτό είναι αντίγραφο ασφαλείας του VesperTV.",
  "Only add its Media Hub sources": "Προσθήκη μόνο των πηγών Media Hub",
  "Add M3U playlists, Media Hub sources or a backup from USB or external storage":
      "Προσθήκη λιστών M3U, πηγών Media Hub ή αντιγράφου ασφαλείας από USB ή εξωτερικό χώρο αποθήκευσης",
  "This device has no file picker. Copy the backup onto a USB drive and open it in Import from storage.":
      "Αυτή η συσκευή δεν έχει επιλογέα αρχείων. Αντιγράψτε το αντίγραφο ασφαλείας σε USB και ανοίξτε το στην Εισαγωγή από αποθηκευτικό μέσο.",
  "Preparing {name} for faster starts. This happens once... {p}%":
      "Προετοιμασία του {name} για γρηγορότερη εκκίνηση. Γίνεται μία φορά... {p}%",
  "Goal disallowed after review": "Το γκολ ακυρώθηκε μετά από επανεξέταση",
  "Score overturned after review": "Το σκορ ακυρώθηκε μετά από επανεξέταση",
  // Vesper AI
  "I did not hear anything.": "Δεν άκουσα τίποτα.",
  "Listening stopped because another screen opened. Press Talk to try again, or type instead.":
      "Η ακρόαση σταμάτησε επειδή άνοιξε άλλη οθόνη. Πατήστε «Μίλα» για να δοκιμάσετε ξανά ή πληκτρολογήστε.",
  "I did not understand \"{text}\". Try \"play TSN 1\", \"what's on\" or \"open the movies\". Add your own AI in Settings > Vesper AI for anything else.":
      "Δεν κατάλαβα «{text}». Δοκίμασε «play TSN 1», «what's on» ή «open the movies». Πρόσθεσε τη δική σου AI στις Ρυθμίσεις > Vesper AI για οτιδήποτε άλλο.",
  "Opened {title}": "Άνοιξε: {title}",
  "Playing {title}": "Παίζει: {title}",
  "Playing {game} on {title}": "{game} στο {title}",
  "Playing": "Αναπαραγωγή",
  "Stopped": "Σταμάτησε",
  "Nothing is playing.": "Δεν παίζει τίποτα.",
  "now: {title}": "τώρα: {title}",
  "next: {title} at {time}": "μετά: {title} στις {time}",
  "No guide for {title}.": "Δεν υπάρχει οδηγός για το {title}.",
  "That is not in the guide.": "Δεν υπάρχει στον οδηγό.",
  "No favourites yet.": "Δεν υπάρχουν ακόμα αγαπημένα.",
  "Added {title} to Favourites": "Το {title} προστέθηκε στα αγαπημένα",
  "Removed {title} from Favourites": "Το {title} αφαιρέθηκε από τα αγαπημένα",
  "Nothing watched yet.": "Δεν έχεις δει τίποτα ακόμα.",
  "No games today.": "Δεν υπάρχουν αγώνες σήμερα.",
  "today": "σήμερα",
  "tomorrow": "αύριο",
  "yesterday": "χθες",
  "I could not find \"{title}\" in your playlists.":
      "Δεν βρήκα το «{title}» στις λίστες σου.",
  "I could not find \"{title}\" in Media Hub.":
      "Δεν βρήκα το «{title}» στο Media Hub.",
  "No channel shows a {title} game today.":
      "Κανένα κανάλι δεν δείχνει αγώνα της {title} σήμερα.",
  "I could not find the channel \"{title}\".": "Δεν βρήκα το κανάλι «{title}».",
  "That section is hidden.": "Αυτή η ενότητα είναι κρυφή.",
  "This channel cannot be rewound.": "Αυτό το κανάλι δεν γυρίζει πίσω.",
  "Not available on Windows yet.": "Δεν είναι ακόμα διαθέσιμο στα Windows.",
  "No next episode.": "Δεν υπάρχει επόμενο επεισόδιο.",
  "No previous episode.": "Δεν υπάρχει προηγούμενο επεισόδιο.",
  "No subtitles in this file.": "Δεν υπάρχουν υπότιτλοι σε αυτό το αρχείο.",
  "This stream has no audio tracks to choose from.":
      "Αυτή η ροή δεν έχει κομμάτια ήχου για επιλογή.",
  "That language is not in this stream.":
      "Αυτή η γλώσσα δεν υπάρχει σε αυτή τη ροή.",
  "This channel has no closed captions.":
      "Αυτό το κανάλι δεν έχει κλειστούς υπότιτλους.",
  "No subtitles in that language.": "Δεν υπάρχουν υπότιτλοι σε αυτή τη γλώσσα.",
  "That did not work.": "Δεν λειτούργησε.",
  "Talk from my phone": "Μίλα από το κινητό μου",
  "Scan with your phone. Works on any network, and the page has its own microphone button.":
      "Σάρωσε με το κινητό σου. Λειτουργεί σε κάθε δίκτυο και η σελίδα έχει δικό της κουμπί μικροφώνου.",
  "Scan with your phone on the same Wi-Fi as this TV, then type or tap the microphone on your phone's keyboard.":
      "Σάρωσε με το κινητό στο ίδιο Wi-Fi με την τηλεόραση και μετά γράψε ή πάτα το μικρόφωνο του πληκτρολογίου.",
  "This TV is not on a Wi-Fi or wired network.":
      "Η τηλεόραση δεν είναι σε δίκτυο Wi-Fi ή καλωδιακό.",
  "Same Wi-Fi instead": "Καλύτερα το ίδιο Wi-Fi",
  "Phone not on this Wi-Fi?": "Το κινητό δεν είναι σε αυτό το Wi-Fi;",
  "AI app": "Εφαρμογή AI",
  "VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.":
      "Το VesperTV δεν έχει πρόσβαση στο μικρόφωνο. Επέτρεψέ το στις Ρυθμίσεις Android > Εφαρμογές > VesperTV ή γράψε.",
  "Voice needs the internet.": "Η φωνή χρειάζεται internet.",
  "The microphone is busy. Try again.":
      "Το μικρόφωνο είναι απασχολημένο. Δοκίμασε ξανά.",
  "Voice is not available on this device. Type, or talk from your phone.":
      "Η φωνή δεν είναι διαθέσιμη σε αυτή τη συσκευή. Γράψε ή μίλα από το κινητό σου.",
  "Press Talk and say what you want to watch.":
      "Πάτα Μίλα και πες τι θέλεις να δεις.",
  "Type what you want, or talk from your phone.":
      "Γράψε τι θέλεις ή μίλα από το κινητό σου.",
  "Listening...": "Ακούω...",
  "Thinking...": "Σκέφτομαι...",
  "Built-in commands": "Ενσωματωμένες εντολές",
  "Or type here": "Ή γράψε εδώ",
  "Talk": "Μίλα",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\".":
      "Δοκίμασε: «play TSN 1», «what's on», «pause», «go back 30 seconds», «open the movies», «put on the Olympiacos game».",
  "Learned: {key}": "Καταχωρήθηκε: {key}",
  "Vesper uses its built-in commands only.":
      "Το Vesper χρησιμοποιεί μόνο τις ενσωματωμένες εντολές.",
  "Saved. Add the model name (and the key for OpenAI).":
      "Αποθηκεύτηκε. Πρόσθεσε το όνομα του μοντέλου (και το κλειδί για το OpenAI).",
  "Saved. Add your key to use it.":
      "Αποθηκεύτηκε. Πρόσθεσε το κλειδί σου για να το χρησιμοποιήσεις.",
  "Saved — it answered: {text}": "Αποθηκεύτηκε — απάντησε: {text}",
  "Your AI key": "Το κλειδί της AI σου",
  "Tell VesperTV what you want: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"put on the Habs game\". Everyday commands work without any AI. Add your own AI below for anything else (\"make me a movie night list\", \"hide every Turkish group\"), or link the AI app you already use.":
      "Πες στο VesperTV τι θέλεις: «play TSN 1», «what's on», «pause», «go back 30 seconds», «put on the Olympiacos game». Οι καθημερινές εντολές λειτουργούν χωρίς AI. Πρόσθεσε παρακάτω τη δική σου AI για οτιδήποτε άλλο («κάνε μου λίστα ταινιών για την Παρασκευή», «κρύψε όλες τις τουρκικές ομάδες»), ή σύνδεσε την εφαρμογή AI που ήδη χρησιμοποιείς.",
  "Talk to Vesper now": "Μίλα στο Vesper τώρα",
  "Opens the Vesper panel": "Ανοίγει τον πίνακα του Vesper",
  "Voice": "Φωνή",
  "Remote voice button opens Vesper":
      "Το κουμπί φωνής του τηλεχειριστηρίου ανοίγει το Vesper",
  "The microphone / search button of your remote, while VesperTV is open. Off: it opens the device's own assistant.":
      "Το κουμπί μικροφώνου / αναζήτησης του τηλεχειριστηρίου, όσο είναι ανοιχτό το VesperTV. Ανενεργό: ανοίγει τον βοηθό της συσκευής.",
  "Press your remote's button now...":
      "Πάτα τώρα το κουμπί του τηλεχειριστηρίου...",
  "Teach it your remote's button": "Δίδαξέ του το κουμπί του τηλεχειριστηρίου",
  "For a remote whose button is not found by itself":
      "Για τηλεχειριστήριο που το κουμπί του δεν αναγνωρίζεται μόνο του",
  "Forget the learned button": "Ξέχασε το καταχωρημένο κουμπί",
  "If nothing happens, your TV keeps that button for its own assistant (Fire TV always does). Use Talk to Vesper, the mic in Search, or your phone.":
      "Αν δεν γίνεται τίποτα, η τηλεόραση κρατά το κουμπί για τον δικό της βοηθό (το Fire TV πάντα). Χρησιμοποίησε το Μίλα στο Vesper, το μικρόφωνο στην Αναζήτηση ή το κινητό σου.",
  "Read replies aloud": "Ανάγνωση απαντήσεων φωναχτά",
  "A QR code for your phone: type or speak there":
      "Ένας κωδικός QR για το κινητό σου: γράψε ή μίλα εκεί",
  "Make Vesper the TV's assistant (advanced)":
      "Κάνε το Vesper βοηθό της τηλεόρασης (για προχωρημένους)",
  "On some Android TV boxes the remote's assistant button can open Vesper even outside VesperTV. From a computer with ADB connected to the box, run:":
      "Σε ορισμένα box Android TV το κουμπί βοηθού του τηλεχειριστηρίου μπορεί να ανοίγει το Vesper και εκτός VesperTV. Από υπολογιστή με ADB συνδεδεμένο στο box, εκτέλεσε:",
  "To undo it, pick your assistant again in the TV's settings (Apps > Default apps > Assistant), or run: adb shell settings delete secure assistant. Google TV and Fire TV may ignore it.":
      "Για αναίρεση, διάλεξε ξανά τον βοηθό στις ρυθμίσεις της τηλεόρασης (Εφαρμογές > Προεπιλεγμένες εφαρμογές > Βοηθός) ή εκτέλεσε: adb shell settings delete secure assistant. Το Google TV και το Fire TV μπορεί να το αγνοήσουν.",
  "Your AI": "Η AI σου",
  "Bring your own AI key: VesperTV sends what you say and what it finds in your playlists straight to that AI, never through us. You pay the AI service for what you use.":
      "Φέρε το δικό σου κλειδί AI: το VesperTV στέλνει ό,τι λες και ό,τι βρίσκει στις λίστες σου απευθείας σε εκείνη την AI, ποτέ μέσω εμάς. Πληρώνεις την υπηρεσία AI για ό,τι χρησιμοποιείς.",
  "OpenAI-compatible": "Συμβατό με OpenAI",
  "Key from console.anthropic.com. Models: {list}.":
      "Κλειδί από το console.anthropic.com. Μοντέλα: {list}.",
  "Key from aistudio.google.com.": "Κλειδί από το aistudio.google.com.",
  "OpenAI, or any service with the same API (OpenRouter, Groq, Mistral, a local Ollama or LM Studio): its address, model name and key.":
      "OpenAI ή οποιαδήποτε υπηρεσία με το ίδιο API (OpenRouter, Groq, Mistral, τοπικό Ollama ή LM Studio): η διεύθυνση, το όνομα του μοντέλου και το κλειδί.",
  "Model": "Μοντέλο",
  "Default: {model}": "Προεπιλογή: {model}",
  "API key": "Κλειδί API",
  "Address": "Διεύθυνση",
  "Save and test": "Αποθήκευση και δοκιμή",
  "Key from phone": "Κλειδί από το κινητό",
  "AI apps": "Εφαρμογές AI",
  "Use VesperTV from the AI app you already have (Claude, ChatGPT or any app with MCP connectors), on your phone or computer, by voice or text, with your own subscription. Plays and changes are confirmed on the TV.":
      "Χρησιμοποίησε το VesperTV από την εφαρμογή AI που ήδη έχεις (Claude, ChatGPT ή όποια εφαρμογή έχει συνδέσμους MCP), στο κινητό ή στον υπολογιστή, με φωνή ή κείμενο, με τη δική σου συνδρομή. Οι αναπαραγωγές και οι αλλαγές επιβεβαιώνονται στην τηλεόραση.",
  "Let AI apps control VesperTV": "Οι εφαρμογές AI ελέγχουν το VesperTV",
  "Requests pass through the VesperTV relay to this TV while the app is open. The relay keeps nothing.":
      "Τα αιτήματα περνούν από τον αναμεταδότη του VesperTV σε αυτή την τηλεόραση όσο είναι ανοιχτή η εφαρμογή. Ο αναμεταδότης δεν κρατά τίποτα.",
  "Scan with your phone to copy this connector address, then add it in your AI app:":
      "Σάρωσε με το κινητό για να αντιγράψεις αυτή τη διεύθυνση συνδέσμου και πρόσθεσέ την στην εφαρμογή AI:",
  "Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (developer mode, no authentication).":
      "Claude: Ρυθμίσεις > Σύνδεσμοι > Προσθήκη προσαρμοσμένου συνδέσμου. ChatGPT: Ρυθμίσεις > Σύνδεσμοι > Δημιουργία (λειτουργία προγραμματιστή, χωρίς έλεγχο ταυτότητας).",
  "Connecting to the relay...": "Σύνδεση με τον αναμεταδότη...",
  "Connected to the relay": "Συνδέθηκε με τον αναμεταδότη",
  "Keep this address private: anyone with it can control VesperTV while it is open.":
      "Κράτα αυτή τη διεύθυνση ιδιωτική: όποιος την έχει μπορεί να ελέγχει το VesperTV όσο είναι ανοιχτό.",
  "Ask on the TV first": "Ερώτηση πρώτα στην τηλεόραση",
  "Playing, hiding, changing settings or clearing history from an AI app waits for OK on the TV.":
      "Η αναπαραγωγή, απόκρυψη, αλλαγή ρυθμίσεων ή διαγραφή ιστορικού από εφαρμογή AI περιμένει OK στην τηλεόραση.",
  "Reset the address": "Επαναφορά διεύθυνσης",
  "The old address stops working; add the new one":
      "Η παλιά διεύθυνση σταματά να λειτουργεί· πρόσθεσε τη νέα",
  "Recent requests": "Πρόσφατα αιτήματα",
  "Talk to VesperTV with your remote's microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.":
      "Μίλα στο VesperTV με το μικρόφωνο του τηλεχειριστηρίου, το κινητό ή γράφοντας. Φέρε τη δική σου AI για περισσότερα ή σύνδεσε την εφαρμογή AI που ήδη χρησιμοποιείς.",
  "Voice, your own AI, AI apps": "Φωνή, η AI σου, εφαρμογές AI",
  "An AI app wants to play {title}.":
      "Μια εφαρμογή AI θέλει να παίξει το {title}.",
  "An AI app wants to open {title}.":
      "Μια εφαρμογή AI θέλει να ανοίξει το {title}.",
  "An AI app wants to hide {count} groups ({words}).":
      "Μια εφαρμογή AI θέλει να κρύψει {count} ομάδες ({words}).",
  "An AI app wants to delete your group {group}.":
      "Μια εφαρμογή AI θέλει να διαγράψει την ομάδα σας {group}.",
  "An AI app wants to show {count} groups ({words}).":
      "Μια εφαρμογή AI θέλει να εμφανίσει {count} ομάδες ({words}).",
  "An AI app wants {game} to play on {channel} in {tab}.":
      "Μια εφαρμογή AI θέλει το {game} να παίζει στο {channel} στο {tab}.",
  "An AI app wants to set the channels of {count} games in {tab}.":
      "Μια εφαρμογή AI θέλει να ορίσει το κανάλι {count} αγώνων στο {tab}.",
  "An AI app wants to switch to the profile {name}.":
      "Μια εφαρμογή AI θέλει να αλλάξει στο προφίλ {name}.",
  "An AI app wants to create the kids profile {name}.":
      "Μια εφαρμογή AI θέλει να δημιουργήσει το παιδικό προφίλ {name}.",
  "An AI app wants to create the profile {name}.":
      "Μια εφαρμογή AI θέλει να δημιουργήσει το προφίλ {name}.",
  "An AI app wants to rename the profile {name} to {new}.":
      "Μια εφαρμογή AI θέλει να μετονομάσει το προφίλ {name} σε {new}.",
  "Delete the profile {name}? Its favourites and history are deleted too.":
      "Διαγραφή του προφίλ {name}; Θα διαγραφούν και τα αγαπημένα και το ιστορικό του.",
  "An AI app wants to let {name} see {count} groups ({words}).":
      "Μια εφαρμογή AI θέλει να επιτρέψει στο {name} να βλέπει {count} ομάδες ({words}).",
  "An AI app wants to block {count} groups ({words}) for {name}.":
      "Μια εφαρμογή AI θέλει να αποκλείσει {count} ομάδες ({words}) για το {name}.",
  "An AI app wants to change the parental PIN.":
      "Μια εφαρμογή AI θέλει να αλλάξει το γονικό PIN.",
  "An AI app wants to edit your playlist: {what}.":
      "Μια εφαρμογή AI θέλει να επεξεργαστεί τη λίστα σας: {what}.",
  "An AI app wants to undo its playlist change: {what}.":
      "Μια εφαρμογή AI θέλει να αναιρέσει την αλλαγή της στη λίστα: {what}.",
  "{n} channels hidden": "{n} κανάλια κρύφτηκαν",
  "{n} channels shown again": "{n} κανάλια εμφανίζονται ξανά",
  "{n} channels renamed": "{n} κανάλια μετονομάστηκαν",
  "fallback channels changed": "τα εφεδρικά κανάλια άλλαξαν",
  "rules changed": "οι κανόνες άλλαξαν",
  "settings changed": "οι ρυθμίσεις άλλαξαν",
  "Nothing found.": "Δεν βρέθηκε τίποτα.",
  "No channel in your playlists carries {game}.":
      "Κανένα κανάλι στις λίστες σας δεν μεταδίδει {game}.",
  "Main guide": "Κύριος οδηγός",
  "Extra guide {number}": "Πρόσθετος οδηγός {number}",
  "Use EPG logo": "Χρήση λογότυπου EPG",
  "Use provider logo": "Χρήση λογότυπου παρόχου",
  "All guide sources": "Όλες οι πηγές οδηγού",
  "No EPG logo": "Χωρίς λογότυπο EPG",
  "Logo selected. Save changes to apply it.":
      "Επιλέχθηκε λογότυπο. Αποθηκεύστε τις αλλαγές για εφαρμογή.",
  "Provider logo selected. Save changes to apply it.":
      "Επιλέχθηκε λογότυπο παρόχου. Αποθηκεύστε τις αλλαγές για εφαρμογή.",
  "The viewer changed. Reopen the playlist editor.":
      "Το προφίλ άλλαξε. Ανοίξτε ξανά τον επεξεργαστή λίστας.",
  "Logo URLs must be HTTP(S) links of at most 1000 characters.":
      "Τα URL λογότυπων πρέπει να είναι σύνδεσμοι HTTP(S) έως 1000 χαρακτήρες.",
  "Guide sources": "Πηγές οδηγού",
  "Guide and logo": "Οδηγός και λογότυπο",
  "Using the channel's default guide match.":
      "Χρησιμοποιείται η προεπιλεγμένη αντιστοίχιση οδηγού του καναλιού.",
  "The TV is loading the guide. Search again when it finishes.":
      "Η τηλεόραση φορτώνει τον οδηγό. Αναζητήστε ξανά όταν ολοκληρωθεί.",
  "No matching guide channels. Try fewer words or Update EPG Now.":
      "Δεν βρέθηκαν αντίστοιχα κανάλια. Δοκιμάστε λιγότερες λέξεις ή Ενημέρωση EPG τώρα.",
  "Decoder": "Αποκωδικοποιητής",
  "Software": "Λογισμικό",
  "Hardware ({api})": "Υλικό ({api})",
  "Stream details from a button in the player bar":
      "Λεπτομέρειες ροής από ένα κουμπί στη γραμμή του προγράμματος αναπαραγωγής",
  "Adds a Data pool button to the player bar (or press I) that opens a card with the stream's details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.":
      "Προσθέτει ένα κουμπί Data pool στη γραμμή αναπαραγωγής (ή πατήστε I) που ανοίγει μια κάρτα με τις λεπτομέρειες της ροής: ανάλυση, καρέ ανά δευτερόλεπτο, κωδικοποιητές, ρυθμό bit, παραλλαγές ποιότητας, κομμάτια ήχου, buffer, HDR και αποκωδικοποιητή.",
  "Arrows or a click swap · Esc to finish":
      "Βέλη ή ένα κλικ για εναλλαγή · Esc για τέλος",
  "Recent": "Πρόσφατα",
  "Start over": "Από την αρχή",
  "Stretched": "Τεντωμένο",
  "Crop": "Περικοπή",
  "Fit height": "Προσαρμογή ύψους",
  "Fit width": "Προσαρμογή πλάτους",
  "Slight zoom": "Ελαφρύ ζουμ",
  "Cinema zoom": "Ζουμ σινεμά",
  "Fit": "Προσαρμογή",
  "Fill": "Γέμισμα",
  // Vesper AI
  "Your watch list is empty.": "Η λίστα σου είναι άδεια.",
  "Added {title} to your watch list": "Το {title} προστέθηκε στη λίστα σου",
  "{title} is already on your watch list": "Το {title} είναι ήδη στη λίστα σου",
  "Ask me anything about what's on: \"play TSN 1\", \"what's on tonight\", \"put on the Habs game\", \"make me a movie night list for Friday\", \"hide every Turkish group\", \"go back 30 seconds\".":
      "Ρώτα με ό,τι θέλεις για το πρόγραμμα: «play TSN 1», «τι παίζει απόψε», «put on the Olympiacos game», «κάνε μου λίστα ταινιών για την Παρασκευή», «κρύψε όλες τις τουρκικές ομάδες», «go back 30 seconds».",
  "Try: \"play TSN 1\", \"what's on\", \"pause\", \"go back 30 seconds\", \"open the movies\", \"put on the Habs game\", \"add this to my watch list\". Add your own AI in Settings > Vesper AI for anything else.":
      "Δοκίμασε: «play TSN 1», «what's on», «pause», «go back 30 seconds», «open the movies», «put on the Olympiacos game», «add this to my watch list». Πρόσθεσε τη δική σου AI στις Ρυθμίσεις > Vesper AI για οτιδήποτε άλλο.",
  "Vesper shortcut": "Συντόμευση Vesper",
  "A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).":
      "Μια γραμμή ✨ Vesper 🎙️ στο μενού της τηλεόρασης, κάτω από την Αναζήτηση (ένα μικρόφωνο στην κεφαλίδα στο κινητό).",
  "Things to ask": "Τι να ρωτήσεις",
  "Without any AI (remote, typing or phone):":
      "Χωρίς AI (τηλεχειριστήριο, πληκτρολόγιο ή κινητό):",
  "\"play TSN 1\" · \"mets RDS\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"what's on TSN 1\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Habs game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"":
      "\"play TSN 1\" · \"pause\" · \"go back 30 seconds\" · \"next channel\" · \"next episode\" · \"back to live\" · \"what's on\" · \"when is the Simpsons on\" · \"open the movies\" · \"search for Dune\" · \"put on the Olympiacos game\" · \"today's games\" · \"add this to my watch list\" · \"my favourites\" · \"help\"",
  "With your AI, or from Claude / ChatGPT:":
      "Με τη δική σου AI ή από το Claude / ChatGPT:",
  "\"make me a movie night list for Friday\" (it goes on your watch list on Home) · \"hide every Turkish group\" · \"what crime shows do I have?\" · \"is the Leafs game on, and on which channel?\" · \"play the newest episode of something like Severance\" · \"pause the TV\" · \"tell the TV dinner is ready\"":
      "«κάνε μου λίστα ταινιών για την Παρασκευή» (μπαίνει στη λίστα σου στην Αρχική) · «κρύψε όλες τις τουρκικές ομάδες» · «τι αστυνομικές σειρές έχω;» · «παίζει ο Ολυμπιακός, και σε ποιο κανάλι;» · «βάλε κάτι σαν το Severance» · «κάνε παύση στην τηλεόραση» · «πες στην τηλεόραση ότι το φαγητό είναι έτοιμο»",
  "Added to watch list": "Προστέθηκε στη λίστα παρακολούθησης",
  "Removed from watch list": "Αφαιρέθηκε από τη λίστα παρακολούθησης",
  "This title's Media Hub source is not available.":
      "Η πηγή Media Hub αυτού του τίτλου δεν είναι διαθέσιμη.",
  "Nothing on your watch list yet. Open a movie or show and choose Watch list.":
      "Η λίστα παρακολούθησης είναι ακόμα άδεια. Ανοίξτε μια ταινία ή σειρά και επιλέξτε Λίστα παρακολούθησης.",
  "Hold OK on a title to take it off the list.":
      "Κρατήστε πατημένο το OK σε έναν τίτλο για να τον αφαιρέσετε από τη λίστα.",
  "Continue Watching · Media Hub": "Συνέχεια παρακολούθησης · Media Hub",
  "Mark as done": "Επισήμανση ως ολοκληρωμένο",
  "Mark as not done": "Επισήμανση ως μη ολοκληρωμένο",
  "Hold OK on a title to mark it done or take it off the list.":
      "Κρατήστε πατημένο το OK σε έναν τίτλο για να τον επισημάνετε ως ολοκληρωμένο ή να τον αφαιρέσετε από τη λίστα.",
  "Watch list": "Λίστα παρακολούθησης",
  "Remove from watch list": "Αφαίρεση από τη λίστα",
  "turn on": "ενεργοποίηση",
  "turn off": "απενεργοποίηση",
  "Hide scores": "Απόκρυψη σκορ",
  "Clear Media Hub history": "Καθαρισμός ιστορικού Media Hub",
  "An AI app wants to change settings: {what}.":
      "Μια εφαρμογή AI θέλει να αλλάξει ρυθμίσεις: {what}.",
  "An AI app wants to: {what}.": "Μια εφαρμογή AI θέλει: {what}.",
  "An AI app wants to clear your watch list.":
      "Μια εφαρμογή AI θέλει να αδειάσει τη λίστα σου.",
  "Game card size": "Μέγεθος καρτών αγώνων",
  "Smaller cards for sitting closer to the TV":
      "Μικρότερες κάρτες για όσους κάθονται πιο κοντά στην τηλεόραση",
  "Medium": "Μεσαίο",
  "The original size, for watching from across the room":
      "Το αρχικό μέγεθος, για παρακολούθηση από την άλλη άκρη του δωματίου",
  "Smaller cards, more games on screen":
      "Μικρότερες κάρτες, περισσότεροι αγώνες στην οθόνη",
  "The most games on screen, for sitting close to the TV":
      "Οι περισσότεροι αγώνες στην οθόνη, για όσους κάθονται κοντά στην τηλεόραση",
  "Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.":
      "Αλλάζει τις κάρτες αγώνων στις σειρές του {tab}, στο Όλα και στο Ζωντανά τώρα. Το Μεγάλο είναι το αρχικό μέγεθος. Αποθηκεύεται για αυτόν τον θεατή.",
  "This TV is on a VPN, so this code goes through the internet.":
      "Αυτή η τηλεόραση είναι σε VPN, οπότε αυτός ο κωδικός περνά μέσω διαδικτύου.",
  "Page does not open? A VPN on this TV can block it: use \"Phone not on this Wi-Fi?\" below.":
      "Η σελίδα δεν ανοίγει; Ένα VPN σε αυτή την τηλεόραση μπορεί να τη μπλοκάρει: χρησιμοποίησε το «Το κινητό δεν είναι σε αυτό το Wi-Fi;» παρακάτω.",
  "Games layout": "Διάταξη αγώνων",
  "Game cards, or a TV guide-style list":
      "Κάρτες αγώνων ή λίστα σαν οδηγός τηλεόρασης",
  "Cards": "Κάρτες",
  "Game cards in rows": "Κάρτες αγώνων σε σειρές",
  "A TV guide-style list, one game per row":
      "Λίστα σαν οδηγός τηλεόρασης, ένας αγώνας ανά γραμμή",
  "Guide lists the day's games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.":
      "Ο Οδηγός δείχνει τους αγώνες της ημέρας κάτω από την αναμέτρηση, έναν ανά γραμμή, με τη λίγκα, το σκορ ή την ώρα έναρξης και το κανάλι. Περνώντας από τις λίγκες αριστερά βλέπεις τους αγώνες τους. Το OK παίζει, ξανά OK για πλήρη οθόνη, κράτημα OK ανοίγει το μενού του αγώνα. Οι Κάρτες μένουν η προεπιλογή. Αποθηκεύεται για αυτόν τον θεατή.",
  "OK: watch  ·  OK again: full screen  ·  Hold OK: game menu":
      "OK: παρακολούθηση  ·  Ξανά OK: πλήρης οθόνη  ·  Κράτημα OK: μενού αγώνα",
  "Sort favourites": "Ταξινόμηση αγαπημένων",
  "Revert to original order": "Επαναφορά αρχικής σειράς",
  "the app's own storage": "χώρο αποθήκευσης της εφαρμογής",
  "Export a backup": "Εξαγωγή αντιγράφου ασφαλείας",
  "Save a backup file anywhere on this Mac":
      "Αποθήκευση αρχείου αντιγράφου ασφαλείας οπουδήποτε σε αυτό το Mac",
  "Backup exported.": "Το αντίγραφο ασφαλείας εξήχθη.",
  "TV home screen": "Αρχική οθόνη τηλεόρασης",
  "Show on the TV home screen": "Εμφάνιση στην αρχική οθόνη της τηλεόρασης",
  "Continue watching and your Watch list in the launcher's Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy.":
      "Συνέχεια παρακολούθησης και η λίστα παρακολούθησής σας στη σειρά Watch Next του launcher, μαζί με μια σειρά με τα αγαπημένα σας κανάλια. Για launcher Android TV όπως το Projectivy.",
  "Continue watching and favourites on the TV launcher":
      "Συνέχεια παρακολούθησης και αγαπημένα στο launcher της τηλεόρασης",
  // iPhone picture-in-picture (2026-11-09).
  "Picture-in-picture": "Εικόνα σε εικόνα",
  "Picture-in-picture isn't available for this stream. It works with live channels from Xtream playlists and MP4 files.":
      "Η εικόνα σε εικόνα δεν είναι διαθέσιμη για αυτή τη ροή. Λειτουργεί με ζωντανά κανάλια από λίστες Xtream και αρχεία MP4.",
  "Picture-in-picture couldn't open this stream.":
      "Η εικόνα σε εικόνα δεν μπόρεσε να ανοίξει αυτή τη ροή.",
  "Opening picture-in-picture…": "Άνοιγμα εικόνας σε εικόνα…",
  "Playing in picture-in-picture": "Αναπαραγωγή σε εικόνα σε εικόνα",
  "Watch here": "Παρακολούθηση εδώ",
  "VesperTV may not use the microphone. Allow Microphone and Speech Recognition in Settings > VesperTV, or type instead.":
      "Το VesperTV δεν μπορεί να χρησιμοποιήσει το μικρόφωνο. Επιτρέψτε Μικρόφωνο και Αναγνώριση ομιλίας στις Ρυθμίσεις > VesperTV ή πληκτρολογήστε.",
  // Downloads and the network folder (recording_service.dart).
  "Like watching": "Όπως στην προβολή",
  "No limit": "Χωρίς όριο",
  "{n} Mbit/s": "{n} Mbit/s",
  "Tonight at {time}": "Απόψε στις {time}",
  "Today at {time}": "Σήμερα στις {time}",
  "Tomorrow at {time}": "Αύριο στις {time}",
  "Download set for {when}. It shows in Recordings.":
      "Η λήψη ορίστηκε: {when}. Εμφανίζεται στις Εγγραφές.",
  "Downloading. It shows in Recordings.":
      "Γίνεται λήψη. Εμφανίζεται στις Εγγραφές.",
  "About {size}": "Περίπου {size}",
  "about {time} at your speed limit ({speed})":
      "περίπου {time} με το όριο ταχύτητάς σας ({speed})",
  "Network folder": "Φάκελος δικτύου",
  "{free} free": "{free} ελεύθερα",
  "Download \"{title}\"": "Λήψη «{title}»",
  "Download {n} episodes": "Λήψη {n} επεισοδίων",
  "A download uses one connection to your provider. On an account with only one, it waits while you watch. It can slow your stream on Wi-Fi, and some providers don't allow downloads.":
      "Μια λήψη χρησιμοποιεί μία σύνδεση στον πάροχό σας. Σε λογαριασμό με μόνο μία, περιμένει όσο παρακολουθείτε. Μπορεί να καθυστερήσει τη ροή σας στο Wi-Fi, και κάποιοι πάροχοι δεν επιτρέπουν λήψεις.",
  "It can slow what you watch on Wi-Fi while it runs.":
      "Όσο τρέχει, μπορεί να καθυστερήσει ό,τι παρακολουθείτε στο Wi-Fi.",
  "Best: download overnight.": "Καλύτερα: λήψη τη νύχτα.",
  "Saves to {where}": "Αποθήκευση σε: {where}",
  "◀ ▶ change the time": "◀ ▶ αλλαγή ώρας",
  "Tap the arrows to change the time": "Πατήστε τα βέλη για αλλαγή ώρας",
  "Download now": "Λήψη τώρα",
  "Waits while you watch, if your account has one connection":
      "Περιμένει όσο παρακολουθείτε, αν ο λογαριασμός σας έχει μία σύνδεση",
  "Download": "Λήψη",
  "Download at {time}": "Λήψη στις {time}",
  "Waiting to download": "Αναμονή λήψης",
  "Downloading {pct}%": "Λήψη {pct}%",
  "Downloading {size}": "Λήψη {size}",
  "Downloaded": "Ολοκληρώθηκε η λήψη",
  "Download stopped": "Η λήψη σταμάτησε",
  "Play what's downloaded": "Αναπαραγωγή όσων έχουν ληφθεί",
  "{done} of {total}": "{done} από {total}",
  "Resume download": "Συνέχιση λήψης",
  "Instead of {time}": "Αντί για {time}",
  "Cancel download": "Ακύρωση λήψης",
  "Stop download": "Διακοπή λήψης",
  "Keeps what has been downloaded": "Κρατά όσα έχουν ήδη ληφθεί",
  "Delete download": "Διαγραφή λήψης",
  "Not enough storage space": "Δεν υπάρχει αρκετός χώρος",
  "Bigger than the space left for recordings":
      "Μεγαλύτερο από τον χώρο που απομένει για εγγραφές",
  "The source sent a short clip, not the file. Try again later or pick another stream.":
      "Η πηγή έστειλε ένα σύντομο κλιπ, όχι το αρχείο. Δοκιμάστε αργότερα ή επιλέξτε άλλη ροή.",
  "This stream is a playlist (HLS), not a file. It can't be downloaded.":
      "Αυτή η ροή είναι λίστα αναπαραγωγής (HLS), όχι αρχείο. Δεν μπορεί να ληφθεί.",
  "Connecting…": "Σύνδεση…",
  "Connected. {free} free.": "Συνδέθηκε. {free} ελεύθερα.",
  "Connected.": "Συνδέθηκε.",
  "Couldn't use this folder: {reason}":
      "Δεν ήταν δυνατή η χρήση του φακέλου: {reason}",
  "Saved. Recordings and downloads go to the network folder.":
      "Αποθηκεύτηκε. Οι εγγραφές και οι λήψεις πηγαίνουν στον φάκελο δικτύου.",
  "Record and download to a shared folder on a computer or NAS on your network, instead of this device. On Windows: right-click a folder > Properties > Sharing.":
      "Εγγραφή και λήψη σε κοινόχρηστο φάκελο σε υπολογιστή ή NAS του δικτύου σας, αντί για αυτή τη συσκευή. Στα Windows: δεξί κλικ σε φάκελο > Ιδιότητες > Κοινή χρήση.",
  "The user name and password stay on this device. Wi-Fi carries the video twice (in, then to the folder), so a wired connection or overnight downloads work best.":
      "Το όνομα χρήστη και ο κωδικός μένουν σε αυτή τη συσκευή. Το Wi-Fi μεταφέρει το βίντεο δύο φορές (εισερχόμενο, μετά προς τον φάκελο), γι' αυτό η ενσύρματη σύνδεση ή οι νυχτερινές λήψεις λειτουργούν καλύτερα.",
  "Shared folder": "Κοινόχρηστος φάκελος",
  "Folder inside it (made if missing)":
      "Φάκελος μέσα σε αυτόν (δημιουργείται αν λείπει)",
  "User name (empty for a guest share)":
      "Όνομα χρήστη (κενό για κοινή χρήση επισκέπτη)",
  "Test": "Δοκιμή",
  "Save and use it": "Αποθήκευση και χρήση",
  "Network folders don't work on this device":
      "Οι φάκελοι δικτύου δεν λειτουργούν σε αυτή τη συσκευή",
  "Wrong user name or password, or no access to this folder":
      "Λάθος όνομα χρήστη ή κωδικός, ή χωρίς πρόσβαση σε αυτόν τον φάκελο",
  "No shared folder with that name":
      "Δεν υπάρχει κοινόχρηστος φάκελος με αυτό το όνομα",
  "The computer didn't answer": "Ο υπολογιστής δεν απάντησε",
  "Address not found": "Η διεύθυνση δεν βρέθηκε",
  "Can't reach the computer (is it on, and sharing turned on?)":
      "Ο υπολογιστής δεν είναι προσβάσιμος (είναι ανοιχτός και με ενεργή κοινή χρήση;)",
  "Address and shared folder are needed":
      "Απαιτούνται διεύθυνση και κοινόχρηστος φάκελος",
  "About the video's own bitrate: to the provider it looks like someone watching. The safest choice.":
      "Περίπου ο ρυθμός bit του ίδιου του βίντεο: για τον πάροχο μοιάζει με κάποιον που παρακολουθεί. Η πιο ασφαλής επιλογή.",
  "As fast as the source sends. Some providers don't allow this.":
      "Όσο γρήγορα στέλνει η πηγή. Κάποιοι πάροχοι δεν το επιτρέπουν.",
  "At most this speed.": "Το πολύ αυτή η ταχύτητα.",
  "Downloads": "Λήψεις",
  "Speed limit: {speed}": "Όριο ταχύτητας: {speed}",
  "Always slower while you watch something.":
      "Πάντα πιο αργά όσο παρακολουθείτε κάτι.",
  "Suggested start: {time}": "Προτεινόμενη έναρξη: {time}",
  "What Download offers first: overnight, while nobody watches":
      "Τι προτείνει πρώτα η Λήψη: τη νύχτα, όταν δεν βλέπει κανείς",
  "Save recordings and downloads to": "Αποθήκευση εγγραφών και λήψεων σε",
  "Set up a network folder": "Ρύθμιση φακέλου δικτύου",
  "Network folder settings": "Ρυθμίσεις φακέλου δικτύου",
  "A shared folder on a computer or NAS (SMB)":
      "Κοινόχρηστος φάκελος σε υπολογιστή ή NAS (SMB)",
  "Downloads: the Download button on a movie or show page.":
      "Λήψεις: το κουμπί Λήψη στη σελίδα μιας ταινίας ή σειράς.",
  "Downloading": "Γίνεται λήψη",
  "Waiting": "Σε αναμονή",
  "Waits for a free connection": "Περιμένει ελεύθερη σύνδεση",
  "Waiting its turn": "Περιμένει τη σειρά του",
  "Downloaded · {size}": "Ολοκληρώθηκε · {size}",
  "Interrupted · {pct}": "Διακόπηκε · {pct}",
  "Stopped · {pct}": "Σταμάτησε · {pct}",
  "This episode: {code}": "Αυτό το επεισόδιο: {code}",
  "{season}: all {n} episodes": "{season}: και τα {n} επεισόδια",
  "{season}: the {n} not downloaded yet":
      "{season}: τα {n} που δεν έχουν ληφθεί",
  "{n} without a downloadable stream, left out.":
      "{n} χωρίς ροή για λήψη, παραλείφθηκαν.",
  "Typing a folder address and password with a remote is painful. Scan this code with your phone camera and fill them in there — they appear here for you to check and save.":
      "Η πληκτρολόγηση διεύθυνσης φακέλου και κωδικού με το τηλεχειριστήριο είναι κουραστική. Σαρώστε αυτόν τον κωδικό με την κάμερα του τηλεφώνου σας και συμπληρώστε τα εκεί — εμφανίζονται εδώ για έλεγχο και αποθήκευση.",
  "Check the details here, then press Save and use it.":
      "Ελέγξτε τα στοιχεία εδώ και πατήστε Αποθήκευση και χρήση.",
  "Home wallpaper": "Ταπετσαρία αρχικής",
  "Shows behind Home when the card you are on has no picture of its own, instead of the live channels' colours.":
      "Εμφανίζεται πίσω από την αρχική όταν η κάρτα που επιλέξατε δεν έχει δική της εικόνα, αντί για τα χρώματα των ζωντανών καναλιών.",
  "Could not read the picture. Choose a JPEG or PNG under 15 MB.":
      "Δεν ήταν δυνατή η ανάγνωση της εικόνας. Επιλέξτε JPEG ή PNG κάτω από 15 MB.",
  "On: your picture shows behind Home.":
      "Ενεργό: η εικόνα σας εμφανίζεται πίσω από την αρχική.",
  "A picture of your own behind Home.":
      "Μια δική σας εικόνα πίσω από την αρχική.",
  "Hide Downloads": "Απόκρυψη λήψεων",
  "Removes the Downloads tab.": "Αφαιρεί την καρτέλα Λήψεις.",
  "Speed, space and where downloads are saved":
      "Ταχύτητα, χώρος και πού αποθηκεύονται οι λήψεις",
  "Space for downloads: {gb} GB": "Χώρος για λήψεις: {gb} GB",
  "{used} used. Downloads stop when this is full or the drive has less than 1 GB left.":
      "{used} σε χρήση. Οι λήψεις σταματούν όταν γεμίσει ή ο δίσκος έχει λιγότερο από 1 GB ελεύθερο.",
  "Save downloads to": "Αποθήκευση λήψεων σε",
  "This computer": "Αυτός ο υπολογιστής",
  "Download set for {when}. It shows in Downloads.":
      "Η λήψη ορίστηκε {when}. Εμφανίζεται στις Λήψεις.",
  "Downloading. It shows in Downloads.":
      "Γίνεται λήψη. Εμφανίζεται στις Λήψεις.",
  "VesperTV has to be open then (minimized is fine).":
      "Το VesperTV πρέπει να είναι ανοιχτό τότε (ελαχιστοποιημένο αρκεί).",
  // Series recording (2026-11-10).
  "Record this show": "Εγγραφή αυτής της εκπομπής",
  "Record series…": "Εγγραφή σειράς…",
  "Record series": "Εγγραφή σειράς",
  "Every showing of {title} on this channel":
      "Κάθε προβολή του {title} σε αυτό το κανάλι",
  "Every showing of {title} on {channel}":
      "Κάθε προβολή του {title} στο {channel}",
  "Stop series recording": "Διακοπή εγγραφής σειράς",
  "Series recording stopped. Recordings made stay.":
      "Η εγγραφή σειράς σταμάτησε. Οι εγγραφές που έγιναν μένουν.",
  "Recordings made stay.": "Οι εγγραφές που έγιναν μένουν.",
  "Cancels {count} scheduled. Recordings made stay.":
      "Ακυρώνει {count} προγραμματισμένες. Οι εγγραφές που έγιναν μένουν.",
  "Every airing": "Κάθε προβολή",
  "Skip repeats": "Παράλειψη επαναλήψεων",
  "Not an episode it already has (same guide description)":
      "Όχι επεισόδιο που υπάρχει ήδη (ίδια περιγραφή στον οδηγό)",
  "Series recording on. Airings are added as the guide lists them.":
      "Εγγραφή σειράς ενεργή. Οι προβολές προστίθενται όταν εμφανίζονται στον οδηγό.",
  "Series recording on: {count} scheduled":
      "Εγγραφή σειράς ενεργή: {count} προγραμματισμένες",
  "{count} skipped (no free connection)":
      "{count} παραλείφθηκαν (καμία ελεύθερη σύνδεση)",
  "Series recordings": "Εγγραφές σειρών",
  "Waiting for the guide": "Αναμονή για τον οδηγό",
  "{count} scheduled": "{count} προγραμματισμένες",
  "Next: {when}": "Επόμενη: {when}",
  "No repeats": "Χωρίς επαναλήψεις",
  // Compact UI (2026-11-10).
  "Compact UI": "Συμπαγής εμφάνιση",
  "Smaller tabs, groups and channel rows so more fit on screen. Just for this profile.":
      "Μικρότερες καρτέλες, ομάδες και σειρές καναλιών, ώστε να χωρούν περισσότερα στην οθόνη. Μόνο για αυτό το προφίλ.",
  // Settings rework (2026-11-10).
  "Playlists & sources": "Λίστες και πηγές",
  "Where your channels, movies and shows come from.":
      "Από πού έρχονται τα κανάλια, οι ταινίες και οι σειρές σας.",
  "TV guide (EPG)": "Οδηγός TV (EPG)",
  "Appearance": "Εμφάνιση",
  "Colours, language, Home, tabs and how lists look.":
      "Χρώματα, γλώσσα, Αρχική, καρτέλες και εμφάνιση λιστών.",
  "Look": "Στυλ",
  "The colour of the focus outline, the selected tab and badges. Each profile has its own.":
      "Το χρώμα του περιγράμματος επιλογής, της επιλεγμένης καρτέλας και των σημάτων. Κάθε προφίλ έχει το δικό του.",
  "Language and clock": "Γλώσσα και ώρα",
  "A picture of your own behind Home and Settings, just for this profile.":
      "Μια δική σας εικόνα πίσω από την Αρχική και τις Ρυθμίσεις, μόνο για αυτό το προφίλ.",
  "Profiles row on Home": "Σειρά προφίλ στην Αρχική",
  "The profile cards at the top of Home.":
      "Οι κάρτες προφίλ στο πάνω μέρος της Αρχικής.",
  "Catch-up group": "Ομάδα Catch-up",
  "The TV tab's Catch-up row (every channel you can replay).":
      "Η γραμμή Catch-up της καρτέλας TV (όλα τα κανάλια με επανάληψη).",
  "Movies & TV Shows": "Ταινίες και σειρές",
  "Audio & subtitles": "Ήχος και υπότιτλοι",
  "On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.":
      "Στα επεισόδια σειρών, η κάρτα Επόμενο μετρά αντίστροφα και το επόμενο επεισόδιο ξεκινά μόνο του. Ποτέ: χωρίς αντίστροφη μέτρηση, το επεισόδιο παίζει ως το τέλος.",
  "Profiles & startup": "Προφίλ και εκκίνηση",
  "Who is watching, and what happens when the app opens.":
      "Ποιος βλέπει και τι γίνεται όταν ανοίγει η εφαρμογή.",
  "Resume last channel": "Συνέχιση τελευταίου καναλιού",
  "What plays after the splash.": "Τι παίζει μετά την οθόνη εκκίνησης.",
  "What plays after the splash. Off: nothing plays at startup (a \"Hold > to resume\" reminder instead).":
      "Τι παίζει μετά την οθόνη εκκίνησης. Ανενεργό: τίποτα δεν παίζει στην εκκίνηση (αντί γι' αυτό, υπενθύμιση «Κρατήστε > για συνέχεια»).",
  "With the guide open": "Με ανοιχτό τον οδηγό",
  "Recordings & downloads": "Εγγραφές και λήψεις",
  "Backup & devices": "Αντίγραφα και συσκευές",
  "Help": "Βοήθεια",
  "Tips, support and how to reach us.":
      "Συμβουλές, υποστήριξη και πώς να μας βρείτε.",
  "Advanced": "Για προχωρημένους",
  "Fixes for some devices and extra tools. Most people never need these.":
      "Διορθώσεις για ορισμένες συσκευές και επιπλέον εργαλεία. Οι περισσότεροι δεν τα χρειάζονται ποτέ.",
  "Device fixes": "Διορθώσεις συσκευής",
  "Hide the picture behind other pages":
      "Απόκρυψη εικόνας πίσω από άλλες σελίδες",
  "Info and tips": "Πληροφορίες και συμβουλές",
  "Keys and services": "Κλειδιά και υπηρεσίες",
  "Start here": "Ξεκινήστε εδώ",
  "An M3U link or an Xtream Codes login":
      "Ένας σύνδεσμος M3U ή ένα λογαριασμός Xtream Codes",
  "Start early": "Έναρξη νωρίτερα",
  "Keep recording": "Συνέχιση εγγραφής",
  "Speed limit": "Όριο ταχύτητας",
  "Suggested start": "Προτεινόμενη έναρξη",
  "Storage": "Αποθήκευση",
  "Space for recordings": "Χώρος για εγγραφές",
  "Space for downloads": "Χώρος για λήψεις",
  "{min} min": "{min} λεπτά",
  "Search settings": "Αναζήτηση ρυθμίσεων",
  "Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.":
      "Πληκτρολογήστε μια λέξη, όπως υπότιτλοι, ώρα ή Atmos. Το OK σε ένα αποτέλεσμα το αλλάζει επί τόπου.",
  "No setting matches \"{query}\".":
      "Καμία ρύθμιση δεν ταιριάζει με «{query}».",
  "{count} more settings match: keep typing.":
      "Ταιριάζουν ακόμη {count} ρυθμίσεις: συνεχίστε να πληκτρολογείτε.",
  // Media Hub sources as one list, Manage from phone, row eye (2026-11-11).
  "Streams": "Ροές",
  "Media servers": "Διακομιστές πολυμέσων",
  "Manage from phone": "Διαχείριση από το κινητό",
  "{n} sources · {on} on": "{n} πηγές · {on} ενεργές",
  "No sources here yet. Add one with Add a source.":
      "Καμία πηγή εδώ ακόμα. Πρόσθεσε μία από την Προσθήκη πηγής.",
  "Add, remove, turn on or off and copy links from your phone.":
      "Πρόσθεσε, αφαίρεσε, ενεργοποίησε ή απενεργοποίησε και αντίγραψε συνδέσμους από το κινητό.",
  "Show the code": "Εμφάνιση κωδικού",
  "Scan it with your phone's camera": "Σάρωσέ τον με την κάμερα του κινητού",
  "Your phone gets this TV's list of sources: add, remove, turn on or off, copy a link. From any network.":
      "Το κινητό σου παίρνει τη λίστα πηγών αυτής της τηλεόρασης: προσθήκη, αφαίρεση, ενεργοποίηση, αντιγραφή συνδέσμου. Από οποιοδήποτε δίκτυο.",
  "Not available right now. Try again in a moment.":
      "Μη διαθέσιμο τώρα. Δοκίμασε ξανά σε λίγο.",
  "Scan with your phone's camera.": "Σάρωσε με την κάμερα του κινητού.",
  "Works from any network while VesperTV is open, for an hour after its last use. On and Under Other are for the profile in use here.":
      "Λειτουργεί από οποιοδήποτε δίκτυο όσο είναι ανοιχτό το VesperTV, για μία ώρα μετά την τελευταία χρήση. Το Ενεργή και το Στα Άλλα ισχύουν για το προφίλ σε χρήση εδώ.",
  "Order, rename, pin or hide its rows":
      "Σειρά, μετονομασία, καρφίτσωμα ή απόκρυψη σειρών",
  "The rows of the Media Hub tab. Hiding a row keeps its source.":
      "Οι σειρές της καρτέλας Media Hub. Η απόκρυψη σειράς κρατά την πηγή της.",
  "Refresh Media Hub": "Ανανέωση Media Hub",
  "Reads every add-on again: new catalogs, logos, versions":
      "Ξαναδιαβάζει κάθε πρόσθετο: νέοι κατάλογοι, λογότυπα, εκδόσεις",
  "Media Hub refreshed.": "Το Media Hub ανανεώθηκε.",
  "Catalogs": "Κατάλογοι",
  'Discover': 'Ανακάλυψη',
  "More catalogs": "Περισσότεροι κατάλογοι",
  "Lists": "Λίστες",
  "Built in": "Ενσωματωμένη",
  "Under Other": "Στα Άλλα",
  "On. OK turns it off, Right for its options.":
      "Ενεργή. Το OK την απενεργοποιεί, Δεξιά για επιλογές.",
  "Off. OK turns it on, Right for its options.":
      "Ανενεργή. Το OK την ενεργοποιεί, Δεξιά για επιλογές.",
  "On for this profile. OK turns it off, Right for its options.":
      "Ενεργή για αυτό το προφίλ. Το OK την απενεργοποιεί, Δεξιά για επιλογές.",
  "Off for this profile. OK turns it on, Right for its options.":
      "Ανενεργή για αυτό το προφίλ. Το OK την ενεργοποιεί, Δεξιά για επιλογές.",
  "Options for {name}: Show under Other, TV add-on, its link and Remove.":
      "Επιλογές για {name}: Εμφάνιση στα Άλλα, πρόσθετο TV, σύνδεσμος και Αφαίρεση.",
  "This removes it from this device.": "Θα αφαιρεθεί από αυτή τη συσκευή.",
  "On this device": "Σε αυτή τη συσκευή",
  "Just for this profile": "Μόνο για αυτό το προφίλ",
  "Its channels in Media Hub > Live TV":
      "Τα κανάλια του στο Media Hub > Ζωντανή TV",
  "See and copy its link": "Δες και αντίγραψε τον σύνδεσμο",
  "From this device": "Από αυτή τη συσκευή",
  "For every profile on this device": "Για όλα τα προφίλ αυτής της συσκευής",
  "Scan, paste the link on your phone":
      "Σάρωσε και επικόλλησε τον σύνδεσμο στο κινητό",
  "Your whole list on your phone": "Όλη η λίστα σου στο κινητό",
  "Sign in once, pick your add-ons": "Σύνδεση μία φορά, διάλεξε πρόσθετα",
  "Your own media server": "Ο δικός σου διακομιστής",
  "Your lists in the Media Hub": "Οι λίστες σου στο Media Hub",
  "OpenSubtitles, or any subtitle add-on":
      "OpenSubtitles ή οποιοδήποτε πρόσθετο υποτίτλων",
  "An add-on link ends with manifest.json.":
      "Ο σύνδεσμος πρόσθετου τελειώνει σε manifest.json.",
  "Checks the link, then adds it": "Ελέγχει τον σύνδεσμο και τον προσθέτει",
  "Other ways": "Άλλοι τρόποι",
  "Show this row": "Εμφάνιση αυτής της σειράς",
  "Hidden": "Κρυφή",
  "OK shows them": "Το OK τους εμφανίζει",
  "Tap to show them": "Πάτα για να εμφανιστούν",
  "Collections": "Συλλογές",
  "Rows of tiles on the Media Hub tab, like Nuvio: each tile opens a page of catalogs from your add-ons.":
      "Σειρές από πλακίδια στην καρτέλα Media Hub, όπως στο Nuvio: κάθε πλακίδιο ανοίγει μια σελίδα με καταλόγους από τα πρόσθετά σας.",
  "Add from a link": "Προσθήκη από σύνδεσμο",
  "A Nuvio collections file (.json)": "Ένα αρχείο συλλογών του Nuvio (.json)",
  "Tiles need their catalogs in your add-ons (AIOMetadata with the same catalogs). Missing ones are left out.":
      "Τα πλακίδια χρειάζονται τους καταλόγους τους στα πρόσθετά σας (AIOMetadata με τους ίδιους καταλόγους). Όσα λείπουν παραλείπονται.",
  "Send the file link from your phone":
      "Στείλτε τον σύνδεσμο του αρχείου από το τηλέφωνό σας",
  "Community pack: Nuvio Perfect Collections":
      "Πακέτο της κοινότητας: Nuvio Perfect Collections",
  "Streaming, genres, studios, decades… made for the AIOMetadata catalogs of the same setup":
      "Streaming, είδη, στούντιο, δεκαετίες… φτιαγμένο για τους καταλόγους AIOMetadata της ίδιας ρύθμισης",
  "Hide their catalogs from the rows":
      "Απόκρυψη των καταλόγων τους από τις σειρές",
  "A catalog in a collection shows only on its tile's page":
      "Ένας κατάλογος μιας συλλογής εμφανίζεται μόνο στη σελίδα του πλακιδίου του",
  "{found} of {n} tiles found in your add-ons":
      "{found} από {n} πλακίδια βρέθηκαν στα πρόσθετά σας",
  "None of its catalogs are in your add-ons: add the AIOMetadata setup it was made for.":
      "Κανένας από τους καταλόγους της δεν είναι στα πρόσθετά σας: προσθέστε τη ρύθμιση AIOMetadata για την οποία φτιάχτηκε.",
  "OK for its options: on or off, Home, order, update, remove.":
      "OK για τις επιλογές της: ενεργοποίηση ή απενεργοποίηση, Αρχική, σειρά, ενημέρωση, αφαίρεση.",
  "Turn on": "Ενεργοποίηση",
  "Update from its link": "Ενημέρωση από τον σύνδεσμό της",
  "{n} collections added. They show on the Media Hub tab.":
      "Προστέθηκαν {n} συλλογές. Εμφανίζονται στην καρτέλα Media Hub.",
  "No collections in that file.": "Δεν υπάρχουν συλλογές σε αυτό το αρχείο.",
  "Collections file link": "Σύνδεσμος αρχείου συλλογών",
  "Rows of tiles, like Nuvio": "Σειρές από πλακίδια, όπως στο Nuvio",
  "This tile's catalogs aren't in your add-ons. Add the add-on its collection was made for (AIOMetadata) with the same catalogs.":
      "Οι κατάλογοι αυτού του πλακιδίου δεν είναι στα πρόσθετά σας. Προσθέστε το πρόσθετο για το οποίο φτιάχτηκε η συλλογή του (AIOMetadata) με τους ίδιους καταλόγους.",
  "{n} catalogs": "{n} κατάλογοι",
  "Show on Home": "Εμφάνιση στην Αρχική",
  "Remove from Home": "Αφαίρεση από την Αρχική",
  "On Home": "Στην Αρχική",
  "Turn off this collection": "Απενεργοποίηση αυτής της συλλογής",
  "{name} is off. Settings > Media Hub sources > Collections turns it back on.":
      "Η συλλογή {name} είναι απενεργοποιημένη. Ρυθμίσεις > Πηγές Media Hub > Συλλογές την ενεργοποιεί ξανά.",
  "Streaming is on. Turn on the other collections here when you want them.":
      "Το Streaming είναι ενεργό. Ενεργοποιήστε τις άλλες συλλογές εδώ όταν τις θέλετε.",
  // Interface size (2026-11-11).
  "Interface size": "Μέγεθος εμφάνισης",
  "Compact": "Συμπαγές",
  "Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.":
      "Το Συμπαγές χωράει περισσότερα στην οθόνη. Το Μεγάλο μεγαλώνει το κείμενο και τις γραμμές για ευκολότερη ανάγνωση. Μόνο για αυτό το προφίλ.",
  // Remote buttons (Settings > Backup & devices > Remote)
  "Play / Pause": "Αναπαραγωγή / Παύση",
  "Stop playback": "Διακοπή αναπαραγωγής",
  "Full screen on the playing channel": "Πλήρης οθόνη στο κανάλι που παίζει",
  "Previous channel": "Προηγούμενο κανάλι",
  "Channel up": "Κανάλι +",
  "Channel down": "Κανάλι -",
  "Channel info": "Πληροφορίες καναλιού",
  "Live guide": "Οδηγός προγράμματος",
  "Next audio track": "Επόμενο κομμάτι ήχου",
  "Subtitles on / off": "Υπότιτλοι ναι / όχι",
  "Picture mode": "Λειτουργία εικόνας",
  "Record this channel": "Εγγραφή αυτού του καναλιού",
  "Player options": "Επιλογές αναπαραγωγής",
  "Side drawer": "Πλαϊνό πάνελ",
  "Last channel": "Τελευταίο κανάλι",
  "Player bar": "Γραμμή αναπαραγωγής",
  "Back to the guide": "Πίσω στον οδηγό",
  "Nothing": "Τίποτα",
  "Fast forward": "Γρήγορη προώθηση",
  "Rewind": "Γρήγορη επιστροφή",
  "Last": "Τελευταίο",
  "Info": "Πληροφορίες",
  "Bookmark": "Σελιδοδείκτης",
  "Assistant": "Βοηθός",
  "Green": "Πράσινο",
  "Yellow": "Κίτρινο",
  "Input": "Είσοδος",
  "Not available here": "Δεν είναι διαθέσιμο εδώ",
  "This stream has one audio track.": "Αυτή η ροή έχει μόνο ένα κομμάτι ήχου.",
  "Audio: {name}": "Ήχος: {name}",
  "Subtitles off": "Υπότιτλοι ανενεργοί",
  "Subtitles on": "Υπότιτλοι ενεργοί",
  "No subtitles in this stream": "Δεν υπάρχουν υπότιτλοι σε αυτή τη ροή",
  "Subtitles: {name}": "Υπότιτλοι: {name}",
  "No live channel is playing.": "Δεν παίζει κανένα ζωντανό κανάλι.",
  "Button {key}": "Κουμπί {key}",
  "Nothing arrived. If you pressed a button, your device keeps it for itself.":
      "Δεν έφτασε τίποτα. Αν πατήσατε κάποιο κουμπί, η συσκευή σας το κρατά για τον εαυτό της.",
  "Buttons your box keeps": "Κουμπιά που κρατά το κουτί σας",
  "If Android says it is a restricted setting":
      "Αν το Android πει ότι είναι περιορισμένη ρύθμιση",
  "Open {app}'s App info, allow restricted settings, then turn it on again.":
      "Ανοίξτε τις πληροφορίες εφαρμογής του {app}, επιτρέψτε τις περιορισμένες ρυθμίσεις και ενεργοποιήστε το ξανά.",
  "Nothing arrived. Your device keeps that button for itself: turn on Buttons your box keeps below, then try again.":
      "Δεν ήρθε τίποτα. Η συσκευή κρατά αυτό το κουμπί για τον εαυτό της: ενεργοποιήστε το «Κουμπιά που κρατά το κουτί σας» παρακάτω και δοκιμάστε ξανά.",
  "{button}: short press": "{button}: σύντομο πάτημα",
  "{button} set. Hold it too? Open the button below.":
      "Το {button} ορίστηκε. Και παρατεταμένο πάτημα; Ανοίξτε το κουμπί παρακάτω.",
  "{button}: hold": "{button}: παρατεταμένο πάτημα",
  "Short press: {action}": "Σύντομο πάτημα: {action}",
  "Hold: {action}": "Παρατεταμένο: {action}",
  "Forget this button": "Ξεχάστε αυτό το κουμπί",
  "Remote buttons": "Κουμπιά τηλεχειριστηρίου",
  "Give your remote's spare buttons a job in {app}: a short press and a hold each. They work while {app} is open, for this profile on this device.":
      "Δώστε μια δουλειά στο {app} στα ελεύθερα κουμπιά του τηλεχειριστηρίου: ένα σύντομο και ένα παρατεταμένο πάτημα το καθένα. Λειτουργούν όσο το {app} είναι ανοιχτό, για αυτό το προφίλ σε αυτή τη συσκευή.",
  "Press the button on your remote now...":
      "Πατήστε τώρα το κουμπί στο τηλεχειριστήριο...",
  "Add a button": "Προσθήκη κουμπιού",
  "OK cancels": "Το OK ακυρώνει",
  "Then choose what it does": "Μετά επιλέξτε τι κάνει",
  "Press: {action}": "Πάτημα: {action}",
  "OK, Back and the arrows keep their jobs. A button set here only does what you set: a hold you leave on Nothing does nothing.":
      "Το OK, το Πίσω και τα βέλη κρατούν τη δουλειά τους. Ένα κουμπί που ορίζεται εδώ κάνει μόνο ό,τι επιλέξατε: ένα παρατεταμένο πάτημα στο Τίποτα δεν κάνει τίποτα.",
  "Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.":
      "Μεταφέρετε όλη τη ρύθμισή σας σε άλλη συσκευή, κρατήστε αντίγραφο ασφαλείας, ενημερώστε το VesperTV και ρυθμίστε το τηλεχειριστήριό σας.",
  "Remote": "Τηλεχειριστήριο",
  "Give spare buttons a job": "Δώστε δουλειά στα ελεύθερα κουμπιά",
  "Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.":
      "Πατήστε ένα κουμπί στο τηλεχειριστήριο και επιλέξτε τι κάνουν ένα σύντομο και ένα παρατεταμένο πάτημα: άνοιγμα Αγαπημένων ή οδηγού, αλλαγή κομματιού ήχου, εγγραφή... Για αυτό το προφίλ σε αυτή τη συσκευή.",
  "Left in the player": "Αριστερά στην αναπαραγωγή",
  "Right in the player": "Δεξιά στην αναπαραγωγή",
  "Up in the player": "Πάνω στην αναπαραγωγή",
  "Down in the player": "Κάτω στην αναπαραγωγή",
  "Hold Left in the player": "Αριστερά στην αναπαραγωγή (κράτημα)",
  "Hold Right in the player": "Δεξιά στην αναπαραγωγή (κράτημα)",
  "Hold Up in the player": "Πάνω στην αναπαραγωγή (κράτημα)",
  "Hold Down in the player": "Κάτω στην αναπαραγωγή (κράτημα)",
  "Held about half a second. With one set, the normal press waits until you let go.":
      "Κρατημένο περίπου μισό δευτερόλεπτο. Όταν έχει οριστεί, το κανονικό πάτημα περιμένει να αφήσετε το πλήκτρο.",
  "In the full-screen player on a live channel, with nothing on screen.":
      "Στην αναπαραγωγή πλήρους οθόνης σε ζωντανό κανάλι, χωρίς τίποτα στην οθόνη.",
  "Reset remote buttons": "Επαναφορά κουμπιών τηλεχειριστηρίου",
  "Forget every button and put the arrows back":
      "Ξεχάστε όλα τα κουμπιά και επαναφέρετε τα βέλη",
  "Forget every button you set and put the player's arrows back as they were?":
      "Να ξεχαστούν όλα τα κουμπιά και να επανέλθουν τα βέλη της αναπαραγωγής όπως ήταν;",
  // Vesper AI: TV guide (EPG) matching confirms.
  "An AI app wants to add a TV guide to {playlist}.":
      "Μια εφαρμογή AI θέλει να προσθέσει έναν οδηγό TV στο {playlist}.",
  "An AI app wants to remove a TV guide from {playlist}.":
      "Μια εφαρμογή AI θέλει να αφαιρέσει έναν οδηγό TV από το {playlist}.",
  "An AI app wants to link {count} channels to the TV guide.":
      "Μια εφαρμογή AI θέλει να συνδέσει {count} κανάλια με τον οδηγό TV.",
  "An AI app wants to unlink {count} channels from the TV guide.":
      "Μια εφαρμογή AI θέλει να αποσυνδέσει {count} κανάλια από τον οδηγό TV.",
  "An AI app wants to undo its TV guide change.":
      "Μια εφαρμογή AI θέλει να αναιρέσει την αλλαγή της στον οδηγό TV.",
  "Goals alert delay": "Καθυστέρηση ειδοποίησης γκολ",
  "Wait before showing a goal, so the popup doesn't come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.":
      "Αναμονή πριν εμφανιστεί ένα γκολ, ώστε η ειδοποίηση να μην έρθει πριν το δείτε. Οι ροές HLS συχνά καθυστερούν 20 έως 30 δευτερόλεπτα. Αποθηκεύεται για αυτό το προφίλ.",
  "{n} seconds": "{n} δευτερόλεπτα",
  // Hold menu on movie / show posters (2026-11-13).
  "Mark every episode watched": "Σήμανση όλων των επεισοδίων ως προβληθέντων",
  "Mark every episode unwatched":
      "Σήμανση όλων των επεισοδίων ως μη προβληθέντων",
  "Mark as watched": "Σήμανση ως προβληθέν",
  "Mark as unwatched": "Σήμανση ως μη προβληθέν",
  "Couldn't load the episodes": "Δεν ήταν δυνατή η φόρτωση των επεισοδίων",
  "{count} episodes marked as watched":
      "{count} επεισόδια σημειώθηκαν ως προβληθέντα",
  "{count} episodes marked as unwatched":
      "{count} επεισόδια σημειώθηκαν ως μη προβληθέντα",
  // Multiview: a recording beside live channels
  "Add a recording": "Προσθήκη εγγραφής",
  "Play a recording here": "Αναπαραγωγή εγγραφής εδώ",
  "Back 30 s": "Πίσω 30 δλ",
  "Forward 30 s": "Μπροστά 30 δλ",
  // Vesper AI on the iPhone / computer player
  "Closed captions are not available in this player.":
      "Οι κλειστοί υπότιτλοι δεν είναι διαθέσιμοι σε αυτό το πρόγραμμα αναπαραγωγής.",
  // App Store build (media servers and Trakt / Simkl only)
  "Reads your sources again": "Διαβάζει ξανά τις πηγές σας",
  "A media server or Trakt / Simkl":
      "Ένας διακομιστής πολυμέσων ή Trakt / Simkl",
  "Your own media server, or your Trakt / Simkl lists.":
      "Ο δικός σας διακομιστής πολυμέσων ή οι λίστες σας στο Trakt / Simkl.",
  "Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.":
      "Συνδέστε τον διακομιστή σας Jellyfin, Emby ή Plex ή τις λίστες σας στο Trakt / Simkl, στις Ρυθμίσεις > Πηγές Media Hub.",
  "Your media server and Trakt / Simkl lists":
      "Ο διακομιστής πολυμέσων σας και οι λίστες σας στο Trakt / Simkl",
  "Give this code to the developer with what happened, so your log can be found.":
      "Δώστε αυτόν τον κωδικό στον προγραμματιστή μαζί με το τι συνέβη, ώστε να βρεθεί το αρχείο καταγραφής σας.",
  "From your media server": "Από τον διακομιστή πολυμέσων σας",
  // App Store build: collections for the viewer's server
  "Bring your own collections for your server":
      "Φέρτε τις δικές σας συλλογές για τον διακομιστή σας",
  "Bring your own collections for your server: rows of tiles on the Media Hub tab, each opening a page of your server's libraries.":
      "Φέρτε τις δικές σας συλλογές για τον διακομιστή σας: σειρές πλακιδίων στην καρτέλα Media Hub, το καθένα ανοίγει μια σελίδα με βιβλιοθήκες του διακομιστή σας.",
  "A collections file (.json)": "Ένα αρχείο συλλογών (.json)",
  "Tiles need their catalogs as libraries on your server. Missing ones are left out.":
      "Τα πλακίδια χρειάζονται τους καταλόγους τους ως βιβλιοθήκες στον διακομιστή σας. Όσα λείπουν παραλείπονται.",
  "{found} of {n} tiles found on your server":
      "Βρέθηκαν {found} από {n} πλακίδια στον διακομιστή σας",
  "None of its catalogs are libraries on your server yet.":
      "Κανένας από τους καταλόγους της δεν είναι ακόμα βιβλιοθήκη στον διακομιστή σας.",
  "This tile's catalogs aren't libraries on your server yet.":
      "Οι κατάλογοι αυτού του πλακιδίου δεν είναι ακόμα βιβλιοθήκες στον διακομιστή σας.",
  // Minimalist (Settings > Appearance)
  "Minimalist": "Μινιμαλιστικό",
  "A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.":
      "Ένα απλό πρόγραμμα IPTV: ο κλασικός συμπαγής οδηγός, ομάδες που κλείνουν, χωρίς Εκλεπτυσμένο φινίρισμα και χωρίς Αρχική, προφίλ, Sports Trak ή Media Hub. Απενεργοποιήστε το για να επιστρέψουν όλα όπως ήταν. Οι καρτέλες μπορούν επίσης να ενεργοποιηθούν ξανά μία μία.",
  "Removes the Home tab.": "Αφαιρεί την καρτέλα Αρχική.",
  "Press Menu again to go to the Apple TV Home screen.":
      "Πατήστε ξανά Menu για να επιστρέψετε στην αρχική οθόνη του Apple TV.",
  // Vesper AI settings tool + guide order (2026-11-14).
  "Hide Home": "Απόκρυψη Αρχικής",
  "An AI app wants to change the order of the TV guides of {playlist}.":
      "Μια εφαρμογή AI θέλει να αλλάξει τη σειρά των οδηγών TV του {playlist}.",
  "No other source for this channel.":
      "Δεν υπάρχει άλλη πηγή για αυτό το κανάλι.",
  "Add another source": "Προσθήκη άλλης πηγής",
  "Any channel, any playlist: tried first if this one fails":
      "Οποιοδήποτε κανάλι, οποιαδήποτε λίστα: δοκιμάζεται πρώτη αν αυτή αποτύχει",
  "Another source for {channel}": "Άλλη πηγή για {channel}",
  "That source is already on the list.": "Αυτή η πηγή είναι ήδη στη λίστα.",
  "Type a channel name.": "Πληκτρολογήστε όνομα καναλιού.",
  "Showing the first {n}. Type more to narrow it down.":
      "Εμφανίζονται τα πρώτα {n}. Πληκτρολογήστε περισσότερα για να περιορίσετε.",
  // Stream badges (2026-11-16).
  "Stream badges": "Σήματα πηγών",
  "Picture badges on Media Hub sources (4K, HDR, Atmos…)":
      "Σήματα με εικόνα στις πηγές του Media Hub (4K, HDR, Atmos…)",
  "Saved. Media Hub sources now show these badges.":
      "Αποθηκεύτηκε. Οι πηγές του Media Hub δείχνουν τώρα αυτά τα σήματα.",
  "This address is not a badge pack.":
      "Αυτή η διεύθυνση δεν είναι πακέτο σημάτων.",
  "Could not download the badge pack ({error}).":
      "Δεν ήταν δυνατή η λήψη του πακέτου σημάτων ({error}).",
  "Show picture badges such as 4K, Dolby Vision or Atmos on Media Hub sources. Paste the address of a badge pack made for Nuvio or Fusion (their badge URL).":
      "Εμφάνιση σημάτων με εικόνα όπως 4K, Dolby Vision ή Atmos στις πηγές του Media Hub. Επικολλήστε τη διεύθυνση ενός πακέτου σημάτων για Nuvio ή Fusion (το URL σημάτων τους).",
  "Without a pack, sources show VesperTV's own tags. Leave empty to turn it off.":
      "Χωρίς πακέτο, οι πηγές δείχνουν τις ετικέτες του VesperTV. Αφήστε το κενό για απενεργοποίηση.",
  "Badge pack address": "Διεύθυνση πακέτου σημάτων",
  "{n} badges in this pack": "{n} σήματα σε αυτό το πακέτο",
  "{n} could not be read and are left out.":
      "{n} δεν διαβάστηκαν και παραλείπονται.",
  "Stream badges saved: {n} badges. Turn them on or off under Stream badges.":
      "Τα σήματα πηγών αποθηκεύτηκαν: {n} σήματα. Ενεργοποιήστε ή απενεργοποιήστε τα στα Σήματα πηγών.",
  "Badge pack removed: sources show VesperTV's own tags.":
      "Το πακέτο σημάτων αφαιρέθηκε: οι πηγές δείχνουν τις ετικέτες του VesperTV.",
  "Show stream badges": "Εμφάνιση σημάτων πηγών",
  "Change badge pack": "Αλλαγή πακέτου σημάτων",
  "Add a badge pack": "Προσθήκη πακέτου σημάτων",
  "Its address, typed or from your phone":
      "Η διεύθυνσή του, πληκτρολογημένη ή από το κινητό σας",
  "Remove badge pack": "Αφαίρεση πακέτου σημάτων",
  "Sources show VesperTV's own tags":
      "Οι πηγές δείχνουν τις ετικέτες του VesperTV",
  "Every stream of a channel in the player's Sources":
      "Όλες οι ροές ενός καναλιού στις Πηγές της αναπαραγωγής",
  "Dispatcharr switched the channel to {stream}.":
      "Το Dispatcharr άλλαξε το κανάλι σε {stream}.",
  "Dispatcharr refused the saved sign-in. Sign in again.":
      "Το Dispatcharr απέρριψε την αποθηκευμένη σύνδεση. Συνδεθείτε ξανά.",
  "Dispatcharr doesn't answer right now.":
      "Το Dispatcharr δεν απαντά αυτή τη στιγμή.",
  "Couldn't find a Dispatcharr server at that address.":
      "Δεν βρέθηκε διακομιστής Dispatcharr σε αυτή τη διεύθυνση.",
  "Connected to {server} as {user}": "Συνδέθηκε στο {server} ως {user}",
  "No playlist loads from this server yet.":
      "Καμία λίστα δεν φορτώνει ακόμα από αυτόν τον διακομιστή.",
  "Playlists on this server: {names}":
      "Λίστες σε αυτόν τον διακομιστή: {names}",
  "In the player, Sources lists every stream Dispatcharr has for the channel. Picking one plays it for you only: other viewers keep theirs.":
      "Στην αναπαραγωγή, οι Πηγές δείχνουν όλες τις ροές που έχει το Dispatcharr για το κανάλι. Η επιλογή ισχύει μόνο για εσάς: οι άλλοι θεατές κρατούν τη δική τους.",
  "Add as a playlist": "Προσθήκη ως λίστα",
  "Sources in the player": "Πηγές στο πρόγραμμα αναπαραγωγής",
  "Which streams Sources lists for a Dispatcharr channel":
      "Ποιες ροές δείχνουν οι Πηγές για ένα κανάλι Dispatcharr",
  "Dispatcharr's first": "Πρώτα του Dispatcharr",
  "Then VesperTV's matches: quality copies, fallbacks, other playlists":
      "Μετά όσες βρίσκει το VesperTV: αντίγραφα άλλης ποιότητας, εφεδρικές, άλλες λίστες",
  "Only Dispatcharr's": "Μόνο του Dispatcharr",
  "The channel and the streams you assigned to it in Dispatcharr":
      "Το κανάλι και οι ροές που του όρισες στο Dispatcharr",
  "Only VesperTV's": "Μόνο του VesperTV",
  "Quality copies, fallbacks and other playlists, as without Dispatcharr":
      "Αντίγραφα άλλης ποιότητας, εφεδρικές και άλλες λίστες, όπως χωρίς Dispatcharr",
  "An AI app wants to save the network folder {folder}.":
      "Μια εφαρμογή AI θέλει να αποθηκεύσει τον φάκελο δικτύου {folder}.",
  "An AI app wants to forget the network folder {folder}.":
      "Μια εφαρμογή AI θέλει να ξεχάσει τον φάκελο δικτύου {folder}.",
  "Select…": "Επιλογή…",
  "Stop selecting": "Τέλος επιλογής",
  "{count} added to Favourites": "{count} προστέθηκαν στα Αγαπημένα",
  "{count} removed from Favourites": "{count} αφαιρέθηκαν από τα Αγαπημένα",
  "Add to group…": "Προσθήκη σε ομάδα…",
  "Add {count} channels to": "Προσθήκη {count} καναλιών σε",
  "{count} added to {group}": "{count} προστέθηκαν στο {group}",
  "{count} selected · OK: tick · Hold OK: see options · Back: done":
      "{count} επιλεγμένα · OK: σημείωση · Κράτα OK: επιλογές · Πίσω: τέλος",
  "Subscription ended": "Η συνδρομή έληξε",
  "Subscription ends today": "Η συνδρομή λήγει σήμερα",
  "Subscription ends tomorrow": "Η συνδρομή λήγει αύριο",
  "Subscription ends in {days} days": "Η συνδρομή λήγει σε {days} ημέρες",
  "Renew with your provider so it keeps playing.":
      "Ανανέωσε με τον πάροχό σου για να συνεχίσει η αναπαραγωγή.",
  "Add another playlist from it": "Προσθήκη άλλης λίστας από αυτόν",
  "Dispatcharr merges several provider streams into each channel. Sign in to load its channels and to pick those streams from the player's Sources.":
      "Το Dispatcharr συγκεντρώνει πολλές ροές παρόχων σε κάθε κανάλι. Συνδεθείτε για να φορτώσετε τα κανάλια του και να επιλέγετε αυτές τις ροές από τις Πηγές της αναπαραγωγής.",
  "Your password is only sent to your server, once. VesperTV keeps your Dispatcharr API key (an existing one is reused, never replaced), not the password.":
      "Ο κωδικός σας στέλνεται μόνο στον διακομιστή σας, μία φορά. Το VesperTV κρατά το κλειδί API του Dispatcharr (ένα υπάρχον επαναχρησιμοποιείται, δεν αντικαθίσταται ποτέ), όχι τον κωδικό.",
  "Too many tries. Wait a minute, then connect again.":
      "Πάρα πολλές προσπάθειες. Περιμένετε ένα λεπτό και συνδεθείτε ξανά.",
  "This Dispatcharr user has no XC password, so it would be added as an M3U playlist. For an Xtream playlist (steadier, with catch-up, movies and shows), give the user an XC password in Dispatcharr (Users > Edit), then come back here.":
      "Αυτός ο χρήστης Dispatcharr δεν έχει κωδικό XC, οπότε θα προστεθεί ως λίστα M3U. Για λίστα Xtream (πιο σταθερή, με catch-up, ταινίες και σειρές), δώστε στον χρήστη κωδικό XC στο Dispatcharr (Users > Edit) και επιστρέψτε εδώ.",
  "Enter the server address, then your user name and password or your API key.":
      "Εισαγάγετε τη διεύθυνση του διακομιστή και μετά το όνομα χρήστη και τον κωδικό ή το κλειδί API.",
  "Dispatcharr refused this API key.":
      "Το Dispatcharr απέρριψε αυτό το κλειδί API.",
  "Or your API key": "Ή το κλειδί API σας",
  "Instead of the user name and password": "Αντί για όνομα χρήστη και κωδικό",
  "Your Dispatcharr only allows the password sign-in from some networks. Use your API key instead.":
      "Το Dispatcharr σας επιτρέπει τη σύνδεση με κωδικό μόνο από ορισμένα δίκτυα. Χρησιμοποιήστε το κλειδί API.",
  "Dispatcharr refused the sign-in (HTTP {code}).":
      "Το Dispatcharr απέρριψε τη σύνδεση (HTTP {code}).",
  "Your password works, but your server refused to hand over your API key (HTTP {code}). Paste your API key instead.":
      "Ο κωδικός σας λειτουργεί, αλλά ο διακομιστής αρνήθηκε να δώσει το κλειδί API (HTTP {code}). Επικολλήστε το κλειδί API.",
  // Tuliprox (2026-11-19)
  "Tuliprox refused the saved sign-in. Sign in again.":
      "Το Tuliprox απέρριψε την αποθηκευμένη σύνδεση. Συνδεθείτε ξανά.",
  "Tuliprox doesn't answer right now.":
      "Το Tuliprox δεν απαντά αυτή τη στιγμή.",
  "This login can't see the server's streams. Sign in with an admin login to list a channel's sources.":
      "Αυτή η σύνδεση δεν βλέπει τις ροές του διακομιστή. Συνδεθείτε με λογαριασμό διαχειριστή για να δείτε τις πηγές ενός καναλιού.",
  "Enter the Web UI address, your user name and password.":
      "Εισαγάγετε τη διεύθυνση του Web UI, το όνομα χρήστη και τον κωδικό σας.",
  "Couldn't find a Tuliprox Web UI at that address. Add its path, for example /admin.":
      "Δεν βρέθηκε Web UI του Tuliprox σε αυτή τη διεύθυνση. Προσθέστε τη διαδρομή του, για παράδειγμα /admin.",
  "Tuliprox refused the sign-in (HTTP {code}).":
      "Το Tuliprox απέρριψε τη σύνδεση (HTTP {code}).",
  "Watching now: {n}": "Βλέπουν τώρα: {n}",
  "Provider connections in use": "Συνδέσεις παρόχων σε χρήση",
  "In the player, Sources lists the providers Tuliprox merged into the channel and the one on air. Picking one switches the stream on the server, for everyone watching that channel.":
      "Στο πρόγραμμα αναπαραγωγής, οι Πηγές δείχνουν τους παρόχους που ένωσε το Tuliprox στο κανάλι και αυτόν που παίζει τώρα. Αν επιλέξετε έναν, η ροή αλλάζει στον διακομιστή, για όλους όσους βλέπουν το κανάλι.",
  "Tuliprox can merge the same channel from several providers into one and switch between them on the server. Sign in with your Tuliprox Web UI login to see and switch those sources from the player's Sources.":
      "Το Tuliprox μπορεί να ενώσει το ίδιο κανάλι από πολλούς παρόχους σε ένα και να αλλάζει ανάμεσά τους στον διακομιστή. Συνδεθείτε με τον λογαριασμό σας στο Web UI του Tuliprox για να βλέπετε και να αλλάζετε αυτές τις πηγές από τις Πηγές του προγράμματος αναπαραγωγής.",
  "Web UI address": "Διεύθυνση Web UI",
  "Your password is only sent to your server, once. VesperTV keeps a sign-in token, not the password.":
      "Ο κωδικός σας στέλνεται μόνο στον διακομιστή σας, μία φορά. Το VesperTV κρατά ένα διακριτικό σύνδεσης, όχι τον κωδικό.",
  "Changing source to {stream}…": "Αλλαγή πηγής σε {stream}…",
  "Source changed to {stream}.": "Η πηγή άλλαξε: {stream}.",
  "Source {n}": "Πηγή {n}",
  "Not working right now": "Δεν λειτουργεί αυτή τη στιγμή",
  "Someone else is watching this channel on the server, so its source can't be switched just for you.":
      "Κάποιος άλλος παρακολουθεί αυτό το κανάλι στον διακομιστή, οπότε η πηγή του δεν μπορεί να αλλάξει μόνο για εσάς.",
  "Tuliprox is already switching. Try again in a moment.":
      "Το Tuliprox ήδη αλλάζει πηγή. Δοκιμάστε ξανά σε λίγο.",
  "Wait a moment before switching again.":
      "Περιμένετε λίγο πριν αλλάξετε ξανά.",
  "That source didn't start. Still on the one before.":
      "Αυτή η πηγή δεν ξεκίνησε. Παραμένει η προηγούμενη.",
  "Tuliprox couldn't start this channel from any of its sources. Try again later, or pick another channel.":
      "Το Tuliprox δεν μπόρεσε να ξεκινήσει αυτό το κανάλι από καμία πηγή του. Δοκιμάστε αργότερα ή διαλέξτε άλλο κανάλι.",
  "Your account is already watching on all the screens it allows. Stop one of them, or wait a moment and try again.":
      "Ο λογαριασμός σας παίζει ήδη σε όλες τις οθόνες που επιτρέπει. Σταματήστε μία ή περιμένετε λίγο και δοκιμάστε ξανά.",
  "All of the server's provider connections are in use. Try again later, or watch a channel that's already playing.":
      "Όλες οι συνδέσεις παρόχου του διακομιστή χρησιμοποιούνται. Δοκιμάστε αργότερα ή δείτε ένα κανάλι που ήδη παίζει.",
  "A stream or recording with a higher priority took this connection.":
      "Μια ροή ή εγγραφή με υψηλότερη προτεραιότητα πήρε αυτή τη σύνδεση.",
  "Your account on this server has expired.":
      "Ο λογαριασμός σας σε αυτόν τον διακομιστή έχει λήξει.",
  "The server is still setting up this account. Try again in a few minutes.":
      "Ο διακομιστής ακόμη ρυθμίζει αυτόν τον λογαριασμό. Δοκιμάστε ξανά σε λίγα λεπτά.",
  "The stream session ended. Start the channel again.":
      "Η συνεδρία ροής έληξε. Ξεκινήστε ξανά το κανάλι.",
  "This source is in maintenance. Try again later.":
      "Αυτή η πηγή είναι σε συντήρηση. Δοκιμάστε αργότερα.",
  "Playing now on the server, ready to join (in Sources): {channels}":
      "Παίζουν τώρα στον διακομιστή, έτοιμα για συμμετοχή (στις Πηγές): {channels}",
  "Playing now on the server": "Παίζει τώρα στον διακομιστή",
  "Tuliprox didn't switch the source.": "Το Tuliprox δεν άλλαξε την πηγή.",
  "Switch a channel's providers from the player's Sources":
      "Αλλαγή παρόχων ενός καναλιού από τις Πηγές του προγράμματος αναπαραγωγής",
  "Add a playlist from this server": "Προσθήκη λίστας από αυτόν τον διακομιστή",
  "Use an existing user": "Χρήση υπάρχοντος χρήστη",
  "Pick a user, then type its password":
      "Επιλέξτε χρήστη και πληκτρολογήστε τον κωδικό του",
  "Create a user for this TV": "Δημιουργία χρήστη για αυτή την τηλεόραση",
  "A new user with 1 connection and a password VesperTV picks":
      "Νέος χρήστης με 1 σύνδεση και κωδικό που επιλέγει το VesperTV",
  "This login can't manage the server's users.":
      "Αυτή η σύνδεση δεν μπορεί να διαχειριστεί τους χρήστες του διακομιστή.",
  "Pick a user": "Επιλογή χρήστη",
  "Which playlist?": "Ποια λίστα;",
  "Create {user} on {playlist}?": "Δημιουργία του {user} στη λίστα {playlist};",
  "1 connection, a password VesperTV picks. You can delete the user in the Tuliprox Web UI.":
      "1 σύνδεση, κωδικός από το VesperTV. Μπορείτε να διαγράψετε τον χρήστη στο Web UI του Tuliprox.",
  "Tuliprox didn't create the user (HTTP {code}).":
      "Το Tuliprox δεν δημιούργησε τον χρήστη (HTTP {code}).",
  "Tuliprox's first": "Πρώτα του Tuliprox",
  "Only Tuliprox's": "Μόνο του Tuliprox",
  "The channel and the providers Tuliprox merged into it":
      "Το κανάλι και οι πάροχοι που ένωσε σε αυτό το Tuliprox",
  "Quality copies, fallbacks and other playlists, as without Tuliprox":
      "Αντίγραφα ποιότητας, εφεδρικές πηγές και άλλες λίστες, όπως χωρίς Tuliprox",
  "Which streams Sources lists for a Tuliprox channel":
      "Ποιες ροές δείχνουν οι Πηγές για ένα κανάλι Tuliprox",
  "Fallback": "Εφεδρική",
  // TV launcher "Live now in Sports" row (2026-11-21).
  "Live games on the TV home screen":
      "Ζωντανοί αγώνες στην αρχική οθόνη της TV",
  "Live now in Sports": "Ζωντανά στα Αθλητικά",
  "A \"Live now in Sports\" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game's channel.":
      "Μια σειρά «Ζωντανά στα Αθλητικά» με τους αγώνες που παίζονται τώρα στις λίγκες σας στο Sports Trak και τους μεταδίδει ένα από τα κανάλια σας. Μια κάρτα παίζει το κανάλι του αγώνα.",
  // Update channel (2026-11-21).
  "Test build {version} is available": "Δοκιμαστική έκδοση {version} διαθέσιμη",
  "Update channel": "Κανάλι ενημερώσεων",
  "Stable": "Σταθερή",
  "Test builds": "Δοκιμαστικές εκδόσεις",
  "One tested update a week.": "Μία δοκιμασμένη ενημέρωση την εβδομάδα.",
  "Fixes as soon as they are made, before the weekly update. A test build can have new bugs: send a log if something breaks.":
      "Οι διορθώσεις μόλις γίνουν, πριν από την εβδομαδιαία ενημέρωση. Μια δοκιμαστική έκδοση μπορεί να έχει νέα σφάλματα: στείλτε ένα αρχείο καταγραφής αν κάτι χαλάσει.",
  "Player": "Αναπαραγωγή",
  "Player bar transparency": "Διαφάνεια γραμμής αναπαραγωγής",
  "Options row transparency": "Διαφάνεια σειράς επιλογών",
  "The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear.":
      "Η γραμμή πληροφοριών καναλιού κάτω και η γραμμή ταινιών / επεισοδίων. 0% αδιαφανές, 15% όπως πριν, 100% διάφανο.",
  "The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear.":
      "Η σειρά κουμπιών που ανοίγει με Κάτω (Κανάλια, Υπότιτλοι, Multiview...). 0% αδιαφανές, 15% όπως πριν, 100% διάφανο.",
  // Silo connector (2026-11-21).
  "Connect a media server": "Σύνδεση διακομιστή πολυμέσων",
  "Jellyfin, Emby or Plex": "Jellyfin, Emby ή Plex",
  "Connect Silo": "Σύνδεση Silo",
  "Sign in with a code on this screen, then pick a profile":
      "Συνδεθείτε με έναν κωδικό σε αυτή την οθόνη και επιλέξτε προφίλ",
  "Sign in to your Silo server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server.":
      "Συνδεθείτε στον διακομιστή Silo σας: οι βιβλιοθήκες ταινιών και σειρών του εμφανίζονται στο Media Hub. Τα αρχεία παίζουν όπως είναι αποθηκευμένα στον διακομιστή.",
  "Couldn't find a Silo server at that address.":
      "Δεν βρέθηκε διακομιστής Silo σε αυτή τη διεύθυνση.",
  "On your phone, scan the QR code, or open {url} and enter this code:":
      "Στο τηλέφωνό σας, σαρώστε τον κωδικό QR ή ανοίξτε το {url} και εισαγάγετε αυτόν τον κωδικό:",
  "Sign in with a password instead": "Σύνδεση με κωδικό πρόσβασης",
  "Sign in with a code instead": "Σύνδεση με κωδικό",
  "Sign-in was refused on the server.":
      "Η σύνδεση απορρίφθηκε στον διακομιστή.",
  "Could not connect to Silo. Try again.":
      "Δεν ήταν δυνατή η σύνδεση με το Silo. Δοκιμάστε ξανά.",
  "Too many tries. Try again in a few minutes.":
      "Πάρα πολλές προσπάθειες. Δοκιμάστε ξανά σε λίγα λεπτά.",
  "Choose a profile": "Επιλέξτε προφίλ",
  "PIN for {name}": "PIN για {name}",
  "Wrong PIN.": "Λάθος PIN.",
  "Sign in": "Σύνδεση",
  "The server sign-in has expired. Connect the server again in Settings.":
      "Η σύνδεση με τον διακομιστή έληξε. Συνδέστε ξανά τον διακομιστή στις Ρυθμίσεις.",
  "The server can't play this file: {reason}":
      "Ο διακομιστής δεν μπορεί να παίξει αυτό το αρχείο: {reason}",
  "The server can't play this file right now.":
      "Ο διακομιστής δεν μπορεί να παίξει αυτό το αρχείο αυτή τη στιγμή.",
  // Apple TV touch surface (2026-11-21).
  "Touch surface": "Επιφάνεια αφής",
  "How lightly a swipe on the Siri Remote moves the selection. This device only.":
      "Πόσο ελαφρύ σύρσιμο στο Siri Remote μετακινεί την επιλογή. Μόνο αυτή η συσκευή.",
  "Less sensitive": "Λιγότερο ευαίσθητη",
  "Very sensitive": "Πολύ ευαίσθητη",
  // First launch > From another device (2026-11-22).
  "From another device": "Από άλλη συσκευή",
  "Already use VesperTV on another device? Bring your playlists, favourites and settings here.":
      "Χρησιμοποιείτε ήδη το VesperTV σε άλλη συσκευή; Φέρτε εδώ τις λίστες, τα αγαπημένα και τις ρυθμίσεις σας.",
  "Both devices stay up to date. On the other device: Settings > Backup & devices > Sync > Link a device, then enter its code here.":
      "Και οι δύο συσκευές μένουν ενημερωμένες. Στην άλλη συσκευή: Ρυθμίσεις > Αντίγραφα και συσκευές > Συγχρονισμός > Σύνδεση συσκευής και μετά εισαγάγετε τον κωδικό της εδώ.",
  "Receive a transfer": "Λήψη μεταφοράς",
  "Copies everything once. On the other device: Settings > Backup & devices > Transfer to another device > Send from this device.":
      "Αντιγράφει τα πάντα μία φορά. Στην άλλη συσκευή: Ρυθμίσεις > Αντίγραφα και συσκευές > Μεταφορά σε άλλη συσκευή > Αποστολή από αυτή τη συσκευή.",
  "Restore a backup": "Επαναφορά αντιγράφου ασφαλείας",
  "From a backup file VesperTV saved":
      "Από αρχείο αντιγράφου ασφαλείας που αποθήκευσε το VesperTV",
  // Backup folder (iPhone / iPad) + iCloud backups (2026-11-22).
  "this Apple TV": "Apple TV",
  "Sign in to iCloud in this device's Settings to keep backups in iCloud.":
      "Συνδεθείτε στο iCloud από τις Ρυθμίσεις αυτής της συσκευής για να κρατάτε αντίγραφα ασφαλείας στο iCloud.",
  "iCloud is restricted on this device.":
      "Το iCloud είναι περιορισμένο σε αυτή τη συσκευή.",
  "iCloud backups aren't available in this build yet.":
      "Τα αντίγραφα ασφαλείας στο iCloud δεν είναι ακόμη διαθέσιμα σε αυτή την έκδοση.",
  "iCloud can't be reached right now. Try again later.":
      "Το iCloud δεν είναι προσβάσιμο αυτή τη στιγμή. Δοκιμάστε ξανά αργότερα.",
  "Your iCloud storage is full.": "Ο αποθηκευτικός χώρος iCloud είναι γεμάτος.",
  "Restore from iCloud": "Επαναφορά από το iCloud",
  "Backups your iPhone, iPad or Apple TV saved to iCloud with this Apple ID. Each device keeps its newest one there.":
      "Αντίγραφα ασφαλείας που αποθήκευσε το iPhone, το iPad ή το Apple TV σας στο iCloud με αυτό το Apple ID. Κάθε συσκευή κρατά εκεί το πιο πρόσφατο.",
  "No backups in iCloud yet. On the other device: Settings > Backup & devices > Backup & restore > Also save to iCloud.":
      "Δεν υπάρχουν ακόμη αντίγραφα στο iCloud. Στην άλλη συσκευή: Ρυθμίσεις > Αντίγραφα και συσκευές > Αντίγραφα ασφαλείας και επαναφορά > Αποθήκευση και στο iCloud.",
  "Backup saved to {path}, but not to iCloud: {error}":
      "Το αντίγραφο αποθηκεύτηκε στο {path}, αλλά όχι στο iCloud: {error}",
  "Backup folder": "Φάκελος αντιγράφων",
  "Backups now go to {name}.": "Τα αντίγραφα πηγαίνουν τώρα στο {name}.",
  "On this device. Choose iCloud Drive, OneDrive or a network share in Files instead.":
      "Σε αυτή τη συσκευή. Επιλέξτε αντί γι’ αυτό το iCloud Drive, το OneDrive ή έναν κοινόχρηστο φάκελο δικτύου στα Αρχεία.",
  "Also save to iCloud": "Αποθήκευση και στο iCloud",
  "Each backup also goes to your iCloud, so your other Apple devices (Apple TV too) can restore it. iCloud keeps the newest one from this device.":
      "Κάθε αντίγραφο πηγαίνει και στο iCloud σας, ώστε οι άλλες συσκευές Apple (και το Apple TV) να μπορούν να το επαναφέρουν. Το iCloud κρατά το πιο πρόσφατο από αυτή τη συσκευή.",
  "From a backup your iPhone, iPad or Apple TV saved to iCloud":
      "Από αντίγραφο που αποθήκευσε το iPhone, το iPad ή το Apple TV σας στο iCloud",
  "Switches the TV to the video's frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV's Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don't switch again.":
      "Αλλάζει την τηλεόραση στον ρυθμό καρέ του βίντεο μόλις ξεκινήσει (50 Hz για βρετανικά και ευρωπαϊκά κανάλια, 24 Hz για ταινίες), για ομαλή κίνηση. Ενεργοποιήστε επίσης το Ταίριασμα ρυθμού καρέ στις Ρυθμίσεις > Βίντεο και ήχος > Ταίριασμα περιεχομένου του Apple TV (tvOS 17 ή νεότερο). Η οθόνη μαυρίζει για ένα-δύο δευτερόλεπτα κατά την αλλαγή· κανάλια με τον ίδιο ρυθμό δεν αλλάζουν ξανά.",
  "Frame rate": "Ρυθμός καρέ",
  "Sound out": "Έξοδος ήχου",
  "Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV's home screen when VesperTV is in its top row (Top Shelf).":
      "Συνέχεια παρακολούθησης, νέα επεισόδια, η λίστα παρακολούθησής σας και τα αγαπημένα σας κανάλια πάνω από την αρχική οθόνη του Apple TV όταν το VesperTV είναι στην πάνω σειρά (Top Shelf).",
  "Rename group": "Μετονομασία ομάδας",
  "You already have a group named {group}.":
      "Έχετε ήδη μια ομάδα με το όνομα {group}.",
  "{group} now holds both groups. Hold OK on it > Use the provider's name to split them.":
      "Η ομάδα {group} περιέχει τώρα και τις δύο ομάδες. Κρατήστε πατημένο το OK πάνω της > Χρήση του ονόματος του παρόχου για να τις χωρίσετε.",
  "{group} is now called {name}.": "Η ομάδα {group} λέγεται τώρα {name}.",
  "I could not find the group \"{title}\".": "Δεν βρήκα την ομάδα «{title}».",
  "An AI app wants to rename your group {group} to {name}.":
      "Μια εφαρμογή AI θέλει να μετονομάσει την ομάδα σας {group} σε {name}.",
  "No profile": "Κανένα προφίλ",
  "Every profile": "Όλα τα προφίλ",
  "Only this profile ({name})": "Μόνο αυτό το προφίλ ({name})",
  "Which profiles get it?": "Ποια προφίλ θα το έχουν;",
  "Only this profile": "Μόνο αυτό το προφίλ",
  "This profile": "Αυτό το προφίλ",
  "Already added, now also on for the profiles you picked: {names}":
      "Έχουν ήδη προστεθεί, τώρα ενεργά και για τα προφίλ που επιλέξατε: {names}",
  "Added, off for this profile": "Προστέθηκε, ανενεργό για αυτό το προφίλ",
  "{name} was already added for other profiles. It is on for the profiles you picked now.":
      "Το {name} είχε ήδη προστεθεί για άλλα προφίλ. Τώρα είναι ενεργό για τα προφίλ που επιλέξατε.",
  "Always hidden on a Kids profile": "Πάντα κρυφό σε παιδικό προφίλ",
  "Groups named XXX, Adult, Porn or 18+ are always hidden on a Kids profile.":
      "Οι ομάδες με όνομα XXX, Adult, Porn ή 18+ είναι πάντα κρυφές σε παιδικό προφίλ.",
  "Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player's game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs.":
      "Όταν είναι απενεργοποιημένο, κλείνουν όλες οι λειτουργίες αθλημάτων σε αυτή τη συσκευή: η καρτέλα, η Λειτουργία αθλητικών, οι αγώνες στην Αρχική και στην αρχική οθόνη της TV, οι ειδοποιήσεις γκολ, οι υπενθυμίσεις αγώνων και οι καρτέλες αγώνα του player. Οι λίγκες, οι ομάδες και οι επιλογές σας διατηρούνται. Για να κρύψετε μόνο την καρτέλα, πηγαίνετε στις Ρυθμίσεις > Διεπαφή > Καρτέλες.",
  "Allow {app} to install apps on the next screen, then come back and press this again.":
      "Επιτρέψτε στο {app} να εγκαθιστά εφαρμογές στην επόμενη οθόνη, μετά επιστρέψτε και πατήστε ξανά εδώ.",
  "Downloading…": "Λήψη…",
  "A recording on the Tuliprox server failed.":
      "Μια εγγραφή στον διακομιστή Tuliprox απέτυχε.",
  "A recording on the Tuliprox server is ready.":
      "Μια εγγραφή στον διακομιστή Tuliprox είναι έτοιμη.",
  "Another device on your account took over this stream.":
      "Μια άλλη συσκευή του λογαριασμού σας πήρε αυτή τη ροή.",
  "Channel {id}": "Κανάλι {id}",
  "Delete from the server": "Διαγραφή από τον διακομιστή",
  "Every {day} at {time}": "Κάθε {day} στις {time}",
  "Not working right now · tried again in {n} s":
      "Δεν λειτουργεί τώρα · νέα δοκιμή σε {n} δ",
  "On the Tuliprox server": "Στον διακομιστή Tuliprox",
  "On the Tuliprox server ({server})": "Στον διακομιστή Tuliprox ({server})",
  "On your own connection now. Pick a source in Sources to switch just for you.":
      "Είστε τώρα στη δική σας σύνδεση. Επιλέξτε πηγή στις Πηγές για να αλλάξετε μόνο για εσάς.",
  "Only a .ts stream can get its own connection. This one plays as HLS.":
      "Μόνο μια ροή .ts μπορεί να έχει δική της σύνδεση. Αυτή παίζει ως HLS.",
  "Record on the server": "Εγγραφή στον διακομιστή",
  "Record weekly on the server": "Εβδομαδιαία εγγραφή στον διακομιστή",
  "Recording is switched off on this server.":
      "Η εγγραφή είναι απενεργοποιημένη σε αυτόν τον διακομιστή.",
  "Someone else is watching this channel on the server. Pick \"Your own connection\" in Sources first, then the source.":
      "Κάποιος άλλος βλέπει αυτό το κανάλι στον διακομιστή. Επιλέξτε πρώτα «Η δική σας σύνδεση» στις Πηγές και μετά την πηγή.",
  "Stop it and cancel the ones coming up": "Διακοπή και ακύρωση των επόμενων",
  "Stop weekly recording": "Διακοπή εβδομαδιαίας εγγραφής",
  "Stopping": "Διακόπτεται",
  "The server didn't take the recording.":
      "Ο διακομιστής δεν δέχτηκε την εγγραφή.",
  "The server is already recording as many shows as you are allowed at that time.":
      "Ο διακομιστής ήδη γράφει όσες εκπομπές επιτρέπεται εκείνη την ώρα.",
  "The server is already recording this show.":
      "Ο διακομιστής ήδη γράφει αυτή την εκπομπή.",
  "The server records {title} every week.":
      "Ο διακομιστής θα γράφει το {title} κάθε εβδομάδα.",
  "The server records {title}.": "Ο διακομιστής θα γράψει το {title}.",
  "The server's disk is full.": "Ο δίσκος του διακομιστή είναι γεμάτος.",
  "This Tuliprox version can only record weekly. A one-time recording needs a newer Tuliprox.":
      "Αυτή η έκδοση του Tuliprox γράφει μόνο εβδομαδιαία. Μια μεμονωμένη εγγραφή χρειάζεται νεότερο Tuliprox.",
  "This account may not record on the server.":
      "Αυτός ο λογαριασμός δεν μπορεί να γράψει στον διακομιστή.",
  "This show has already ended or has no times in the guide.":
      "Αυτή η εκπομπή έχει ήδη τελειώσει ή δεν έχει ώρες στον οδηγό.",
  "Tuliprox couldn't give this channel its own connection.":
      "Το Tuliprox δεν μπόρεσε να δώσει δική του σύνδεση σε αυτό το κανάλι.",
  "Tuliprox moved this channel to another of its sources.":
      "Το Tuliprox μετέφερε αυτό το κανάλι σε άλλη πηγή του.",
  "Tuliprox records it, even with this box off.":
      "Το Tuliprox το γράφει, ακόμα και με αυτή τη συσκευή κλειστή.",
  "Unstable": "Ασταθής",
  "Uses one more provider connection": "Χρησιμοποιεί μία ακόμη σύνδεση παρόχου",
  "Waiting for a connection": "Αναμονή για σύνδεση",
  "Weekly": "Εβδομαδιαία",
  "You have as many weekly recordings on the server as you are allowed.":
      "Έχετε ήδη όσες εβδομαδιαίες εγγραφές επιτρέπονται στον διακομιστή.",
  "You're the only one watching it on the server: pick the source you want directly.":
      "Μόνο εσείς το βλέπετε στον διακομιστή: επιλέξτε απευθείας την πηγή που θέλετε.",
  "Your own connection": "Η δική σας σύνδεση",
  "Your recording space on the server is full.":
      "Ο χώρος εγγραφών σας στον διακομιστή είναι γεμάτος.",
  "{n} % reliable": "{n} % αξιόπιστο",
  "{title} · every {day} at {time}": "{title} · κάθε {day} στις {time}",
  "{used} of {cap} used on the server":
      "{used} από {cap} σε χρήση στον διακομιστή",
  "{used} used on the server": "{used} σε χρήση στον διακομιστή",
  "Delete from the network folder": "Διαγραφή από τον φάκελο δικτύου",
  "Gone for every device that uses this folder.":
      "Χάνεται από όλες τις συσκευές που χρησιμοποιούν αυτόν τον φάκελο.",
  "Delete {title} from the network folder?":
      "Διαγραφή του {title} από τον φάκελο δικτύου;",
  "Keep it": "Να μείνει",
  "Deleted from the network folder.": "Διαγράφηκε από τον φάκελο δικτύου.",
  "Couldn't delete it from the network folder.":
      "Δεν ήταν δυνατή η διαγραφή από τον φάκελο δικτύου.",
  // Hold OK on a group > Colour… (2026-11-25).
  "Orange": "Πορτοκαλί",
  "Purple": "Μωβ",
  "Pink": "Ροζ",
  "No colour": "Χωρίς χρώμα",
  "Colour…": "Χρώμα…",
  "Group colour": "Χρώμα ομάδας",
  // Sports Trak > Find games in hidden groups (2026-11-25).
  "Find games in hidden groups": "Εύρεση αγώνων σε κρυφές ομάδες",
  "Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.":
      "Τα κανάλια των αγώνων μπορούν να έρθουν και από τις ζωντανές ομάδες που κρύψατε: μια ομάδα κρυμμένη για να μένει τακτοποιημένη η τηλεόραση εξακολουθεί να δίνει τους αγώνες της. Τα κανάλια που κρύψατε ένα-ένα μένουν έξω. Ποτέ σε προφίλ Παιδιών. Αποθηκεύεται για αυτόν τον θεατή.",
  // Settings > Appearance > Column lines (2026-11-25).
  "White": "Λευκό",
  "Column lines": "Γραμμές στηλών",
  // Column lines > Transparent (2026-11-29).
  "Transparent": "Διάφανο",
  "The colour of the lines between the columns and in the guide. Just for this profile.":
      "Το χρώμα των γραμμών ανάμεσα στις στήλες και στον οδηγό. Μόνο για αυτό το προφίλ.",
  // Settings > Appearance > Guide text (2026-12-11).
  "Guide text": "Κείμενο οδηγού",
  "Theme match": "Όπως το θέμα",
  "The colour of the programme titles and channel names in the Timeline guide. Just for this profile.":
      "Το χρώμα των τίτλων εκπομπών και των ονομάτων καναλιών στον οδηγό Timeline. Μόνο για αυτό το προφίλ.",
  // Settings > Appearance > Now playing tag (2026-12-11).
  "Now playing tag": "Ετικέτα «Παίζει τώρα»",
  "The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.":
      "Το χρώμα της ετικέτας «Παίζει τώρα» στην εκπομπή του καναλιού που παίζει, στον οδηγό Timeline. Μόνο για αυτό το προφίλ.",
  "Back {seconds} s": "Πίσω {seconds} δ",
  "Ahead {seconds} s": "Μπροστά {seconds} δ",
  "◀ Rewind": "◀ Επιστροφή",
  "Skip buttons": "Κουμπιά μεταπήδησης",
  // Player > Speed (movies, episodes, recordings, catch-up).
  "Speed": "Ταχύτητα",
  "Playback speed": "Ταχύτητα αναπαραγωγής",
  "Surround passthrough sends this sound to your receiver as it is, so the speed can't change. Turn it off in Settings > Playback to change speed.": "Το surround passthrough στέλνει αυτόν τον ήχο ως έχει στον δέκτη σας, οπότε η ταχύτητα δεν μπορεί να αλλάξει. Απενεργοποιήστε το στις Ρυθμίσεις > Αναπαραγωγή για να αλλάξετε ταχύτητα.",
  "How far one press of the back / ahead buttons and the remote's Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.":
      "Πόσο μεταπηδά ένα πάτημα στα κουμπιά πίσω / μπροστά και στα Γρήγορη επιστροφή / Γρήγορη προώθηση του τηλεχειριστηρίου, σε ταινίες, επεισόδια, catch-up και ζωντανή TV σε παύση. Κρατώντας τα πατημένα πηγαίνει όλο και πιο μακριά.",
  "Pause & rewind live TV": "Παύση και επιστροφή στη ζωντανή TV",
  "Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don't have it. Applies from the next channel.":
      "Τα ζωντανά κανάλια κρατούν τα τελευταία τους λεπτά σε αυτή τη συσκευή όσο βλέπετε, με την ίδια σύνδεση: η Παύση σταματά την εικόνα, όχι τη ροή, και η Αναπαραγωγή συνεχίζει από εκεί που σταματήσατε. Τα κουμπιά πίσω / μπροστά και η Γρήγορη επιστροφή κινούνται μέσα σε αυτά (επανάληψη), το ΖΩΝΤΑΝΑ πηγαίνει στο τώρα. Χρησιμοποιεί αποθηκευτικό χώρο όσο βλέπετε (περίπου 2 GB για 30 λεπτά ενός καναλιού HD, διαγράφεται όταν αλλάζετε κανάλι)· με λίγο ελεύθερο χώρο κρατά περίπου 30 δευτερόλεπτα στη μνήμη. Τα κανάλια σε μορφή HLS (.m3u8) δεν το έχουν. Ισχύει από το επόμενο κανάλι.",
  "The update to {version} didn't install: this device still has the version above. Try again; if it fails again, free some storage or install it with the Downloader app.":
      "Η ενημέρωση {version} δεν εγκαταστάθηκε: αυτή η συσκευή έχει ακόμα την παραπάνω έκδοση. Δοκιμάστε ξανά· αν αποτύχει πάλι, ελευθερώστε χώρο ή εγκαταστήστε τη με την εφαρμογή Downloader.",
  "Episodes": "Επεισόδια",
  "Up/Down: browse · Left/Right: season · OK: play · Back: close":
      "Πάνω/Κάτω: περιήγηση · Αριστερά/Δεξιά: σεζόν · OK: αναπαραγωγή · Πίσω: κλείσιμο",
  "Up/Down: browse · OK: play · Back: close":
      "Πάνω/Κάτω: περιήγηση · OK: αναπαραγωγή · Πίσω: κλείσιμο",
  "Select more groups…": "Επιλογή περισσότερων ομάδων…",
  "Colour for {count} groups": "Χρώμα για {count} ομάδες",
  "Choose a colour ({count})": "Επιλογή χρώματος ({count})",
  "OK: tick · Back: cancel · Right: choose the colour":
      "OK: επιλογή · Πίσω: ακύρωση · Δεξιά: επιλογή χρώματος",
  "My groups": "Οι ομάδες μου",
  "Skip": "Άλμα",

  // Media Hub: a source that found torrent links only (no debrid service).

  // Trailers: YouTube's bot check refused this connection (a VPN).

  // Live group styles + the Favourites / History / Catch-up hold menu (2026-11-26).
  "Live styles…": "Κινούμενα στυλ…",
  "Live styles": "Κινούμενα στυλ",
  "Live style for {count} groups": "Κινούμενο στυλ για {count} ομάδες",
  "Getting live styles…": "Λήψη κινούμενων στυλ…",
  "Couldn't get the live styles. Check the connection and try again.":
      "Δεν ήταν δυνατή η λήψη των κινούμενων στυλ. Ελέγξτε τη σύνδεση και δοκιμάστε ξανά.",
  "Seasonal": "Εποχιακά",
  "Fun": "Διασκεδαστικά",
  "Clear favourites…": "Καθαρισμός αγαπημένων…",
  "Delete watched history…": "Διαγραφή ιστορικού παρακολούθησης…",

  // Your live styles (import your own, 2026-11-27).
  "Your live styles": "Τα δικά σας κινούμενα στυλ",
  "Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….":
      "Κινούμενα φόντα για ομάδες που φτιάχνετε εσείς: προσθέστε τα με σύνδεσμο ή από το κινητό και διαλέξτε τα στο Χρώμα… > Κινούμενα στυλ….",
  "Scan this code with your phone camera and paste a link to your style file, or the style itself — it appears here for you to check and import.":
      "Σαρώστε αυτόν τον κωδικό με την κάμερα του κινητού και επικολλήστε τον σύνδεσμο του αρχείου στυλ ή το ίδιο το στυλ — εμφανίζεται εδώ για έλεγχο και εισαγωγή.",
  "1 style imported. Hold OK on a group > Colour… > Live styles… to use it.":
      "Εισήχθη 1 στυλ. Κρατήστε OK σε μια ομάδα > Χρώμα… > Κινούμενα στυλ… για να το χρησιμοποιήσετε.",
  "{n} styles imported. Hold OK on a group > Colour… > Live styles… to use them.":
      "Εισήχθησαν {n} στυλ. Κρατήστε OK σε μια ομάδα > Χρώμα… > Κινούμενα στυλ… για να τα χρησιμοποιήσετε.",
  "{n} left out: nothing this version can draw.":
      "{n} παραλείφθηκαν: τίποτα που μπορεί να σχεδιάσει αυτή η έκδοση.",
  "Could not download the style file ({error}).":
      "Δεν ήταν δυνατή η λήψη του αρχείου στυλ ({error}).",
  "This is too big for a style file.": "Είναι πολύ μεγάλο για αρχείο στυλ.",
  "No style in it can be drawn: check the shapes and motions it uses.":
      "Κανένα στυλ δεν μπορεί να σχεδιαστεί: ελέγξτε τα σχήματα και τις κινήσεις που χρησιμοποιεί.",
  "This is not a live style. Paste a link to a style file or the style itself.":
      "Αυτό δεν είναι κινούμενο στυλ. Επικολλήστε τον σύνδεσμο ενός αρχείου στυλ ή το ίδιο το στυλ.",
  "It came from a link with {n} styles: they all go (the link would bring it back).":
      "Ήρθε από σύνδεσμο με {n} στυλ: φεύγουν όλα (ο σύνδεσμος θα το έφερνε πίσω).",
  "Make your own moving backgrounds for groups and bring them in here: a link to a style file, or the style itself.":
      "Φτιάξτε τα δικά σας κινούμενα φόντα για ομάδες και φέρτε τα εδώ: τον σύνδεσμο ενός αρχείου στυλ ή το ίδιο το στυλ.",
  "How to make one, with a starter file: {address}. An AI app connected to VesperTV can also make one for you.":
      "Πώς να φτιάξετε ένα, με αρχείο εκκίνησης: {address}. Μια εφαρμογή AI συνδεδεμένη με το VesperTV μπορεί επίσης να το φτιάξει για εσάς.",
  "Link or style": "Σύνδεσμος ή στυλ",
  "No styles of your own yet.": "Δεν έχετε ακόμη δικά σας στυλ.",
  "Your styles": "Τα στυλ σας",
  "OK on a style removes it.": "OK σε ένα στυλ το αφαιρεί.",
  "Your own styles…": "Τα δικά σας στυλ…",
  // Trakt & Simkl: an account per profile; the phone's Connect window.
  "Connected as {name} ({profiles}) — press OK for options":
      "Συνδέθηκε ως {name} ({profiles}) — πατήστε OK για επιλογές",
  "Each profile can have its own account: connect it while that profile is in use.":
      "Κάθε προφίλ μπορεί να έχει τον δικό του λογαριασμό: συνδέστε τον ενώ χρησιμοποιείται αυτό το προφίλ.",
  "Use {name} ({profiles})": "Χρήση του {name} ({profiles})",
  "Sign in with another account": "Σύνδεση με άλλο λογαριασμό",
  "Profiles: {profiles}": "Προφίλ: {profiles}",
  "Use another account on this profile":
      "Χρήση άλλου λογαριασμού σε αυτό το προφίλ",
  "Every profile that uses it is disconnected: {profiles}.":
      "Αποσυνδέονται όλα τα προφίλ που τον χρησιμοποιούν: {profiles}.",
  "Copied":
      "Αντιγράφηκε",
  "Copy code":
      "Αντιγραφή κωδικού",
  "Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.":
      "Τίποτα ακόμα στον διακομιστή Tuliprox. Κρατήστε OK σε ένα ζωντανό κανάλι και επιλέξτε Εγγραφή στον διακομιστή.",
  // Pause & rewind live TV on computers / iPhone / Apple TV (mpv).
  "Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.":
      "Τα ζωντανά κανάλια κρατούν τα τελευταία τους λεπτά σε αυτή τη συσκευή όσο βλέπετε σε πλήρη οθόνη, με την ίδια σύνδεση: η Παύση σταματά την εικόνα, όχι τη ροή, και η Αναπαραγωγή συνεχίζει από εκεί που σταματήσατε. Τα κουμπιά πίσω / μπροστά κινούνται μέσα σε αυτά, το ΖΩΝΤΑΝΑ πηγαίνει στο τώρα· με τηλεχειριστήριο, το Πάνω από τα κουμπιά φτάνει στη γραμμή χρόνου (Αριστερά / Δεξιά, μετά OK). Χρησιμοποιεί αποθηκευτικό χώρο όσο βλέπετε: το αντίγραφο μεγαλώνει όσο παίζει το κανάλι (περίπου 3 GB την ώρα για ένα κανάλι HD) έως {gb} GB σε αυτή τη συσκευή, και μετά το κανάλι ανοίγει ξανά στο ζωντανό για μια στιγμή. Διαγράφεται όταν αλλάζετε κανάλι ή σταματάτε. Ισχύει από το επόμενο κανάλι.",

  // Multiview presets (2026-11-28).
  "Presets": "Προρρυθμίσεις",
  "Multiview presets": "Προρρυθμίσεις Multiview",
  "Save these screens as a preset":
      "Αποθήκευση αυτών των οθονών ως προρρύθμιση",
  "No presets yet. Save the screens on show to bring them back in one step.":
      "Δεν υπάρχουν προρρυθμίσεις. Αποθηκεύστε τις οθόνες που φαίνονται για να τις επαναφέρετε με ένα βήμα.",
  "Hold a preset to rename, replace or delete it":
      "Κρατήστε πατημένη μια προρρύθμιση για μετονομασία, αντικατάσταση ή διαγραφή",
  "Replace with these screens": "Αντικατάσταση με αυτές τις οθόνες",
  "Rename preset": "Μετονομασία προρρύθμισης",
  "Preset name": "Όνομα προρρύθμισης",
  "Saved as a preset: {name}": "Αποθηκεύτηκε ως προρρύθμιση: {name}",
  "Replace which preset?": "Ποια προρρύθμιση να αντικατασταθεί;",
  "You can keep 5 presets. Pick the one these screens replace.":
      "Μπορείτε να κρατήσετε 5 προρρυθμίσεις. Επιλέξτε αυτή που θα αντικαταστήσουν αυτές οι οθόνες.",
  "{n} of this preset's channels weren't found":
      "Δεν βρέθηκαν {n} κανάλια αυτής της προρρύθμισης",
  "This preset's channels weren't found":
      "Δεν βρέθηκαν τα κανάλια αυτής της προρρύθμισης",
  "1 screen": "1 οθόνη",
  "{n} screens": "{n} οθόνες",
  // Search: one result per movie / show, its copies in "Choose a source".
  "Choose a source · {n} available":
      "Επιλέξτε πηγή · {n} διαθέσιμες",
  // Subtitle style (2026-11-29).
  "Subtitle style":
      "Στυλ υποτίτλων",
  "Subtitle background":
      "Φόντο υποτίτλων",
  "Subtitle colour":
      "Χρώμα υποτίτλων",
  "Subtitle font":
      "Γραμματοσειρά υποτίτλων",
  "Black box":
      "Μαύρο πλαίσιο",
  "Faded box":
      "Αχνό πλαίσιο",
  "Outline only":
      "Μόνο περίγραμμα",
  "Shadow only":
      "Μόνο σκιά",
  "Serif":
      "Με πατούρες",
  "Monospace":
      "Σταθερού πλάτους",
  "Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player's Subtitles menu.":
      "Υπότιτλοι κειμένου και κλειστοί υπότιτλοι, σε αυτή τη συσκευή. Οι υπότιτλοι εικόνας (DVB, PGS) κρατούν τη δική τους εμφάνιση. Και στο μενού Υπότιτλοι του προγράμματος αναπαραγωγής.",
  // Media Hub: Search again (Discord, 2026-11-27).
  "Search again":
      "Νέα αναζήτηση",
  "Slow add-ons often answer the second time.":
      "Τα αργά πρόσθετα συχνά απαντούν τη δεύτερη φορά.",
  "OK: search again · Back: close":
      "OK: νέα αναζήτηση · Πίσω: κλείσιμο",
  // Open by itself (Settings > Startup, 2026-11-27).
  "Open by itself":
      "Αυτόματο άνοιγμα",
  "Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.":
      "Ανοίγει το {app} όταν ξεκινά το κουτί ή και όταν ξυπνά από την αναμονή. Ανοίγει όπως πάντα: το Άνοιγμα σε και η Συνέχιση τελευταίου καναλιού ορίζουν πού.",
  "When the box starts":
      "Όταν ξεκινά το κουτί",
  "After a restart or a power cut.":
      "Μετά από επανεκκίνηση ή διακοπή ρεύματος.",
  "When the box starts or wakes up":
      "Όταν ξεκινά ή ξυπνά το κουτί",
  "Waking up needs the free remote buttons add-on.":
      "Το ξύπνημα χρειάζεται το δωρεάν πρόσθετο κουμπιών τηλεχειριστηρίου.",
  "Done: {app} opens by itself when the box starts or wakes up.":
      "Έτοιμο: το {app} ανοίγει μόνο του όταν το κουτί ξεκινά ή ξυπνά.",
  "Done: {app} opens by itself when the box starts.":
      "Έτοιμο: το {app} ανοίγει μόνο του όταν ξεκινά το κουτί.",
  "Waking up needs the add-on":
      "Το ξύπνημα χρειάζεται το πρόσθετο",
  "Android doesn't tell a sleeping app that the box woke up. The free \"{name}\" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android's Accessibility settings.":
      "Το Android δεν ειδοποιεί μια εφαρμογή σε αναμονή ότι το κουτί ξύπνησε. Το δωρεάν πρόσθετο «{name}» μπορεί: ανοίγει το {app} όταν το κουτί ξυπνά ή ξεκινά. Εγκαταστήστε το και ενεργοποιήστε το στις ρυθμίσεις προσβασιμότητας του Android.",
  "Install the add-on":
      "Εγκατάσταση του πρόσθετου",
  "Update the add-on":
      "Ενημέρωση του πρόσθετου",
  "This needs the newest \"{name}\" add-on: it opens {app} when the box wakes up or starts.":
      "Χρειάζεται η νεότερη έκδοση του πρόσθετου «{name}»: ανοίγει το {app} όταν το κουτί ξυπνά ή ξεκινά.",
  "Turn on the add-on":
      "Ενεργοποίηση του πρόσθετου",
  "Turn on \"{name}\" in Android's Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.":
      "Ενεργοποιήστε το «{name}» στις ρυθμίσεις προσβασιμότητας του Android. Αν το Android πει ότι είναι περιορισμένη ρύθμιση, επιτρέψτε πρώτα τις περιορισμένες ρυθμίσεις στις πληροφορίες εφαρμογής του. Τα Κουμπιά τηλεχειριστηρίου έχουν και τα δύο.",
  "Open Remote buttons":
      "Άνοιγμα Κουμπιών τηλεχειριστηρίου",
  "Allow Display over other apps":
      "Επιτρέψτε την εμφάνιση πάνω από άλλες εφαρμογές",
  "To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.":
      "Για να ανοίγει μόνο του μετά από επανεκκίνηση, το Android χρειάζεται να επιτρέπεται στο {app} η εμφάνιση πάνω από άλλες εφαρμογές: ενεργοποιήστε το για το {app} στην επόμενη οθόνη. Το δωρεάν πρόσθετο κουμπιών τηλεχειριστηρίου μπορεί να το ανοίξει αντί γι' αυτό.",
  "Open the setting":
      "Άνοιγμα της ρύθμισης",
  "One more step":
      "Ένα βήμα ακόμα",
  "This box hides Android's Display over other apps page. The free \"{name}\" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.":
      "Αυτό το κουτί κρύβει τη σελίδα του Android «Εμφάνιση πάνω από άλλες εφαρμογές». Το δωρεάν πρόσθετο «{name}» ανοίγει το {app} αντί γι' αυτό: Ρυθμίσεις > Αντίγραφα και συσκευές > Κουμπιά τηλεχειριστηρίου.",
  // Settings > Sync > Devices on this sync (2026-11-29).
  "Devices on this sync":
      "Συσκευές αυτού του συγχρονισμού",
  "{used} of {max} places used. A device unused for 30 days frees its place on its own.":
      "{used} από {max} θέσεις σε χρήση. Μια συσκευή που δεν χρησιμοποιείται για 30 ημέρες ελευθερώνει τη θέση της μόνη της.",
  "Remove one to make room for this device.":
      "Αφαιρέστε μία για να κάνετε χώρο σε αυτή τη συσκευή.",
  "A device without a name":
      "Μια συσκευή χωρίς όνομα",
  "Its name shows once it has VesperTV 1.0.74 or newer.":
      "Το όνομά της εμφανίζεται μόλις έχει VesperTV 1.0.74 ή νεότερο.",
  "Remove {name}":
      "Αφαίρεση {name}",
  "It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.":
      "Σταματά να συγχρονίζει και η θέση της ελευθερώνεται. Ό,τι έχει μένει εκεί. Για να τη συγχρονίσετε ξανά, συνδέστε τη με νέο κωδικό.",
  "Another device removed this one from the sync. Link it again to sync.":
      "Μια άλλη συσκευή αφαίρεσε αυτή από τον συγχρονισμό. Συνδέστε τη ξανά για να συγχρονίσει.",
  "Last synced: {time}":
      "Τελευταίος συγχρονισμός: {time}",
  // Settings > Appearance > Look > Main tabs (2026-11-29).
  "Main tabs":
      "Κύριες καρτέλες",
  "Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile.":
      "Πού βρίσκονται οι κύριες καρτέλες: η στήλη αριστερά ή μια μπάρα επάνω (οι Ρυθμίσεις, η Ενημέρωση περιεχομένου, το Vesper AI και η Έξοδος είναι στο Περισσότερα της). Η μπάρα μπορεί να μένει ορατή ή να κρύβεται όσο περιηγείστε: το Πάνω την επαναφέρει. Μόνο για αυτό το προφίλ.",
  "Left column":
      "Στήλη αριστερά",
  "Top pill":
      "Μπάρα επάνω",
  "Top pill, slides away":
      "Μπάρα επάνω, κρύβεται",
  // Group Management > Use your phone.
  "Use your phone":
      "Χρήση του κινητού σας",
  "Sort the groups on your phone":
      "Ταξινόμηση ομάδων στο κινητό",
  "Choose on your phone":
      "Επιλογή στο κινητό",
  "Scan the code with your phone: the playlist editor opens on these groups (Live TV, Movies and TV Shows at the top). Hide, show and move them, then press Save groups there: they change here at once.":
      "Σαρώστε τον κωδικό με το κινητό: ο επεξεργαστής λίστας ανοίγει σε αυτές τις ομάδες (Live TV, Movies και TV Shows επάνω). Αποκρύψτε, εμφανίστε και μετακινήστε τις, και πατήστε Save groups: αλλάζουν εδώ αμέσως.",
  "When you are done, press Confirm here to save the playlist and download the groups you kept.":
      "Όταν τελειώσετε, πατήστε Επιβεβαίωση εδώ για να αποθηκευτεί η λίστα και να ληφθούν οι ομάδες που κρατήσατε.",
  "Same Wi-Fi or network as this device. The phone stays connected until you leave Group Management.":
      "Ίδιο Wi-Fi ή δίκτυο με αυτή τη συσκευή. Το κινητό μένει συνδεδεμένο μέχρι να βγείτε από τη Διαχείριση ομάδων.",
  // Settings > Faster downloads: any file that comes in slower than it plays (2026-11-29).
  "Unlimited": "Απεριόριστες",
  "Faster downloads: Media Hub":
      "Ταχύτερες λήψεις: Media Hub",
  "Movies and episodes from your Media Hub sources load over up to 3 connections at once when one connection is slower than they play, so a slow server doesn't freeze the picture.":
      "Οι ταινίες και τα επεισόδια από τις πηγές του Media Hub φορτώνουν με έως 3 συνδέσεις μαζί όταν μία είναι πιο αργή από την αναπαραγωγή, ώστε ένας αργός διακομιστής να μην παγώνει την εικόνα.",
  "Your provider allows 1 connection. A second one would cut the movie, so this stays off.":
      "Ο πάροχός σας επιτρέπει 1 σύνδεση. Μια δεύτερη θα διέκοπτε την ταινία, οπότε αυτό μένει ανενεργό.",
  "A heavy movie can take up to {n} of your provider's connections at once. If someone else uses the same account, a stream can be cut.":
      "Μια βαριά ταινία μπορεί να πιάσει έως {n} από τις συνδέσεις του παρόχου σας μαζί. Αν κάποιος άλλος χρησιμοποιεί τον ίδιο λογαριασμό, μια ροή μπορεί να διακοπεί.",
  "VesperTV can't see how many connections your provider allows. Only turn it on if it allows more than one.":
      "Το VesperTV δεν μπορεί να δει πόσες συνδέσεις επιτρέπει ο πάροχός σας. Ενεργοποιήστε το μόνο αν επιτρέπει πάνω από μία.",
  "Stays on 1 connection: {names}.":
      "Μένει σε 1 σύνδεση: {names}.",
  "Off for {names}: 1 connection":
      "Ανενεργό για {names}: 1 σύνδεση",
  "Faster downloads: IPTV":
      "Ταχύτερες λήψεις: IPTV",
  "Big movies and episodes from your playlists load over up to 3 connections at once. Only turn it on if your provider allows more than one connection: with one, it cuts the movie.":
      "Οι μεγάλες ταινίες και τα επεισόδια από τις λίστες σας φορτώνουν με έως 3 συνδέσεις μαζί. Ενεργοποιήστε το μόνο αν ο πάροχός σας επιτρέπει πάνω από μία σύνδεση: με μία, διακόπτει την ταινία.",
  // Data pool overlay (Settings > Advanced).
  "Data pool overlay":
      "Επικάλυψη Data pool",
  "Download speed and stream numbers in a corner":
      "Ταχύτητα λήψης και στοιχεία ροής σε μια γωνία",
  "Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.":
      "Κρατά τις γραμμές που επιλέγετε παρακάτω σε μια γωνία της αναπαραγωγής όσο παίζει ένα κανάλι, μια ταινία ή ένα επεισόδιο: πόσο γρήγορα στέλνει πραγματικά τη ροή ο πάροχός σας, πόσα χρειάζεται η ροή, τα δεδομένα που χρησιμοποιήθηκαν και το buffer. Όταν η ταχύτητα λήψης μένει κάτω από όσα χρειάζεται η ροή, γίνεται πορτοκαλί: ο πάροχος ή η σύνδεση είναι πολύ αργή για αυτή τη ροή και θα σταματά για φόρτωση.",
  "Overlay corner":
      "Γωνία επικάλυψης",
  "Top left":
      "Πάνω αριστερά",
  "Top right":
      "Πάνω δεξιά",
  "Bottom left":
      "Κάτω αριστερά",
  "Bottom right":
      "Κάτω δεξιά",
  "Overlay transparency":
      "Διαφάνεια επικάλυψης",
  "How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.":
      "Πόσο από την εικόνα φαίνεται μέσα από το φόντο της επικάλυψης. 100 %: μόνο το κείμενο, με σκιά.",
  "Download speed":
      "Ταχύτητα λήψης",
  "How fast the provider sends it (last 5 s)":
      "Πόσο γρήγορα το στέλνει ο πάροχος (τελευταία 5 δευτ.)",
  "Bitrate":
      "Ρυθμός bit",
  "The bitrate the stream plays at":
      "Ο ρυθμός bit με τον οποίο παίζει η ροή",
  "Data used":
      "Χρήση δεδομένων",
  "Downloaded since the stream started":
      "Λήφθηκαν από την αρχή της ροής",
  "Seconds of video ready ahead":
      "Δευτερόλεπτα βίντεο έτοιμα μπροστά",
  "Resolution, frame rate and codec":
      "Ανάλυση, ρυθμός καρέ και codec",
  "Codec and channels":
      "Codec και κανάλια",
  "Frames the device could not show in time":
      "Καρέ που η συσκευή δεν πρόλαβε να δείξει",
  "Reconnects":
      "Επανασυνδέσεις",
  "Dropped connections the player opened again":
      "Συνδέσεις που έπεσαν και άνοιξαν ξανά",
  "A line of the Data pool overlay.":
      "Μια γραμμή της επικάλυψης Data pool.",
  "{count} connections":
      "{count} συνδέσεις",
  "buffer full":
      "buffer γεμάτο",
  "(file average)":
      "(μέσος όρος αρχείου)",
  "(declared)":
      "(δηλωμένο)",
  // Data pool overlay: the player's button + size.
  "Hide overlay":
      "Απόκρυψη επικάλυψης",
  "Show overlay":
      "Εμφάνιση επικάλυψης",
  "While it is on, the player has a Hide overlay / Show overlay button.":
      "Όσο είναι ενεργή, η αναπαραγωγή έχει κουμπί Απόκρυψη / Εμφάνιση επικάλυψης.",
  "Overlay size":
      "Μέγεθος επικάλυψης",
  "How big the overlay's text is: 100 % is the usual size.":
      "Το μέγεθος του κειμένου της επικάλυψης: 100 % είναι το συνηθισμένο.",
  "Show / hide the Data pool overlay":
      "Εμφάνιση / απόκρυψη της επικάλυψης Data pool",
  // Media Hub > Movies > What's New (digital releases).
  "Movies out on digital in the last 30 days":
      "Ταινίες που κυκλοφόρησαν ψηφιακά τις τελευταίες 30 ημέρες",
  // What's New spotlight (Media Hub / Home).
  "TV Show":
      "Σειρά",
  "New series":
      "Νέα σειρά",
  "New season {n}":
      "Νέα σεζόν {n}",
  "More info":
      "Περισσότερα",
  "What's New on Home":
      "Τι νέο υπάρχει στην Αρχική",
  "A slideshow of new movies and shows":
      "Παρουσίαση με νέες ταινίες και σειρές",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons.":
      "Η παρουσίαση «Τι νέο υπάρχει» του Media Hub στην κορυφή της Αρχικής: ταινίες που μόλις κυκλοφόρησαν ψηφιακά (ενοικίαση, αγορά ή streaming) και σειρές με νέα σεζόν, οι πιο δημοφιλείς πρώτα. Αναπαραγωγή ή Περισσότερα σε καθεμία· παίζουν από τα πρόσθετα ροών του Media Hub.",
  "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.":
      "Η παρουσίαση «Τι νέο υπάρχει» του Media Hub στην κορυφή της Αρχικής: ταινίες που μόλις κυκλοφόρησαν ψηφιακά (ενοικίαση, αγορά ή streaming) και σειρές με νέα σεζόν, οι πιο δημοφιλείς πρώτα. Αναπαραγωγή ή Περισσότερα σε καθεμία· παίζουν από τον δικό σας διακομιστή πολυμέσων.",
  // Select… > Hide + the History group switch.
  "History group":
      "Ομάδα Ιστορικό",
  "The TV tab's History row (the channels you watched last). Each profile has its own.":
      "Η γραμμή Ιστορικό της καρτέλας TV (τα κανάλια που είδατε τελευταία). Κάθε προφίλ έχει τη δική του.",
  "Hide History group":
      "Απόκρυψη ομάδας Ιστορικό",
  "Hide these channels":
      "Απόκρυψη αυτών των καναλιών",
  "{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels":
      "{count} κρυμμένα — θα τα βρείτε ξανά στις Ρυθμίσεις > Διαχείριση λιστών > Κρυμμένα κανάλια",
  // Catch-up picked again in the guide: where it was left.
  "Resumed at {time}": "Συνέχεια από τις {time}",
  // Free guides by country (epgshare01).
  "Up to {count} extra guides per playlist.":
      "Έως {count} επιπλέον οδηγοί ανά λίστα.",
  "Remove this guide from the playlist? The channels it filled go back to no guide.":
      "Αφαίρεση αυτού του οδηγού από τη λίστα; Τα κανάλια που συμπλήρωνε μένουν ξανά χωρίς οδηγό.",
  "Free guides by country":
      "Δωρεάν οδηγοί ανά χώρα",
  "The list of free guides did not answer. Try again later.":
      "Η λίστα με τους δωρεάν οδηγούς δεν απαντά. Δοκιμάστε ξανά αργότερα.",
  "Reading the list of free guides…":
      "Ανάγνωση της λίστας δωρεάν οδηγών…",
  "Added":
      "Προστέθηκε",
  "{count} channels without a guide":
      "{count} κανάλια χωρίς οδηγό",
  "Fill the channels that have no guide with free guides from {site}, a free site run on donations. VesperTV links your channels to their channels by name. A guide only fills the channels no earlier guide fills.":
      "Συμπληρώστε τα κανάλια χωρίς οδηγό με δωρεάν οδηγούς από το {site}, έναν δωρεάν ιστότοπο που ζει από δωρεές. Το VesperTV συνδέει τα κανάλια σας με τα δικά τους με βάση το όνομα. Ένας οδηγός συμπληρώνει μόνο τα κανάλια που δεν συμπληρώνει κανένας προηγούμενος οδηγός.",
  "Add the ticked guides ({count})":
      "Προσθήκη των επιλεγμένων οδηγών ({count})",
  "Suggested for this playlist":
      "Προτεινόμενοι για αυτή τη λίστα",
  "Added to this playlist":
      "Προστέθηκαν σε αυτή τη λίστα",
  "Networks and sports":
      "Δίκτυα και αθλητικά",
  "Linking your channels…":
      "Σύνδεση των καναλιών σας…",
  "Loading the programmes…":
      "Φόρτωση των προγραμμάτων…",
  "Downloading the guides…":
      "Λήψη των οδηγών…",
  "This can take a few minutes. You can leave this page: it carries on.":
      "Μπορεί να πάρει μερικά λεπτά. Μπορείτε να φύγετε από αυτή τη σελίδα: συνεχίζει.",
  "Adding the guides did not work: {error}":
      "Η προσθήκη των οδηγών δεν πέτυχε: {error}",
  "No channel was linked: the names in these guides did not match your channels.":
      "Κανένα κανάλι δεν συνδέθηκε: τα ονόματα σε αυτούς τους οδηγούς δεν ταιριάζουν με τα κανάλια σας.",
  "{count} channels now have a guide.":
      "{count} κανάλια έχουν πλέον οδηγό.",
  "{count} more might be a match: link them yourself in EPG Matching (the next tab).":
      "Άλλα {count} ίσως ταιριάζουν: συνδέστε τα εσείς στην Αντιστοίχιση EPG (την επόμενη καρτέλα).",
  "Not downloaded: {names}. They are tried again at the next guide update.":
      "Δεν έγινε λήψη: {names}. Θα ξαναδοκιμαστούν στην επόμενη ενημέρωση του οδηγού.",
  "An AI app wants to add {count} free guides.":
      "Μια εφαρμογή AI θέλει να προσθέσει {count} δωρεάν οδηγούς.",
  "An AI app wants to remove {count} free guides.":
      "Μια εφαρμογή AI θέλει να αφαιρέσει {count} δωρεάν οδηγούς.",
  "Your provider refused this channel: too many connections on this account. Still trying to reconnect...":
      "Ο πάροχός σας απέρριψε αυτό το κανάλι: πάρα πολλές συνδέσεις σε αυτόν τον λογαριασμό. Συνεχίζεται η προσπάθεια επανασύνδεσης...",
  "Your provider refused this channel (HTTP {code}). The account may be in use on another device, expired or blocked. Still trying to reconnect...":
      "Ο πάροχός σας απέρριψε αυτό το κανάλι (HTTP {code}). Ο λογαριασμός μπορεί να χρησιμοποιείται σε άλλη συσκευή, να έχει λήξει ή να έχει αποκλειστεί. Συνεχίζεται η προσπάθεια επανασύνδεσης...",
  "Your provider doesn't have this channel any more (HTTP {code}). Still trying to reconnect...":
      "Ο πάροχός σας δεν έχει πλέον αυτό το κανάλι (HTTP {code}). Συνεχίζεται η προσπάθεια επανασύνδεσης...",
  // Speed test (2026-11-30).
  "Speed test":
      "Τεστ ταχύτητας",
  "How fast your internet and your provider are":
      "Πόσο γρήγορα είναι το ίντερνετ και ο πάροχός σας",
  "Tests this device's internet, then your provider on one of your live channels. Whatever is playing stops during the test.":
      "Ελέγχει το ίντερνετ αυτής της συσκευής και μετά τον πάροχό σας σε ένα από τα ζωντανά σας κανάλια. Ό,τι παίζει σταματά κατά τη διάρκεια του τεστ.",
  "See how fast this device's internet is, and how fast your provider sends one of your channels.":
      "Δείτε πόσο γρήγορο είναι το ίντερνετ αυτής της συσκευής και πόσο γρήγορα στέλνει ο πάροχός σας ένα από τα κανάλια σας.",
  "Whatever is playing stops during the test. The internet part uses Cloudflare's free speed test: about 10 seconds, up to 300 MB on a fast line.":
      "Ό,τι παίζει σταματά κατά τη διάρκεια του τεστ. Το κομμάτι του ίντερνετ χρησιμοποιεί το δωρεάν τεστ ταχύτητας της Cloudflare: περίπου 10 δευτερόλεπτα, έως 300 MB σε γρήγορη γραμμή.",
  "Start the test":
      "Έναρξη τεστ",
  "Test again":
      "Νέο τεστ",
  "Channel: {name}":
      "Κανάλι: {name}",
  "Choose the channel to test":
      "Επιλέξτε το κανάλι για το τεστ",
  "Play a live channel once to test your provider too.":
      "Παίξτε μία φορά ένα ζωντανό κανάλι για να ελεγχθεί και ο πάροχός σας.",
  "Testing the internet...":
      "Έλεγχος του ίντερνετ...",
  "Testing {name}...":
      "Έλεγχος του {name}...",
  "Internet":
      "Ίντερνετ",
  "Ping {n} ms":
      "Ping {n} ms",
  "Enough for 4K":
      "Αρκετό για 4K",
  "Enough for HD, not 4K":
      "Αρκετό για HD, όχι για 4K",
  "Enough for SD only":
      "Αρκετό μόνο για SD",
  "Too slow for most channels":
      "Πολύ αργό για τα περισσότερα κανάλια",
  "Your provider":
      "Ο πάροχός σας",
  "Keeps up: this channel comes in faster than it plays.":
      "Προλαβαίνει: αυτό το κανάλι έρχεται πιο γρήγορα από όσο παίζει.",
  "Just keeps up: a busy moment could make it buffer.":
      "Μόλις που προλαβαίνει: μια στιγμή φόρτου μπορεί να το κάνει να φορτώνει.",
  "Too slow: this channel comes in slower than it plays, so it will buffer.":
      "Πολύ αργό: αυτό το κανάλι έρχεται πιο αργά από όσο παίζει, οπότε θα κολλάει για φόρτωση.",
  "Needs {need} Mbit/s, came in at {got} Mbit/s":
      "Χρειάζεται {need} Mbit/s, ήρθε με {got} Mbit/s",
  "Came in at {n} Mbit/s. VesperTV can't tell what this channel needs (not MPEG-TS or HLS).":
      "Ήρθε με {n} Mbit/s. Το VesperTV δεν μπορεί να ξέρει τι χρειάζεται αυτό το κανάλι (δεν είναι MPEG-TS ή HLS).",
  "Started in {s} s":
      "Ξεκίνησε σε {s} δ",
  "The provider refused the channel (HTTP {code}). If your subscription allows one connection, make sure nothing else is playing on it.":
      "Ο πάροχος αρνήθηκε το κανάλι (HTTP {code}). Αν η συνδρομή σας επιτρέπει μία σύνδεση, βεβαιωθείτε ότι δεν παίζει τίποτε άλλο σε αυτήν.",
  "The provider answered but sent no picture.":
      "Ο πάροχος απάντησε αλλά δεν έστειλε εικόνα.",
  "The provider didn't answer.":
      "Ο πάροχος δεν απάντησε.",
  "Skipped: a recording is using your provider connection.":
      "Παραλείφθηκε: μια εγγραφή χρησιμοποιεί τη σύνδεση του παρόχου σας.",
  "Couldn't reach the speed test server. Check the internet connection.":
      "Δεν ήταν δυνατή η σύνδεση με τον διακομιστή του τεστ ταχύτητας. Ελέγξτε τη σύνδεση στο ίντερνετ.",
  "All good: your internet and your provider keep up with this channel.":
      "Όλα καλά: το ίντερνετ και ο πάροχός σας προλαβαίνουν αυτό το κανάλι.",
  "Your internet is fast enough: the slow part is your provider (or the way to its server).":
      "Το ίντερνετ σας είναι αρκετά γρήγορο: το αργό κομμάτι είναι ο πάροχός σας (ή η διαδρομή ως τον διακομιστή του).",
  "Your internet is too slow for this channel.":
      "Το ίντερνετ σας είναι πολύ αργό για αυτό το κανάλι.",
  "Cloudflare's speed test is pausing this connection after too many tests. Try again in {n} min.":
      "Το τεστ ταχύτητας της Cloudflare έχει βάλει σε παύση αυτή τη σύνδεση μετά από πάρα πολλά τεστ. Δοκιμάστε ξανά σε {n} λεπτά.",
  "Media Hub rows": "Σειρές του Media Hub",
  "Your categories": "Οι κατηγορίες σας",
  "No trailer found for this title.":
      "Δεν βρέθηκε τρέιλερ για αυτόν τον τίτλο.",
  "On digital {date}": "Ψηφιακά από {date}",
  // What's New slideshow switch (Media Hub, phones too).
  "What's New slideshow":
      "Παρουσίαση «Τι νέο υπάρχει»",
  "The slideshow of new movies and shows at the top of the Media Hub's Movies and TV Shows. Off: they open on their rows.":
      "Η παρουσίαση με νέες ταινίες και σειρές στην κορυφή των Ταινιών και Σειρών στο Media Hub. Ανενεργή: ανοίγουν στις γραμμές τους.",
  // Sync on your own Tuliprox (Tuliprox 3.3.215+).
  "Couldn't reach your Tuliprox server ({host}). Check this device's internet connection and try again.":
      "Δεν ήταν δυνατή η σύνδεση με τον διακομιστή Tuliprox σας ({host}). Ελέγξτε τη σύνδεση στο διαδίκτυο αυτής της συσκευής και δοκιμάστε ξανά.",
  "Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV's server, or ask the server's owner to turn it on again.":
      "Ο διακομιστής Tuliprox σας ({host}) απενεργοποίησε τον συγχρονισμό Vesper για αυτόν τον χρήστη λίστας. Επιστρέψτε τον συγχρονισμό στον διακομιστή του VesperTV ή ζητήστε από τον ιδιοκτήτη του διακομιστή να τον ενεργοποιήσει ξανά.",
  "Your Tuliprox server ({host}) refused the playlist's sign-in. Check the playlist's user name and password, or move the sync back to VesperTV's server.":
      "Ο διακομιστής Tuliprox σας ({host}) απέρριψε τη σύνδεση της λίστας. Ελέγξτε το όνομα χρήστη και τον κωδικό της λίστας ή επιστρέψτε τον συγχρονισμό στον διακομιστή του VesperTV.",
  "Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV's server.":
      "Ο διακομιστής Tuliprox σας ({host}) δεν έχει πια χώρο για τον συγχρονισμό. Ελευθερώστε χώρο σε αυτόν ή επιστρέψτε τον συγχρονισμό στον διακομιστή του VesperTV.",
  "Kept on VesperTV's server (up to {max} devices).":
      "Φυλάσσεται στον διακομιστή του VesperTV (έως {max} συσκευές).",
  "Kept on your Tuliprox server ({host}), no device limit.":
      "Φυλάσσεται στον διακομιστή Tuliprox σας ({host}), χωρίς όριο συσκευών.",
  "Move the sync back to VesperTV's server":
      "Επιστροφή του συγχρονισμού στον διακομιστή του VesperTV",
  "Move the sync to your Tuliprox server":
      "Μεταφορά του συγχρονισμού στον διακομιστή Tuliprox σας",
  "VesperTV's server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.":
      "Ο διακομιστής του VesperTV δέχεται έως {max} συσκευές. Οι συσκευές σας ακολουθούν στον επόμενο συγχρονισμό τους· πέρα από {max}, μια συσκευή σταματά να συγχρονίζεται μέχρι να αφαιρεθεί κάποια άλλη.",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can't read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they're updated.":
      "Οι συσκευές σας ακολουθούν στον επόμενο συγχρονισμό τους, χωρίς όριο συσκευών. Όλα συνεχίζουν να συγχρονίζονται: κάθε λίστα, Tuliprox ή όχι. Το Tuliprox σας ({host}) αποθηκεύει μόνο σφραγισμένα δεδομένα: δεν μπορεί να τα διαβάσει. Οι συσκευές με VesperTV 1.0.74 ή παλαιότερο μένουν στο παλιό αντίγραφο μέχρι να ενημερωθούν.",
  "Where should the sync live?":
      "Πού να φυλάσσεται ο συγχρονισμός;",
  "Your Tuliprox server":
      "Ο διακομιστής Tuliprox σας",
  "{host} · no device limit. It stores your data sealed: it can't read it.":
      "{host} · χωρίς όριο συσκευών. Αποθηκεύει τα δεδομένα σας σφραγισμένα: δεν μπορεί να τα διαβάσει.",
  "VesperTV's server":
      "Ο διακομιστής του VesperTV",
  "Up to {max} devices.":
      "Έως {max} συσκευές.",
  "{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.":
      "{used} συσκευές σε αυτόν τον συγχρονισμό. Ο διακομιστής Tuliprox σας δεν έχει όριο συσκευών. Μια συσκευή που δεν χρησιμοποιείται για 30 ημέρες αποχωρεί μόνη της.",
  // Network folder on Apple TV / iPhone (2026-12-01).
  "Watch what another device records or downloads to a shared folder":
      "Δείτε ό,τι εγγράφει ή κατεβάζει άλλη συσκευή σε κοινόχρηστο φάκελο",
  "No folder with that name in the shared folder":
      "Δεν υπάρχει φάκελος με αυτό το όνομα στον κοινόχρηστο φάκελο",
  "This computer only accepts SMB 3, which VesperTV can't use on this device yet":
      "Αυτός ο υπολογιστής δέχεται μόνο SMB 3, που το VesperTV δεν μπορεί ακόμη να χρησιμοποιήσει σε αυτή τη συσκευή",
  "Saved. Its videos show in Recordings.":
      "Αποθηκεύτηκε. Τα βίντεό του εμφανίζονται στις Εγγραφές.",
  "Watch what another VesperTV device (an Android box) records or downloads to a shared folder on a computer or NAS. Use the same folder, user name and password as on that device.":
      "Δείτε ό,τι εγγράφει ή κατεβάζει άλλη συσκευή VesperTV (ένα κουτί Android) σε κοινόχρηστο φάκελο σε υπολογιστή ή NAS. Χρησιμοποιήστε τον ίδιο φάκελο, όνομα χρήστη και κωδικό με εκείνη τη συσκευή.",
  "The user name and password stay on this device. The videos show in Recordings > On the network folder.":
      "Το όνομα χρήστη και ο κωδικός μένουν σε αυτή τη συσκευή. Τα βίντεο εμφανίζονται στις Εγγραφές > Στον φάκελο δικτύου.",
  "Folder inside it":
      "Φάκελος μέσα σε αυτόν",

  // Media Hub usenet streams (UsenetStreams).
  // Data pool: Rebuffers (GitHub #32).
  "Rebuffers": "Διακοπές buffer",
  "Times the picture stopped to buffer on this channel, and for how long":
      "Πόσες φορές σταμάτησε η εικόνα για φόρτωση buffer σε αυτό το κανάλι και για πόση ώρα",
  "On this profile only ({name}). Each profile has its own switch; off on every profile frees the account's stream slot.":
      "Μόνο σε αυτό το προφίλ ({name}). Κάθε προφίλ έχει τον δικό του διακόπτη· όταν είναι ανενεργή σε όλα τα προφίλ, ελευθερώνει τη σύνδεση του λογαριασμού.",
  "This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.":
      "Αυτή η λίστα είναι ανενεργή για αυτό το προφίλ — ενεργοποιήστε την στις Ρυθμίσεις > Διαχείριση λιστών για να τη δείτε.",
  // Settings > Appearance > Live TV > Your provider's channel numbers.
  "Your provider's channel numbers": "Αριθμοί καναλιών του παρόχου σας",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote's number keys to change channel. A playlist without numbers counts its rows.":
      "Οι αριθμοί που δίνει ο πάροχος ή ο διακομιστής σας (όπως το Tuliprox ή το Dispatcharr) στα κανάλια του, ή οι δικοί σας από την Επεξεργασία λίστας, στον οδηγό. Πληκτρολογήστε έναν με τα αριθμητικά πλήκτρα του τηλεχειριστηρίου για να αλλάξετε κανάλι. Μια λίστα χωρίς αριθμούς μετρά τις γραμμές της.",
  "No channel {n}": "Κανένα κανάλι {n}",
  // Catch-up group: the day button beside the guide's search button.
  "Go to a day": "Μετάβαση σε ημέρα",
  "{day}: pick a time": "{day}: επιλέξτε ώρα",
  // Radio screen (a channel with sound and no picture).
  "Radio": "Ραδιόφωνο",
  // Sync on a Dispatcharr (2026-12-02).
  "Couldn't reach your Dispatcharr server ({host}). Check this device's internet connection and try again.":
      "Δεν ήταν δυνατή η σύνδεση με τον διακομιστή Dispatcharr σας ({host}). Ελέγξτε τη σύνδεση στο διαδίκτυο αυτής της συσκευής και δοκιμάστε ξανά.",
  "Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV's server.":
      "Ο διακομιστής Dispatcharr σας ({host}) δεν έχει χώρο δεδομένων εφαρμογών: χρειάζεται Dispatcharr 0.33 ή νεότερο. Ενημερώστε το Dispatcharr ή κρατήστε τον συγχρονισμό στον διακομιστή του VesperTV.",
  "Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV's server, then move it to Dispatcharr again.":
      "Ο διακομιστής Dispatcharr σας ({host}) απέρριψε τη σύνδεση που κρατά το VesperTV για τον συγχρονισμό. Επιστρέψτε τον συγχρονισμό στον διακομιστή του VesperTV και μετά μεταφέρετέ τον ξανά στο Dispatcharr.",
  "Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app's data in Dispatcharr (Users, App Data), or keep the sync on VesperTV's server.":
      "Ο χρήστης σας στο Dispatcharr ({host}) δεν έχει πια χώρο για δεδομένα εφαρμογών (χρειάζονται {size}, ελεύθερα {limit}). Διαγράψτε τα δεδομένα μιας άλλης εφαρμογής στο Dispatcharr (Users, App Data) ή κρατήστε τον συγχρονισμό στον διακομιστή του VesperTV.",
  "Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV's server. Dispatcharr's admin may be able to raise the limit.":
      "Ο συγχρονισμός σας είναι {size} και ο διακομιστής Dispatcharr σας ({host}) κρατά έως {limit} για κάθε εφαρμογή. Μένει στον διακομιστή του VesperTV. Ο διαχειριστής του Dispatcharr ίσως μπορεί να αυξήσει το όριο.",
  "Move the sync to your Dispatcharr server":
      "Μεταφορά του συγχρονισμού στον διακομιστή Dispatcharr σας",
  "Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can't read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV's server on its own. Devices on an older VesperTV stay on the old copy until they're updated.":
      "Οι συσκευές σας ακολουθούν στον επόμενο συγχρονισμό τους, χωρίς όριο συσκευών. Όλα συνεχίζουν να συγχρονίζονται: κάθε λίστα. Το Dispatcharr σας ({host}) κρατά μόνο τα σφραγισμένα δεδομένα στα δεδομένα εφαρμογών του: δεν μπορεί να τα διαβάσει. Το Dispatcharr κρατά περιορισμένο χώρο για κάθε εφαρμογή (128 KB, εκτός αν ο διαχειριστής του τον αύξησε): αν ο συγχρονισμός τον ξεπεράσει, επιστρέφει μόνος του στον διακομιστή του VesperTV. Οι συσκευές με παλαιότερο VesperTV μένουν στο παλιό αντίγραφο μέχρι να ενημερωθούν.",
  "Kept on your Dispatcharr server ({host}), no device limit.":
      "Φυλάσσεται στον διακομιστή Dispatcharr σας ({host}), χωρίς όριο συσκευών.",
  "The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV's server. Your devices follow at their next sync.":
      "Ο συγχρονισμός ξεπέρασε όσα κρατά ο διακομιστής Dispatcharr σας ({host}) για μία εφαρμογή ({limit}), οπότε επέστρεψε στον διακομιστή του VesperTV. Οι συσκευές σας ακολουθούν στον επόμενο συγχρονισμό τους.",
  "{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.":
      "{used} συσκευές σε αυτόν τον συγχρονισμό. Ο διακομιστής Dispatcharr σας δεν έχει όριο συσκευών. Κάθε συσκευή δείχνει πότε έστειλε τελευταία φορά μια αλλαγή.",
  "Your Dispatcharr server ({host}) doesn't let this device's network in (Dispatcharr's Network Access settings). Allow it there, or keep the sync on VesperTV's server.":
      "Ο διακομιστής Dispatcharr σας ({host}) δεν επιτρέπει το δίκτυο αυτής της συσκευής (ρυθμίσεις Network Access του Dispatcharr). Επιτρέψτε το εκεί ή κρατήστε τον συγχρονισμό στον διακομιστή του VesperTV.",
  // Settings > Playback > Live TV > Connection check (2026-12-02).
  "Connection check":
      "Έλεγχος συνδέσεων",
  "Before a live channel opens, VesperTV asks your provider how many of the account's connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.":
      "Πριν ανοίξει ένα ζωντανό κανάλι, το VesperTV ρωτά τον πάροχό σας πόσες συνδέσεις του λογαριασμού χρησιμοποιούνται. Όταν ο λογαριασμός είναι γεμάτος (μια άλλη τηλεόραση, μια οθόνη Multiview), το ίδιο κανάλι παίζει από άλλη λίστα σας αντί να κοπεί η άλλη ροή. Μόνο λίστες Xtream, για κανάλια που έχει και άλλη λίστα. Αυτά τα κανάλια μπορεί να αργήσουν λίγο περισσότερο να ξεκινήσουν.",
  "{full} is full ({active} of {max} in use): playing from {other}":
      "Ο λογαριασμός {full} είναι γεμάτος ({active} από {max} σε χρήση): παίζει από {other}",
  "In use now":
      "Σε χρήση τώρα",
  "{active} of {max}":
      "{active} από {max}",
  "{active} (no limit)":
      "{active} (χωρίς όριο)",
  // Playlist selector: connections in use (2026-12-02).
  "{active} of {max} connections in use":
      "{active} από {max} συνδέσεις σε χρήση",
  "{active} connections in use (no limit)":
      "{active} συνδέσεις σε χρήση (χωρίς όριο)",
  // Search: Row / List per category (2026-12-02).
  "Row": "Σειρά",
  "List": "Λίστα",
  "Grid": "Πλέγμα",
  "Showing {shown} of {total}: type more to narrow it down": "Εμφανίζονται {shown} από {total}: γράψτε περισσότερα για να περιορίσετε",
  // Apple TV / App Store builds: What's New + channel numbers help (2026-12-02).
  "New digital releases of movies and shows in the Media Hub. They play from your own media server.":
      "Οι νέες ψηφιακές κυκλοφορίες ταινιών και σειρών στο Media Hub. Παίζουν από τον δικό σας διακομιστή πολυμέσων.",
  "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.":
      "Οι αριθμοί που δίνει ο πάροχος ή ο διακομιστής σας (όπως το Tuliprox ή το Dispatcharr) στα κανάλια του, ή οι δικοί σας από την Επεξεργασία λίστας, στον οδηγό. Μια λίστα χωρίς αριθμούς μετρά τις γραμμές της.",
  // Settings > Playback > Player app, Open in external player (2026-12-03).
  "Player app": "Εφαρμογή αναπαραγωγής",
  "The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android's list. Once one is chosen, the player's options row has an External player button.":
      "Η εφαρμογή που ανοίγει τις ροές με το Άνοιγμα σε εξωτερική συσκευή αναπαραγωγής (κρατήστε πατημένο το OK σε κανάλι, ταινία ή επεισόδιο): μία αυτής της συσκευής που ανοίγει συνδέσμους βίντεο (εγκαταστήστε VLC, MX Player... για να τη δείτε εδώ), ή Ερώτηση κάθε φορά για τη λίστα του Android. Μόλις επιλεγεί, η σειρά επιλογών της συσκευής αναπαραγωγής έχει κουμπί Εξωτερική συσκευή αναπαραγωγής.",
  "Ask each time": "Ερώτηση κάθε φορά",
  "Not set": "Δεν έχει οριστεί",
  "Open in the external player automatically":
      "Αυτόματο άνοιγμα σε εξωτερική συσκευή αναπαραγωγής",
  "Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player's External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV's player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV's own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don't work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.":
      "Ανενεργό: μόνο οι ροές που επιλέγετε ανοίγουν στην εφαρμογή αναπαραγωγής (Άνοιγμα σε εξωτερική συσκευή αναπαραγωγής κρατώντας πατημένο το OK, ή το κουμπί Εξωτερική συσκευή αναπαραγωγής). Ζωντανή TV, Ταινίες και επεισόδια ή Όλα: αυτά ανοίγουν εκεί μόνα τους αντί για τη συσκευή αναπαραγωγής του VesperTV. Η προεπισκόπηση του οδηγού, η μικρή συσκευή αναπαραγωγής της Αρχικής, το Multiview, τα τρέιλερ, οι εγγραφές και τα προστατευμένα (DRM) κανάλια παίζουν ακόμα εδώ. Οι λειτουργίες του VesperTV (παύση ζωντανής μετάδοσης, χειριστήρια catch-up, Multiview, εγγραφή, Πηγές, η επικάλυψη Data pool) δεν λειτουργούν μέσα στην άλλη εφαρμογή. Οι ταινίες και τα επεισόδια συνεχίζουν από εκεί που τα αφήσατε όταν η εφαρμογή το λέει στο VesperTV.",
  "Movies & episodes": "Ταινίες και επεισόδια",
  "Open in external player": "Άνοιγμα σε εξωτερική συσκευή αναπαραγωγής",
  "Open in {app}": "Άνοιγμα στο {app}",
  "Open in another player…": "Άνοιγμα σε άλλη συσκευή αναπαραγωγής…",
  "Play in external player": "Αναπαραγωγή σε εξωτερική συσκευή αναπαραγωγής",
  "VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC's Settings > Audio.":
      "VLC: για να κρατά το σημείο όπου σταματήσατε, το VLC χρειάζεται πρόσβαση στον χώρο αποθήκευσης (Ρυθμίσεις Android > Εφαρμογές > VLC > Άδειες). Χωρίς ήχο; Ενεργοποιήστε την ψηφιακή έξοδο ήχου (passthrough) στις Ρυθμίσεις του VLC > Ήχος.",
  "VesperTV couldn't see where VLC stopped. To keep your place, allow VLC's storage access (Android Settings > Apps > VLC > Permissions).":
      "Το VesperTV δεν μπόρεσε να δει πού σταμάτησε το VLC. Για να κρατά το σημείο όπου σταματήσατε, επιτρέψτε στο VLC πρόσβαση στον χώρο αποθήκευσης (Ρυθμίσεις Android > Εφαρμογές > VLC > Άδειες).",
  "External player": "Εξωτερική συσκευή αναπαραγωγής",
  "This channel keeps starting over at your provider.":
      "Αυτό το κανάλι ξεκινά ξανά και ξανά στον πάροχό σας.",
  "This channel keeps starting over at your provider. Try another source.":
      "Αυτό το κανάλι ξεκινά ξανά και ξανά στον πάροχό σας. Δοκιμάστε άλλη πηγή.",
  "{app} is not installed any more. Playing in VesperTV.":
      "Το {app} δεν είναι πια εγκατεστημένο. Αναπαραγωγή στο VesperTV.",
  "{app} can't open this link. Playing in VesperTV.":
      "Το {app} δεν μπορεί να ανοίξει αυτόν τον σύνδεσμο. Αναπαραγωγή στο VesperTV.",
  "No other app can play this. Playing in VesperTV.":
      "Καμία άλλη εφαρμογή δεν μπορεί να το παίξει. Αναπαραγωγή στο VesperTV.",
  "Play with": "Αναπαραγωγή με",
  // Settings > Appearance > Look > Frosted tab bar (phones, 2026-12-03).
  "Frosted tab bar": "Μπάρα καρτελών από θαμπό γυαλί",
  "The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.":
      "Οι μπάρες καρτελών στο κάτω μέρος της οθόνης (κύριες καρτέλες, Media Hub) γίνονται διάφανο θαμπό γυαλί: η σελίδα κυλά από κάτω τους, θολή. Μόνο για αυτό το προφίλ.",
  // Settings > Playback > Video player (AetherEngine, iOS / tvOS 18+).
  "Video player": "Πρόγραμμα αναπαραγωγής βίντεο",
  "Automatic: full screen goes on with mpv, on the preview's own stream, and uses AetherEngine (through Apple's own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can't open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie.":
      "Αυτόματο: η πλήρης οθόνη συνεχίζει με το mpv, στην ίδια ροή της προεπισκόπησης, και χρησιμοποιεί το AetherEngine (μέσω του προγράμματος αναπαραγωγής βίντεο της Apple) για Dolby Vision και HDR, ώστε η τηλεόραση να περάσει σε λειτουργία HDR, και για ήχο Dolby Atmos ή TrueHD που δηλώνουν οι ετικέτες ή το όνομά του, ώστε το Atmos με ύψος να φτάνει στον δέκτη σας. Ένα κανάλι ή μια ταινία που έπαιξε έτσι μία φορά ανοίγει απευθείας με το AetherEngine. Μια ροή που το AetherEngine δεν μπορεί να ανοίξει παίζει με το mpv. AetherEngine: κάθε πλήρης οθόνη, χωρίς ποτέ αλλαγή σε mpv (και Atmos που δεν δηλώνεται πουθενά). mpv: το πρόγραμμα αναπαραγωγής που είχε πάντα το VesperTV. Η προεπισκόπηση, το μίνι πρόγραμμα αναπαραγωγής και το Multiview χρησιμοποιούν πάντα το mpv. Ισχύει από το επόμενο κανάλι ή την επόμενη ταινία.",
  "Stream info in Multiview":
      "Πληροφορίες ροής στο Multiview",
  "Every Multiview screen shows the lines ticked below for its own stream. Multiview's top bar and each screen's OK menu have a Stream info button that turns it on and off.":
      "Κάθε οθόνη του Multiview εμφανίζει τις γραμμές που είναι τσεκαρισμένες παρακάτω για τη δική της ροή. Η επάνω γραμμή του Multiview και το μενού OK κάθε οθόνης έχουν κουμπί Πληροφορίες ροής που το ενεργοποιεί και το απενεργοποιεί.",
  "Show stream info":
      "Εμφάνιση πληροφοριών ροής",
  "Hide stream info":
      "Απόκρυψη πληροφοριών ροής",
  // V-Musik (2026-12-04).
  "Play next":
      "Αναπαραγωγή μετά",
  "Add to queue":
      "Προσθήκη στην ουρά",
  "Start radio":
      "Έναρξη ραδιοφώνου",
  "Remove from Liked songs":
      "Αφαίρεση από τα αγαπημένα τραγούδια",
  "Like":
      "Μου αρέσει",
  "Add to playlist…":
      "Προσθήκη σε λίστα…",
  "Go to album":
      "Μετάβαση στο άλμπουμ",
  "Go to artist":
      "Μετάβαση στον καλλιτέχνη",
  "Remove from queue":
      "Αφαίρεση από την ουρά",
  "Remove from this playlist":
      "Αφαίρεση από αυτή τη λίστα",
  "{title} plays next":
      "Το «{title}» παίζει μετά",
  "Added to the queue":
      "Προστέθηκε στην ουρά",
  "{title} radio":
      "Ραδιόφωνο: {title}",
  "Add to playlist":
      "Προσθήκη σε λίστα",
  "New playlist…":
      "Νέα λίστα…",
  "New playlist":
      "Νέα λίστα",
  "Added to {name}":
      "Προστέθηκε: {name}",
  "Send the link from your phone":
      "Αποστολή του συνδέσμου από το κινητό σας",
  "Type the link":
      "Πληκτρολόγηση του συνδέσμου",
  "Reading the playlist…":
      "Ανάγνωση της λίστας…",
  "Finding songs: {done} of {total}":
      "Αναζήτηση τραγουδιών: {done} από {total}",
  "{name}: {found} of {total} songs found":
      "{name}: βρέθηκαν {found} από {total} τραγούδια",
  "Playing from":
      "Αναπαραγωγή από",
  "Shuffle":
      "Τυχαία σειρά",
  "Repeat":
      "Επανάληψη",
  "Repeat all":
      "Επανάληψη όλων",
  "Repeat this song":
      "Επανάληψη αυτού του τραγουδιού",
  "Now playing":
      "Παίζει τώρα",
  "Lyrics":
      "Στίχοι",
  "Up next":
      "Επόμενα",
  "Sound":
      "Ήχος",
  "No lyrics for this song.":
      "Δεν υπάρχουν στίχοι για αυτό το τραγούδι.",
  "Stops in {minutes} min":
      "Σταματά σε {minutes} λεπ.",
  "Same loudness for every song":
      "Ίδια ένταση για κάθε τραγούδι",
  "Keep playing similar songs":
      "Συνέχεια με παρόμοια τραγούδια",
  "When an album or playlist ends, a radio of its last song carries on.":
      "Όταν τελειώνει ένα άλμπουμ ή μια λίστα, συνεχίζει ένα ραδιόφωνο του τελευταίου τραγουδιού.",
  "Stops at the end of this song":
      "Σταματά στο τέλος αυτού του τραγουδιού",
  "Stop the music":
      "Διακοπή της μουσικής",
  "{minutes} minutes":
      "{minutes} λεπτά",
  "End of this song":
      "Τέλος αυτού του τραγουδιού",
  "Album":
      "Άλμπουμ",
  "Artist":
      "Καλλιτέχνης",
  "Length {time}":
      "Διάρκεια {time}",
  "Liked songs":
      "Αγαπημένα τραγούδια",
  "{name} mix":
      "Μίξη: {name}",
  "Removed from your library":
      "Αφαιρέθηκε από τη βιβλιοθήκη σας",
  "Saved to your library":
      "Αποθηκεύτηκε στη βιβλιοθήκη σας",
  "Rename playlist":
      "Μετονομασία λίστας",
  "Clear history?":
      "Διαγραφή ιστορικού;",
  "Quick picks start over from what you play next.":
      "Οι γρήγορες επιλογές θα ξεκινήσουν ξανά από ό,τι ακούσετε στη συνέχεια.",
  "Clear history":
      "Διαγραφή ιστορικού",
  "Songs you like show here. Hold OK on a song (or press and hold it) and pick Like.":
      "Τα τραγούδια που σας αρέσουν εμφανίζονται εδώ. Κρατήστε πατημένο το OK σε ένα τραγούδι (ή πατήστε το παρατεταμένα) και επιλέξτε «Μου αρέσει».",
  "Songs you play show here.":
      "Τα τραγούδια που ακούτε εμφανίζονται εδώ.",
  "Add songs with Add to playlist… in a song's menu (hold OK on it, or press and hold it).":
      "Προσθέστε τραγούδια με «Προσθήκη σε λίστα…» στο μενού ενός τραγουδιού (κρατήστε πατημένο το OK ή πατήστε το παρατεταμένα).",
  "{n} song": "{n} τραγούδι",
  "{n} songs": "{n} τραγούδια",
  "Top songs":
      "Κορυφαία τραγούδια",
  "Mix":
      "Μίξη",
  "All songs":
      "Όλα τα τραγούδια",
  "Saved":
      "Αποθηκευμένο",
  "Library":
      "Βιβλιοθήκη",
  "Songs, albums, artists":
      "Τραγούδια, άλμπουμ, καλλιτέχνες",
  "Top results":
      "Κορυφαία αποτελέσματα",
  "Top result":
      "Κορυφαίο αποτέλεσμα",
  "Songs":
      "Τραγούδια",
  "Albums":
      "Άλμπουμ",
  "Artists":
      "Καλλιτέχνες",
  "Videos":
      "Βίντεο",
  "Nothing found for \"{query}\".":
      "Δεν βρέθηκε τίποτα για «{query}».",
  "{artist} station":
      "Σταθμός: {artist}",
  "Starting {name}…":
      "Έναρξη: {name}…",
  "Play a few songs: your quick picks are made from what you listen to.":
      "Ακούστε μερικά τραγούδια: οι γρήγορες επιλογές σας φτιάχνονται από ό,τι ακούτε.",
  "Quick picks":
      "Γρήγορες επιλογές",
  "Based on what you play":
      "Με βάση ό,τι ακούτε",
  "Listen again":
      "Ακούστε ξανά",
  "Your stations":
      "Οι σταθμοί σας",
  "Station":
      "Σταθμός",
  "Forgotten favourites":
      "Ξεχασμένα αγαπημένα",
  "Stations of the artists you play most show here. Or pick a mood below.":
      "Εδώ εμφανίζονται σταθμοί των καλλιτεχνών που ακούτε περισσότερο. Ή διαλέξτε μια διάθεση παρακάτω.",
  "Song radios":
      "Ραδιόφωνα τραγουδιών",
  "From songs you played":
      "Από τραγούδια που ακούσατε",
  "Moods & genres":
      "Διαθέσεις & είδη",
  "Your music":
      "Η μουσική σας",
  "Your playlists":
      "Οι λίστες σας",
  "Saved albums":
      "Αποθηκευμένα άλμπουμ",
  "Saved playlists":
      "Αποθηκευμένες λίστες",
  "Couldn't play {title}.":
      "Δεν ήταν δυνατή η αναπαραγωγή του «{title}».",
  "3 songs in a row couldn't play, so the music is paused. Check the connection, then press Play.":
      "3 τραγούδια στη σειρά δεν ήταν δυνατό να αναπαραχθούν, οπότε η μουσική σταμάτησε προσωρινά. Ελέγξτε τη σύνδεση και πατήστε Αναπαραγωγή.",
  "Hide V-Musik":
      "Απόκρυψη V-Musik",
  "Hides V-Musik (music).":
      "Αποκρύπτει το V-Musik (μουσική).",
  // V-Musik (2026-12-04).
  // V-Musik (2026-12-04).
  "About":
      "Σχετικά",
  "MORE":
      "ΠΕΡΙΣΣΟΤΕΡΑ",
  "LESS":
      "ΛΙΓΟΤΕΡΑ",
  "For you":
      "Για εσάς",
  "Search your library":
      "Αναζήτηση στη βιβλιοθήκη σας",
  "Artists you follow":
      "Καλλιτέχνες που ακολουθείτε",
  // Player > Sleep timer; Settings > TV guide (EPG) > Guide times.
  "Sleep timer": "Χρονοδιακόπτης ύπνου",
  "Timer off": "Χωρίς χρονοδιακόπτη",
  "{n} minutes": "{n} λεπτά",
  "End of this programme ({time})": "Τέλος αυτής της εκπομπής ({time})",
  "Sleep": "Ύπνος",
  "Sleep · {n} min": "Ύπνος · {n} λεπ.",
  "Still watching?": "Παρακολουθείτε ακόμα;",
  "The sleep timer stops playback in a minute.":
      "Ο χρονοδιακόπτης ύπνου σταματά την αναπαραγωγή σε ένα λεπτό.",
  "Keep watching ({n} more minutes)": "Συνέχεια ({n} λεπτά ακόμα)",
  "Stop now": "Διακοπή τώρα",
  "Guide time": "Ώρα οδηγού",
  "Guide times": "Ώρες οδηγού",
  "If every programme of a guide starts too early or too late, move that guide's times here.":
      "Αν όλες οι εκπομπές ενός οδηγού ξεκινούν πολύ νωρίς ή πολύ αργά, μετακινήστε εδώ τις ώρες του.",
  "Guide time saved. Updating the guide…":
      "Η ώρα του οδηγού αποθηκεύτηκε. Ενημέρωση οδηγού…",
  "Guide's own times": "Αρχικές ώρες οδηγού",
  "{h} h": "{h} ώ",
  // Hold OK on a group > Lock with PIN (groups locked with the parental PIN).
  "Lock again now": "Κλείδωμα ξανά τώρα",
  "Remove the PIN lock": "Αφαίρεση κλειδώματος PIN",
  "The PIN lock is off for {group}.":
      "Το κλείδωμα PIN για το {group} αφαιρέθηκε.",
  "{group} is locked with the PIN. Its channels show again once the PIN opens it.":
      "Το {group} κλειδώθηκε με το PIN. Τα κανάλια του εμφανίζονται ξανά όταν το ανοίξει το PIN.",
  "This group is locked with the PIN.":
      "Αυτή η ομάδα είναι κλειδωμένη με το PIN.",
  "Select the group to enter the PIN.":
      "Επιλέξτε την ομάδα για να εισαγάγετε το PIN.",
  "Locked with the PIN": "Κλειδωμένη με το PIN",
  "This channel is in a group locked with the PIN. Open the group with the PIN to watch it.":
      "Αυτό το κανάλι ανήκει σε ομάδα κλειδωμένη με το PIN. Ανοίξτε την ομάδα με το PIN για να το δείτε.",
  "Groups opened with the PIN lock again at the same time.":
      "Οι ομάδες που άνοιξαν με το PIN κλειδώνουν ξανά την ίδια στιγμή.",
  // Sports Trak > a finished game > Highlights.
  "Highlights": "Στιγμιότυπα",
  "Condensed game": "Συμπυκνωμένος αγώνας",
  "Recap": "Ανασκόπηση",
  "Goal": "Γκολ",
  "Looking for highlights…": "Αναζήτηση στιγμιότυπων…",
  "No highlights yet. The leagues usually post them within a few hours after the game.":
      "Δεν υπάρχουν ακόμα στιγμιότυπα. Οι λίγκες συνήθως τα ανεβάζουν λίγες ώρες μετά τον αγώνα.",
  "This video could not be opened.":
      "Δεν ήταν δυνατό να ανοίξει αυτό το βίντεο.",
  // Settings > Playlist Manager > a playlist > DNS.
  "DNS": "DNS",
  "System": "Σύστημα",
  "DNS for this provider": "DNS για αυτόν τον πάροχο",
  "System: your internet provider's DNS, and Cloudflare / Google when it can't find this provider. Cloudflare or Google: always theirs, for a provider your internet provider blocks. For this provider's lists, guides and channels, on this device only. Applies from the next channel.":
      "Σύστημα: το DNS του παρόχου Internet σας, και Cloudflare / Google όταν δεν βρίσκει αυτόν τον πάροχο. Cloudflare ή Google: πάντα το δικό τους, για πάροχο που μπλοκάρει ο πάροχος Internet σας. Για τις λίστες, τους οδηγούς και τα κανάλια αυτού του παρόχου, μόνο σε αυτή τη συσκευή. Ισχύει από το επόμενο κανάλι.",
  // Settings > Playlist Manager > a playlist > User agent (2026-12-07).
  "User agent": "Πράκτορας χρήστη",
  "User agent for this provider": "Πράκτορας χρήστη για αυτόν τον πάροχο",
  "Sends: {agent}": "Στέλνει: {agent}",
  "Edit…": "Επεξεργασία…",
  "What this playlist's list, guide and channels tell the provider they are. Some providers only play, or only play without ads, in apps they know. A channel's own user agent from the playlist still wins. Applies from the next channel.":
      "Τι δηλώνουν στον πάροχο η λίστα, ο οδηγός και τα κανάλια αυτής της λίστας. Ορισμένοι πάροχοι παίζουν, ή παίζουν χωρίς διαφημίσεις, μόνο σε εφαρμογές που γνωρίζουν. Ο δικός πράκτορας χρήστη ενός καναλιού στη λίστα εξακολουθεί να υπερισχύει. Ισχύει από το επόμενο κανάλι.",
  "Logos only": "Μόνο λογότυπα",
  "The guide shows each channel's logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name.":
      "Ο οδηγός δείχνει το λογότυπο κάθε καναλιού χωρίς το όνομά του, μεγαλύτερο, σε μια στενότερη στήλη που αφήνει περισσότερο χώρο στα προγράμματα. Ένα κανάλι χωρίς λογότυπο κρατά το όνομά του.",
  // Settings > Appearance > Live TV > Channel name width; Release notes.
  "Channel name width": "Πλάτος ονομάτων καναλιών",
  "How wide the Timeline's channel column is. Wider fits long channel names; the programmes get less room.":
      "Πόσο φαρδιά είναι η στήλη των καναλιών στο Χρονολόγιο. Πιο φαρδιά χωράει μεγάλα ονόματα καναλιών· τα προγράμματα έχουν λιγότερο χώρο.",
  "Wide": "Φαρδιά",
  "Wider": "Πιο φαρδιά",
  "Up: read all the notes": "Πάνω: διαβάστε όλες τις σημειώσεις",
  "Release notes": "Σημειώσεις έκδοσης",
  "What changed in each version": "Τι άλλαξε σε κάθε έκδοση",
  "Test build {version}": "Δοκιμαστική έκδοση {version}",
  "Installed": "Εγκατεστημένη",
  "No release notes found.": "Δεν βρέθηκαν σημειώσεις έκδοσης.",
  // WireGuard per playlist (2026-12-04).
  "A key in the WireGuard file is not valid.":
      "Ένα κλειδί στο αρχείο WireGuard δεν είναι έγκυρο.",
  "A playlist through a WireGuard tunnel (VPN), on this device only":
      "Μια λίστα μέσω τούνελ WireGuard (VPN), μόνο σε αυτή τη συσκευή",
  "Connected: the WireGuard server answers.":
      "Συνδέθηκε: ο διακομιστής WireGuard απαντά.",
  "Couldn't download the WireGuard file ({error}).":
      "Δεν ήταν δυνατή η λήψη του αρχείου WireGuard ({error}).",
  "Couldn't find the WireGuard server's address.":
      "Δεν βρέθηκε η διεύθυνση του διακομιστή WireGuard.",
  "Couldn't read this file.":
      "Δεν ήταν δυνατή η ανάγνωση αυτού του αρχείου.",
  "No WireGuard tunnels on this device yet.":
      "Δεν υπάρχουν ακόμη τούνελ WireGuard σε αυτή τη συσκευή.",
  "No playlist uses it yet":
      "Δεν το χρησιμοποιεί ακόμη καμία λίστα",
  "OK on a tunnel: test, rename or remove it. A playlist picks its tunnel in Settings > Playlist Manager.":
      "OK σε ένα τούνελ: δοκιμή, μετονομασία ή αφαίρεση. Κάθε λίστα επιλέγει το τούνελ της στις Ρυθμίσεις > Διαχείριση λιστών.",
  "Pick a file":
      "Επιλογή αρχείου",
  "Play without WireGuard":
      "Αναπαραγωγή χωρίς WireGuard",
  "Play without WireGuard?":
      "Αναπαραγωγή χωρίς WireGuard;",
  "Keep the V-Musik server reachable":
      "Διατήρηση του διακομιστή V-Musik προσβάσιμου",
  "This box turns its network off in standby, so phones and Apple TVs can't reach the V-Musik server then. To keep it on, choose Increased energy in the box's energy modes.":
      "Αυτό το box απενεργοποιεί το δίκτυό του σε αναμονή, οπότε τα κινητά και τα Apple TV δεν φτάνουν τότε στον διακομιστή V-Musik. Για να μένει ενεργό, επιλέξτε «Αυξημένη ενέργεια» στις λειτουργίες ενέργειας του box.",
  "A Fire TV can stop answering while it sleeps, so phones and Apple TVs may lose the V-Musik server until it wakes up.":
      "Ένα Fire TV μπορεί να σταματήσει να ανταποκρίνεται όσο κοιμάται, οπότε τα κινητά και τα Apple TV μπορεί να χάσουν τον διακομιστή V-Musik μέχρι να ξυπνήσει.",
  "Open energy modes":
      "Άνοιγμα λειτουργιών ενέργειας",
  "Send a playlist's lists, guides and channels through a WireGuard tunnel: the .conf file from your VPN provider or your own WireGuard server. Nothing else on this device goes through it, and no VPN permission is asked. Kept on this device only: import it on each device.":
      "Περάστε τη φόρτωση, τους οδηγούς και τα κανάλια μιας λίστας μέσα από ένα τούνελ WireGuard: το αρχείο .conf από τον πάροχο VPN σας ή από τον δικό σας διακομιστή WireGuard. Τίποτα άλλο σε αυτή τη συσκευή δεν περνά από αυτό και δεν ζητείται άδεια VPN. Αποθηκεύεται μόνο σε αυτή τη συσκευή: εισαγάγετέ το σε κάθε συσκευή.",
  "Test the tunnel":
      "Δοκιμή τούνελ",
  "The WireGuard file has no Address.":
      "Το αρχείο WireGuard δεν έχει Address.",
  "The WireGuard file has no AllowedIPs.":
      "Το αρχείο WireGuard δεν έχει AllowedIPs.",
  "The WireGuard file has no [Peer] with an Endpoint.":
      "Το αρχείο WireGuard δεν έχει [Peer] με Endpoint.",
  "The WireGuard file's Endpoint should look like server:51820.":
      "Το Endpoint του αρχείου WireGuard πρέπει να μοιάζει με server:51820.",
  "The WireGuard server didn't answer: check the file and this device's internet.":
      "Ο διακομιστής WireGuard δεν απάντησε: ελέγξτε το αρχείο και τη σύνδεση internet αυτής της συσκευής.",
  "The WireGuard tunnel didn't start: {reason}":
      "Το τούνελ WireGuard δεν ξεκίνησε: {reason}",
  "The WireGuard tunnel stopped.":
      "Το τούνελ WireGuard σταμάτησε.",
  "The tunnel is up, but this playlist's server didn't answer through it.":
      "Το τούνελ λειτουργεί, αλλά ο διακομιστής αυτής της λίστας δεν απάντησε μέσα από αυτό.",
  "This is not a WireGuard file: it has no [Interface] with a PrivateKey.":
      "Αυτό δεν είναι αρχείο WireGuard: δεν έχει [Interface] με PrivateKey.",
  "This playlist's lists, guides and channels go through the tunnel, on this device only; its DNS is the tunnel's. Applies from the next channel.":
      "Η φόρτωση, οι οδηγοί και τα κανάλια αυτής της λίστας περνούν από το τούνελ, μόνο σε αυτή τη συσκευή· το DNS της είναι του τούνελ. Ισχύει από το επόμενο κανάλι.",
  "Used by {names}":
      "Χρησιμοποιείται από: {names}",
  "WireGuard":
      "WireGuard",
  "WireGuard file or a link to it":
      "Αρχείο WireGuard ή σύνδεσμος προς αυτό",
  "WireGuard isn't in this build of VesperTV.":
      "Το WireGuard δεν περιλαμβάνεται σε αυτή την έκδοση του VesperTV.",
  "WireGuard tunnel":
      "Τούνελ WireGuard",
  "WireGuard tunnels…":
      "Τούνελ WireGuard…",
  "Without it, this channel connects straight to the provider and your internet provider can see it. VesperTV asks again once the tunnel answers.":
      "Χωρίς αυτό, το κανάλι συνδέεται απευθείας στον πάροχο και ο πάροχος internet σας μπορεί να το δει. Το VesperTV θα ρωτήσει ξανά μόλις απαντήσει το τούνελ.",
  "Your tunnels":
      "Τα τούνελ σας",
  "{name} imported. Pick it for a playlist in Playlist Manager.":
      "Έγινε εισαγωγή του {name}. Επιλέξτε το για μια λίστα στη Διαχείριση λιστών.",
  "{n} playlists use it: they go back to their usual connection.":
      "Το χρησιμοποιούν {n} λίστες: επιστρέφουν στη συνηθισμένη τους σύνδεση.",
  "No tunnel":
      "Χωρίς τούνελ",
  "Scan this code with your phone camera on the same Wi-Fi, then paste or pick the WireGuard file there. It comes straight to this TV over your Wi-Fi, for you to check and import.":
      "Σαρώστε αυτόν τον κωδικό με την κάμερα του τηλεφώνου σας στο ίδιο Wi-Fi και επικολλήστε ή επιλέξτε εκεί το αρχείο WireGuard. Έρχεται απευθείας σε αυτή την τηλεόραση μέσω του Wi-Fi σας, για να το ελέγξετε και να το εισαγάγετε.",
  // V-Musik settings: the YouTube Music account, merged bars (2026-12-05).
  "Google didn't sign you in. Try again.":
      "Η Google δεν σας συνέδεσε. Δοκιμάστε ξανά.",
  "Signed in as {name}.":
      "Συνδεθήκατε ως {name}.",
  "This device has no Wi-Fi address, so a phone can't reach it.":
      "Αυτή η συσκευή δεν έχει διεύθυνση Wi-Fi, οπότε ένα κινητό δεν μπορεί να τη βρει.",
  "V-Musik settings":
      "Ρυθμίσεις V-Musik",
  "Merge the bars when scrolling":
      "Συγχώνευση των γραμμών κατά την κύλιση",
  "Like Square: scrolled down, the player and the tabs become one bar. Its Home button brings the tabs back; the top of the page shows both again.":
      "Όπως το Square: με κύλιση προς τα κάτω, το πρόγραμμα αναπαραγωγής και οι καρτέλες γίνονται μία γραμμή. Το κουμπί Αρχική της φέρνει πίσω τις καρτέλες· στην κορυφή της σελίδας εμφανίζονται ξανά και τα δύο.",
  "Scan this with an Android phone that has VesperTV, on the same Wi-Fi as this TV. Sign in to Google there: the sign-in comes straight here.":
      "Σαρώστε αυτό με ένα κινητό Android που έχει το VesperTV, στο ίδιο Wi-Fi με αυτή την τηλεόραση. Συνδεθείτε εκεί στη Google: η σύνδεση έρχεται απευθείας εδώ.",
  "On an iPhone, use Sign in on this TV.":
      "Σε iPhone, χρησιμοποιήστε το Σύνδεση σε αυτή την τηλεόραση.",
  "The sign-in stays on this device, for this profile only. It never goes into sync, backups, Transfer or Send log, and never to VesperTV.":
      "Η σύνδεση μένει σε αυτή τη συσκευή, μόνο για αυτό το προφίλ. Δεν μπαίνει ποτέ στον Συγχρονισμό, στα αντίγραφα ασφαλείας, στη Μεταφορά ή στην Αποστολή αρχείου καταγραφής, ούτε φτάνει ποτέ στο VesperTV.",
  "Sign out":
      "Αποσύνδεση",
  "Sign in on this TV":
      "Σύνδεση σε αυτή την τηλεόραση",
  "Sign in with Google":
      "Σύνδεση με Google",
  "The TV didn't take it. Open Use your phone on the TV again and scan its new QR.":
      "Η τηλεόραση δεν το έλαβε. Ανοίξτε ξανά το Χρήση του κινητού σας στην τηλεόραση και σαρώστε το νέο QR της.",
  "Couldn't reach {tv}. Is this phone on the same Wi-Fi?":
      "Δεν ήταν δυνατή η επικοινωνία με το {tv}. Είναι αυτό το κινητό στο ίδιο Wi-Fi;",
  "Done: {name} is signed in on {tv}.":
      "Έτοιμο: ο λογαριασμός {name} συνδέθηκε στο {tv}.",
  "Your Google sign-in goes straight to the TV over your Wi-Fi. This phone keeps nothing.":
      "Η σύνδεσή σας στη Google πηγαίνει απευθείας στην τηλεόραση μέσω του Wi-Fi σας. Αυτό το κινητό δεν κρατά τίποτα.",
  "This device can't show Google's sign-in page.":
      "Αυτή η συσκευή δεν μπορεί να εμφανίσει τη σελίδα σύνδεσης της Google.",
  "Sending to {tv}…":
      "Αποστολή στο {tv}…",
  "Open VesperTV on this phone and sign in with Google there. The sign-in goes straight to the TV over your Wi-Fi.":
      "Ανοίξτε το VesperTV σε αυτό το κινητό και συνδεθείτε εκεί στη Google. Η σύνδεση πηγαίνει απευθείας στην τηλεόραση μέσω του Wi-Fi σας.",
  "Open VesperTV":
      "Άνοιγμα του VesperTV",
  "VesperTV isn't on this phone. Install it, or use Sign in on this TV.":
      "Το VesperTV δεν είναι σε αυτό το κινητό. Εγκαταστήστε το ή χρησιμοποιήστε το Σύνδεση σε αυτή την τηλεόραση.",
  // Startup > Open on: V-Musik (2026-12-05).
  "No channel plays at start: music and live TV never play together.":
      "Κανένα κανάλι δεν παίζει στην εκκίνηση: η μουσική και η ζωντανή TV δεν παίζουν ποτέ μαζί.",
  // V-Musik: Import from Spotify, Open VesperTV on V-Musik (2026-12-05).
  "Open VesperTV on V-Musik":
      "Άνοιγμα του VesperTV στο V-Musik",
  "This device only (never synced). No channel plays at start.":
      "Μόνο σε αυτή τη συσκευή (δεν συγχρονίζεται ποτέ). Κανένα κανάλι δεν παίζει στην εκκίνηση.",
  "One playlist or album":
      "Μία λίστα ή ένα άλμπουμ",
  "A public playlist's or album's link.":
      "Ο σύνδεσμος μιας δημόσιας λίστας ή ενός δημόσιου άλμπουμ.",
  "This device can't open a file picker.":
      "Αυτή η συσκευή δεν μπορεί να ανοίξει επιλογέα αρχείων.",
  "2. Bring the file here":
      "2. Φέρτε το αρχείο εδώ",
  "Send it from my phone":
      "Αποστολή από το τηλέφωνό μου",
  "Choose the file":
      "Επιλογή αρχείου",
  "In the file:":
      "Στο αρχείο:",
  "Liked Songs ({n})":
      "Αγαπημένα τραγούδια ({n})",
  "Playlists ({n})":
      "Λίστες ({n})",
  "Saved albums ({n})":
      "Αποθηκευμένα άλμπουμ ({n})",
  "Artists you follow ({n})":
      "Καλλιτέχνες που ακολουθείτε ({n})",
  "Finding your albums and artists: {n} of {total}":
      "Αναζήτηση των άλμπουμ και των καλλιτεχνών σας: {n} από {total}",
  "Saving to your library…":
      "Αποθήκευση στη βιβλιοθήκη σας…",
  "You can leave this page: it carries on while VesperTV is open.":
      "Μπορείτε να φύγετε από αυτή τη σελίδα: συνεχίζει όσο το VesperTV είναι ανοιχτό.",
  "Stop (nothing is added)":
      "Διακοπή (δεν προστίθεται τίποτα)",
  "Added: {liked} liked songs, {playlists} playlists, {saved} albums and artists.":
      "Προστέθηκαν: {liked} αγαπημένα τραγούδια, {playlists} λίστες, {saved} άλμπουμ και καλλιτέχνες.",
  "Import another file":
      "Εισαγωγή άλλου αρχείου",
  "…and {n} more.":
      "…και {n} ακόμη.",
  "3. Open Library":
      "3. Ανοίξτε τη Βιβλιοθήκη",
  "Sending…":
      "Αποστολή…",
  "Sent. Carry on on the TV.":
      "Στάλθηκε. Συνεχίστε στην τηλεόραση.",
  "It didn't arrive. Is this phone on the same Wi-Fi?":
      "Δεν έφτασε. Είναι αυτό το τηλέφωνο στο ίδιο Wi-Fi;",
  // Settings > Appearance > Tabs > Favourites (2026-12-05).
  "Adds a tab with your favourite movies and shows.":
      "Προσθέτει μια καρτέλα με τις αγαπημένες σας ταινίες και σειρές.",
  "Favourites tab": "Καρτέλα Αγαπημένα",
  // Sports Trak > Highlights page (2026-12-05).
  "Last 3 days": "Τελευταίες 3 ημέρες",
  "Last 7 days": "Τελευταίες 7 ημέρες",
  "Last 30 days": "Τελευταίες 30 ημέρες",
  "This season": "Αυτή η σεζόν",
  "Team": "Ομάδα",
  "All teams": "Όλες οι ομάδες",
  "No finished games on these days.": "Κανένας αγώνας δεν τελείωσε αυτές τις ημέρες.",
  "1 video": "1 βίντεο",
  "{n} videos": "{n} βίντεο",
  "No videos yet": "Δεν υπάρχουν ακόμα βίντεο",
  "OK: the videos": "OK: τα βίντεο",
  "OK: the videos · Hold OK: the game menu": "OK: τα βίντεο · Κράτα OK: μενού αγώνα",
  "An AI app wants to make the V-Musik playlist \"{name}\" with {count} songs.":
      "Μια εφαρμογή AI θέλει να δημιουργήσει τη λίστα V-Musik «{name}» με {count} τραγούδια.",
  "An AI app wants to add {count} songs to the V-Musik playlist \"{name}\".":
      "Μια εφαρμογή AI θέλει να προσθέσει {count} τραγούδια στη λίστα V-Musik «{name}».",
  "An AI app wants to save {count} albums and artists to your V-Musik library.":
      "Μια εφαρμογή AI θέλει να αποθηκεύσει {count} άλμπουμ και καλλιτέχνες στη Βιβλιοθήκη V-Musik σας.",
  "An AI app wants to remove {count} albums and artists from your V-Musik library.":
      "Μια εφαρμογή AI θέλει να αφαιρέσει {count} άλμπουμ και καλλιτέχνες από τη Βιβλιοθήκη V-Musik σας.",
  "Optional: your own Quick picks, playlists and library":
      "Προαιρετικό: οι δικές σας Γρήγορες επιλογές, λίστες και βιβλιοθήκη",
  "Sound, equalizer and what plays next":
      "Ήχος, ισοσταθμιστής και τι παίζει μετά",
  "Glass, the bars and Now playing":
      "Γυαλί, γραμμές και Παίζει τώρα",
  "What V-Musik keeps, and cleaning up":
      "Τι κρατά το V-Musik και καθαρισμός",
  "App":
      "Εφαρμογή",
  "Startup and language":
      "Εκκίνηση και γλώσσα",
  "Equalizer, output and quality":
      "Ισοσταθμιστής, έξοδος και ποιότητα",
  "Listening":
      "Ακρόαση",
  "What plays when a list ends":
      "Τι παίζει όταν τελειώνει μια λίστα",
  "What VesperTV opens on":
      "Με τι ανοίγει το VesperTV",
  "V-Musik speaks VesperTV's language ({language}). Change it in VesperTV's Settings.":
      "Το V-Musik μιλά τη γλώσσα του VesperTV ({language}). Αλλάξτε την στις Ρυθμίσεις του VesperTV.",
  "Glass":
      "Γυαλί",
  "The mini player and the tab bar":
      "Το μίνι πρόγραμμα αναπαραγωγής και η γραμμή καρτελών",
  "Frost":
      "Θόλωμα",
  "See-through: the page shows through, blurred. Off: solid glass, lighter on the phone.":
      "Διάφανο: η σελίδα φαίνεται θολή από πίσω. Ανενεργό: συμπαγές γυαλί, ελαφρύτερο για το τηλέφωνο.",
  "Frost amount":
      "Ένταση θολώματος",
  "Tint":
      "Απόχρωση",
  "Light along the edge":
      "Φως στο άκρο",
  "A bright rim and a sheen on the glass.":
      "Μια φωτεινή άκρη και μια λάμψη στο γυαλί.",
  "Back to the first look":
      "Επιστροφή στην αρχική εμφάνιση",
  "Bars":
      "Γραμμές",
  "The mini player and the tabs while scrolling":
      "Το μίνι πρόγραμμα αναπαραγωγής και οι καρτέλες κατά την κύλιση",
  "The background behind the song":
      "Το φόντο πίσω από το τραγούδι",
  "Background":
      "Φόντο",
  "The cover's colours":
      "Τα χρώματα του εξωφύλλου",
  "Lighter":
      "Πιο ανοιχτό",
  "Black":
      "Μαύρο",
  "Covers cleared. They download again when they show.":
      "Τα εξώφυλλα καθαρίστηκαν. Θα κατεβούν ξανά όταν εμφανιστούν.",
  "Clear listening history?":
      "Εκκαθάριση ιστορικού ακρόασης;",
  "Quick picks start over from what you play next. Your liked songs and playlists stay.":
      "Οι Γρήγορες επιλογές ξεκινούν από την αρχή με ό,τι ακούσετε στη συνέχεια. Τα αγαπημένα τραγούδια και οι λίστες μένουν.",
  "Listening history cleared.":
      "Το ιστορικό ακρόασης καθαρίστηκε.",
  "Covers":
      "Εξώφυλλα",
  "Library: {liked} liked songs, {playlists} playlists":
      "Βιβλιοθήκη: {liked} αγαπημένα τραγούδια, {playlists} λίστες",
  "Listening history: {n} plays":
      "Ιστορικό ακρόασης: {n} αναπαραγωγές",
  "Queue":
      "Ουρά",
  "Cleaning up":
      "Καθαρισμός",
  "Covers and listening history":
      "Εξώφυλλα και ιστορικό ακρόασης",
  "Clear covers":
      "Καθαρισμός εξωφύλλων",
  "They download again when they show.":
      "Θα κατεβούν ξανά όταν εμφανιστούν.",
  "Clear listening history":
      "Καθαρισμός ιστορικού ακρόασης",
  "Quick picks start over. Your library stays.":
      "Οι Γρήγορες επιλογές ξεκινούν από την αρχή. Η βιβλιοθήκη σας μένει.",
  "One per line: English":
      "el",
  "Equalizer":
      "Ισοσταθμιστής",
  "Turned off":
      "Απενεργοποιημένος",
  "Custom":
      "Προσαρμοσμένο",
  "Preamp":
      "Προενίσχ.",
  "Reset to flat":
      "Επαναφορά σε ουδέτερο",
  "Save as preset":
      "Αποθήκευση ως προρρύθμιση",
  "Saved as {name}":
      "Αποθηκεύτηκε ως {name}",
  "Delete preset":
      "Διαγραφή προρρύθμισης",
  "Delete the preset {name}?":
      "Διαγραφή της προρρύθμισης {name};",
  "Touch and drag the bands":
      "Αγγίξτε και σύρετε τις ζώνες",
  "Left / Right picks a band, Up / Down moves it":
      "Αριστερά / Δεξιά επιλέγει ζώνη, Πάνω / Κάτω τη ρυθμίζει",
  "Flat":
      "Ουδέτερο",
  "Bass boost":
      "Ενίσχυση μπάσων",
  "Bass reducer":
      "Μείωση μπάσων",
  "Treble boost":
      "Ενίσχυση πρίμων",
  "Treble reducer":
      "Μείωση πρίμων",
  "Vocal":
      "Φωνή",
  "Spoken word":
      "Ομιλία",
  "Loudness":
      "Loudness",
  "Rock":
      "Ροκ",
  "Pop":
      "Ποπ",
  "Hip-hop":
      "Χιπ χοπ",
  "Electronic":
      "Ηλεκτρονική",
  "Classical":
      "Κλασική",
  "Jazz":
      "Τζαζ",
  "Acoustic":
      "Ακουστική",
  "Output":
      "Έξοδος",
  "The system's choice":
      "Η επιλογή του συστήματος",
  "Not connected":
      "Δεν είναι συνδεδεμένο",
  "Not connected: the system's choice plays until it's back":
      "Δεν είναι συνδεδεμένο: παίζει η επιλογή του συστήματος μέχρι να επιστρέψει",
  "Phone speaker":
      "Ηχείο τηλεφώνου",
  "Built-in speaker":
      "Ενσωματωμένο ηχείο",
  "Wired headphones":
      "Ενσύρματα ακουστικά",
  "Bluetooth":
      "Bluetooth",
  "Hearing aid":
      "Ακουστικό βαρηκοΐας",
  "USB audio":
      "Ήχος USB",
  "HDMI":
      "HDMI",
  "HDMI ARC (soundbar or receiver)":
      "HDMI ARC (μπάρα ήχου ή ενισχυτής)",
  "Optical / digital out":
      "Οπτική / ψηφιακή έξοδος",
  "Line out":
      "Έξοδος γραμμής",
  "Dock":
      "Βάση",
  "High":
      "Υψηλή",
  "Data saver":
      "Εξοικονόμηση δεδομένων",
  "AAC, about 130 kbit/s":
      "AAC, περίπου 130 kbit/s",
  "HE-AAC, about 50 kbit/s: less than half the data":
      "HE-AAC, περίπου 50 kbit/s: λιγότερα από τα μισά δεδομένα",
  "Sound quality":
      "Ποιότητα ήχου",
  "Watch the video":
      "Δες το βίντεο",
  "Couldn't play the video.":
      "Δεν ήταν δυνατή η αναπαραγωγή του βίντεο.",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "V-Musik server is on":
      "Ο διακομιστής V-Musik είναι ενεργός",
  "Phones and Apple TVs can play V-Musik from this device.":
      "Τα κινητά και τα Apple TV μπορούν να παίζουν V-Musik από αυτή τη συσκευή.",
  "V-Musik server":
      "Διακομιστής V-Musik",
  "Devices signed in with the old password have to sign in again.":
      "Οι συσκευές που συνδέθηκαν με τον παλιό κωδικό πρέπει να συνδεθούν ξανά.",
  "Share V-Musik":
      "Κοινή χρήση του V-Musik",
  "On":
      "Ενεργό",
  "Use this device as a V-Musik server":
      "Χρήση αυτής της συσκευής ως διακομιστή V-Musik",
  "VesperTV on an iPhone, iPad or Apple TV plays V-Musik from this device.":
      "Το VesperTV σε iPhone, iPad ή Apple TV παίζει V-Musik από αυτή τη συσκευή.",
  "Keep this device on and VesperTV open: Back keeps the server running, Exit VesperTV stops it.":
      "Κρατήστε αυτή τη συσκευή ενεργοποιημένη και το VesperTV ανοιχτό: το «Πίσω» αφήνει τον διακομιστή να τρέχει, η «Έξοδος από το VesperTV» τον σταματά.",
  "Your login":
      "Τα στοιχεία σύνδεσής σας",
  "For the profile in use. Each profile has its own.":
      "Για το προφίλ που χρησιμοποιείται. Κάθε προφίλ έχει τα δικά του.",
  "Away from home (Tailscale)":
      "Εκτός σπιτιού (Tailscale)",
  "User":
      "Χρήστης",
  "Signed in":
      "Συνδεδεμένες συσκευές",
  "A device":
      "Μια συσκευή",
  "New password":
      "Νέος κωδικός",
  "How to":
      "Οδηγίες",
  "On the iPhone, iPad or Apple TV":
      "Στο iPhone, το iPad ή το Apple TV",
  "On the iPhone, iPad or Apple TV: VesperTV > Settings > Media Hub sources > Media servers > Jellyfin, Emby or Plex. Type the address, your profile name and this password. The V-Musik tab then appears.":
      "Στο iPhone, το iPad ή το Apple TV: VesperTV > Ρυθμίσεις > Πηγές Media Hub > Διακομιστές πολυμέσων > Jellyfin, Emby ή Plex. Πληκτρολογήστε τη διεύθυνση, το όνομα του προφίλ σας και αυτόν τον κωδικό. Μετά εμφανίζεται η καρτέλα V-Musik.",
  "Away from home (the car, the gym): install Tailscale on this device and on the iPhone, sign in to the same account, then use the Tailscale address.":
      "Εκτός σπιτιού (στο αυτοκίνητο, στο γυμναστήριο): εγκαταστήστε το Tailscale σε αυτή τη συσκευή και στο iPhone, συνδεθείτε στον ίδιο λογαριασμό και μετά χρησιμοποιήστε τη διεύθυνση Tailscale.",
  "The server couldn't start: port {port} is in use.":
      "Ο διακομιστής δεν μπόρεσε να ξεκινήσει: η θύρα {port} χρησιμοποιείται.",
  "Play this V-Musik on an iPhone, iPad or Apple TV":
      "Παίξτε αυτό το V-Musik σε iPhone, iPad ή Apple TV",
  // V-Musik server: this device shares its V-Musik (2026-12-06).
  "The V-Musik server signed this device out. Add it again in Media Hub with its new password.":
      "Ο διακομιστής V-Musik αποσύνδεσε αυτή τη συσκευή. Προσθέστε τον ξανά στο Media Hub με τον νέο κωδικό του.",
  "The V-Musik server didn't answer. Check that it's on and reachable, then try again.":
      "Ο διακομιστής V-Musik δεν απάντησε. Ελέγξτε ότι είναι ενεργός και προσβάσιμος και δοκιμάστε ξανά.",
  "Turns loud songs down to the same level.":
      "Χαμηλώνει τα δυνατά τραγούδια στο ίδιο επίπεδο.",
  "From your V-Musik server.":
      "Από τον διακομιστή V-Musik σας.",
  "V-Musik downloads no songs: they play from your V-Musik server.":
      "Το V-Musik δεν κατεβάζει τραγούδια: παίζουν από τον διακομιστή V-Musik σας.",
  "Playlists from your account":
      "Λίστες από τον λογαριασμό σας",
  "Albums from your account":
      "Άλμπουμ από τον λογαριασμό σας",
  "The V-Musik server didn't answer. Try again.":
      "Ο διακομιστής V-Musik δεν απάντησε. Δοκιμάστε ξανά.",
  "This is a V-Musik server: V-Musik is already in this device's tabs.":
      "Αυτός είναι διακομιστής V-Musik: το V-Musik υπάρχει ήδη στις καρτέλες αυτής της συσκευής.",
  "Removes the V-Musik tab (music from your V-Musik server).":
      "Αφαιρεί την καρτέλα V-Musik (μουσική από τον διακομιστή V-Musik σας).",
  "Sound, look and storage":
      "Ήχος, στυλ και αποθήκευση",
  // Settings > Interface > Search from the TV home screen (2026-12-07).
  "Search from the TV home screen": "Αναζήτηση από την αρχική οθόνη της τηλεόρασης",
  "The TV's own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners' apps.":
      "Η αναζήτηση της τηλεόρασης βρίσκει τα κανάλια, τις ταινίες και τις σειρές σας και τα ανοίγει στο VesperTV. Κρυφά κανάλια και ομάδες, ομάδες κλειδωμένες με το PIN και ομάδες για ενηλίκους δεν εμφανίζονται ποτέ εκεί. Μόνο σε αρχικές οθόνες Android TV: η αναζήτηση του Google TV και του Fire TV δείχνει μόνο εφαρμογές των συνεργατών τους.",
  // Moved out of the Streams map (2026-12-07): App Store builds never read it.
  // Dispatcharr DVR (2026-12-03)
  "Dispatcharr records it, even with this box off.":
      "Το Dispatcharr το γράφει, ακόμα και με αυτή τη συσκευή κλειστή.",
  "Record every episode on the server":
      "Εγγραφή κάθε επεισοδίου στον διακομιστή",
  "New episodes only":
      "Μόνο νέα επεισόδια",
  "Only the ones the guide marks as new":
      "Μόνο όσα ο οδηγός σημειώνει ως νέα",
  "The server records every episode of {title}.":
      "Ο διακομιστής θα γράψει κάθε επεισόδιο του {title}.",
  "The server records the new episodes of {title}.":
      "Ο διακομιστής θα γράψει τα νέα επεισόδια του {title}.",
  "Dispatcharr has no guide for this channel, so it can't find the episodes.":
      "Το Dispatcharr δεν έχει οδηγό για αυτό το κανάλι, οπότε δεν μπορεί να βρει τα επεισόδια.",
  "On the Dispatcharr server":
      "Στον διακομιστή Dispatcharr",
  "Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.":
      "Τίποτα ακόμα στον διακομιστή Dispatcharr. Κρατήστε OK σε ένα ζωντανό κανάλι και επιλέξτε Εγγραφή στον διακομιστή.",
  "A recording on the Dispatcharr server is ready.":
      "Μια εγγραφή στον διακομιστή Dispatcharr είναι έτοιμη.",
  "A recording on the Dispatcharr server stopped early. What it recorded is in Recordings.":
      "Μια εγγραφή στον διακομιστή Dispatcharr σταμάτησε νωρίτερα. Ό,τι έγραψε είναι στις Εγγραφές.",
  "A recording on the Dispatcharr server failed.":
      "Μια εγγραφή στον διακομιστή Dispatcharr απέτυχε.",
  // Dispatcharr weekly recording + DVR Access (2026-12-03)
  "For 1 month":
      "Για 1 μήνα",
  "For 3 months":
      "Για 3 μήνες",
  "For 6 months":
      "Για 6 μήνες",
  "Until {date}":
      "Έως {date}",
  "The server records {title} every {day} at {time} until {date}.":
      "Ο διακομιστής θα γράφει το {title} κάθε {day} στις {time} έως {date}.",
  "The server's clock doesn't match this device's, so a weekly recording would start at the wrong time.":
      "Το ρολόι του διακομιστή δεν ταιριάζει με αυτής της συσκευής, οπότε μια εβδομαδιαία εγγραφή θα ξεκινούσε σε λάθος ώρα.",
  "Recording on the Dispatcharr server needs DVR Access: Manage. Ask your Dispatcharr admin.":
      "Η εγγραφή στον διακομιστή Dispatcharr χρειάζεται «DVR Access: Manage». Ζητήστε το από τον διαχειριστή του Dispatcharr σας.",
  // TV guide: Every hour + the Updating cue (2026-12-03).
  "Updating TV guide…": "Ενημέρωση οδηγού TV…",
  "Updating TV guide… {n} of {total}": "Ενημέρωση οδηγού TV… {n} από {total}",
  "Loading guide…": "Φόρτωση οδηγού…",
  "Each update downloads and reads the whole guide again, so every hour uses more of the box. On a slow box, pick 3 hours or more. While VesperTV is closed, the guide updates every 3 hours at most.":
      "Κάθε ενημέρωση κατεβάζει και διαβάζει ξανά ολόκληρο τον οδηγό, οπότε η ωριαία ενημέρωση επιβαρύνει περισσότερο τη συσκευή. Σε αργή συσκευή, επιλέξτε 3 ώρες ή περισσότερο. Όταν το VesperTV είναι κλειστό, ο οδηγός ενημερώνεται το πολύ κάθε 3 ώρες.",
  // Play on TV (2026-12-07).
  "Play on TV": "Αναπαραγωγή στην τηλεόραση",
  "Looking for TVs…": "Αναζήτηση τηλεοράσεων…",
  "No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.":
      "Δεν βρέθηκε τηλεόραση. Ανοίξτε το VesperTV στην τηλεόρασή σας, στο ίδιο Wi-Fi ή συνδεδεμένη με Συγχρονισμό.",
  "Same Wi-Fi": "Ίδιο Wi-Fi",
  "Through Sync": "Μέσω Συγχρονισμού",
  "Not open now": "Δεν είναι ανοιχτό τώρα",
  "Playing on {tv}": "Αναπαραγωγή στο {tv}",
  "VesperTV isn't open on {tv}": "Το VesperTV δεν είναι ανοιχτό στο {tv}",
  "{tv} doesn't have this": "Το {tv} δεν το έχει",
  "{tv} asks for the PIN": "Το {tv} ζητά το PIN",
  "{tv} said no": "Το {tv} είπε όχι",
  "Press OK on {tv} to allow this phone":
      "Πατήστε OK στο {tv} για να επιτρέψετε αυτό το κινητό",
  "Couldn't reach {tv}": "Δεν ήταν δυνατή η σύνδεση με το {tv}",
  "Couldn't play on {tv}": "Δεν ήταν δυνατή η αναπαραγωγή στο {tv}",
  "Allow {phone} to play on this TV?":
      "Να επιτραπεί στο {phone} η αναπαραγωγή σε αυτή την τηλεόραση;",
  "Allow": "Να επιτρέπεται",
  "Don't allow": "Να μην επιτρέπεται",
  "From {phone}: {title}": "Από {phone}: {title}",
  "{phone} sent {title}: not on this TV":
      "Το {phone} έστειλε {title}: δεν υπάρχει σε αυτή την τηλεόραση",
  "Phones can send what to play here":
      "Τα κινητά μπορούν να στείλουν τι θα παίξει εδώ",
  "A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.":
      "Ένα κινητό με VesperTV στο ίδιο Wi-Fi ρωτά μία φορά: το OK σε αυτή την οθόνη το επιτρέπει. Οι συσκευές σας που είναι συνδεδεμένες με Συγχρονισμό λειτουργούν από παντού. Μόνο όσο το VesperTV είναι ανοιχτό.",
  "Forget allowed phones": "Ξεχάστε τα επιτρεπόμενα κινητά",
  "Each phone asks again next time":
      "Κάθε κινητό θα ρωτήσει ξανά την επόμενη φορά",
  // Multiview 9 screens (2026-12-07).
  "9 screens":
      "9 οθόνες",
  "9 screens means 9 video decoders and 9 connections to your providers at once: your playlists must allow that many (see Max connections in Playlist Manager).\n\nChannels in 720p or 1080p work best. A weaker box may not keep up: screens can stutter, and some take a moment to reconnect.":
      "9 οθόνες σημαίνουν 9 αποκωδικοποιητές βίντεο και 9 συνδέσεις στους παρόχους σας ταυτόχρονα: οι λίστες σας πρέπει να επιτρέπουν τόσες (δείτε Μέγιστες συνδέσεις στη Διαχείριση λιστών).\n\nΤα κανάλια σε 720p ή 1080p λειτουργούν καλύτερα. Μια πιο αδύναμη συσκευή μπορεί να μην τα προλαβαίνει: κάποιες οθόνες μπορεί να κολλάνε και κάποιες να αργούν λίγο να επανασυνδεθούν.",
  "No video decoder left for this screen. Close a screen, or pick a 720p channel.":
      "Δεν έμεινε αποκωδικοποιητής βίντεο για αυτή την οθόνη. Κλείστε μια οθόνη ή διαλέξτε ένα κανάλι 720p.",
  "This screen couldn't play. Press OK for Reload or Change channel.":
      "Αυτή η οθόνη δεν μπόρεσε να παίξει. Πατήστε OK για Επαναφόρτωση ή Αλλαγή καναλιού.",
  "Only 4 screens fit this layout: the others were closed.":
      "Σε αυτή τη διάταξη χωράνε μόνο 4 οθόνες: οι υπόλοιπες έκλεισαν.",
  // V-Musik server: Second address (Media Hub sources).
  "Second address": "Δεύτερη διεύθυνση",
  "Used when the first address doesn't answer, like the box's Tailscale address away from home. The box adds it by itself when it can.": "Χρησιμοποιείται όταν η πρώτη διεύθυνση δεν απαντά, όπως η διεύθυνση Tailscale του box εκτός σπιτιού. Το box την προσθέτει μόνο του όταν μπορεί.",
  "That isn't a server address.": "Αυτή δεν είναι διεύθυνση διακομιστή.",
  "{tv} can't play music": "Το {tv} δεν μπορεί να παίξει μουσική",
  "Can't play music": "Δεν παίζει μουσική",
  "Update VesperTV on this TV": "Ενημερώστε το VesperTV σε αυτή την τηλεόραση",
  'Pick a profile on the TV first, then try again.':
      'Διαλέξτε πρώτα ένα προφίλ στην τηλεόραση και δοκιμάστε ξανά.',
  '{phone} wants to play something. Pick a profile first.':
      'Το {phone} θέλει να παίξει κάτι. Διαλέξτε πρώτα ένα προφίλ.',
  // Programme pictures from TMDB (2026-12-07).
  "Programme pictures from TMDB": "Εικόνες προγραμμάτων από το TMDB",
  "The preview box shows the programme's picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme's exact title.":
      "Το πλαίσιο προεπισκόπησης δείχνει την εικόνα του προγράμματος αντί για το λογότυπο του καναλιού όταν δεν παίζει τίποτα, όπως και οι εγγραφές στον διακομιστή Dispatcharr. Βρίσκονται με το κλειδί σας TMDB, από τον ακριβή τίτλο του προγράμματος.",
  'One row': 'Μία σειρά',
  'Playlists and Media Hub apart': 'Λίστες και Media Hub χωριστά',
  "Your playlists' movies and shows and the Media Hub's together in one row, or in two rows you can move or hide on their own. Just for this profile.":
      'Οι ταινίες και οι σειρές των λιστών σας και του Media Hub μαζί σε μία σειρά, ή σε δύο σειρές που μετακινείτε ή κρύβετε χωριστά. Μόνο για αυτό το προφίλ.',
  'Best match': 'Καλύτερη αντιστοιχία',
  'Newest first': 'Νεότερα πρώτα',
  'Oldest first': 'Παλαιότερα πρώτα',
  // V-Musik settings > App > Music only (2026-12-09).
  "Music only":
      "Μόνο μουσική",
  "VesperTV opens on V-Musik alone: no live TV, movies, shows or guide updates. Profiles, sync and the V-Musik server keep working.":
      "Το VesperTV ανοίγει μόνο στο V-Musik: χωρίς ζωντανή TV, ταινίες, σειρές ή ενημερώσεις οδηγού. Τα προφίλ, ο συγχρονισμός και ο διακομιστής V-Musik συνεχίζουν να λειτουργούν.",
  "Turn on Music only?":
      "Ενεργοποίηση του «Μόνο μουσική»;",
  "Turn off Music only?":
      "Απενεργοποίηση του «Μόνο μουσική»;",
  "VesperTV restarts to apply it. Music playing now stops.":
      "Το VesperTV κάνει επανεκκίνηση για να εφαρμοστεί. Η μουσική που παίζει τώρα σταματά.",
  "VesperTV settings":
      "Ρυθμίσεις VesperTV",
  "Profiles, sync, backups and updates":
      "Προφίλ, συγχρονισμός, αντίγραφα ασφαλείας και ενημερώσεις",
  // V-Musik server: keep running on Windows (2026-12-09).
  "V-Musik server: playing":
      "Διακομιστής V-Musik: αναπαραγωγή",
  "V-Musik server: on":
      "Διακομιστής V-Musik: ενεργός",
  "Quit":
      "Έξοδος",
  "On this PC":
      "Σε αυτόν τον υπολογιστή",
  "Keep running when VesperTV is closed":
      "Συνέχεια όταν το VesperTV κλείνει",
  "Closing VesperTV leaves it in the notification area (beside the clock), so iPhones and Apple TVs can still play. Quit it from that icon.":
      "Όταν κλείνετε το VesperTV, μένει στην περιοχή ειδοποιήσεων (δίπλα στο ρολόι), ώστε τα iPhone και τα Apple TV να συνεχίζουν να παίζουν. Τερματίστε το από εκείνο το εικονίδιο.",
  "Start with Windows":
      "Εκκίνηση με τα Windows",
  "VesperTV starts in the notification area when you sign in to Windows, without a window.":
      "Το VesperTV ξεκινά στην περιοχή ειδοποιήσεων όταν συνδέεστε στα Windows, χωρίς παράθυρο.",
  "While an iPhone or Apple TV plays, this PC doesn't go to sleep.":
      "Όσο ένα iPhone ή Apple TV παίζει, αυτός ο υπολογιστής δεν μπαίνει σε αναστολή.",
  "If Windows asks, allow VesperTV on private networks.":
      "Αν το ζητήσουν τα Windows, επιτρέψτε το VesperTV στα ιδιωτικά δίκτυα.",
  "Windows didn't allow it. Try again.":
      "Τα Windows δεν το επέτρεψαν. Δοκιμάστε ξανά.",
  // Remote assistance: the helper (Help someone).
  'Help someone': 'Βοήθησε κάποιον',
  'See their VesperTV and press its buttons for them': 'Δες το VesperTV του και πάτα τα κουμπιά του για εκείνον',
  'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.': 'Ανοίγει Ρυθμίσεις > Βοήθεια > Απομακρυσμένη βοήθεια και σου διαβάζει τον κωδικό. Μετά βλέπεις το VesperTV του και πατάς τα κουμπιά του με το τηλεχειριστήριο, το τηλέφωνο ή τον υπολογιστή σου.',
  'Enter the code shown on their screen': 'Βάλε τον κωδικό που φαίνεται στην οθόνη του',
  'They open Settings > Help > Remote assistance on their box and read you the code.': 'Ανοίγει Ρυθμίσεις > Βοήθεια > Απομακρυσμένη βοήθεια στη συσκευή του και σου διαβάζει τον κωδικό.',
  'Read this number to them:': 'Διάβασέ του αυτόν τον αριθμό:',
  'Waiting for them to press OK…': 'Περιμένουμε να πατήσει OK…',
  "That code isn't open. Check it with them, or ask them for a new one.": 'Αυτός ο κωδικός δεν είναι ανοιχτός. Έλεγξέ τον μαζί του ή ζήτα έναν νέο.',
  'They said no.': 'Είπε όχι.',
  'They ended remote assistance.': 'Τερμάτισε την απομακρυσμένη βοήθεια.',
  'Too many tries from this network. Try again later.': 'Πάρα πολλές προσπάθειες από αυτό το δίκτυο. Δοκίμασε αργότερα.',
  'Remote assistance is busy right now. Try again in a minute.': 'Η απομακρυσμένη βοήθεια είναι απασχολημένη. Δοκίμασε σε ένα λεπτό.',
  'Remote assistance timed out.': 'Η απομακρυσμένη βοήθεια έληξε.',
  'You left.': 'Αποχώρησες.',
  'The connection was lost.': 'Η σύνδεση χάθηκε.',
  'Waiting for their screen…': 'Περιμένουμε την οθόνη του…',
  'Your remote presses their buttons · Hold Back for options': 'Το τηλεχειριστήριό σου πατά τα κουμπιά του · Κράτα το Πίσω για επιλογές',
  'Helping {name}': 'Βοηθάς: {name}',
  'Playing: {name}': 'Παίζει: {name}',
  'Back to helping': 'Πίσω στη βοήθεια',
  'Type text': 'Πληκτρολόγηση κειμένου',
  'Send their log': 'Στείλε το αρχείο καταγραφής του',
  'Reload their channel': 'Φόρτωσε ξανά το κανάλι του',
  'Their log was sent: {code}': 'Το αρχείο καταγραφής του στάλθηκε: {code}',
  "Their log couldn't be sent.": 'Το αρχείο καταγραφής του δεν στάλθηκε.',
  'Their channel is reloading.': 'Το κανάλι του φορτώνει ξανά.',
  "Their channel couldn't be reloaded.": 'Το κανάλι του δεν φορτώθηκε ξανά.',
  'Sending their log…': 'Αποστολή του αρχείου καταγραφής του…',
  'Reloading their channel…': 'Φόρτωση ξανά του καναλιού του…',
  'It goes into the field they have selected.': 'Μπαίνει στο πεδίο που έχει επιλέξει.',
  'Left': 'Αριστερά',
  'Right': 'Δεξιά',
  'Send': 'Αποστολή',
  // Remote assistance: Mom's side (Settings > Help > Remote assistance).
  "The helper left.": "Ο βοηθός έφυγε.",
  "You said no. Nobody was connected.": "Είπες όχι. Κανείς δεν ήταν συνδεδεμένος.",
  "Nobody used the code in time.": "Κανείς δεν χρησιμοποίησε τον κωδικό εγκαίρως.",
  "Too many codes asked from here. Try again later.": "Ζητήθηκαν πάρα πολλοί κωδικοί από εδώ. Δοκίμασε αργότερα.",
  "Remote assistance is busy. Try again in a minute.": "Η απομακρυσμένη βοήθεια είναι απασχολημένη. Δοκίμασε σε ένα λεπτό.",
  "The connection was lost. Check the internet connection.": "Η σύνδεση χάθηκε. Έλεγξε τη σύνδεση στο διαδίκτυο.",
  "Remote assistance stopped when VesperTV was closed.": "Η απομακρυσμένη βοήθεια σταμάτησε όταν έκλεισε το VesperTV.",
  "Remote assistance stopped.": "Η απομακρυσμένη βοήθεια σταμάτησε.",
  "Getting a code...": "Λήψη κωδικού...",
  "Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.": "Δώσε αυτόν τον κωδικό στο άτομο που σε βοηθά. Ανοίγει VesperTV > Ρυθμίσεις > Βοήθεια > Απομακρυσμένη βοήθεια > Βοήθησε κάποιον, ή pair.vespertv.app/help σε τηλέφωνο ή υπολογιστή.",
  "Waiting for them to type it...": "Αναμονή να τον πληκτρολογήσει...",
  "Someone": "Κάποιος",
  "Let {name} help you?": "Να σε βοηθήσει: {name};",
  "They will see VesperTV's screen and press its buttons until you stop it. Only say yes if they read you this number:": "Θα δει την οθόνη του VesperTV και θα πατά τα κουμπιά του μέχρι να το σταματήσεις. Πες ναι μόνο αν σου διαβάσει αυτόν τον αριθμό:",
  "Yes, let them help": "Ναι, να βοηθήσει",
  "{name} is helping you": "Σε βοηθά: {name}",
  "They see VesperTV's screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.": "Βλέπει την οθόνη του VesperTV και μπορεί να πατά τα κουμπιά του. Μπορείς να συνεχίσεις να χρησιμοποιείς και το τηλεχειριστήριο. Για να το σταματήσεις: πάτα Διακοπή εδώ ή κράτα πατημένο το Πίσω για 3 δευτερόλεπτα οπουδήποτε.",
  "Get a new code": "Νέος κωδικός",
  "Remote assistance": "Απομακρυσμένη βοήθεια",
  "Let someone you trust help from their phone or TV": "Άσε κάποιον που εμπιστεύεσαι να βοηθήσει από το τηλέφωνο ή την τηλεόρασή του",
  "Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.": "Το «Πάρε βοήθεια» δείχνει έναν κωδικό. Το άτομο που σε βοηθά τον πληκτρολογεί στο VesperTV (Ρυθμίσεις > Βοήθεια > Απομακρυσμένη βοήθεια > Βοήθησε κάποιον) ή στο pair.vespertv.app/help, και βλέπει αυτή την οθόνη και πατά τα κουμπιά της. Λες πρώτα ναι και μπορείς να το σταματήσεις οποιαδήποτε στιγμή. Το «Βοήθησε κάποιον» είναι το αντίστροφο: βλέπεις το VesperTV του και πατάς τα κουμπιά του.",
  "{name} is helping you · Hold Back to stop": "Σε βοηθά: {name} · Κράτα πατημένο το Πίσω για διακοπή",
  "{name} is helping you · Stop it in Settings > Help": "Σε βοηθά: {name} · Διακοπή από Ρυθμίσεις > Βοήθεια",
  // Settings > Appearance > Look > OLED black (2026-12-09).
  "OLED black": "Μαύρο OLED",
  "A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.":
      "Καθαρό μαύρο φόντο, χωρίς πλαίσια πίσω από τις γραμμές: μόνο το εικονίδιο και το κείμενο, μέχρι το τηλεχειριστήριο να βρεθεί σε μια γραμμή. Μόνο για αυτό το προφίλ.",
  // Sports Trak: open on All leagues instead of the favourite league.
  "Open on my favourite league": "Άνοιγμα στο αγαπημένο μου πρωτάθλημα",
  "Off: Sports Trak opens on All leagues. Your favourite league keeps its star.":
      "Απενεργοποιημένο: το Sports Trak ανοίγει στα Όλα τα πρωταθλήματα. Το αγαπημένο σας πρωτάθλημα κρατά το αστέρι του.",
  // Continue Watching: hold OK > Details (the title's page).
  "Details": "Λεπτομέρειες",
  "An AI app wants to mark {title} as watched.":
      "Μια εφαρμογή AI θέλει να σημειώσει το {title} ως παρακολουθημένο.",
  "An AI app wants to mark {title} as unwatched.":
      "Μια εφαρμογή AI θέλει να σημειώσει το {title} ως μη παρακολουθημένο.",
  // Playlist Manager: the pane's tabs.
  "Overview": "Επισκόπηση",
  "Updates": "Ενημερώσεις",
  "Connection": "Σύνδεση",
  "Login": "Λογαριασμός",
  'This list has no movies or TV shows. They come with an Xtream Codes login (server, username and password).':
      "Αυτή η λίστα δεν έχει ταινίες ή σειρές. Έρχονται με σύνδεση Xtream Codes (διακομιστής, όνομα χρήστη και κωδικός).",
  'The link did not give a playlist: a web page or an empty list came back. Try again later.':
      "Ο σύνδεσμος δεν έδωσε λίστα: επέστρεψε ιστοσελίδα ή κενή λίστα. Δοκιμάστε ξανά αργότερα.",
  'Last update refused ({date}): the link gave {n} entries, the saved list has {m}. Update Content applies the new list anyway.':
      "Η τελευταία ενημέρωση απορρίφθηκε ({date}): ο σύνδεσμος έδωσε {n} εγγραφές, η αποθηκευμένη λίστα έχει {m}. Η Ενημέρωση περιεχομένου εφαρμόζει πάντως τη νέα λίστα.",
  'Last update refused ({date}): the link did not give a playlist (a web page or an empty list). The saved list stays.':
      "Η τελευταία ενημέρωση απορρίφθηκε ({date}): ο σύνδεσμος δεν έδωσε λίστα (μια ιστοσελίδα ή μια κενή λίστα). Η αποθηκευμένη λίστα μένει.",
  "By league": "Ανά λίγκα",
  'Album art':
      "Εξώφυλλο του άλμπουμ",
  // VesperTV's own on-screen keyboard (TvTextFieldGate).
  "On-screen keyboard":
      "Πληκτρολόγιο οθόνης",
  "The keyboard that comes up when you press OK on a text field. VesperTV's keyboard: for a TV whose own keyboard doesn't move with the remote. This device only.":
      "Το πληκτρολόγιο που ανοίγει όταν πατάτε OK σε ένα πεδίο κειμένου. Πληκτρολόγιο του VesperTV: για τηλεόραση της οποίας το πληκτρολόγιο δεν κινείται με το τηλεχειριστήριο. Μόνο αυτή η συσκευή.",
  "The keyboard that comes up when you click a text field. Apple's full-screen keyboard is the default. VesperTV's keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone's keyboard notification. This device only.":
      "Το πληκτρολόγιο που εμφανίζεται όταν πατάτε σε ένα πεδίο κειμένου. Προεπιλογή είναι το πληκτρολόγιο πλήρους οθόνης της Apple. Το πληκτρολόγιο του VesperTV γράφει με το τηλεχειριστήριο πάνω από τη σελίδα, χωρίς υπαγόρευση (Siri) ούτε πληκτρολόγηση από την ειδοποίηση πληκτρολογίου του iPhone σας. Μόνο αυτή η συσκευή.",
  "TV keyboard":
      "Πληκτρολόγιο τηλεόρασης",
  "VesperTV's keyboard":
      "Πληκτρολόγιο του VesperTV",
  "Letters, numbers and symbols; no voice typing":
      "Γράμματα, αριθμοί και σύμβολα· χωρίς φωνητική πληκτρολόγηση",
  "The TV's keyboard isn't taking the remote.":
      "Το πληκτρολόγιο της τηλεόρασης δεν ανταποκρίνεται στο τηλεχειριστήριο.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.":
      "Το πληκτρολόγιο του VesperTV γράφει με το τηλεχειριστήριο: γράμματα, αριθμούς και σύμβολα. Μπορείτε να το αλλάξετε στις Ρυθμίσεις > Για προχωρημένους > Διορθώσεις συσκευής.",
  "Use VesperTV's keyboard":
      "Χρήση πληκτρολογίου VesperTV",
  "Keep the TV keyboard":
      "Διατήρηση πληκτρολογίου τηλεόρασης",
  "OK types · hold OK: capital · Back closes":
      "OK γράφει · κρατήστε OK: κεφαλαίο · Πίσω κλείνει",
  "Go":
      "Μετάβαση",
  // Remote assistance: one row with a menu (Settings > Help).
  "Get help, or help someone from your phone or TV": "Πάρε βοήθεια ή βοήθησε κάποιον από το τηλέφωνο ή την τηλεόρασή σου",
  "Get help": "Πάρε βοήθεια",
  "Shows a code for someone you trust to type in": "Δείχνει έναν κωδικό που πληκτρολογεί κάποιος που εμπιστεύεσαι",
  "Keep playing on Home and Sports Trak":
      "Συνέχεια αναπαραγωγής στην Αρχική και στο Sports Trak",
  "A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.":
      "Ένα ζωντανό κανάλι που παίζει στον οδηγό συνεχίζει να παίζει όταν ανοίγετε την Αρχική (στο μίνι πρόγραμμα αναπαραγωγής της) ή το {tab}. Απενεργοποιημένο: σταματά όταν φεύγετε από τον οδηγό και παίζει ξανά όταν επιστρέφετε σε αυτόν. Μόνο για αυτό το προφίλ.",
  "Keep playing after leaving V-Musik":
      "Συνέχεια αναπαραγωγής μετά την έξοδο από το V-Musik",
  "Off: the music pauses when you go back from V-Musik.":
      "Απενεργοποιημένο: η μουσική μπαίνει σε παύση όταν βγαίνετε από το V-Musik.",
  // Movies / TV Shows: History group, Remove from watch history.
  "History in Movies and TV Shows":
      "Ιστορικό σε Ταινίες και Σειρές",
  "A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.":
      "Μια ομάδα Ιστορικό σε Ταινίες και Σειρές: οι τίτλοι που παρακολουθήσατε, πρώτα οι πιο πρόσφατοι. Κάθε προφίλ έχει το δικό του.",
  "Hide History in Movies and TV Shows":
      "Απόκρυψη του Ιστορικού σε Ταινίες και Σειρές",
  "Remove from watch history":
      "Αφαίρεση από το ιστορικό παρακολούθησης",
  "Removes this tab's titles from History and Continue Watching. Where you stopped in each is kept.":
      "Αφαιρεί τους τίτλους αυτής της καρτέλας από το Ιστορικό και τη Συνέχεια παρακολούθησης. Το σημείο όπου σταματήσατε σε καθέναν διατηρείται.",
  "Reminder position":
      "Θέση της υπενθύμισης",
  "Bottom middle":
      "Κάτω στο κέντρο",
  "Where the resume reminder sits on the screen.":
      "Πού εμφανίζεται στην οθόνη η υπενθύμιση συνέχισης.",
  // Setup walkthrough (2026-12-11).
  'If asked, allow VesperTV to find devices on your network.':
      'Αν σας ζητηθεί, επιτρέψτε στο VesperTV να βρίσκει συσκευές στο δίκτυό σας.',
  'Yes, walk me through it': "Ναι, καθοδηγήστε με",
  'No, I know my way': "Όχι, τα βγάζω πέρα",
  'First time on VesperTV?': "Πρώτη φορά στο VesperTV;",
  'A short walkthrough helps you add your playlist, tidy it up and set up the app the way you like. Every part can be skipped.':
      "Ένας σύντομος οδηγός σας βοηθά να προσθέσετε τη λίστα σας, να την τακτοποιήσετε και να ρυθμίσετε την εφαρμογή όπως θέλετε. Κάθε βήμα μπορεί να παραλειφθεί.",
  'Back: return to the setup walkthrough':
      "Πίσω: επιστροφή στον οδηγό ρύθμισης",
  'Welcome': "Καλώς ήρθατε",
  'Groups': "Ομάδες",
  'TV guide': "Οδηγός TV",
  'Devices': "Συσκευές",
  'All set': "Όλα έτοιμα",
  'Leave the walkthrough?': "Έξοδος από τον οδηγό;",
  'You can run it again any time: Settings > Help > Setup walkthrough.':
      "Μπορείτε να τον ξανατρέξετε όποτε θέλετε: Ρυθμίσεις > Βοήθεια > Οδηγός ρύθμισης.",
  'Everything you set here is in Settings, to change any time.':
      "Ό,τι ρυθμίσετε εδώ βρίσκεται στις Ρυθμίσεις, για να το αλλάξετε όποτε θέλετε.",
  'Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).':
      "Όλα τα μενού παρατεταμένου πατήματος και οι συντομεύσεις του τηλεχειριστηρίου: Ρυθμίσεις > Βοήθεια > Συμβουλές τηλεχειριστηρίου (ένας κωδικός για να ανοίξετε στο κινητό σας).",
  'Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.':
      "Ρωτήστε τη Vesper: πείτε ή γράψτε τι θέλετε, όπως «παίξε τον αγώνα χόκεϊ» ή «μεγάλωσε το κείμενο». Η Vesper AI βρίσκεται μαζί με τις καρτέλες.",
  'Run this again: Settings > Help > Setup walkthrough.':
      "Για να το ξανακάνετε: Ρυθμίσεις > Βοήθεια > Οδηγός ρύθμισης.",
  "You're all set": "Όλα έτοιμα",
  'Enjoy VesperTV.': "Καλή θέαση με το VesperTV.",
  'Tidy up your groups': "Τακτοποιήστε τις ομάδες σας",
  'Most providers send hundreds of groups: countries, languages, sports, adult. Group Management hides the ones you never watch, so the guide is shorter, easier to browse and faster on small boxes. Nothing is deleted: you can show them again any time.\n\nA small playlist with a few groups? You can skip this.':
      "Οι περισσότεροι πάροχοι στέλνουν εκατοντάδες ομάδες: χώρες, γλώσσες, αθλήματα, ενηλίκων. Η Διαχείριση ομάδων κρύβει όσες δεν βλέπετε ποτέ, ώστε ο οδηγός να είναι πιο σύντομος, πιο εύκολος στην περιήγηση και πιο γρήγορος σε μικρά box. Τίποτα δεν διαγράφεται: μπορείτε να τις εμφανίσετε ξανά όποτε θέλετε.\n\nΜικρή λίστα με λίγες ομάδες; Μπορείτε να το παραλείψετε.",
  'Open Group Management': "Άνοιγμα Διαχείρισης ομάδων",
  'Skip this part': "Παράλειψη αυτού του βήματος",
  'Want to use your phone? Go all the way right on the top bar and pick Use your phone. Done when you are finished.':
      "Θέλετε να χρησιμοποιήσετε το κινητό σας; Πηγαίνετε τέρμα δεξιά στην επάνω γραμμή και επιλέξτε Χρήση του κινητού σας. Τέλος όταν ολοκληρώσετε.",
  'Untick the groups you never watch, then Done.':
      "Αποεπιλέξτε τις ομάδες που δεν βλέπετε ποτέ και μετά πατήστε Τέλος.",
  'Hide the groups you never watch. Later: Settings > Playlist Manager > your playlist > Group Management.':
      "Κρύψτε τις ομάδες που δεν βλέπετε ποτέ. Αργότερα: Ρυθμίσεις > Διαχείριση λιστών > η λίστα σας > Διαχείριση ομάδων.",
  'Where do you want the tabs?': "Πού θέλετε τις καρτέλες;",
  'Live TV, Movies, TV Shows and the other tabs: in a column on the left, or in a pill along the top. The pill can also slide away while you browse (Up brings it back).':
      "Ζωντανή TV, Ταινίες, Σειρές και οι υπόλοιπες καρτέλες: σε στήλη αριστερά ή σε κάψουλα στο πάνω μέρος. Η κάψουλα μπορεί επίσης να εξαφανίζεται όσο περιηγείστε (το Πάνω τη φέρνει πίσω).",
  'How big should things be?': "Πόσο μεγάλα να είναι τα στοιχεία;",
  'Compact fits more on screen. Large has bigger text and rows, easier to read from the couch.':
      "Το Συμπαγές χωράει περισσότερα στην οθόνη. Το Μεγάλο έχει μεγαλύτερο κείμενο και γραμμές, πιο εύκολα στην ανάγνωση από τον καναπέ.",
  'Pick a colour': "Διαλέξτε χρώμα",
  'News': "Τα νέα",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File. From phone lets you type it all on your phone.':
      "Διαλέξτε τι σας έδωσε ο πάροχός σας: Xtream Codes (διακομιστής, όνομα χρήστη, κωδικός), μια M3U URL ή ένα Αρχείο. Το Από το κινητό σας επιτρέπει να τα πληκτρολογήσετε όλα στο κινητό.",
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File.':
      "Διαλέξτε τι σας έδωσε ο πάροχός σας: Xtream Codes (διακομιστής, όνομα χρήστη, κωδικός), μια M3U URL ή ένα Αρχείο.",
  'Add your playlist': "Προσθέστε τη λίστα σας",
  'A playlist is what your TV provider gave you: an Xtream login (server, username and password), an M3U link, or a file. VesperTV comes with no channels of its own: everything you watch comes from your playlist.':
      "Λίστα είναι αυτό που σας έδωσε ο πάροχος τηλεόρασής σας: μια σύνδεση Xtream (διακομιστής, όνομα χρήστη και κωδικός), ένας σύνδεσμος M3U ή ένα αρχείο. Το VesperTV δεν έχει δικά του κανάλια: ό,τι βλέπετε προέρχεται από τη λίστα σας.",
  'Add another playlist': "Προσθήκη άλλης λίστας",
  'Add a playlist': "Προσθήκη λίστας",
  'You already have 1 playlist.': "Έχετε ήδη 1 λίστα.",
  'You already have {n} playlists.': "Έχετε ήδη {n} λίστες.",
  'No playlist was added. Try again, or skip this part and add one later in Settings > Playlist Manager.':
      "Δεν προστέθηκε λίστα. Δοκιμάστε ξανά ή παραλείψτε αυτό το βήμα και προσθέστε μία αργότερα στις Ρυθμίσεις > Διαχείριση λιστών.",
  "I'll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before.":
      "Θα σας καθοδηγήσω να προσθέσετε τη λίστα σας, να τη ρυθμίσετε και να στήσετε την εφαρμογή. Κάθε βήμα μπορεί να παραλειφθεί και το Πίσω επιστρέφει στην προηγούμενη σελίδα.",
  "Let's start": "Ξεκινάμε",
  'Not now': "Όχι τώρα",
  'Setup walkthrough': "Οδηγός ρύθμισης",
  'Playlist, groups, the look and more, step by step':
      "Λίστα, ομάδες, εμφάνιση και άλλα, βήμα προς βήμα",
  // First-setup walkthrough: profile, home and Sports Trak pages.
  "A kids profile only shows the groups you allow, and its settings ask for your PIN.":
      "Ένα παιδικό προφίλ δείχνει μόνο τις ομάδες που επιτρέπετε και οι ρυθμίσεις του ζητούν το PIN σας.",
  "Add a kids profile":
      "Προσθήκη παιδικού προφίλ",
  "Add a team, then hold OK on a team in the standings to follow it. Back when you are done.":
      "Προσθέστε μια ομάδα και κρατήστε πατημένο το OK σε μια ομάδα της βαθμολογίας για να την ακολουθήσετε. Πίσω όταν τελειώσετε.",
  "Add another kids profile":
      "Προσθήκη άλλου παιδικού προφίλ",
  "Add another profile":
      "Προσθήκη άλλου προφίλ",
  "Add leagues from the bank. OK shows or hides one of yours; hold OK to make it your favourite or send it back. Back when you are done.":
      "Προσθέστε πρωταθλήματα από την τράπεζα. Το OK εμφανίζει ή κρύβει ένα δικό σας· κρατήστε πατημένο το OK για να το κάνετε αγαπημένο ή να το επιστρέψετε. Πίσω όταν τελειώσετε.",
  "Choose a wallpaper":
      "Επιλογή ταπετσαρίας",
  "Choose leagues":
      "Επιλογή πρωταθλημάτων",
  "Choose my teams":
      "Επιλογή των ομάδων μου",
  "Choose rows":
      "Επιλογή σειρών",
  "Choose what you see when VesperTV opens.":
      "Επιλέξτε τι βλέπετε όταν ανοίγει το VesperTV.",
  "Edit my profile":
      "Επεξεργασία του προφίλ μου",
  "Follow your teams to see their next games and scores first, and get a reminder when they play.":
      "Ακολουθήστε τις ομάδες σας για να βλέπετε πρώτα τα επόμενα παιχνίδια και τα σκορ τους και να λαμβάνετε υπενθύμιση όταν παίζουν.",
  "Give your profile a name and a picture. Each profile keeps its own favourites, history and settings.":
      "Δώστε στο προφίλ σας ένα όνομα και μια εικόνα. Κάθε προφίλ κρατά τα δικά του αγαπημένα, το ιστορικό και τις ρυθμίσεις του.",
  "Give yourself a name and a picture, and choose what VesperTV shows first when it opens.":
      "Δώστε στον εαυτό σας ένα όνομα και μια εικόνα και επιλέξτε τι δείχνει πρώτο το VesperTV όταν ανοίγει.",
  "Home shows rows: your recent channels, favourites, movies and more. Choose the ones you want to see.":
      "Η Αρχική δείχνει σειρές: τα πρόσφατα κανάλια, τα αγαπημένα, ταινίες και άλλα. Επιλέξτε αυτές που θέλετε να βλέπετε.",
  "How VesperTV starts":
      "Πώς ξεκινά το VesperTV",
  "Is there a child watching?":
      "Βλέπει και κάποιο παιδί;",
  "Live scores, schedules and standings for the leagues you follow, with the channel showing each game. Choose the leagues you want to see.":
      "Ζωντανά σκορ, προγράμματα και βαθμολογίες για τα πρωταθλήματα που ακολουθείτε, με το κανάλι που δείχνει κάθε παιχνίδι. Επιλέξτε τα πρωταθλήματα που θέλετε να βλέπετε.",
  "Name the kids profile and pick a colour, then create it. Back when you are done.":
      "Δώστε όνομα στο παιδικό προφίλ, επιλέξτε χρώμα και δημιουργήστε το. Πίσω όταν τελειώσετε.",
  "Name the new profile and create it. Back when you are done.":
      "Δώστε όνομα στο νέο προφίλ και δημιουργήστε το. Πίσω όταν τελειώσετε.",
  "Open Sports Trak on":
      "Άνοιγμα του Sports Trak σε",
  "Open VesperTV on":
      "Άνοιγμα του VesperTV σε",
  "Pick a picture, or send one from your phone. Back when you are done.":
      "Επιλέξτε μια εικόνα ή στείλτε μία από το τηλέφωνό σας. Πίσω όταν τελειώσετε.",
  "Put a picture of your own behind Home. You can send it from your phone. This is optional.":
      "Βάλτε μια δική σας εικόνα πίσω από την Αρχική. Μπορείτε να τη στείλετε από το τηλέφωνό σας. Είναι προαιρετικό.",
  "Set up a profile and a home screen?":
      "Να ρυθμίσουμε ένα προφίλ και μια αρχική οθόνη;",
  "Set up my profile":
      "Ρύθμιση του προφίλ μου",
  "Skip it":
      "Παράλειψη",
  "Skip the profile setup?":
      "Παράλειψη της ρύθμισης προφίλ;",
  "Start on all your leagues, or on one favourite league. You can change this any time in Settings.":
      "Ξεκινήστε από όλα τα πρωταθλήματά σας ή από ένα αγαπημένο. Μπορείτε να το αλλάξετε οποτεδήποτε στις Ρυθμίσεις.",
  "Switch off the rows you do not want. Back when you are done.":
      "Απενεργοποιήστε τις σειρές που δεν θέλετε. Πίσω όταν τελειώσετε.",
  "Type your name and save it, then pick a picture: send one from your phone or choose a photo. Back when you are done.":
      "Πληκτρολογήστε το όνομά σας και αποθηκεύστε το, μετά επιλέξτε μια εικόνα: στείλτε μία από το τηλέφωνό σας ή επιλέξτε μια φωτογραφία. Πίσω όταν τελειώσετε.",
  "You can do this later in Settings > Profiles.":
      "Μπορείτε να το κάνετε αργότερα στις Ρυθμίσεις > Προφίλ.",
  "Your profile":
      "Το προφίλ σας",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Start a sync here, or join one with its link code. Press Back to go on.":
      "Ξεκινήστε εδώ έναν συγχρονισμό ή συμμετάσχετε σε έναν με τον κωδικό σύνδεσής του. Πατήστε Πίσω για να συνεχίσετε.",
  "VesperTV on another device too?":
      "VesperTV και σε άλλη συσκευή;",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Link one later with its code in Settings > Backup & devices > Sync.":
      "Ο συγχρονισμός κρατά ίδιες τις λίστες, τα αγαπημένα, τις ρυθμίσεις και το σημείο που σταματήσατε σε κάθε συνδεδεμένη συσκευή. Συνδέστε μια αργότερα με τον κωδικό της στο Ρυθμίσεις > Αντίγραφα και συσκευές > Συγχρονισμός.",
  "Set up Sync":
      "Ρύθμιση συγχρονισμού",
  "Skip devices":
      "Παράλειψη συσκευών",
  "Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.":
      "Αναπαραγωγή στην τηλεόραση: κρατήστε πατημένο ένα κανάλι, μια ταινία ή ένα επεισόδιο σε αυτό το τηλέφωνο και επιλέξτε Αναπαραγωγή στην τηλεόραση για να ξεκινήσει σε τηλεόραση με VesperTV.",
  "Your remote":
      "Το τηλεχειριστήριό σας",
  "A few things that make the remote nicer. All of them are optional and stay in Settings.":
      "Μερικά πράγματα που κάνουν το τηλεχειριστήριο πιο βολικό. Όλα είναι προαιρετικά και μένουν στις Ρυθμίσεις.",
  "Scan the code with your phone for every remote move. Press Back to go on.":
      "Σαρώστε τον κωδικό με το τηλέφωνό σας για να δείτε όλες τις κινήσεις του τηλεχειριστηρίου. Πατήστε Πίσω για να συνεχίσετε.",
  "Give a spare button on your remote a job. Press Back to go on.":
      "Δώστε λειτουργία σε ένα ελεύθερο κουμπί του τηλεχειριστηρίου. Πατήστε Πίσω για να συνεχίσετε.",
  "How full the guide is shows here once your channels load.":
      "Πόσο πλήρης είναι ο οδηγός θα εμφανιστεί εδώ μόλις φορτωθούν τα κανάλια σας.",
  "{n} of {m} channels have a guide.":
      "{n} από {m} κανάλια έχουν οδηγό.",
  "Your playlist's own guide loads by itself and updates on its own. It shows what is on now and next on each channel.":
      "Ο οδηγός της λίστας σας φορτώνεται και ενημερώνεται μόνος του. Δείχνει τι παίζει τώρα και μετά σε κάθε κανάλι.",
  "Skip TV guide":
      "Παράλειψη οδηγού TV",
  "Tick the countries you want, pick Add, then press Back to go on.":
      "Επιλέξτε τις χώρες που θέλετε, πατήστε Προσθήκη και μετά Πίσω για να συνεχίσετε.",
  "Only {p} % of your channels have a guide. Free guides by country can fill many of the others: the countries your groups name are ticked already.":
      "Μόνο το {p} % των καναλιών σας έχει οδηγό. Οι δωρεάν οδηγοί ανά χώρα μπορούν να συμπληρώσουν πολλά ακόμη: οι χώρες που αναφέρουν οι ομάδες σας είναι ήδη επιλεγμένες.",
  "Add free guides":
      "Προσθήκη δωρεάν οδηγών",
  "Guide updates":
      "Ενημερώσεις οδηγού",
  "How often the guide downloads again. Every 12 hours suits most playlists; a slow box is happier with fewer updates.":
      "Κάθε πότε κατεβαίνει ξανά ο οδηγός. Ανά 12 ώρες ταιριάζει στις περισσότερες λίστες· ένα αργό box προτιμά λιγότερες ενημερώσεις.",
  "The guide and your playlists stay fresh overnight, ready when you open the app.":
      "Ο οδηγός και οι λίστες σας ανανεώνονται τη νύχτα, έτοιμα όταν ανοίξετε την εφαρμογή.",
  "Your own media server: Jellyfin, Emby, Plex or Silo.":
      "Ο δικός σας διακομιστής πολυμέσων: Jellyfin, Emby, Plex ή Silo.",
  "A V-Musik server: an Android box or computer with VesperTV shares its V-Musik. Add its address like a Jellyfin server.":
      "Ένας διακομιστής V-Musik: ένα box Android ή υπολογιστής με VesperTV μοιράζεται το V-Musik του. Προσθέστε τη διεύθυνσή του όπως έναν διακομιστή Jellyfin.",
  "Trakt or Simkl: your watch list and what you watched, as rows.":
      "Trakt ή Simkl: η λίστα παρακολούθησης και ό,τι έχετε δει, σε σειρές.",
  "Media Hub plays films and shows from sources you add yourself. VesperTV comes with no content of its own. You can add them now or later in Settings > Media Hub sources.":
      "Το Media Hub παίζει ταινίες και σειρές από πηγές που προσθέτετε εσείς. Το VesperTV δεν έχει δικό του περιεχόμενο. Μπορείτε να τις προσθέσετε τώρα ή αργότερα στο Ρυθμίσεις > Πηγές Media Hub.",
  "Skip Media Hub":
      "Παράλειψη Media Hub",
  "Add a source, then press Back to go on.":
      "Προσθέστε μια πηγή και μετά πατήστε Πίσω για να συνεχίσετε.",
  "When you are done here, press Back to go on.":
      "Όταν τελειώσετε εδώ, πατήστε Πίσω για να συνεχίσετε.",
  "Skip V-Musik":
      "Παράλειψη V-Musik",
  "A longer swipe moves the selection: a light touch does nothing.":
      "Χρειάζεται μεγαλύτερο σύρσιμο για να μετακινηθεί η επιλογή: ένα ελαφρύ άγγιγμα δεν κάνει τίποτα.",
  "Right for most people. VesperTV starts on this one.":
      "Ταιριάζει στους περισσότερους. Το VesperTV ξεκινά με αυτή τη ρύθμιση.",
  "The lightest touch moves the selection.":
      "Το πιο ελαφρύ άγγιγμα μετακινεί την επιλογή.",
  "Try a swipe after picking: it changes at once.":
      "Δοκιμάστε ένα σύρσιμο μετά την επιλογή: αλλάζει αμέσως.",
  // Walkthrough: Basic or Advanced (2026-12-12).
  "How do you want to use VesperTV?":
      "Πώς θέλετε να χρησιμοποιείτε το VesperTV;",
  "Keep it simple, or have everything VesperTV can do. Both play your playlists the same way.":
      "Κρατήστε το απλό ή έχετε όλα όσα μπορεί να κάνει το VesperTV. Και τα δύο παίζουν τις λίστες σας με τον ίδιο τρόπο.",
  "Basic":
      "Βασικό",
  "Your typical basic IPTV player":
      "Το κλασικό βασικό πρόγραμμα αναπαραγωγής IPTV",
  "The Universal Media Player":
      "Το καθολικό πρόγραμμα αναπαραγωγής πολυμέσων",
  "Live TV with the classic compact guide":
      "Ζωντανή TV με τον κλασικό συμπαγή οδηγό",
  "Groups that fold away":
      "Ομάδες που διπλώνουν",
  "Movies and TV Shows from your playlist":
      "Ταινίες και σειρές από τη λίστα σας",
  "A plain look, without Refined finish":
      "Λιτή εμφάνιση, χωρίς Εκλεπτυσμένο φινίρισμα",
  "No Home, profiles, {sports}, Media Hub or V-Musik":
      "Χωρίς Αρχική, προφίλ, {sports}, Media Hub ή V-Musik",
  "No Home, profiles, {sports} or Media Hub":
      "Χωρίς Αρχική, προφίλ, {sports} ή Media Hub",
  "Home with your own rows and profiles":
      "Αρχική με τις δικές σας σειρές και προφίλ",
  "{sports}: live scores and the channel for each game":
      "{sports}: ζωντανά σκορ και το κανάλι κάθε αγώνα",
  "The Media Hub: your own media servers and sources":
      "Το Media Hub: οι δικοί σας διακομιστές πολυμέσων και πηγές",
  "Multiview: several channels at once":
      "Multiview: πολλά κανάλια μαζί",
  "V-Musik: your music, in its own tab":
      "V-Musik: η μουσική σας, στη δική της καρτέλα",
  "You can switch any time in {place}.":
      "Μπορείτε να το αλλάξετε όποτε θέλετε στο {place}.",
  // Playback > Live TV (HVACMike, 2026-12-12).
  "Free the connection when you leave":
      "Αποδέσμευση της σύνδεσης όταν φεύγετε",
  "With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.":
      "Με ένα ζωντανό κανάλι, το VesperTV αποδεσμεύει τη σύνδεσή του με τον πάροχό σας 2 λεπτά αφού βγείτε από την εφαρμογή με το κουμπί Αρχικής, ώστε μια άλλη τηλεόραση ή εφαρμογή να μπορεί να χρησιμοποιήσει τον λογαριασμό σας. Όταν επιστρέψετε, το κανάλι παίζει ξανά ζωντανά, λίγο πιο αργά από ό,τι συνήθως.",
  "With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.":
      "Όταν παίζει ζωντανό κανάλι, το VesperTV αφήνει τη σύνδεσή του με τον πάροχό σας μόλις βγείτε από την εφαρμογή (το κουμπί TV, άλλη εφαρμογή, η προφύλαξη οθόνης), ώστε άλλη τηλεόραση ή εφαρμογή να μπορεί να χρησιμοποιήσει τον λογαριασμό σας. Όταν επιστρέψετε, το κανάλι παίζει ξανά ζωντανά.",
  // Apple parity: on-screen updates, network recordings on Home (2026-12-12).
  "Update while VesperTV is not in use":
      "Ενημέρωση όταν το VesperTV δεν χρησιμοποιείται",
  "While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.":
      "Όταν το VesperTV μένει στην οθόνη χωρίς να το χρησιμοποιεί κανείς, ο οδηγός και οι λίστες σας ενημερώνονται με το συνηθισμένο πρόγραμμα, έτοιμα για όταν επιστρέψετε. Ποτέ ενώ κάτι παίζει, εγγράφεται ή παίζει το V-Musik, ούτε για 30 λεπτά μετά το τηλεχειριστήριο.",
  "The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.":
      "Οι πιο πρόσφατες εγγραφές του φακέλου δικτύου σας, σε μια σειρά στην Αρχική. Το OK παίζει μία. Μόνο για αυτό το προφίλ.",
  // Posters > Make it your own (2026-12-12).
  "Posters":
      "Αφίσες",
  "Vertical":
      "Κάθετες",
  "Wide (16:9)":
      "Φαρδιές (16:9)",
  "Make it your own…":
      "Προσαρμόστε το…",
  "Card size, rounded corners, spacing and titles":
      "Μέγεθος καρτών, στρογγυλεμένες γωνίες, απόσταση και τίτλοι",
  "How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.":
      "Πώς εμφανίζονται ταινίες και σειρές σε σειρές και πλέγματα. Φαρδιές: μεγαλύτερες κάρτες 16:9 με την εικόνα φόντου· ένας τίτλος χωρίς αυτήν δείχνει την αφίσα του μέχρι να τη στείλει ο πάροχος. Μόνο για αυτό το προφίλ.",
  "Card size":
      "Μέγεθος καρτών",
  "Rounded corners":
      "Στρογγυλεμένες γωνίες",
  "Card width":
      "Πλάτος καρτών",
  "Card height":
      "Ύψος καρτών",
  "Card spacing":
      "Απόσταση καρτών",
  "Show titles":
      "Εμφάνιση τίτλων",
  "Reset to default":
      "Επαναφορά προεπιλογών",
  "Apply":
      "Εφαρμογή",
  "Discard":
      "Απόρριψη",
  "Apply your changes?":
      "Εφαρμογή των αλλαγών;",
  "Title {n}":
      "Τίτλος {n}",
  "{count} per row · {gap} px between cards":
      "{count} ανά σειρά · {gap} px ανάμεσα στις κάρτες",
  "Square":
      "Τετράγωνες",
  "{n} px":
      "{n} px",
  "Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.":
      "Οι αλλαγές φαίνονται πρώτα εδώ. Η Εφαρμογή τις βάζει σε κάθε σειρά και πλέγμα ταινιών και σειρών, για αυτό το προφίλ.",
  // V-Musik: Personalize (2026-12-12).
  "Personalize":
      "Εξατομίκευση",
  "Make V-Musik yours":
      "Κάντε το V-Musik δικό σας",
  "Step {n} of {total}":
      "Βήμα {n} από {total}",
  "Genres":
      "Είδη",
  "Pick the kinds of music you like.":
      "Επιλέξτε τα είδη μουσικής που σας αρέσουν.",
  "Optional: countries whose charts and artists you want to see.":
      "Προαιρετικά: χώρες των οποίων τα charts και τους καλλιτέχνες θέλετε να βλέπετε.",
  "Pick artists you like: their songs and stations fill your Home.":
      "Επιλέξτε καλλιτέχνες που σας αρέσουν: τα τραγούδια και οι σταθμοί τους γεμίζουν την Αρχική σας.",
  "Search for an artist":
      "Αναζήτηση καλλιτέχνη",
  "{n} picked":
      "{n} επιλεγμένα",
  "No artists found.":
      "Δεν βρέθηκαν καλλιτέχνες.",
  "Search for an artist you like.":
      "Αναζητήστε έναν καλλιτέχνη που σας αρέσει.",
  "Pick genres, artists and countries you like: Home starts from them.":
      "Επιλέξτε είδη, καλλιτέχνες και χώρες που σας αρέσουν: η Αρχική ξεκινά από αυτά.",
  "Your artists":
      "Οι καλλιτέχνες σας",
  "From your picks":
      "Από τις επιλογές σας",
  "Based on your picks":
      "Με βάση τις επιλογές σας",
  "Top in {country}":
      "Κορυφαία: {country}",
  "Pick genres, artists and countries you like":
      "Επιλέξτε είδη, καλλιτέχνες και χώρες που σας αρέσουν",
  "Genres: {n}":
      "Είδη: {n}",
  "Artists: {n}":
      "Καλλιτέχνες: {n}",
  "{range} (shown as SDR)": "{range} (εμφανίζεται ως SDR)",
  // V-Musik Home chips switch (2026-12-12).
  "My genres":
      "Τα είδη μου",
  // Stream sources: Same show (2026-12-12).
  "Also on":
      "Επίσης σε",
  "Up/Down: browse · OK: watch · Left: sources":
      "Πάνω/Κάτω: περιήγηση · OK: παρακολούθηση · Αριστερά: πηγές",
  "No other channel shows this now.":
      "Κανένα άλλο κανάλι δεν το δείχνει τώρα.",
  "Load more ({n} more)":
      "Περισσότερα ({n} ακόμη)",
  "Same episode":
      "Ίδιο επεισόδιο",
  // Movies / TV Shows: their own search (2026-12-12).
  'Show results in a grid': 'Εμφάνιση αποτελεσμάτων σε πλέγμα',
  'Show results in rows': 'Εμφάνιση αποτελεσμάτων σε σειρές',
  "Search Movies":
      "Αναζήτηση ταινιών",
  "Search TV Shows":
      "Αναζήτηση σειρών",
  // Movies / TV Shows: search in the section (2026-12-12).
  "{n} movies":
      "{n} ταινίες",
  "{n} shows":
      "{n} σειρές",
  "No movies match this search.":
      "Καμία ταινία δεν ταιριάζει με αυτή την αναζήτηση.",
  "No shows match this search.":
      "Καμία σειρά δεν ταιριάζει με αυτή την αναζήτηση.",
  // TV PiP (2026-12-13)
  "PiP couldn't start on this box.":
      "Δεν ήταν δυνατή η εκκίνηση του PiP σε αυτή τη συσκευή.",
  "Back to VesperTV":
      "Επιστροφή στο VesperTV",
  "Close PiP":
      "Κλείσιμο PiP",
  "Move to another corner":
      "Μετακίνηση σε άλλη γωνία",
  "Open the page":
      "Άνοιγμα της σελίδας",
  "PiP closed: another app took the video decoder.":
      "Το PiP έκλεισε: μια άλλη εφαρμογή πήρε τον αποκωδικοποιητή βίντεο.",
  "PiP keeps the picture in a corner over your other apps, which Android only allows once VesperTV has \"Display over other apps\": turn it on for VesperTV on the next page, then press PiP again.":
      "Το PiP κρατά την εικόνα σε μια γωνία πάνω από τις άλλες εφαρμογές σας, κάτι που το Android επιτρέπει μόνο όταν το VesperTV έχει την «εμφάνιση πάνω από άλλες εφαρμογές»: ενεργοποιήστε την για το VesperTV στην επόμενη σελίδα και πατήστε ξανά PiP.",
  "PiP window":
      "Παράθυρο PiP",
  "Playing in PiP":
      "Παίζει σε PiP",
  "Press Home to leave VesperTV. OK on the channel brings it back to full screen.":
      "Πατήστε Αρχική για να βγείτε από το VesperTV. Το OK στο κανάλι το επαναφέρει σε πλήρη οθόνη.",
  "Size":
      "Μέγεθος",
  "Sound off":
      "Ήχος κλειστός",
  "Sound on":
      "Ήχος ανοιχτός",
  "This box has no page to allow Display over other apps, so PiP can't work on it.":
      "Αυτή η συσκευή δεν έχει σελίδα για να επιτρέψει την εμφάνιση πάνω από άλλες εφαρμογές, οπότε το PiP δεν μπορεί να λειτουργήσει.",
  "VesperTV PiP":
      "VesperTV PiP",
  "Voice typing didn't work. Try again, or type.":
      "Η φωνητική πληκτρολόγηση δεν λειτούργησε. Δοκιμάστε ξανά ή πληκτρολογήστε.",
  "VesperTV's keyboard types with the remote: letters, numbers and symbols, and its microphone key types what you say. You can change it in Settings > Advanced > Device fixes.":
      "Το πληκτρολόγιο του VesperTV γράφει με το τηλεχειριστήριο: γράμματα, αριθμούς και σύμβολα, και το πλήκτρο μικροφώνου του γράφει ό,τι λέτε. Μπορείτε να το αλλάξετε στις Ρυθμίσεις > Για προχωρημένους > Διορθώσεις συσκευής.",
  "Letters, numbers, symbols, and a microphone key where the box can type by voice":
      "Γράμματα, αριθμοί, σύμβολα και πλήκτρο μικροφώνου, αν η συσκευή υποστηρίζει φωνητική πληκτρολόγηση",
  "Letters, numbers and symbols. Fire TV gives apps no voice typing: for the remote's microphone, keep the TV keyboard":
      "Γράμματα, αριθμοί και σύμβολα. Το Fire TV δεν δίνει φωνητική πληκτρολόγηση στις εφαρμογές: για το μικρόφωνο του τηλεχειριστηρίου, κρατήστε το πληκτρολόγιο της τηλεόρασης",
  // Frost theme (2026-12-14).
  "Frost theme": "Θέμα παγωμένου γυαλιού",
  "Frosted glass panels over a soft glow in your theme colours, or over your Home wallpaper. Just for this profile.":
      "Πάνελ από θαμπό γυαλί πάνω σε μια απαλή λάμψη στα χρώματα του θέματός σας ή πάνω στην ταπετσαρία της αρχικής. Μόνο για αυτό το προφίλ.",
  "Remote: {phone}":
      "Τηλεχειριστήριο: {phone}",
  "Allow {phone} to control VesperTV on this TV?":
      "Να επιτραπεί στο {phone} να χειρίζεται το VesperTV σε αυτή την τηλεόραση;",
  "Connecting to {tv}…":
      "Σύνδεση με {tv}…",
  "{tv} didn't allow this phone":
      "Το {tv} δεν επέτρεψε αυτό το τηλέφωνο",
  "{tv} is asking about another phone. Try again.":
      "Το {tv} ρωτά ήδη για άλλο τηλέφωνο. Δοκιμάστε ξανά.",
  "Pick a profile on {tv} first":
      "Επιλέξτε πρώτα ένα προφίλ στο {tv}",
  "Turn on Play on TV on {tv}":
      "Ενεργοποιήστε την «Αναπαραγωγή στην τηλεόραση» στο {tv}",
  "Not on the same Wi-Fi as {tv}":
      "Δεν είναι στο ίδιο Wi-Fi με το {tv}",
  "Add to Home screen":
      "Προσθήκη στην αρχική οθόνη",
  "This phone's home screen doesn't take shortcuts":
      "Η αρχική οθόνη αυτού του τηλεφώνου δεν δέχεται συντομεύσεις",
  "Choose a TV":
      "Επιλογή τηλεόρασης",
  "No TV found on this Wi-Fi. Open VesperTV on your TV.":
      "Δεν βρέθηκε τηλεόραση σε αυτό το Wi-Fi. Ανοίξτε το VesperTV στην τηλεόρασή σας.",
  "Sections":
      "Ενότητες",
  "Edit order":
      "Αλλαγή σειράς",
  "Options":
      "Επιλογές",
  "Recall":
      "Πρόσφατα",
  "Round trip":
      "Μετ' επιστροφής",
  "Press to TV":
      "Πάτημα → TV",
  "Keep at least two tabs":
      "Κρατήστε τουλάχιστον δύο καρτέλες",
  "The same order as the tabs on the TV. Drag a tab under \"In More\" to put it in More.":
      "Η ίδια σειρά με τις καρτέλες της τηλεόρασης. Σύρετε μια καρτέλα κάτω από το «Στο Περισσότερα» για να μπει στο Περισσότερα.",
  "In More":
      "Στο Περισσότερα",
  "Nothing is playing on the TV":
      "Δεν παίζει τίποτα στην τηλεόραση",
  "Arrows and OK":
      "Βέλη και OK",
  "Type for the TV":
      "Πληκτρολόγηση για την τηλεόραση",
  "Typing on the TV":
      "Πληκτρολόγηση στην τηλεόραση",
  "Drive VesperTV on your TV from this phone":
      "Χειριστείτε το VesperTV στην τηλεόρασή σας από αυτό το τηλέφωνο",
  "Enter the TV's address":
      "Εισαγωγή διεύθυνσης τηλεόρασης",
  "Full screen on the TV":
      "Πλήρης οθόνη στην τηλεόραση",
  "Add this page to your Home screen to keep the remote one tap away.":
      "Προσθέστε αυτή τη σελίδα στην αρχική οθόνη για να έχετε το τηλεχειριστήριο με ένα άγγιγμα.",
  "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.":
      "Δεν είναι δυνατή η σύνδεση με την τηλεόραση. Είναι ανοιχτό το VesperTV; Αν άλλαξε η διεύθυνσή της, σαρώστε ξανά τον κωδικό QR.",
  "Scan the QR code on your TV: Settings > Backup & devices > Vesper Remote.":
      "Σαρώστε τον κωδικό QR στην τηλεόρασή σας: Ρυθμίσεις > Αντίγραφα και συσκευές > Vesper Remote.",
  "This TV no longer knows this phone. Scan the QR code on the TV again.":
      "Αυτή η τηλεόραση δεν αναγνωρίζει πια αυτό το τηλέφωνο. Σαρώστε ξανά τον κωδικό QR στην τηλεόραση.",
  "This is another TV. Scan the QR code on the TV you want to use.":
      "Αυτή είναι άλλη τηλεόραση. Σαρώστε τον κωδικό QR στην τηλεόραση που θέλετε να χρησιμοποιήσετε.",
  "Vesper Remote uses the Play on TV switch, which is off on this TV.":
      "Το Vesper Remote χρησιμοποιεί τον διακόπτη Αναπαραγωγή στην τηλεόραση, που είναι κλειστός σε αυτή την τηλεόραση.",
  "Turn on Play on TV":
      "Ενεργοποίηση: Αναπαραγωγή στην τηλεόραση",
  "Connect this TV to Wi-Fi to use Vesper Remote.":
      "Συνδέστε αυτή την τηλεόραση στο Wi-Fi για να χρησιμοποιήσετε το Vesper Remote.",
  "Scan with your phone's camera: it becomes this TV's remote, no app needed.":
      "Σαρώστε με την κάμερα του τηλεφώνου σας: γίνεται το τηλεχειριστήριο αυτής της τηλεόρασης, χωρίς εφαρμογή.",
  "Your phone and this TV on the same Wi-Fi. Add the page to the phone's Home screen to keep it.":
      "Το τηλέφωνο και αυτή η τηλεόραση στο ίδιο Wi-Fi. Προσθέστε τη σελίδα στην αρχική οθόνη του τηλεφώνου για να την κρατήσετε.",
  "Vesper Remote uses the Play on TV switch, which is off on this computer.":
      "Το Vesper Remote χρησιμοποιεί τον διακόπτη Αναπαραγωγή στην τηλεόραση, που είναι κλειστός σε αυτόν τον υπολογιστή.",
  "Connect this computer to your home network to use Vesper Remote.":
      "Συνδέστε αυτόν τον υπολογιστή στο οικιακό σας δίκτυο για να χρησιμοποιήσετε το Vesper Remote.",
  "Scan with your phone's camera: it becomes this computer's remote, no app needed.":
      "Σαρώστε με την κάμερα του τηλεφώνου σας: γίνεται το τηλεχειριστήριο αυτού του υπολογιστή, χωρίς εφαρμογή.",
  "Your phone and this computer on the same home network. Add the page to the phone's Home screen to keep it.":
      "Το τηλέφωνο και αυτός ο υπολογιστής στο ίδιο οικιακό δίκτυο. Προσθέστε τη σελίδα στην αρχική οθόνη του τηλεφώνου για να την κρατήσετε.",
  "Windows may ask the first time: allow VesperTV on private networks.":
      "Τα Windows μπορεί να ρωτήσουν την πρώτη φορά: επιτρέψτε το VesperTV σε ιδιωτικά δίκτυα.",
  "Each code is new: every phone keeps its own. Play on TV > Forget allowed phones removes them.":
      "Κάθε κωδικός είναι νέος: κάθε τηλέφωνο κρατά τον δικό του. Αναπαραγωγή στην τηλεόραση > Ξεχάστε τα επιτρεπόμενα κινητά τους αφαιρεί.",
  "Your phone as the remote: scan a code, no app needed":
      "Το τηλέφωνό σας ως τηλεχειριστήριο: σαρώστε έναν κωδικό, χωρίς εφαρμογή",
  // Setup through a phone (General).
  "A PIN for the TV (4 digits): it keeps the kids profile closed":
      "Ένας κωδικός PIN για την τηλεόραση (4 ψηφία): κρατά κλειστό το παιδικό προφίλ",
  "A child watches too: add a kids profile":
      "Βλέπει και ένα παιδί: προσθέστε παιδικό προφίλ",
  "Add a playlist first.":
      "Προσθέστε πρώτα μια λίστα.",
  "Add the playlist":
      "Προσθήκη της λίστας",
  "All set!":
      "Όλα έτοιμα!",
  "Basic or Advanced":
      "Βασική ή Προχωρημένη",
  "Checking the playlist…":
      "Έλεγχος της λίστας…",
  "Checking with your provider…":
      "Έλεγχος με τον πάροχό σας…",
  "Connect this TV to Wi-Fi first.":
      "Συνδέστε πρώτα αυτή την τηλεόραση στο Wi-Fi.",
  "Done with groups":
      "Τέλος με τις ομάδες",
  "EPG (XMLTV) URL (optional)":
      "URL EPG (XMLTV) (προαιρετικό)",
  "Each choice shows on the TV at once.":
      "Κάθε επιλογή εμφανίζεται αμέσως στην τηλεόραση.",
  "Enjoy VesperTV. Everything is in Settings on the TV.":
      "Καλή διασκέδαση με το VesperTV. Όλα βρίσκονται στις Ρυθμίσεις της τηλεόρασης.",
  "Finish":
      "Τέλος",
  "Finish closes the setup on the TV. Everything stays in Settings there.":
      "Το Τέλος κλείνει τη ρύθμιση στην τηλεόραση. Όλα μένουν στις Ρυθμίσεις.",
  "Hide the groups you never watch: a shorter guide, faster on small boxes. Nothing is deleted.":
      "Κρύψτε τις ομάδες που δεν βλέπετε ποτέ: πιο σύντομος οδηγός, πιο γρήγορος σε μικρά box. Δεν διαγράφεται τίποτα.",
  "It opens in a new tab. Come back to this one when you are done.":
      "Ανοίγει σε νέα καρτέλα. Επιστρέψτε σε αυτήν όταν τελειώσετε.",
  "M3U playlist URL":
      "URL λίστας M3U",
  "Open the groups page":
      "Άνοιγμα της σελίδας ομάδων",
  "Pick at least one league.":
      "Επιλέξτε τουλάχιστον ένα πρωτάθλημα.",
  "Scan the QR code on the TV: its setup walkthrough > Set up through my phone.":
      "Σαρώστε τον κωδικό QR στην τηλεόραση: ο οδηγός ρύθμισής της > Ρύθμιση μέσω του κινητού μου.",
  "Scan with your phone's camera, on the same Wi-Fi. The whole setup is on the phone, and each step happens here at once.":
      "Σαρώστε με την κάμερα του κινητού σας, στο ίδιο Wi-Fi. Όλη η ρύθμιση γίνεται στο κινητό και κάθε βήμα εφαρμόζεται εδώ αμέσως.",
  "Set up through my phone":
      "Ρύθμιση μέσω του κινητού μου",
  "Set up through your phone":
      "Ρύθμιση μέσω του κινητού σας",
  "Setup through your phone uses the Play on TV switch, which is off on this device.":
      "Η ρύθμιση μέσω του κινητού σας χρησιμοποιεί τον διακόπτη Αναπαραγωγή στην τηλεόραση, που είναι απενεργοποιημένος σε αυτή τη συσκευή.",
  "Something went wrong. Try again.":
      "Κάτι πήγε στραβά. Δοκιμάστε ξανά.",
  "The PIN is 4 digits.":
      "Το PIN είναι 4 ψηφία.",
  "The TV and this page change at once.":
      "Η τηλεόραση και αυτή η σελίδα αλλάζουν ταυτόχρονα.",
  "The TV did not answer. Try again.":
      "Η τηλεόραση δεν απάντησε. Δοκιμάστε ξανά.",
  "The TV's PIN":
      "Το PIN της τηλεόρασης",
  "The child's name":
      "Το όνομα του παιδιού",
  "The leagues you follow: live scores and the channel for each game.":
      "Τα πρωταθλήματα που ακολουθείτε: ζωντανά σκορ και το κανάλι για κάθε αγώνα.",
  "The setup is closed on {tv}. Pick Set up through my phone on its first setup page to go on.":
      "Η ρύθμιση έχει κλείσει στο {tv}. Επιλέξτε Ρύθμιση μέσω του κινητού μου στην πρώτη της σελίδα ρύθμισης για να συνεχίσετε.",
  "Type a name.":
      "Πληκτρολογήστε ένα όνομα.",
  "Use the remote instead":
      "Χρήση του τηλεχειριστηρίου",
  "What VesperTV shows when it starts.":
      "Τι δείχνει το VesperTV όταν ξεκινά.",
  "What the kids profile can watch is picked on the TV: Settings > Profiles.":
      "Τι μπορεί να δει το παιδικό προφίλ επιλέγεται στην τηλεόραση: Ρυθμίσεις > Προφίλ.",
  "What your provider gave you: an Xtream Codes login or an M3U link. VesperTV comes with no channels.":
      "Αυτό που σας έδωσε ο πάροχός σας: σύνδεση Xtream Codes ή σύνδεσμος M3U. Το VesperTV δεν περιλαμβάνει κανάλια.",
  "Your name":
      "Το όνομά σας",
  "Your phone":
      "Το κινητό σας",
  "skipped":
      "παραλείφθηκε",
  "{phone} is setting up this TV. Each step shows here.":
      "Το {phone} ρυθμίζει αυτή την τηλεόραση. Κάθε βήμα εμφανίζεται εδώ.",
  // News (lib/services/news/).
  "Adds a News tab: headlines from public news feeds for your country and region (Settings > News).":
      "Προσθέτει καρτέλα Ειδήσεις: τίτλοι από δημόσιες ροές ειδήσεων της χώρας και της περιοχής σας (Ρυθμίσεις > Ειδήσεις).",
  "Adds a News tab: headlines, summaries and pictures from public news feeds (no full articles). OK on a story shows a code to read it on your phone and the live channels from your playlists that carry it.":
      "Προσθέτει καρτέλα Ειδήσεις: τίτλοι, περιλήψεις και εικόνες από δημόσιες ροές (όχι ολόκληρα άρθρα). Το OK σε μια είδηση δείχνει κωδικό για να τη διαβάσετε στο τηλέφωνο και τα ζωντανά κανάλια των λιστών σας που τη μεταδίδουν.",
  "Adds your state, province or region's local news. A region with no outlet of its own reads Google News for that place.":
      "Προσθέτει τις τοπικές ειδήσεις της πολιτείας, επαρχίας ή περιοχής σας. Μια περιοχή χωρίς δικό της μέσο διαβάζει το Google News για εκείνο το μέρος.",
  "BREAKING":
      "ΕΚΤΑΚΤΟ",
  "Breaking news":
      "Έκτακτες ειδήσεις",
  "Climate":
      "Κλίμα",
  "Economy":
      "Οικονομία",
  "Entertainment":
      "Ψυχαγωγία",
  "Gaming":
      "Βιντεοπαιχνίδια",
  "Headlines from public news feeds, by country and region.":
      "Τίτλοι από δημόσιες ροές ειδήσεων, ανά χώρα και περιοχή.",
  "Health":
      "Υγεία",
  "Play/Pause: read it or watch it live":
      "Αναπαραγωγή/Παύση: διαβάστε την ή δείτε τη ζωντανά",
  "National":
      "Εθνικά",
  "News tab":
      "Καρτέλα Ειδήσεις",
  "No channel for this story in your playlists.":
      "Κανένα κανάλι για αυτή την είδηση στις λίστες σας.",
  "No stories here right now.":
      "Καμία είδηση εδώ αυτή τη στιγμή.",
  "Not on a Kids profile":
      "Όχι σε προφίλ Παιδιών",
  "OK: read the story · Hold OK: hide this outlet · Outlets and region: Settings > News":
      "OK: διαβάστε την είδηση · Παρατεταμένο OK: απόκρυψη αυτού του μέσου · Μέσα και περιοχή: Ρυθμίσεις > Ειδήσεις",
  "Outlets":
      "Μέσα",
  "Politics":
      "Πολιτική",
  "Region":
      "Περιοχή",
  "Scan to read the whole story on your phone":
      "Σαρώστε για να διαβάσετε όλη την είδηση στο τηλέφωνο",
  "Science":
      "Επιστήμη",
  "Tech":
      "Τεχνολογία",
  "This device's country":
      "Η χώρα αυτής της συσκευής",
  "Top stories":
      "Κύριες ειδήσεις",
  "Topics":
      "Θέματα",
  "Where":
      "Πού",
  "While VesperTV is open, a small pop-up at the top left when three or more of your outlets put the same story at the top within half an hour. It never takes the remote.":
      "Όσο το VesperTV είναι ανοιχτό, ένα μικρό παράθυρο πάνω αριστερά όταν τρία ή περισσότερα από τα μέσα σας βάζουν την ίδια είδηση στην κορυφή μέσα σε μισή ώρα. Δεν παίρνει ποτέ το τηλεχειριστήριο.",
  "Whole country":
      "Όλη η χώρα",
  "just now":
      "μόλις τώρα",
  "{n} h ago":
      "πριν από {n} ώ",
  "{n} min ago":
      "πριν από {n} λεπ.",
  "{outlet} hidden. Settings > News brings it back.":
      "Το {outlet} κρύφτηκε. Ρυθμίσεις > Ειδήσεις το επαναφέρει.",
  // The App Store subscription (lib/services/app_purchase.dart).
  "VesperTV subscription":
      "Συνδρομή VesperTV",
  "Watch your own playlists, guide, Media Hub and Sports Trak on your iPhone, iPad and Apple TV.":
      "Δείτε τις δικές σας λίστες, τον οδηγό, το Media Hub και το Sports Trak σε iPhone, iPad και Apple TV.",
  "Loading prices…":
      "Φόρτωση τιμών…",
  "The App Store didn't answer. Check the network and try again.":
      "Το App Store δεν απάντησε. Ελέγξτε το δίκτυο και δοκιμάστε ξανά.",
  "Start the free trial":
      "Έναρξη δωρεάν δοκιμής",
  "{trial}, then {renewal}.":
      "{trial}, μετά {renewal}.",
  "Subscribe for {renewal}":
      "Συνδρομή για {renewal}",
  "Lifetime for {price}":
      "Εφ' όρου ζωής για {price}",
  "Lifetime: pay once, no renewals.":
      "Εφ' όρου ζωής: μία πληρωμή, χωρίς ανανεώσεις.",
  "Restore Purchases":
      "Επαναφορά αγορών",
  "Manage subscription":
      "Διαχείριση συνδρομής",
  "Terms of Use":
      "Όροι χρήσης",
  "Privacy Policy":
      "Πολιτική απορρήτου",
  "Thank you! Enjoy VesperTV.":
      "Ευχαριστούμε! Απολαύστε το VesperTV.",
  "Waiting for approval. VesperTV opens up once it is approved.":
      "Αναμονή έγκρισης. Το VesperTV ανοίγει μόλις εγκριθεί.",
  "Nothing to restore on this Apple Account.":
      "Δεν υπάρχει τίποτα για επαναφορά σε αυτόν τον λογαριασμό Apple.",
  "On Apple TV: Settings > Users and Accounts > your account > Subscriptions.":
      "Στο Apple TV: Ρυθμίσεις > Χρήστες και λογαριασμοί > ο λογαριασμός σας > Συνδρομές.",
  "Scan to read it on your phone":
      "Σαρώστε για να το διαβάσετε στο τηλέφωνο",
  "Payment is charged to your Apple Account. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the period. Manage or cancel it in your Apple Account settings.":
      "Η πληρωμή χρεώνεται στον λογαριασμό Apple σας. Η συνδρομή ανανεώνεται αυτόματα εκτός αν ακυρωθεί τουλάχιστον 24 ώρες πριν από το τέλος της περιόδου. Διαχειριστείτε ή ακυρώστε τη στις ρυθμίσεις του λογαριασμού Apple σας.",
  "{n}-day free trial":
      "Δωρεάν δοκιμή {n} ημερών",
  "{n}-week free trial":
      "Δωρεάν δοκιμή {n} εβδομάδων",
  "{n}-month free trial":
      "Δωρεάν δοκιμή {n} μηνών",
  "{n}-year free trial":
      "Δωρεάν δοκιμή {n} ετών",
  "{price} a year":
      "{price} τον χρόνο",
  "{price} a month":
      "{price} τον μήνα",
  "{price} a week":
      "{price} την εβδομάδα",
  "Not subscribed":
      "Χωρίς συνδρομή",
  "Lifetime: thank you!":
      "Εφ' όρου ζωής: ευχαριστούμε!",
  "Subscribed":
      "Με συνδρομή",
  "Free trial until {date}":
      "Δωρεάν δοκιμή έως {date}",
  "Subscribed until {date}":
      "Συνδρομή έως {date}",
  "Videos play with the VesperTV subscription. Start the free trial with Subscription below, or later from Settings > Help.":
      "Τα βίντεο παίζουν με τη συνδρομή VesperTV. Ξεκινήστε τη δωρεάν δοκιμή με το Συνδρομή παρακάτω, ή αργότερα από Ρυθμίσεις > Βοήθεια.",
  "Subscription":
      "Συνδρομή",
  "Purchases are turned off on this device (Screen Time).":
      "Οι αγορές είναι απενεργοποιημένες σε αυτή τη συσκευή (Χρόνος επί οθόνης).",
  "Open Settings > your name > Subscriptions.":
      "Ανοίξτε Ρυθμίσεις > το όνομά σας > Συνδρομές.",
  "Regions in {country}":
      "Περιοχές: {country}",
  "Adds this state, province or region's local news. Pick as many as you like. A region with no outlet of its own reads Google News for that place.":
      "Προσθέτει τις τοπικές ειδήσεις αυτής της πολιτείας, επαρχίας ή περιοχής. Επιλέξτε όσες θέλετε. Μια περιοχή χωρίς δικό της μέσο διαβάζει το Google News για εκείνο το μέρος.",
  "Regions in other countries":
      "Περιοχές άλλων χωρών",
  "Add a region from another country":
      "Προσθήκη περιοχής άλλης χώρας",
  "For a region across a border: its local news joins your feed, your country stays the main one.":
      "Για μια περιοχή πέρα από τα σύνορα: οι τοπικές της ειδήσεις προστίθενται, η χώρα σας μένει η κύρια.",
  "Read the full story":
      "Διαβάστε όλη την είδηση",
  "This story can't be shown here, scan to read it on your phone.":
      "Αυτή η είδηση δεν μπορεί να εμφανιστεί εδώ, σαρώστε για να τη διαβάσετε στο τηλέφωνο.",
  "Read on {outlet}":
      "Διαβάστε στο {outlet}",
  "PiP window style":
      "Στυλ παραθύρου PiP",
  "How the player's PiP plays over other apps. Automatic: VesperTV's own window when the box allows Display over other apps, else Android's picture in picture. Google TV's home screen hides VesperTV's window: pick Android's picture in picture there.":
      "Πώς παίζει το PiP του προγράμματος αναπαραγωγής πάνω από άλλες εφαρμογές. Αυτόματο: το παράθυρο του VesperTV όταν η συσκευή επιτρέπει την Εμφάνιση πάνω από άλλες εφαρμογές, αλλιώς το picture-in-picture του Android. Η αρχική οθόνη του Google TV κρύβει το παράθυρο του VesperTV: εκεί επιλέξτε το picture-in-picture του Android.",
  "VesperTV's window":
      "Το παράθυρο του VesperTV",
  "Android's picture in picture":
      "Το picture-in-picture του Android",
  "This box doesn't offer it":
      "Αυτή η συσκευή δεν το προσφέρει",
  "On this box: {style}.":
      "Σε αυτή τη συσκευή: {style}.",
  "No PiP":
      "Χωρίς PiP",
  "Profiles on this device":
      "Προφίλ σε αυτή τη συσκευή",
  "The profile in use stays on this device. Switch to another one first.":
      "Το προφίλ σε χρήση μένει σε αυτή τη συσκευή. Αλλάξτε πρώτα σε άλλο.",
  "At least one profile stays on this device.":
      "Τουλάχιστον ένα προφίλ μένει σε αυτή τη συσκευή.",
  "Choose the profiles this device offers in \"Who is watching?\" and on Home. The others stay in the sync: their favourites and watch history keep syncing, and they can be shown here again at any time. A profile made on another device shows here from the next start.":
      "Επιλέξτε τα προφίλ που προσφέρει αυτή η συσκευή στο «Ποιος βλέπει;» και στην Αρχική. Τα άλλα μένουν στον συγχρονισμό: τα αγαπημένα και το ιστορικό τους συνεχίζουν να συγχρονίζονται και μπορούν να εμφανιστούν ξανά εδώ οποτεδήποτε. Ένα προφίλ που δημιουργήθηκε σε άλλη συσκευή εμφανίζεται εδώ στην επόμενη εκκίνηση.",
  "Not on this device":
      "Όχι σε αυτή τη συσκευή",
  "Show here":
      "Εμφάνιση εδώ",
  "It is deleted on every device in sync, also where it is not shown.":
      "Διαγράφεται σε όλες τις συγχρονισμένες συσκευές, ακόμη κι όπου δεν εμφανίζεται.",
  "Show \"{name}\" on this device?":
      "Εμφάνιση του «{name}» σε αυτή τη συσκευή;",
  "This profile is not on this device. Show it here to switch to it.":
      "Αυτό το προφίλ δεν είναι σε αυτή τη συσκευή. Εμφανίστε το εδώ για να αλλάξετε σε αυτό.",
  "Show on this device":
      "Εμφάνιση σε αυτή τη συσκευή",
  "The profile in use stays on this device.":
      "Το προφίλ σε χρήση μένει σε αυτή τη συσκευή.",
  "Off: not in \"Who is watching?\" or on Home here. It keeps syncing.":
      "Ανενεργό: όχι στο «Ποιος βλέπει;» ούτε στην Αρχική εδώ. Συνεχίζει να συγχρονίζεται.",
  "Read it":
      "Ανάγνωση φωναχτά",
  "Stop reading":
      "Διακοπή ανάγνωσης",
  "Volume up":
      "Αύξηση έντασης",
  "Volume down":
      "Μείωση έντασης",
  "Muted":
      "Σίγαση",
  'Box volume':
      "Ένταση της συσκευής",
  'VesperTV volume':
      "Ένταση του VesperTV",
  "VesperTV's volume: {n}%":
      "Ένταση του VesperTV: {n}%",
  "VesperTV's sound is off":
      "Ο ήχος του VesperTV είναι κλειστός",
  'Show on its own row': 'Εμφάνιση σε δική της σειρά',
  'Its games of the next 7 days in {tab}, every competition':
      'Οι αγώνες της τις επόμενες 7 ημέρες στο {tab}, σε όλες τις διοργανώσεις',
  'Touch pad': 'Επιφάνεια αφής',
  'D-pad': 'Πλήκτρα κατεύθυνσης',
  'Swipe to move, tap for OK': 'Σύρετε για κίνηση, πατήστε για OK',
  "This channel's protection (DRM) couldn't be opened on this device, so its picture can't play. Check that your playlist's keys for it are current; if another app plays it here, please report it with a photo of the technical details below.":
      "Η προστασία (DRM) αυτού του καναλιού δεν μπόρεσε να ανοίξει σε αυτή τη συσκευή, οπότε η εικόνα του δεν μπορεί να παιχτεί. Ελέγξτε ότι τα κλειδιά της λίστας σας για αυτό είναι ενημερωμένα· αν άλλη εφαρμογή το παίζει εδώ, αναφέρετέ το με μια φωτογραφία των τεχνικών λεπτομερειών παρακάτω.",
  'This event starts at {time}.': 'Αυτή η εκδήλωση ξεκινά στις {time}.',
  'This event starts tomorrow at {time}.': 'Αυτή η εκδήλωση ξεκινά αύριο στις {time}.',
  'This event starts on {date} at {time}.': 'Αυτή η εκδήλωση ξεκινά {date} στις {time}.',
  // Update content at a set time (ContentUpdateTime).
  'Update content at a set time': 'Ενημέρωση σε συγκεκριμένη ώρα',
  'Every playlist and the guide update at this time each day, on every device of your sync (a few minutes apart). Off: only on the schedule above.': 'Κάθε λίστα και ο οδηγός ενημερώνονται αυτή την ώρα κάθε μέρα, σε όλες τις συσκευές του συγχρονισμού σας (με λίγα λεπτά διαφορά). Ανενεργό: μόνο με το παραπάνω πρόγραμμα.',
  'No set time': 'Χωρίς συγκεκριμένη ώρα',
  // Sync: what each device syncs, the mother ship.
  "Its profiles show here once it has synced with this version of VesperTV.": "Τα προφίλ της εμφανίζονται εδώ μόλις συγχρονιστεί με αυτή την έκδοση του VesperTV.",
  "Your playlists, their guides, channel links and content updates.": "Οι λίστες σας, οι οδηγοί τους, οι συνδέσεις καναλιών και οι ενημερώσεις περιεχομένου.",
  "Favourites & groups": "Αγαπημένα και ομάδες",
  "Favourites, hidden and own groups, group colours and channel order.": "Αγαπημένα, κρυφές και δικές σας ομάδες, χρώματα ομάδων και σειρά καναλιών.",
  "Where you stopped, Continue Watching, the watch list and recent searches.": "Πού σταματήσατε, Συνέχεια παρακολούθησης, η λίστα παρακολούθησης και οι πρόσφατες αναζητήσεις.",
  "The look, tabs, Home rows, the guide and every setting not listed here.": "Η εμφάνιση, οι καρτέλες, οι σειρές της Αρχικής, ο οδηγός και κάθε ρύθμιση που δεν αναφέρεται εδώ.",
  "Audio and subtitle choices, the player, Multiview and startup.": "Επιλογές ήχου και υποτίτλων, η αναπαραγωγή, το Multiview και η εκκίνηση.",
  "Media Hub sources, rows and favourites, and your TMDB key.": "Πηγές, σειρές και αγαπημένα του Media Hub, και το κλειδί TMDB σας.",
  "Leagues, My Teams, channel picks and alerts.": "Πρωταθλήματα, Οι ομάδες μου, επιλογές καναλιών και ειδοποιήσεις.",
  "Your music library and V-Musik settings.": "Η μουσική σας βιβλιοθήκη και οι ρυθμίσεις του V-Musik.",
  "Locked by the mother ship.": "Κλειδωμένο από το μητρικό σκάφος.",
  "Locked by the mother ship ({name}).": "Κλειδωμένο από το μητρικό σκάφος ({name}).",
  "Only the mother ship can change another device.": "Μόνο το μητρικό σκάφος μπορεί να αλλάξει άλλη συσκευή.",
  "Sync {part} again": "Συγχρονισμός ξανά: {part}",
  "This device's own {part} will be replaced by the synced one.": "Ό,τι έχει αυτή η συσκευή στο «{part}» θα αντικατασταθεί από τη συγχρονισμένη έκδοση.",
  "The own {part} of {device} will be replaced by the synced one.": "Ό,τι έχει το {device} στο «{part}» θα αντικατασταθεί από τη συγχρονισμένη έκδοση.",
  "At least one profile stays on {device}.": "Τουλάχιστον ένα προφίλ μένει στο {device}.",
  "Make this the mother ship": "Κάντε το μητρικό σκάφος",
  "The mother ship can change what every device syncs and lock it. Each device can still change its own unless it is locked.": "Το μητρικό σκάφος μπορεί να αλλάξει τι συγχρονίζει κάθε συσκευή και να το κλειδώσει. Κάθε συσκευή μπορεί ακόμα να αλλάξει τα δικά της, εκτός αν είναι κλειδωμένη.",
  "What this device syncs": "Τι συγχρονίζει αυτή η συσκευή",
  "What {device} syncs": "Τι συγχρονίζει το {device}",
  "A part that is off keeps the device's own copy: it isn't sent to your other devices and their changes don't arrive there. Profiles, the parental PIN and sync itself always sync.": "Ένα μέρος που είναι ανενεργό κρατά το αντίγραφο της συσκευής: δεν στέλνεται στις άλλες συσκευές σας και οι αλλαγές τους δεν φτάνουν εκεί. Τα προφίλ, το PIN γονικού ελέγχου και ο ίδιος ο συγχρονισμός συγχρονίζονται πάντα.",
  "This device is the mother ship": "Αυτή η συσκευή είναι το μητρικό σκάφος",
  "Favourites, groups and history then only match playlists added the same way on each device.": "Τα αγαπημένα, οι ομάδες και το ιστορικό τότε ταιριάζουν μόνο με λίστες που προστέθηκαν με τον ίδιο τρόπο σε κάθε συσκευή.",
  "Profiles on {device}": "Προφίλ στο {device}",
  "Lock this device's choices": "Κλείδωμα των επιλογών αυτής της συσκευής",
  "It can't change them itself.": "Δεν μπορεί να τις αλλάξει μόνη της.",
  "Mother ship": "Μητρικό σκάφος",
  "Keeps its own: {parts}": "Κρατά τα δικά της: {parts}",
  // Settings > Sync, its own category (2026-12-17).
  "Sync is off":
      "Ο συγχρονισμός είναι ανενεργός",
  "Sync is full":
      "Ο συγχρονισμός είναι πλήρης",
  "Syncing…":
      "Συγχρονισμός…",
  "The last sync didn't go through":
      "Ο τελευταίος συγχρονισμός δεν ολοκληρώθηκε",
  "Waiting for the internet":
      "Αναμονή για σύνδεση στο διαδίκτυο",
  "In sync · {time}":
      "Συγχρονισμένο · {time}",
  "Every device on this sync. Remove one you no longer use.":
      "Όλες οι συσκευές αυτού του συγχρονισμού. Αφαιρέστε όποια δεν χρησιμοποιείτε πια.",
  "Who uses VesperTV on this device?":
      "Ποιος χρησιμοποιεί το VesperTV σε αυτή τη συσκευή;",
  "Send this device's changes and get the others' now.":
      "Στείλτε τώρα τις αλλαγές αυτής της συσκευής και λάβετε των άλλων.",
  "Add a device":
      "Προσθήκη συσκευής",
  "Show a code to type or scan on the other device.":
      "Εμφανίστε έναν κωδικό για πληκτρολόγηση ή σάρωση στην άλλη συσκευή.",
  "What this device syncs and which profiles it shows.":
      "Τι συγχρονίζει αυτή η συσκευή και ποια προφίλ εμφανίζει.",
  "Where the sync is stored, the recovery code, reset and stop.":
      "Πού αποθηκεύεται ο συγχρονισμός, ο κωδικός ανάκτησης, επαναφορά και διακοπή.",
  "Answer one question to start syncing.":
      "Απαντήστε σε μία ερώτηση για να ξεκινήσει ο συγχρονισμός.",
  "Just me":
      "Μόνο εγώ",
  "Only you use VesperTV here. Your setup follows you to your other devices.":
      "Μόνο εσείς χρησιμοποιείτε το VesperTV εδώ. Οι ρυθμίσεις σας σας ακολουθούν στις άλλες συσκευές σας.",
  "My household":
      "Το νοικοκυριό μου",
  "Several people use VesperTV here. Everyone's profiles follow to your other devices.":
      "Πολλά άτομα χρησιμοποιούν το VesperTV εδώ. Τα προφίλ όλων πηγαίνουν στις άλλες συσκευές σας.",
  "Turn off a part this device keeps to itself.":
      "Απενεργοποιήστε ένα μέρος που αυτή η συσκευή κρατά για τον εαυτό της.",
  "Which profiles this device shows.":
      "Ποια προφίλ εμφανίζει αυτή η συσκευή.",
  "Where the sync is stored":
      "Πού αποθηκεύεται ο συγχρονισμός",
  "The way back in if you lose all your devices. Keep it somewhere safe.":
      "Ο τρόπος επιστροφής αν χάσετε όλες τις συσκευές σας. Φυλάξτε τον σε ασφαλές μέρος.",
  "Every other device stops syncing until you add it again.":
      "Όλες οι άλλες συσκευές σταματούν τον συγχρονισμό μέχρι να τις προσθέσετε ξανά.",
  "I have a code from another device":
      "Έχω κωδικό από άλλη συσκευή",
  "Another device already syncs: join it with its code.":
      "Μια άλλη συσκευή συγχρονίζεται ήδη: συνδεθείτε με τον κωδικό της.",
  "On the other device, open Settings > Sync > I have a code from another device.":
      "Στην άλλη συσκευή, ανοίξτε Ρυθμίσεις > Συγχρονισμός > Έχω κωδικό από άλλη συσκευή.",
  "This code works for one device, once. Create a new code to add another device.":
      "Αυτός ο κωδικός ισχύει για μία συσκευή, μία φορά. Δημιουργήστε νέο κωδικό για να προσθέσετε άλλη συσκευή.",
  "Sync is on. Your recovery code is in Settings > Sync > Advanced.":
      "Ο συγχρονισμός είναι ενεργός. Ο κωδικός ανάκτησης βρίσκεται στις Ρυθμίσεις > Συγχρονισμός > Για προχωρημένους.",
  "This device can change what every device syncs.":
      "Αυτή η συσκευή μπορεί να αλλάξει τι συγχρονίζει κάθε συσκευή.",
  "Keep your playlists, favourites, settings and where you stopped the same on every device. No account needed.":
      "Κρατήστε τις λίστες, τα αγαπημένα, τις ρυθμίσεις και το σημείο όπου σταματήσατε ίδια σε κάθε συσκευή. Χωρίς λογαριασμό.",
  "Press OK to sync now.":
      "Πατήστε OK για συγχρονισμό τώρα.",
  "Both devices stay up to date. On the other device: Settings > Sync > Add a device, then enter its code here.":
      "Και οι δύο συσκευές μένουν ενημερωμένες. Στην άλλη συσκευή: Ρυθμίσεις > Συγχρονισμός > Προσθήκη συσκευής και μετά πληκτρολογήστε τον κωδικό εδώ.",
  "Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Add one later with its code in Settings > Sync.":
      "Ο συγχρονισμός κρατά τις λίστες, τα αγαπημένα, τις ρυθμίσεις και το σημείο όπου σταματήσατε ίδια σε κάθε συνδεδεμένη συσκευή. Προσθέστε μία αργότερα με τον κωδικό της στις Ρυθμίσεις > Συγχρονισμός.",
  // Settings > Sync > Profiles (2026-12-17).
  "a device":
      "μια συσκευή",
  "Update VesperTV on {names} first":
      "Ενημερώστε πρώτα το VesperTV σε: {names}",
  "Syncs with the household":
      "Συγχρονίζεται με το νοικοκυριό",
  "Its own sync · not synced yet on this device":
      "Δικός του συγχρονισμός · δεν έχει συγχρονιστεί ακόμα σε αυτή τη συσκευή",
  "Its own sync · {time}":
      "Δικός του συγχρονισμός · {time}",
  "Its own sync":
      "Δικός του συγχρονισμός",
  "Its own sync · on 1 device":
      "Δικός του συγχρονισμός · σε 1 συσκευή",
  "Its own sync · on {n} devices":
      "Δικός του συγχρονισμός · σε {n} συσκευές",
  "Each person's favourites, history and look, and the devices they use.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνιση κάθε ατόμου, και οι συσκευές που χρησιμοποιεί.",
  "Sync {name} with the household again":
      "Συγχρονισμός του {name} ξανά με το νοικοκυριό",
  "{name}'s favourites, history and look go back into the household's sync. Their own sync ends on every device.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνιση του {name} επιστρέφουν στον συγχρονισμό του νοικοκυριού. Ο δικός του συγχρονισμός τελειώνει σε κάθε συσκευή.",
  "Give {name} their own sync":
      "Δώστε στο {name} δικό του συγχρονισμό",
  "{name}'s favourites, history and look will sync on their own. {name}'s devices join it by themselves.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνιση του {name} θα συγχρονίζονται χωριστά. Οι συσκευές του {name} συνδέονται μόνες τους.",
  "The devices {name} uses, and what each one syncs for them.":
      "Οι συσκευές που χρησιμοποιεί το {name} και τι συγχρονίζει η καθεμία γι' αυτό.",
  "Their settings go back into the household's sync.":
      "Οι ρυθμίσεις του επιστρέφουν στον συγχρονισμό του νοικοκυριού.",
  "Their favourites, history and look sync on their own.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνισή του συγχρονίζονται χωριστά.",
  "{name}'s devices":
      "Συσκευές του {name}",
  "The devices that show {name}. OK on one: what it syncs for {name}.":
      "Οι συσκευές που εμφανίζουν το {name}. OK σε μία: τι συγχρονίζει για το {name}.",
  "this device":
      "αυτή τη συσκευή",
  "Off for everyone on this device":
      "Ανενεργό για όλους σε αυτή τη συσκευή",
  "Change this on that device, or from the mother ship":
      "Αλλάξτε το σε εκείνη τη συσκευή ή από το μητρικό σκάφος",
  "{name}'s own {part} on {device} will be replaced by the synced one.":
      "Το δικό του {part} του {name} σε {device} θα αντικατασταθεί από το συγχρονισμένο.",
  "Remove {name} from this device":
      "Αφαίρεση του {name} από αυτή τη συσκευή",
  "Remove {name} from {device}":
      "Αφαίρεση του {name} από {device}",
  "{name} no longer shows on {device}. Their settings stay in the sync and on their other devices.":
      "Το {name} δεν εμφανίζεται πια σε {device}. Οι ρυθμίσεις του μένουν στον συγχρονισμό και στις άλλες συσκευές του.",
  "{name} on {device}":
      "{name} σε {device}",
  "A part that is off keeps {name}'s own copy on {device}: it isn't sent to {name}'s other devices and their changes don't arrive there.":
      "Ένα μέρος που είναι ανενεργό κρατά το δικό αντίγραφο του {name} σε {device}: δεν στέλνεται στις άλλες συσκευές του {name} και οι αλλαγές τους δεν φτάνουν εκεί.",
  // Settings > Sync > Profiles: sharing (2026-12-17).
  "Shared profile":
      "Κοινόχρηστο προφίλ",
  "Shared from another home":
      "Κοινοποιήθηκε από άλλο σπίτι",
  "Change {name}'s key":
      "Αλλαγή κλειδιού του {name}",
  "Every TV {name} was shared to stops getting {name}'s favourites and history. {name}'s own devices keep working.":
      "Κάθε τηλεόραση στην οποία κοινοποιήθηκε το {name} σταματά να λαμβάνει τα αγαπημένα και το ιστορικό του {name}. Οι συσκευές του {name} συνεχίζουν να λειτουργούν.",
  "Remove from this TV":
      "Αφαίρεση από αυτή την τηλεόραση",
  "{name} leaves this TV. Nothing changes in {name}'s own home.":
      "Το {name} φεύγει από αυτή την τηλεόραση. Τίποτα δεν αλλάζει στο σπίτι του {name}.",
  "Its settings here go with it. Nothing changes in its own home.":
      "Οι ρυθμίσεις του εδώ φεύγουν μαζί του. Τίποτα δεν αλλάζει στο σπίτι του.",
  "Share on another TV":
      "Κοινοποίηση σε άλλη τηλεόραση",
  "Show a code for a TV in another home: only {name} goes there.":
      "Εμφανίστε έναν κωδικό για τηλεόραση άλλου σπιτιού: μόνο το {name} πηγαίνει εκεί.",
  "Stops sharing with every other home's TV at once.":
      "Σταματά αμέσως την κοινοποίηση σε τηλεοράσεις άλλων σπιτιών.",
  "Remove {name} from that TV":
      "Αφαίρεση του {name} από εκείνη την τηλεόραση",
  "That TV stops getting {name}'s favourites and history. Sharing again needs a new code.":
      "Εκείνη η τηλεόραση σταματά να λαμβάνει τα αγαπημένα και το ιστορικό του {name}. Για νέα κοινοποίηση χρειάζεται νέος κωδικός.",
  "Shared to another home":
      "Κοινοποιήθηκε σε άλλο σπίτι",
  "Add a profile from another home":
      "Προσθήκη προφίλ από άλλο σπίτι",
  "Someone shared their profile with this TV: type its code.":
      "Κάποιος κοινοποίησε το προφίλ του σε αυτή την τηλεόραση: πληκτρολογήστε τον κωδικό.",
  "On the other TV: Settings > Sync > Add a profile from another home, then type this code.":
      "Στην άλλη τηλεόραση: Ρυθμίσεις > Συγχρονισμός > Προσθήκη προφίλ από άλλο σπίτι και μετά πληκτρολογήστε αυτόν τον κωδικό.",
  "Switch to {name}":
      "Αλλαγή σε {name}",
  "{name} is on this TV now.":
      "Το {name} είναι τώρα σε αυτή την τηλεόραση.",
  "That profile is already on {max} devices. Remove it from one of them first.":
      "Αυτό το προφίλ είναι ήδη σε {max} συσκευές. Αφαιρέστε το πρώτα από μία.",
  "Your sync is at its limit of {max} devices. Remove one in Devices to make room.":
      "Ο συγχρονισμός σας έφτασε στο όριο των {max} συσκευών. Αφαιρέστε μία στις Συσκευές για να κάνετε χώρο.",
  "That code is wrong or has expired. Ask for a new one on the other TV.":
      "Ο κωδικός είναι λάθος ή έχει λήξει. Ζητήστε νέο στην άλλη τηλεόραση.",
  "Add the profile":
      "Προσθήκη του προφίλ",
  // Settings > Sync > Profiles: Kids PIN and guardians (2026-12-17).
  "Remove {name}'s PIN":
      "Αφαίρεση του PIN του {name}",
  "Leaving {name} then asks this home's PIN only.":
      "Η έξοδος από το {name} θα ζητά τότε μόνο το PIN αυτού του σπιτιού.",
  "Give {name} a PIN first: that home doesn't know yours.":
      "Δώστε πρώτα PIN στο {name}: εκείνο το σπίτι δεν ξέρει το δικό σας.",
  "Change {name}'s PIN":
      "Αλλαγή PIN του {name}",
  "Give {name} their own PIN":
      "Δώστε στο {name} δικό του PIN",
  "Asked when leaving {name}, on every TV. This home's PIN works too.":
      "Ζητείται κατά την έξοδο από το {name}, σε κάθε τηλεόραση. Λειτουργεί και το PIN αυτού του σπιτιού.",
  "Guardians":
      "Κηδεμόνες",
  "a profile":
      "ένα προφίλ",
  "None yet":
      "Κανένας ακόμα",
  "Remove {name} as a guardian":
      "Αφαίρεση του {name} από κηδεμόνα",
  "{name} then needs the PIN to open {kid}'s page.":
      "Το {name} θα χρειάζεται τότε το PIN για να ανοίξει τη σελίδα του {kid}.",
  "A guardian can change what {name} may see, {name}'s PIN and key, on any TV, without the PIN.":
      "Ένας κηδεμόνας μπορεί να αλλάξει τι βλέπει το {name}, το PIN και το κλειδί του {name}, σε κάθε τηλεόραση, χωρίς το PIN.",
  "OK: remove":
      "OK: αφαίρεση",
  "Add a guardian":
      "Προσθήκη κηδεμόνα",
  "Who looks after {name}?":
      "Ποιος φροντίζει το {name};",
  // Settings > Sync > Profiles: an old device in the way (2026-12-17).
  "Open Sync > Devices":
      "Άνοιγμα Συγχρονισμός > Συσκευές",
  // A playlist that belongs to one profile (2026-12-17).
  "Everyone in this home":
      "Όλοι σε αυτό το σπίτι",
  "Just me ({name})":
      "Μόνο εγώ ({name})",
  "Belongs to":
      "Ανήκει σε",
  "Who is this playlist for?":
      "Για ποιον είναι αυτή η λίστα;",
  "A playlist for one person shows only on their profile, and goes with them to their other devices.":
      "Μια λίστα για ένα άτομο εμφανίζεται μόνο στο προφίλ του και το ακολουθεί στις άλλες συσκευές του.",
  // Sync words for a person alone (2026-12-17).
  "Syncs with your devices":
      "Συγχρονίζεται με τις συσκευές σας",
  "Sync {name} with the others again":
      "Συγχρονισμός του {name} ξανά με τα υπόλοιπα",
  "{name}'s favourites, history and look go back into the main sync. Their own sync ends on every device.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνιση του {name} επιστρέφουν στον κύριο συγχρονισμό. Ο δικός του συγχρονισμός τελειώνει σε κάθε συσκευή.",
  "Their settings go back into the main sync.":
      "Οι ρυθμίσεις του επιστρέφουν στον κύριο συγχρονισμό.",
  // AI apps add sources (add_source) and keep only some countries.
  'An AI app wants to add the playlist {name} ({host}).': 'Μια εφαρμογή ΤΝ θέλει να προσθέσει τη λίστα {name} ({host}).',
  'An AI app wants to add the media server {host}.': 'Μια εφαρμογή ΤΝ θέλει να προσθέσει τον διακομιστή πολυμέσων {host}.',
  'An AI app wants to sign in to Plex on this TV.': 'Μια εφαρμογή ΤΝ θέλει να συνδεθεί στο Plex σε αυτή την τηλεόραση.',
  'An AI app wants to add {count} Media Hub add-ons.': 'Μια εφαρμογή ΤΝ θέλει να προσθέσει {count} πρόσθετα στο Media Hub.',
  'An AI app wants to hide {count} groups of {playlist}.': 'Μια εφαρμογή ΤΝ θέλει να κρύψει {count} ομάδες της λίστας {playlist}.',
  // Settings > Appearance > Live TV > Search in hidden groups (2026-12-17).
  "Search in hidden groups": "Αναζήτηση στις κρυφές ομάδες",
  "Search also finds the channels, movies and shows of the groups you hid. Channels you hid one by one and groups locked with the PIN stay out. Never on a Kids profile. Saved for this viewer.":
      "Η αναζήτηση βρίσκει και τα κανάλια, τις ταινίες και τις σειρές των ομάδων που έκρυψες. Τα κανάλια που έκρυψες ένα ένα και οι ομάδες κλειδωμένες με το PIN μένουν έξω. Ποτέ σε προφίλ Παιδιών. Αποθηκεύεται για αυτό το προφίλ.",
  // The Sync page: tabs and cards, How sync works (2026-12-18).
  "Five short slides, for someone new to sync.":
      "Πέντε σύντομες διαφάνειες, για όποιον δεν έχει συγχρονίσει ποτέ.",
  "Start syncing":
      "Έναρξη συγχρονισμού",
  "New to sync? See how it works":
      "Νέος στον συγχρονισμό; Δείτε πώς λειτουργεί",
  "Your sync":
      "Ο συγχρονισμός σας",
  "1 device":
      "1 συσκευή",
  "{n} devices":
      "{n} συσκευές",
  "1 profile":
      "1 προφίλ",
  "Computer":
      "Υπολογιστής",
  "Device":
      "Συσκευή",
  "VesperTV {version}":
      "VesperTV {version}",
  "Needs the newer VesperTV for profile syncs":
      "Χρειάζεται τη νεότερη έκδοση του VesperTV για τον συγχρονισμό προφίλ",
  "What it syncs":
      "Τι συγχρονίζει",
  "No device limit.":
      "Χωρίς όριο συσκευών.",
  "With your devices":
      "Με τις συσκευές σας",
  "With the household":
      "Με το νοικοκυριό",
  "It syncs with the home that shared it.":
      "Συγχρονίζεται με το σπίτι που το κοινοποίησε.",
  "Their favourites, history and look sync on their own, to the devices that show this profile.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνισή του συγχρονίζονται χωριστά, στις συσκευές που δείχνουν αυτό το προφίλ.",
  "Their favourites, history and look sync to all your devices.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνισή του συγχρονίζονται σε όλες τις συσκευές σας.",
  "Their favourites, history and look sync with the rest of the household.":
      "Τα αγαπημένα, το ιστορικό και η εμφάνισή του συγχρονίζονται με το υπόλοιπο νοικοκυριό.",
  "On {devices}":
      "Σε: {devices}",
  "Change how {name} syncs":
      "Αλλαγή συγχρονισμού για {name}",
  "Where it's kept":
      "Πού φυλάσσεται",
  "Recovery":
      "Ανάκτηση",
  "How sync works":
      "Πώς λειτουργεί ο συγχρονισμός",
  "One setup on every device":
      "Μία ρύθμιση σε κάθε συσκευή",
  "Your playlists, favourites and where you stopped watching are the same on each of your devices.":
      "Οι λίστες, τα αγαπημένα και το σημείο όπου σταματήσατε είναι ίδια σε κάθε συσκευή σας.",
  "Adding a device":
      "Προσθήκη συσκευής",
  "On a device that already syncs, choose Add a device. On the new one, choose I have a code, then type it or scan it.":
      "Σε μια συσκευή που ήδη συγχρονίζει, επιλέξτε Προσθήκη συσκευής. Στη νέα, επιλέξτε Έχω κωδικό και πληκτρολογήστε ή σαρώστε τον.",
  "A device can keep parts to itself":
      "Μια συσκευή μπορεί να κρατά κάποια μέρη για τον εαυτό της",
  "For example, a phone can keep its own look and still get your playlists and favourites.":
      "Για παράδειγμα, ένα τηλέφωνο μπορεί να κρατά τη δική του εμφάνιση και να παίρνει τις λίστες και τα αγαπημένα σας.",
  "A profile syncs with the household, gets its own sync, or is shared with another home.":
      "Ένα προφίλ συγχρονίζεται με το νοικοκυριό, έχει δικό του συγχρονισμό ή κοινοποιείται σε άλλο σπίτι.",
  "Private":
      "Ιδιωτικό",
  "Everything is locked on your devices before it leaves, and the server only keeps it locked. No account. It is kept on VesperTV's server (up to {max} devices) or on your own Tuliprox or Dispatcharr.":
      "Όλα κλειδώνουν στις συσκευές σας πριν φύγουν, και ο διακομιστής τα κρατά μόνο κλειδωμένα. Χωρίς λογαριασμό. Φυλάσσονται στον διακομιστή του VesperTV (έως {max} συσκευές) ή στο δικό σας Tuliprox ή Dispatcharr.",
  // Sync: the profile path in the Profiles tab, why sharing waits (2026-12-18).
  "Type the 16-digit code shown on the other home's TV (its Settings > Sync > the Profiles tab > Change how … syncs > Share on another TV).":
      "Πληκτρολογήστε τον 16ψήφιο κωδικό που δείχνει η τηλεόραση του άλλου σπιτιού (Ρυθμίσεις > Συγχρονισμός > καρτέλα Προφίλ > Αλλαγή συγχρονισμού για … > Κοινοποίηση σε άλλη τηλεόραση).",
  "Sharing and their own sync wait for: {device} (needs the newer VesperTV). Update it or remove it in Devices.":
      "Η κοινοποίηση και ο δικός του συγχρονισμός περιμένουν: {device} (χρειάζεται τη νεότερη έκδοση του VesperTV). Ενημερώστε τη ή αφαιρέστε τη στις Συσκευές.",
  "Sharing and their own sync wait for: {devices} (they need the newer VesperTV). Update them or remove them in Devices.":
      "Η κοινοποίηση και ο δικός του συγχρονισμός περιμένουν: {devices} (χρειάζονται τη νεότερη έκδοση του VesperTV). Ενημερώστε τες ή αφαιρέστε τες στις Συσκευές.",
  // Settings > Backup & devices > Storage.
  "Clearing posters & pictures…":
      "Διαγραφή αφισών και εικόνων…",
  "Posters & pictures cleared.":
      "Οι αφίσες και οι εικόνες διαγράφηκαν.",
  "No turned-off playlist keeps a catalog here.":
      "Καμία απενεργοποιημένη λίστα δεν κρατά κατάλογο εδώ.",
  "Free space from turned-off playlists?":
      "Απελευθέρωση χώρου από απενεργοποιημένες λίστες;",
  "The movies, shows and channel lists of playlists that are turned off (about {size}) are deleted. Turn one back on and it downloads them again at its next content update.":
      "Οι ταινίες, οι σειρές και οι λίστες καναλιών των απενεργοποιημένων λιστών (περίπου {size}) διαγράφονται. Αν ενεργοποιήσετε ξανά μία, τα κατεβάζει ξανά στην επόμενη ενημέρωση περιεχομένου.",
  "Free space":
      "Απελευθέρωση χώρου",
  "Freeing space…":
      "Απελευθέρωση χώρου…",
  "Turned-off playlists cleared.":
      "Οι απενεργοποιημένες λίστες άδειασαν.",
  "Compacting the databases…":
      "Συμπίεση των βάσεων δεδομένων…",
  "Not enough free space to compact. Free some space first.":
      "Δεν υπάρχει αρκετός ελεύθερος χώρος για συμπίεση. Ελευθερώστε πρώτα χώρο.",
  "The catalog is too big to compact safely on this device. Free space from turned-off playlists instead.":
      "Ο κατάλογος είναι πολύ μεγάλος για ασφαλή συμπίεση σε αυτή τη συσκευή. Απελευθερώστε αντί γι' αυτό χώρο από τις απενεργοποιημένες λίστες.",
  "The databases are already compact.":
      "Οι βάσεις δεδομένων είναι ήδη συμπιεσμένες.",
  "{size} saved.":
      "Εξοικονομήθηκαν {size}.",
  "This device is low on space. The options below can help.":
      "Αυτή η συσκευή έχει λίγο χώρο. Οι παρακάτω επιλογές μπορούν να βοηθήσουν.",
  "VesperTV uses {size}.":
      "Το VesperTV χρησιμοποιεί {size}.",
  "VesperTV uses {size}. Free on this device: {free}.":
      "Το VesperTV χρησιμοποιεί {size}. Ελεύθερα σε αυτή τη συσκευή: {free}.",
  "Movies & shows catalog":
      "Κατάλογος ταινιών και σειρών",
  "Posters & pictures":
      "Αφίσες και εικόνες",
  "Channel lists":
      "Λίστες καναλιών",
  "Live pause copy (while a channel plays)":
      "Αντίγραφο παύσης ζωντανού (όσο παίζει ένα κανάλι)",
  "Clear posters & pictures":
      "Διαγραφή αφισών και εικόνων",
  "{size}. They download again as they show.":
      "{size}. Κατεβαίνουν ξανά όταν εμφανίζονται.",
  "Free space from turned-off playlists":
      "Απελευθέρωση χώρου από απενεργοποιημένες λίστες",
  "About {size}. Asks first; their catalog downloads again if you turn one back on.":
      "Περίπου {size}. Ρωτά πρώτα· ο κατάλογός τους κατεβαίνει ξανά αν ενεργοποιήσετε μία.",
  "Compact the databases now":
      "Συμπίεση των βάσεων δεδομένων τώρα",
  "Rebuilds the catalog and guide files without their free space ({size} free inside them). On a big catalog it can take a minute or two.":
      "Ξαναφτιάχνει τα αρχεία του καταλόγου και του οδηγού χωρίς τον ελεύθερο χώρο τους ({size} ελεύθερα μέσα τους). Σε μεγάλο κατάλογο μπορεί να πάρει ένα ή δύο λεπτά.",
  "For small devices (off unless you turn them on)":
      "Για μικρές συσκευές (ανενεργές αν δεν τις ενεργοποιήσετε)",
  "Smaller picture cache (about 60 MB)":
      "Μικρότερη μνήμη εικόνων (περίπου 60 MB)",
  "Saves up to {size}. Posters you haven't seen in a while download again when they show, so a row can show empty cards for a moment.":
      "Εξοικονομεί έως {size}. Οι αφίσες που δεν έχετε δει για λίγο κατεβαίνουν ξανά όταν εμφανίζονται, οπότε μια σειρά μπορεί να δείξει κενές κάρτες για μια στιγμή.",
  "Compact automatically when idle":
      "Αυτόματη συμπίεση σε αδράνεια",
  "Keeps the catalog and guide files small. It runs only when VesperTV isn't in use, and only when it takes a few seconds; a longer one is left to Compact the databases now.":
      "Κρατά μικρά τα αρχεία του καταλόγου και του οδηγού. Εκτελείται μόνο όταν το VesperTV δεν χρησιμοποιείται, και μόνο όταν διαρκεί λίγα δευτερόλεπτα· μια μεγαλύτερη αφήνεται στη Συμπίεση των βάσεων δεδομένων τώρα.",
  "Shorter TV guide":
      "Μικρότερος οδηγός TV",
  "Catch-up channels keep only the last 2 hours of the guide. Their past programmes come back after the next guide update when you turn this off.":
      "Τα κανάλια catch-up κρατούν μόνο τις τελευταίες 2 ώρες του οδηγού. Τα περασμένα προγράμματά τους επιστρέφουν μετά την επόμενη ενημέρωση του οδηγού όταν το απενεργοποιήσετε.",
  "Saves about {size}. Catch-up channels keep only the last 2 hours of the guide, so their past programmes show no names. For people who don't use catch-up.":
      "Εξοικονομεί περίπου {size}. Τα κανάλια catch-up κρατούν μόνο τις τελευταίες 2 ώρες του οδηγού, οπότε τα περασμένα προγράμματά τους δεν έχουν όνομα. Για όσους δεν χρησιμοποιούν το catch-up.",
  "This device is low on space. {path} can help.":
      "Αυτή η συσκευή έχει λίγο χώρο. Το {path} μπορεί να βοηθήσει.",
  "What VesperTV keeps on this device, and room to free":
      "Τι κρατά το VesperTV σε αυτή τη συσκευή, και χώρος για απελευθέρωση",
  // Own Movies / TV Shows groups, the streaming-service sort.
  "An AI app wants to add {count} titles to your group {group}.":
      "Μια εφαρμογή AI θέλει να προσθέσει {count} τίτλους στην ομάδα σας {group}.",
  "An AI app wants to remove {count} titles from your group {group}.":
      "Μια εφαρμογή AI θέλει να αφαιρέσει {count} τίτλους από την ομάδα σας {group}.",
  "An AI app wants to sort {count} titles into groups by streaming service.":
      "Μια εφαρμογή AI θέλει να ταξινομήσει {count} τίτλους σε ομάδες ανά υπηρεσία streaming.",
  "An AI app wants to hide the provider's categories in {tab}.":
      "Μια εφαρμογή AI θέλει να κρύψει τις κατηγορίες του παρόχου στο {tab}.",
  "Sorting titles · {n} of {total}":
      "Ταξινόμηση τίτλων · {n} από {total}",
  "Other services":
      "Άλλες υπηρεσίες",
  "Not on a streaming service":
      "Σε καμία υπηρεσία streaming",
  "Show the provider's categories again":
      "Εμφάνιση ξανά των κατηγοριών του παρόχου",
  "Stop sorting titles":
      "Διακοπή ταξινόμησης τίτλων",
  "{group} deleted. Its titles stay in their categories.":
      "Η ομάδα {group} διαγράφηκε. Οι τίτλοι της μένουν στις κατηγορίες τους.",
  "Where-to-watch data by JustWatch (via TMDB), not affiliated with VesperTV.":
      "Δεδομένα για το πού να δείτε από το JustWatch (μέσω TMDB), χωρίς σχέση με το VesperTV.",
  // Settings > Help > Reset VesperTV (2026-12-18).
  "Your backups and your other devices on the sync stay.":
      "Τα αντίγραφα ασφαλείας και οι άλλες συγχρονισμένες συσκευές σας μένουν.",
  "Reset VesperTV":
      "Επαναφορά του VesperTV",
  "Erase this device and start like a fresh install":
      "Διαγραφή αυτής της συσκευής και εκκίνηση σαν νέα εγκατάσταση",
  "Reset VesperTV isn't available on a Kids profile.":
      "Η επαναφορά του VesperTV δεν είναι διαθέσιμη σε παιδικό προφίλ.",
  "Reset VesperTV is off while someone helps you through Remote assistance.":
      "Η επαναφορά του VesperTV είναι ανενεργή όσο κάποιος σας βοηθά μέσω απομακρυσμένης βοήθειας.",
  "Couldn't erase VesperTV. Nothing was changed.":
      "Δεν ήταν δυνατή η διαγραφή του VesperTV. Δεν άλλαξε τίποτα.",
  "Settings, playlists, profiles and their photos":
      "Ρυθμίσεις, λίστες, προφίλ και οι φωτογραφίες τους",
  "The TV guide and the movie and show catalogs":
      "Ο οδηγός TV και οι κατάλογοι ταινιών και σειρών",
  "Media Hub sources and every sign-in: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard":
      "Οι πηγές του Media Hub και κάθε σύνδεση: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard",
  "Recordings and downloads on this device, also those in VesperTV's folder on a USB drive or SD card":
      "Οι εγγραφές και οι λήψεις σε αυτή τη συσκευή, και όσες βρίσκονται στον φάκελο του VesperTV σε USB ή κάρτα SD",
  "Recordings and downloads kept in VesperTV's own storage":
      "Οι εγγραφές και οι λήψεις στον χώρο αποθήκευσης του VesperTV",
  "Saved pictures, caches and the log":
      "Οι αποθηκευμένες εικόνες, η προσωρινή μνήμη και το αρχείο καταγραφής",
  "Your backups ({place})":
      "Τα αντίγραφα ασφαλείας σας ({place})",
  "Files on a network folder":
      "Τα αρχεία σε φάκελο δικτύου",
  "Files on a USB drive or SD card":
      "Τα αρχεία σε USB ή κάρτα SD",
  "Your other devices on the sync":
      "Οι άλλες συγχρονισμένες συσκευές σας",
  "Close VesperTV and open it again. It starts like a fresh install.":
      "Κλείστε το VesperTV και ανοίξτε το ξανά. Ξεκινά σαν νέα εγκατάσταση.",
  "Erases everything VesperTV keeps on this device. It then starts like a fresh install.":
      "Διαγράφει ό,τι κρατά το VesperTV σε αυτή τη συσκευή. Μετά ξεκινά σαν νέα εγκατάσταση.",
  "What goes":
      "Τι διαγράφεται",
  "What stays":
      "Τι μένει",
  "Make a backup first":
      "Δημιουργήστε πρώτα αντίγραφο ασφαλείας",
  "Opens Backup & restore":
      "Ανοίγει τα Αντίγραφα ασφαλείας και επαναφορά",
  "Also take this device off the sync":
      "Αφαίρεση και αυτής της συσκευής από τον συγχρονισμό",
  "Frees its place for another device. Your other devices keep everything.":
      "Ελευθερώνει τη θέση του για άλλη συσκευή. Οι άλλες συσκευές σας τα κρατούν όλα.",
  "Erasing...":
      "Διαγραφή...",
  "Erase and start fresh":
      "Διαγραφή και νέα αρχή",
  "VesperTV starts again on its own.":
      "Το VesperTV ξεκινά ξανά μόνο του.",
  "VesperTV closes. Open it again to start fresh.":
      "Το VesperTV κλείνει. Ανοίξτε το ξανά για νέα αρχή.",
  "Then close VesperTV and open it again.":
      "Μετά κλείστε το VesperTV και ανοίξτε το ξανά.",
  "Erase everything on this device?":
      "Διαγραφή όλων σε αυτή τη συσκευή;",
  "This can't be undone.":
      "Δεν μπορεί να αναιρεθεί.",
  "Erase":
      "Διαγραφή",
  // Settings > Appearance > Look > Deep blue (2026-12-18).
  "Deep blue":
      "Βαθύ μπλε",
  "The original look on a deep night-sky blue with golden stars, and now and then a shooting star. Turns Frost theme and OLED black off. Just for this profile.":
      "Η αρχική εμφάνιση σε βαθύ μπλε νυχτερινού ουρανού με χρυσά αστέρια και, πού και πού, ένα πεφταστέρι. Απενεργοποιεί το Θέμα παγωμένου γυαλιού και το Μαύρο OLED. Μόνο για αυτό το προφίλ.",
  "ESPN refused the VPN helper too: in your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "Το ESPN απέρριψε και τον βοηθό VPN: στην εφαρμογή VPN, αφήστε το VesperTV VPN helper εκτός VPN (split tunneling).",
  "ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the VPN helper (Settings > Sports Trak) and leave it out of the VPN.":
      "Το ESPN απέρριψε αυτή τη σύνδεση. Τα VPN συχνά μπλοκάρονται: δοκιμάστε άλλον διακομιστή VPN, κλείστε το VPN ή προσθέστε τον βοηθό VPN (Ρυθμίσεις > Sports Trak) και αφήστε τον εκτός VPN.",
  "Your VPN's address is blocked by the scores service. Add the free VesperTV VPN helper: it asks for the scores on your own connection, while VesperTV and your channels stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Η υπηρεσία αποτελεσμάτων μπλοκάρει τη διεύθυνση του VPN σας. Προσθέστε τον δωρεάν βοηθό VPN του VesperTV: ζητά τα αποτελέσματα από τη δική σας σύνδεση, ενώ το VesperTV και τα κανάλια σας μένουν στο VPN. Μετά αφήστε τον εκτός VPN στην εφαρμογή VPN.",
  "Your VPN's address is blocked by the music service. Add the free VesperTV VPN helper: it looks songs up on your own connection, while VesperTV and your music stay in the VPN. Then leave it out of the VPN in your VPN app.":
      "Η υπηρεσία μουσικής μπλοκάρει τη διεύθυνση του VPN σας. Προσθέστε τον δωρεάν βοηθό VPN του VesperTV: ψάχνει τα τραγούδια από τη δική σας σύνδεση, ενώ το VesperTV και η μουσική σας μένουν στο VPN. Μετά αφήστε τον εκτός VPN στην εφαρμογή VPN.",
  "Your VPN helper only does scores. Update it so V-Musik can look songs up through it too.":
      "Ο βοηθός VPN σας κάνει μόνο αποτελέσματα. Ενημερώστε τον ώστε το V-Musik να ψάχνει και τραγούδια μέσω αυτού.",
  "The VPN helper is installed but still inside the VPN. In your VPN app, leave VesperTV VPN helper out of the VPN: look for split tunneling, apps to bypass or exclude apps.":
      "Ο βοηθός VPN είναι εγκατεστημένος αλλά ακόμα μέσα στο VPN. Στην εφαρμογή VPN, αφήστε το VesperTV VPN helper εκτός VPN: ψάξτε split tunneling, εφαρμογές παράκαμψης ή εξαίρεση εφαρμογών.",
  "Add the VPN helper":
      "Προσθήκη βοηθού VPN",
  "Update the VPN helper":
      "Ενημέρωση βοηθού VPN",
  "Open VPN settings":
      "Ρυθμίσεις VPN",
  "Open your VPN app and look for split tunneling (apps to bypass).":
      "Ανοίξτε την εφαρμογή VPN και ψάξτε το split tunneling (εφαρμογές παράκαμψης).",
  "Music refused on this VPN":
      "Η μουσική απορρίφθηκε σε αυτό το VPN",
  "VPN helper installed":
      "Ο βοηθός VPN είναι εγκατεστημένος",
  "ESPN, where Sports Trak gets its scores, and V-Musik's song lookups refuse most VPN servers. The free VesperTV VPN helper is a small separate app: leave it out of your VPN (split tunneling) and those requests skip the VPN, while VesperTV, your channels and your music stay in it. It only does that, only for VesperTV.":
      "Το ESPN, από όπου το Sports Trak παίρνει τα αποτελέσματα, και οι αναζητήσεις τραγουδιών του V-Musik απορρίπτουν τους περισσότερους διακομιστές VPN. Ο δωρεάν βοηθός VPN του VesperTV είναι μια μικρή ξεχωριστή εφαρμογή: αφήστε τον εκτός VPN (split tunneling) και αυτά τα αιτήματα παρακάμπτουν το VPN, ενώ το VesperTV, τα κανάλια και η μουσική σας μένουν σε αυτό. Κάνει μόνο αυτό, μόνο για το VesperTV.",
  "The VPN helper is installed. In your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).":
      "Ο βοηθός VPN είναι εγκατεστημένος. Στην εφαρμογή VPN, αφήστε το VesperTV VPN helper εκτός VPN (split tunneling).",
  "A QR code for a phone on the same Wi-Fi: live charts of the stream playing on this TV (download speed against what it needs, buffer, freezes, reconnects, source switches), the last 5, 15 or 60 minutes. The player's Stream info shows the same code.":
      "Ένας κωδικός QR για ένα τηλέφωνο στο ίδιο Wi-Fi: ζωντανά γραφήματα της ροής που παίζει σε αυτή την τηλεόραση (ταχύτητα λήψης σε σχέση με όσα χρειάζεται, buffer, παγώματα, επανασυνδέσεις, αλλαγές πηγής), για τα τελευταία 5, 15 ή 60 λεπτά. Οι πληροφορίες ροής του player δείχνουν τον ίδιο κωδικό.",
  "Channel":
      "Κανάλι",
  "Connections in use":
      "Συνδέσεις σε χρήση",
  "Delivery vs real time":
      "Παράδοση σε σχέση με πραγματικό χρόνο",
  "Frozen picture":
      "Παγωμένη εικόνα",
  "Live charts of the stream playing here":
      "Ζωντανά γραφήματα της ροής που παίζει εδώ",
  "Live charts on your phone (same Wi-Fi)":
      "Ζωντανά γραφήματα στο τηλέφωνό σας (ίδιο Wi-Fi)",
  "Longest wait for data (60 s)":
      "Μεγαλύτερη αναμονή δεδομένων (60 s)",
  "Nothing is playing on the TV.":
      "Δεν παίζει τίποτα στην τηλεόραση.",
  "Nothing yet.":
      "Τίποτα ακόμα.",
  "Picture changed":
      "Η εικόνα άλλαξε",
  "Rebuffer":
      "Αναμονή buffer",
  "Reconnect":
      "Επανασύνδεση",
  "Restart loop":
      "Βρόχος επανεκκίνησης",
  "Scan the code with a phone on the same Wi-Fi: it shows the stream playing on this TV, live: download speed against what the stream needs, the buffer, waits, freezes, reconnects and source switches, over the last 5, 15 or 60 minutes. Nothing leaves your home network, and it stops by itself 15 minutes after the phone closes it.":
      "Σαρώστε τον κωδικό με ένα τηλέφωνο στο ίδιο Wi-Fi: δείχνει τη ροή που παίζει σε αυτή την τηλεόραση, ζωντανά: την ταχύτητα λήψης σε σχέση με όσα χρειάζεται η ροή, το buffer, τις αναμονές, τα παγώματα, τις επανασυνδέσεις και τις αλλαγές πηγής, για τα τελευταία 5, 15 ή 60 λεπτά. Τίποτα δεν φεύγει από το δίκτυο του σπιτιού σας, και σταματά μόνο του 15 λεπτά αφού το κλείσει το τηλέφωνο.",
  "Screen":
      "Οθόνη",
  "Source switch":
      "Αλλαγή πηγής",
  "Source switch in the stream":
      "Αλλαγή πηγής μέσα στη ροή",
  "Stop the dashboard":
      "Διακοπή του πίνακα",
  "Stream dashboard":
      "Πίνακας ροής",
  "Stream dashboard on your phone":
      "Πίνακας ροής στο τηλέφωνό σας",
  "The TV stopped the dashboard. Open it again on the TV.":
      "Η τηλεόραση σταμάτησε τον πίνακα. Ανοίξτε τον ξανά στην τηλεόραση.",
  "Time jump":
      "Άλμα χρόνου",
  "Waiting for the TV…":
      "Αναμονή για την τηλεόραση…",
  "What happened":
      "Τι έγινε",
  "Average":
      "Μέσος όρος",
  "Highest":
      "Μέγιστο",
  "Lowest":
      "Ελάχιστο",
  "Compare":
      "Σύγκριση",
  "Live charts":
      "Ζωντανά διαγράμματα",
  "Longest wait for data":
      "Μεγαλύτερη αναμονή για δεδομένα",
  "Played for {time}":
      "Παιζόταν για {time}",
  "Switch to another source of this channel to compare them here.":
      "Αλλάξτε σε άλλη πηγή αυτού του καναλιού για να τις συγκρίνετε εδώ.",
  "Bits per pixel":
      "Bit ανά pixel",
  "Copy {n}":
      "Αντίγραφο {n}",
  "Data per pixel per frame: higher = less compressed. Compare it between copies with the same frame rate, or read it with fps.":
      "Δεδομένα ανά pixel ανά καρέ: υψηλότερο = λιγότερη συμπίεση. Συγκρίνετέ το μεταξύ αντιγράφων με τον ίδιο ρυθμό καρέ ή διαβάστε το μαζί με τα fps.",
  "{n} min":
      "{n} λεπ.",
  "Add {name} to":
      "Προσθήκη του {name} σε",
  "Added to {group}":
      "Προστέθηκε στο {group}",
  "Already in {group}":
      "Ήδη στο {group}",
  "Your own groups are full: remove some titles first.":
      "Οι δικές σας ομάδες είναι γεμάτες: αφαιρέστε πρώτα μερικούς τίτλους.",
  "{group} created. Hold OK on a movie or show > Add to group… to add titles.":
      "Το {group} δημιουργήθηκε. Κρατήστε OK σε μια ταινία ή σειρά > Προσθήκη σε ομάδα… για να προσθέσετε τίτλους.",
  "These channels can't be moved here.":
      "Αυτά τα κανάλια δεν μετακινούνται εδώ.",
  "Favourites are sorted A–Z: pick Revert to original order to move.":
      "Τα αγαπημένα είναι ταξινομημένα Α–Ω: επιλέξτε Επαναφορά αρχικής σειράς για μετακίνηση.",
  "The ticked channels aren't in this group.":
      "Τα επιλεγμένα κανάλια δεν είναι σε αυτή την ομάδα.",
  "Move {count} channels to":
      "Μετακίνηση {count} καναλιών σε",
  "{count} moved to {group}":
      "{count} μετακινήθηκαν στο {group}",
  "Hide these groups":
      "Απόκρυψη αυτών των ομάδων",
  "{count} groups hidden":
      "{count} ομάδες κρυμμένες",
  "Groups are sorted A–Z: switch to Provider order to move.":
      "Οι ομάδες είναι ταξινομημένες Α–Ω: αλλάξτε σε Σειρά παρόχου για μετακίνηση.",
  "Switch {tv} to your profile first, then try again.":
      "Αλλάξτε πρώτα το {tv} στο προφίλ σας και δοκιμάστε ξανά.",
  "{phone} wants to play for {profile}. Switch to {profile} first.":
      "Το {phone} θέλει να παίξει κάτι για το {profile}. Αλλάξτε πρώτα στο {profile}.",
  "another profile":
      "άλλο προφίλ",
};

/// The texts that name debrid, torrent, usenet or Stremio-style add-on
/// services: never in an App Store build (`kAppStoreBinary`, lib/l10n/l10n.dart;
/// App Review 2.5.19, 2026-12-03).
const Map<String, String> kElStreams = {
  "Catalogs from Cinemeta": "Κατάλογοι από το Cinemeta",
  "Posters and episode details may still use Cinemeta when this is off.":
      "Οι αφίσες και οι λεπτομέρειες επεισοδίων μπορεί να χρησιμοποιούν το Cinemeta ακόμη κι όταν αυτό είναι ανενεργό.",
  "The Media Hub tab shows films and series from sources you add here. Any source that follows the catalog/stream add-on format works; a source that only offers streams by IMDb id gets its posters and episodes from Cinemeta. Only direct video links are played; torrent links are ignored.":
      "Η καρτέλα Media Hub δείχνει ταινίες και σειρές από πηγές που προσθέτετε εδώ. Λειτουργεί κάθε πηγή που ακολουθεί τη μορφή πρόσθετων κατάλογος/ροή· μια πηγή που προσφέρει μόνο ροές με IMDb id παίρνει αφίσες και επεισόδια από το Cinemeta. Παίζουν μόνο άμεσοι σύνδεσμοι βίντεο· οι σύνδεσμοι torrent αγνοούνται.",
  "Debrid accounts": "Λογαριασμοί debrid",
  "To watch with your Real-Debrid or TorBox account, add a Media Hub source that uses it, such as Torrentio or AIOStreams set up with your debrid key. Its movies and shows then appear in the Media Hub.":
      "Για να βλέπετε με τον λογαριασμό σας Real-Debrid ή TorBox, προσθέστε μια πηγή Media Hub που τον χρησιμοποιεί, όπως το Torrentio ή το AIOStreams ρυθμισμένο με το κλειδί debrid σας. Οι ταινίες και οι σειρές της εμφανίζονται τότε στο Media Hub.",
  "Optional. Some debrid sources answer Play with a short \"being downloaded\" video while your account fetches the title. With your key here, VesperTV asks your account directly and puts a \"Ready\" tag on the poster as soon as the title is there. Without a key it still works: VesperTV asks the source again every minute.":
      "Προαιρετικό. Ορισμένες πηγές debrid απαντούν στην Αναπαραγωγή με ένα σύντομο βίντεο «γίνεται λήψη» ενώ ο λογαριασμός σας φέρνει τον τίτλο. Με το κλειδί σας εδώ, το VesperTV ρωτά απευθείας τον λογαριασμό σας και βάζει την ετικέτα «Έτοιμο» στην αφίσα μόλις ο τίτλος είναι εκεί. Χωρίς κλειδί λειτουργεί επίσης: το VesperTV ρωτά ξανά την πηγή κάθε λεπτό.",
  "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Kept in VesperTV and only used to read your downloads list.":
      "Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (κλειδί API). Φυλάσσεται στο VesperTV και χρησιμοποιείται μόνο για την ανάγνωση της λίστας λήψεών σας.",
  "Real-Debrid API token": "Διακριτικό API Real-Debrid",
  "TorBox API key": "Κλειδί API TorBox",
  "Check your source or debrid account (plan limits, active downloads), or pick another stream.":
      "Ελέγξτε την πηγή ή τον λογαριασμό debrid (όρια πακέτου, ενεργές λήψεις) ή επιλέξτε άλλη ροή.",
  "Import from Stremio": "Εισαγωγή από το Stremio",
  "Couldn't reach Stremio. Check your internet connection.":
      "Δεν ήταν δυνατή η σύνδεση με το Stremio. Ελέγξτε τη σύνδεσή σας στο διαδίκτυο.",
  "Couldn't read your Stremio add-ons. Try again.":
      "Δεν ήταν δυνατή η ανάγνωση των πρόσθετων Stremio. Δοκιμάστε ξανά.",
  "Copy the add-ons from your Stremio account. Nothing is changed on your Stremio account.":
      "Αντιγράψτε τα πρόσθετα από τον λογαριασμό σας Stremio. Τίποτα δεν αλλάζει στον λογαριασμό σας.",
  "Then sign in to Stremio there. This page continues on its own.":
      "Μετά συνδεθείτε στο Stremio εκεί. Αυτή η σελίδα συνεχίζει μόνη της.",
  "Your Stremio account has no add-ons VesperTV can copy.":
      "Ο λογαριασμός σας Stremio δεν έχει πρόσθετα που μπορεί να αντιγράψει το VesperTV.",
  "Your Stremio add-ons. Untick any you don't want.":
      "Τα πρόσθετα Stremio σας. Αποεπιλέξτε όσα δεν θέλετε.",
  "Show Cinemeta catalog": "Εμφάνιση καταλόγου Cinemeta",
  "Show the default Popular, New and Featured rows and Cinemeta search results. Turn off to browse only your own catalogs. Posters and episode details may still use Cinemeta.":
      "Εμφάνιση των προεπιλεγμένων σειρών Δημοφιλή, Νέα και Προτεινόμενα και των αποτελεσμάτων αναζήτησης Cinemeta. Απενεργοποιήστε για περιήγηση μόνο στους δικούς σας καταλόγους. Οι αφίσες και οι λεπτομέρειες επεισοδίων ενδέχεται να εξακολουθούν να χρησιμοποιούν το Cinemeta.",
  "A link, Stremio, a media server or Trakt / Simkl":
      "Σύνδεσμος, Stremio, διακομιστής ή Trakt / Simkl",
  "By luckynumb3rs (stremio-perfect-setup). Its tiles show once your AIOMetadata has the same catalogs.":
      "Από τον luckynumb3rs (stremio-perfect-setup). Τα πλακίδιά του εμφανίζονται όταν το AIOMetadata σας έχει τους ίδιους καταλόγους.",
  "Torrents only": "Μόνο torrent",
  "Only torrent links were found, and {app} can't play torrents. Turn on a debrid service (Real-Debrid, TorBox…) in the add-on's settings so it sends direct links.":
      "Βρέθηκαν μόνο σύνδεσμοι torrent και το {app} δεν αναπαράγει torrent. Ενεργοποίησε μια υπηρεσία debrid (Real-Debrid, TorBox…) στις ρυθμίσεις του πρόσθετου ώστε να δίνει άμεσους συνδέσμους.",
  "Usenet only": "Μόνο usenet",
  "Only usenet streams were found, and {app} plays usenet on Android only for now. Here, set the add-on to a usenet service that sends links (TorBox, Easynews, NzbDAV…).":
      "Βρέθηκαν μόνο ροές usenet και το {app} παίζει usenet μόνο σε Android προς το παρόν. Εδώ, ρυθμίστε το πρόσθετο σε μια υπηρεσία usenet που στέλνει συνδέσμους (TorBox, Easynews, NzbDAV…).",
  "Opening the usenet file…": "Άνοιγμα του αρχείου usenet…",
  "New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta's catalog.":
      "Οι νέες ψηφιακές κυκλοφορίες ταινιών και σειρών στο Media Hub, με οποιοδήποτε πρόσθετο αναπαράγει τίτλους IMDb. Λειτουργεί με ή χωρίς τον κατάλογο Cinemeta.",
  // V-Musik's account and import, and Android-only YouTube texts.
  "On Fire TV sticks, a trailer that needs YouTube's own player plays full screen.":
      "Στα Fire TV Stick, ένα τρέιλερ που χρειάζεται τον player του YouTube παίζει σε πλήρη οθόνη.",
  "On: {app} can learn buttons like TV, YouTube or Prime. They keep their usual job outside {app}.":
      "Ενεργό: το {app} μπορεί να μάθει κουμπιά όπως TV, YouTube ή Prime. Έξω από το {app} κάνουν τη συνηθισμένη τους δουλειά.",
  "Off: to use buttons like TV, YouTube or Prime, turn on \"{name}\" in Android's Accessibility settings.":
      "Ανενεργό: για να χρησιμοποιήσετε κουμπιά όπως TV, YouTube ή Prime, ενεργοποιήστε το «{name}» στις ρυθμίσεις προσβασιμότητας του Android.",
  "To use buttons like TV, YouTube or Prime, add the free \"{name}\" add-on, a small separate app. Press OK to download and install it.":
      "Για να χρησιμοποιήσετε κουμπιά όπως TV, YouTube ή Prime, προσθέστε το δωρεάν πρόσθετο «{name}», μια μικρή ξεχωριστή εφαρμογή. Πατήστε OK για λήψη και εγκατάσταση.",
  "YouTube won't play trailers on this connection: it asks to confirm you're not a bot. Using a VPN? Try another server, or turn it off.":
      "Το YouTube δεν παίζει τρέιλερ σε αυτή τη σύνδεση: ζητά να επιβεβαιώσεις ότι δεν είσαι bot. Χρησιμοποιείς VPN; Δοκίμασε άλλον διακομιστή ή απενεργοποίησέ το.",
  "Import from Spotify":
      "Εισαγωγή από το Spotify",
  "A public Spotify playlist or album: its songs are found on YouTube Music and saved as your playlist.":
      "Μια δημόσια λίστα ή ένα άλμπουμ του Spotify: τα τραγούδια βρίσκονται στο YouTube Music και αποθηκεύονται ως δική σας λίστα.",
  "Spotify link":
      "Σύνδεσμος Spotify",
  "Spotify playlist or album link":
      "Σύνδεσμος λίστας ή άλμπουμ του Spotify",
  "That isn't a Spotify playlist or album link.":
      "Αυτός δεν είναι σύνδεσμος λίστας ή άλμπουμ του Spotify.",
  "Couldn't read that Spotify link. Is the playlist public?":
      "Δεν ήταν δυνατή η ανάγνωση αυτού του συνδέσμου Spotify. Είναι δημόσια η λίστα;",
  "Turns loud songs down to YouTube Music's level.":
      "Χαμηλώνει τα δυνατά τραγούδια στο επίπεδο του YouTube Music.",
  "From YouTube Music.":
      "Από το YouTube Music.",
  "YouTube Music didn't answer. Check the connection and try again.":
      "Το YouTube Music δεν απάντησε. Ελέγξτε τη σύνδεση και δοκιμάστε ξανά.",
  "YouTube Music didn't answer. Try again.":
      "Το YouTube Music δεν απάντησε. Δοκιμάστε ξανά.",
  "The music service is refusing this network: it asks to confirm you're not a bot. Try another network, like your phone's hotspot or a VPN. Already on a VPN? Try another server.":
      "Η υπηρεσία μουσικής απορρίπτει αυτό το δίκτυο: ζητά επιβεβαίωση ότι δεν είστε bot. Δοκιμάστε άλλο δίκτυο, όπως το hotspot του κινητού σας ή ένα VPN. Είστε ήδη σε VPN; Δοκιμάστε άλλον διακομιστή.",
  "Removes the V-Musik tab (music from YouTube Music).":
      "Αφαιρεί την καρτέλα V-Musik (μουσική από το YouTube Music).",
  "Spotify shows a playlist's first 100 songs: the rest weren't imported.":
      "Το Spotify δείχνει μόνο τα πρώτα 100 τραγούδια μιας λίστας: τα υπόλοιπα δεν εισήχθησαν.",
  "Signed out of YouTube Music on this device.":
      "Αποσυνδεθήκατε από το YouTube Music σε αυτή τη συσκευή.",
  "YouTube Music account":
      "Λογαριασμός YouTube Music",
  "Signed in to YouTube Music":
      "Συνδεθήκατε στο YouTube Music",
  "Add songs played here to my YouTube history":
      "Προσθήκη των τραγουδιών που παίζονται εδώ στο ιστορικό μου στο YouTube",
  "YouTube Music's own Quick picks then learn from what you play in V-Musik.":
      "Οι Γρήγορες επιλογές του ίδιου του YouTube Music μαθαίνουν τότε από ό,τι παίζετε στο V-Musik.",
  "YouTube Music signed this device out. Sign in again to see your own music.":
      "Το YouTube Music αποσύνδεσε αυτή τη συσκευή. Συνδεθείτε ξανά για να δείτε τη δική σας μουσική.",
  "Optional: sign in to see your own Quick picks and mixes, liked songs, playlists, albums and artists from YouTube Music.":
      "Προαιρετικά: συνδεθείτε για να δείτε τις δικές σας Γρήγορες επιλογές και μίξεις, τα αγαπημένα τραγούδια, τις λίστες αναπαραγωγής, τα άλμπουμ και τους καλλιτέχνες σας από το YouTube Music.",
  "Checking with YouTube Music…":
      "Έλεγχος με το YouTube Music…",
  "Sign in to YouTube Music for {tv}":
      "Σύνδεση στο YouTube Music για το {tv}",
  "Link YouTube Music on {tv}":
      "Σύνδεση του YouTube Music στο {tv}",
  "Your YouTube Music playlists":
      "Οι λίστες αναπαραγωγής σας στο YouTube Music",
  "Your YouTube Music albums":
      "Τα άλμπουμ σας στο YouTube Music",
  "Artists you follow on YouTube Music":
      "Καλλιτέχνες που ακολουθείτε στο YouTube Music",
  "YouTube Music account, bars, sound":
      "Λογαριασμός YouTube Music, γραμμές, ήχος",
  "Your whole library, one playlist, or through YouTube Music":
      "Ολόκληρη η βιβλιοθήκη σας, μία λίστα ή μέσω του YouTube Music",
  "Importing from Spotify: {n} of {total}":
      "Εισαγωγή από το Spotify: {n} από {total}",
  "Your whole Spotify library":
      "Ολόκληρη η βιβλιοθήκη σας στο Spotify",
  "Liked Songs, every playlist, saved albums and artists, from Spotify's own data download.":
      "Αγαπημένα τραγούδια, όλες οι λίστες, αποθηκευμένα άλμπουμ και καλλιτέχνες, από τη λήψη δεδομένων του ίδιου του Spotify.",
  "Through your YouTube Music account":
      "Μέσω του λογαριασμού σας στο YouTube Music",
  "A transfer service copies Spotify to YouTube Music; sign in here and it shows in Library.":
      "Μια υπηρεσία μεταφοράς αντιγράφει το Spotify στο YouTube Music· συνδεθείτε εδώ και εμφανίζεται στη Βιβλιοθήκη.",
  "That isn't Spotify's data download. Pick the ZIP from Spotify's email.":
      "Αυτό δεν είναι η λήψη δεδομένων του Spotify. Επιλέξτε το ZIP από το email του Spotify.",
  "V-Musik finds every song on YouTube Music and fills your Library: Liked Songs, playlists, saved albums and artists. Nothing is sent to VesperTV, and no Spotify sign-in is needed.":
      "Το V-Musik βρίσκει κάθε τραγούδι στο YouTube Music και γεμίζει τη Βιβλιοθήκη σας: αγαπημένα τραγούδια, λίστες, αποθηκευμένα άλμπουμ και καλλιτέχνες. Τίποτα δεν στέλνεται στο VesperTV και δεν χρειάζεται σύνδεση στο Spotify.",
  "1. Ask Spotify for your data":
      "1. Ζητήστε τα δεδομένα σας από το Spotify",
  "On spotify.com: Account > Privacy > Download your data. Tick Account data and ask for it. Spotify emails you a link when it's ready; it can take a few days.":
      "Στο spotify.com: Account > Privacy > Download your data. Επιλέξτε Account data και ζητήστε τα. Το Spotify σας στέλνει σύνδεσμο με email όταν είναι έτοιμα· μπορεί να χρειαστούν μερικές ημέρες.",
  "Spotify's privacy page":
      "Σελίδα απορρήτου του Spotify",
  "Scan this with your phone, on the same Wi-Fi, and pick the ZIP from Spotify's email.":
      "Σαρώστε αυτό με το τηλέφωνό σας, στο ίδιο Wi-Fi, και επιλέξτε το ZIP από το email του Spotify.",
  "The ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Το ZIP από το email του Spotify (my_spotify_data.zip), ή τα αρχεία JSON που περιέχει.",
  "Start my Quick picks from what I played on Spotify":
      "Οι Γρήγορες επιλογές μου να ξεκινούν από ό,τι άκουσα στο Spotify",
  "Also add them to my YouTube Music account":
      "Προσθήκη και στον λογαριασμό μου στο YouTube Music",
  "Liked Songs and playlists, so the YouTube Music app has them too.":
      "Αγαπημένα τραγούδια και λίστες, ώστε να τα έχει και η εφαρμογή YouTube Music.",
  "Each song is looked up on YouTube Music, so a big library takes a while ({n} songs). You can leave this page: it carries on while VesperTV is open.":
      "Κάθε τραγούδι αναζητείται στο YouTube Music, οπότε μια μεγάλη βιβλιοθήκη παίρνει χρόνο ({n} τραγούδια). Μπορείτε να φύγετε από αυτή τη σελίδα: συνεχίζει όσο το VesperTV είναι ανοιχτό.",
  "Finding your songs on YouTube Music: {n} of {total}":
      "Αναζήτηση των τραγουδιών σας στο YouTube Music: {n} από {total}",
  "Adding to your YouTube Music account: {n} of {total}":
      "Προσθήκη στον λογαριασμό σας στο YouTube Music: {n} από {total}",
  "{found} of {total} songs found on YouTube Music.":
      "Βρέθηκαν {found} από {total} τραγούδια στο YouTube Music.",
  "Your Quick picks start from what you played on Spotify.":
      "Οι Γρήγορες επιλογές σας ξεκινούν από ό,τι ακούσατε στο Spotify.",
  "On your YouTube Music account: {liked} liked songs, {playlists} playlists.":
      "Στον λογαριασμό σας στο YouTube Music: {liked} αγαπημένα τραγούδια, {playlists} λίστες.",
  "YouTube Music stopped answering part way. Import the same file again later: only what's missing is added.":
      "Το YouTube Music σταμάτησε να απαντά στη μέση. Εισαγάγετε ξανά το ίδιο αρχείο αργότερα: προστίθεται μόνο ό,τι λείπει.",
  "Not found on YouTube Music ({n})":
      "Δεν βρέθηκαν στο YouTube Music ({n})",
  "1. Copy Spotify to YouTube Music":
      "1. Αντιγράψτε το Spotify στο YouTube Music",
  "A transfer service such as TuneMyMusic or Soundiiz copies your Spotify playlists and liked songs to your YouTube Music account. Do it on your phone or computer. Their free plans copy a limited number of songs.":
      "Μια υπηρεσία μεταφοράς όπως το TuneMyMusic ή το Soundiiz αντιγράφει τις λίστες και τα αγαπημένα τραγούδια σας από το Spotify στον λογαριασμό σας στο YouTube Music. Κάντε το από το τηλέφωνο ή τον υπολογιστή σας. Τα δωρεάν πακέτα τους αντιγράφουν περιορισμένο αριθμό τραγουδιών.",
  "2. Sign in to YouTube Music here":
      "2. Συνδεθείτε εδώ στο YouTube Music",
  "Your YouTube Music playlists, albums and artists show in Library, with Liked Music among the playlists.":
      "Οι λίστες, τα άλμπουμ και οι καλλιτέχνες σας στο YouTube Music εμφανίζονται στη Βιβλιοθήκη, με τα αγαπημένα τραγούδια ανάμεσα στις λίστες.",
  "Send your Spotify data to {tv}":
      "Αποστολή των δεδομένων σας Spotify στο {tv}",
  "Pick the ZIP from Spotify's email (my_spotify_data.zip), or the JSON files inside it.":
      "Επιλέξτε το ZIP από το email του Spotify (my_spotify_data.zip), ή τα αρχεία JSON που περιέχει.",
  "Signed out by YouTube Music: sign in again":
      "Το YouTube Music σας αποσύνδεσε: συνδεθείτε ξανά",
  "V-Musik downloads no songs: they play from YouTube Music.":
      "Το V-Musik δεν κατεβάζει τραγούδια: παίζουν από το YouTube Music.",
  // Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate).
  "Add-ons, by their link (it ends with manifest.json). Several links at once work too.":
      "Add-ons, με τον σύνδεσμό τους (τελειώνει σε manifest.json). Λειτουργούν και πολλοί σύνδεσμοι μαζί.",
  "Import from Stremio: sign in once, then pick your add-ons.":
      "Εισαγωγή από το Stremio: συνδεθείτε μία φορά και επιλέξτε τα add-ons σας.",
  "V-Musik is the music tab. Sign in for your own quick picks, playlists and library, or bring your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "Το V-Musik είναι η καρτέλα μουσικής. Συνδεθείτε για τις δικές σας γρήγορες επιλογές, λίστες και βιβλιοθήκη, ή φέρτε τις λίστες σας από το Spotify. Και τα δύο είναι προαιρετικά και μένουν στις ρυθμίσεις του V-Musik.",
  "V-Musik is the music tab. Connect your YouTube Music account to bring in your quick picks, playlists, likes and library, or import your Spotify playlists. Both are optional and stay in V-Musik settings.":
      "Το V-Musik είναι η καρτέλα μουσικής. Συνδέστε τον λογαριασμό σας στο YouTube Music για να φέρετε τις γρήγορες επιλογές, τις λίστες, τα αγαπημένα και τη βιβλιοθήκη σας, ή εισαγάγετε τις λίστες σας από το Spotify. Και τα δύο είναι προαιρετικά και μένουν στις ρυθμίσεις του V-Musik.",
  "Connect YouTube Music":
      "Σύνδεση YouTube Music",
};
