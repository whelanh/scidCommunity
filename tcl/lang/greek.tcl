
# Κείμενο για ονόματα των μενού και των μηνυμάτων βοήθειας της γραμμής κατάστασης στα Ελληνικά.
# Τμήμα του Scid (Shane's Chess Information Database).
#
# Οδηγίες προσθήκης νέας γλώσσας:
#
# (4) Γράψτε την μετάφραση. Κάτι προϋποθέτει την αλλαγή ο,τιδήποτε "μέσα σε εισαγωγικά"
#     ή σε {μύστακες} για τις εντολές menuText, helpMsg και translate.
#
#     Μια εντολή μενού έχει την μορφή:
#         menuText L tag "Name..." underline {ΜήνυμαΒοήθειας...}
#
#     Ένα μήνυμα βοήθειας στην γραμμή κατάστασης έχει την μορφή:
#         helpMsg L tag {ΜήνυμαΒοήθειας...}
#
#     Η μετάφραση μιας γενικής λέξης ή μηνύματος έχει την μορφή:
#         translate L tag {μήνυμα...}
#
#     όπου "L" το σύμβολο για την γλώσα, "tag" το όνομα του μενού
#     ή το όνομα του κουμπιού της εφαρμογής, και "underline" είναι ο 
#     δείκτης του υπογραμμισμένου γράμματος μετρώντας από το μηδέν ως πρώτο γράμμα. Τα μενού
#     που εμφανίζονται στο ίδιο μενού πρέπει να έχουν διαφορετικό υπογραμμισμένο γράμμα.
#     Αν έχετε αμφιβιλίες, βάλτε σε όλους τους δείκτες "0" και θα τα αντιστοιχίσω με με υπογραμμισμένα
#     γράμματα όταν οι μεταφράσεις ενσωματωθούν στο Scid.
#
# Έχετε να προσθέσετε ή να διορθώσετε; Email: sgh@users.sourceforge.net
#
# Αυτή είναι μια πρώτη μετάφραση του παρόντος αρχείου. Οι συμβουλευτικές προτάσεις και
# διορθώσεις όσων χρησιμοποιούν το Scid είναι απαραίτητες, καθώς πολλά μηνύματα βοήθειας
# έχουν αποδοθεί αρκετά ελεύθερα ή, αντιθέτα, κυριολεκτικά! Είναι άμεση ανάγκη για την βελτίωση
# του Scid και της μετάφρασής του στα Ελληνικά, να επικοινωνήσετε με τον μεταφραστή του παρόντος
# κειμένου στη διεύθυνση tripalatos@gmail.com για κάθε σφάλμα ή παράλειψη!

proc setLanguage_G {} {

# File menu:
menuText G File "Αρχείο" 0
menuText G FileNew "Νέα..." 0 {Δημιουργείστε μια νέα βάση δεδομένων Scid}
menuText G FileOpen "Άνοιγμα..." 0 {Ανοίξτε μια υπάρχουσα βάση δεδομένων Scid}
menuText G FileClose "Κλείσμο" 0 {Κλείστε την ενεργή βάση δεδομένων Scid}
menuText G FileFinder "Αναζήτηση" 0 {Ανοίγει το παράθυρο Αναζήτησης Αρχείου}
menuText G FileBookmarks "Σελιδοδείκτες" 0 {Μενού σελιδοδεικτών (συντόμευση: Ctrl+B)}
menuText G FileBookmarksAdd "Προσθήκη σελιδοδείκτου" 0 \
  {Θέστε σελιδοδείκτη στην τρέχουσα βάση δεδομένων παρτίδων και στην θέση}
menuText G FileBookmarksFile "Αρχειοθέτηση σελιδοδείκτου" 0 \
  {Αρχειοθετήστε έναν σελιδοδείκτη για την τρέχουσα παρτίδα και θέση}
menuText G FileBookmarksEdit "Επεξεργασία σελιδοδεικτών..." 0 \
  {Επεξεργαστείτε τα μενού των σελιδοδεικτών}
menuText G FileBookmarksList "Εμφάνιση των καταλόγων ως απλή λίστα" 0 \
  {Εμφάνιση των καταλόγων των σελιδοδεικτών ως απλής λίστα και όχι ως υπομενού}
menuText G FileBookmarksSub "Εμφάνιση των καταλόγων ως υπομενού" 0 \
  {Εμφάνιση των καταλόγων των σελιδοδεικτών ως υπομενού και όχι ως απλή λίστα}
menuText G FileMaint "Συντήρηση" 0 {Εργαλείο συντήρησης βάσεων δεδομένων Scid}
menuText G FileMaintWin "Παράθυρο συντήρησης" 0 \
  {Ανοίξτε/Κλείστε το παράθυρο συντήρησης βάσης δεδομένων Scid}
menuText G FileMaintCompact "Συμπίεση βάσης δεδομένων..." 0 \
  {Συμπιέστε τα αρχεία βάσης δεδομένων απομακρύνοντας διαγραμμένες παρτίδες και μη χρησιμοποιημένα ονόματα}
menuText G FileMaintClass "Παρτίδες ταξινομημένες κατά ECO..." 2 \
  {Επανυπολογισμός των κωδικών ECO για όλες τις παρτίδες}
menuText G FileMaintSort "Ταξινόμηση βάσης δεδομένων..." 0 \
  {Ταξινομήστε όλες τις παρτίδες της βάσης δεδομένων}
menuText G FileMaintDelete "Διαγραφή δίδυμων παρτίδων..." 0 \
  {Βρήτε τις δίδυμες παρτίδες και προσδιορίστε τα για διαγραφή}
menuText G FileMaintTwin "Παράθυρο ελέγχου δίδυμων παρτίδων" 0 \
  {Άνοιγμα/ενημέρωση του παραθύρου ελέγχου δίδυμων παρτίδων}
menuText G FileMaintName "Ορθογραφία ονομάτων" 0 {Εργαλείο επεξεργασίας και ορθογραφίας ονομάτων}
menuText G FileMaintNameEditor "Επεξεργαστής ονομάτων" 0 \
  {Άνοιγμα/κλείσιμο του παραθύρου επεξεργαστή ονομάτων}
menuText G FileMaintNamePlayer "Έλεγχος ορθογραφίας των ονομάτων των παικτών..." 11 \
  {Ελέγξτε την ορθογραφία των ονομάτων των παικτών με την χρήση του αρχείου ελέγχου οθρογραφίας}
menuText G FileMaintNameEvent "Έλεγχος ορθογραφίας των ονομάτων των διοργανώσεων..." 11 \
  {Ελέγξτε την ορθογραφία των ονομάτων των διοργανώσεων με τη χρήση του αρχείου ελέγχου ορθογραφίας}
menuText G FileMaintNameSite "Έλεγχος ορθογραφίας των ονομάτων των τοποθεσιών..." 11 \
  {Ελέγξτε την ορθογραφία των ονομάτων των τοποθεσιών με την χρήση του αρχείου ελέγχου ορθογραφίας}
menuText G FileMaintNameRound "Έλεγχος οθρογραφίας των ονομάτων των περιόδων..." 11 \
  {Έλεγχος των ονομάτων των περιόδων του αγώνα με την χρήση του αρχείου ελέγχου ορθογραφίας}
menuText G FileReadOnly "Μόνο για ανάγνωση (Read-only)..." 0 \
  {Επεξεργαστείτε την τρέχουσα βάση δεδομένων ως μόνον για ανάγνωση, εμποδίζοντας τις αλλαγές}
menuText G FileSwitch "Μετάβαση στην βάση δεδομένων" 0 \
  {Μεταβείτε σε μια διαφορετική ανοιγμένη βάση δεδομένων}
menuText G FileOpenLichessTournament "Τουρνουά Open Lichess" 0 {Κατεβάστε και ανοίξτε ζωντανά παιχνίδια μετάδοσης τουρνουά Lichess}
menuText G FileImportLichess "Εισαγωγή Lichess μου" 0 {Εισαγάγετε παιχνίδια από τον λογαριασμό σας Lichess}
menuText G FileImportChessCom "Εισαγάγετε το my chess.com" 0 {Εισαγάγετε παιχνίδια από τον λογαριασμό σας στο chess.com}
menuText G FileExit "Έξοδος" 1 {Έξοδος από το Scid}
menuText G FileMaintFixBase "Διόρθωση βάσης" 0 {Προσπαθείστε να επισκευάσετε μια χαλασμένη βάση}

# Edit menu:
menuText G Edit "Επεξεργασία" 0
menuText G EditAdd "Προσθήκη βαριάντας" 0 {Προσθέστε την βαριάντα μιας κίνησης της παρτίδας}
menuText G EditDelete "Διαγραφή βαριάντας" 0 {Διαγράψτε την βαριάντα για αυτή την κίνηση}
menuText G EditFirst "Πρώτη βαριάντα" 5 \
  {Προαγωγή μιας βαριάντας στην πρώτη θέση της λίστας}
menuText G EditMain "Προαγωγή βαριάντας σε κύρια γραμμή" 21 \
  {Προαγωγή μιας βαριάντας ως κύρια γραμμή}
menuText G EditStrip "Απομάκρυνση" 2 {Απομακρύνετε τα σχόλια ή τις βαριάντες από αυτή τη παρτίδα}
menuText G EditUndo "Επαναφορά" 0 {Επαναφέρετε την τελευταία αλλαγή στην παρτίδα}
menuText G EditRedo "Ξανακάνω" 0 {Επαναλάβετε την τελευταία αλλαγή παιχνιδιού}
menuText G EditStripComments "Σχόλια" 0 \
  {Απομακρύνετε όλα τα σχόλια και τον υπομνηματισμό από αυτή τη παρτίδα}
menuText G EditStripCommentsNotAnnos "Σχόλια, όχι σχολιασμοί" 0 \
  {Απομακρύνετε τα σχόλια, αλλά διατηρήστε τους σχολιασμούς (NAGs) σε αυτή την παρτίδα}
menuText G EditStripVars "Βαριάντες" 0 {Απομακρύνετε όλες τις βαριάντες από αυτή τη παρτίδα}
menuText G EditStripAll "Σχόλια και παραλλαγές" 0 \
  {Αφαιρέστε όλα τα σχόλια, τους σχολιασμούς και τις παραλλαγές από αυτό το παιχνίδι}
menuText G EditStripBegin "Κινήσεις από την έναρξη" 1 \
  {Απομακρύνετε τις κινήσεις από την έναρξη της παρτίδας}
menuText G EditStripEnd "Κινήσεις από το φινάλε" 0 \
  {Απομακρύνετε τις κινήσεις φινάλε της παρτίδας}
menuText G EditReset "Άδειασμα της προσωρινής βάσης (Clipbase)" 0 \
  {Μηδενίστε την προσωρινή βάση δεδομένων (Clipbase) ώστε να αδειάσει πλήρως}
menuText G EditCopy "Αντιγραφή της παρτίδας στην προσωρινή βάση" 0 \
  {Αντιγραφή αυτής της παρτίδας στην προσωρινή βάση δεδομένων}
menuText G EditPaste "Επικόλληση της τελευταίας παρτίδας της προσωρινής βάσης (Clipbase)" 0 \
  {Επικολλήστε εδώ την ενεργή παρτίδα της προσωρινής βάσης}
menuText G EditPastePGN "Επικόλληση του κειμένου της προσωρινής μνήμης ως παρτίδας PGN..." 18 \
  {Μετατρέψτε το κείμενο της προσωρινής μνήμης ως παρτίδας με σχολιασμό PGN και επικολλήστε την εδώ}
menuText G EditNullMove "Null Move" 0 {Εισαγωγή μηδενικής κίνησης (παράλειψη κίνησης)}
menuText G EditSetup "Στήσιμο αρχικής σκακιέρας..." 0 \
  {Καθορίστε την θέση έναρξης αυτής της παρτίδας}
menuText G EditCopyBoard "Αντιγραφή θέσης" 6 \
  {Αντιγράψτε την τρέχουσα σκακιέρα στην προσωρινή μνήμη με σχολιασμό FEN}
menuText G EditPasteBoard "Επικόλληση σκακιέρας έναρξης" 12 \
  {Καθορίστε την σκακιέρα από την προσωρινή μνήμη}
menuText G ConfigureScid "Προτιμήσεις..." 0 {Διαμορφώστε όλες τις επιλογές για SCID}

# Game menu:
menuText G Game "Παρτίδα" 0
menuText G GameNew "Νέα παρτίδα" 0 \
  {Επαναφορά σε κενή παρτίδα, αναιρώντας κάθε αλλαγή}
menuText G GameFirst "Φόρτωση πρώτης παρτίδας" 5 {Φορτώστε την πρώτη φιλτραρισμένη παρτίδα}
menuText G GamePrev "Φόρτωση προηγούμενης παρτίδας" 5 {Φορτώστε την προηγούμενη φιλτραρισμένη παρτίδα}
menuText G GameReload "Επαναφόρτωση τρέχουσας παρτίδας" 3 \
  {Επαναφορτώστε την παρτίδα αυτή, αναιρώντας κάθε αλλαγή}
menuText G GameNext "Φόρτωση επόμενης παρτίδας" 7 {Φορτώστε την επόμενη φιλτραρισμένη παρτίδα}
menuText G GameLast "Φόρτωση τελευταίας παρτίδας" 8 {Φορτώστε την τελευταία φιλτραρισμένη παρτίδα}
menuText G GameRandom "Φόρτωση τυχαίας παρτίδας" 8 {Φορτώστε μια παρτίδα τυχαίου φιλτραρίσματος}
menuText G GameNumber "Φόρτωση αριθμού παρτίδας..." 5 \
  {Φορτώστε μια παρτίδα εισάγοντας τον αριθμό της}
menuText G GameReplace "Αποθήκευση: Αντικατάσταση παρτίδας..." 6 \
  {Αποθηκεύστε αυτή τη παρτίδα αντικαθιστώντας την παλαιότερη εκδοχή της}
menuText G GameAdd "Αποθήκευση: Προσθήκη νέας παρτίδας..." 6 \
  {Αποθηκεύστε αυτή τη παρτίδα ως νέα παρτίδα στην βάση δεδομένων}
menuText G GameDelete "Διαγραφή παιχνιδιού" 0 {Εναλλαγή σημαίας διαγραφής του τρέχοντος παιχνιδιού}
menuText G GameDeepest "Αναγνώριση ανοίγματος" 0 \
  {Μετάβαση στην πιο προχωρημένη θέση της παρτίδας που αναφέρεται στην ECO}
menuText G GameGotoMove "Μετάβαση στην κίνηση με αριθμό..." 5 \
  {Μετάβαση στην κίνηση με συγκεκριμένο αριθμό στην τρέχουσα παρτίδα}
menuText G GameNovelty "Αναζήτηση νεοτερισμού..." 7 \
  {Βρείτε την πρώτη κίνηση αυτής της παρτίδας που δεν έχει παιχθεί ποτέ}
menuText G PlayTournament "Παίξτε Τουρνουά..." 0 \
    {Παίξτε ένα τουρνουά κινητήρα}

# Search Menu:
menuText G Search "Αναζήτηση" 0
menuText G SearchQuickFind "Γρήγορη εύρεση..." 0 {Εντολές αναζήτησης, παράθυρα, βάσεις δεδομένων, ανοίγματα, μηχανές, προτιμήσεις και βοήθεια}
menuText G SearchReset "Μηδενισμός φίλτρων" 0 {Μηδενίστε τα φίλτρα ώστε να συμπεριληφθούν όλες οι παρτίδες}
menuText G SearchResetAll "Επαναφορά φίλτρων σε όλες τις ανοιχτές βάσεις δεδομένων" 0 {Συμπεριλάβετε κάθε παιχνίδι στο φίλτρο κάθε ανοιχτής βάσης δεδομένων}
menuText G SearchNegate "Αναίρεση φίλτρου" 0 {Αναιρέστε το φίλτρο ώστε να συμπεριληφθούν μόνο εξαιρεταίες παρτίδες}
menuText G SearchCurrent "Τρέχουσα σκακιέρα..." 0 {Αναζητήστε την τρέχουσα θέση της σκακιέρας}
menuText G SearchHeader "Κεφαλίδα..." 0 {Αναζήτηση βάσει των πληροφοριών κεφαλίδας (παίκτης, διοργάωνση, κλπ)}
menuText G SearchMaterial "Υλικό/Διάταξη..." 0 {Αναζήτηση για υλικό ή διάταξη σκακιέρας}
menuText G SearchMoves "Κινήσεις..." 0 {Αναζητήστε μια ακολουθία κινήσεων στην κύρια γραμμή}
menuText G SearchCQL "CQL..." 0 {Αναζήτηση με ερώτημα Chess Query Language}
menuText G SearchComments "Αναζήτηση σχολίων..." 0 {Αναζητήστε τα σχόλια των παιχνιδιών στο τρέχον φίλτρο}
menuText G SearchUsing "Με χρήση αρχείου αναζήτησης..." 0 {Αναζήτηση με την χρήση ενός αρχείου SearchOptions}

# Windows menu:
menuText G Windows "Παράθυρα" 0
menuText G WindowsComment "Συντάκτης σχολίων" 0 {Ανοίξτε/κλείστε τον συντάκτη σχολίων}
menuText G WindowsGList "Λίστα παρτίδων" 0 {Ανοίξτε/κλείστε το παράθυρο με την λίστα των παρτίδων}
menuText G WindowsPGN "Παράθυρο PGN" 0 \
  {Ανοίξτε/κλείστε το παράθυρο PGN (σχολιασμός παρτίδας)}
menuText G WindowsPList "Αναζήτηση παίκτου" 2 {Ανοίξτε/κλείστε την εύρεση παίκτου}
menuText G WindowsTmt "Αναζήτηση προκριματικών" 2 {Άνοιγμα/κλείσιμο της αναζήτησης τουρνουά}
menuText G WindowsSwitcher "Εναλλαγή βάσης δεδομένωνDatabase switcher" 0 \
  {Άνοιγμα/κλείσιμο του παραθύρου εναλλαγής βάσης δεδομένων}
menuText G WindowsMaint "Παράθυρο συντήρησης" 0 \
  {Άνοιγμα/κλείσιμο του παραθύρου συντήρησης}
menuText G WindowsECO "Φυλλομετρητής ECO" 0 {Άνοιγμα/κλείσιμο του παραθύρου του φυλλομετρητή ECO}
menuText G WindowsStats "Παράθυρο στατιστικών" 0 \
  {Άνοιγμα/κλείσιμο του παραθύρου φιλτραρίσματος στατιστικών}
menuText G WindowsTree "Παράθυρο δένδρου" 0 {Άνοιγμα/κλείσιμο του παραθύρου δένδρου}
menuText G WindowsBook "Παράθυρο βιβλίου" 0 {Άνοιγμα/κλείσιμο του παραθύρου του βιβλίου}
menuText G WindowsCorrChess "Παράθυρο αλληλογραφίας" 0 {Άνοιγμα/κλείσιμο του παραθύρου αλληλογραφίας}
menuText G WindowsGraph "Γράφημα ανάλυσης" 0 {Ανοίξτε το παράθυρο Γράφημα με τους χρόνους και τις αξιολογήσεις των κινήσεων}
menuText G WindowsWebInterface "Διασύνδεση Ιστού" 0 {Ξεκινήστε τη διεπαφή Ιστού και ανοίξτε την στο πρόγραμμα περιήγησής σας (εξυπηρετεί τον φάκελο βάσεων και τις βάσεις δεδομένων που χρησιμοποιήσατε πρόσφατα)}
menuText G WindowsWebStop "Διακοπή της διεπαφής Ιστού" 1 {Διακόψτε τη διεπαφή ιστού}
menuText G WindowsPresentationBoard "Συμβούλιο παρουσίασης" 0 {Ανοίξτε/κλείστε ένα παράθυρο μόνο για πλακέτα που ακολουθεί την κύρια πλακέτα, για προβολέα ή δεύτερη οθόνη}
menuText G WindowsPresentationFreeze "Πίνακας παρουσίασης Freeze" 0 {Διακοπή/συνέχιση του πίνακα παρουσίασης, ώστε το παιχνίδι να μπορεί να πλοηγηθεί χωρίς να το δει το κοινό}
translate G PresentationFrozen {Frozen - ο πίνακας παρουσίασης δεν ακολουθεί}

menuText G WindowsEPD "Παράθυρο EPD..." 0 {Ανοίξτε ένα παράθυρο επεξεργασίας EPD (αρχείο θέσης).}

# EPD window:
translate G EpdPasteAnal {Ανάλυση επικόλλησης}
translate G EpdSortOpcodes {Ταξινόμηση κωδικών λειτουργίας}
translate G EpdAddPosition {Προσθήκη θέσης}
translate G EpdFindPos {Εύρεση θέσης στο παιχνίδι}
translate G EpdAnalPosition {Ανάλυση θέσεων...}
translate G EpdStripOpcodes {Αφαιρέστε τους κωδικούς λειτουργίας...}
translate G EpdAnnotateTime {Δευτερόλεπτα ανά θέση}
translate G EpdCountBestMoves {Μετρήστε τις καλύτερες κινήσεις}
translate G EpdSaveLog {Αποθηκεύστε τα αποτελέσματα στο αρχείο}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate G EpdAnalysisTitle {Ανάλυση EPD}
translate G EpdAnalysisRunning {Μια άλλη ανάλυση EPD εκτελείται ήδη.}
translate G EpdAnalysisMinTime {Ο χρόνος ανάλυσης πρέπει να είναι τουλάχιστον 1 δευτερόλεπτο.}
translate G EpdAnalysisStartFailed {Αποτυχία εκκίνησης του κινητήρα ανάλυσης: %s}
translate G EpdAnalysisError {Σφάλμα ανάλυσης EPD: %s}
translate G EpdAnalysisStopped {Η ανάλυση σταμάτησε.}
translate G EpdAnalysisStopping {Στάθμευση...}
translate G EpdEngineNotStarted {ο κινητήρας δεν ξεκίνησε την αναζήτηση}
translate G EpdEngineNoResult {ο κινητήρας δεν επέστρεψε κανένα αποτέλεσμα}
translate G EpdSearchAlreadyRunning {εκτελείται ήδη μια αναζήτηση}
translate G EpdNoEngineConfigured {κανένας κινητήρας δεν έχει ρυθμιστεί}
translate G EpdOnlyUci {Υποστηρίζονται μόνο κινητήρες UCI}
translate G EpdEngineDisconnected {ο κινητήρας αποσυνδέθηκε}
translate G EpdEngineNoAnswer {ο κινητήρας δεν απάντησε}
translate G EpdDontSave {Μην Αποθήκευση}
translate G EpdReadOnly {μόνο για ανάγνωση}
translate G EpdAltered {αλλοιώθηκε}
translate G EpdNoMoves {χωρίς κινήσεις}
translate G positions {θέσεις}
translate G EpdDeleteRow {Διαγραφή σειράς}
translate G EpdCloseWarning {Αυτό το αρχείο EPD έχει τροποποιηθεί.\nΘέλετε να το αποθηκεύσετε;}
translate G EpdDeletePosition {Διαγραφή θέσης}
translate G EpdCopyRecord {Αντιγραφή εγγραφής}
translate G EpdPasteRecord {Επικόλληση εγγραφής}

# Tools menu:
menuText G Tools "Εργαλεία" 0
menuText G ToolsConfigureEngines "Διαμόρφωση μηχανών" 10 {Διαχειριστείτε τη διαμόρφωση των κινητήρων}
menuText G ToolsEngineWindow "Παράθυρο κινητήρα..." 0 {Ανοίξτε ένα παράθυρο σκακιστική μηχανή}
menuText G ToolsCross "Συγκριτικός πίνακας" 0 {Εμφανήστε τον συγκριτικό πίνακα προκριματικών γι' αυτή τη παρτίδα}
menuText G ToolsFilterGraph "Γράφημα σχετικού φίλτρου" 12 {Άνοιγμα/κλείσιμο του παραθύρου των φίλτρων γραφημάτων σχετικών τιμών}
menuText G ToolsAbsFilterGraph "Γράφημα απόλυτου φίλτρου" 7 {Άνοιγμα/κλείσιμο του παραθύρου των φίλτρων γραφημάτων απολύτων τιμών}
menuText G ToolsOpReport "Αναφορά ανοίγματος" 0 {Δημιουργήστε μια αναφορά για το άνοιγμα της τρέχουσας θέσης}
menuText G ToolsOpenBaseAsTree "Άνοιγμα βάσης ως δένδρου..." 0   {Ανοίξτε μια βάση και χρησιμοποιείστε την στο παράθυρο δένδρου}
menuText G ToolsOpenRecentBaseAsTree "Άνοιγμα πρόσφατης βάσης ως δένδρου" 0   {Ανοίξτε μια πρόσφατη βάση και χρησιμοποιήστε την μέσα από το παράθυρο του δένδρου}
menuText G ToolsTracker "Ανιχνευτής κομματιού"  6 {Ανοίξτε το παράθυρο του ανιχνευτή κομματιού}
menuText G ToolsTraining "Προπόνηση"  0 {Προπονητικά εργαλεία (τακτικές, ανοίγματα...)}
menuText G ToolsPlayVsEngine "Παίξτε εναντίον του κινητήρα"  0 {Παίξτε ένα παιχνίδι ενάντια σε μια μηχανή σκακιού}
menuText G ToolsTrainOpenings "Ανοίγματα"  0 {Προπονηθείτε με ένα ρεπερτόριο}
menuText G ToolsTrainTactics "Τακτικές"  0 {Επιλύστε τακτικές}
menuText G ToolsTrainFindBestMove "Εύρεση καλύτερης κίνησης"  0 {Βρείτε την καλύτερη κίνηση}
menuText G ToolsTrainFics "Παιχνίδι στον FICS"  0 {Παίξτε στο freechess.org}
menuText G ToolsEngineTournament "Τουρνουά μηχανών"  0 {Ξεκινήστε ένα τουρνουά ανάμεσα σε μηχανές σκακιού}
menuText G ToolsTimeAnalysis "Ανάλυση χρόνου" 0 {Εμφάνιση γραφήματος ώρας ρολογιού για το τρέχον παιχνίδι}
menuText G ToolsBookTuning "Συντονισμός βιβλίου" 0 {Συντονισμός βιβλίου}
menuText G ToolsCtgConvert "Μετατροπή CTG σε OBR..." 0 {Μετατρέψτε ένα βιβλίο ChessBase CTG σε βιβλίο OpenBook Rich (.obr).}
menuText G ToolsOpeningBuilder "Άνοιγμα Builder..." 0 {Προσθέστε στο ανοιχτό παιχνίδι, από τη θέση του ταμπλό, τις γραμμές του ρεπερτορίου για μελέτη}
menuText G ToolsRapidAnnotate "Σχολιασμός από το γράφημα βαθμολογίας" 0 {Γράψτε τις αξιολογήσεις και τους σχολιασμούς του γραφήματος βαθμολογίας του κινητήρα στο τρέχον παιχνίδι (Ctrl+Shift+A)}
menuText G ToolsDownloadTWIC "Λήψη παιχνιδιών TWIC" 0 {Λήψη των τελευταίων παιχνιδιών The Week In Chess (TWIC)}
menuText G ToolsConnectHardware "Σύνδεση περιφερειακού" 8 {Συνδέστε εξωτερικό περιφερειακό}

menuText G ToolsPInfo "Πληροφορίες παίκτη"  0 \
  {Άνοιγμα/ενημέρωση του παραθύρου πληροφοριών παίκτη}
menuText G ToolsPlayerReport "Δελτίο παίκτη..." 3 \
  {Δημιουργήστε δελτίο για έναν παίκτη}
menuText G ToolsRating "Γράφημα βαθμολόγησης" 0 \
  {Δημιουργήστε γράφημα του ιστορικού βαθμολόγησης των παικτών της τρέχουσας παρτίδας}
menuText G ToolsExpCurrent "Εξαγωγή τρέχουσας παρτίδας" 8 \
  {Γράψτε την τρέχουσα παρτίδα σε ένα αρχείο κειμένου}
menuText G ToolsExpCurrentPGN "Εξαγωγή παρτίδας σε ένα αρχείο PGN..." 15 \
  {Γράψτε την τρέχουσα παρτίδα σε ένα αρχείο PGN}
menuText G ToolsExpCurrentHTML "Εξαγωγή παρτίδας σε αρχείο HTML..." 15 \
  {Γράψτε την τρέχουσα παρτίδα σε ένα αρχείο HTML}
menuText G ToolsExpCurrentHTMLJS "Εξαγωγή παρτίδας σε αρχεία HTML και JavaScript..." 15 {Γράψτε την τρέχουσα παρτίδα σε αρχεία HTML και JavaScript}  
menuText G ToolsExpCurrentRTF "Εξαγωγή παιχνιδιού σε αρχείο RTF..." 15 \
  {Γράψτε το τρέχον παιχνίδι σε ένα αρχείο RTF διατηρώντας τη μορφοποίηση σχολίων}
menuText G ToolsExpFilter "Εξαγωγή όλων των φιλτραρισμένων παρτίδων" 1 \
  {Γράψτε όλες τις φιλτραρισμένες παρτίδες σε ένα αρχείο κειμένου}
menuText G ToolsExpFilterPGN "Εξαγωγή φίλτρου σε αρχείο PGN..." 17 \
  {Γράψτε όλες τις φιλτραρισμένες παρτίδες σε ένα αρχείο PGN}
menuText G ToolsExpFilterHTML "Εξαγωγή φίλτρου σε αρχείο HTML..." 17 \
  {Γράψτε όλες τις φιλτραρισμένες παρτίδες σε ένα αρχείο HTML}
menuText G ToolsExpFilterHTMLJS "Εξαγωγή φίλτρου σε αρχεία HTML και JavaScript..." 17 {Γράψτε όλες τις φιλτραρισμένες παρτίδες σε αρχεία HTML και JavaScript}  
menuText G ToolsExpFilterRTF "Εξαγωγή φίλτρου σε αρχείο RTF..." 17 \
  {Γράψτε όλα τα φιλτραρισμένα παιχνίδια σε ένα αρχείο RTF διατηρώντας τη μορφοποίηση σχολίων}
menuText G ToolsExpFilterCB "Εξαγωγή φίλτρου στο ChessBase..." 17 \
  {Γράψτε όλα τα φιλτραρισμένα παιχνίδια σε μια νέα βάση δεδομένων ChessBase}
menuText G ToolsImportOne "Εισαγωγή παρτίδας PGN..." 0 \
  {Εισάγετε μια παρτίδα από ένα κείμενο PGN}
menuText G ToolsImportFile "Εισαγωγή αρχείου παρτίδων PGN..." 7 {Εισάγετε παρτίδες από ένα αρχείο PGN}
menuText G ToolsImportExportFolder "Εισαγωγή/Εξαγωγή φακέλου βάσεων δεδομένων..." 0 \
  {Μετατρέψτε κάθε αρχείο PGN και ChessBase σε έναν φάκελο σε βάση δεδομένων Scid ή κάθε βάση δεδομένων Scid σε ChessBase}
menuText G DbImportLumbra "Εισαγωγή Lumbra Gigabase" 7 {Εισαγάγετε το Gigabase της Lumbra σε μια νέα ή μια ανοιχτή βάση δεδομένων, παρακάμπτοντας παιχνίδια που έχει ήδη}
menuText G DbImportAjedrezCorr "Εισαγωγή αλληλογραφίας Ajedrez" 8 {Πραγματοποιήστε λήψη των παιχνιδιών αλληλογραφίας Ajedrez Data σε μια νέα ή μια ανοιχτή βάση δεδομένων, παρακάμπτοντας παιχνίδια που έχει ήδη}
menuText G DbImportAjedrezOTB "Εισαγωγή Ajedrez OTB" 16 {Κάντε λήψη των παιχνιδιών Ajedrez Data over-the-board σε μια νέα ή μια ανοιχτή βάση δεδομένων, παρακάμπτοντας παιχνίδια που έχει ήδη}
menuText G DbImportMillionBase "Εισαγωγή MillionBase" 7 {Κατεβάστε το MillionBase 3.45 σε μια νέα ή μια ανοιχτή βάση δεδομένων, παρακάμπτοντας παιχνίδια που έχει ήδη}
menuText G ToolsDownloadManager "Διαχείριση λήψεων..." 0 {Λήψη μηχανών, μηχανών cloud, βάσεων δεδομένων και μελετών}
menuText G FileImportRTF "Εισαγωγή παιχνιδιού RTF..." 0 \
  {Εισαγάγετε ένα παιχνίδι από ένα αρχείο RTF που δημιουργήθηκε από το scidCommunity}
menuText G ToolsStartEngine1 "Εκκίνηση μηχανής 1" 13  {Εκκινήστε την μηχανή 1}
menuText G ToolsStartEngine2 "Εκκίνηση μηχανής 2" 13  {Εκκινήστε την μηχανή 2}
menuText G ToolsCaptureBoard "Σύλληψη τρέχουσας σκακιέρας..." 5  {Αποθηκεύστε την τρέχουσα σκακιέρα ως εικόνα.}

# Play menu
menuText G Play "Παιχνίδι" 0
menuText G LichessPuzzles "Lichess παζλ" 0 {Λύστε γρίφους Lichess διαδραστικά}
menuText G Woodpecker "Μέθοδος δρυοκολάπτης" 0 {Εκπαιδεύστε τακτικές σε κύκλους: το ίδιο σετ, πιο γρήγορα κάθε φορά}

# --- Correspondence Chess
menuText G CCResign "Παραίτηση" 1 {Παραιτηθείτε (όχι μέσω eMail)}
menuText G CCClaimDraw "Αίτηση ισοπαλίας" 6 {Στείλτε την κίνησή σας και ζητήστε ισοπαλία (όχι μέσω eMail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText G Options "Επιλογές" 0
menuText G OptionsBoardGraphics "Τετράγωνα..." 0 {Επιλέξτε την υφή των τετραγώνων}
translate G OptionsBGW {Επιλέξτε την υφή των τετραγώνων}
translate G OptionsBoardGraphicsText {Επιλέξτε το αρχείο γραφικών για τα λευκά και τα μαύρα τετράγωνα:}
menuText G OptionsBoardNames "Τα ονόματά μου..." 0 {Επεξεργαστείτε τα ονόματά σας στις παρτίδες}
menuText G OptionsExport "Εξαγωγές" 0 {Αλλάξτε τις επιλογές εξαγωγής κειμένου}
menuText G OptionsExportPGNText "Κείμενο αρχείου PGN" 0
menuText G OptionsExportHTMLText "Κείμενο αρχείου HTML" 0
menuText G OptionsFonts "Γραμματοσειρές" 0 {Αλλάξτε τις γραμματοσειρές}
menuText G OptionsFontsRegular "Συνήθης" 0 {Αλλάξτε την τακτική γραμματοσειρά}
menuText G OptionsFontsMenu "Μενού" 0 {Αλλάξτε την γραμματοσειρά των μενού}
menuText G OptionsFontsSmall "Μικρή" 0 {Αλλάξτε την μικρή γραμματοσειρά}
menuText G OptionsFontsTiny "Πολύ μικρή" 0 {Αλλάξτε την πολύ μικρή γραμματοσειρά}
menuText G OptionsFontsFixed "Σταθερή" 0 {Αλλάξτε την γραμματοσειρά σταθερού πλάτους}
menuText G OptionsGInfo "Πληροφορίες παρτίδας" 0 {Επιλογές πληροφοριών παρτίδας}
menuText G OptionsLanguage "Γλώσσα" 0 {Επιλέξτε την γλώσσα των μενού}
menuText G OptionsMovesTranslatePieces "Μετάφραση κομματιών" 0 {Μεταφράστε το πρώτο γράμμα των κομματιών}
menuText G OptionsMovesHighlightLastMove "Ανάδειξη τελευταίας κίνησης" 0 {Αναδείξτε την τελευταία κίνηση}
menuText G OptionsMovesHighlightLastMoveDisplay "Εμφάνιση" 0 {Προβολή της τελευταίας κίνησης με ανάδειξη}
menuText G OptionsMovesHighlightLastMoveWidth "Πλάτος" 0 {Το πάχος της γραμμής}
menuText G OptionsMovesHighlightLastMoveColor "Χρώμα" 0 {Το χρώμα τηςη γραμμής}
menuText G OptionsMovesHighlightLastMoveArrow "Εμφάνιση βέλους" 0 {Εμφάνιση βέλους με επισήμανση}
menuText G OptionsMovesHighlightLastMoveNag "Εμφάνιση συμβόλων σχολιασμού" 0
menuText G OptionsMovesHighlightLastMoveEval "Εμφάνιση συμβόλων αξιολόγησης" 0
menuText G OptionsMoves "Κινήσεις" 0 {Επιλογές εισαγωγής κίνησης}
menuText G OptionsGamelist "Λίστα παιχνιδιών" 0 {Επιλογές λίστας παιχνιδιών}
menuText G OptionsMovesAnimate "Χρόνος απεικόνισης κίνησης" 1 \
  {Καθορίστε την διάρκεια απεικόνισης της κίνησης}
menuText G OptionsMovesDelay "Χρονική καθυστέρηση αυτόματου παιχνιδιού..." 1 \
  {Καθορίστε την διάρκεια της χρονικής καθυστέρησης για την λειτουργία αυτόματου παιξίματος}
menuText G OptionsMovesCoord "Εισαγωγή συντεταγμένης κίνησης" 0 \
  {Αποδοχή εισαγωγής κίνησης σε στυλ συντεταγμένων (π.χ. "g1f3")}
menuText G OptionsMovesSuggest "Εμφάνιση προτεινόμενων κινήσεων" 0 \
  {Ενεργοποίηση/απενεργοποίηση προτεινόμενης κίνησης}
menuText G OptionsShowVarPopup "Εμφάνιση παραθύρου βαριαντών" 0 {Ενεργοποίηση/απενεργοποίηση την εμφάνιση του παραθύρου βαριαντών}  
menuText G OptionsRepetitionAlert "Ειδοποιήσεις επανάληψης" 0 {Πώς να ανακοινώσετε μια επαναλαμβανόμενη θέση}
menuText G OptionsRepetitionOff "Μακριά από" 0 {Μην ανακοινώνετε επαναλήψεις}
menuText G OptionsRepetitionBanner "Σημαία" 0 {Εμφάνιση ενός μη αποκλειστικού banner που ξεθωριάζει από μόνο του}
menuText G OptionsRepetitionDialog "Αναδυόμενο παράθυρο διαλόγου" 0 {Εμφάνιση ενός τροπικού διαλόγου που πρέπει να παραβλεφθεί}
translate G RepetitionTwice {2 φορές επανάληψη}
translate G RepetitionThreefold {Σχέδιο - 3 φορές Επανάληψη}
menuText G OptionsMovesSpace "Προσθήκη διαστημάτων μετά τον αριθμό της κίνησης" 0 {Προσθήκη διαστήματος μετά τον αριθμό της κίνησης}  
menuText G OptionsMovesEngineMoveNumbers "Μετακίνηση αριθμών στο παράθυρο του κινητήρα" 0 {Εμφάνιση αριθμών κίνησης στις γραμμές του παραθύρου του κινητήρα}
menuText G OptionsMovesLichess "Μορφή Lichess/ChessBase για σχολιασμούς" 0 {Χρησιμοποιήστε τη μορφή Lichess/ChessBase για τετράγωνους δείκτες και βέλη}
menuText G OptionsMovesKey "Ολοκλήρωση πληκτρολογίου" 0 \
  {Ενεργοποίηση/απενεργοποίηση της αυτόματης ολοκλήρωσης κινήσεων μέσω πληκτρολογίου}
menuText G OptionsMovesShowVarArrows "Εμφάνιση βέλους για βαριάντα" 0 {Ενεργοποίηση/απενεργοποίηση του βέλους που δείχνει τις κινήσεις των βαριαντών}
menuText G OptionsMovesShowEngineVariationArrows "Εμφάνιση βελών για παραλλαγές κινητήρα" 0 {Ενεργοποιήστε/απενεργοποιήστε τα βέλη που δείχνουν γραμμές μεταβολής κινητήρα σε λειτουργία πολλαπλών φωτοβολταϊκών}
menuText G OptionsMovesGlossOfDanger "Χρωματική κωδικοποίηση Gloss of Danger" 0 {Ενεργοποιήστε/απενεργοποιήστε τη χρωματική κωδικοποίηση gloss of risk}
translate G OptionsGlistWheelRows {Σειρές ανά εγκοπή τροχού}
translate G OptionsMovesTreeDepth {Προεπιλεγμένο Βάθος μετακίνησης παραθύρου δέντρου}
translate G OptionsMovesEnginePvLength {Μήκος εμφάνισης κύριας βαριάντας μηχανής}
translate G OptionsMovesEngineHistory {Εμφάνιση ιστορικού αναζήτησης μηχανών}
menuText G OptionsNumbers "Μορφή αριθμών" 0 {Επιλέξτε τη μορφή των αριθμών}
menuText G OptionsTheme "Θέμα" 0 {Αλλάξτε την όψη του προγράμματος}
menuText G OptionsWindows "Παράθυρα" 0 {Επιλογές παραθύρων}
menuText G OptionsSounds "Ήχοι" 2 {Ρυθμίστε τους ήχους αναγγελίας κίνησης}
menuText G OptionsResources "Πόροι..." 0 {Επιλέξτε αρχεία πόρων και φακέλους}
menuText G OptionsWindowsDock "Προσκόληση παραθύρων" 0 {Προσκολήστε τα παράθυρα (χρειάζεται επανεκκίνηση)}
menuText G OptionsQuickFindBar "Εμφάνιση γραμμής γρήγορης εύρεσης" 5 {Εμφάνιση ή απόκρυψη της γραμμής αναζήτησης Γρήγορης εύρεσης στο επάνω μέρος του κύριου παραθύρου}
menuText G OptionsWindowsSaveLayout "Αποθήκευση διάταξης" 0 {Αποθηκεύστε την διάταξη των παραθύρων}
menuText G OptionsWindowsRestoreLayout "Αποκατάσταση διάταξης" 0 {Αποκαταστήστε προηγούμενη διάταξη παραθύρων}
menuText G OptionsResetGeometry "Επαναφορά γεωμετρίας παραθύρου" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText G OptionsLayoutDefault "1 (προεπιλογή)" 0
menuText G OptionsWindowsShowGameInfo "Εμφάνιση πληροφοριών παρτίδας" 0 {Εμφανίστε τις πληροφορίες για την παρτίδα}
menuText G OptionsWindowsAutoLoadLayout "Αυτόματη φόρτωση της πρώτης διάταξης" 0 {Αυτόματη φόρτωση κατά την εκκίνηση της πρώτης διάταξης}
menuText G OptionsECO "Φόρτωση αρχείου ECO..." 7 {Φορτώστε το αρχείο ταξινόμησης κατά ECO}
menuText G OptionsSpell "Φόρτωση αρχείου ορθογραφικού ελέγχου" 11 \
  {Φορτώστε το αρχείο ορθογραφικού ελέγχου του Scid}
menuText G OptionsTable "Κατάλογος βάσης φινάλε" 10 \
  {Επιλέξτε μια βάση δεδομένων φινάλες. Θα χρησιμοποιηθούν όλες οι βάσεις δεδομένων φινάλε του καταλόγου αυτού}
menuText G OptionsRecent "Πρόσφατα αρχεία..." 0 {Αλλάξτε το πλήθος των πρόσφατων αρχείων που εμφανίζονται στο μενού Αρχείο}
menuText G OptionsBooksDir "Κατάλογος βιβλίων" 0 {Καθορίζει τον κατάλογο των βιβλίων ανοιγμάτων}
menuText G OptionsTacticsBasesDir "Bases directory" 0 {Sets the tactics (training) bases directory}
menuText G OptionsPhotosDir "Κατάλογος φωτογραφιών" 0 {Ορίζει τον κατάλογο βάσεων φωτογραφιών}
menuText G OptionsThemeDir "Αρχείο θεμάτων:"  0 {Φορτώστε ένα αρχείο πακέτου θέματος GUI}
translate G OptionsThemeOmarchy {Ακολουθήστε το θέμα Omarchy}
menuText G OptionsSave "Αποθήκευση επιλογών" 0 "Αποθηκεύστε όλες τις μεταβολές ρυθμίσεων στο αρχείο $::optionsFile"
menuText G OptionsAutoSave "Αυτόματη αποθήκευση επιλογών κατά την έξοδο" 0 \
  {Να αποθηκεύονται αυτόματα οι επιλογές κατά την έξοδο από το Scid}

# Help menu:
menuText G Help "Βοήθεια" 0
menuText G HelpContents "Περιεχόμενα" 0 {Εμφανήστε την σελίδα των περιεχομένων της βοήθειας}
menuText G HelpIndex "Κατάλογος" 0 {Εμφανήστε τον κατάλογο βοήθειας}
menuText G HelpGuide "Γρήγορος οδηγός" 0 {Εμφανίζει την σελίδα της βοήθειας με τον γρήγορο οδηγό}
menuText G HelpHints "Υποδείξεις" 0 {Εμφανήστε την σελίδα της βοήθειας με τις νύξεις}
menuText G HelpContact "Πληροφορίες επικοινωνίας" 1 {Εμφανίζει την σελίδα της βοήθειας με τις πληροφορίες επικοινωνίας}
menuText G HelpTip "Συμβουλή της ημέρας" 0 {Εμφάνιση χρήσιμων συμβουλών για το Scid}
menuText G HelpStartup "Παράθυρο έναρξης" 0 {Εμφανίζει το παράθυρο έναρξης}
menuText G HelpAbout "Για το scidCommunity" 0 {Πληροφορίες για το scidCommunity}
menuText G UpdateCheck "Ελέγξτε για Ενημερώσεις" 0 {Ελέγξτε για μια νέα έκδοση του scidCommunity}
translate G UpdateChecking "Έλεγχος για ενημερώσεις..."
translate G UpdateUpToDate "Εκτελείτε την πιο πρόσφατη έκδοση του scidCommunity (%s)."
translate G UpdateAvailable "Μια νέα έκδοση του scidCommunity είναι διαθέσιμη: %s\n\nΕκτελείτε αυτήν τη στιγμή το %s."
translate G UpdateDownloadInstall "Λήψη & Εγκατάσταση"
translate G UpdateViewRelease "Προβολή Σημειώσεων Έκδοσης"
translate G UpdateNotNow "Όχι τώρα"
translate G UpdateCheckFailed "Το scidCommunity δεν μπόρεσε να ελέγξει για ενημερώσεις. Ελέγξτε τη σύνδεσή σας στο Διαδίκτυο και δοκιμάστε ξανά."
translate G UpdateInstallConfirm "Θα γίνει λήψη και εγκατάσταση του scidCommunity %s.\n\nΤο scidCommunity θα κλείσει όταν ολοκληρωθεί η λήψη και, στη συνέχεια, εκτελέστε το πρόγραμμα εγκατάστασης."
translate G UpdateDownloading "Λήψη του scidCommunity %s..."
translate G UpdateDownloaded "Έγινε λήψη του %s"
translate G UpdateDownloadFailed "Η λήψη της ενημέρωσης απέτυχε. Δοκιμάστε ξανά αργότερα."

# Toolbar tooltips:
menuText G RotateBoard "Περιστρέψτε τον πίνακα" 0 {Περιστρέψτε τον πίνακα}

# Game info box popup menu:
menuText G GInfoHideNext "Απόκρυψη επόμενης κίνησης" 0
menuText G GInfoMaterial "Εμφάνισης της αξίας των κομματιών" 0
menuText G GInfoFEN "Εμφάνιση FEN" 5
menuText G GInfoMarks "Εμφάνιση έγχρωμων τετρατώνων και βελών" 5
menuText G GInfoWrap "Αναδύπλωση γραμμών" 0
menuText G GInfoFullComment "Εμφάνιση πλήρους σχολιασμού" 10
menuText G GInfoPhotos "Εμφάνιση φωτογραφιών" 5
menuText G GInfoTBNothing "Βάση φινάλε: Τίποτα" 12
menuText G GInfoTBResult "Βάση φινάλε: Μόνον αποτελέσματα" 12
menuText G GInfoTBAll "Βάση φινάλε: Αποτέλεσα και καλύτερες κινήσεις" 19
menuText G GInfoDelete "Διαγραφή/ανάκτηση αυτής της παρτίδας" 4
menuText G GInfoMark "(Μη-)Σημείωση αυτής της παρτίδας" 4
menuText G GInfoInformant "Ρύθμιση τιμών πληροφορίας" 0

# General buttons:
translate G QuickFindShortcutHint {Ctrl+K}
translate G QuickFindCatAll {Ολοι}
translate G QuickFindCatCmd {Εντολές}
translate G QuickFindCatWin {Windows}
translate G QuickFindCatDb {Βάσεις δεδομένων}
translate G QuickFindCatChess {Παιχνίδια & ECO}
translate G QuickFindCatPlay {Παιχνίδι & Μηχανές}
translate G QuickFindCatPref {Προτιμήσεις}
translate G QuickFindCatHelp {Βοήθεια}
translate G QuickFindSecCmd {Εντολές & Μενού}
translate G QuickFindSecWin {Παράθυρα & Παράθυρα}
translate G QuickFindSecDb {Βάσεις δεδομένων, Αρχεία & Σελιδοδείκτες}
translate G QuickFindSecChess {Παιχνίδια, παίκτες και ανοίγματα (ECO)}
translate G QuickFindSecPlay {Κινητήρες, παιχνίδι & προπόνηση}
translate G QuickFindSecPref {Προτιμήσεις}
translate G QuickFindSecHelp {Βοήθεια}
translate G QuickFindPrefixCmd {> Εντολές}
translate G QuickFindPrefixWin {νίκη: Windows}
translate G QuickFindPrefixDb {db: Βάσεις δεδομένων}
translate G QuickFindPrefixEco {eco: Ανοίγματα}
translate G QuickFindPrefixPlayer {παίκτης: Παίκτες}
translate G QuickFindPrefixGame {παιχνίδι: Παιχνίδια}
translate G QuickFindPrefixEng {eng: Κινητήρες}
translate G QuickFindPrefixPref {pref: Προτιμήσεις}
translate G QuickFindPrefixHelp {? Βοήθεια}
translate G QuickFindViewList {Λίστα}
translate G QuickFindViewGrid {Πλέγμα}
translate G QuickFindShowMore {Εμφάνιση περισσότερων (+%d)}
translate G QuickFindShowLess {Δείξτε λιγότερα}
translate G QuickFindSuggested {Προτεινόμενα}
translate G QuickFindScopedPrefixes {Προθέματα εμβέλειας}
translate G QuickFindRecentSearches {Πρόσφατες αναζητήσεις}
translate G QuickFindClearHistory {Σαφής}
translate G QuickFindNoHistory {Δεν υπάρχουν πρόσφατες αναζητήσεις}
translate G QuickFindNoResults {Δεν υπάρχουν στοιχεία που να ταιριάζουν}
translate G QuickFindCountAll {%d αποτελέσματα}
translate G QuickFindCountTop {Κορυφαία %d από %d}
translate G QuickFindEmptyHint {Δεν βρέθηκαν αντιστοιχίες. Δοκιμάστε άλλη λέξη-κλειδί ή αλλαγή κατηγορίας.}
translate G QuickFindFooterHint {↑↓ Πλοήγηση · Εισαγωγή Άνοιγμα · Φίλτρο καρτέλας · Esc Κλείσιμο}
translate G QuickFindBadgeOpen {Ανοιχτό}
translate G QuickFindFocusWindow {Εστίαση ή προβολή}
translate G QuickFindOpenWindow {Ανοίξτε το παράθυρο}
translate G QuickFindActive {Ενεργός}
translate G QuickFindSearchGamesFmt {Αναζήτηση παιχνιδιών στην τρέχουσα βάση δεδομένων: %s}
translate G QuickFindSearchGamesSub {Φιλτράρετε την τρέχουσα βάση δεδομένων και ανοίξτε τη Λίστα παιχνιδιών}
translate G QuickFindUciEngine {Κινητήρας UCI · Έναρξη ανάλυσης}
translate G QuickFindReasonPlayMode {Λειτουργία αναπαραγωγής}
translate G QuickFindReasonNotRunning {Δεν τρέχει}
translate G QuickFindReasonClipbase {Clipbase}
translate G QuickFindReasonReadOnly {Μόνο για ανάγνωση}
translate G QuickFindReasonNoGame {Δεν έχει φορτωθεί παιχνίδι}
translate G QuickFindReasonEmptyDb {Κενή βάση δεδομένων}
translate G QuickFindReasonUnavailable {Δυσεύρετος}

translate G LichessOpenExplore {Lichess Άνοιγμα Εξερευνητή}
translate G LichessTitle {Εξερευνητής Ανοιγμάτων Lichess}
translate G LichessApiTokenReq {Token Lichess API (απαιτείται):}
translate G LichessDatabase {Βάση δεδομένων:}
translate G LichessMasters {Masters}
translate G LichessGames {Παιχνίδια Lichess}
translate G LichessPlayer {Παίχτης}
translate G LichessNumMoves {Αριθμός κινήσεων:}
translate G LichessTopGames {Κορυφαία παιχνίδια:}
translate G LichessRecentGames {Πρόσφατα παιχνίδια:}
translate G LichessSinceYear {Από το έτος:}
translate G LichessUntilYear {Μέχρι το έτος:}
translate G LichessSinceMonth {Από (ΕΕΕΕ-ΜΜ):}
translate G LichessUntilMonth {Έως (ΕΕΕΕ-ΜΜ):}
translate G LichessTimeControls {Έλεγχοι χρόνου}
translate G LichessRatingGroups {Ομάδες αξιολόγησης}
translate G LichessPlayerName {Όνομα χρήστη παίκτη:}
translate G LichessPlayerColor {Χρώμα παίκτη:}
translate G LichessWhite {Λευκό}
translate G LichessBlack {Μαύρος}
translate G LichessGameModes {Λειτουργίες παιχνιδιού}
translate G LichessRated {Βαθμολογήθηκε}
translate G LichessCasual {Ανέμελος}
translate G LichessTokenRequired {Απαιτείται ένα διακριτικό API Lichess.\n\nΑπό τον Μάρτιο του 2026, το Lichess απαιτεί ένα διακριτικό API για πρόσβαση στην Εξερεύνηση ανοίγματος. Εισαγάγετε το διακριτικό σας στο πεδίο "Lichess API Token" παραπάνω.\n\nΜπορείτε να δημιουργήσετε ένα διακριτικό στη διεύθυνση: https://lichess.org/account/oauth/token}
translate G LichessPlayerRequired {Εισαγάγετε ένα όνομα χρήστη Lichess για τη βάση δεδομένων του Player.}
translate G LichessQuerying {Querying Lichess Opening Explorer...}
translate G LichessFailedQuery {Απέτυχε το ερώτημα Lichess Opening Explorer:\n%s}
translate G LichessPositionNotFound {Η θέση δεν βρέθηκε στη βάση δεδομένων %s.\n\nΤο API επέστρεψε:\n%s}
translate G LichessResultsTitle {Lichess Opening Explorer - Βάση δεδομένων %s}
translate G LichessSummaryInfo {Σύνολο: %s παιχνίδια |  Ο λευκός κερδίζει: %s (%s%%) |  Κλήρωση: %s (%s%%) |  Νίκες μαύρου: %s (%s%%)}
translate G LichessNoGamesFound {Δεν βρέθηκαν παιχνίδια για αυτή τη θέση.}
translate G LichessMoves {Κινήσεις:}
translate G LichessColMove {Κίνηση}
translate G LichessColWhite {Λευκό}
translate G LichessColDraws {Ισοπαλίες}
translate G LichessColBlack {Μαύρος}
translate G LichessColTotal {Σύνολο}
translate G LichessColWinPct {Νίκη%}
translate G LichessColAvgRating {Μέση Βαθμολογία}
translate G LichessColECO {ECO}
translate G LichessColOpening {Ανοιγμα}
translate G LichessTopGamesTitle {Κορυφαία παιχνίδια:}
translate G LichessRecentGamesTitle {Πρόσφατα παιχνίδια:}
translate G LichessColWinner {Νικητής}
translate G LichessColWhiteRating {W.Βαθμολογία}
translate G LichessColBlackRating {Β. Βαθμολογία}
translate G LichessColDate {Ημερομηνία}
translate G LichessLoadGameConfirm {Φόρτωση παιχνιδιού %s έναντι %s (ID: %s) στο clipbase;}
translate G LichessLoadGameTitle {Φόρτωση παιχνιδιού}
translate G LichessFetchGameFailed {Απέτυχε η ανάκτηση του παιχνιδιού %s:\n%s}
translate G LichessGameNotFound {Το παιχνίδι %s δεν βρέθηκε στο Lichess.}
translate G LichessImportFailed {Αποτυχία εισαγωγής παιχνιδιού:\n%s}
translate G LichessGameLoaded {Το παιχνίδι φορτώθηκε με επιτυχία στο clipbase.}

# Lichess Puzzles
translate G LichessPuzzlesTitle {Lichess παζλ}
translate G LichessPuzzlesDailyTitle {Καθημερινό παζλ}
translate G LichessPuzzlesQuerying {Αναζήτηση παζλ Lichess...}
translate G LichessPuzzlesFailed {Απέτυχε το ερώτημα για παζλ Lichess:\n%s}
translate G LichessPuzzlesParseError {Αποτυχία ανάλυσης δεδομένων παζλ}
translate G LichessPuzzlesLoadError {Η φόρτωση της θέσης του παζλ απέτυχε}
translate G LichessPuzzlesSolve {Σειρά σου! Βρείτε την καλύτερη κίνηση.}
translate G LichessPuzzlesCorrect {Καλή κίνηση!}
translate G LichessPuzzlesWrong {Δεν είναι αυτή η κίνηση -- δοκιμάστε κάτι άλλο.}
translate G LichessPuzzlesBestMove {Η καλύτερη κίνηση!  Συνεχίζω...}
translate G LichessPuzzlesSolved {Λύθηκε ο γρίφος! Συγχαρητήρια!}
translate G LichessPuzzlesPlaying {Επίλυση παζλ...}
translate G LichessPuzzlesStop {Στάση}
translate G LichessPuzzlesNew {Νέο παζλ}
translate G LichessPuzzlesHint {Λάβετε μια υπόδειξη}
translate G LichessPuzzlesViewSolution {Προβολή Λύσης}
translate G LichessPuzzlesHintMsg {Δείτε το κομμάτι στο %s.}
translate G LichessPuzzlesSolutionMsg {Λύση:\n%s}
translate G LichessPuzzlesDifficulty {Δυσκολία:}
translate G LichessPuzzlesDiffEasiest {Πολύ εύκολο}
translate G LichessPuzzlesDiffEasier {Εύκολο}
translate G LichessPuzzlesDiffNormal {Κανονικό}
translate G LichessPuzzlesDiffHarder {Δύσκολο}
translate G LichessPuzzlesDiffHardest {Πολύ δύσκολο}
translate G LichessPuzzlesColor {Παίξτε ως:}
translate G LichessPuzzlesNextColor {Επόμενο χρώμα παζλ:}
translate G LichessPuzzlesSideToMove {Πλευρά για κίνηση}
translate G LichessPuzzlesSolvedTitle {Λύθηκε ο γρίφος!}
translate G LichessPuzzlesTheme {Θέμα:}
translate G LichessPuzzlesMix {Υγιεινό μείγμα}
translate G LichessPuzzlesId {Αναγνωριστικό παζλ}
translate G LichessPuzzlesPlays {Παίζει}
translate G LichessPuzzlesThemes {Θέματα}
translate G LichessPuzzlesPerf {Τύπος}
translate G LichessPuzzlesClock {Ρολόι}
translate G LichessPuzzlesRated {Βαθμολογήθηκε}
translate G LichessPuzzlesGame {Παιχνίδι}
translate G LichessPuzzlesNoNew {Δεν βρέθηκαν νέα παζλ για αυτές τις ρυθμίσεις.\n\nΔοκιμάστε να αλλάξετε το θέμα, τη δυσκολία ή το χρώμα του παζλ.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate G ObuilderTitle {Άνοιγμα Builder}
translate G ObuilderIntro {Προσθέτει στο ανοιχτό παιχνίδι, από τη θέση του ταμπλό, τις βασικές γραμμές για μελέτη. Μια βάση δεδομένων παιχνιδιών δίνει τις κινήσεις: οι δικοί σας είναι αυτοί που επιλέγουν οι ισχυροί παίκτες, οι αντίπαλοι είναι αυτοί που είναι πιθανό να συναντήσετε. Οι αξιολογήσεις του κινητήρα του νέφους Lichess τα ελέγχουν και κρίνουν πού τελειώνει κάθε γραμμή. Οι κινήσεις που είναι ήδη στο παιχνίδι μένουν.}
translate G ObuilderRepertoire {Ρεπερτόριο}
translate G ObuilderLevel {Κάλυψη}
translate G ObuilderLevelTip {Πόσες από τις απαντήσεις του αντιπάλου καλύπτει το αρχείο. Δεν επιλέγει τις κινήσεις σας: ο μέσος όρος Elo και το στυλ των αντιπάλων σας επιλέγουν. Γρήγορη προετοιμασία: μερικές γραμμές για να κοιτάξετε πριν από ένα παιχνίδι. Λέσχη: οι απαντήσεις συναντήθηκαν πιο συχνά. Τουρνουά: ένα αρχείο από το οποίο μπορείτε να μελετήσετε και να παίξετε. Εγκυκλοπαιδικό: οι σπάνιες απαντήσεις επίσης. Κάθε επιλογή συμπληρώνει τα πεδία Για προχωρημένους.}
translate G ObuilderLevelDesc_quick {Μόνο οι κύριες απαντήσεις, για να κοιτάξετε πριν από ένα παιχνίδι: μέχρι %s γραμμές, %s κινείται βαθιά}
translate G ObuilderLevelDesc_club {Οι απαντήσεις που θα συναντάτε πιο συχνά: μέχρι %s γραμμές, %s μετακινείται βαθιά}
translate G ObuilderLevelDesc_tournament {Επίσης, οι λιγότερο συνηθισμένες απαντήσεις, έτσι ώστε λίγοι αντίπαλοι να μπορούν να σας εκπλήξουν: μέχρι %s γραμμές, %s κινείται βαθιά}
translate G ObuilderLevelDesc_encyclopedic {Σχεδόν ό,τι παίζεται, επίσης σπάνιες απαντήσεις: μέχρι %s γραμμές, το %s κινείται βαθιά}
translate G ObuilderLevel_quick {Γρήγορη προετοιμασία}
translate G ObuilderLevel_club {Λέσχη}
translate G ObuilderLevel_tournament {Τουρνουά}
translate G ObuilderLevel_encyclopedic {Εγκυκλοπαιδικός}
translate G ObuilderCustom {Εθιμο}
translate G ObuilderOppElo {Ο μέσος όρος Elo των αντιπάλων σας}
translate G ObuilderOppEloHelp {Θα γνωρίσεις και πιο δυνατούς παίκτες; Αυξήστε την κάλυψη, όχι το Elo.}
translate G ObuilderOppEloTip {Η μέση βαθμολογία των αντιπάλων που περιμένετε: για ένα γεγονός, αυτό το γεγονός. αλλιώς αυτή των αντιπάλων της περσινής σου χρονιάς. Αποφασίζει και τις δύο πλευρές. Οι απαντήσεις τους σταθμίζονται στα πρόσφατα παιχνίδια των αντιπάλων σε απόσταση 200 πόντων από αυτό. Όσο λιγότερα είναι αυτά, τόσο περισσότερο μετράει ολόκληρη η βάση δεδομένων. Οι κινήσεις σας είναι αυτές που επιλέγονται από παίκτες τουλάχιστον αυτής της βαθμολογίας (από 2400 και πάνω: από τουλάχιστον 2400, πάνω από αυτό τα παιχνίδια είναι πολύ λίγα). Το αρχείο ισχύει και για ισχυρότερους αντιπάλους: το αφήνουν λιγότερο συχνά από τους μέσους. 0 = κάθε αντίπαλος.}
translate G ObuilderStyle {Το στυλ των κινήσεών σας}
translate G ObuilderStyle_main {Κύριες γραμμές}
translate G ObuilderStyleDesc_main {Οι κινήσεις που παίζουν περισσότερο οι ισχυροί παίκτες}
translate G ObuilderStyleTip_main {Σε κάθε σας κίνηση, αυτή που παίζεται πιο συχνά στα παιχνίδια όπου η ομάδα σας βαθμολογείται τουλάχιστον με το Elo των αντιπάλων σας (Προχωρημένο: Ελάχιστο Elo για τις κινήσεις μου).}
translate G ObuilderStyle_trending {Τάσεις}
translate G ObuilderStyleDesc_trending {Ποιους ισχυρούς παίκτες επιλέγουν περισσότερο τα τελευταία χρόνια}
translate G ObuilderStyleTip_trending {Η κίνηση με το μεγαλύτερο μερίδιο μεταξύ των δυνατών παιχνιδιών των τελευταίων ετών (Advanced: Recent years).}
translate G ObuilderStyle_sidelines {Περιθώρια}
translate G ObuilderStyleDesc_sidelines {Λιγότερο παιγμένο αλλά ηχητικές κινήσεις: εκπλήσσουν τον αντίπαλο}
translate G ObuilderStyleTip_sidelines {Μια κίνηση με το 2-15% των παιχνιδιών που είναι τουλάχιστον εξίσου καλή με την κύρια κίνηση: από την αξιολόγηση του cloud (μέσα στο 0,3 από τα καλύτερα) όταν υπάρχει ένα, αλλιώς πράσινο ή ! / !? κίνηση βιβλίου, διαφορετικά μια βαθμολογία διορθώθηκε για τον αριθμό των αγώνων και μια τόσο υψηλή απόδοση.}
translate G ObuilderStyle_sharp {Αιχμηρός}
translate G ObuilderStyleDesc_sharp {Πολύπλοκες θέσεις και καθοριστικά αποτελέσματα}
translate G ObuilderStyleTip_sharp {Λίγες ισοπαλίες και βαθμολογία τουλάχιστον 45 %. οι βασιλιάδες που στηρίζονται σε αντίθετα φτερά μετρούν υπέρ του.}
translate G ObuilderStyle_gambits {Gambits}
translate G ObuilderStyleDesc_gambits {Δόθηκε υλικό για πρωτοβουλία και ανάπτυξη}
translate G ObuilderStyleTip_gambits {Κατά τη διάρκεια της πιο παιγμένης συνέχειας, η πλευρά σας είναι τουλάχιστον ένα πιόνι κάτω σε μερικές μισές κινήσεις. πρέπει να έχει τουλάχιστον 42 % και, με την αξιολόγηση του cloud, να μην είναι χειρότερο από περίπου -0,7.}
translate G ObuilderStyle_solid {Στερεός}
translate G ObuilderStyleDesc_solid {Ήσυχες θέσεις, ανταλλαγές και μικρό ρίσκο}
translate G ObuilderStyleTip_solid {Πολλές ισοπαλίες, σκορ τουλάχιστον 48 % και κομμάτια που ανταλλάχθηκαν σε λίγα ημίχρονα.}
translate G ObuilderStyleFallback {Στις θέσεις %s το στυλ δεν βρήκε κίνηση: Οι κύριες γραμμές χρησιμοποιήθηκαν εκεί.}
translate G ObuilderSources {Πηγές}
translate G ObuilderDatabase {Βάση δεδομένων αναφοράς}
translate G ObuilderDatabaseTip {Τα παιχνίδια από τα οποία προέρχονται τα στατιστικά. Πρώτα επιλέγεται η βάση δεδομένων ενός ανοιχτού παραθύρου δέντρου.}
translate G ObuilderDatabaseHelp {Απαραίτητο: κάθε κίνηση και ποσοστό προέρχεται από τα παιχνίδια της. Όσο μεγαλύτερο και πιο πρόσφατο, τόσο το καλύτερο.}
translate G ObuilderBook {Βιβλίο}
translate G ObuilderBookTip {Ένα βιβλίο OpenBook Rich (.obr) κρίνει τις κινήσεις: κόκκινο και ? / ;! δεν επιλέγονται ποτέ, πράσινα και ! / !? αυτά μετρούν ως ήχος για Sidelines. Οποιοδήποτε βιβλίο, το Polyglot (.bin), επίσης, δίνει την τελευταία σας κίνηση μιας γραμμής όπου η βάση δεδομένων δεν έχει παιχνίδια.}
translate G ObuilderNoBook {Κανένα βιβλίο}
translate G ObuilderOtherBook {Αλλος...}
translate G ObuilderNoBookHint {Τα παιχνίδια και η αξιολόγηση του cloud αποφασίζουν μόνα τους. Το Best είναι ένα βιβλίο ChessBase .ctg, το οποίο σηματοδοτεί καλές και κακές κινήσεις (Εργαλεία: Μετατροπή CTG σε OBR). χωρίς ένα, το Elo2400.bin συνοδεύεται από το πρόγραμμα.}
translate G ObuilderObrHint {Οι κινήσεις που σημειώνει ως κακές δεν επιλέγονται ποτέ, αυτές που σημειώνει ως καλές μετρούν ως ηχητικά πλάγια.}
translate G ObuilderBinHint {Τερματίζει μια γραμμή όπου η βάση δεδομένων δεν έχει παιχνίδια: Elo2400.bin με αυτό που επέλεξαν οι παίκτες άνω των 2400. Το Best είναι ένα βιβλίο ChessBase .ctg, το οποίο επισημαίνει επίσης καλές και κακές κινήσεις: Εργαλεία: Μετατροπή CTG σε OBR.}
translate G ObuilderBookMove {βιβλίο}
translate G ObuilderCloudEval {Lichess αξιολόγηση cloud}
translate G ObuilderCloudEvalHelp {Η γνώμη ενός κινητήρα για τα Sidelines, τα Gambit και το τέλος κάθε γραμμής. Οι θέσεις (FEN) αποστέλλονται στο lichess.org.}
translate G ObuilderCloudEvalTip {Δωρεάν και χωρίς λογαριασμό. Χρησιμοποιείται για την ποιότητα των Sidelines και Gambit, ένα σύμβολο αξιολόγησης στο τέλος κάθε γραμμής και την τελευταία σας κίνηση όπου η βάση δεδομένων δεν έχει παιχνίδια. Οι βαθιές θέσεις συχνά λείπουν. χωρίς δίκτυο το αρχείο δημιουργείται ούτως ή άλλως.}
translate G ObuilderEvalDown {Lichess δεν απάντησε: το αρχείο δημιουργήθηκε χωρίς την αξιολόγηση cloud.}
translate G ObuilderEvalMove {αξιολόγηση cloud}
translate G ObuilderReplyStats {Γράψτε πόσο συχνά παίζεται κάθε απάντηση}
translate G ObuilderReplyStatsHelp {Μόνο όταν ο αντίπαλος έχει περισσότερες από μία απαντήσεις, για παράδειγμα: 3.Bc4 {Nf6 52%, Bc5 43% (52919 παιχνίδια)}}
translate G ObuilderReplyStatsTip {Ένα σχόλιο πριν από τις απαντήσεις σας λέει με μια ματιά πόσο συχνά παίζεται το καθένα. Οι αριθμοί είναι αυτοί της ολόκληρης βάσης δεδομένων την ημέρα της κατασκευής, όπως στο παράθυρο Δέντρο. η σειρά είναι αυτή των γραμμών, πρώτα οι απαντήσεις πιθανότατα σήμερα από τους αντιπάλους σας (δείτε το Elo τους): ένα που έχει ξεπεράσει μια απάντηση που έπαιξε περισσότερο στο παρελθόν λέει "πρόσφατα πριν από αυτό". Απενεργοποιήστε το για μια πιο καθαρή σημείωση, για παράδειγμα εάν το αρχείο θα μεταφερθεί σε μια μάσκα.}
translate G ObuilderAdvanced {Προχωρημένος}
translate G ObuilderOpt_pCutoff {Όριο πιθανότητας}
translate G ObuilderOptHelp_pCutoff {Η απάντηση ενός αντιπάλου περιλαμβάνεται μόνο εάν τουλάχιστον αυτό το μερίδιο των αγώνων από την αρχική θέση φτάσει σε αυτό. Lower = μεγαλύτερο αρχείο.}
translate G ObuilderOptTip_pCutoff {Το μερίδιο μετράει μόνο τις επιλογές του αντιπάλου: οι δικές σας κινήσεις δεν το μειώνουν. Η αξία της γρήγορης προετοιμασίας δίνει μερικές σύντομες γραμμές, το τουρνουά είναι το αρχείο ενός παίκτη τουρνουά.}
translate G ObuilderOpt_minGames {Ελάχιστα παιχνίδια}
translate G ObuilderOptHelp_minGames {Μια απάντηση που παίζεται σε λιγότερα παιχνίδια δεν μπαίνει: πολύ λίγα για να ξεχωρίσεις μια συνήθεια από την τύχη.}
translate G ObuilderOptTip_minGames {Καταμετράται σε ολόκληρη τη βάση δεδομένων αναφοράς. Η απάντηση που παίχτηκε περισσότερο είναι η εξαίρεση: η γραμμή συνεχίζεται με αυτήν μέχρι τα ελάχιστα παιχνίδια για τις κινήσεις σας.}
translate G ObuilderOpt_minGamesMine {Ελάχιστα παιχνίδια για τις κινήσεις σας}
translate G ObuilderOptHelp_minGamesMine {Μία από τις κινήσεις σας είναι υποψήφια μόνο εάν ισχυροί παίκτες την έχουν παίξει τουλάχιστον τόσες φορές. Με λιγότερα παιχνίδια μια σειρά σταματά.}
translate G ObuilderOptTip_minGamesMine {Αν δεν φτάσει καμία κίνηση ανάμεσα στα παιχνίδια των δυνατών παικτών, χρησιμοποιούνται όλα τα παιχνίδια της βάσης δεδομένων.}
translate G ObuilderOpt_maxPly {Μέγιστο βάθος}
translate G ObuilderOptHelp_maxPly {Μισές κινήσεις πέρα ​​από την αρχική θέση.}
translate G ObuilderOptTip_maxPly {Μια γραμμή που σταματάει στη στροφή σας εξακολουθεί να παίρνει την κίνησή σας στο τέλος.}
translate G ObuilderOpt_maxLines {Μέγιστες γραμμές}
translate G ObuilderOptHelp_maxLines {Ένα ανώτατο όριο στον αριθμό των γραμμών: διατηρούνται οι πιο πιθανές.}
translate G ObuilderOptTip_maxLines {Οι γραμμές αναπτύσσονται πρώτα από την πιο πιθανή θέση, οπότε το καπάκι κόβει τις πιο σπάνιες όπου κι αν βρίσκονται.}
translate G ObuilderOpt_maxReplies {Απαντήσεις ανά θέση}
translate G ObuilderOptHelp_maxReplies {Πόσοι αντίπαλοι απαντά το πολύ για κάθε θέση.}
translate G ObuilderOptTip_maxReplies {Οι απαντήσεις που παίζονται περισσότερο έρχονται πρώτα.}
translate G ObuilderOpt_myAlternatives {Οι εναλλακτικές σας}
translate G ObuilderOptHelp_myAlternatives {Δεύτερες επιλογές για την πλευρά σας, δίπλα στην κύρια κίνηση σας.}
translate G ObuilderOptTip_myAlternatives {0 = μόνο μία κίνηση. Μια εναλλακτική ξεκινά με την πιθανότητά της πολλαπλασιασμένη με το βάρος παρακάτω, άρα οι γραμμές της είναι πιο κοντές.}
translate G ObuilderOpt_altFactor {Το βάρος των εναλλακτικών}
translate G ObuilderOptHelp_altFactor {Μεταξύ 0 και 1: όσο χαμηλότερες, τόσο μικρότερες είναι οι γραμμές των δεύτερων επιλογών σας.}
translate G ObuilderOptTip_altFactor {Η πιθανότητα μιας εναλλακτικής είναι η πιθανότητα της θέσης επί αυτό το βάρος.}
translate G ObuilderOpt_theoryElo {Ελάχιστο Elo για τις κινήσεις μου}
translate G ObuilderOptHelp_theoryElo {Οι κινήσεις σας επιλέγονται από τα παιχνίδια των παικτών που έχουν βαθμολογηθεί τουλάχιστον με αυτό. 0 = Elo των αντιπάλων σας.}
translate G ObuilderOptTip_theoryElo {Με το 0 ακολουθεί τον μέσο όρο Elo των αντιπάλων σας, έως και 2400. Γράψτε έναν αριθμό για να μάθετε από πιο δυνατούς παίκτες από αυτούς που συναντάτε.}
translate G ObuilderOpt_trendYears {Τα τελευταία χρόνια}
translate G ObuilderOptHelp_trendYears {Πόσα τελευταία χρόνια μετράνε επίκαιρα, για τις απαντήσεις του αντιπάλου και για το Trending style.}
translate G ObuilderOptTip_trendYears {Μετρήθηκε αντίστροφα από το τρέχον έτος. Η μόδα αλλάζει: μια απάντηση κοινή πριν από είκοσι χρόνια δεν μπορεί να απαντηθεί σήμερα.}
translate G ObuilderOpt_modelGames {Μοντέλα παιχνίδια}
translate G ObuilderOptHelp_modelGames {Τελειώνει κάθε γραμμή με ένα παιχνίδι από το οποίο μπορείτε να μάθετε, που κερδίζετε από την πλευρά σας (μια ισοπαλία όπου καμία νίκη δεν αξίζει πολύ).}
translate G ObuilderOptTip_modelGames {Προτιμώμενοι είναι οι δυνατοί παίκτες, πάνω απ' όλα στο πλευρό σου και απέναντι σε έναν αντίπαλο όχι πολύ πιο αδύναμο, και τα τελευταία χρόνια. Ένα χαμένο παιχνίδι δεν εμφανίζεται ποτέ.}
translate G ObuilderOpt_extendMain {Συνεχίστε τις γραμμές}
translate G ObuilderOptHelp_extendMain {Κάτω από το όριο συνεχίζεται μια γραμμή με την απάντηση που παίζεται περισσότερο αντί να σταματά.}
translate G ObuilderOpt_extendFloor {Πόσο μακριά συνεχίζονται οι γραμμές}
translate G ObuilderOptHelp_extendFloor {Μια γραμμή συνεχίζεται κάτω από το όριο ενώ η πιθανότητα είναι τουλάχιστον αυτό το μερίδιο του ορίου.}
translate G ObuilderOptTip_extendFloor {Οι σπάνιες γραμμές ξεκινούν πιο κοντά σε αυτό και τελειώνουν νωρίτερα από τις κύριες. Υψηλότερο = μικρότερες γραμμές. 0 = μέχρι το μέγιστο βάθος.}
translate G ObuilderOptTip_extendMain {Στη συνέχεια, το όριο αποφασίζει πού διακλαδίζεται το αρχείο. οι γραμμές συνεχίζονται για λίγο, τόσο πιο πιθανό είναι.}
translate G ObuilderCriticals {Προσθέστε σπάνιες αλλά επικίνδυνες απαντήσεις}
translate G ObuilderCriticalsHelp {Παγίδες, κινήσεις που η φυσική σας απάντηση δεν χειρίζεται, λάθη για τιμωρία: μια σύντομη γραμμή, με την ένδειξη "Δυσκολό" ή "Λάθος"}
translate G ObuilderCriticalsTip {Μια παγίδα (όποιος το παίζει σκοράρει πάνω από τη βαθμολογία του), μια απάντηση όπου η φυσική σας απάντηση αποτυγχάνει, μια απάντηση με μια μόνο καλή απάντηση ή ένα λάθος που αξίζει να τιμωρηθεί (μια γρήγορη, όχι προφανής νίκη ή μια απότομη θέση). Τα δύο τελευταία χρειάζονται την αξιολόγηση του cloud.}
translate G ObuilderCritTrap {Δύσκολο: οι παίκτες του σκοράρουν %s Elo πάνω από τη βαθμολογία τους}
translate G ObuilderCritNatural {Δύσκολο: το φυσικό %s σκοράρει %s%%, %s %s%%}
translate G ObuilderCritOnly {Δύσκολο: ισχύει μόνο το %s}
translate G ObuilderCritError {Λάθος: τιμωρήστε το (%s)}
translate G ObuilderRareLevel {Σπάνιο στο επίπεδό σας: %s%% των πρόσφατων αγώνων στο %s-%s, %s%% όλων των παιχνιδιών}
translate G ObuilderRareNow {Τώρα σπάνια: %s%% από πρόσφατα παιχνίδια, %s%% από όλα τα παιχνίδια}
translate G ObuilderStyled {Στυλ: %s}
translate G ObuilderRefMain {Βασικές γραμμές: %s%%, %s παιχνίδια}
translate G ObuilderRefBest {Το καλύτερο του κινητήρα: %s, %s πριν από την επόμενη κίνηση στο βάθος %s}
translate G ObuilderRefOtb {Καλύτερο στο ταμπλό: σκοράρει %s%% περισσότερα από όσα προβλέπουν οι αξιολογήσεις των παικτών, σε σύγκριση με τις άλλες κινήσεις (%s παιχνίδια)}
translate G ObuilderBuild {Οικοδομώ}
translate G ObuilderSearching {Αναζήτηση στη βάση δεδομένων...}
translate G ObuilderProgress {Θέσεις: %s, γραμμές: %s}
translate G ObuilderCancelled {Ακυρώθηκε: τίποτα δεν προστέθηκε στο παιχνίδι}
translate G ObuilderMoved {Ο πίνακας άλλαξε κατά τη διάρκεια της κατασκευής: τίποτα δεν προστέθηκε στο παιχνίδι}
translate G ObuilderSummary {Τώρα στο παιχνίδι: %s γραμμές, %s κινήσεις, %s μισές κινήσεις βαθιά}
translate G ObuilderFromStart {Από την αρχική θέση}
translate G ObuilderGames {%s παιχνίδια}
translate G ObuilderAhead {πρόσφατα πριν από %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate G WoodpeckerTitle {Μέθοδος δρυοκολάπτης}
translate G WoodpeckerColName {Σειρά}
translate G WoodpeckerColExercises {Γυμνάσια}
translate G WoodpeckerColCycle {Κύκλος}
translate G WoodpeckerColProgress {Αυτός ο κύκλος}
translate G WoodpeckerColLast {Τελευταία συνεδρία}
translate G WoodpeckerColDays {Μέρες}
translate G WoodpeckerColTime {Επίλυση χρόνου}
translate G WoodpeckerColResults {λύθηκε/απέτυχε}
translate G WoodpeckerColPct {Σκορ}
translate G WoodpeckerColDate {Ημερομηνία}
translate G WoodpeckerColDuration {Διάρκεια}
translate G WoodpeckerColPoints {Πόντοι}
translate G WoodpeckerNew {Νέο σετ...}
translate G WoodpeckerOpenDatabase {Ανοίξτε τη βάση δεδομένων παζλ}
translate G WoodpeckerTrain {Τρένο}
translate G WoodpeckerEvaluate {Αξιολογώ...}
translate G WoodpeckerStats {Στατιστική}
translate G WoodpeckerDelete {Διαγράφω}
translate G WoodpeckerContinue {Συνέχεια (Enter)}
translate G WoodpeckerSessionOptions {Συνεδρίαση}
translate G WoodpeckerAutoPause {Παύση μετά από κάθε άσκηση}
translate G WoodpeckerNoIdlePause {Μην κάνετε παύση όταν είναι αδρανές (το ρολόι συνεχίζει να λειτουργεί)}
translate G WoodpeckerPausedAfter {Σταμάτησε μετά την άσκηση. Προχωρήστε στη λύση και, στη συνέχεια, πατήστε Continue (Enter).}
translate G WoodpeckerPause {Παύση}
translate G WoodpeckerResume {Περίληψη}
translate G WoodpeckerEnd {Λήξη συνεδρίας}
translate G WoodpeckerNoSets {Δεν έχει οριστεί ακόμα: πατήστε Νέο σύνολο για να ξεκινήσετε με τα παζλ που περιλαμβάνονται στο Scid, για λήψη περισσότερων από το Lichess ή για να χρησιμοποιήσετε ένα βιβλίο PGN.}
translate G WoodpeckerUnrated {%d από %d ασκήσεις δεν έχουν ! / !! βαθμοί: αξιολογήστε το σετ για να κερδίσετε αυτά τα μπόνους (οι προηγούμενες συνεδρίες βαθμολογούνται επίσης).}
translate G WoodpeckerCycleOver {Ο κύκλος %d έχει ολοκληρωθεί. Ξεκουραστείτε μέχρι %s και μετά ξεκινά ο επόμενος κύκλος, με τις μισές μέρες.}
translate G WoodpeckerCycleLine {Κύκλος %d: %d/%d έχει ολοκληρωθεί, %d ημέρες προγραμματισμένες, προθεσμία %s.}
translate G WoodpeckerQuotaLine {Σήμερα: %d από %d ασκήσεις.}
translate G WoodpeckerQuotaRaised {Είστε λίγο πίσω: ο σημερινός στόχος είναι %d αντί για %d.}
translate G WoodpeckerDeadlineMoved {Μετά το διάλειμμα, η προθεσμία μετακινήθηκε κατά %d ημέρες, σε %s. ο ημερήσιος στόχος είναι %d.}
translate G WoodpeckerOverStretch {Ο κύκλος έχει φτάσει στο διπλάσιο της προγραμματισμένης του διάρκειας: η προθεσμία παραμένει στο %s και ο ημερήσιος στόχος είναι %d.}
translate G WoodpeckerDeleteAsk {Να διαγραφεί το σύνολο "%s" με τη βάση δεδομένων και τα στατιστικά του;}
translate G WoodpeckerNewTitle {Νέο σετ δρυοκολάπτης}
translate G WoodpeckerName {Ονομα}
translate G WoodpeckerFromLichess {Παζλ από Lichess}
translate G WoodpeckerFromPuzzles {Παζλ που περιλαμβάνονται με παζλ Scid (βαθμολογημένα Lichess)}
translate G WoodpeckerAdvanced {Προχωρημένος}
translate G WoodpeckerUseLichess {Αποκτήστε παζλ από το Lichess αντί για τα σετ που περιλαμβάνονται}
translate G WoodpeckerPicking {Επιλέγοντας τα παζλ...}
translate G WoodpeckerShortAsk {Μόνο %d από τα %d παζλ που ζητήθηκαν έχουν απομείνει στο επίπεδό σας μεταξύ αυτών που περιλαμβάνονται στο Scid.

Λήψη του άλλου %d από το Lichess;

Όχι: το σετ δημιουργείται με τα παζλ που βρέθηκαν.}
translate G WoodpeckerNoPuzzles {Δεν υπάρχει παζλ για αυτό το επίπεδο, το θέμα και την πλευρά.}
translate G WoodpeckerCount {Γυμνάσια}
translate G WoodpeckerDifficulty {Δυσκολία}
translate G WoodpeckerTheme {Θέμα}
translate G WoodpeckerThemeMix {Μικτή (συνιστάται)}
translate G WoodpeckerColor {Πλευρά}
translate G WoodpeckerColor_both {Και οι δύο}
translate G WoodpeckerColor_white {Λευκό}
translate G WoodpeckerColor_black {Μαύρος}
translate G WoodpeckerToken {Lichess διακριτικό}
translate G WoodpeckerFromFile {Βάση δεδομένων PGN ή Scid (π.χ. ένα βιβλίο)}
translate G WoodpeckerFileHelp {Κάθε παιχνίδι που ξεκινά από μια θέση στηθεί γίνεται άσκηση: η κύρια γραμμή του είναι η λύση, οι παραλλαγές αγνοούνται. Του συγγραφέα! και !! διατηρούνται.}
translate G WoodpeckerDays1 {Πρώτος κύκλος (ημέρες)}
translate G WoodpeckerRestDays {Ανάπαυση μεταξύ των κύκλων (ημέρες)}
translate G WoodpeckerDaysHelp {Κάθε μεταγενέστερος κύκλος παίρνει τις μισές ημέρες από τον προηγούμενο: ο στόχος είναι να μειώνεται στο μισό ο χρόνος επίλυσης κάθε κύκλου.}
translate G WoodpeckerLoad {Περίπου %d ασκήσεις την ημέρα για %d ημέρες.}
translate G WoodpeckerLoadOneDay {Όλες οι ασκήσεις %d σε μία ημέρα.}
translate G WoodpeckerLoadLeft {Περίπου %d ασκήσεις την ημέρα για τις %d ημέρες που απομένουν.}
translate G WoodpeckerCircle {Εσωτερικός κύκλος...}
translate G WoodpeckerCircleTitle {Εσωτερικός κύκλος}
translate G WoodpeckerCircleIntro {Δεν υπάρχει αρκετός χρόνος για όλο το σετ; Κρατήστε μόνο τις πρώτες του ασκήσεις: γίνονται ο κύκλος σας, για να επαναλαμβάνετε όσο συχνά θέλετε, με τις συνήθεις ημέρες ανάπαυσης και στατιστικά. Τίποτα δεν διαγράφεται: οι άλλες ασκήσεις περιμένουν μέχρι να αποφασίσετε τι θα κάνετε με αυτές.}
translate G WoodpeckerCircleSize {Ασκήσεις στον κύκλο}
translate G WoodpeckerCircleOf {από %d}
translate G WoodpeckerCircleDaysLeft {Μέρες που απομένουν στον κύκλο %d}
translate G WoodpeckerCircleDaysNext {Ημέρες για τον κύκλο %d}
translate G WoodpeckerCircleRest {Οι άλλες ασκήσεις %d:}
translate G WoodpeckerCircleKeep {Κρατήστε τα κλειδωμένα σε αυτό το σετ}
translate G WoodpeckerCircleMove {Μετακινήστε τα σε νέο σετ τώρα}
translate G WoodpeckerCircleGive {Δώστε τα πίσω στα παζλ που περιλαμβάνονται}
translate G WoodpeckerCircleKeepHelp {Συνιστάται. Μένουν στο σετ με τους ! και !! και μένουν εκτός των κύκλων. Ανοίξτε τα αργότερα με τον Εσωτερικό κύκλο...: μετά έρχονται μετά τον κύκλο.}
translate G WoodpeckerCircleMoveHelp {Γίνονται ένα δικό τους σύνολο, εκπαιδευμένο στο δικό του πρόγραμμα. αυτό το σετ κρατά μόνο τον κύκλο.}
translate G WoodpeckerCircleGiveHelp {Φεύγουν οριστικά από αυτό το σετ και ένα νέο σετ μπορεί να τους τραβήξει ξανά. Τα στατιστικά σας για αυτά παραμένουν.}
translate G WoodpeckerCircleOpenNow {Αυτός ο κύκλος ολοκληρώνει τον κύκλο και μετά συνεχίζει με τις %d ανοιχτές ασκήσεις. Κάθε επόμενος κύκλος τηρεί αυτή τη σειρά: πρώτα ο κύκλος και μετά οι άλλοι.}
translate G WoodpeckerCircleOpenNext {Από τον κύκλο %d κάθε κύκλος έχει όλες τις %d ασκήσεις: πρώτα τον κύκλο και μετά τους ανοιχτούς.}
translate G WoodpeckerCircleNewName {Όνομα του νέου συνόλου}
translate G WoodpeckerCircleStart {Ξεκινήστε τον κύκλο}
translate G WoodpeckerCircleState {Αυτό το σετ εκπαιδεύει έναν εσωτερικό κύκλο: οι πρώτες ασκήσεις %d. Τα άλλα %d είναι κλειδωμένα. Τι πρέπει να τους συμβεί;}
translate G WoodpeckerCircleOpenHere {Ανοίξτε τα σε αυτό το σετ, μετά τον κύκλο}
translate G WoodpeckerCircleOpenMove {Μετακινήστε τα σε ένα νέο σετ}
translate G WoodpeckerCircleOpenGive {Δώστε τα πίσω στα παζλ που περιλαμβάνονται}
translate G WoodpeckerCircleOpen {Ανοιχτό}
translate G WoodpeckerCircleGiveAsk {Δίνω %d ασκήσεις πίσω στα παζλ που περιλαμβάνονται; Φεύγουν οριστικά από αυτό το σετ (τα στατιστικά σας μένουν) και ένα νέο σετ μπορεί να τους τραβήξει ξανά.}
translate G WoodpeckerCirclePart {%s, μέρος 2}
translate G WoodpeckerCircleNote {Εσωτερικός κύκλος: εκπαιδεύετε τις πρώτες %d ασκήσεις. %d άλλα είναι κλειδωμένα (Εσωτερικός κύκλος... για να τα ανοίξετε).}
translate G WoodpeckerCircleNone {Αυτός ο κύκλος έχει πολύ λίγες ασκήσεις για έναν εσωτερικό κύκλο.}
translate G WoodpeckerCircleMoved {Οι ασκήσεις %d μετακινήθηκαν στο νέο σετ "%s".}
translate G WoodpeckerDanger {Επικίνδυνη ζώνη}
translate G WoodpeckerReset {Επαναφορά στατιστικών στοιχείων...}
translate G WoodpeckerResetTitle {Επαναφορά στατιστικών στοιχείων}
translate G WoodpeckerResetAsk {Ξεκινήστε ξανά το "%s" από τον κύκλο 1, σαν να ήταν νέο;

Τα στατιστικά σας μέχρι στιγμής (%d ασκήσεις παίχτηκαν) αρχειοθετούνται στο φάκελο του σετ, δεν διαγράφονται: Η "Επαναφορά στατιστικών στοιχείων" τα επαναφέρει. Οι ασκήσεις και οι ! και !! μείνε όπως είναι. Ένας εσωτερικός κύκλος αφαιρείται, οπότε ο κύκλος είναι ολόκληρο το σύνολο ξανά.}
translate G WoodpeckerResetDo {Επαναφορά}
translate G WoodpeckerRestore {Επαναφορά στατιστικών στοιχείων του %s...}
translate G WoodpeckerRestoreAsk {Επαναφέρετε τα στατιστικά στοιχεία που έχουν τεθεί στην άκρη για το %s;}
translate G WoodpeckerRestoreSwap {Οι τρέχουσες (%d ασκήσεις που παίζονται) αφήνονται στην άκρη στη θέση τους, ώστε να μπορείτε να επιστρέψετε.}
translate G WoodpeckerCreate {Δημιουργώ}
translate G WoodpeckerBadNumber {Μη έγκυρος αριθμός: %s}
translate G WoodpeckerNoDifficulty {Επιλέξτε τουλάχιστον μία δυσκολία και έναν αριθμό ασκήσεων.}
translate G WoodpeckerDownloading {Λήψη παζλ από Lichess...}
translate G WoodpeckerBuilding {Δημιουργία βάσης δεδομένων του συνόλου...}
translate G WoodpeckerCreateFailed {Δεν ήταν δυνατή η δημιουργία του συνόλου:
%s}
translate G WoodpeckerCreated {Δημιουργήθηκε σετ: %d ασκήσεις.}
translate G WoodpeckerFewer {Ο Lichess έδωσε το %d από τα %d παζλ που ζητήθηκαν.}
translate G WoodpeckerNoFile {Δεν είναι δυνατή η ανάγνωση %s}
translate G WoodpeckerSkipped {%d παιχνίδια παραλείφθηκαν (χωρίς θέση ρύθμισης ή καμία κίνηση).}
translate G WoodpeckerMarksIncluded {Το κλειδί κινείται! και !! έχουν ήδη επισημανθεί, οπότε μπορείτε να ξεκινήσετε. Μπορείτε ακόμα να αξιολογήσετε το σετ με τον δικό σας κινητήρα από το μενού του.}
translate G WoodpeckerEvalRecommended {Να το αξιολογήσετε τώρα με την κριτική; Συνιστάται ανεπιφύλακτα: επισημαίνει τις βασικές κινήσεις! και !!, που κερδίζουν μπόνους πόντους. Χρειάζεται περίπου ένα δευτερόλεπτο ανά άσκηση και μπορεί επίσης να γίνει αργότερα.}
translate G WoodpeckerLevel_easiest {Το πιο εύκολο}
translate G WoodpeckerLevel_easier {Πιο εύκολο}
translate G WoodpeckerLevel_normal {Κανονικός}
translate G WoodpeckerLevel_harder {Πιο δύσκολο}
translate G WoodpeckerLevel_hardest {Το πιο δύσκολο}
translate G WoodpeckerEvalBusy {Γίνεται ήδη αξιολόγηση.}
translate G WoodpeckerSomeAnnotated {Οι σχολιασμοί υπάρχουν ήδη σε %d από %d ασκήσεις. Συμπληρώστε τα άλλα με την κριτική ή αντικαταστήστε τα πάντα με την κριτική;}
translate G WoodpeckerComplete {Συμπληρώστε με την κριτική}
translate G WoodpeckerOverwrite {Αντικαταστήστε με την κριτική}
translate G WoodpeckerAllAnnotated {Όλες οι ασκήσεις %d έχουν ήδη σχολιαστεί, επομένως η αναθεώρηση είναι προαιρετική. Να αντικατασταθούν τα σημάδια του συγγραφέα με αυτά της κριτικής;}
translate G WoodpeckerKeep {Κρατήστε τους σχολιασμούς}
translate G WoodpeckerEvaluating {Αξιολόγηση του σετ...}
translate G WoodpeckerEvalPhase_deep {Ανασκόπηση: αναζήτηση λύσεων}
translate G WoodpeckerEvalPhase_shallow {Ανασκόπηση: ποιες κινήσεις είναι προφανείς}
translate G WoodpeckerEvalPhase_write {Γράφοντας τα σημάδια}
translate G WoodpeckerEvalDone {Έγινε αξιολόγηση: %d ασκήσεις. %d κινήσεις σημειώθηκαν ! και %d σημειώθηκε !!, από το %d κινείται προς εύρεση.}
translate G WoodpeckerNoEngine {Δεν έχει διαμορφωθεί καμία μηχανή UCI (Εργαλεία > Μηχανές).}
translate G WoodpeckerEvalAsk {Αξιολογώ %d ασκήσεις με αυτόν τον κινητήρα:}
translate G WoodpeckerOtherMode {Μια άλλη εκπαίδευση ή παιχνίδι είναι η χρήση του πίνακα.}
translate G WoodpeckerDatabaseBusy {Δεν είναι δυνατή η ανάγνωση της βάσης δεδομένων του σετ ενώ ένα άλλο παιχνίδι ή προπόνηση χρησιμοποιεί τον πίνακα. Τελειώστε το και δοκιμάστε ξανά.}
translate G WoodpeckerDatabaseUnsaved {Η βάση δεδομένων του συνόλου έχει μη αποθηκευμένες αλλαγές. Αποθηκεύστε τα ή απορρίψτε τα πριν συνεχίσετε.}
translate G WoodpeckerNoSlot {Δεν υπάρχει δωρεάν υποδοχή βάσης δεδομένων για τη συνεδρία: κλείστε μια βάση δεδομένων και δοκιμάστε ξανά.
(%s)}
translate G WoodpeckerRestAsk {Οι υπόλοιπες ημέρες τελειώνουν στις %s. Έναρξη του κύκλου %d τέλος πάντων;}
translate G WoodpeckerUnratedShort {Οι ασκήσεις %d δεν αξιολογούνται: εκεί μετράει μόνο η γραμμή.}
translate G WoodpeckerRes1 {λυθεί}
translate G WoodpeckerRes2 {αποτυχημένος}
translate G WoodpeckerPaceHead {Μέσος}
translate G WoodpeckerPacePer {ανά άσκηση}
translate G WoodpeckerPaceTarget {στόχος %s s}
translate G WoodpeckerCardStreak {Ράβδωση}
translate G WoodpeckerCardPoints {Πόντοι}
translate G WoodpeckerCardDeadline {Διορία}
translate G WoodpeckerStreakSub {καθαρό στη σειρά}
translate G WoodpeckerPointsSub {του δυνατού}
translate G WoodpeckerDaysLeft {απομένουν μέρες}
translate G WoodpeckerExercise {Άσκηση %d από %d}
translate G WoodpeckerWhiteToMove {Λευκό για κίνηση}
translate G WoodpeckerBlackToMove {Μαύρο για κίνηση}
translate G WoodpeckerYourMove {Η κίνησή σου.}
translate G WoodpeckerSolved {Λύθηκε!}
translate G WoodpeckerFailed {Αποτυχημένος.}
translate G WoodpeckerPoints {+%s / %s}
translate G WoodpeckerNoMarks {(δεν αξιολογήθηκε: όχι ! / !! μπόνους ακόμα)}
translate G WoodpeckerQuotaDone {Ο σημερινός στόχος επιτεύχθηκε! Συνεχίστε ή τερματίστε τη συνεδρία.}
translate G WoodpeckerSolutionShown {Περάστε μέσα από τη λύση στον πίνακα ή στην κάρτα και, στη συνέχεια, πατήστε Enter.}
translate G WoodpeckerPaused {Σε παύση.}
translate G WoodpeckerAutoPaused {Παύση: καμία κίνηση για δύο λεπτά. Ο χρόνος μακριά δεν μετράει.}
translate G WoodpeckerSessionOver {Η συνεδρία τελείωσε}
translate G WoodpeckerCycleComplete {Ο κύκλος %d ολοκληρώθηκε!}
translate G WoodpeckerSumDate {Ημερομηνία}
translate G WoodpeckerSumDuration {Διάρκεια}
translate G WoodpeckerSumExercises {Οι ασκήσεις ολοκληρώθηκαν}
translate G WoodpeckerSumPoints {%s από %s πόντους}
translate G WoodpeckerSumAvg {Μέσος όρος ανά άσκηση}
translate G WoodpeckerSumQuota {Σημερινός στόχος}
translate G WoodpeckerSumCompare {Σε σχέση με τον προηγούμενο κύκλο: %d πιο γρήγορα, %d πιο αργά, %d σφάλματα διορθώθηκαν, %d νέα σφάλματα.}
translate G WoodpeckerSumReview {Για επανεξέταση: ασκήσεις %s}
translate G WoodpeckerCyclesTitle {Κύκλοι}
translate G WoodpeckerSessionsTitle {Συνεδρίες}
translate G WoodpeckerStatsNote {Οι βαθμοί χρησιμοποιούν τους βαθμούς αξιολόγησης %d. Οι προηγούμενες συνεδρίες βαθμολογούνται εκ νέου με τους ίδιους βαθμούς, επομένως οι κύκλοι συγκρίνονται αρκετά.}
translate G WoodpeckerNoData {Κανένας κύκλος ακόμα}
translate G WoodpeckerChartLegend {γραμμές: χρόνος επίλυσης διακεκομμένος: στόχος (προηγούμενος κύκλος μειώθηκε στο μισό)}
translate G WoodpeckerTagline {Λύστε το ίδιο σετ ξανά και ξανά, πιο γρήγορα κάθε φορά.}
translate G WoodpeckerExit {Αφήστε τη συνεδρία}
translate G WoodpeckerMore {Περισσότερες ασκήσεις}
translate G WoodpeckerToday {Σήμερα}
translate G WoodpeckerCycleShort {Κύκλος %d}
translate G WoodpeckerDaysPlanned {%d προγραμματισμένες ημέρες}
translate G WoodpeckerExercisesShort {γυμνάσια}
translate G WoodpeckerDeadline {προθεσμία %s}
translate G WoodpeckerHidden {Η λύση θα εμφανιστεί εδώ.}
translate G WoodpeckerSumCycle {Κύκλος}
translate G WoodpeckerTokenSave {Αποθήκευση και έλεγχος}
translate G WoodpeckerTokenCreate {Δημιουργήστε ένα διακριτικό (παζλ πεδίου: ανάγνωση)}
translate G WoodpeckerTokenOk {✓ Token λειτουργεί: %s.}
translate G WoodpeckerTokenRating {Αξιολόγηση παζλ %s.}
translate G WoodpeckerTokenNoScope {Αυτό το διακριτικό δεν έχει το εύρος παζλ: ανάγνωσης: δημιουργήστε ένα με τον παραπάνω σύνδεσμο.}
translate G WoodpeckerTokenInvalid {Ο Lichess δεν γνωρίζει αυτό το διακριτικό.}
translate G WoodpeckerTokenUnchecked {Δεν ήταν δυνατός ο έλεγχος του διακριτικού (δεν υπάρχει σύνδεση;). Θα χρησιμοποιηθεί ως έχει.}
translate G WoodpeckerTokenChecking {Έλεγχος του διακριτικού...}
translate G WoodpeckerTokenMissing {Χωρίς διακριτικό; Λειτουργεί επίσης, με την αξιολόγηση του παζλ που έχει καταχωρηθεί παραπάνω (προφίλ Lichess, Παζλ). Η λήψη είναι πιο αργή και μπορεί να εμφανιστούν γρίφοι που έχετε ήδη λύσει στο Lichess. με συμβολικό είναι πιο γρήγορο.}
translate G WoodpeckerPreset_automatic {Αυτόματο (πιο εύκολο)}
translate G WoodpeckerPreset_standard {Τυπικό (συνιστάται)}
translate G WoodpeckerPreset_challenge {Προκλητική}
translate G WoodpeckerPreset_tough {Σκληρός (κυρίως πάνω από το επίπεδό σας)}
translate G WoodpeckerPreset_custom {Εθιμο...}
translate G WoodpeckerPresetHelp_automatic {Κυρίως απλές τακτικές, για να τις δεις αμέσως: ο πρώτος στόχος του βιβλίου.}
translate G WoodpeckerPresetHelp_standard {Ένα τέταρτο πιο εύκολο, τα περισσότερα γύρω από το επίπεδό σας, μερικά πιο δύσκολα - η αναλογία των ενοτήτων Easy και Intermediate του βιβλίου.}
translate G WoodpeckerPresetHelp_challenge {Γύρω και πάνω από το επίπεδό σας, για δυνατούς παίκτες (όπως η ενότητα Για προχωρημένους του βιβλίου).}
translate G WoodpeckerPresetHelp_tough {Κυρίως πολύ πάνω από το επίπεδό σας, για δυνατούς παίκτες που θέλουν να τεντωθούν.}
translate G WoodpeckerPresetHelp_custom {Επιλέξτε μόνοι σας το μερίδιο κάθε επιπέδου Lichess.}
translate G WoodpeckerPresetRating {Τα επίπεδα είναι σχετικά με τη βαθμολογία του παζλ σας Lichess (%s).}
translate G WoodpeckerPresetNoRating {Τα επίπεδα είναι σχετικά με τη βαθμολογία του παζλ σας Lichess.}
translate G WoodpeckerRatingAsk {Η βαθμολογία σας στο παζλ Lichess}
translate G WoodpeckerBadRating {Εισαγάγετε τη βαθμολογία παζλ Lichess σας (400-3200): βρίσκεται στο προφίλ σας Lichess, στην περιοχή Παζλ.}
translate G WoodpeckerPresetStated {Τα επίπεδα είναι σχετικά με τη βαθμολογία που καταχωρίσατε (%s).}
translate G WoodpeckerDataDir {Φάκελος δεδομένων Woodpecker Method (κενός: δικός του Scid)}
translate G WoodpeckerNoDataDir {Δεν είναι δυνατή η εύρεση του φακέλου δεδομένων Woodpecker:\n%s\n\nΕίναι συνδεδεμένη η μονάδα; Ο φάκελος ορίζεται στις Επιλογές > Πόροι.}
translate G WoodpeckerDataDirMove {%d Τα σετ δρυοκολάπτων βρίσκονται στον προηγούμενο φάκελο δεδομένων:\n%s\n\nΜετακίνηση τους στον νέο;\n%s\n\nΌχι: ο νέος φάκελος ξεκινάει κενός και τα σετ παραμένουν εκεί που βρίσκονται.}
translate G WoodpeckerDataDirHasSets {Ο νέος φάκελος δεδομένων περιέχει ήδη %d σύνολα (συγχρονισμένα από άλλον υπολογιστή;):\n%s\n\nΤο Scid τα χρησιμοποιεί. Τα σύνολα του προηγούμενου φακέλου παραμένουν σε:\n%s}

# Board screenshot
menuText G ToolsScreenshot "Στιγμιότυπο οθόνης πίνακα" 0 \
  {Αποθηκεύστε την τρέχουσα θέση του πίνακα ως εικόνα PNG}
translate G ScreenshotTitle {Στιγμιότυπο οθόνης πίνακα}
translate G ScreenshotFileType {εικόνες PNG}
translate G ScreenshotOverwrite {Ένα αρχείο με αυτό το όνομα υπάρχει ήδη. Να το αντικαταστήσω;}
translate G ScreenshotError {Δεν ήταν δυνατή η αποθήκευση του στιγμιότυπου οθόνης.}
translate G ScreenshotSaved {Το στιγμιότυπο οθόνης πίνακα αποθηκεύτηκε:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText G ToolsPublishLichessStudy "Δημοσίευση τρέχοντος παιχνιδιού στη μελέτη Lichess..." 0 \
  {Δημοσιεύστε το τρέχον παιχνίδι ως νέο κεφάλαιο μιας από τις σπουδές σας στο Lichess}
translate G LichessStudyTitle {Δημοσίευση στη μελέτη Lichess}
translate G LichessStudyToPublish {Για δημοσίευση: %s (ένα κεφάλαιο ανά παιχνίδι)}
translate G LichessStudyToken {Token Lichess:}
translate G LichessStudyCreateToken {Δημιουργήστε ένα διακριτικό (μελέτη πεδίου: ανάγνωση και μελέτη: εγγραφή)}
translate G LichessStudySearch {Μελέτη αναζήτησης:}
translate G LichessStudyChapterSettings {Ρυθμίσεις κεφαλαίου}
translate G LichessStudyOrientation {Προσανατολισμός:}
translate G LichessStudyOrientationAuto {Αυτόματο}
translate G LichessStudyAnalysisMode {Λειτουργία ανάλυσης:}
translate G LichessStudyModeNormal {Κανονική ανάλυση}
translate G LichessStudyModeConceal {Απόκρυψη επόμενων κινήσεων}
translate G LichessStudyModePractice {Εξάσκηση με υπολογιστή}
translate G LichessStudyModeGamebook {Διαδραστικό μάθημα}
translate G LichessStudyCreateNew {Ή δημιουργήστε μια νέα μελέτη}
translate G LichessStudyName {Ονομα:}
translate G LichessStudyVisibility {Ορατότητα:}
translate G LichessStudyVisPrivate {Ιδιωτικός}
translate G LichessStudyVisUnlisted {Ακαταχώριστος}
translate G LichessStudyVisPublic {Κοινό}
translate G LichessStudyCreateAndPublish {Δημιουργία και δημοσίευση}
translate G LichessStudyAddByLink {Μελέτη στην οποία συνεισφέρετε (σύνδεσμος):}
translate G LichessStudyUnnamed {Μελέτη %s}
translate G LichessStudyAddButton {Προσθέτω}
translate G LichessStudyReload {Επαναφόρτωση λίστας}
translate G LichessStudyPublishButton {Δημοσιεύω}
translate G LichessStudyPublishGames {Δημοσίευση στη μελέτη Lichess (%s)...}
translate G LichessStudyAddedByLink {προστέθηκε μέσω συνδέσμου}

translate G LichessStudyNeedToken {Επικολλήστε το διακριτικό Lichess και πατήστε "Αποθήκευση".}
translate G LichessStudyLoading {Φόρτωση των σπουδών σας...}
translate G LichessStudyAccountStatus {Λογαριασμός %s: %s μελέτες. Επιλέξτε ένα και πατήστε "Δημοσίευση".}
translate G LichessStudyTokenInvalid {Το διακριτικό περιέχει μη έγκυρους χαρακτήρες: αντιγράψτε το ξανά από το Lichess.}
translate G LichessStudySaveTokenFirst {Αποθηκεύστε πρώτα το κουπόνι Lichess σας.}
translate G LichessStudyChecking {Έλεγχος μελέτης %s...}
translate G LichessStudyPickStudy {Επιλέξτε πρώτα μια μελέτη από τη λίστα.}
translate G LichessStudyAddLinkPrompt {Επικολλήστε τον σύνδεσμο μιας μελέτης, π.χ. https://lichess.org/study/AbCd1234}
translate G LichessStudyNameLength {Το όνομα της μελέτης πρέπει να αποτελείται από 2 έως 100 χαρακτήρες.}
translate G LichessStudyCreating {Δημιουργία μελέτης "%s"...}
translate G LichessStudyCreateFailed {Δεν ήταν δυνατή η δημιουργία της μελέτης "%s": %s\n\nΔεν δημοσιεύτηκε τίποτα.}
translate G LichessStudyDbClosed {Η βάση δεδομένων δεν είναι πλέον ανοιχτή.}
translate G LichessStudyTooManyGames {Επιλέξατε %s παιχνίδια, αλλά μια μελέτη Lichess έχει το πολύ %s κεφάλαια.}
translate G LichessStudyNoGame {Δεν υπάρχει παιχνίδι στον πίνακα.\n\nΓια να δημοσιεύσετε παιχνίδια από μια βάση δεδομένων, επιλέξτε τα στη Λίστα παιχνιδιών και χρησιμοποιήστε το μενού με το δεξί κλικ.}
translate G LichessStudyNoUsername {Δεν μπορώ να διαβάσω το όνομα χρήστη από την απάντηση Lichess.}
translate G LichessStudyCurlNotFound {curl δεν βρέθηκε: χρειάζεται για να μιλήσετε με τον Lichess.}
translate G LichessStudyGameNotFound {Το παιχνίδι %s δεν βρέθηκε στη βάση δεδομένων.}
translate G LichessStudyCannotRead {Δεν μπορώ να διαβάσω το παιχνίδι %s: %s}

translate G LichessStudyFull {η μελέτη είναι πλήρης: μια μελέτη Lichess περιέχει το πολύ %s κεφάλαια.}
translate G LichessStudyNoAnswer {Καμία απάντηση από τον Lichess: ελέγξτε τη σύνδεσή σας στο Διαδίκτυο.}
translate G LichessStudy401 {Μη έγκυρο ή ληγμένο διακριτικό (401).}
translate G LichessStudy403 {Δεν επιτρέπεται η άδεια (403): το διακριτικό δεν διαθέτει τα πεδία μελέτης: ανάγνωσης/μελέτης: εγγραφής ή δεν μπορείτε να γράψετε σε αυτήν τη μελέτη.}
translate G LichessStudy404 {Η μελέτη δεν βρέθηκε (404), ή είναι ιδιωτική και δεν είστε μέλος.}
translate G LichessStudy429 {Πάρα πολλά αιτήματα προς τον Lichess (429): περιμένετε ένα λεπτό και προσπαθήστε ξανά.}
translate G LichessStudyHttpError {Lichess (HTTP %s): %s}
translate G LichessStudyUnexpected {Απροσδόκητη απάντηση από το Lichess (HTTP %s). %s}
translate G LichessStudyNetworkError {Σφάλμα δικτύου: %s}

translate G LichessStudyOvfFree {Το "%s" έχει μόνο %s δωρεάν κεφάλαια από %s (το όριο Lichess), αλλά θέλετε να δημοσιεύσετε %s παιχνίδια.}
translate G LichessStudyOvfFull {Το "%s" είναι γεμάτο: μια μελέτη Lichess περιέχει το πολύ %s κεφάλαια.}
translate G LichessStudyOvfQuestion {%s\n\nΤι θέλετε να κάνετε;}
translate G LichessStudyOvfFirst {Δημοσιεύστε μόνο το πρώτο %s παιχνίδια εδώ (%s δεν θα δημοσιευθεί)}
translate G LichessStudyOvfSplit {Δημοσιεύστε το πρώτο %s παιχνίδια εδώ και τα άλλα %s σε μια νέα μελέτη}
translate G LichessStudyOvfAllNew {Δημοσιεύστε όλα τα παιχνίδια %s σε μια νέα μελέτη}
translate G LichessStudyOvfName {Νέο όνομα μελέτης:}

translate G LichessStudyCancelled {Η δημοσίευση ακυρώθηκε: τίποτα δεν δημοσιεύτηκε.}
translate G LichessStudyCheckingFree {Έλεγχος δωρεάν κεφαλαίων στο "%s"...}
translate G LichessStudyPublishing {Δημοσίευση %s παιχνιδιών στο "%s"...}
translate G LichessStudyGamesNotPublished {Τα παιχνίδια δεν δημοσιεύτηκαν επειδή η μελέτη είναι πλήρης: %s.}
translate G LichessStudyEmptyNew {Η νέα μελέτη "%s" δημιουργήθηκε αλλά δεν περιέχει κανένα από τα παιχνίδια (%s).}
translate G LichessStudyNothingPublished {Δεν δημοσιεύτηκε τίποτα.%s}
translate G LichessStudyReport {Δημιουργήθηκε %s του %s κεφάλαια (%s).%s\n\nΆνοιγμα της μελέτης στο πρόγραμμα περιήγησής σας;}
translate G LichessStudyReportItem {%s στο "%s"}
translate G LichessStudyNoChapters {Δεν δημιουργήθηκε κανένα κεφάλαιο.%s}
translate G LichessStudyReports {Η Lichess αναφέρει: %s}

translate G About {Για}
translate G AboutConfigDir {Κατάλογος διαμόρφωσης: %s}
translate G Back {Πίσω}
translate G Apply {Εφαρμογή}
translate G Browse {Αναζήτηση}
translate G Cancel {Άκυρο}
translate G Continue {Συνέχεια}
translate G Clear {Καθαρισμός}
translate G Close {Κλείσιμο}
translate G Contents {Περιεχόμενα}
translate G Defaults {Αρχικό}
translate G InvertSearch {Αντιστροφή αναζήτησης}
translate G Delete {Διαγραφή}
translate G Graph {Γράφημα}
translate G Help {Βοήθεια}
translate G Hide {Απόκρυψη}
translate G Import {Εισαγωγή}
translate G Index {Κατάλογος}
translate G LoadGame {Φώρτωση παρτίδας}
translate G PgnOpenInViewer {Άνοιγμα στο PGN Viewer}
translate G MergeGame {Συνένωση παρτίδας}
translate G MergeVariation {Παραλλαγή συγχώνευσης}
translate G MergeVariationIn {Συγχώνευση παραλλαγής σε}
translate G MergeGames {Συνένωση παρτίδων}
translate G MergeIncludeVars {Συμπεριλάβετε παραλλαγές και σχόλια}
translate G MergeUpToMove {Μέχρι να μετακινηθείτε:}
translate G MergeUnsavedGame {το ανοιχτό παιχνίδι, δεν έχει αποθηκευτεί ακόμα}
translate G MergeChooseGame {Επιλέξτε το παιχνίδι για συγχώνευση στη λίστα.}
translate G MergeNothingNew {Αυτό το παιχνίδι έχει ήδη όλες αυτές τις κινήσεις.}
translate G Preview {Προεπισκόπηση}
translate G Revert {Επαναφορά}
translate G Rename {Μετονομασία}
translate G Save {Αποθήκευση}
translate G Presets {Προεπιλογές}
translate G SavePreset {Αποθήκευση προκαθορισμένης αναζήτησης}
translate G PresetName {Προκαθορισμένο όνομα:}
translate G Search {Αναζήτηση}
translate G Stop {Διακοπή}
translate G Store {Αποθήκευση}
translate G Update {Ενημέρωση}
translate G ChangeOrient {Αλλαγή προσανατολισμού παραθύρου}
translate G ShowIcons {Εμφάνιση εικόνων}
translate G None {Κανένα}
translate G First {Πρώτο}
translate G Current {Τρέχων}
translate G Last {Τελευταίο}

# General messages:
translate G game {παρτίδα}
translate G games {παρτίδες}
translate G move {κίνηση}
translate G moves {κινήσεις}
translate G all {όλες}
translate G Yes {Ναι}
translate G No {Όχι}
translate G AreYouSure {Είσαι σίγουρος;}
translate G Both {Αμφότεροι}
translate G King {Βασιλιάς}
translate G Queen {Βασίλισσα}
translate G Rook {Πύργος}
translate G Bishop {Αξιωματικός}
translate G Knight {Ίππος}
translate G Pawn {Πιόνι}
translate G White {Λευκά}
translate G Black {Μαύρα}
translate G Player {Παίκτης}
translate G Rating {Βαθμολογία}
translate G RatingDiff {Διαφορά βαθμολογίας (Λευκά - Μαύρα)}
translate G AverageRating {Μέση βαθμολογία}
translate G Event {Διοργάνωση}
translate G Site {Τόπος}
translate G Country {Χώρα}
translate G IgnoreColors {Αγνόηση χρωμάτων}
translate G Date {Ημερομηνία}
translate G EventDate {Ημερομηνία διοργάνωσης}
translate G Decade {Δεκαετία}
translate G Year {Έτος}
translate G Month {Μήνας}
translate G Months {Ιανουάριος Φεβρουάριος Μάρτιος Απρίλιος Μάιος Ιούνιος Ιούλιος Αύγουστος Σεπτέμβριος Οκτώβριος Νοέμβριος Δεκέμβριος}
translate G Days {Κυρ Δευ Τρ Τε Πε Πα Σα}
translate G YearToToday {Τρέχον έτος}
translate G YearToTodayTooltip {Ορισμός ημερομηνίας από 1 έτος πίσω έως σήμερα}
translate G Result {Αποτέλεσμα}
translate G Round {Περίοδος}
translate G Length {Έκταση}
translate G ECOCode {Κώδικας ECO}
translate G ECO {ECO}
translate G Deleted {Διαγράφηκε}
translate G SearchResults {Αναζήτηση αποτελεσμάτων}
translate G OpeningTheDatabase {Βάση δεδομένων ανοιγμάτων}
translate G Database {Βάση δεδομένων}
translate G MenuDatabaseSlot {Βάση %d: %s}
translate G MenuImportIntoSlot {σε %d: %s}
translate G Filter {Φίλτρο}
translate G noGames {καμία παρτίδα}
translate G allGames {όλες οι παρτίδες}
translate G empty {κενό}
translate G clipbase {προσωρινή μνήμη clipbase}
translate G score {βαθμός}
translate G StartPos {Εναρκτήρια θέση}
translate G Total {Σύνολο}
translate G readonly {μόνο για ανάγνωση}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate G DbDlBusy {Γίνεται ήδη εισαγωγή μιας συλλογής παιχνιδιών. Περιμένετε να τελειώσει.}
translate G DbDlTarget {Βάλτε τα παιχνίδια:}
translate G DbDlNewBase {Μια νέα βάση δεδομένων}
translate G DbDlNoDuplicates {Τα παιχνίδια που έχει ήδη μια ανοιχτή βάση δεδομένων (ίδιοι παίκτες, ημερομηνία, αποτέλεσμα και κινήσεις) παραλείπονται, επομένως η εισαγωγή ξανά αργότερα προσθέτει μόνο τα νέα παιχνίδια.}
translate G DbDlNewBaseTitle {Ονομάστε τη νέα βάση δεδομένων}
translate G DbDlBaseOpen {Η βάση δεδομένων %s είναι ανοιχτή. Κλείστε το ή επιλέξτε άλλο όνομα.}
translate G DbDlConfirm {Τα αρχεία %d, %s συνολικά, θα ληφθούν και θα αποσυμπιεστούν. Χωρίς συσκευασία, τα παιχνίδια χρειάζονται πολλαπλάσιο ελεύθερο χώρο στο δίσκο κατά την εισαγωγή τους. Συνεχίζω;}
translate G DbDlDownloading {Λήψη %s: %s από %s}
translate G DbDlDownloadingNoSize {Λήψη %s: %s}
translate G DbDlUnpacking {Αποσυσκευασία %s...}
translate G DbDlFailed {Δεν ήταν δυνατή η λήψη του %s:
%s}
translate G DbDlUnreachable {Δεν ήταν δυνατή η πρόσβαση στον διακομιστή ή δεν έχει πλέον το αρχείο.}
translate G DbDlIncomplete {Η λήψη σταμάτησε πριν φτάσει ολόκληρο το αρχείο.}
translate G DbDlNoDownloader {Η λήψη χρειάζεται curl ή το πακέτο Tcl tls.}
translate G DbDlNo7z {Η αποσυσκευασία ενός αρχείου .7z χρειάζεται 7-Zip (7zz, 7z ή 7za) ή bsdtar. Εγκαταστήστε ένα από αυτά ή αποσυσκευάστε το αρχείο μόνοι σας και επιλέξτε το αρχείο .pgn ή .si5 μέσα σε αυτό.}
translate G DbDlUnpackFailed {Δεν ήταν δυνατή η αποσυσκευασία του %s:
%s}
translate G DbDlNoGames {Δεν βρέθηκε αρχείο PGN ή βάση δεδομένων Scid στο %s.}
translate G DbDlNeedPgn {Αυτό το αρχείο είναι μια βάση δεδομένων Scid, η οποία μπορεί να γίνει μόνο μια νέα βάση δεδομένων. Για να προσθέσετε παιχνίδια σε μια ανοιχτή βάση δεδομένων, κάντε λήψη ενός από τα αρχεία PGN.}
translate G DbDlExists {%s υπάρχει ήδη. Επιλέξτε άλλο όνομα για τη νέα βάση δεδομένων.}
translate G DbDlLumbraBrowser {Το Lumbra's Gigabase μπορεί να ληφθεί μόνο από την ιστοσελίδα του, η οποία θα ανοίξει τώρα στο πρόγραμμα περιήγησής σας.}
translate G DbDlLumbraNew {Για μια νέα βάση δεδομένων, πραγματοποιήστε λήψη του "Lombra's Gigabase OTB, si5 - Scid 5.0" (ή "Online") ή ενός από τα αρχεία PGN.}
translate G DbDlLumbraUpdate {Για να ενημερώσετε τη βάση δεδομένων, πραγματοποιήστε λήψη ενός αρχείου PGN όπως "OTB partal %d". Τα παιχνίδια που έχει ήδη η βάση δεδομένων παραλείπονται.}
translate G DbDlLumbraThenChoose {Όταν ολοκληρωθεί η λήψη, θα επιλέξετε το ληφθέν αρχείο.}
translate G DbDlLumbraWaiting {Κάντε κλικ στο OK όταν ολοκληρωθεί η λήψη και, στη συνέχεια, επιλέξτε το ληφθέν αρχείο.}
translate G DbDlLumbraFiles {Τα αρχεία Gigabase της Lumbra}
translate G DbDlChooseFile {Επιλέξτε το ληφθέν αρχείο Gigabase της Lumbra}
translate G DbImportTwicLatest {Εισαγωγή TWIC (Τελευταία)}
translate G DbImportTwicCurrentYear {Εισαγωγή TWIC (τρέχον έτος)}
translate G DbImportTwicAll {Εισαγωγή TWIC (Όλα τα θέματα)}
translate G DbDlTwicChecking {Έλεγχος του τελευταίου προβλήματος TWIC...}
translate G DbDlTwicProgress {Λήψη TWIC #%d (%d από %d)...}
translate G DbDlTwicUnpacking {Αποσυσκευασία και συγχώνευση TWIC #%d (%d από %d)...}
translate G DbDlTwicMissing {Δεν ήταν δυνατή η λήψη %d από %d ζητήματα TWIC:
%s

Εισαγωγή των προβλημάτων που λήφθηκαν;}

# Import games (skip duplicates):
translate G ImportInto {Εισαγωγή σε:}
translate G ImportStripComments {Διαγραφή σχολίων από εισαγόμενα παιχνίδια}
translate G Clipbase {Clipbase}
translate G NoWritableDatabases {Δεν υπάρχουν ανοιχτές βάσεις δεδομένων με δυνατότητα εγγραφής. Ανοίξτε ή δημιουργήστε πρώτα μια βάση δεδομένων.}
translate G Imported {Εισαγόμενος}
translate G Updated {Ενημερώθηκε}
translate G Into {σε}
translate G Skipped {Παράλειψη}
translate G DuplicateGame {διπλό παιχνίδι}
translate G DuplicateGames {διπλά παιχνίδια}
translate G PgnErrorsWarnings {Σφάλματα/προειδοποιήσεις PGN:}
translate G NoPgnErrorsWarnings {χωρίς σφάλματα ή προειδοποιήσεις PGN.}
translate G NoPgnGameFound {Το κείμενο προς επικόλληση δεν περιέχει παιχνίδι PGN.}
translate G AddGamesConfirm {Προσθήκη %1$d παιχνίδια στη βάση δεδομένων "%2$s";}
translate G NoGameSelected {Δεν έχει επιλεγεί παιχνίδι στη λίστα}
translate G GameCopied {Το παιχνίδι αντιγράφηκε στο πρόχειρο}
translate G GamesCopied {%d παιχνίδια αντιγράφηκαν στο πρόχειρο}
translate G GamePasted {Το παιχνίδι επικολλήθηκε από το πρόχειρο}
translate G GamesPasted {%d παιχνίδια επικολλήθηκαν από το πρόχειρο}

# Standard error messages:
translate G ErrNotOpen {Αυτή η βάση δεδομένων δεν είναι ανοικτή.}
translate G ErrReadOnly {Αυτή η βάση δεδομένων είναι μόνον για ανάγνωση. Δεν μπορεί να αντικατασταθεί.}
translate G ErrSearchInterrupted {Η αναζήτηση διακόπηκε. Τα αποτελέσματα δεν είναι πλήρη.}
translate G ErrNoClockComments {Δεν βρέθηκαν [%clk] σχόλια ρολογιού σε αυτό το παιχνίδι.    Προσθέστε ώρες ρολογιού μέσω του παραθύρου σχολίων (Ctrl+E) για να χρησιμοποιήσετε αυτήν τη δυνατότητα.}
translate G WebInterfaceMissing {Η διεπαφή ιστού (scid-web) δεν αποτελεί μέρος αυτής της εγκατάστασης. Έρχεται με τα πακέτα κυκλοφορίας μετά την έκδοση 5.1.4.88.}
translate G WebInterfaceFailed {Η διεπαφή ιστού δεν μπόρεσε να ξεκινήσει:}
translate G WebInterfaceOpenBases {Οι βάσεις δεδομένων ανοίγουν στο scidCommunity ανοίγουν μόνο για ανάγνωση στη διεπαφή ιστού. Για να αποθηκεύσετε παιχνίδια από το πρόγραμμα περιήγησης, κλείστε πρώτα τη βάση δεδομένων εδώ.\n\nΜια βάση δεδομένων που ανοίγει στο πρόγραμμα περιήγησης δεν μπορεί να ανοίξει εδώ μέχρι να σταματήσει η διεπαφή ιστού.}
translate G WebInterfaceOpenBasesWin {Οι βάσεις δεδομένων που ανοίγουν στο scidCommunity δεν μπορούν να ανοίξουν στη διεπαφή ιστού. Για να χρησιμοποιήσετε ένα στο πρόγραμμα περιήγησης, κλείστε το πρώτα εδώ.\n\nΜια βάση δεδομένων που ανοίγει στο πρόγραμμα περιήγησης δεν μπορεί να ανοίξει εδώ μέχρι να σταματήσει η διεπαφή ιστού.}
translate G ErrFileInUse {Σφάλμα: το αρχείο χρησιμοποιείται ήδη. Κλείστε οποιαδήποτε άλλη εφαρμογή χρησιμοποιώντας αυτήν τη βάση δεδομένων.}

# Drag and drop
translate G DndCannotOpenUri {Δεν είναι δυνατό το άνοιγμα του URI}
translate G DndInvalidUri {Μη έγκυρο URI}
translate G DndUriRejected {Το URI απορρίφθηκε}
translate G DndUriRejectedDetail {Βάσεις δεδομένων Scid (.si5, .si4, .si3) ή αρχεία PGN/EPD.}
translate G DndEmptyUriList {Δεν βρέθηκαν αρχεία στη λίστα URI που αποτέθηκε}
translate G DndOwnerDidntRespond {Η απόθεση απέτυχε: ο κάτοχος της επιλογής δεν απάντησε}




# Game information:
translate G twin {δίδυμες}
translate G deleted {διεγραμμένη}
translate G comment {σχόλιο}
translate G hidden {κρυμένη}
translate G LastMove {Τελευταία κίνηση}
translate G NextMove {Επόμενη}
translate G GameStart {Αρχή παρτίδας}
translate G LineStart {Αρχή γραμμής}
translate G GameEnd {Τέλος παρτίδας}
translate G LineEnd {Τέλος γραμμής}

# Player information:
translate G PInfoAll {Αποτελέσματα για <b>όλες</b> τις παρτίδες}
translate G PInfoFilter {Αποτελέσματα για τις <b>φιλτραρισμένες</b> παρτίδες}
translate G PInfoAgainst {Αποτελέσματα εναντίον}
translate G PInfoMostWhite {Τα κοινότερα ανοίγματα ως Λευκά}
translate G PInfoMostBlack {Τα κοινότερα ανοίγματα ως Μαύρα}
translate G PInfoRating {Ιστορικό βαθμολόγησης}
translate G PInfoBio {Βιογραφία}
translate G PInfoEditInfo {Επεξεργασία πληροφοριών}
translate G PInfoEloFile {Αρχείο}

# Tablebase information:
translate G Draw {Ισοπαλία}
translate G with {με}
translate G only {μόνο}
translate G lose {απώλεια}
translate G loses {χάνει}

# Tip of the day:
translate G Tip {Συμβουλή}
translate G TipAtStartup {Συμβουλές κατά την εκκίνηση}
translate G TipConvertPGN {Μπορείτε να έχετε καλύτερη απόδοση μετατρέποντας αρχεία PGN}

# Tree window menus:
menuText G TreeFile "Αρχείο" 0
menuText G TreeFileFillWithBase "Γέμισμα της μνήμης με την βάση" 0 {Γεμίστε την προσωρινή μνήμη cache με όλα τις παρτίδες της τρέχουσας βάσης}
menuText G TreeFileFillWithGame "Γέμισμα της μνήμης με παρτίδα" 0 {Γεμίστε την προσωρινή μνήμη cache με την τρέχουσα παρτίδα στην τρέχουσα βάση}
menuText G TreeFileSetCacheSize "Μέγεθος προσωρινής μνήμης" 0 {Καθορίστε το μέγεθος της προσωρινής μνήμης cache}
menuText G TreeFileCacheInfo "Αποθήκευση πληροφοριών στην μνημη" 0 {Μεταβιβάστε τις πληροφορίες στην μνήμη cache}
menuText G TreeFileSave "Αποθήκευση του αρχείου προσωρινής μνήμης" 0 {Αποθηκεύστε το αρχείο δένδρου της προσωρινής μνήμης (.stc)}
menuText G TreeFileFill "Γέμισμα του αρχείου προσωρινής μνήμης" 0 \
  {Γεμίστε το αρχείο προσωρινής μνήμης με συνήθεις θέσεις ανοιγμάτων}
menuText G TreeFileBest "Λίστα καλύτερων παρτίδων" 0 {Εμφάνιση του καλύτερου δένδρου λίστας παρτίδων}
menuText G TreeFileGraph "Παράθυρο γραφήματος" 0 {Εμφάνιση του γραφήματος γι' αυτόν τον κλάδο δένδρου}
menuText G TreeFileCopy "Αντιγραφή του κειμένου του δένδρου στην προσωρινή μνήμη Clipboard" 1 \
  {Αντιγράψτε το δένδρο των στατιστικών στην προσωρινή μνήμη clipboard}
menuText G TreeFileClose "Κλείσιμο του παραθύρου δένδρου" 0 {Κλείστε το παράθυρο του δένδρου}
menuText G TreeMask "Μάσκα" 0
menuText G TreeMaskNew "Νέα" 0 {Νέα μάσκα}
menuText G TreeMaskOpen "Άνοιγμα" 0 {Ανοίξτε μια μάσκα}
menuText G TreeMaskOpenRecent "Άνοιγμα πρόσφατης" 0 {Ανοίξτε πρόσφατη μάσκα}
menuText G TreeMaskSave "Αποθήκευση" 0 {Αποθηκεύστε την μάσκα}
menuText G TreeMaskClose "Κλείσιμο" 0 {Κλείστε τη μάσκα}
menuText G TreeMaskFillWithGame "Γέμισμα με παρτίδα" 0 {Γεμίστε την μάσκα με μια παρτίδα}
menuText G TreeMaskFillWithBase "Γέμισμα με βάση" 0 {Γεμίστε τη μάσκα με όλες τις παρτίδες της βάσης}
menuText G TreeMaskInfo "Info" 0 {Show statistics for current mask}
menuText G TreeMaskDisplay "Εμφάνιση χάρτη μάσκας" 0 {Εμφανίστε τα δεδομένα της μάσκας σε μορφή δένδρου}
menuText G TreeMaskSearch "Αναζήτηση" 0 {Αναζήτηση στην τρέχουσα μάσκα}
menuText G TreeSort "Ταξινόμηση" 0
menuText G TreeSortAlpha "Αλφαβητική" 0
menuText G TreeSortECO "Κώδικας ECO" 0
menuText G TreeSortFreq "Συχνότητα" 0
menuText G TreeSortScore "Βαθμολογία" 0
menuText G TreeOpt "Επιλογές" 0
menuText G TreeOptSlowmode "Αργή λειτουργία" 0 {Αργή λειτουργία των ενημερώσεων (μεγάλη ακρίβεια)}
menuText G TreeOptFastmode "Γρήγορη λειτουργία" 0 {Γρήγορη λειτουργία των ενημερώσεων (χωρίς αντιμετάθεση κίνησης)}
menuText G TreeOptFastAndSlowmode "Αργή και γρήγορη λειτουργία" 0 {Γρήγορη λειτουργία και έπειτα αργή λειτουργία για ενημερώσεις}
menuText G TreeOptStartStop "Αυτόματη ανανέωση" 0 {Εναλλάσει την αυτόματη ανανέωση του παραθύρου του δένδρου}
menuText G TreeOptLock "Lock" 0 {Lock/unlock the tree to the current database}
menuText G TreeOptAutoLoadMask "Αυτόματη φόρτωση της τελευταίας μάσκας" 0 \
  {Ανοίξτε αυτόματα τη μάσκα που χρησιμοποιήθηκε πιο πρόσφατα όταν ανοίξει ένα παράθυρο δέντρου}
menuText G TreeOptTraining "Προπόνηση" 0 {Ενεργοποίηση/απενεργοποίηση της λειτουργίας εκπαίδευσης}
menuText G TreeOptDepth "Βάθος μετακίνησης" 0 {Αριθμός μισών κινήσεων προς εμφάνιση στο δέντρο (1-4)}
menuText G TreeOptAutosave "Αυτόματη αποθήκευση του αρχείου προσωρινής μνήμης" 0 \
  {Αποθηκεύει αυτόματα το αρχείο προσωρινής μνήμης όταν κλείσετε το παράθυρο δένδρου}
menuText G TreeHelp "Βοήθεια" 0
menuText G TreeHelpTree "Δένδρο βοήθειας" 0
menuText G TreeHelpIndex "Κατάλογος βοήθειας" 0
menuText G TreeFindGames "Εύρεση παρτίδων με σχολιασμό" 0 {Δημιουργία λίστας των παρτίδων όπου αυτή η κίνηση παίχτηκε με σχολιασμό}
translate G SaveCache {Αποθήκευση προσωρινής μνήμης Cache}
translate G Training {Προπόνηση}
translate G PlayFromHere {Παίξτε από εδώ}
translate G PlayFromHereHelp {Ο κινητήρας απαντά όταν επιτευχθεί πρώτα είτε ο χρόνος είτε το όριο βάθους. Το μηδέν σημαίνει ότι δεν υπάρχει όριο για αυτό το πεδίο.}
translate G PlayFromHereLimit {Ορίστε όριο χρόνου και βάθους}
translate G PlayFromHereBusy {Ολοκληρώστε την τρέχουσα κριτική ή Ολοκληρώστε πρώτα το παιχνίδι.}
translate G TreeTrainingEndOfLine {Έφτασε στο τέλος της γραμμής.}
translate G TreeTrainingMoveNotInBase {Αυτή η κίνηση δεν βρίσκεται στη βάση δεδομένων.}
translate G LockTree {Κλείδωμα}
translate G TreeDepth {Βάθος δέντρου (μισές κινήσεις):}
translate G TreeLocked {κλειδωμένο}
translate G TreeTimingSearch {έρευνα}
translate G TreeTimingStats {στατιστικά}
translate G TreeBest {Καλύτερο}
translate G TreeBestGames {Οι καλύτερες παρτίδες του δένδρου}
translate G TreeFindAnyAnn {οποιοσδήποτε σχολιασμός}
translate G TreeFindStalePos {Η τρέχουσα θέση δεν ταιριάζει πλέον με τη σχολιασμένη θέση του δένδρου.\nΕπιστρέψτε σε αυτήν και δοκιμάστε ξανά.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate G TreeTitleRow \
{Move                          ECO       Frequency    Score  AvElo Perf avLen AvYear %Draws     %Νίκη}
translate G TreeTotal {ΣΥΝΟΛΟ}
translate G TreeWindowTitle {Δέντρο}
translate G DoYouWantToSaveFirst {Θέλετε να αποθηκεύσετε πρώτα;}
translate G AddToMask {Προσθήκη στην μάσκα}
translate G RemoveFromMask {Απομάκρυνση από την μάσκα}
translate G AddThisMoveToMask {Προσθήκη αυτής της κίνησης στην μάσκα}
translate G SearchMask {Αναζήτηση στην μάσκα}
translate G DisplayMask {Εμφάνιση μάσκας}
translate G Nag {Κώδικας Nag}
translate G Marker {Μαρκαδόρος}
translate G Include {Περιλαμβάνει}
translate G Exclude {Εξαιρεί}
translate G MainLine {Κύρια γραμμή}
translate G Bookmark {Σελιδοδείκτης}
translate G NewLine {Νέα γραμμή}
translate G ToBeVerified {Να εξακριβωθεί}
translate G ToTrain {Να εξασκηθεί}
translate G Dubious {Αμφίβολη}
translate G ToRemove {Προς απομάκρυνση}
translate G NoMarker {Χωρίς μαρκαδόρο}
translate G ColorMarker {Χρώμα}
translate G WhiteMark {Λευκό}
translate G GreenMark {Πράσινο}
translate G YellowMark {Κίτρινο}
translate G BlueMark {Γαλάζιο}
translate G RedMark {Κόκκινο}
translate G CommentMove {Σχολιασμός κίνησης}
translate G CommentPosition {Σχολιασμός θέσης}
translate G AddMoveToMaskFirst {Πρώτα να προστεθεί η κίνηση στην μάσκα}
translate G OpenAMaskFileFirst {Πρώτα να ανοιχτεί ένα αρχείο μάσκας}
translate G Positions {Θέσεις}
translate G Moves {Κινήσεις}

# Finder window:
menuText G FinderFile "Αρχείο" 0
menuText G FinderFileSubdirs "Αναζήτηση στους υποκαταλόγους" 0
menuText G FinderFileClose "Κλείσιμο αναζήτησης αρχείου" 0
menuText G FinderSort "Ταξινόμηση" 0
menuText G FinderSortType "Τύπος" 0
menuText G FinderSortSize "Μέγεθος" 0
menuText G FinderSortMod "Τροποποιήθηκε" 0
menuText G FinderSortName "Όνομα" 0
menuText G FinderSortPath "Διαδρομή" 0
menuText G FinderTypes "Τύποι" 0
menuText G FinderTypesScid "Βάσεις δεδομένων Scid" 0
menuText G FinderTypesOld "Βάσεις δεδομένων Scid παλαιάς μορφής" 0
menuText G FinderTypesPGN "Αρχεία PGN" 0
menuText G FinderTypesEPD "Αρχεία EPD" 0
menuText G FinderTypesRep "Αρχεία ρεπερτορίου" 0
menuText G FinderHelp "Βοήθεια" 0
menuText G FinderHelpFinder "Βοήθεια για την αναζήτηση αρχείων" 0
menuText G FinderHelpIndex "Κατάλογος βοήθειας" 0
translate G FileFinder {Αναζήτηση αρχείου}
translate G FinderDir {Κατάλογος}
translate G FinderDirs {Κατάλογοι}
translate G FinderFiles {Αρχεία}
translate G FinderUpDir {επάνω}
translate G FinderCtxOpen {Άνοιγμα}
translate G FinderCtxBackup {Αντίγραφο ασφαλείας}
translate G FinderCtxCopy {Αντιγραφή}
translate G FinderCtxMove {Μεταφορά}
translate G FinderCtxDelete {Διαγραφή}

# Player finder:
menuText G PListFile "Αρχείο" 0
menuText G PListFileUpdate "Ανανέωση/Ενημέρωση" 0
menuText G PListFileClose "Κλείσιμο αναζήτησης αναπαραγωγής" 0
menuText G PListSort "Ταξινόμηση" 0
menuText G PListSortName "Όνομα" 0
menuText G PListSortElo "Elo" 0
menuText G PListSortGames "Παρτίδες" 0
menuText G PListSortOldest "Παλαιότερη" 0
menuText G PListSortNewest "Νεότερη" 2

# Tournament finder:
menuText G TmtFile "Αρχείο" 0
menuText G TmtFileUpdate "Ανανέωση" 0
menuText G TmtFileClose "Κλείσιμο αναζήτησης προκριματικών" 0
menuText G TmtSort "Ταξινόμηση" 0
menuText G TmtSortDate "Ημερομηνία" 0
menuText G TmtSortPlayers "Παίκτες" 0
menuText G TmtSortGames "Παρτίδες" 0
menuText G TmtSortElo "Elo" 0
menuText G TmtSortSite "Τοποθεσία" 0
menuText G TmtSortEvent "Διοργάνωση" 1
menuText G TmtSortWinner "Νικητής" 0
translate G TmtLimit "Όριο λίστας"
translate G TmtMeanElo "Μέσος Elo"
translate G TmtNone "Δεν βρέθηκαν προκριματικοί που να ταιριάζουν."

# Graph windows:
menuText G GraphFile "Αρχείο" 0
menuText G GraphFileColor "Αποθήκευση ως έγρωμο PostScript..." 8
menuText G GraphFileGrey "Αποθήκευση ως γρκίζο PostScript..." 8
menuText G GraphFileClose "Κλείσιμο παραθύρου" 6
menuText G GraphOptions "Επιλογές" 0
menuText G GraphOptionsWhite "Λευκά" 0
menuText G GraphOptionsBlack "Μαύρα" 0
menuText G GraphOptionsBoth "Και τα δύο" 1
menuText G GraphOptionsPInfo "Πληροφορίες παίκτη" 0
menuText G GraphOptionsEloFile "Elo από το αρχείο αξιολόγησης" 0
menuText G GraphOptionsEloDB "Elo από τη βάση δεδομένων" 0
translate G GraphFilterTitle "Γράφημα φίλτρου: ποσοστό των παιχνιδιών που έφτασαν σε θέση"
translate G GraphAbsFilterTitle "Φίλτρο γραφήματος: συχνότητα παρτίδας"
translate G GraphWinPctTitle "Γράφημα φίλτρου: % νίκης (1-0 και 0-1) στην τρέχουσα θέση ανά έτος"
translate G ConfigureFilter "Προσαρμογή των αξόνων Χ ως προς Έτος, Βαθμολογία και Κινήσεις"
translate G FilterEstimate "Εκτίμηση"
translate G TitleFilterGraph "scidCommunity: Φιλτράρισμα γραφήματος"
translate G WinPct "% νίκης"
translate G GraphLine "Γραμμικό γράφημα"
translate G GraphBar "Διάγραμμα ράβδων"
translate G GraphPopup "Αναδυόμενος πίνακας"
translate G PgnVarClose {Κλείστε όλες τις παραλλαγές}
translate G PgnVarOpen {Ανοίξτε όλες τις παραλλαγές}
translate G PgnEvaluate {Αξιολογώ}
translate G PgnSaveEval {Αποθήκευση Αξιολόγησης}
translate G PgnOptShort "Σύντομη κεφαλίδα (3 γραμμών)."
translate G PgnOptSymbols "Συμβολικοί σχολιασμοί"
translate G PgnOptIndentC "Σχόλια εσοχής"
translate G PgnOptIndentV "Παραλλαγές εσοχής"
translate G PgnOptColumn "Στυλ στήλης (μία κίνηση ανά γραμμή)"
translate G PgnOptSpace "Διάστημα μετά την κίνηση αριθμών"
translate G PgnOptStripMarks "Αφαιρέστε τους έγχρωμους κωδικούς τετραγώνου/βέλους"
translate G PgnOptBoldMainLine "Χρησιμοποιήστε Έντονο κείμενο για κινήσεις κύριας γραμμής"
translate G PgnOptCenter "Κέντρο τρέχουσας μετακίνησης"

# Analysis window:
translate G AddAllVariations {Προσθήκη όλων των βαριαντών}
translate G AddMove {Προσθήκκη κίνησης}
translate G RemoveMove {Κατάργηση Μετακίνηση}
translate G Annotate {Υπομνηματισμός}
translate G FinishGame {Ολοκλήρωση παρτίδας}
translate G StartEngine {Εκκίνηση μηχανής}
translate G LockEngine {Κλείδωμα της μηχανής στην τρέχουσα θέση}
translate G AnalysisCommand {Εντολή ανάλυσης}
translate G PreviousChoices {Προηγούμενες επιλογές}
translate G AnnotateTime {Καθορίστε τον χρόνο μεταξύ των κινήσεων σε δευτερόλεπτα}
translate G AnnotateAll {Για κινήσεις και των δύο πλευρών}
translate G AnnotateWhite {Για τις κινήσεις μόνο των Λευκών}
translate G AnnotateBlack {Για τις κινήσεις μόνο των Μαύρων}
translate G AnnotateBlundersOnlyScoreChange {Η ανάλυση αναφέρει σφάλμα και το σκορ άλλαξε από/σε: }
translate G LowPriority {Χαμηλή προτεραιότητα της CPU}
translate G ConfigureInformant {Informant}
translate G Informant!? {Ενδιαφέρουσα κίνησηInteresting move}
translate G Informant? {Φτωχή κίνηση}
translate G Informant?? {Σφάλμα}
translate G Informant?! {Αμφίβολη κίνηση}
translate G Informant+= {Τα Λευκά έχουν μικρό πλεονέκτημα}
translate G Informant+/- {Τα Λευκά έχουν μέτριο πλεονέκτημα}
translate G Informant+- {Τα Λευκά έχουν αποφασιστικό πλεονέκτημα}
translate G Informant+-- {Η παρτίδα θεωρείται κερδισμένη}
translate G AnalysisAutoCommentTooltip {Δημιουργήστε σχόλια AI για ολόκληρο το παιχνίδι}
translate G MoveLabelBest {Καλύτερη}
translate G MoveLabelExcellent {Εξαιρετική}
translate G MoveLabelGood {Καλή}
translate G MoveLabelInaccuracy {Ανακρίβεια}
translate G MoveLabelMistake {Λάθος}
translate G MoveLabelBlunder {Χοντρό λάθος}
translate G MoveLabelBrilliant {Λαμπρή}
translate G MoveLabelGreat {Πολύ καλή}
translate G MoveLabelMiss {Χαμένη ευκαιρία}
translate G MoveLabelForced {Αναγκαστική}
translate G MoveLabelBook {Θεωρία}
translate G GameComment {Σχόλιο παιχνιδιού}
translate G GameCommentTooltip {Σαρώστε το παιχνίδι για σχολιασμένες κινήσεις και δημιουργήστε περίληψη AI}
translate G ReviewGameButton {Έλεγχος παρτίδας}
translate G ReviewGameButtonTooltip {Έλεγξε κάθε κίνηση της τρέχουσας γραμμής και χαρακτήρισέ την}
translate G ReviewMoveButton {Σχόλιο κίνησης}
translate G ReviewMoveButtonTooltip {Χαρακτήρισε την κίνηση από εδώ και γράψε την}
translate G ReviewSettings {Ρυθμίσεις ελέγχου}
translate G ReviewSettingsTooltip {Configure the review settings}
translate G ToolsWhatThreat {Ποια είναι η απειλή;}
translate G ToolsWhatThreatTooltip {Ρώτησε τη μηχανή τι απειλεί το μέρος που παίζει}
translate G WhatThreatRunning {Μια ανάλυση απειλών εκτελείται ήδη.}
translate G WhatThreatNoEngine {Δεν έχει ρυθμιστεί μηχανή. Διάλεξε μία στα Εργαλεία -> Λίστα μηχανών ή άνοιξε πρώτα ένα παράθυρο μηχανής.}
translate G WhatThreatNoPosition {Δεν υπάρχει θέση για εξέταση.}
translate G WhatThreatNoMove {Δεν υπάρχει κίνηση για σχολιασμό εδώ. Πήγαινε πρώτα σε μια κίνηση της παρτίδας.}
translate G WhatThreatFailed {Η ανάλυση απειλών δεν μπόρεσε να ξεκινήσει: %s}
translate G WhatThreatNothingForcing {Το %s δεν έχει τίποτα εξαναγκαστικό εδώ: καμία κίνηση δεν κερδίζει υλικό ούτε δίνει σαχ.}
translate G ReviewVerifier {Μηχανή επαλήθευσης}
translate G ReviewVerifierOff {Ανενεργό (χωρίς επαλήθευση)}
translate G ReviewVarLines {Παραλλαγές προς εγγραφή}
translate G ReviewVarCp {Περιθώριο παραλλαγών (cp)}
translate G ReviewReplaceMarks {Αντικαταστήστε αντικρουόμενα σημεία και αξιολογήσεις}
translate G ReviewLabelsTab {Ετικέτες}
translate G ReviewLabelsIntro {Αυτά επιλέγουν ποιες λέξεις γράφει η κριτική στα σχόλια κίνησης του παιχνιδιού (Επισκόπηση παιχνιδιού, παρτίδα σχολιασμού και Μετακίνηση σχολίου ομοίως). Το [%eval …] γράφεται πάντα. τα σημάδια του πίνακα δεν αλλάζουν από αυτά τα πλαίσια.}
translate G ReviewLabelDescBest {η κορυφαία κίνηση, η πρώτη επιλογή του κινητήρα}
translate G ReviewLabelDescExcellent {μια ολίσθηση, λιγότερο από 2% ευκαιρία νίκης χαμένη}
translate G ReviewLabelDescGood {μια ολίσθηση, χαμένη ευκαιρία νίκης 2–5%.}
translate G ReviewLabelDescInaccuracy {ένα λάθος, 5–10% χαμένη ευκαιρία νίκης}
translate G ReviewLabelDescMistake {ένα λάθος, 10–20% χαμένη ευκαιρία νίκης}
translate G ReviewLabelDescBlunder {ένα λάθος, 20% ή περισσότερο χαμένη ευκαιρία νίκης}
translate G ReviewLabelDescBrilliant {θυσία ήχου, η κορυφαία κίνηση και όχι ήδη νίκη}
translate G ReviewLabelDescGreat {η μόνη κίνηση, κρατά το παιχνίδι ή σώζει μια χαμένη θέση}
translate G ReviewLabelDescMiss {ένα νικητήριο πλεονέκτημα πετάχτηκε μακριά}
translate G ReviewLabelDescForced {η μόνη νόμιμη κίνηση, καμία άλλη κίνηση δεν μπορεί να παίξει}
translate G ReviewLabelDescBook {μια κίνηση βιβλίου, ακολουθεί το βιβλίο έναρξης}
translate G ReviewMoveWait {Αναμονή για το βάθος ελέγχου}
translate G ReviewMovetime {Όριο χρόνου (ms)}
translate G ReviewCloudAdopted {%s from the cloud}
translate G ReviewCloudEval {Cloud pre-pass}
translate G ReviewEstimatedRating {αξιολόγηση απόδοσης (από αυτή την παρτίδα)}
translate G ReviewOpeningMoves {Κινήσεις ανοίγματος}
translate G ReviewFromPreset {%s (από το προφίλ μηχανής)}
translate G ReviewProgress {Έλεγχος θέσης %s από %s}
translate G ReviewWaitForDepth {Αναμονή για βάθος %s}
translate G ReviewFailed {Ο έλεγχος απέτυχε: %s}
translate G ReviewCoach {Κείμενο προπονητή}
translate G ReviewCoachProgress {σχολιασμός %s από %s · κείμενο %s από %s}
translate G ReviewCoachStreamWaiting {Περιμένοντας την απάντηση...}
translate G ReviewWriting {Σύνταξη ανάλυσης...}
translate G ReviewCoachSettings {Ρυθμίσεις προπονητή...}
translate G ReviewTab {Κριτική}
translate G ReviewCoachTab {Προπονητής}
translate G CoachRequestCeilingLabel {Συνολικό χρονικό όριο (δευτερόλεπτα):}
translate G CoachRequestCeilingHint {Το όλο αίτημα διακόπτεται μετά από τόσο καιρό, ακόμη και ενώ εξακολουθεί να απαντά. Κανένα όριο δεν επιτρέπει σε ένα αργό μοντέλο να τελειώσει όσο καιρό χρειάζεται.}
translate G CoachCeilingNoLimit {Κανένα όριο}
translate G CoachIdleTimeoutLabel {Παραιτηθείτε μετά από καμία απάντηση για (λεπτά):}
translate G CoachIdleTimeoutHint {Εάν δεν ληφθούν δεδομένα για τόσα λεπτά, το αίτημα διακόπτεται και επαναλαμβάνεται (0 το απενεργοποιεί). Το συνολικό χρονικό όριο παραπάνω μπορεί να σταματήσει μια απάντηση που εξακολουθεί να φθάνει.}
translate G CoachEffortLabel {Προσπάθεια συλλογισμού:}
translate G CoachEffortOllamaHint {Το σκεπτικό του Ollama για αυτό το μοντέλο.}
translate G CoachEffortOllamaUnreadHint {Τα στοιχεία ελέγχου σκέψης του μοντέλου δεν μπορούσαν να διαβαστούν. true ή false αποστέλλεται ως ρύθμιση σκέψης του Ollama.}
translate G CoachEffortOpenAIHint {Τιμές που δέχεται αυτό το τελικό σημείο για αυτό το μοντέλο. Μια τιμή που δεν αποδέχεται μπορεί να αποτύχει στο αίτημα.}
translate G CoachEffortOpenAIUnknownHint {Αυτό το τελικό σημείο δεν διαφημίζει τα συλλογιστικά του επίπεδα. Αυτά είναι κοινά ονόματα, όχι εγγυημένη λίστα.}
translate G CoachEffortPGSHint {Στάλθηκε ως αιτιολογία_προσπάθεια. Το προεπιλεγμένο μοντέλο δεν στέλνει τίποτα. κανένας δεν σκέφτεται εκεί που το υποστηρίζει το μοντέλο και τα υψηλότερα επίπεδα ζητούν περισσότερη σκέψη.}
translate G CoachEffortPGSThinkOff {Τεκμηριωμένο για αυτό το μοντέλο: δεν σκέφτεται από προεπιλογή. επιλέξτε υψηλό ή μέγιστο για να ενεργοποιήσετε τη σκέψη.}
translate G CoachEffortPGSThinkOn {Τεκμηριωμένο για αυτό το μοντέλο: σκέφτεται από προεπιλογή. επιλέξτε κανένα για μια γρήγορη, άμεση απάντηση.}
translate G CoachThinkingLevelLabel {Επίπεδο σκέψης:}
translate G CoachThinkingBudgetLabel {Προϋπολογισμός σκέψης:}
translate G CoachEffortGeminiLevelHint {Πόσο μπορεί να σκεφτεί το μοντέλο πριν απαντήσει.}
translate G CoachEffortGeminiBudgetHint {Τα διακριτικά που το μοντέλο μπορεί να ξοδέψει στη σκέψη ή 0 για να απενεργοποιήσει τη σκέψη όπου το μοντέλο το επιτρέπει.}
translate G CoachEffortDeepSeekHint {Η συλλογιστική προσπάθεια του DeepSeek για αυτό το αίτημα.}
translate G CoachModelsLoading {Φόρτωση μοντέλων...}
translate G CoachModelsNeedKey {Εισαγάγετε πρώτα ένα κλειδί API για να φορτώσετε τη λίστα μοντέλων.}
translate G CoachModelsNeedEndpoint {Εισαγάγετε πρώτα ένα τελικό σημείο για να φορτωθεί η λίστα μοντέλων.}
translate G CoachModelsFailed {Δεν ήταν δυνατή η φόρτωση της λίστας μοντέλων από}
translate G CoachPresetLabel {Προεπιλογή:}
translate G CoachPresetSaveAs {Αποθήκευση ως...}
translate G CoachPresetUpdate {Εκσυγχρονίζω}
translate G CoachPresetDelete {Διαγράφω}
translate G CoachPresetName {Προκαθορισμένο όνομα:}
translate G CoachPresetSaveTitle {Αποθήκευση προεπιλογής}
translate G ReviewCoachNoModel {Το κείμενο προπονητή είναι ενεργό, αλλά δεν έχει ρυθμιστεί μοντέλο. Ανοίξτε τις ρυθμίσεις ανάλυσης και επιλέξτε την καρτέλα Coach για να επιλέξετε πάροχο και μοντέλο.}
translate G ReviewCoachKept {Η ανάλυση ακυρώθηκε: κρατήθηκαν %s από %s σημειώσεις προπονητή.}
translate G ReviewCoachFailed {Προπονητής πεζογραφίας: %s από %s απαντήσεις απέτυχαν. Ο %s επέστρεψε με πρόζα. Η πρώτη αποτυχία ήταν: %s}
translate G ReviewCoachDiscarded {Η ανάλυση ολοκληρώθηκε, αλλά το κείμενο προπονητή απορρίφθηκε: άνοιξε άλλη παρτίδα όσο έγραφε το μοντέλο.}
translate G ReviewCoachSummaryLabel {Περίληψη}
translate G ReviewCoachLevelLabel {Επίπεδο}
translate G ReviewCoachOpeningLabel {Ανοιγμα}
translate G ReviewCoachOpeningPhase {Φάση ανοίγματος}
translate G ReviewCoachMiddlegamePhase {Φάση μεσαίου παιχνιδιού}
translate G ReviewCoachEndgamePhase {Τελική φάση}
translate G ReviewCoachPhase {μετακινείται %d-%d - ακρίβεια W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate G ReviewReportMarker {Κριτική παιχνιδιού}
translate G ReviewReportSide {%s: %s%% ακρίβεια, ACPL %d}
translate G ReviewReportKeyMoments {Βασικές στιγμές: %s}
translate G ReviewReportPhases {Φάσεις: %s}
translate G ReviewReportPhase {Το %s μετακινεί %d-%d (%s %.1f / %s %.1f)}
translate G ReviewReportOpening {άνοιγμα}
translate G ReviewReportMiddlegame {μεσαίο παιχνίδι}
translate G ReviewReportEndgame {τελικό παιχνίδι}
translate G TimeMs {Χρόνος(ms)}


# Book window
translate G Book {Βιβλίο}
translate G OtherBookMoves {Βιβλίο αντιπάλου}
translate G OtherBookMovesTooltip {Κινήσεις για τις οποίες ο αντίπαλος διαθέτει απάντηση}
translate G Alphabetical {Αλφαβητική}
translate G BookCount {Βιβλία}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate G ObrBookMove {Κίνηση}
translate G ObrBookGames {Παιχνίδια}
translate G ObrBookFrequency {Συχνότητα}
translate G ObrBookScore {Σκορ}
translate G ObrBookWDB {W/D/B%}
translate G ObrBookElo {Έλο}
translate G ObrBookPerf {Perf}
translate G ObrBookNoStats {(χωρίς στατιστικά)}
translate G ObrBookDetail {%s  %d παιχνίδια (συχνότητα %.1f%%): +%d =%d -%d (Λευκό / Ισοπαλία / Μαύρο) βαθμολογία %.1f%%  Έλο %s  Perf %s  χρώμα %s  σημαίες 0x%02X}
translate G ObrColourRed {κόκκινος}
translate G ObrColourBlue {μπλε}
translate G ObrColourGreen {πράσινος}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate G CtgChooseSource {Επιλέξτε το βιβλίο CTG (.ctg): τα αρχεία .cto και .ctb πρέπει να βρίσκονται στον ίδιο φάκελο}
translate G CtgChooseDest {Επιλέξτε πού θα αποθηκεύσετε το βιβλίο OBR (.obr)}
translate G CtgConverting {Μετατροπή}
translate G CtgConvertDone {Το βιβλίο αποθηκεύτηκε:}

# Configure Engines dialog:
translate G EngineList {Διαμόρφωση μηχανών}
translate G EngineName {Όνομα}
translate G EngineCmd {Εντολή}
translate G EngineArgs {Παράμετροι}
translate G EngineLimits {Όρια}
translate G EngineLimitsHint {Κενό πεδίο σημαίνει χωρίς όριο.}
translate G EngineLimitsInvalid {Το βάθος πρέπει να είναι 1-500 και το χρονικό όριο 1-3600000 ms· κενό πεδίο σημαίνει χωρίς όριο.}
translate G EngineDir {Κατάλογος}
translate G EngineElo {Elo}
translate G EngineTime {Ημερομηνία}
translate G EngineNew {Νέα}
translate G EngineEdit {Επεξεργασία}
translate G EngineRequired {Τα παιδία με έντονη γραμματοσειρά είναι απαραίτητα, τα άλλα είναι προαιρετικά}
translate G EngineNameInUse {Υπάρχει ήδη μηχανή με όνομα %s. Αποθήκευση αυτής ως %s;}
translate G EngineProtocol {Πρωτόκολλο επικοινωνίας}
translate G EngineNotation {Σημείωση των κινήσεων}
translate G EngineFlipEvaluation {Αναποδογυρίστε την προοπτική αξιολόγησης}
translate G EngineShowLog {Εμφάνιση αρχείου καταγραφής επικοινωνίας}
translate G EboardGuideReplay {E-board: καθοδηγούμενη επανάληψη}
translate G EboardGuideReplayTip {Μόλις κάνετε την κίνηση τα φώτα του πίνακα, προχωρήστε στην επόμενη κίνηση του παιχνιδιού}
translate G EboardGuidePause {E-board: παύση πριν από την επόμενη κίνηση (δευτερόλεπτα)}
translate G EboardGuidePauseTip {Ώρα να σκεφτείτε αφού κάνετε μια κίνηση, πριν ανάψει ο πίνακας την επόμενη}
translate G EboardGuidePauseAnnotated {Ηλεκτρονικός πίνακας: σταματήστε τις σχολιασμένες κινήσεις}
translate G EboardGuidePauseAnnotatedTip {Όταν μια κίνηση έχει ένα σχόλιο ή ένα σημάδι σχολιασμού (!!, !, !?, ?!, ?, ??), περιμένετε για Εμπρός πριν ανάψετε την επόμενη κίνηση}
translate G EngineNetworkd {Αποδεχτείτε τις απομακρυσμένες συνδέσεις}
translate G EngineSelect {Επιλέξτε τον τρέχοντα κινητήρα}
translate G EngineAddLocal {Προσθέστε έναν τοπικό κινητήρα}
translate G EngineAddRemote {Προσθέστε έναν απομακρυσμένο κινητήρα}
translate G EngineReload {Φορτώστε ξανά τον τρέχοντα κινητήρα}
translate G EngineClone {Δημιουργήστε ένα αντίγραφο του τρέχοντος κινητήρα}
translate G EngineDuplicate {Αντιγραφή}
translate G EngineDelete {Διαγράψτε τον τρέχοντα κινητήρα}
translate G EngineOpenWindow {Ανοίξτε το παράθυρο του κινητήρα}
translate G EngineShortcut {Συντομότερος τρόπος}
translate G EngineShortcutNone {Κανένας}
translate G EngineShortcutWindow {Παράθυρο %s (%s)}
translate G EngineShortcutKeys {Πλήκτρα συντόμευσης}
translate G EngineShortcutKeysHelp {Επιλέξτε το κλειδί που εκκινεί κάθε παράθυρο κινητήρα. Πατήστε Αλλαγή... και μετά τον συνδυασμό πλήκτρων που θέλετε. Ένα κλειδί που χρησιμοποιείται ήδη από άλλη εντολή απορρίπτεται.}
translate G EngineShortcutChange {Αλλαγή...}
translate G EngineShortcutReset {Επαναφορά σε F2 και F3}
translate G EngineShortcutPress {Πατήστε το νέο συνδυασμό πλήκτρων για το παράθυρο κινητήρα %s.\nΤο Escape ακυρώνεται.}
translate G EngineShortcutInUse {Το κλειδί %s χρησιμοποιείται ήδη από άλλη εντολή. Επιλέξτε άλλο.}
translate G EngineShortcutUnsafe {Επιλέξτε ένα πλήκτρο λειτουργίας ή έναν συνδυασμό πλήκτρων που περιλαμβάνει Ctrl, Alt ή Command.}
translate G EngineShortcutReserved {Αυτό το κλειδί δεσμεύεται από το λειτουργικό σύστημα ή από την επεξεργασία κειμένου. Επιλέξτε άλλο.}

# PGN window menus:
menuText G PgnFile "Αρχείο" 0
menuText G PgnFileCopy "Αντιγραφή παρτίδας στην προσωρινή μνήμη Clipboard" 0
menuText G PgnFilePrint "Εκτύπωση σε αρχείο..." 0
menuText G PgnFileClose "Κλείσιμο παραθύρου PGN" 10
menuText G PgnOpt "Εμφάνιση" 0
menuText G PgnOptColor "Έγχρωμη εμφάνιση" 0
menuText G PgnOptShort "Μικρή (3 γραμμών) κεφαλίδα" 0
menuText G PgnOptSymbols "Συμβολικός υπομνηματισμός" 1
menuText G PgnOptIndentC "Εσοχή σχολίων" 0
menuText G PgnOptIndentV "Εσοχή βαριαντών" 7
menuText G PgnOptColumn "Είδος στήλης (μια κίνηση ανά γραμμή)" 1
menuText G PgnOptSpace "Διάστημα μετά τον αριθμό της κίνησης" 1
menuText G PgnOptStripMarks "Απομάκρυνση έγχρωμων κωδικών τετραγώνων/βελών" 1
menuText G PgnOptBoldMainLine "Χρήση έντονου κειμένου για τις κινήσεις κύριας γραμμής" 4
menuText G PgnOptCenter "Κέντρο τρέχουσας μετακίνησης" 7
menuText G PgnColor "Χρώματα" 0
menuText G PgnColorHeader "Κεφαλίδα..." 0
menuText G PgnColorAnno "Υπομνηματισμοί..." 0
menuText G PgnColorComments "Σχόλια..." 0
menuText G PgnColorVars "Βαριάντες..." 0
menuText G PgnColorBackground "Υπόβαθρο..." 0
menuText G PgnColorMain "Κύρια γραμμή..." 0
menuText G PgnColorCurrent "Υπόβαθρο τρέχουσας κίνησης..." 1
menuText G PgnHelp "Βοήθεια" 0
menuText G PgnHelpPgn "Βοήθεια για PGN" 0
menuText G PgnHelpIndex "Κατάλογος" 0
translate G PgnWindowTitle {Σημείωση - παρτίδα %u}

# Notation pane (PGN window) button tooltips:
translate G TBLookupTooltip {Αναζήτηση στο Tablebase στο Lichess}
translate G LichessEvalTooltip {Αξιολόγηση Lichess cloud για την τρέχουσα θέση}
translate G LichessUploadTooltip {Ανεβάστε το παιχνίδι στο Lichess.org}
translate G ChessComTooltip {Ανοιχτό παιχνίδι στον πίνακα ανάλυσης Chess.com}
translate G ChessDBTooltip {Ανοίξτε την τρέχουσα θέση στο ChessDB.cn}
translate G LichessOpenExTooltip {Lichess Opening Explorer για την τρέχουσα θέση}
translate G LichessMonitorTooltip {Παύση/Συνέχιση ζωντανών ενημερώσεων}

# Crosstable window menus:
menuText G CrosstabFile "Αρχείο" 0
menuText G CrosstabFileText "Εκτύπωση κειμένου σε αρχείο..." 9
menuText G CrosstabFileHtml "Εκτύπωση σε αρχείο HTML..." 9
menuText G CrosstabFileClose "Κλείσιμο του παραθύρου συγκριτικού πίνακα" 0
menuText G CrosstabEdit "Επεξεργασία" 0
menuText G CrosstabEditEvent "Διοργάνωση" 0
menuText G CrosstabEditSite "Τοποθεσία" 0
menuText G CrosstabEditDate "Ημερομηνία" 0
menuText G CrosstabOpt "Εμφάνιση" 0
menuText G CrosstabOptAll "All-play-all" 0
menuText G CrosstabOptSwiss "Ελβετικού τύπου" 0
menuText G CrosstabOptKnockout "Knockout" 0
menuText G CrosstabOptAuto "Αυτόματα" 1
menuText G CrosstabOptAges "Ηλικία σε έτη" 8
menuText G CrosstabOptNats "Εθνικότητες" 0
menuText G CrosstabOptRatings "Βαθμολογίες" 0
menuText G CrosstabOptTitles "Τίτλοι" 0
menuText G CrosstabOptBreaks "Βαθμολογίες μη δεσμευτικού συστήματος" 4
menuText G CrosstabOptDeleted "Να περιλαμβάνονται διεγραμμένες παρτίδες" 8
menuText G CrosstabOptColors "Χρώματα (Πίνακες Ελβετικού τύπου μόνον)" 0
menuText G CrosstabOptColumnNumbers "Αριθμημένες στήλες (πίνακες τύπου All-play-all μόνον)" 2
menuText G CrosstabOptGroup "Ομαδοποίηση βαθμολογιών" 0
menuText G CrosstabSort "Ταξινόμηση" 0
menuText G CrosstabSortName "Όνομα" 0
menuText G CrosstabSortRating "Βαθμολόγηση" 0
menuText G CrosstabSortScore "Επίδοση" 0
menuText G CrosstabColor "Χρώμα" 0
menuText G CrosstabColorPlain "Απλό κείμενο" 0
menuText G CrosstabColorHyper "Υπερκείμενο" 0
menuText G CrosstabHelp "Βοήθεια" 0
menuText G CrosstabHelpCross "Βοήθεια συγκριτικών πινάκων" 0
menuText G CrosstabHelpIndex "Κατάλογος βοήθειας" 0
translate G SetFilter {Καθορισμός φίλτρου}
translate G AddToFilter {Προσθήκη σε φίλτρο}
translate G Swiss {Ελβετικού τύπου}
translate G Category {Κατηγορία}

# Opening report window menus:
menuText G OprepFile "Αρχείο" 0
menuText G OprepFileText "Εκτύπωση σε αρχείο κειμένου..." 9
menuText G OprepFileHtml "Εκτύπωση σε αρχείο HTML..." 9
menuText G OprepFileOptions "Επιλογές..." 0
menuText G OprepFileClose "Κλείσιμο παραθύρου αναφορών" 0
menuText G OprepFavorites "Προτιμώμενα" 1
menuText G OprepFavoritesAdd "Προσθήκη αναφοράς..." 0
menuText G OprepFavoritesEdit "Επεξεργασία προτιμήσεων αναφορών..." 0
menuText G OprepFavoritesGenerate "Δημιουργία αναφορών..." 0
menuText G OprepHelp "Βοήθεια" 0
menuText G OprepHelpReport "Άνοιγμα της βοήθειας για αναφορές" 0
menuText G OprepHelpIndex "Κατάλογος βοήθειας" 0

# Header search:
translate G HeaderSearch {Αναζήτηση κεφαλίδας}
translate G EndSideToMove {Η πλευρά που έχει την κίνηση στο τέλος της παρτίδας}
translate G GamesWithNoECO {Παρτίδες χωρίς ECO;}
translate G GameLength {Μήκος παρτίδας}
translate G FindGamesWith {Εύρεση παρτίδων με σημαίες}
translate G StdStart {Μη πρότυπη έναρξη}
translate G Promotions {Προαγωγές}
translate G Variations {Βαριάντες}
translate G Annotations {Υπομνηματισμοί}
translate G DeleteFlag {Διαγραφή σημαιών}
translate G WhiteOpFlag {Άνγοιγμα Λευκών}
translate G BlackOpFlag {Άνοιγμα Μαύρων}
translate G MiddlegameFlag {Μέσον παρτίδας}
translate G EndgameFlag {Φινάλε}
translate G NoveltyFlag {Νεοτερισμός}
translate G PawnFlag {Πιονοδομή}
translate G TacticsFlag {Τακτική}
translate G QsideFlag {Παιχνίδι στην πλευρά της Βασίλισσας}
translate G KsideFlag {Παιχνίδι στην πλευρά του Βασιλιά}
translate G BrilliancyFlag {Ευφυές}
translate G BlunderFlag {Σφάλμα}
translate G UserFlag {Χρήστης}
translate G PgnContains {Το PGN περιέχει κείμενο}
translate G PgnTag {Ετικέτα}
translate G TagContains {περιέχει}
translate G TagValuesTip {Καταχωρίστε όλες τις τιμές αυτής της ετικέτας (για παράδειγμα, όλους τους σχολιαστές) και τον αριθμό των παιχνιδιών του καθενός}
translate G TagValuesNone {Κανένα παιχνίδι δεν έχει την ετικέτα "%s".}
translate G TagValuesTotal {%1$s ονόματα, %2$s παιχνίδια}
translate G EcoCodesTotal {%1$s κωδικοί, %2$s παιχνίδια}
translate G TagValuesWritten {Με κείμενο}
translate G TagValuesReplaceTip {Επιλέξτε ένα ή περισσότερα ονόματα στη λίστα και αντικαταστήστε τα με αυτό}
translate G TagValuesConfirm {Αλλαγή της ετικέτας "%1$s" των %2$s παιχνιδιών σε "%3$s";}
translate G Variant {Παραλαγή}
translate G Annotator {Υπομνηματιστής}
translate G Cmnts {Μόνον υπομνηματισμένες παρτίδες}

# Game list window:
translate G GlistNumber {Αριθμός}
translate G GlistWhite {Λευκά}
translate G GlistBlack {Μαύρα}
translate G GlistWElo {Elo Λευκών}
translate G GlistBElo {Elo Μαύρων}
translate G GlistEvent {Διοργάνωση}
translate G GlistSite {Τοποθεσία}
translate G GlistRound {Γύρος}
translate G GlistDate {Ημερομηνία}
translate G GlistYear {Έτος}
translate G GlistEDate {Ημερομηνία Διοργάνωσης}
translate G GlistResult {Αποτέλεσμα}
translate G GlistLength {Μήκος}
translate G GlistCountry {Χώρα}
translate G GlistECO {ECO}
translate G GlistOpening {Άνοιγμα}
translate G GlistEndMaterial {Υλικό φινάλε}
translate G GlistDeleted {Διεγραμμένα}
translate G GlistFlags {Σημαίες}
translate G GlistVars {Βαριάντες}
translate G GlistComments {Σχόλια}
translate G GlistAnnos {Υπομηματισμοί}
translate G GlistStart {Έναρξη}
translate G GlistGameNumber {Αριθμός παρτίδας}
translate G GlistAverageElo {Μέσο Elo}
translate G GlistRating {Εκτίμηση}
translate G GlistFindText {Εύρεση κειμένου}
translate G GlistMoveField {Μετακίνηση}
translate G GlistEditField {Προσαρμογή}
translate G GlistAddField {Προσθήκη}
translate G GlistDeleteField {Απομάκρυνση}
translate G GlistWidth {Πλάτος}
translate G GlistAlign {Ευθυγραμμιση}
translate G GlistAlignL {Στοίχιση: αριστερά}
translate G GlistAlignR {Στοίχιση: δεξιά}
translate G GlistAlignC {Στοίχιση: κέντρο}
translate G GlistColor {Χρώμα}
translate G GlistSep {Διαχωριστής}
translate G GlistCurrentSep {-- Τρέχον --}
translate G GlistNewSort {Νέος}
translate G GlistAddToSort {Προσθέτω}

# base sorting
translate G GsortSort {Είδος...}
translate G GsortDate {Ημερομηνία}
translate G GsortYear {Ετος}
translate G GsortEvent {Συμβάν}
translate G GsortSite {Τοποθεσία}
translate G GsortRound {Γύρω}
translate G GsortWhiteName {Λευκό Όνομα}
translate G GsortBlackName {Μαύρο όνομα}
translate G GsortECO {ECO}
translate G GsortResult {Αποτέλεσμα}
translate G GsortMoveCount {Πλήθος μετακίνησης}
translate G GsortAverageElo {Μέσο Elo}
translate G GsortCountry {Χώρα}
translate G GsortDeleted {Διαγράφηκε}
translate G GsortEventDate {Ημερομηνία εκδήλωσης}
translate G GsortWhiteElo {Λευκό Έλο}
translate G GsortBlackElo {Μαύρο Έλο}
translate G GsortComments {Σχόλια}
translate G GsortVariations {Παραλλαγές}
translate G GsortNAGs {NAGs}
translate G GsortAscending {Αύξουσα}
translate G GsortDescending {Φθίνων}
translate G GsortAdd {Προσθέτω}
translate G GsortStore {Κατάστημα}
translate G GsortLoad {Φορτίο}

# menu shown with right mouse button down on game list.
translate G GlistRemoveSelectedFromFilter {Αφαιρέστε τα επιλεγμένα παιχνίδια από το φίλτρο}
translate G GlistExportSelected {Εξαγωγή επιλεγμένων παιχνιδιών...}
translate G GlistRemoveThisGameFromFilter  {Απομάκρυνση αυτής της παρτίδας από το φίλτρο}
translate G GlistRemoveGameAndAboveFromFilter  {Απομάκρυνση παρτίδας (και όλων των από πάνω) από το φίλτρο}
translate G GlistRemoveGameAndBelowFromFilter  {Απομάκρυνση παρτίδας (και όλων των από κάτω) από το φίλτρο}
translate G GlistDeleteGame {Διαγραφή/ανάκτηση αυτής της παρτίδας} 
translate G GlistDeleteAllGames {Διαγραφή όλων των παρτίδων από το φίλτρο} 
translate G GlistUndeleteAllGames {Ανάκτηση όλων των παρτίδων από το φίλτρο}  
translate G GlistMergeGameInBase {Συνένωση παρτίδας σε άλλη βάση δεδομένων}

# Maintenance window:
translate G DatabaseName {Όνομα βάσης δεδομένων:}
translate G TypeIcon {Εικόνα τύπου:}
translate G NumOfGames {Παρτίδες:}
translate G NumDeletedGames {Διεγραμμένες παρτίδες:}
translate G NumFilterGames {Παρτίδες στο φίλτρο:}
translate G YearRange {Εύρος έτους:}
translate G RatingRange {Εύρος βαθμολόγησης:}
translate G Description {Περιγραφή}
translate G Flag {Σημαία}
translate G CustomFlags {Προσαρμοζόμενες σημαίες}
translate G DeleteCurrent {Διαγραφή τρέχουσας παρτίδας}
translate G DeleteFilter {Διαγραφή φιλτραρισμένων παρτίδων}
translate G DeleteAll {Διαγραφή όλων των παρτίδων}
translate G UndeleteCurrent {Ανάκτηση τρέχουσας παρτίδας}
translate G UndeleteFilter {Ανάκτηση φιλτραρισμένων παρτίδων}
translate G UndeleteAll {Ανάκτηση όλων των παρτίδων}
translate G DeleteTwins {Διαγραφή δίδυμων παρτίδων}
translate G MarkCurrent {Μαρκάρισμα τρέχουσας παρτίδας}
translate G MarkFilter {Μαρκάρισμα φιλτραρισμένων παρτίδων}
translate G MarkAll {Μαρκάρισμα όλων των παρτίδων}
translate G UnmarkCurrent {Ξεμαρκάρισμα τρέχουσας παρτίδας}
translate G UnmarkFilter {Ξεμαρκάρισμα φιλτραρισμένων παρτίδων}
translate G UnmarkAll {Ξεμαρκάρισμα όλων των παρτίδων}
translate G Spellchecking {Έλεγχος ορθογραφίας}
translate G Players {Παίκτες}
translate G Events {Διοργανώσεις}
translate G Sites {Τοποθεσίες}
translate G Rounds {Γύροι}
translate G DatabaseOps {Χειρισμοί βάσης δεδομένων}
translate G ReclassifyGames {Ταξινόμηση παρτίδων κατά ECO}
translate G CompactDatabase {Συμπίεση βάσης δεδομένων}
translate G SortDatabase {Ταξινόμηση βάσης δεδομένων}
translate G AddEloRatings {Προσθήκη βαθμολογίας κατά Elo}
translate G AutoloadGame {Αυτόματη φόρτωση αριθμού παρτίδας}
translate G StripTags {Απομάκρυνση ετικετών ΡGN}
translate G StripTag {Απομάκρυνση ετικετών}
translate G Cleaner {Καθαρισμός}
translate G CleanerHelp {
Ο Καθαρισμός του Scid θα εφαρμόσει στην τρέχουσα βάση δεδομένων όλες τις ενέργειες συντήρησης που επιλέξατε από την λίστα που ακολουθεί.

Οι τρέχουσες ρυθμίσεις της ταξινόμησης κατά ECO και η διαγραφή δίδυμων παρτίδων θα εφαρμοσθούν εφόσον επιλέξατε αυτές τις ενέργειες.
}
translate G CleanerConfirm {
Όταν ο Καθαρισμός ξεκινήσει, δεν μπορείτε να τον σταματήσετε!

Η διαδικασία αυτή ίσως διαρκέσει αρκετό χρόνο αν η βάση δεδομένων είναι μεγάλη, αναλόγως των ενεργειών που έχετε επιλέξει και των ρυθμίσεών τους.

Είστε βέβαιος/αιη ότι θέλετε να ξεκινήσουν οι ενέργειες συντήρησης που επιλέξατε;
}
# Twinchecker
translate G TwinCheckUndelete {to flip; "u" undeletes both)}
translate G TwinCheckprevPair {Προηγούμενο ζεύγος}
translate G TwinChecknextPair {Επόμενο ζεύγος}
translate G TwinChecker {scidCommunity: έλεγχος δίδυμων παρτίδων}
translate G TwinCheckTournament {Παρτίδες προκριματικού:}
translate G TwinCheckNoTwin {Δεν υπάρχουν δίδυμα }
translate G TwinCheckNoTwinfound {Δεν εντοπίστηκαν δίδυμα για την παρτίδα αυτή.\nΓια να δείτε τις δίδυμες παρτίδες χρησιμοποιώντας το παράθυρο αυτό, πρέπει πρώτα να χρησιμοποιήσετε την λειτουργία "Διαγραφή δίδυμων παρτίδων...". }
translate G TwinCheckTag {Κοινή χρήση ετικετών...}
translate G TwinCheckFound1 {Το Scid βρήκε $result δίδυμες παρτίδες}
translate G TwinCheckFound2 { και έθεσε γι' αυτές σημαίες διαγραφής}
translate G TwinCheckNoDelete {Σε αυτή τη βάση δεδομένων δεν υπάρχουν παρτίδες προς διαγραφή.}
translate G TwinCriteria1 {Οι ρυθμίσεις σας για την αναζήτηση δίδυμων παρτίδων πιθανόν να προκαλούν το μαρκάρισμα  μη-δίδυμων παρτίδων ως δίδυμες.}
translate G TwinCriteria2 {Αν έχετε επιλέξει "Όχι" για τις "όμοιες κινήσεις", συνιστούμε να επιλέξετε "Ναι" στις ρυθμίσεις για χρώματα, διοργανώσεις, τοποθεσίες, έτος και μήνες.\nΘέλετε να συνεχίσετε και να διαγραφούν οι δίδυμες;}
translate G TwinCriteria3 {Συνιστούμε να επιλέξετε "Ναι" τουλάχιστον για δύο ρυθμίσεις "ίδια τοποθεσία", "ίδιος γύρος" και "ίδιο έτος".\nΘέλετε να συνεχίσετε και να διαγραφούν οι δίδυμες;}
translate G TwinCriteriaConfirm {scidCommunity: Επιβεβαίωση ρυθμίσεων διδύμων}
translate G TwinChangeTag "Αλλαγή των ακόλουθων ετικετών παρτίδας:\n\n"
translate G AllocRatingDescription "Η εντολή αυτή θα χρησιμοποιήσει το τρέχον αρχείο ορθογραφικού ελέγχου για να προσθέσει βαθμολογίες Elo σε αυτή την βάση δεδομένων. Αν ο παίκτης/παίκτρια δεν έχει τρέχουσα βαθμολογία αλλά η βαθμολογία του/της την στιγμή της παρτίδας εμφανίζεται στο αρχείο ορθογραφικού ελέγχου, αυτή η βαθμολογία θα προστεθεί."
translate G RatingOverride "Να αντικατασταθούν οι υπάρχουσες μη-μηδενικές βαθμολογίες;"
translate G AddRatings "Προσθήκη βαθμολογίας στον/στην:"
translate G AddedRatings {Τ Scid πρόσθεσε $r βαθμούς Elo σε $g παρτίδες.}

#Bookmark editor
translate G NewSubmenu "Νέο υπομενού"

# Comment editor:
translate G AnnotationSymbols  {Σύμβολα υπομνηματισμούς:}
translate G NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate G Comment {Σχόλιο:}
translate G Format {Σχήμα και διάταξις βιβλίου}
translate G Bold {Τολμηρός}
translate G Italic {Πλάγια}
translate G Underline {Υπογραμμίζω}
translate G TextColor {Χρώμα κειμένου...}
translate G CommentDefaultColor {Προεπιλεγμένο χρώμα σχολίου...}
translate G CommentFont {Γραμματοσειρά...}
translate G RemoveFormatting {Κατάργηση μορφοποίησης}
translate G Family {Οικογένεια}
translate G Size {Μέγεθος}
translate G FontSizeWarning {Το μέγεθος της γραμματοσειράς πρέπει να είναι θετικός ακέραιος.}
translate G Green {Πράσινος}
translate G Blue {Μπλε}
translate G Red {Κόκκινος}
translate G Brown {Καστανός}
translate G CustomColor {Προσαρμοσμένο χρώμα...}
translate G InsertMark {Εισαγωγή σημαδιού}
translate G InsertMarkHelp {
Εισαγωγή/απομάκρυνμση σημαδιού: Επιλέξτε χρώμα, είδος, τετράγωνο.
Εισαγωγή/απομάκρυνση βέλους: Δεξί πάτημα δύο τετράγνω.
}

# Nag buttons in comment editor:
translate G GoodMove {Καλή κίνηση}
translate G PoorMove {Φτωχή κίνηση}
translate G ExcellentMove {Εξαίρετη κίνηση}
translate G Blunder {Σφάλμα}
translate G InterestingMove {Ενδιαφέρουσα κίνηση}
translate G DubiousMove {Αμφίβολη κίνηση}
translate G WhiteDecisiveAdvantage {Τα Λευκά έχουν αποφασιστικό πλεονέκτημα}
translate G BlackDecisiveAdvantage {Τα Μαύρα έχουν αποφασιστικό πλεονέκτημα}
translate G WhiteClearAdvantage {Τα Λευκά έχουν σαφές προβάδισμα}
translate G BlackClearAdvantage {Τα Μαύρα έχουν σαφές προβάδισμα}
translate G WhiteSlightAdvantage {Τα Λευκά έχουν μικρό πλεονέκτημα}
translate G BlackSlightAdvantage {Τα Μαύρα έχουν μικρό πλεονέκτημα}
translate G WhiteCrushing {Το λευκό έχει ένα πλεονέκτημα σύνθλιψης}
translate G BlackCrushing {Το μαύρο έχει ένα πλεονέκτημα σύνθλιψης}
translate G Equality {Ισότητα}
translate G Unclear {Ασαφής}
translate G Diagram {Διάγραμμα}
translate G OnlyMove {Μόνο κίνηση}
translate G ActiveEquality {Ίσες πιθανότητες, ενεργή θέση}
translate G WhiteInitiative {Ο White έχει την πρωτοβουλία}
translate G BlackInitiative {Ο μαύρος έχει την πρωτοβουλία}
translate G WhiteAttack {Ο Λευκός έχει την επίθεση}
translate G BlackAttack {Ο μαύρος έχει την επίθεση}
translate G BetterIs {Καλύτερα είναι}
translate G WorseMove {Χειρότερη κίνηση}
translate G EquivalentMove {Αντίστοιχη κίνηση}

# Board search:
translate G BoardSearch {Αναζήτηση σκακιέρας}
translate G FilterOperation {Χειρισμός για το τρέχον φίλτρο:}
translate G SearchAllOpenDatabases {Όλες οι ανοιχτές βάσεις δεδομένων}
translate G SearchAllSkipped {Η αναζήτηση σταμάτησε μετά από σφάλμα. %d ανοιχτές βάσεις δεδομένων δεν αναζητήθηκαν.}

# Choosing the databases a search runs on:
translate G SelectDatabases {Βάσεις δεδομένων}
translate G DBSelectTitle {Βάσεις δεδομένων για αναζήτηση}
translate G SelectDBPreset {Προεπιλογή:}
translate G DBColumnName {Ονομα}
translate G DBColumnStatus {Κατάσταση}
translate G DBColumnGames {Παιχνίδια}
translate G DBColumnMemory {Μνήμη}
translate G DBColumnFile {Αρχείο}
translate G DBColumnFolder {Ντοσιέ}
translate G DBStatusOpen {Άνοιγμα #%s}
translate G DBStatusClosed {Όχι ανοιχτό}
translate G DBSelectNone {Δεν έχει επιλεγεί βάση δεδομένων}
translate G DBSelectOne {%s (Βάση δεδομένων %s)}
translate G DBSelectOneClosed {%s (δεν είναι ανοιχτό)}
translate G DBSelectMany {%s βάσεις δεδομένων — %s δεν είναι ανοιχτή}
translate G DBSelectPicked {%s επιλεγμένο — %s δεν είναι ανοιχτό}
translate G DBSelectSearchMany {Ερευνητικός %s φίλτρα βάσεων δεδομένων.}
translate G DBSelectFailedOpen {%s βάσεις δεδομένων δεν ήταν δυνατό να ανοίξουν και δεν αναζητήθηκαν: %s}
translate G DBSelectSets {Απόψεις}
translate G DBSelectSetsHint {Μια προβολή δείχνει το αποτέλεσμα μιας αναζήτησης σε πολλές βάσεις δεδομένων. Ψάξτε ξανά μέσα του για να βελτιώσετε.}
translate G DBSelectSet {Θέα}
translate G DBSelectSetUse {Αναζητείστε αυτήν την προβολή}
translate G DBSelectSetClose {Κοντινή προβολή}
translate G MergedListTitle {Συγχωνευμένη λίστα παιχνιδιών}
translate G MergedViewTitle {Προβολή %s}
translate G MergedPrev {Προηγούμενη σελίδα}
translate G MergedNext {Επόμενη σελίδα}
translate G MergedStatus {%s βάσεις δεδομένων, %s παιχνίδια. εμφανίζει %s}
translate G Number {Αριθμός}
translate G MergedCopyPgn {Αντιγράψτε παιχνίδια ως PGN}
translate G MergedOneList {Μία λίστα από προεπιλογή}
translate G MergedDatabases {Βάσεις δεδομένων (%s)}
translate G MergedPagerAuto {Αυτόματη (%s σειρές)}
translate G MergedPagerAll {Όλα τα παιχνίδια}
translate G MergedPagerCustom {Προσαρμοσμένο… %s}
translate G MergedPagerCustomAsk {Έθιμο…}
translate G MergedPagerRows {Παιχνίδια ανά σελίδα:}
translate G MergedPagerPage {Σελίδα %s από %s}
translate G MergedMembersTitle {Βάσεις δεδομένων}
translate G MergedMembersAdd {Προσθήκη βάσης δεδομένων…}
translate G MergedMembersRemove {Αφαιρώ}
translate G MergedNoSet {Αυτή η προβολή δεν είναι αποτέλεσμα αναζήτησης, επομένως δεν έχει βάσεις δεδομένων για επεξεργασία.}
translate G MergedChainGone {Οι αναζητήσεις που έκαναν αυτήν την προβολή δεν είναι πλέον διαθέσιμες, επομένως μια βάση δεδομένων δεν μπορεί να φτάσει στο ίδιο αποτέλεσμα.}
translate G MergedReplay {Εφαρμογή των αναζητήσεων σε %s}
translate G MergedStaleDatabase {Μια βάση δεδομένων σε αυτήν τη λίστα έκλεισε. Αναζητήστε ξανά για να ανανεώσετε τη λίστα.}
translate G MergedFlagFailed {Δεν ήταν δυνατή η αλλαγή %s από %s παιχνίδια: %s}
translate G SearchSetName {Προβολή %s · %s}
translate G DBPresetReplace {Υπάρχει μια προεπιλογή με αυτό το όνομα — την αντικαθιστά η Αποθήκευση.}
translate G DBPresetHint {Προσυμπληρωμένο από τις επιλεγμένες βάσεις δεδομένων. επεξεργαστείτε το όνομα για να αποθηκεύσετε μια δεύτερη προεπιλογή στις ίδιες βάσεις δεδομένων.}
translate G DBPresetDelete {Διαγραφή της προεπιλογής "%s";}
translate G SearchResultGone {Η παρτίδα από την οποία προέρχεται αυτό το αποτέλεσμα δεν βρίσκεται πλέον σε αυτή τη βάση δεδομένων.}
translate G FilterAnd {AND (Περιορισμός φίλτρου)}
translate G FilterOr {OR (Προσθήκη στο φίλτρο)}
translate G FilterIgnore {IGNORE (Επαναφορά φίλτρου)}
translate G FilterInvert {Αντιστρέφω}
translate G SearchType {Ειδος αναζήτησης:}
translate G SearchBoardExact {Ακριβής θέση (όλα τα κομμάτια στα ίδια τετράγωνα)}
translate G SearchBoardPawns {Πιόνια (ίδιο υλικό, όλα τα πιόνια στα ίδια τετράγωνα)}
translate G SearchBoardFiles {Γραμμή (ίδιο υλικό, όλα τα πιόνια στις ίδιες γραμμές)}
translate G SearchBoardAny {Οπουδήποτε (ίδιο υλικό, πιόνια και κομμάτια οπουδήποτε)}
translate G SearchInRefDatabase {Αναζήτηση στην βάση αναφοράς}
translate G LookInVars {Αναζήτηση στις βαριάντες}

# Moves search:
translate G MovesSearchHint {Το SAN κινείται με τη σειρά, π.χ. e4 e5 Nf3. "?" ταιριάζει με κάθε κίνηση.}
translate G LastMoveIsMate {Η τελευταία κίνηση είναι φίλε}

# Material search:
translate G MaterialSearch {Αναζήτηση υλικού}
translate G Material {Υλικό}
translate G Patterns {Διάταξη}
translate G Zero {Μηδέν}
translate G Any {Ό,τιδήποτε}
translate G CurrentBoard {Τρέχουσα σκακιέρα}
translate G CommonEndings {Κοινά φινάλε}
translate G CommonPatterns {Κοινές διατάξεις}
translate G MaterialDiff {Διαφορά υλικού}
translate G squares {τετράγωνα}
translate G SameColor {Ιδίου χρώματος}
translate G OppColor {Αντίθετου χρώματος}
translate G Either {Οποιοδήποτε}
translate G MoveNumberRange {Εύρος αριθμού κίνησης}
translate G MatchForAtLeast {Να ταιριάζουνβ τουλάχιστον}
translate G HalfMoves {μισές κινήσεις}

# Common endings in material search:
translate G EndingPawns {Φινάλε πιονιών}
translate G EndingRookVsPawns {Πύργων εναντίον πιονιών}
translate G EndingRookPawnVsRook {Πύργος και 1 Πύργος εναντίον πύργου}
translate G EndingRookPawnsVsRook {Πύργος και πιόνι(α) εναντίον Πύργου}
translate G EndingRooks {Φινάλε Πύργου εναντίον Πύργου}
translate G EndingRooksPassedA {Φινάλε Πύργου εναντίον Πύργου με προχωρημένο α-πιόνι}
translate G EndingRooksDouble {Φινάλε διπλού Πύργου}
translate G EndingBishops {Φινάλε Αξιωματικού εναντίον Αξιωματικού}
translate G EndingBishopVsKnight {Φινάλε Αξιωματικού εναντίον Ίππου}
translate G EndingKnights {Φινάλε Ίππου εναντίον Ίππου}
translate G EndingQueens {Φινάλε Βασίλισσας εναντίον Βασίλισσας}
translate G EndingQueenPawnVsQueen {Βασίλισσα και 1 Πιόνι εναντίον Βασίλισσας}
translate G BishopPairVsKnightPair {Μέσον παρτίδας με δύο Αξιωματικούς εναντίον δυο Αξιωματικών}

# Common patterns in material search:
translate G PatternWhiteIQP {Λευκό ΑΠΒ}
translate G PatternWhiteIQPBreakE6 {Λευκό ΑΠΒ: διείσδηση d4-d5 έναντι e6}
translate G PatternWhiteIQPBreakC6 {Λευκό ΑΠΒ: διείσδησηW d4-d5 έναντι c6}
translate G PatternBlackIQP {Μαύρο ΑΠΒ}
translate G PatternWhiteBlackIQP {Λευκό ΑΠΒ εναντίον Μαύρου ΑΠΒ}
translate G PatternCoupleC3D4 {Ζεύγος Λευκών πιονιών c3+d4}
translate G PatternHangingC5D5 {Μαύρα κρεμασμένα Πιόνια στα c5 και d5}
translate G PatternMaroczy {Κέντρο Maroczy (με Πιόνια στα c4 και e4)}
translate G PatternRookSacC3 {Θυσία Πύργου στο c3}
translate G PatternKc1Kg8 {O-O-O εναντίον O-O (Kc1 εναντίον Kg8)}
translate G PatternKg1Kc8 {O-O εναντίον O-O-O (Kg1 εναντίον Kc8)}
translate G PatternLightFian {Φιανκέττο λευκού τετραγώνου (Αξιωματικός-g2 εναντίον Αξιωματικού-b7)}
translate G PatternDarkFian {Φιανκέττο μαύρου τετραγώνου (Αξιωματικός-b2 εναντίον Αξιωματικού-g7)}
translate G PatternFourFian {Τέσσερα Φιανκέττα (Αξιωματικοί στα b2,g2,b7,g7)}

# Game saving:
translate G SaveExtraTagsHint {Επιπλέον ετικέτες: (παράδειγμα μορφής: Σχολιαστής "Anand, V")}
translate G Today {Σήμερα}
translate G ClassifyGame {Ταξινόμηση παρτίδας}

# Setup position:
translate G EmptyBoard {Κενή σκακιέρα}
translate G InitialBoard {Αρχική σκακιέρα}
translate G Chess960Position: {Θέση Chess960 (0-959):}
translate G SideToMove {Πλευρά που παίζει}
translate G MoveNumber {Αριθμός κίνησης}
translate G Castling {Ροκέ}
translate G EnPassantFile {Γραμμή en passant}
translate G ClearFen {Καθαρισμός FEN}
translate G PasteFen {Επικόληση FEN}

translate G SaveAndContinue {Αποθήκευση και συνέχιση}
translate G DiscardChangesAndContinue {Ακύρωση αλλαγών \nκαι συνέχιση}
translate G GoBack {Προς τα πίσω}

# Replace move dialog:
translate G ReplaceMove {Αντικατάσταση κίνησης}
translate G AddNewVar {Προσθήκη νέας βαριάντας}
translate G NewMainLine {Νέα κύρια γραμμή}
translate G ReplaceMoveMessage {Υπάρχει ήδη μια κίνηση εδώ.

Μπορείτε να την αντικαταστήσετε ακυρώνοντας όλες τις κινήσεις μετά από αυτήν ή να προσθέσετε την κίνησή σας ως νέα βαριάντα.

(Μπορείτε να αποφύγετε την εμφάνιση αυτού του μηνύματος στο μέλλον απενεργοποιώντας την επιλογή "Ερώτηση πριν την αντικατάσταση κίνησης" από το μενού Επιλογές:Κινήσεις.)}

# Make database read-only dialog:
translate G ReadOnlyDialog {Αν δηλώσετε αυτή την βάση δεδομένεν μόνον για ανάγνωση, δεν θα επιτρέπονται οι αλλαγές.
Δεν θα μπορούν να αποθηκευθούν ή να αντικατασταθούν παρτίδες και δεν θα μπορούν να αντικατασταθούν οι σημαίες διαγραφής.
Κάθε ταξινόμηση ή αποτελέσματα ταξινομημένα κατά ΕCO, θα είναι προσωρινά.

Μπορείτε εύκολα να δηλώσετε την βάση δεδομένων και πάλι ως εγγράψιμη, κλείνοντας και ανοίγοντάς την εκ νέου.

Θέλετε στ' αλήθεια να γίνει αυτή η βάση μόνον για ανάγνωση;}

# Clear game dialog:
translate G ClearGameDialog {Η παρτίδα αυτή έχει αντικατασταθεί.

Θέλετε στ' αλήθεια να συνεχίσετε και να ακυρώσετε τις αλλαγές που κάνατε σε αυτήν;
}

# Exit dialog:
translate G ExitDialog {Θέλετε στ' αλήθεια να βγείτε από το Scid;}
translate G ExitUnsaved {Οι βάσεις δεδομένων που ακολουθούν έχουν μη αποθηκευμένες αλλαγές παρτίδων. Αν βγείτε τώρα οι αλλαγές αυτές θα χαθούν.}

# Import window:
translate G PasteCurrentGame {Επικόλληση τρέχουσας παρτίδας}
translate G ImportHelp1 {Εισάγετε ή επικολλήστε παρτίδα σε μορφη PGN στο παραπάνω πλαίσιο.}
translate G ImportHelp2 {Εδώ θα εμφανίζεται οποιοδήποτε σφάλμα κατά την εισαγωγή παρτίδας.}
translate G OverwriteExistingMoves {Αντικατάσταση υπαρχόντων κινήσεων;}

# ECO Browser:
translate G ECOAllSections {όλες οι ενότητες ECO}
translate G ECOSection {ενότητας ECO}
translate G ECOSummary {Περίληψη της}
translate G ECOFrequency {Συχνότητα υποκωδίκων για}

# Opening Report:
translate G OprepReportFor {Αναφορά για}
translate G OprepTitle {Έκθεση ανοίγματος}
translate G OprepReport {Έκθεση/αναφορά}
translate G OprepGenerated {Δημιουργήθηκε από τον/την}
translate G OprepStatsHist {Στατιστικά και Ιστορικό}
translate G OprepStats {Στατιστικά}
translate G OprepStatAll {Όλες οι παρτίδες της αναφοράς}
translate G OprepStatBoth {Βαθμολογήθηκαν}
translate G OprepStatSince {Από}
translate G OprepOldest {Παλαιότερες παρτίδες}
translate G OprepNewest {Νεότερες παρτίδες}
translate G OprepPopular {Τρέχουσα δημοτικότητα}
translate G OprepFreqAll {Συχνότητα σε όλα τα χρόνια:   }
translate G OprepFreq1   {Από το έτος  1 έως σήμερα: }
translate G OprepFreq5   {Από το έτος  5 έως σήμερα: }
translate G OprepFreq10  {Από το έτος 10 έως σήμερα: }
translate G OprepEvery {μια φορά κάθε %u παρτίδες}
translate G OprepUp {%u%s έτη και άνω}
translate G OprepDown {%u%s έτη και κάτω}
translate G OprepSame {χωρίς αλλαγή σε όλα τα έτη}
translate G OprepMostFrequent {Πιο συχνοί παίκτες}
translate G OprepMostFrequentOpponents {Πιο συχνοί αντίπαλοι}
translate G OprepRatingsPerf {Βαθμολογήσεις και επιδόσεις}
translate G OprepAvgPerf {Μέσες βαθμολογήσεις και επιδόσεις}
translate G OprepWRating {Βαθμολόγηση Λευκών}
translate G OprepBRating {Βαθμολόγηση Μαύρων}
translate G OprepWPerf {Επίδοση Λευκών}
translate G OprepBPerf {Επίδοση Μαύρων}
translate G OprepHighRating {Παρτίδες με υψηλότερη μέση βαθμολόγηση}
translate G OprepTrends {Τάσεις αποτελεσμάτων}
translate G OprepResults {Μήκη και συχνότητες αποτελεσμάτων}
translate G OprepLength {Μήκος παρτίδας}
translate G OprepFrequency {Συχνότητα}
translate G OprepWWins {Τα Λευκά κερδίζουν: }
translate G OprepBWins {Τα Μαύρα κερδίζουν: }
translate G OprepDraws {Ισοπαλίες:      }
translate G OprepWholeDB {ολόκληρη η βάση δεδομένων}
translate G OprepShortest {Οι συντομότερες νίκες}
translate G OprepMovesThemes {Κινήσεις και Θέματα}
translate G OprepMoveOrders {Σειρές κινήσεων που καταλήγουν στην θέση}
translate G OprepMoveOrdersOne \
  {Υπάρχει μόνο μια σειρά κινήσεων που καταλήγει στην θέση αυτή:}
translate G OprepMoveOrdersAll \
  {Υπάρχουν %u σειρές κινήσεων που καταλήγουν στην θέση αυτή:}
translate G OprepMoveOrdersMany \
  {Υπάρχουν %u σειρές κινήσεων που καταλήγουν στην θέση αυτή. Οι πρώτες %u είναι:}
translate G OprepMovesFrom {Κινήσεις από την θέση}
translate G OprepMostFrequentEcoCodes {Συχνότεροι κωδικοί ECO}
translate G OprepThemes {Θέματα θέσης}
translate G OprepThemeDescription {Συχνότητα θεμάτων κατά τις πρώτες %u κινήσεις κάθε παρτίδας}
translate G OprepThemeSameCastling {Ομόπλευρα ροκέ}
translate G OprepThemeOppCastling {Αντίθετα ροκέ}
translate G OprepThemeNoCastling {Και οι δυο Βασιλιάδες χωρίς ροκέ}
translate G OprepThemeKPawnStorm {Επίθεση πιονιών Βασιλιά}
translate G OprepThemeQueenswap {Ανταλλαγή Βασιλισσών}
translate G OprepThemeWIQP {Λευκό απομονωμένο πιόνι Βασίλισσας}
translate G OprepThemeBIQP {Μαύρο απομονωμένο πιόνι Βασίλισσας}
translate G OprepThemeWP567 {Λευκό πιόνι στην 5/6/7η σειρά}
translate G OprepThemeBP234 {Μαύρο πιόνι στην 2/3/4η σειρά}
translate G OprepThemeOpenCDE {Ανοικτή Open c/d/e στήλη}
translate G OprepTheme1BishopPair {Μόνον η μια πλευρά διαθέτει ζεύγος Αξιωματικών}
translate G OprepEndgames {Φινάλε}
translate G OprepReportGames {Αναφορά παρτίδων}
translate G OprepAllGames    {Όλες οι παρτίδες}
translate G OprepEndClass {Υλικό στο τέλος κάθε παρτίδας}
translate G OprepTheoryTable {Πίνακας ανοιγμάτων}
translate G OprepTableComment {Δημιουργήθηκε από τις %u με την υψηλότερη βαθμολογία.}
translate G OprepExtraMoves {Επιπλέον κινήσεις στις σημειώσεις του πίνακα ανοιγμάτων}
translate G OprepMaxGames {Μέγιστος αριθμός παρτίδων στον πίνακα ανοιγμάτων}
translate G OprepMergeMoves {Μετακίνηση ορίου για συγχωνευμένα παιχνίδια}
translate G OprepMergeUnique {Συγχωνεύστε μόνο μοναδικά παιχνίδια}
translate G OprepViewHTML {Εμφάνιση HTML}

# Player Report:
translate G PReportTitle {Έκθεση παίκτη}
translate G PReportColorWhite {με τα Λευκά κομμάτια}
translate G PReportColorBlack {με τα Μαύρα κομμάτια}
translate G PReportMoves {μετά από %s}
translate G PReportOpenings {Ανοίγματα}
translate G PReportClipbase {Διαγραφή της προσωρινής μνήμης clipbase και αντιγραφή σε αυτήν των παρτίδων που ταιριάζουν}

# Piece Tracker window:
translate G TrackerSelectSingle {Το αριστερό πλήκτρο του ποντικιού επιλέγει το κομμάτι αυτό.}
translate G TrackerSelectPair {Το αριστερό πλήκτρο του ποντικιού επιλέγει το κομμάτι αυτό, το δεξιό πλήκτρο επιλέγει το ταίρι του.}
translate G TrackerSelectPawn {Το αριστερό πλήκτρο επιλέγει το πιόνι αυτό, το δεξιό πλήκτρο επιλέγει και τα 8 πιόνια.}
translate G TrackerStat {Στατιστικά}
translate G TrackerGames {% παρτίδες με κίνηση στο τετράγωνο}
translate G TrackerTime {% χρόνο σε κάθε τετράγωνο}
translate G TrackerMoves {Κινήσεις}
translate G TrackerMovesStart {Εισάγετε τον αριθμό της κίνησης από την οποία θα ξεκινήσει η ανίχνευση.}
translate G TrackerMovesStop {Εισάγετε τον αριθμό της κίνησης στην οποία θα σταματήσει η ανίχνευση.}

# Game selection dialogs:
translate G SelectAllGames {Όλες οι παρτίδες της βάσης δεδομένων}
translate G SelectFilterGames {Μόνο παρτίδες στο φίλτρο}
translate G SelectTournamentGames {Μόνο παρτίδες του προκριματικού}
translate G SelectOlderGames {Μόνο παλαιότερες παρτίδες}

# Delete Twins window:
translate G TwinsNote {Για να είναι δίδυμες, δυο παρτίδες πρέπει να έχουν τουλάχιστον τους ίδιους παίκτες και τα κριτήρια που θα ορίσετε πιο κάτω. Όταν εντοπίζεται κάποιο ζεύγος δίδυμων, η μικρότερης διάρκειας παρτίδα διαγράφεται. Συμβουλή: πρέπει να ελέγχετε την ορθογραφία της βάσης δεδομένων πριν διαγράψετε δίδυμες παρτίδες, διότι βελτιώνει τον εντοπισμό τους.}
translate G TwinsCriteria {Κριτήρια: Οι δίδυμες παρτίδες πρέπει να διαθέτουν...}
translate G TwinsWhich {Εξέταση ποιάς παρτίδας}
translate G TwinsColors {Με παίκτη ιδίου χρώματος;}
translate G TwinsEvent {Με ίδια διοργάνωση;}
translate G TwinsSite {Με ίδια τοποθεσία;}
translate G TwinsRound {Με ίδιο γύρο;}
translate G TwinsYear {Με ίδιο έτος;}
translate G TwinsMonth {Με ίδιο μήνα;}
translate G TwinsDay {Με ίδια ημέρα;}
translate G TwinsResult {Με ίδιο αποτέλεσμα;}
translate G TwinsECO {Με ίδιο κωδικό ECO;}
translate G TwinsMoves {Με ίδιες κινήσεις}
translate G TwinsPlayers {Σύγκριση ονομάτων παικτών:}
translate G TwinsPlayersExact {Ταιριάζουν ακριβώς}
translate G TwinsPlayersPrefix {Μόνο τα 4 πρώτα γράμματα}
translate G TwinsWhen {Όταν διαγράφονται δίδυμες παρτίδες}
translate G TwinsSkipShort {Να αγνοούνται όλες οι παρτίδες με μήκος μικρότερο των 5 κινήσεων;}
translate G TwinsUndelete {Πρώτα να διαγραφούν όλες οι παρτίδες;}
translate G TwinsSetFilter {Να μπουν φίλτρα σε όλες τις διαγραμμένες δίδυμες παρτίδες;}
translate G TwinsComments {Πάντοτε διατήρηση των παρτίδων με σχόλια;}
translate G TwinsVars {Πάντοτε διατήρηση των παρτίδων με βαριάντες;}
translate G TwinsDeleteWhich {Διαγραφή της παρτίδας:}
translate G TwinsDeleteShorter {Συντομότερη παρτίδα}
translate G TwinsDeleteOlder {Ο μικρότερος αριθμός παρτίδας}
translate G TwinsDeleteNewer {Ο μεγαλύτερος αριθμός παρτίδας}
translate G TwinsDelete {Διαγραφή παρτίδας}

# Name editor window:
translate G NameEditType {Τύπος του προς επεξεργασία ονόματος}
translate G NameEditSelect {Παρτίδες για επεξεργασία}
translate G NameEditReplace {Αντικατάσταση}
translate G NameEditWith {με}
translate G NameEditMatches {Ταιριάσματα: Για επιλογή, πατήστε Ctrl+1 έως Ctrl+9}
translate G NameEditWildcard {Μπαλαντέρ για ονόματα: * = οποιοιδήποτε χαρακτήρες (1* = αρχίζει με 1, *Whelan = τελειώνει με Whelan)}

# Check games window:
translate G CheckGames {Έλεγχος παρτίδων}
translate G CheckGamesWhich {Έλεγχος παρτίδων}
translate G CheckAll {Όλες οι παρτίδες}
translate G CheckSelectFilterGames {Μόνον οι παρτίδες του φίλτρου}

# Classify window:
translate G Classify {Ταξινόμηση}
translate G ClassifyWhich {Ταξινόμηση κατά ECO των εξής παρτίδων}
translate G ClassifyAll {Όλες οι παρτίδες (αντικατάσταση των παλαιών κωδίκων κατά ECO)}
translate G ClassifyYear {Όλες οι παρτίδες που παίχτηκαν την προηγούμενη χρονιά}
translate G ClassifyMonth {Όλες οι παρτίδες που παίχτηκαν τον προηγούμενο μήνα}
translate G ClassifyNew {Μόνον παρτίδες χωρίς ακόμη κώδικα ECO}
translate G ClassifyCodes {Κωδικοί ECO προς χρήση}
translate G ClassifyBasic {Μόνον βασικοί κωδικοί ("B12", ...)}
translate G ClassifyExtended {Επεκτάσεις Scid ("B12j", ...)}
translate G ClassifyResult {Ολοκληρώθηκε η ταξινόμηση ECO: Ενημερώθηκε το παιχνίδι(α) $result.}

# Compaction:
translate G NameFile {Αρχείο ονομάτων}
translate G GameFile {Αρχείο παρτίδων}
translate G Names {Ονόματα}
translate G Unused {Μη χρησιμοποιημένα}
translate G SizeKb {Μέγεθος (kb)}
translate G CurrentState {Τρέχουσα κατάσταση}
translate G AfterCompaction {Μετά την συμπίεση}
translate G CompactNames {Συμπιεσμένο αρχείο ονομάτων}
translate G CompactGames {Συμπιεσμένο αρχείο παρτίδων}
translate G NoUnusedNames "Δεν υπάρχουν ονόματα που δεν χρησιμοποιούνται, γι' αυτό το αρχείο ονομάτων είναι πλήρως συμπιεσμένο."
translate G NoUnusedGames "Το αρχείο παρτίδων είναι ήδη πλήρως συμπιεσμένο."
translate G GameFileCompacted {Το αρχείο παρτίδων για την βάση δεδομένων συμπιέστηκε.}

# Sorting:
translate G SortCriteria {Κριτήρια}
translate G AddCriteria {Προσθήκη κριτηρίων}
translate G CommonSorts {Κοινές ταξινομήσεις}
translate G Sort {Ταξινόμηση}

# Exporting:
translate G AddToExistingFile {Να προστεθούν οι παρτίδες σε υπάρχον αρχείο;}
translate G ExportComments {Να εξαχθούν τα σχόλια;}
translate G ExportVariations {Να εξαχθούν οι βαριάντες}
translate G IndentComments {Να έχουν εσοχές τα σχόλια;}
translate G IndentVariations {Να έχουν εσοχές οι βαριάντες;}
translate G ExportColumnStyle {Είδος στήλης (μια κίνηση ανά γραμμή);}
translate G ExportSymbolStyle {Είδος συμβολικού υπομνηματισμού:}
translate G ExportStripMarks {Να απομακρυνθούν τα σημάδια τετραγώνου/βέλους από τα σχόλια;}
translate G OptionsExportEol {Καταλήξεις γραμμών:}
translate G OptionsExportEolNative {Ντόπιος}
translate G OptionsPGNExport {Εξαγωγή PGN}
translate G OptionsTagOrderIntro {Σειρά των υπόλοιπων ετικετών PGN κατά τη σύνταξη ενός παιχνιδιού. Το Seven Tag Roster γράφεται πάντα πρώτο, σύμφωνα με το πρότυπο PGN.}
translate G OptionsTagOrderStr {Κατάλογος επτά ετικετών (διορθώθηκε): Εκδήλωση, Ιστότοπος, Ημερομηνία, Στρογγυλό, Λευκό, Μαύρο, Αποτέλεσμα}
translate G OptionsTagOrderWhite {Λευκή βαθμολογία}
translate G OptionsTagOrderBlack {Μαύρη βαθμολογία}
translate G OptionsTagOrderOthers {Άλλες ετικέτες}
translate G OptionsTagOrderSort {Ταξινόμηση άλλων ετικετών αλφαβητικά (αλλιώς αρχική σειρά)}
translate G Up {Επάνω}
translate G Down {Κάτω}

# Goto game/move dialogs:
translate G LoadGameNumber {Εισάγετε τον αριθμό παρτίδας για φόρτωση:}
translate G GotoMoveNumber {Μετάβαση στην κίνηση αριθμός:}

# Copy games dialog:
translate G CopyAllGames {Αντιγράψτε όλα τα παιχνίδια σε}
translate G CopyGames {Αντιγραφή παρτίδων}
translate G CopyConfirm {
 Θέλετε πράγματι να αντιγράψετε τις
 [::utils::thousands $nGamesToCopy] φιλτραρισμένες παρτίδες
 της βάσης δεδομένων "$fromName"
 στην βάση δεδομένων "$targetName";
}
translate G CopyErr {Αδύνατη η αντιγραφή των παρτίδων}
translate G CopyErrSource {η αρχική βάση δεδομένων}
translate G CopyErrTarget {η τελική βάση δεδομένων}
translate G CopyErrNoGames {δεν διαθέτει παρτίδες στο φίλτρο της}
translate G CopyErrReadOnly {είναι μόνον για ανάγνωση}
translate G CopyErrNotOpen {δεν είναι ανοικτή}

# Colors:
translate G LightSquares {Λευκά τετράγωνα}
translate G DarkSquares {Μαύρα τετράγωνα}
translate G PickColorFromScreen {Επιλέξτε χρώμα από την οθόνη}
translate G SaveCurrentColors {Αποθηκεύστε τα τρέχοντα χρώματα}
translate G SaveCurrentColorsHint {Προσθέστε τα τρέχοντα χρώματα του πίνακα στη λίστα προεπιλογών}
translate G RemoveSavedColor {Καταργήστε αυτήν την αποθηκευμένη προεπιλογή χρωμάτων}
translate G ColorPresetExists {Αυτά τα χρώματα έχουν ήδη αποθηκευτεί ως προκαθορισμένα %d}
translate G SelectedSquares {Επιλεγμένα τετράγωνα}
translate G SuggestedSquares {Τετράγωνα που προτείνονται για την κίνηση}
translate G WhitePieces {Λευκά κομμάτια}
translate G BlackPieces {Μαύρα κομμάτια}
translate G WhiteBorder {Λευκό περίγραμμα}
translate G BlackBorder {Μαύρο περίγραμμα}

# Novelty window:
translate G FindNovelty {Εύρεση νεοτερισμού}
translate G Novelty {Νεοτερισμός}
translate G NoveltyInterrupt {Η αναζήτηση νεοτερισμού διακόπηκε}
translate G NoveltyNone {Δεν βρέθηκε νεοτερισμός για αυτή την παρτίδα}
translate G NoveltyHelp {
Το Scid θα βρει την πρώτη κίνηση της τρέχουσας παρτίδας η οποία καταλήγει σε θέση που δεν υπάρχει στην επιλεχθείσα βάση δεδομένων ή στο βιβλίο ECO των ανοιγμάτων.
}

# Sounds configuration:
translate G SoundsFolder {Κατάλογος αρχείων ήχου}
translate G SoundsFolderHelp {Ο κατάλογος πρέπει να περιέχει τα αρχεία King.wav, a.wav, 1.wav, κλπ.}
translate G SoundsTheme {Θέμα ήχου}
translate G SoundsThemeDefault {Προεπιλογή (Scid)}
translate G SoundsThemeHelp {Οι ήχοι κίνησης/συμβάντος προέρχονται από το επιλεγμένο θέμα. Για να προσθέσετε ένα προσαρμοσμένο θέμα, αντιγράψτε έναν φάκελο με τους δικούς σας ήχους στον κατάλογο θεμάτων.}
translate G SoundsAnnounceOptions {Επιλογές αναγγελίας κίνησης}
translate G SoundsAnnounceNew {Αναγγελία των νέων κινήσεων καθώς εκτελούνται}
translate G SoundsMoveSoundOnly {Μετακίνηση μόνο ήχου (απενεργοποίηση ανακοινώσεων)}
translate G SoundsAnnounceForward {Αναγγελία όταν πρόκειται για μια κίνηση προς τα εμπρός}
translate G SoundsAnnounceBack {Αναγγελία όταν πρόκειται για αναδρομή ή για κίνηση προς τα πίσω}
translate G SoundsAnnotationCues {Ηχητικά στοιχεία για σχολιασμούς (!!, !, !?, ?!, ?, ??) και σχόλια όταν προχωράτε μπροστά}
translate G SoundsSoundDisabled {Η Scid δεν μπόρεσε να βρει το πακέτο ήχου Snack κατά την εκκίνηση.\nΟ ήχος είναι απενεργοποιημένος.}

# Upgrading databases:
translate G Upgrading {Ενημέρωση}
translate G ConfirmOpenNew {
Αυτή η βάση δεδομένων είναι παλαιάς μορφής (Scid 3) την οποία δεν μπορεί να ανοίξει το Scid 4, αλλά έχει ήδη δημιουργηθεί μια έκδοσή της νέας μορφής (Scid 4).

Θέλετε να ανοίξετε την βάση δεδομένων νέας μορφής;
}
translate G ConfirmUpgrade {
Αυτή η βάση δεδομένων είναι παλαιάς μορφής (Scid 3). Πρέπει να δημιουργηθεί μια βάση νέας μορφής για το Scid 4.

Η ανανέωση θα δημιουργήσει μια νέα έκδοση της βάσης δεδομένων και κατόπιν θα διαγράψει τα αρχικά αρχεία.

Αυτό ίσως διαρκέσει λίγο χρόνο, αλλά θα χρειαστεί να το κάνετε μόνο μια φορά. Μπορείτε να ακυρώσετε την διαδικασία αν διαρκεί πάρα πολύ.

Θέλετε να ενημερώσετε αυτή την βάση δεδομένων τώρα;
}

# Recent files options:
translate G RecentFilesMenu {Πλήθος των πρόσφατων αρχείων του μενού Αρχείο}
translate G RecentFilesExtra {Πλήθος των πρόσφατων αρχείων του επιπλέον υπομενού}

# My Player Names options:
translate G MyPlayerNamesDescription {Δημιουργήστε παρακάτω μια λίστα των ονομάτων των προτιμόμενων παικτών, ένα για κάθε γραμμή. Τα συμβολα μπαλαντέρ (π.χ. "?" για κάνε έναν μοναδικό χαρακτήρα, "*" για οποιαδήποτε ακολουθία χαρακτήρων) επιτρέπονται.
Κάθε φορά που θα φορτώνεται μια παρτίδα με παίκτη που υπάρχειστην λίστα, αν είναι απαραίτητο η σκακιέρα του κυρίως παραθύρου θα περιστρέφεται ώστε η παρτίδα να προβάλεται από την μεριά αυτού του παίκτη.
}

# Computer Tournament:
translate G configComp {Διαμόρφωση Τουρνουά}
translate G Tournament {Τουρνουά}
translate G Available {Διαθέσιμος}
translate G Selected {Επιλεγμένο}
translate G RoundRobin {Round Robin}
translate G Gauntlet {Γάντι}
translate G CompGameNext {Επόμενο παιχνίδι:}
translate G TimeperGame {Χρόνος ανά\nΠαιχνίδι}
translate G TimeperMove {Χρόνος ανά\nΜετακίνηση}
translate G compStoreTime {Ώρα καταστήματος:}
translate G Clock {Ρολόι}
translate G compConcurrent {Ταυτόχρονα παιχνίδια:}
translate G compShowBoards {Εμφάνιση πινάκων}
translate G compCarousel {Σύστημα καρουζέλ}
translate G compSaveEval {Αποθήκευση αξιολόγησης}
translate G compCanceledGames {Παιχνίδια που ακυρώθηκαν ή έληξαν:}
translate G Replay {Ξαναπαίζω}
translate G compStart {Αρχή}
translate G compSave {Αποθήκευση μετά από κάθε παιχνίδι}
translate G compStop {Διακοπή μετά το τέλος της πράξης. παιχνίδι}
translate G compRunning {Τουρνουά σε εξέλιξη}
translate G Restart {Επανεκκίνηση}
translate G compFinished {Το τουρνουά ολοκληρώθηκε}
translate G compStopped {Το τουρνουά σταμάτησε}
translate G compForceDraw {Force Draw}
translate G compForceResign {Αναγκαστική παραίτηση}
translate G compAfterMove {Μετά τη μετακίνηση:}
translate G compNumMoves {Αριθμός κινήσεων:}
translate G compScoreLess {Βαθμολογία <:}
translate G compScoreGreater {Βαθμολογία >:}
translate G compRepeatReverse {Επαναλάβετε αντίστροφα}

#Coach
translate G showblunderexists {εμφάνιση ότι το σφάλμα υπάρχει}
translate G showblundervalue {εμφάνιση της αξίας του σφάλματος}
translate G showscore {εμφάνιση σκορ}
translate G coachgame {διδασκαλία παρτίδας}
translate G white {λευκά}
translate G black {μαύρα}
translate G both {και τα δυο}
translate G configurePlayEngine {Παίξτε εναντίον του κινητήρα}
translate G UseChessClock {Χρησιμοποιήστε το ρολόι σκακιού}
translate G Play {Παιχνίδι}
translate G Noblunder {Χωρίς σφάλματα}
translate G blunder {σφάλμα}
translate G Noinfo {-- Καμια πληροφορία --}
translate G moveblunderthreshold {η κίνηση είναι σφάλμα αν η απώλεια είναι μεγαλύτερη από}
translate G limitanalysis {περιορισμός του χρόνου ανάλυσης της μηχανής}
translate G seconds {δευτερόλεπτα}
translate G Abort {Ματαίωση}
translate G Resume {Επανάληψη}
translate G OutOfOpening {Εκτός ανοίγματος}
translate G NotFollowedLine {Δεν ακολοθήσατε την γραμμή}
translate G DoYouWantContinue {Θέλετε να συνεχίσετε;}
translate G CoachIsWatching {Ο προπονητής παρακολουθεί}
translate G Ponder {Μόνιμη σκέψη}
translate G LimitELO {Περιορισμός της δύναμης ELO}
translate G DubiousMovePlayedTakeBack {Η κίνηση που παίχτηκε είναι αμφίβολη, θέλετε να την αναιρέσετε;}
translate G WeakMovePlayedTakeBack {Η κίνηση που παίχτηκε είναι αδύναμη, θέλετε να την αναιρέσετε;}
translate G BadMovePlayedTakeBack {Η κίνηση που παίχτηκε είναι κακή, θέλετε να την αναιρέσετε;}
translate G Iresign {Παραιτούμαι}
translate G ResultSaved {Το αποτέλεσμα αποθηκεύτηκε}
translate G yourmoveisnotgood {η κίνησή σας δεν είναι καλή}
translate G EndOfVar {Τέλος βαριάντας}
translate G Openingtrainer {Προπόνηση ανοιγμάτων}
translate G DisplayCM {Εμφάνιση υποψήφιων κινήσεων}
translate G DisplayCMValue {Εμφάνιση των αξιών των υποψήφιων κινήσεων}
translate G DisplayOpeningStats {Εμφάνιση στατιστικών}
translate G ShowReport {Εμφάνιση έκθεσης}
translate G NumberOfGoodMovesPlayed {οι καλές κινήσεις που παίχτηκαν}
translate G NumberOfDubiousMovesPlayed {οι αμφίβολες κινήσεις που παίχτηκαν}
translate G NumberOfMovesPlayedNotInRepertoire {οι κινήσεις που παίχτηκαν δεν υπάρχουν στο ρεπερτόριο}
translate G NumberOfTimesPositionEncountered {φορές εμφάνισης της θέσης}
translate G PlayerBestMove  {Να επιτρέπονται μόνον οι καλύτερες κινήσεις}
translate G OpponentBestMove {Ο αντίπαλος παίζει τις καλύτερες κινήσεις}
translate G OnlyFlaggedLines {Μόνον γραμμές με σημαίες}
translate G resetStats {Μηδενισμός στατιστικών}
translate G Repertoiretrainingconfiguration {Προσαρμογή προπόνησης ρεπερτορίου}
translate G Loadingrepertoire {Φόρτωση ρεπερτορίου}
translate G Movesloaded {Κινήσεις που φορτώθηκαν}
translate G Repertoirenotfound {Το ρεπερτόριο δεν βρέθηκε}
translate G Openfirstrepertoirewithtype {Πρώτα άνοιγμα μιας βάσης δεδομένων ρεπερτορίου με την εικόνα ή/και τον τύπο τοποθετημένη στην δεξιά πλευρά}
translate G Movenotinrepertoire {Η κίνηση δεν υπάρχει στο ρεπερτόριο}
translate G PositionsInRepertoire {Θέσεις στο ρεπερτόριο}
translate G PositionsNotPlayed {Θέσεις που δεν παίχτηκαν}
translate G PositionsPlayed {Θέσεις που παίχτηκαν}
translate G Success {Επιτυχία}
translate G DubiousMoves {Αμφίβολες κινήσεις}
translate G OutOfRepertoire {Εκτός ρεπερτορίου}
translate G ConfigureTactics {Προσαρμογή τακτικής}
translate G ResetScores {Μηδενισμός σκορ}
translate G LoadingBase {Φόρτωση βάσης}
translate G Tactics {Τακτική}
translate G ShowSolution {Εμφάνιση λύσης}
translate G NextExercise {Επόμενη άσκηση}
translate G PrevExercise {Προηγούμενη άσκηση}
translate G StopTraining {Διακοπή προπόνησης}
translate G Next {Επόμενο}
translate G ResettingScore {Μηδενισμός σκορ}
translate G LoadingGame {Φόρτωση παρτίδας}
translate G MateFound {Βρέθηκε ματ}
translate G BestSolutionNotFound {Δεν βρέθηκε βέλτιστη λύση !}
translate G MateNotFound {Δεν βρέθηκε ματ}
translate G ShorterMateExists {Υπάρχει συντομότερο ματ}
translate G ScorePlayed {Score played}
translate G Expected {αναμενόμενη}
translate G ChooseTrainingBase {Επιλογή προπονητικής βάσης δεδομένων}
translate G Thinking {Ανάλυση}
translate G AnalyzeDone {Η ανάλυση ολοκληρώθηκε}
translate G WinWonGame {Κερδισμένη παρτίδα}
translate G TacticsEngineStartFail {Δεν ήταν δυνατή η εκκίνηση του κινητήρα τακτικής: %s}
translate G TacticsEngineGone {Ο κινητήρας τακτικής σταμάτησε: %s}
translate G TacticsNoAssessment {Η μηχανή δεν επέστρεψε αξιολόγηση για αυτή τη θέση}
translate G Lines {Γραμμές}
translate G ConfigureUCIengine {Προσαρμογή μηχανής UCI}
translate G SpecificOpening {Συγκεκριμένο άνοιγμα}
translate G StartNewGame {Έναρξη νέας παρτίδας}
translate G Opening {Άνοιγμα}
translate G StartFromCurrentPosition {Εκκίνηση από την τρέχουσα θέση}
translate G ShowDigitalClock {Show digital clock}
translate G ClockFromGame {Start from the time recorded in the game}
translate G ClocksContinued {Clocks continued from the game}
translate G ClocksRestarted {Clocks restarted}
translate G FixedDepth {Σταθερού βάθους}
translate G Nodes {Κόμβοι}
translate G Depth {Βάθος}
translate G Time {Χρόνος} 
translate G SecondsPerMove {Δευτερόλεπτα ανά κίνηση}
translate G Engine {Μηχανή}
translate G TimeMode {Λειτουργία χρόνου}
translate G TimeBonus {Χρόνος + δώρο}
translate G TimeMin {min}
translate G TimeSec {sec}
translate G AllExercisesDone {Ολοκληρώθηκαν όλες οι ασκήσεις}
translate G FindOpeningErrors {Εύρεση σφαλμάτων ανοιγμάτων}
translate G MarkTacticalExercises {Σημάδεμα ασκήσεων τακτικής}
translate G UseBook {Χρήση του βιβλίου}
translate G MultiPV {Πολλαπλές βαριάντες}
translate G Hash {Μνήμη κατατεμαχισμού (hash)}
translate G OwnBook {Χρήση του βιβλίου της μηχανής}
translate G BookFile {Βιβλίο ανοιγμάτων}
translate G AddScoreToShortAnnotations {Προσθήκη σκορ στους υπομνηματισμούς}
translate G AddScoreToAllMoves {Προσθέστε σκορ σε όλες τις κινήσεις}
translate G Export {Εξαγωγή}
translate G BookPartiallyLoaded {Το βιβλίο φορτώθηκε μερικώς}
# Opening names used in tacgame.tcl
translate G Reti {Reti}
translate G English {Αγγλική}
translate G d4Nf6Miscellaneous {1.d4 Nf6 Διάφορες άλλες}
translate G Trompowsky {Trompowsky}
translate G Budapest {Βουδαπέστης}
translate G OldIndian {Παλαιά Ινδική}
translate G BenkoGambit {Γκαμπί Benko}
translate G ModernBenoni {Σύγχρονη Benoni}
translate G DutchDefence {Ολλανδική άμυνα}
translate G Scandinavian {Σκανδιναβική}
translate G AlekhineDefence {Άμυνα Αλιέχιν}
translate G Pirc {Pirc}
translate G CaroKann {Caro-Kann}
translate G CaroKannAdvance {Caro-Kann Advance}
translate G Sicilian {Σικελική}
translate G SicilianAlapin {Σικελική Αλάπιν}
translate G SicilianClosed {Σικελική Κλειστή}
translate G SicilianRauzer {Σικελική Rauzer}
translate G SicilianDragon {Σικελικός Δράκος}
translate G SicilianScheveningen {Σικελική Σεβενίγκεν}
translate G SicilianNajdorf {Sicilian Νάιντορφ}
translate G OpenGame {Ανοικτή παρτίδα}
translate G Vienna {Βιέννη}
translate G KingsGambit {Γκαμπί του Βασιλιά}
translate G RussianGame {Ρωσική παρτίδα}
translate G ItalianTwoKnights {Ιταλική/Δυο Ίππων}
translate G Spanish {Ισπανική}
translate G SpanishExchange {Ισπανική Ανταλλαγής}
translate G SpanishOpen {Ισπανικό άνοιγμα}
translate G SpanishClosed {Ισπανική Κλειστή}
translate G FrenchDefence {Γαλλική Άμυνα}
translate G FrenchAdvance {Γαλλική Advance}
translate G FrenchTarrasch {Γαλλική Τάρρας}
translate G FrenchWinawer {Γαλλική Γουίναγουερ}
translate G FrenchExchange {Γαλλική Ανταλλαγής}
translate G QueensPawn {Πιόνι Βασίλισσας}
translate G Slav {Σλαβική}
translate G QGA {Γκαμπί της Βασίλισσας Αποδεκτό (QGA)}
translate G QGD {Γκαμπί της Βασίλισσας μη Αποδεκτό (QGD)}
translate G QGDExchange {Γκαμπί της Βασίλισσας μη Αποδεκτό Ανταλλαγής}
translate G SemiSlav {Ημι-Σλαβική}
translate G QGDwithBg5 {Γκαμπί της Βασίλισσας μη Αποδεκτό με Bg5}
translate G QGDOrthodox {Ορθόδοξο Γκαμπί της Βασίλισσας μη Αποδεκτό}
translate G Grunfeld {Γρκύνφελντ}
translate G GrunfeldExchange {Γκρύνφελντ Ανταλλαγής}
translate G GrunfeldRussian {Γκρύνφελντ Ρωσική}
translate G Catalan {Καταλανική}
translate G CatalanOpen {Καταλανική Ανοικτή}
translate G CatalanClosed {Καταλανική Κλειστή}
translate G QueensIndian {Ινδική της Βασίλισσας}
translate G NimzoIndian {Νιμτσοϊνδική}
translate G NimzoIndianClassical {Κλασσική Νιμτσοϊνδική}
translate G NimzoIndianRubinstein {Νιμτσοϊνδική Ρουμπινστάιν}
translate G KingsIndian {Ινδική του Βασιλιά}
translate G KingsIndianSamisch {Ινδική του Βασιλιά Σέμις}
translate G KingsIndianMainLine {Κύρια Γραμμή Ινδικής του Βασιλιά}

# FICS
translate G ConfigureFics {Προσαρμογή FICS}
translate G FICSGuest {Σύνδεση ως Καλεσμένος/η}
translate G FICSServerPort {Θύρα Διακομηστή}
translate G FICSServerAddress {Διεύθυνση IP}
translate G FICSRefresh {Ανανέωση}
translate G FICSTimesealPort {Θύρα Timeseal}
translate G FICSSilence {Φίλτρο κονσόλας}
translate G FICSOffers {Προσφορές}
translate G FICSConsole {Κονσόλα}
translate G FICSGames {Παρτίδες}
translate G FICSUnobserve {Διακοπή παρακολούθησης παρτίδας}
translate G FICSProfile {Εμφάνιση του ιστορικού και του προφίλ σας}
translate G FICSRelayedGames {Αναμεταδιδόμενες παρτίδες}
translate G FICSFindOpponent {Εύρεση αντιπάλου}
translate G FICSTakeback {Αναίρεση}
translate G FICSTakeback2 {Αναίρεση 2}
translate G FICSInitTime {Αρχικός χρόνος (min)}
translate G FICSIncrement {Προσαύξηση (sec)}
translate G FICSRatedGame {Παρτίδα βαθμολόγησης}
translate G FICSAutoColour {αυτόματο}
translate G FICSManualConfirm {χειροκίνηση επιβεβαίωση}
translate G FICSFilterFormula {Φίλτρο με φόρμουλα}
translate G FICSIssueSeek {Αναζήτηση τεύχους}
translate G FICSChallenge {Πρόκληση}
translate G FICSAccept {αποδεκτή}
translate G FICSDecline {μη αποδεκτή}
translate G FICSColour {Χρώμα}
translate G FICSSend {αποστολή}
translate G FICSConnect {Σύνδεση}
translate G FICSdefaultuservars {Χρήση αρχικών μεταβλητών}
translate G FICSObserveconfirm {Θέλετε να παρακολουθήσετε την παρτίδα}
translate G FICSpremove {Ενεργοποίηση προαφαίρεσης}
translate G FICSObserve {Παρατηρώ}
translate G FICSRatedGames {Βαθμολογημένα παιχνίδια}
translate G FICSUnratedGames {Παιχνίδια χωρίς αξιολόγηση}
translate G FICSRated {Βαθμολογήθηκε}
translate G FICSUnrated {Χωρίς αξιολόγηση}
translate G FICSRegisteredPlayer {Μόνο εγγεγραμμένος παίκτης}
translate G FICSFreePlayer {Δωρεάν παίκτης μόνο}
translate G FICSNetError {Σφάλμα δικτύου\nΔεν είναι δυνατή η σύνδεση}
translate G OptionsFICS {FICS}
translate G FICSTerminalColor {Χρώμα τερματικού}
translate G FICSTextColor {Χρώμα κειμένου}

# Game review

# Correspondence Chess Dialogs:
translate G CCDlgCGeneraloptions {Γενκές επιλογές}
translate G CCDlgLoginName  {Όνομα σύνδεσης:}
translate G CCDlgPassword   {Κωδικός:}
translate G CCDlgShowPassword {Εμφάνιση κωδικού πρόσβασης}

# Rotate the board (board context menu)
translate G IERotate  {Περιστροφή}

translate G Board {Σκακιέρα}
translate G showGameInfo {Εμφάνιση πληροφοριών παρτίδας}
translate G autoResizeBoard {Αυτόματη αλλαγή μεγέθους σκακιέρας}
translate G DockTop {Μετάβαση στην κορυφή}
translate G DockBottom {Μετάβαση στο κάτω μέρος}
translate G DockLeft {Μετάβαση αριστερά}
translate G DockRight {Μετάβαση δεξιά}
translate G Undock {Αποκόληση}
translate G Dock {Προσάρτηση}

# Switcher window
translate G AboutDatabase {Σχετικά με αυτήν τη βάση δεδομένων}
translate G ChangeIcon {Αλλαγή εικονιδίου...}
translate G NewGameListWindow {Νέο παράθυρο λίστας παιχνιδιών}
translate G LoadatStartup {Φόρτωση κατά την εκκίνηση}

# Gamelist window
translate G ShowHideDB {Εμφάνιση/Απόκρυψη βάσεων δεδομένων}
translate G ChangeFilter {Αλλαγή φίλτρου}
translate G ChangeLayout {Φόρτωση/Αποθήκευση/Αλλαγή κριτηρίων ταξινόμησης και διάταξης στηλών}
translate G ShowHideStatistic {Εμφάνιση/Απόκρυψη στατιστικών στοιχείων}
translate G BoardFilter {Εμφάνιση μόνο παιχνιδιών που ταιριάζουν με την τρέχουσα θέση του πίνακα}
translate G CopyGameTo {Αντιγραφή παιχνιδιού σε}
translate G FindBar {Εύρεση Μπαρ}
translate G FindCurrentGame {Βρείτε το τρέχον παιχνίδι}
translate G DeleteGame {Διαγραφή παιχνιδιού}
translate G UndeleteGame {Αναίρεση διαγραφής παιχνιδιού}
translate G ResetSort {Επαναφορά ταξινόμησης}
translate G LayoutExists {Η διάταξη '%s' υπάρχει ήδη.}
translate G ConfirmDeleteLayout {Είστε βέβαιοι ότι θέλετε να διαγράψετε τη διάταξη '%s';}
translate G NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate G ConfirmStripGames {Αφαίρεση σχολιασμών από %d επιλεγμένα παιχνίδια;}

translate G ConvertNullMove {Μετατροπή μηδενικών κινήσεων σε σχόλια}
translate G ExportNagComments {Γράψτε τα σύμβολα Lichess αγνοεί (καλύτερη κίνηση, χειρότερη κίνηση...) ως σχόλια}
translate G SetupBoard {Πίνακας εγκατάστασης}
translate G Rotate {Γυρίζω}
translate G SwitchColors {Εναλλαγή χρωμάτων}
translate G FlipBoard {Flip Board}
translate G Board3D {3D πίνακας}
translate G Board3DReset {Επαναφορά}
translate G Board3DResetTip {Επαναφέρετε την κάμερα στην προεπιλεγμένη προβολή}
translate G Board3DZoomIn {Μεγέθυνση}
translate G Board3DZoomOut {Σμίκρυνση}
translate G Board3DDragToRotate {Σύρετε για περιστροφή}
translate G Board3DScrollToZoom {Κάντε κύλιση για μεγέθυνση}
translate G ImportPGN {Εισαγωγή παιχνιδιού PGN}
translate G ImportingFiles {Εισαγωγή αρχείων PGN σε}
translate G ImportingFrom {Εισαγωγή από}
translate G ImportingIn {Εισαγωγή παιχνιδιών}
translate G ChessBaseDatabases {Βάσεις δεδομένων ChessBase}
translate G ExportToChessBase {Εξαγωγή στο ChessBase}
translate G ChessBaseExportNote {Δημιουργεί μια βάση δεδομένων ChessBase σε μορφή 2CBH, η οποία ανοίγει στο ChessBase 17 (2022) και μεταγενέστερα.}
translate G ExportingTo {Εξαγωγή σε}
translate G Exported {Εξάγονται}
translate G ExportLeftOut {Το ChessBase δεν μπορεί να τα αποθηκεύσει: %d ετικέτες, %d επιπλέον NAG, %d τετράγωνα ή βέλη όχι πράσινα, κίτρινα ή κόκκινα.}
translate G ImportExportFolderTitle {Εισαγωγή ή εξαγωγή βάσεων δεδομένων}
translate G SourceFolder {Φάκελος πηγής:}
translate G DestinationFolder {Φάκελος προορισμού:}
translate G KeepFolderStructure {Διατηρήστε τη δομή του φακέλου}
translate G KeepFolderStructureHelp {Κάθε υποφάκελος της πηγής λαμβάνει τον ίδιο υποφάκελο στον προορισμό.}
translate G AllInOneFolder {Όλα σε έναν φάκελο}
translate G AllInOneFolderHelp {Κάθε βάση δεδομένων πηγαίνει κατευθείαν στον φάκελο προορισμού. επαναλαμβανόμενα ονόματα παίρνουν _2, _3...}
translate G ConvertFolderNote {Κάθε αρχείο .pgn, .2cbh και .cbh, συμπεριλαμβανομένων των υποφακέλων, γίνεται μια νέα βάση δεδομένων Scid (.si5). Οι βάσεις δεδομένων που βρίσκονται ήδη στον προορισμό παραμένουν ανέγγιχτες.}
translate G FolderImport {Εισαγωγή: Τα αρχεία PGN και ChessBase γίνονται βάσεις δεδομένων Scid}
translate G FolderExport {Εξαγωγή: Οι βάσεις δεδομένων Scid γίνονται βάσεις δεδομένων ChessBase (2CBH)}
translate G ExportFolderNote {Κάθε βάση δεδομένων Scid (.si5), συμπεριλαμβανομένων των υποφακέλων, γίνεται μια νέα βάση δεδομένων ChessBase (.2cbh). Οι βάσεις δεδομένων που βρίσκονται ήδη στον προορισμό παραμένουν ανέγγιχτες.}
translate G Convert {Μετατρέπω}
translate G ChooseBothFolders {Επιλέξτε έναν υπάρχοντα φάκελο προέλευσης και έναν υπάρχοντα φάκελο προορισμού.}
translate G AlreadyExistsSkipped {παραβλέφθηκε, υπάρχει ήδη}
translate G CannotRemoveFile {Δεν ήταν δυνατή η κατάργηση ενός μερικού αρχείου βάσης δεδομένων:}
translate G ConvertFolderDone {Δημιουργήθηκαν βάσεις δεδομένων: %d, παραβλέφθηκαν: %d, απέτυχαν: %d.}
translate G PgnAndChessBase {Αρχεία PGN και ChessBase}
translate G ImportErrorsWarnings {Σφάλματα/προειδοποιήσεις:}
translate G NoImportErrorsWarnings {χωρίς σφάλματα ή προειδοποιήσεις.}
translate G UseLastTag {Χρησιμοποιήστε τις ετικέτες του τελευταίου παιχνιδιού}
translate G Random {Τυχαίος}
translate G BackToMainline {Επιστρέψτε στην κύρια γραμμή}
translate G LeaveVariant {Αφήστε παραλλαγή}
translate G Autoplay {Αυτόματη αναπαραγωγή}
translate G ShowHideCoords {Εμφάνιση/Απόκρυψη Συντονισμού.}
translate G ShowHideEvalBar {Εμφάνιση/Απόκρυψη γραμμής αξιολόγησης}
translate G ShowHideMaterial {Εμφάνιση/Απόκρυψη υλικού}
translate G SelectMarker {Επιλέξτε Marker}
translate G FullScreen {Πλήρης οθόνη}
translate G FilterStatistic {Στατιστικά φίλτρων}
translate G MakeCorrections {Κάντε Διορθώσεις}
translate G Surnames {Επώνυμα}
translate G Ambiguous {Ασαφής}

#Preferences Dialog
translate G OptionsToolbar "Γραμμή εργαλειών"
translate G OptionsBoard "Σκακιέρα"
translate G OptionsAnalysis {Ανάλυση}
translate G OptionsSearch {Ερευνα}
translate G OptionsSearchKeepAbove {Διατηρήστε τα παράθυρα αναζήτησης πάνω από το κύριο παράθυρο}
translate G OptionsSearchCloseAfter {Κλείστε ένα παράθυρο αναζήτησης μετά από μια αναζήτηση}
translate G OptionsMisc {Διάφορα.}
translate G OptionsQuickFindOwnRow {Τοποθετήστε τη γραμμή γρήγορης εύρεσης στη δική της σειρά}
translate G OptionsQuickFindOwnRowDesc {Εμφάνιση της γραμμής αναζήτησης Γρήγορης εύρεσης σε ξεχωριστή σειρά κάτω από τη γραμμή μενού αντί δίπλα στη Βοήθεια στην επάνω γραμμή.}
translate G OptionsEvalBarRange {Εύρος ράβδων αξιολόγησης}
translate G OptionsBoardSize "Μέγεθος"
translate G OptionsBoardPieces "Είδος κομματιών"
translate G OptionsInternationalization "Διεθνοποίηση"
translate G OptionsTablebaseDir "Επιλέξτε έως και 4 φακέλους βάσης πίνακα:"

# Evaluation bar
translate G BestMoveArrow "Το καλύτερο βέλος κίνησης"
translate G NewLocalEngine "+ Νέος κινητήρας..."

# Batch Annotate
translate G BatchAnnotate {Σχόλιο παρτίδας}
translate G BatchEngineSelection {Επιλογή κινητήρα}
translate G BatchChessEngine {Μηχανή σκακιού:}
translate G BatchNumberOfInstances {Αριθμός περιπτώσεων:}
translate G BatchTimePerMove {Χρόνος ανά κίνηση (δευτ.):}
translate G BatchAnnotateBlunders {Σημειώστε μόνο γκάφες}
translate G BatchBlunderThreshold {Όριο σφαλμάτων:}
translate G BatchVariationLength {Μήκος παραλλαγής (κινήσεις):}
translate G BatchOpeningBook {Βιβλίο ανοίγματος}
translate G BatchUseBook {Χρησιμοποιήστε το βιβλίο}
translate G BatchAnnotateVariations {Σημειώστε παραλλαγές}
translate G BatchShortAnnotations {Σύντομοι σχολιασμοί}
translate G BatchAddScoreToShort {Προσθήκη βαθμολογίας σε σύντομους σχολιασμούς}
translate G BatchClearOld {Διαγράψτε παλιά σχόλια και παραλλαγές}
translate G BatchInitializingEngines {Αρχικοποίηση κινητήρων...}
translate G BatchAnalyzingGames {Ανάλυση παιχνιδιών...}
translate G BatchProgress {Batch Annotate Progress}
translate G BatchComplete {Ολοκληρώθηκε ο σχολιασμός παρτίδας!}
translate G BatchCancelled {Ο σχολιασμός παρτίδας ακυρώθηκε}
translate G BatchStart {Αρχή}
translate G BatchCancel {Ματαίωση}
translate G BatchCompleted {ολοκληρώθηκε το}
translate G BatchGames {παιχνίδια}
translate G BatchProcessed {επεξεργασμένα}
translate G BatchUnscoredPlies {ημικινήσεις χωρίς ετυμηγορία: %s}
translate G TablebaseWindow {Παράθυρο βάσης πίνακα}
translate G TBWinMoves {--- Κινήσεις που κερδίζουν ---}
translate G TBDrawMoves {--- Κινήσεις σχεδίασης ---}
translate G TBLossMoves {--- Χάνοντας κινήσεις ---}
translate G TBUnknownMoves {--- Άγνωστες κινήσεις ---}
translate G TBNoMoves {Δεν βρέθηκαν νομικές κινήσεις.}
translate G TBTooMany {Πάρα πολλά κομμάτια. Η επιτραπέζια βάση Lichess υποστηρίζει έως και 7 κομμάτια.}
translate G TBQuerying {Querying Lichess API...}
translate G TBError {Σφάλμα κατά την εκκίνηση του curl στο ερώτημα Lichess.}
translate G TBQueryError {Μη έγκυρη απάντηση από το API του tablebase.}
translate G TBNotFound {Η θέση δεν βρέθηκε στη βάση του πίνακα ή σφάλμα API.}
translate G TBCategory {Κατηγορία θέσης:}
translate G TBTrainingHidden {(Λειτουργία προπόνησης, τα αποτελέσματα είναι κρυφά)}
translate G TBRefresh {Φρεσκάρω}
translate G TBLookupTitle {Αναζήτηση βάσης πίνακα}
translate G TBResultTitle {Lichess Αποτέλεσμα επιτραπέζιας βάσης τέλους παιχνιδιού}
translate G TBPosition {Θέση:}
translate G TBBestMove {Καλύτερη κίνηση: %s}
translate G TBLookupFailed {Απέτυχε το ερώτημα στη βάση του πίνακα: %s}
translate G TBEmptyResponse {Η βάση του πίνακα επέστρεψε μια κενή απάντηση.\n\nΑυτό συνήθως σημαίνει ότι το αίτημα αποκλείστηκε (διακομιστής μεσολάβησης, τείχος προστασίας ή προστασία από ιούς) ή η σύνδεση δικτύου απέτυχε. Δοκιμάστε ξανά.}
translate G TBUnexpectedResponse {Απροσδόκητη απάντηση από τη βάση του πίνακα:}
translate G TBNoCategory {Δεν ήταν δυνατή η ανάγνωση της απάντησης της βάσης πίνακα (χωρίς πεδίο κατηγορίας):}
translate G TBWin {Αυτή η θέση **κερδίζει** για %s.}
translate G TBWinDTZ {Η θέση μπορεί να κερδηθεί με %s μισές κινήσεις στην επόμενη κίνηση σύλληψης ή πιόνι.}
translate G TBWinMate {Αναγκαστικά mate σε %s μισές κινήσεις.}
translate G TBLoss {Αυτή η θέση **χάνει** για %s (κερδίζει για %s).}
translate G TBLossDTZ {Ο %s μπορεί να κερδίσει σε %s μισές κινήσεις στην επόμενη κίνηση σύλληψης ή πιόνι.}
translate G TBLossMate {Ο %s έχει έναν αναγκαστικό σύντροφο σε %s μισές κινήσεις.}
translate G TBDraw {Αυτή η θέση είναι **ισοπαλία** με τέλειο παιχνίδι.}
translate G TBCursedWin {Αυτή η θέση είναι **καταραμένη νίκη** για τον %s.}
translate G TBCursedWinWhy {Ενώ κερδίζετε τεχνικά, ο κανόνας των 50 κινήσεων θα επιτευχθεί πριν από τη μετατροπή, εκτός εάν ο αντίπαλος κάνει λάθος.}
translate G TBBlessedLoss {Αυτή η θέση είναι μια **ευλογημένη απώλεια** για τον %s.}
translate G TBBlessedLossWhy {Ενώ χάνει τεχνικά, ο %s μπορεί να αναγκάσει την ισοπαλία με τον κανόνα των 50 κινήσεων με τέλεια άμυνα.}
translate G TBMaybeWin {Αυτή η θέση είναι μια **πιθανή νίκη** για τον %s (μερική ανάλυση 8 ατόμων).}
translate G TBMaybeWinWhy {Η ανάλυση της βάσης πίνακα είναι ελλιπής για αυτήν τη θέση 8 ατόμων, αλλά τα διαθέσιμα δεδομένα υποδηλώνουν μια νικητήρια θέση.}
translate G TBMaybeLoss {Αυτή η θέση είναι **πιθανή απώλεια** για %s (μερική ανάλυση 8 ατόμων).}
translate G TBMaybeLossWhy {Η ανάλυση της βάσης πινάκων είναι ελλιπής για αυτήν τη θέση 8 ατόμων, αλλά τα διαθέσιμα δεδομένα υποδηλώνουν μια χαμένη θέση.}
translate G TBDistanceToConversion {Απόσταση από τη μετατροπή: %s μισές κινήσεις.}
translate G TBOutsideCoverage {Αυτή η θέση βρίσκεται εκτός της κάλυψης της βάσης τραπεζιού.}
translate G TBSyzygyWin {Αυτή η θέση **κερδίζει** για τον %s, αλλά ο κανόνας των 50 κινήσεων μπορεί να επιτρέψει την ισοπαλία.}
translate G TBSyzygyWinWhy {Η απόσταση της βάσης τραπεζιού μέχρι την επόμενη κίνηση σύλληψης ή πιονιού είναι στρογγυλεμένη, επομένως δεν μπορεί να πει αν η νίκη φτάνει εγκαίρως.}
translate G TBSyzygyLoss {Αυτή η θέση **χάνει** για %s, αλλά ο κανόνας των 50 κινήσεων μπορεί να επιτρέψει την ισοπαλία.}
translate G TBSyzygyLossWhy {Η απόσταση της βάσης τραπεζιού μέχρι την επόμενη κίνηση σύλληψης ή πιονιού είναι στρογγυλεμένη, επομένως δεν μπορεί να πει αν ο %s κερδίζει εγκαίρως.}

# ICCF (International Correspondence Chess Federation)
menuText G ToolsTrainICCF "Παίξτε στο ICCF" 0 {Παίξτε στο ICCF}
translate G ICCFTitle {Παίξτε στο ICCF}
translate G ICCFLogin {Όνομα χρήστη}
translate G ICCFPassword {Σύνθημα}
translate G ICCFConnect {Συνδέω}
translate G ICCFClose {Κοντά}
translate G ICCFUpdateGames {Ενημέρωση παιχνιδιών}
translate G ICCFSendMoves {Αποστολή κινήσεων}
translate G ICCFEvaluate {Αξιολογώ}
translate G ICCFEvaluating {Αξιολόγηση παιχνιδιού %s από %s...}
translate G ICCFEvaluated {Αξιολογήθηκε: %s προστέθηκαν κινήσεις, %s παραλείφθηκαν, %s απέτυχαν}
translate G ICCFEvaluateNoEngine {Δεν υπάρχει διαθέσιμος κινητήρας. Αντιστοιχίστε πρώτα έναν κινητήρα στη συντόμευση F2 στο Configure Engines.}
translate G ICCFYourMessage {Το μήνυμά σας}
translate G ICCFGameID {Παιχνίδι}
translate G ICCFOpponent {Αντίπαλος}
translate G ICCFEvent {Συμβάν}
translate G ICCFLastMove {Τελευταία Κίνηση}
translate G ICCFSent {Στάλθηκε}
translate G ICCFYourMove {Η κίνησή σας}
translate G ICCFOfferDraw {Κλήρωση προσφοράς}
translate G ICCFResign {Παραιτούμαι}
translate G ICCFWaiting {Αναμονή}
translate G ICCFYourTurn {Σειρά σας}
translate G ICCFCredentialsNeeded {Εισαγάγετε το όνομα χρήστη και τον κωδικό πρόσβασής σας στο ICCF.}
translate G ICCFUpdating {Λήψη παιχνιδιών από τον διακομιστή ICCF...}
translate G ICCFGamesUpdated {Παιχνίδια: %s προστέθηκε, %s μετακινήσεις ενημερώθηκαν, %s ενημερώθηκε}
translate G ICCFSendingMoves {Αποστολή κινήσεων στον διακομιστή ICCF...}
translate G ICCFMovesSent {Στάλθηκαν κινήσεις: %s επιτυχής, %s απέτυχε}
translate G ICCFNoGamesFound {Δεν βρέθηκαν παιχνίδια.}
translate G ICCFFilterError {Σφάλμα φίλτρου.}
translate G ICCFConnectionFailed {Απέτυχε η σύνδεση με τον διακομιστή ICCF. Ελέγξτε το δίκτυό σας.}
translate G ICCFAuthFailed {Ο έλεγχος ταυτότητας απέτυχε. Ελέγξτε το όνομα χρήστη και τον κωδικό πρόσβασής σας.}
translate G ICCFNeedUpdate {Πατήστε "Ενημέρωση παιχνιδιών" πρώτα για να λάβετε τρέχοντα δεδομένα παιχνιδιού από τον διακομιστή.}
translate G ICCFNoDatabase {Καμία βάση δεδομένων δεν είναι ανοιχτή αυτήν τη στιγμή. Ανοίξτε πρώτα μια βάση δεδομένων.}
translate G ICCFMyTime {Το ρολόι μου}
translate G ICCFOppTime {Ρολόι Opp}
translate G ICCFDrawOffered {Προσφέρεται κλήρωση}
# LSS (Lechenicher SchachServer)
menuText G ToolsTrainLSS "Παίξτε στο LSS" 0 {Παίξτε στον Lechenicher SchachServer}
translate G LSSTitle {Παίξτε στο LSS - Lechenicher SchachServer}
translate G LSSConfigure {Διαμόρφωση LSS}
translate G LSSServer {Διακομιστής LSS}
translate G LSSLogin {Όνομα χρήστη}
translate G LSSPassword {Σύνθημα}
translate G LSSConnect {Συνδέω}
translate G LSSClose {Κοντά}
translate G LSSUpdateGames {Ενημέρωση παιχνιδιών}
translate G LSSSendMoves {Αποστολή κινήσεων}
translate G LSSEvaluate {Αξιολογώ}
translate G LSSEvaluating {Αξιολόγηση παιχνιδιού %s από %s...}
translate G LSSEvaluated {Αξιολογήθηκε: %s προστέθηκαν κινήσεις, %s παραλείφθηκαν, %s απέτυχαν}
translate G LSSEvaluateNoEngine {Δεν υπάρχει διαθέσιμος κινητήρας. Αντιστοιχίστε πρώτα έναν κινητήρα στη συντόμευση F2 στο Configure Engines.}
translate G LSSGamesList {Λίστα παιχνιδιών}
translate G LSSOpponentMessage {Μήνυμα αντιπάλου}
translate G LSSYourMessage {Το μήνυμά σας}
translate G LSSGameID {Παιχνίδι}
translate G LSSOpponent {Αντίπαλος}
translate G LSSTime {Φορά}
translate G LSSWhiteElo {WElo}
translate G LSSBlackElo {BElo}
translate G LSSEvent {Συμβάν}
translate G LSSLastMove {Τελευταία Κίνηση}
translate G LSSSent {Στάλθηκε}
translate G LSSYourMove {Η κίνησή σας}
translate G LSSOfferDraw {Κλήρωση προσφοράς}
translate G LSSResign {Παραιτούμαι}
translate G LSSWaiting {Αναμονή}
translate G LSSYourTurn {Σειρά σας}
translate G LSSCredentialsNeeded {Εισαγάγετε το όνομα χρήστη και τον κωδικό πρόσβασής σας στο LSS.}
translate G LSSUpdating {Λήψη παιχνιδιών από διακομιστή LSS...}
translate G LSSGamesUpdated {Παιχνίδια: %s προστέθηκε, %s μετακινήσεις ενημερώθηκαν, %s ενημερώθηκε}
translate G LSSSendingMoves {Αποστολή κινήσεων στον διακομιστή LSS...}
translate G LSSMovesSent {Στάλθηκαν κινήσεις: %s επιτυχής, %s απέτυχε}
translate G LSSNoGamesFound {Δεν βρέθηκαν παιχνίδια.}
translate G LSSFilterError {Σφάλμα φίλτρου.}
translate G LSSConnectionFailed {Αποτυχία σύνδεσης με διακομιστή LSS. Ελέγξτε το δίκτυό σας.}
translate G LSSAuthFailed {Ο έλεγχος ταυτότητας απέτυχε. Ελέγξτε το όνομα χρήστη και τον κωδικό πρόσβασής σας.}
translate G LSSNeedUpdate {Πατήστε "Ενημέρωση παιχνιδιών" πρώτα για να λάβετε τρέχοντα δεδομένα παιχνιδιού από τον διακομιστή.}
translate G LSSNoDatabase {Καμία βάση δεδομένων δεν είναι ανοιχτή αυτήν τη στιγμή. Ανοίξτε πρώτα μια βάση δεδομένων.}
translate G LSSGameNumber {LSS}
translate G LSSMyTime {Ο χρόνος μου}
translate G LSSOppTime {Opp Time}
translate G LSSDrawOffered {Προσφέρεται κλήρωση}

# RTF Export and Import
translate G RtfExportTitle {Εξαγωγή σε αρχείο RTF}
translate G RtfExportError {Σφάλμα κατά την εξαγωγή σε RTF}
translate G RtfImportTitle {Εισαγωγή αρχείου RTF}
translate G RtfImportError {Σφάλμα κατά την εισαγωγή του αρχείου RTF}
translate G RtfNotScidFile {Αυτό το αρχείο δεν εξήχθη από το scidCommunity με μορφοποίηση σχολίου ή είναι κατεστραμμένο.}
translate G RtfImportSuccess {Το παιχνίδι εισήχθη με επιτυχία στη βάση δεδομένων του προχείρου.}
translate G RtfImportSuccessMulti {%d παιχνίδια εισήχθησαν με επιτυχία στη βάση δεδομένων του προχείρου.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate G ReviewProgressTitle {Ελέγξτε την πρόοδο}
translate G ReviewProgressIdle {Δεν εκτελείται έλεγχος}
translate G ReviewProgressGameOf {παιχνίδι %s από %s}
translate G ReviewProgressEngineWindow {Παράθυρα κινητήρα %s}
translate G ReviewProgressRapid {Γρήγορος σχολιασμός}
translate G FinishGameGameChanged {το παιχνίδι άλλαξε όσο εκτελούσε το Finish Game. δεν γράφτηκε τίποτα}
translate G FinishGameAtEnd {Το Finish Game ξεκινά από το τέλος της κύριας γραμμής. πηγαίνετε πρώτα στο τέλος του παιχνιδιού}
# CQL search:
translate G CQLQuery {Ερώτημα CQL}
translate G CQLQueryHint {Ερώτημα CQL, π.χ. cql() mate ή cql(:gamenumber 1 10) K. Το Ctrl+Enter εκτελεί την αναζήτηση.}
translate G CQLQueryEmpty {Εισαγάγετε ένα ερώτημα CQL πριν από την αναζήτηση.}
translate G CQLSearchFailed {Η αναζήτηση CQL απέτυχε:}
translate G CQLUnreadableGames {%d παρτίδες δεν ήταν δυνατό να διαβαστούν}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate G NagLimitReached {This move already carries the maximum number of annotation symbols}

translate G StackTitle {Επεξεργασία στοίβας}
translate G StackEdit {Επεξεργασία στοίβας}
translate G StackChain {Αλυσίδα}
translate G StackWholeChain {Εφαρμόζεται σε όλη την αλυσίδα}
translate G StackEvaluates {Αξιολογεί ως}
translate G StackStep {Βήμα}
translate G StackOperator {Χειριστής}
translate G StackGroup {Ομάδα}
translate G StackUngroup {Κατάργηση ομαδοποίησης}
translate G StackGroupNeeds {Η ομάδα αναδιπλώνει τα βήματα που βρίσκονται στην ίδια λίστα. αυτά βρίσκονται μέσα σε διαφορετικές αγκύλες. Καταργήστε τα πρώτα.}
translate G StackMatchInverted {Ταίριασμα ανεστραμμένο}
translate G StackNegate {Αρνήστε τη στοίβα}
translate G StackApply {Κάντε αίτηση και εκτελέστε ξανά}
translate G StackInvert {Αντιστρέφω}
translate G StackInvertHint {συμπλήρωμα του παραπάνω αποτελέσματος}
translate G StackRemoved {%s παιχνίδια καταργήθηκαν}
translate G StackRemovedOne {1 παιχνίδι}
translate G StackRemove {Αφαιρώ}
translate G StackNone {Τίποτα δεν εφαρμόζεται σε όλη την αλυσίδα.}
translate G StackNothing {Δεν υπάρχει τίποτα για επανάληψη.}
translate G StackFreeTip {Δεν υπάρχει τίποτα για επανάληψη: τα βήματα πριν από τη συμβουλή είναι ήδη εκεί, σε βάσεις δεδομένων %s.}
translate G StackRerun {επανεκτελείται %s του %s μπαίνει μέσα %s βάσεις δεδομένων.}
translate G StackReplaying {Εφαρμογή εκ νέου της στοίβας}
translate G StackReplayingBase {Εκ νέου εφαρμογή της στοίβας σε %s}
translate G StackReapplying {Εκ νέου εφαρμογή του βήματος %s από %s: %s}
translate G StackEarlier {… %s νωρίτερα}
translate G StackInvertLine {αντιστρέψτε ολόκληρο το αποτέλεσμα}
translate G StackRemoveLine {στη συνέχεια αφαιρέστε τα παιχνίδια %s}
translate G StackRemoveLineOne {στη συνέχεια αφαιρέστε 1 παιχνίδι}
translate G StackHeader {Αναζήτηση κεφαλίδας}
translate G StackPosition {Θέση}
translate G StackCQL {CQL}
translate G StackTags {Ετικέτες}
translate G MergedRemoveFromFilter {Αφαίρεση από το φίλτρο}

# Download Manager
translate G DmTabEngines {Κινητήρες}
translate G DmTabDatabases {Βάσεις δεδομένων}
translate G DmTabStudies {Σπουδές}
translate G DmTabLocal {Τοπικός}
translate G DmTabCloud {Σύννεφο}
translate G DmTabOtherLucas {Άλλο (Lucas Chess)}
translate G DmTabEndgames {Τελικοί αγώνες}
translate G DmTabOpenings {Ανοίγματα}
translate G DmTabMiddlegames {Ενδιάμεσα παιχνίδια}
translate G DmTabGameCollections {Συλλογές παιχνιδιών}
translate G DmTabTournaments {Παιχνίδια τουρνουά}
translate G DmDetails {Καθέκαστα}
translate G DmOpenWebsite {Ανοίξτε τον ιστότοπο}
translate G DmFilter {Φίλτρο}
translate G DmShowAvailOnly {Εμφάνιση μόνο διαθέσιμων}
translate G DmLoadLocalEngine {Φόρτωση τοπικού κινητήρα...}
translate G DmOpenLocalDb {Άνοιγμα τοπικού αρχείου...}
translate G DmOpenLocalPgn {Άνοιγμα Τοπικού PGN...}
translate G DmCloudHint {Προσθέστε μια υπηρεσία αξιολόγησης cloud στη Λίστα μηχανών σας για να αναλύσετε θέσεις απευθείας μέσα στο παράθυρο του κινητήρα (F2 / F3).}
translate G DmCloudEngine {Cloud Engine}
translate G DmColName {Ονομα}
translate G DmColVersion {Εκδοχή}
translate G DmColReleaseDate {Ημερομηνία κυκλοφορίας}
translate G DmColOwner {Ιδιοκτήτης}
translate G DmColSize {Μέγεθος}
translate G DmColSource {Πηγή}
translate G DmColStatus {Κατάσταση}
translate G DmColLucasElo {Ρυθμίσεις Lucas ELO}
translate G DmColProvider {URL παρόχου}
translate G DmColType {Τύπος}
translate G DmColGames {Παιχνίδια}
translate G DmColPlayers {Παίκτες}
translate G DmColMethod {Μέθοδος}
translate G DmColTitle {Τίτλος}
translate G DmColAuthor {Συγγραφέας}
translate G DmStatusInstalled {Εγκατεστημένο}
translate G DmStatusAdded {Προστέθηκε}
translate G DmStatusAvailable {Διαθέσιμος}
translate G DmStatusUnavailable {Δυσεύρετος}
translate G DmInstall {Εγκαθιστώ}
translate G DmReinstall {Εγκαθιδρύω πάλι}
translate G DmRemove {Αφαιρώ}
translate G DmAdd {Προσθέτω}
translate G DmReady {Ετοιμος.}
translate G DmCancelling {Στάθμευση...}
translate G DmSelectItemHint {Επιλέξτε ένα στοιχείο παραπάνω για προβολή λεπτομερειών και εγκατάσταση.}
translate G DmBrowseLichess {Περιήγηση Lichess...}
translate G DmBrowseListudy {Περιήγηση στη λίστα...}
translate G DmDirectImport {Εισαγωγή με διεύθυνση URL / αναγνωριστικό ή Lichess Όνομα χρήστη}
translate G DmStudyUrlLabel {Διεύθυνση URL / αναγνωριστικό μελέτης:}
translate G DmImportUrl {Εισαγωγή}
translate G DmLichessUserLabel {Lichess Χρήστης:}
translate G DmFetchUser {Φέρω}
translate G DmCloudAdded {Προστέθηκε η μηχανή cloud "%s".}
translate G DmCloudAddedMsg {Η μηχανή cloud "%s" προστέθηκε στη Λίστα μηχανών σας.

Μπορείτε να το ανοίξετε από το Tools > Configure Engines ή απευθείας μέσω του κουμπιού "Open Engine Window".}
translate G DmEngineInstalledMsg {Ο κινητήρας "%s" έχει εγκατασταθεί και προστεθεί στη Λίστα μηχανών σας.

Τοποθεσία: %s}
translate G DmLocalEngineLoadedMsg {Φόρτωσε την τοπική μηχανή UCI "%s" και την πρόσθεσε στη Λίστα μηχανών σας.

Τοποθεσία: %s}
translate G DmRemoveConfirm {Να καταργηθεί το "%s" από τη Λίστα μηχανών σας;}
translate G DmRemoveConfirmFiles {Να καταργηθεί το "%s" από τη Λίστα μηχανών σας;

Κάντε κλικ στο Ναι για να διαγράψετε επίσης τον φάκελο του μηχανισμού λήψης στο δίσκο:
%s

Κάντε κλικ στο Όχι για να καταργήσετε μόνο την προεπιλογή της Λίστας κινητήρα ή στο Άκυρο για να τη διατηρήσετε.}
translate G DmRemoved {Καταργήθηκε το "%s".}
translate G DmRemovedFolderLeft {Καταργήθηκε το "%s" από τη Λίστα μηχανών σας, αλλά δεν ήταν δυνατή η διαγραφή του φακέλου του (ο κινητήρας εξακολουθεί να λειτουργεί;). Μπορείτε να το διαγράψετε μόνοι σας:
%s}
translate G DmInstallFailed {Η εγκατάσταση του "%s" απέτυχε:

%s}
translate G DmStudyUrlEmpty {Εισαγάγετε μια διεύθυνση URL/αναγνωριστικό μελέτης Lichess (π.χ. https://lichess.org/study/ZkCxh0nB) ή μια διεύθυνση URL μελέτης Listudy.}
translate G DmStudyUrlInvalid {Μη αναγνωρισμένος σύνδεσμος ή αναγνωριστικό μελέτης. Επικολλήστε μια διεύθυνση URL/αναγνωριστικό μελέτης Lichess ή μια διεύθυνση URL μελέτης Listudy (https://listudy.org/en/studies/...).}
translate G DmLichessUserEmpty {Εισαγάγετε ένα όνομα χρήστη Lichess για να παραθέσετε τις δημόσιες μελέτες τους.}
translate G DmLichessUserNone {Δεν βρέθηκαν δημόσιες μελέτες για τον χρήστη Lichess χρήστη "%s".}
translate G DmLichessUserFound {Φόρτωσε %d δημόσιες μελέτες από %s.}
translate G DmCancelCloseConfirm {Αυτήν τη στιγμή βρίσκεται σε εξέλιξη μια λήψη. Διακοπή και κλείσιμο του Download Manager;}
}
# end of english.tcl


############################################################
#
# Greek tip of the day
# Machine-translated scaffold - please review and correct.

set tips(G) {
  {
    Το scidCommunity έχει περισσότερες από 40 <a Index> σελίδες βοήθειας </a> και στα περισσότερα παράθυρα του scidCommunity πατώντας το πλήκτρο <b>F1</b> θα εμφανιστεί η σελίδα βοήθειας για αυτό το παράθυρο.
  }
  {
    Ορισμένα παράθυρα scidCommunity (π.χ. η περιοχή πληροφοριών παιχνιδιού, η βάση δεδομένων <a Switcher>switcher</a>) διαθέτουν μενού με το δεξί κουμπί του ποντικιού. Δοκιμάστε να πατήσετε το δεξί κουμπί του ποντικιού σε κάθε παράθυρο για να δείτε αν έχει και ποιες λειτουργίες είναι διαθέσιμες.
  }
  {
    Το scidCommunity σας προσφέρει περισσότερους από έναν τρόπους για να μπείτε σε σκακιστικές κινήσεις, επιτρέποντάς σας να επιλέξετε αυτό που σας ταιριάζει καλύτερα. Μπορείτε να χρησιμοποιήσετε το ποντίκι (με ή χωρίς πρόταση κίνησης) ή το πληκτρολόγιο (με ή χωρίς ολοκλήρωση κίνησης). Διαβάστε τη σελίδα βοήθειας <a Moves> εισαγωγής σκακιστικών κινήσεων</a> για λεπτομέρειες.
  }
  {
    Εάν έχετε μερικές βάσεις δεδομένων που ανοίγετε συχνά, προσθέστε έναν <a Bookmarks>σελιδοδείκτη</a> για καθεμία και, στη συνέχεια, θα μπορείτε να τις ανοίξετε πιο γρήγορα χρησιμοποιώντας το μενού σελιδοδεικτών.
  }
  {
    Μπορείτε να παρακολουθήσετε μεγάλα τουρνουά σκακιού σε πραγματικό χρόνο χρησιμοποιώντας τη λειτουργία <b>Open Lichess Tournament</b> στο μενού <b>File</b>. Το scidCommunity θα παρακολουθεί και θα ενημερώνει αυτόματα τα ζωντανά παιχνίδια για εσάς.
  }
  {
    Μπορείτε να δείτε όλες τις κινήσεις του τρέχοντος παιχνιδιού (με τυχόν παραλλαγές και σχόλια) χρησιμοποιώντας το παράθυρο <a PGN>PGN</a>. Στο παράθυρο PGN, μπορείτε να μεταβείτε σε οποιαδήποτε κίνηση κάνοντας κλικ στο αριστερό κουμπί του ποντικιού σε αυτήν ή να χρησιμοποιήσετε το μεσαίο ή το δεξί κουμπί του ποντικιού για να δείτε μια προεπισκόπηση αυτής της θέσης.
  }
  {
    Μπορείτε να αντιγράψετε παιχνίδια από τη μια βάση δεδομένων στην άλλη χρησιμοποιώντας μεταφορά και απόθεση με το αριστερό κουμπί του ποντικιού στο παράθυρο <a Switcher> εναλλαγής βάσης δεδομένων </a>.
  }
  {
    Το scidCommunity μπορεί να ανοίξει αρχεία PGN, ακόμα κι αν είναι συμπιεσμένα με Gzip (με επίθημα ονόματος αρχείου .gz). Τα αρχεία PGN ανοίγουν μόνο για ανάγνωση, επομένως εάν θέλετε να επεξεργαστείτε ένα αρχείο PGN στο scidCommunity, δημιουργήστε μια νέα βάση δεδομένων scidCommunity και αντιγράψτε τα παιχνίδια αρχείων PGN σε αυτήν χρησιμοποιώντας τον διακόπτη <a Switcher> βάσης δεδομένων </a>.
  }
  {
    Εάν έχετε μια μεγάλη βάση δεδομένων που χρησιμοποιείτε συχνά με το παράθυρο <a Tree>tree</a>, αξίζει να επιλέξετε <b>Fill cache file</b> από το μενού Αρχείο του δενδρικού παραθύρου. Αυτό θα θυμάται τα στατιστικά του δέντρου για πολλές κοινές θέσεις ανοίγματος, καθιστώντας την πρόσβαση σε δέντρο πιο γρήγορη για τη βάση δεδομένων.
  }
  {
    Το παράθυρο <a Tree> δέντρο</a> μπορεί να σας εμφανίσει όλες τις κινήσεις που παίζονται από την τρέχουσα θέση, αλλά αν θέλετε επίσης να δείτε όλες τις εντολές μετακίνησης που έφτασαν σε αυτήν τη θέση, μπορείτε να τις βρείτε δημιουργώντας μια <a OpReport>αναφορά ανοίγματος</a>.
  }
  {
    Για να εισαγάγετε γρήγορα τα δικά σας παιχνίδια από διαδικτυακούς ιστότοπους, χρησιμοποιήστε το <b>Import my Lichess</b> ή <b>Import my chess.com</b> από το μενού <b>File</b>. Απλώς πληκτρολογήστε το όνομα χρήστη και μια ημερομηνία έναρξης για να κατεβάσετε τα παιχνίδια σας με πλήρη μεταδεδομένα.
  }
  {
    Στο <a GameList>λίστα παιχνιδιών</a> παράθυρο, πατήστε το αριστερό ή το δεξί κουμπί του ποντικιού στην επικεφαλίδα κάθε στήλης για να προσαρμόσετε το πλάτος της.
  }
  {
    Με το <a PInfo>πληροφορίες παίκτη</a> παράθυρο (απλώς κάντε κλικ στο όνομα ενός παίκτη στην περιοχή πληροφοριών του παιχνιδιού κάτω από την κύρια σκακιέρα του παραθύρου για να το ανοίξετε), μπορείτε εύκολα να ορίσετε το <a Searches Filter>φίλτρο</a> να περιέχει όλα τα παιχνίδια από έναν συγκεκριμένο παίκτη με ένα συγκεκριμένο αποτέλεσμα κάνοντας κλικ σε οποιαδήποτε τιμή που εμφανίζεται <red>σε κόκκινο κείμενο</red>.
  }
  {
    Όταν μελετάτε ένα άνοιγμα, μπορεί να είναι πολύ χρήσιμο να κάνετε ένα <a Searches Board>αναζήτηση στον πίνακα</a> με το <b>Πιόνια</b> ή <b>Αρχεία</b> επιλογή σε μια σημαντική θέση ανοίγματος, καθώς αυτό μπορεί να αποκαλύψει άλλα ανοίγματα που φτάνουν στην ίδια δομή πιονιού.
  }
  {
    Στην περιοχή πληροφοριών παιχνιδιού (κάτω από τη σκακιέρα), μπορείτε να πατήσετε το δεξί κουμπί του ποντικιού για να δημιουργήσετε ένα μενού για την προσαρμογή του. Για παράδειγμα, μπορείτε να κάνετε το scidCommunity να κρύψει την επόμενη κίνηση που είναι χρήσιμη για προπόνηση παίζοντας σε ένα παιχνίδι μαντεύοντας τις κινήσεις.
  }
  {
    Εάν κάνετε συχνά πολλές βάσεις δεδομένων <a Maintenance>συντήρηση</a> σε μια μεγάλη βάση δεδομένων, μπορείτε να κάνετε πολλές εργασίες συντήρησης ταυτόχρονα χρησιμοποιώντας το <a Maintenance Cleaner>καθαριστής</a>.
  }
  {
    Το παράθυρο <a PGN>PGN </a> διαθέτει κουμπιά γρήγορης πρόσβασης για να ανεβάσετε το τρέχον παιχνίδι σας στο <b>Lichess.org</b> ή στο <b>Chess.com</b>. Αυτό σας επιτρέπει να χρησιμοποιείτε άμεσα τις ισχυρές δυνατότητες ανάλυσης και κοινής χρήσης του κινητήρα που βασίζεται σε σύννεφο.
  }
  {
    Εάν έχετε μια μεγάλη βάση δεδομένων όπου τα περισσότερα παιχνίδια έχουν EventDate και θέλετε τα παιχνίδια με τη σειρά ημερομηνίας, εξετάστε το ενδεχόμενο <a Sorting>ταξινόμηση</a> κατά EventDate και στη συνέχεια Event αντί για Date and Event, καθώς αυτό θα σας βοηθήσει να κρατήσετε τα παιχνίδια στο ίδιο τουρνουά με διαφορετικές ημερομηνίες μαζί (υποθέτοντας ότι όλα έχουν την ίδια EventDate, φυσικά).
  }
  {
    Πριν <a Maintenance Twins> διαγράψετε τα δίδυμα παιχνίδια </a>, είναι καλή ιδέα να κάνετε <a Maintenance Spellcheck> ορθογραφικό έλεγχο</a> τη βάση δεδομένων σας, καθώς αυτό θα επιτρέψει στο scidCommunity να βρει περισσότερα δίδυμα και να τα επισημάνει για διαγραφή.
  }
  {
    <a Flags>Σημαίες</a> είναι χρήσιμα για τη σήμανση παιχνιδιών βάσης δεδομένων με χαρακτηριστικά που μπορεί να θέλετε να αναζητήσετε αργότερα, όπως δομή πιονιού, τακτικές κ.λπ. Μπορείτε να κάνετε αναζήτηση με σημαίες με <a Searches Header>αναζήτηση κεφαλίδας</a>.
  }
  {
    Για να βρείτε τα πιο σημαντικά παιχνίδια (με αντιπάλους με υψηλή βαθμολογία) που φτάνουν σε μια συγκεκριμένη θέση, ανοίξτε το παράθυρο <a Tree>tree</a> και από εκεί, ανοίξτε τη λίστα με τα καλύτερα παιχνίδια. Μπορείτε ακόμη και να περιορίσετε τη λίστα των καλύτερων παιχνιδιών ώστε να εμφανίζονται μόνο παιχνίδια με συγκεκριμένο αποτέλεσμα.
  }
  {
    Χρησιμοποιήστε το κουμπί <b>chessdb Engine Tree</b> στο παράθυρο <a PGN>PGN</a> για να συμβουλευτείτε τη βάση δεδομένων cloud <b>ChessDB.cn</b>. Περιέχει δισεκατομμύρια προαναλυμένες θέσεις και αξιολογήσεις υπολογιστή για σχεδόν οποιοδήποτε άνοιγμα.
  }
  {
    Ένας πολύ καλός τρόπος για να μελετήσετε ένα άνοιγμα χρησιμοποιώντας μια μεγάλη βάση δεδομένων παιχνιδιών είναι να ενεργοποιήσετε τη λειτουργία προπόνησης στο παράθυρο <a Tree>tree</a> και μετά να παίξετε ενάντια στη βάση δεδομένων για να δείτε ποιες γραμμές εμφανίζονται συχνά.
  }
  {
    Εάν έχετε ανοιχτές δύο βάσεις δεδομένων και θέλετε να δείτε στατιστικά <a Tree>tree</a> της πρώτης βάσης δεδομένων ενώ εξετάζετε ένα παιχνίδι από τη δεύτερη βάση δεδομένων, απλώς πατήστε το κουμπί <b>Lock</b> στο παράθυρο δέντρου για να το κλειδώσετε στην πρώτη βάση δεδομένων και μετά μεταβείτε στη δεύτερη βάση.
  }
  {
    Το <a Tmt>tournament finder</a> δεν είναι μόνο χρήσιμο για την εύρεση ενός συγκεκριμένου τουρνουά, αλλά μπορεί επίσης να χρησιμοποιηθεί για να δείτε σε ποια τουρνουά έχει συμμετάσχει πρόσφατα ένας συγκεκριμένος παίκτης ή να περιηγηθείτε στα κορυφαία τουρνουά που παίχτηκαν σε μια συγκεκριμένη χώρα.
  }
  {
    Υπάρχουν ορισμένα κοινά μοτίβα που ορίζονται στο παράθυρο αναζήτησης <a Searches Material> Υλικό/Μοτίβο </a> που μπορεί να σας φανούν χρήσιμα για τα ανοίγματα ή τη μελέτη στο μεσαίο παιχνίδι.
  }
  {
    Κατά την αναζήτηση μιας συγκεκριμένης υλικής κατάστασης στο παράθυρο αναζήτησης <a Searches Material> Υλικό/Μοτίβο </a>, είναι συχνά χρήσιμο να περιορίζετε την αναζήτηση σε παιχνίδια που ταιριάζουν για τουλάχιστον μερικές μισές κινήσεις, ώστε να εξαλειφθούν παιχνίδια όπου η κατάσταση αναζήτησης εμφανίστηκε μόνο για λίγο.
  }
  {
    Εάν φτάσετε σε ένα τελικό παιχνίδι με 7 ή λιγότερα κομμάτια, κάντε κλικ στο κουμπί <b>Table Base</b> στο παράθυρο <a PGN>PGN</a> για να λάβετε τέλεια ανάλυση από τις επιτραπέζιες βάσεις τέλους παιχνιδιού Lichess.
  }
  {
    Εάν έχετε μια σημαντική βάση δεδομένων που δεν θέλετε να τροποποιήσετε κατά λάθος, επιλέξτε <b>Μόνο για ανάγνωση...</b> από το μενού <b>File</b> αφού την ανοίξετε ή αλλάξτε τις άδειες αρχείων της ώστε να είναι μόνο για ανάγνωση.
  }
  {
    Εάν χρησιμοποιείτε το XBoard ή το WinBoard (ή κάποιο άλλο πρόγραμμα σκακιού που μπορεί να αντιγράψει μια θέση σκακιού με τυπική σημειογραφία FEN στο πρόχειρο) και θέλετε να αντιγράψετε την τρέχουσα θέση του σκακιού στο scidCommunity, ο πιο γρήγορος και εύκολος τρόπος είναι να επιλέξετε <b>Θέση αντιγραφής</b> από το μενού Αρχείο στο XBoard/WinBoard, στη συνέχεια <b>Επικόλληση του πίνακα έναρξης</b> από το μενού Επεξεργασία στο scidCommunity.
  }
  {
    Σε ένα <a Searches Header>αναζήτηση κεφαλίδας</a>, τα ονόματα παικτών/γεγονότων/ιστότοπων/γύρου δεν έχουν διάκριση πεζών-κεφαλαίων και ταιριάζουν οπουδήποτε σε ένα όνομα. Μπορείτε να επιλέξετε να κάνετε αναζήτηση μπαλαντέρ με διάκριση πεζών-κεφαλαίων (όπου "?" = οποιοσδήποτε μεμονωμένος χαρακτήρας και "*" = μηδέν ή περισσότεροι χαρακτήρες) εισάγοντας το κείμενο αναζήτησης "σε εισαγωγικά". Για παράδειγμα, πληκτρολογήστε "*BEL" (με τους χαρακτήρες εισαγωγικών) στο πεδίο τοποθεσίας για να βρείτε όλα τα παιχνίδια που παίζονται στο Βέλγιο αλλά όχι στο Βελιγράδι.
  }
  {
    Εάν θέλετε να διορθώσετε μια κίνηση σε ένα παιχνίδι χωρίς να χάσετε όλες τις κινήσεις που παίχτηκαν μετά από αυτό, ανοίξτε το παράθυρο <a Import>Import</a>, πατήστε το κουμπί <b>Επικόλληση τρέχοντος παιχνιδιού</b>, επεξεργαστείτε τη λανθασμένη κίνηση και μετά πατήστε <b>Import</b>.
  }
  {
    Εάν έχετε φορτώσει ένα αρχείο ταξινόμησης ECO, μπορείτε να μεταβείτε στη βαθύτερη θέση στο τρέχον παιχνίδι με το <b>Αναγνώριση ανοίγματος</b> στο μενού <b>Game</b> (συντόμευση: Ctrl+Shift+D).
  }
  {
    Μείνετε ενημερωμένοι με τα πιο πρόσφατα παιχνίδια από όλο τον κόσμο χρησιμοποιώντας <b>Λήψη TWIC Games</b> στο μενού <b>Εργαλεία</b>. Κατεβάζει αυτόματα και ανοίγει το πιο πρόσφατο εβδομαδιαίο PGN από το <b>The Week In Chess</b>.
  }
  {
    Εάν θέλετε να ελέγξετε το μέγεθος ενός αρχείου ή την ημερομηνία τελευταίας τροποποίησης πριν το ανοίξετε, χρησιμοποιήστε το <a Finder>File Finder</a> για να το ανοίξετε.
  }
  {
    Ενα <a OpReport>έκθεση έναρξης</a> είναι εξαιρετικό για να μάθετε περισσότερα για μια συγκεκριμένη θέση. Μπορείτε να δείτε πόσο καλά σκοράρει, αν οδηγεί σε συχνές σύντομες κληρώσεις και κοινά θέματα θέσης.
  }
  {
    Μπορείτε να προσθέσετε τα πιο συνηθισμένα σύμβολα σχολιασμού (!, !?, +=, κ.λπ.) στην τρέχουσα κίνηση ή θέση με συντομεύσεις πληκτρολογίου χωρίς να χρειάζεται να χρησιμοποιήσετε το <a Comment>πρόγραμμα επεξεργασίας σχολίων</a> -- για παράδειγμα, πληκτρολογήστε "!" στη συνέχεια το κλειδί Return για να προσθέσετε ένα "!" σύμβολο σχολιασμού. Δείτε τη σελίδα βοήθειας <a Moves>Εισαγωγή σκακιστικών κινήσεων</a> για λεπτομέρειες.
  }
  {
    Εάν περιηγείστε σε ανοίγματα σε μια βάση δεδομένων με το <a Tree>δέντρο</a>, μπορείτε να δείτε μια χρήσιμη επισκόπηση του πόσο καλά σκοράρει το τρέχον άνοιγμα πρόσφατα και μεταξύ παικτών με υψηλή βαθμολογία ανοίγοντας το παράθυρο Στατιστικά στοιχεία (συντόμευση: Ctrl+I).
  }
  {
    Μετά από ένα <a Searches>έρευνα</a>, μπορείτε εύκολα να περιηγηθείτε σε όλα τα παιχνίδια που ταιριάζουν κρατώντας πατημένο <b>Ctrl</b> και πατώντας το <b>Επάνω</b> ή <b>Κάτω</b> κλειδί για να φορτώσετε το προηγούμενο ή το επόμενο <a Searches Filter>φίλτρο</a> παιχνίδι.
  }
  {
    Τα Windows μπορούν να συνδεθούν ελέγχοντας τη σχετική καταχώρηση στο μενού επιλογών. Μπορείτε να σύρετε και να αποθέσετε τις καρτέλες από το ένα σημειωματάριο στο άλλο και να τις τοποθετήσετε κάνοντας δεξί κλικ στο γραφικό στοιχείο της καρτέλας.
  }
}
