# Copyright (C) 2025-2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later

# turkish.tcl
# Turkish translations for Scid.

proc setLanguage_T {} {

# File menu:
menuText T File "Dosya" 0
menuText T FileNew "Yeni..." 0 {Yeni bir Scid veritabanı oluşturun}
menuText T FileOpen "Açık..." 0 {Mevcut bir Scid veritabanını açın}
menuText T FileClose "Kapalı" 0 {Aktif Scid veritabanını kapatın}
menuText T FileFinder "Bulucu" 0 {Dosya Bulucu penceresini açın}
menuText T FileBookmarks "Yer imleri" 0 {Yer imleri menüsü}
menuText T FileBookmarksAdd "Yer İşareti Ekle" 0 \
  {Mevcut veritabanı oyununu ve konumunu işaretleyin}
menuText T FileBookmarksFile "Dosya Yer İşareti" 0 \
  {Mevcut oyun ve konum için bir yer imi dosyalayın}
menuText T FileBookmarksEdit "Yer İşaretlerini Düzenle..." 0 \
  {Yer imleri menülerini düzenleyin}
menuText T FileBookmarksList "Klasörleri Tek Liste Olarak Görüntüle" 0 \
  {Yer imi klasörlerini alt menüler olarak değil, tek bir liste olarak görüntüleyin}
menuText T FileBookmarksSub "Klasörleri Alt Menüler Olarak Görüntüle" 0 \
  {Yer imi klasörlerini tek bir liste olarak değil, alt menüler olarak görüntüleyin}
menuText T FileMaint "Bakım" 0 {Scid veritabanı bakım araçları}
menuText T FileMaintWin "Bakım Aralığı" 0 \
  {Scid veritabanı bakım penceresini aç/kapat}
menuText T FileMaintCompact "Kompakt Veritabanı..." 0 \
  {Kompakt veritabanı dosyaları, silinen oyunların ve kullanılmayan adların kaldırılması}
menuText T FileMaintClass "ECO-Sınıflandırma Oyunları..." 2 \
  {Tüm oyunların ECO kodunu yeniden hesaplayın}
menuText T FileMaintSort "Veritabanını Sırala..." 0 \
  {Veritabanındaki tüm oyunları sırala}
menuText T FileMaintDelete "Twin Games'i Sil..." 0 \
  {İkiz oyunları bulun ve silinecek şekilde ayarlayın}
menuText T FileMaintTwin "İkiz Checker Penceresi" 0 \
  {Twin checker penceresini aç/güncelle}
menuText T FileMaintName "Ad Yazımı" 0 {Ad düzenleme ve yazım araçları}
menuText T FileMaintNameEditor "Ad Düzenleyici" 0 \
  {Ad düzenleyici penceresini aç/kapat}
menuText T FileMaintNamePlayer "Oyuncu Adlarının Yazım Denetimi..." 11 \
  {Yazım denetimi dosyasını kullanarak oyuncu adlarında yazım denetimi yapın}
menuText T FileMaintNameEvent "Etkinlik Adlarının Yazım Denetimi..." 11 \
  {Yazım denetimi dosyasını kullanarak etkinlik adlarında yazım denetimi yapın}
menuText T FileMaintNameSite "Site Adlarının Yazım Denetimi..." 11 \
  {Yazım denetimi dosyasını kullanarak site adlarında yazım denetimi yapın}
menuText T FileMaintNameRound "Yazım Denetimi Turu Adları..." 11 \
  {Yazım denetimi dosyasını kullanarak yuvarlak adlarda yazım denetimi yapın}
menuText T FileReadOnly "Salt okunur..." 0 \
  {Geçerli veritabanını salt okunur olarak değerlendirerek değişiklikleri önleyin}
menuText T FileSwitch "Veritabanına Geç" 0 \
  {Farklı bir açık veritabanına geçiş yapın}
menuText T FileOpenLichessTournament "Açık Lichess Turnuvası" 0 {Canlı Lichess turnuvası yayın oyunlarını indirin ve açın}
menuText T FileImportLichess "Lichess'imi içe aktar" 0 {Lichess hesabınızdan oyunları içe aktarın}
menuText T FileImportChessCom "chess.com'umu içe aktar" 0 {Chess.com hesabınızdan oyunları içe aktarın}
menuText T FileExit "Çıkış" 1 {Scid'den çık}
menuText T FileMaintFixBase "Onarım tabanı" 0 {Bozuk bir tabanı onarmayı deneyin}

# Edit menu:
menuText T Edit "Düzenlemek" 0
menuText T EditAdd "Varyasyon Ekle" 0 {Oyundaki bu hamlenin bir varyasyonunu ekleyin}
menuText T EditDelete "Varyasyonu Sil" 0 {Bu hamlenin bir varyasyonunu silin}
menuText T EditFirst "İlk Değişikliği Yap" 5 \
  {Listede ilk sırada yer almak için bir varyasyonu tanıtın}
menuText T EditMain "Ana Hatta Varyasyonu Tanıtın" 21 \
  {Ana hat olacak bir varyasyonu tanıtın}
menuText T EditStrip "Şerit" 3 {Bu oyundaki yorumları veya varyasyonları kaldırın}
menuText T EditUndo "Geri al" 0 {Son oyun değişikliğini geri al}
menuText T EditRedo "Yinele" 0 {Son oyun değişikliğini yeniden yap}
menuText T EditStripComments "Yorumlar" 0 \
  {Bu oyundaki tüm yorumları ve ek açıklamaları kaldır}
menuText T EditStripCommentsNotAnnos "Yorumlar, ek açıklamalar değil" 0 \
  {Bu oyundaki yorumları kaldır, ancak ek açıklamaları (NAG'leri) koru}
menuText T EditStripVars "Varyasyonlar" 0 {Bu oyundaki tüm varyasyonları çıkarın}
menuText T EditStripAll "Yorumlar ve Varyasyonlar" 0 \
  {Bu oyundaki tüm yorumları, açıklamaları ve varyasyonları kaldırın}
menuText T EditStripBegin "Başlangıçtan itibaren hareket eder" 1 \
  {Oyunun başından itibaren şerit hareketleri}
menuText T EditStripEnd "Sona doğru hareket eder" 0 \
  {Striptiz oyunun sonuna doğru ilerliyor}
menuText T EditReset "Boş Klip Tabanı" 0 \
  {Klip tabanını tamamen boş olacak şekilde sıfırlayın}
menuText T EditCopy "Bu Oyunu Clipbase'e Kopyala" 0 \
  {Bu oyunu Clipbase veritabanına kopyalayın}
menuText T EditPaste "Son Clipbase Oyununu Yapıştır" 0 \
  {Aktif Clipbase oyununu buraya yapıştırın}
menuText T EditPastePGN "Pano metnini PGN oyunu olarak yapıştırın..." 18 \
  {Pano metnini PGN gösteriminde bir oyun olarak yorumlayın ve buraya yapıştırın}
menuText T EditNullMove "Boş Hareket" 0 {Boş bir hamle ekle (bir hamleyi atla)}
menuText T EditSetup "Başlangıç ​​Panosunu Ayarla..." 0 \
  {Bu oyunun başlangıç ​​pozisyonunu ayarlayın}
menuText T EditCopyBoard "Konumu Kopyala" 6 \
  {FEN gösterimindeki mevcut panoyu metin seçimine (pano) kopyalayın}
menuText T EditPasteBoard "Başlangıç ​​Panosunu Yapıştır" 12 \
  {Geçerli metin seçiminden (pano) başlangıç ​​panosunu ayarla}
menuText T ConfigureScid "Tercihler..." 0 {SCID için tüm seçenekleri yapılandırın}

# Game menu:
menuText T Game "Oyun" 0
menuText T GameNew "Yeni Oyun" 0 {Boş bir oyuna sıfırla}
menuText T GameFirst "İlk Oyunu Yükle" 5 {Filtrelenen ilk oyunu yükle}
menuText T GamePrev "Önceki Oyunu Yükle" 5 {Önceki filtrelenen oyunu yükle}
menuText T GameReload "Mevcut Oyunu Yeniden Yükle" 3 \
  {Yapılan değişiklikleri iptal ederek bu oyunu yeniden yükleyin}
menuText T GameNext "Sonraki Oyunu Yükle" 7 {Sonraki filtrelenen oyunu yükle}
menuText T GameLast "Son Oyunu Yükle" 8 {Son filtrelenen oyunu yükle}
menuText T GameRandom "Rastgele Oyunu Yükle" 8 {Rastgele filtrelenmiş bir oyun yükleyin}
menuText T GameNumber "Oyun Numarasını Yükle..." 5 \
  {Numarasını girerek bir oyun yükleyin}
menuText T GameReplace "Kaydet: Oyunu değiştir..." 6 \
  {Eski sürümü değiştirerek bu oyunu kaydedin}
menuText T GameAdd "Kaydet: Yeni Oyun Ekle..." 6 \
  {Bu oyunu veritabanına yeni bir oyun olarak kaydet}
menuText T GameDelete "Oyunu Sil" 0 {Mevcut oyunun bayrağını silmeyi aç / kapat}
menuText T GameDeepest "Açılışı Tanımlayın" 0 \
  {ECO kitabında listelenen en derin oyun pozisyonuna gidin}
menuText T GameGotoMove "Numarayı Taşı'ya Git..." 5 \
  {Mevcut oyunda belirli bir hamle numarasına git}
menuText T GameNovelty "Yenilik Bul..." 7 \
  {Bu oyunun daha önce oynanmamış ilk hamlesini bulun}
menuText T PlayTournament "Turnuva Oyna..." 0 \
    {Bir motor turnuvası oynayın}

# Search Menu:
menuText T Search "Aramak" 0
menuText T SearchQuickFind "Hızlı Bul..." 0 {Komutları, pencereleri, veritabanlarını, açıklıkları, motorları, tercihleri ​​ve yardımı arayın}
menuText T SearchReset "Filtreyi Sıfırla" 0 {Tüm oyunların dahil edilmesi için filtreyi sıfırlayın}
menuText T SearchResetAll "Tüm Açık Veritabanlarında Filtreleri Sıfırla" 0 {Her oyunu her açık veritabanının filtresine dahil et}
menuText T SearchNegate "Filtreyi Reddet" 0 {Yalnızca hariç tutulan oyunları içerecek şekilde filtreyi reddedin}
menuText T SearchCurrent "Mevcut Yönetim Kurulu..." 0 {Geçerli pano konumunu arayın}
menuText T SearchHeader "Başlık..." 0 {Başlık (oyuncu, etkinlik vb.) bilgilerine göre arama yapın}
menuText T SearchMaterial "Malzeme/Desen..." 0 {Malzeme veya tahta desenlerini arayın}
menuText T SearchMoves "Hareket ediyor..." 0 {Ana satırda bir dizi hamle arayın}
menuText T SearchCQL "CQL..." 0 {Chess Query Language sorgusuyla ara}
menuText T SearchComments "Yorumları Ara..." 0 {Oyunların yorumlarını mevcut filtrede arayın}
menuText T SearchUsing "Arama Dosyası Kullanılıyor..." 0 {SearchOptions dosyasını kullanarak arama yapın}

# Windows menu:
menuText T Windows "Windows" 0
menuText T WindowsComment "Yorum Düzenleyici" 0 {Yorum düzenleyiciyi aç/kapat}
menuText T WindowsGList "Oyun Listesi" 0 {Oyun listesi penceresini aç/kapat}
menuText T WindowsPGN "PGN Penceresi" 0 \
  {PGN (oyun gösterimi) penceresini aç/kapat}
menuText T WindowsPList "Oyuncu Bulucu" 2 {Oyuncu bulucuyu aç/kapat}
menuText T WindowsTmt "Turnuva Bulucu" 2 {Turnuva bulucuyu aç/kapat}
menuText T WindowsSwitcher "Veritabanı değiştirici" 0 \
  {Veritabanı Değiştirici penceresini aç/kapat}
menuText T WindowsMaint "Bakım Aralığı" 0 \
  {Bakım penceresini aç/kapat}
menuText T WindowsECO "EKO Tarayıcı" 0 {ECO Tarayıcı penceresini aç/kapat}
menuText T WindowsStats "İstatistik Penceresi" 0 \
  {Filtre istatistikleri penceresini aç/kapat}
menuText T WindowsTree "Ağaç Penceresi" 0 {Ağaç penceresini aç/kapat}
menuText T WindowsBook "Kitap Penceresi" 0 {Kitap penceresini aç/kapat}
menuText T WindowsCorrChess "Yazışma Penceresi" 0 {Yazışma penceresini aç/kapat}
menuText T WindowsGraph "Analiz Grafiği" 0 {Hareket sürelerini ve değerlendirmelerini içeren Grafik penceresini açın}
menuText T WindowsWebInterface "Web Arayüzü" 0 {Web arayüzünü başlatın ve web tarayıcınızda açın (temel klasörünüze ve son kullanılan veritabanlarına hizmet eder)}
menuText T WindowsWebStop "Web Arayüzünü Durdur" 1 {Web arayüzünü durdur}
menuText T WindowsPresentationBoard "Sunum Panosu" 0 {Bir projektör veya ikinci bir ekran için ana kartı takip eden yalnızca karttan oluşan bir pencereyi açın/kapatın}
menuText T WindowsPresentationFreeze "Sunum Panosunu Dondur" 0 {Sunum panosunu durdurun/devam ettirin, böylece seyirciler görmeden oyunda gezinebilirsiniz}
translate T PresentationFrozen {Dondurulmuş - sunum panosu takip etmiyor}

menuText T WindowsEPD "EPD Penceresi..." 0 {Bir EPD (konum dosyası) düzenleyici penceresi açın}

# EPD window:
translate T EpdPasteAnal {Yapıştırma Analizi}
translate T EpdSortOpcodes {Opcode'ları Sırala}
translate T EpdAddPosition {Pozisyon Ekle}
translate T EpdFindPos {Oyundaki Konumu Bul}
translate T EpdAnalPosition {Pozisyonları Analiz Edin...}
translate T EpdStripOpcodes {Opcode'ları soyun...}
translate T EpdAnnotateTime {Pozisyon başına saniye}
translate T EpdCountBestMoves {En iyi hamleleri sayın}
translate T EpdSaveLog {Sonuçları dosyaya kaydet}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate T EpdAnalysisTitle {EPD analizi}
translate T EpdAnalysisRunning {Başka bir EPD analizi zaten çalışıyor.}
translate T EpdAnalysisMinTime {Analiz süresi en az 1 saniye olmalıdır.}
translate T EpdAnalysisStartFailed {Analiz motoru başlatılamadı: %s}
translate T EpdAnalysisError {EPD analiz hatası: %s}
translate T EpdAnalysisStopped {Analiz durduruldu.}
translate T EpdAnalysisStopping {Durduruluyor...}
translate T EpdEngineNotStarted {motor aramayı başlatmadı}
translate T EpdEngineNoResult {motor sonuç vermedi}
translate T EpdSearchAlreadyRunning {bir arama zaten yürütülüyor}
translate T EpdNoEngineConfigured {hiçbir motor yapılandırılmadı}
translate T EpdOnlyUci {Yalnızca UCI motorları desteklenir}
translate T EpdEngineDisconnected {motor bağlantısı kesildi}
translate T EpdEngineNoAnswer {motor cevap vermedi}
translate T EpdDontSave {Kaydetme}
translate T EpdReadOnly {salt okunur}
translate T EpdAltered {değiştirilmiş}
translate T EpdNoMoves {hareket yok}
translate T positions {pozisyonlar}
translate T EpdDeleteRow {Satırı sil}
translate T EpdCloseWarning {Bu EPD dosyası değiştirildi.\nKaydetmek istiyor musunuz?}
translate T EpdDeletePosition {Pozisyonu Sil}
translate T EpdCopyRecord {Kaydı Kopyala}
translate T EpdPasteRecord {Kaydı Yapıştır}

# Tools menu:
menuText T Tools "Aletler" 0
menuText T ToolsConfigureEngines "Motorları Yapılandırma" 10 {Motorların yapılandırmasını yönetin}
menuText T ToolsEngineWindow "Motor Penceresi..." 0 {Bir satranç motoru penceresi açın}
menuText T ToolsCross "Çapraz tablo" 0 {Bu oyun için turnuva çapraz tablosunu göster}
menuText T ToolsFilterGraph "Rel. Grafiği Filtrele" 12 {Göreceli değerler için filtre grafiği penceresini aç/kapat}
menuText T ToolsAbsFilterGraph "Abs. Grafiği Filtrele" 7 {Mutlak değerler için filtre grafiği penceresini aç/kapat}
menuText T ToolsOpReport "Açılış Raporu" 0 {Mevcut pozisyon için bir açılış raporu oluşturun}
menuText T ToolsOpenBaseAsTree "Tabanı ağaç gibi aç..." 0   {Bir üs açın ve onu Ağaç penceresinde kullanın}
menuText T ToolsOpenRecentBaseAsTree "Son tabanı ağaç olarak aç" 0   {Yeni bir temel açın ve onu Ağaç penceresinde kullanın}
menuText T ToolsTracker "Parça Takipçisi"  6 {Parça Takipçisi penceresini açın}
menuText T ToolsTraining "Eğitim"  0 {Antrenman araçları (taktikler, açılışlar,...)}
menuText T ToolsPlayVsEngine "Motora Karşı Oyna"  0 {Satranç motoruna karşı oyun oyna}
menuText T ToolsTrainOpenings "Açılışlar"  0 {Bir repertuarla antrenman yapın}
menuText T ToolsTrainTactics "Taktikler"  0 {Taktikleri çöz}
menuText T ToolsTrainFindBestMove "En iyi hamleyi bul"  0 {En iyi hamleyi bul}
menuText T ToolsTrainFics "FICS'te oyna"  0 {freechess.org'da oynayın}
menuText T ToolsEngineTournament "Motor turnuvası"  0 {Satranç motorları arasında bir turnuva başlatın}
menuText T ToolsTimeAnalysis "Zaman Analizi" 0 {Mevcut oyunun saat zaman grafiğini göster}
menuText T ToolsBookTuning "Kitap ayarlama" 0 {Kitap ayarlama}
menuText T ToolsCtgConvert "CTG'yi OBR'ye dönüştür..." 0 {ChessBase CTG kitabını OpenBook Rich (.obr) kitabına dönüştürme}
menuText T ToolsOpeningBuilder "Builder'ı açıyoruz..." 0 {Açık oyuna tahta konumundan çalışılacak repertuar satırlarını ekleyin}
menuText T ToolsRapidAnnotate "Puan grafiğinden açıklama ekleyin" 0 {Motor puanı grafiğinin değerlendirmelerini ve açıklamalarını mevcut oyuna yazın (Ctrl+Shift+A)}
menuText T ToolsDownloadTWIC "TWIC Oyunlarını İndirin" 0 {En yeni The Week In Chess (TWIC) oyunlarını indirin}
menuText T ToolsConnectHardware "Donanımı Bağlayın" 8 {Harici donanımı bağlayın}

menuText T ToolsPInfo "Oyuncu Bilgileri"  0 \
  {Oyuncu Bilgileri penceresini aç/güncelle}
menuText T ToolsPlayerReport "Oyuncu Raporu..." 3 \
  {Oyuncu raporu oluştur}
menuText T ToolsRating "Derecelendirme Grafiği" 0 \
  {Mevcut oyun oyuncularının derecelendirme geçmişinin grafiğini çizin}
menuText T ToolsExpCurrent "Mevcut Oyunu Dışa Aktar" 8 \
  {Mevcut oyunu bir metin dosyasına yaz}
menuText T ToolsExpCurrentPGN "Oyunu PGN Dosyasına Aktar..." 15 \
  {Mevcut oyunu bir PGN dosyasına yaz}
menuText T ToolsExpCurrentHTML "Oyunu HTML Dosyasına Aktar..." 15 \
  {Mevcut oyunu bir HTML dosyasına yaz}
menuText T ToolsExpCurrentHTMLJS "Oyunu HTML ve JavaScript Dosyasına Aktar..." 15 {Mevcut oyunu bir HTML ve JavaScript dosyasına yaz}
menuText T ToolsExpCurrentRTF "Oyunu RTF Dosyasına Aktar..." 15 \
  {Geçerli oyunu, yorum biçimlendirmesini koruyarak bir RTF dosyasına yazın}
menuText T ToolsExpFilter "Tüm Filtre Oyunlarını Dışa Aktar" 1 \
  {Filtrelenen tüm oyunları bir metin dosyasına yaz}
menuText T ToolsExpFilterPGN "Filtreyi PGN Dosyasına Aktar..." 17 \
  {Filtrelenen tüm oyunları bir PGN dosyasına yazın}
menuText T ToolsExpFilterHTML "Filtreyi HTML Dosyasına Aktar..." 17 \
  {Filtrelenen tüm oyunları bir HTML dosyasına yazın}
menuText T ToolsExpFilterHTMLJS "Filtreyi HTML ve JavaScript Dosyasına Dışa Aktar..." 17 {Filtrelenen tüm oyunları bir HTML ve JavaScript dosyasına yazın}
menuText T ToolsExpFilterRTF "Filtreyi RTF Dosyasına Aktar..." 17 \
  {Filtrelenen tüm oyunları, yorum formatını koruyarak bir RTF dosyasına yazın}
menuText T ToolsExpFilterCB "Filtreyi ChessBase'e Aktar..." 17 \
  {Filtrelenen tüm oyunları yeni bir ChessBase veritabanına yazın}
menuText T ToolsImportOne "Bir PGN Oyununu İçe Aktar..." 0 \
  {PGN metninden bir oyunu içe aktarın}
menuText T ToolsImportFile "Oyunları PGN Dosyalarından İçe Aktar..." 7 {Oyunları PGN dosyalarından içe aktarın}
menuText T ToolsImportExportFolder "Bir Veritabanları Klasörünü İçe/Dışa Aktar..." 0 \
  {Bir klasördeki her PGN ve ChessBase dosyasını bir Scid veritabanına veya her Scid veritabanını bir ChessBase veritabanına dönüştürün}
menuText T DbImportLumbra "Lumbra Gigabase'i içe aktar" 7 {Lumbra'nın Gigabase'ini yeni veya açık bir veritabanına aktarın ve halihazırda sahip olduğu oyunları atlayın}
menuText T DbImportAjedrezCorr "Ajedrez Yazışmalarını İçe Aktar" 8 {Ajedrez Data yazışma oyunlarını, halihazırda sahip olduğu oyunları atlayarak yeni veya açık bir veritabanına indirin}
menuText T DbImportAjedrezOTB "Ajedrez OTB'yi içe aktar" 16 {Ajedrez Data'nın yerleşik oyunlarını yeni veya açık bir veritabanına indirin ve halihazırda sahip olduğu oyunları atlayın}
menuText T DbImportMillionBase "MillionBase'i içe aktar" 7 {Halihazırda sahip olduğu oyunları atlayarak MillionBase 3.45'i yeni veya açık bir veritabanına indirin}
menuText T ToolsDownloadManager "İndirme Yöneticisi..." 0 {Motorları, bulut motorlarını, veritabanlarını ve çalışmaları indirin}
menuText T FileImportRTF "RTF Oyununu İçe Aktar..." 0 \
  {ScidCommunity tarafından oluşturulan bir RTF dosyasından oyunu içe aktarın}
menuText T ToolsStartEngine1 "Motor 1'i çalıştırın" 13  {Motor 1'i çalıştırın}
menuText T ToolsStartEngine2 "Motor 2'yi çalıştırın" 13  {Motor 2'yi çalıştırın}
menuText T ToolsCaptureBoard "Mevcut Panoyu Yakala..." 5  {Geçerli panoyu resim olarak kaydedin.}

# Play menu
menuText T Play "Oynamak" 0
menuText T LichessPuzzles "Lichess Bulmacaları" 0 {Lichess bulmacalarını etkileşimli olarak çözün}
menuText T Woodpecker "Ağaçkakan Yöntemi" 0 {Taktikleri döngüler halinde eğitin: aynı set, her seferinde daha hızlı}

# --- Correspondence Chess
menuText T CCResign "İstifa etmek" 1 {İstifa (e-posta yoluyla değil)}
menuText T CCClaimDraw "Çekiliş Talebi" 6 {Hamle gönderin ve beraberlik talep edin (e-posta yoluyla değil)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText T Options "Seçenekler" 0
menuText T OptionsBoardGraphics "Kareler..." 0 {Kareler için dokuları seçin}
translate T OptionsBGW {Kareler için doku seçin}
translate T OptionsBoardGraphicsText {Beyaz ve siyah kareler için grafik dosyalarını seçin:}
menuText T OptionsBoardNames "Oyuncu İsimlerim..." 0 {Oyuncu adlarımı düzenle}
menuText T OptionsExport "Dışa aktarma" 0 {Metin dışa aktarma seçeneklerini değiştirme}
menuText T OptionsExportPGNText "PGN dosya metni" 0
menuText T OptionsExportHTMLText "HTML dosya metni" 0
menuText T OptionsFonts "Yazı tipleri" 0 {Yazı tiplerini değiştir}
menuText T OptionsFontsRegular "Düzenli" 0 {Normal yazı tipini değiştirin}
menuText T OptionsFontsMenu "Menü" 0 {Menü yazı tipini değiştirme}
menuText T OptionsFontsSmall "Küçük" 0 {Küçük yazı tipini değiştirin}
menuText T OptionsFontsTiny "Minik" 0 {Küçük yazı tipini değiştirin}
menuText T OptionsFontsFixed "Sabit" 0 {Sabit genişlikli yazı tipini değiştirme}
menuText T OptionsGInfo "Oyun Bilgileri" 0 {Oyun bilgisi seçenekleri}
menuText T OptionsLanguage "Dil" 0 {Menü dilini seçin}
menuText T OptionsMovesTranslatePieces "Parçaları çevir" 0 {Parçaların ilk harflerini çevir}
menuText T OptionsMovesHighlightLastMove "Son hamleyi vurgula" 0 {Son hamleyi vurgula}
menuText T OptionsMovesHighlightLastMoveDisplay "Kareyi Göster" 0 {Son hamleyi göster Vurgula}
menuText T OptionsMovesHighlightLastMoveWidth "Genişlik" 0 {Çizgi kalınlığı}
menuText T OptionsMovesHighlightLastMoveColor "Renk" 0 {Çizgi rengi}
menuText T OptionsMovesHighlightLastMoveArrow "Ok Göster" 0 {Vurgulu Bir Ok Göster}
menuText T OptionsMovesHighlightLastMoveNag "Açıklama sembollerini göster" 0
menuText T OptionsMovesHighlightLastMoveEval "Değerlendirme sembollerini göster" 0
menuText T OptionsMoves "Hareketler" 0 {Giriş seçeneklerini taşı}
menuText T OptionsGamelist "Oyun listesi" 0 {Oyun listesi seçenekleri}
menuText T OptionsMovesAnimate "Animasyon Süresi" 1 \
  {Hareketleri canlandırmak için kullanılan süreyi ayarlayın}
menuText T OptionsMovesDelay "Otomatik Oynatma Süresi Gecikmesi..." 1 \
  {Otomatik oynatma modu için zaman gecikmesini ayarlayın}
menuText T OptionsMovesCoord "Hareket Girişini Koordinat" 0 \
  {Koordinat tarzı hareket girişini kabul edin (ör. "g1f3")}
menuText T OptionsMovesSuggest "Önerilen Hareketleri Göster" 0 \
  {Taşıma önerisini aç/kapat}
menuText T OptionsShowVarPopup "Varyasyon penceresini göster" 0 {Bir varyasyon penceresinin görüntüsünü açma/kapatma}
menuText T OptionsRepetitionAlert "Tekrarlama uyarıları" 0 {Tekrarlanan bir pozisyon nasıl duyurulur}
menuText T OptionsRepetitionOff "Kapalı" 0 {Tekrarları duyurmayın}
menuText T OptionsRepetitionBanner "Afiş" 0 {Kendiliğinden kaybolan, engellenmeyen bir banner göster}
menuText T OptionsRepetitionDialog "Açılır iletişim kutusu" 0 {Kapatılması gereken kalıcı bir iletişim kutusu göster}
translate T RepetitionTwice {2 kat tekrarlama}
translate T RepetitionThreefold {Çekiliş - 3 Katlı Tekrar}
menuText T OptionsMovesSpace "Hareket numarasından sonra boşluk ekleyin" 0 {Hareket numarasından sonra boşluk ekleyin}
menuText T OptionsMovesEngineMoveNumbers "Motor Penceresinde sayıları taşıma" 0 {Motor Penceresinin satırlarında hareket numaralarını göster}
menuText T OptionsMovesLichess "Ek Açıklamalar İçin Lichess/ChessBase Formatı" 0 {Kare işaretleyiciler ve oklar için Lichess/ChessBase formatını kullanın}
menuText T OptionsMovesKey "Klavye Tamamlama" 0 \
  {Klavye taşımayı otomatik tamamlamayı açma/kapatma}
menuText T OptionsMovesShowVarArrows "Varyasyonlar için Okları Göster" 0 {Hareketleri varyasyonlarda gösteren okları açma/kapama}
menuText T OptionsMovesShowEngineVariationArrows "Motor Varyasyonları için Okları Göster" 0 {MultiPV modunda motor değişim çizgilerini gösteren açma/kapama okları}
menuText T OptionsMovesGlossOfDanger "Renk Kodlu Tehlike Parlatıcısı" 0 {Renk kodlu tehlike parlaklığını açma/kapama}
translate T OptionsGlistWheelRows {Tekerlek çentiği başına satır sayısı}
translate T OptionsMovesTreeDepth {Varsayılan Ağaç Penceresi Taşıma Derinliği}
translate T OptionsMovesEnginePvLength {Motor PV ekran uzunluğu}
translate T OptionsMovesEngineHistory {Motor arama geçmişini göster}
menuText T OptionsNumbers "Sayı Formatı" 0 {Sayı biçimini seçin}
menuText T OptionsTheme "Tema" 0 {Arayüzün görünümünü değiştirin}
menuText T OptionsWindows "Windows" 0 {Pencere seçenekleri}
menuText T OptionsSounds "Sesler" 2 {Taşıma duyurusu seslerini yapılandırma}
menuText T OptionsResources "Kaynaklar..." 0 {Kaynak dosyalarını ve klasörlerini seçin}
menuText T OptionsWindowsDock "Pencereleri yerleştirme" 0 {Pencereleri yerleştirme (yeniden başlatılması gerekiyor)}
menuText T OptionsQuickFindBar "Hızlı Bul Çubuğunu Göster" 5 {Ana pencerenin üst kısmındaki Hızlı Bul arama çubuğunu gösterin veya gizleyin}
menuText T OptionsWindowsSaveLayout "Düzeni kaydet" 0 {Düzeni kaydet}
menuText T OptionsWindowsRestoreLayout "Düzeni geri yükle" 0 {Düzeni geri yükle}
menuText T OptionsResetGeometry "Pencere Geometrisini Sıfırla" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText T OptionsLayoutDefault "1 (varsayılan)" 0
menuText T OptionsWindowsShowGameInfo "Oyun bilgilerini göster" 0 {Oyun bilgilerini göster}
menuText T OptionsWindowsAutoLoadLayout "İlk düzeni otomatik yükle" 0 {Başlangıçta ilk düzeni otomatik yükle}
menuText T OptionsECO "EKO Dosyası" 7 {ECO sınıflandırma dosyasını yükleyin}
menuText T OptionsSpell "Yazım Denetimi Dosyası" 11 \
  {Scid yazım denetimi dosyasını yükleyin}
menuText T OptionsTable "Tablo Tabanı Dizini" 10 \
  {Bir tablo tabanı dosyası seçin; dizinindeki tüm tablo tabanları kullanılacaktır}
menuText T OptionsRecent "Son Dosyalar" 0 {Dosya menüsünde görüntülenen son dosyaların sayısını değiştirme}
menuText T OptionsBooksDir "Kitap dizini" 0 {Açılış kitapları dizinini ayarlar}
menuText T OptionsTacticsBasesDir "Baz dizini" 0 {Taktik (eğitim) temel dizinini ayarlar}
menuText T OptionsPhotosDir "Fotoğraflar dizini" 0 {Fotoğraf tabanları dizinini ayarlar}
menuText T OptionsThemeDir "Tema(lar) Dosyası"  0 {GUI tema paketi dosyasını yükleyin}
translate T OptionsThemeOmarchy {Omarchy temasını takip edin}
menuText T OptionsSave "Kaydetme Seçenekleri" 0 "Save all settable options to the file $::optionsFile"
menuText T OptionsAutoSave "Çıkışta Otomatik Kaydetme Seçenekleri" 0 \
  {Scid'den çıkarken tüm seçenekleri otomatik kaydet}

# Help menu:
menuText T Help "Yardım" 0
menuText T HelpContents "İçindekiler" 0 {Yardım içeriği sayfasını göster}
menuText T HelpIndex "Dizin" 0 {Yardım dizini sayfasını göster}
menuText T HelpGuide "Hızlı Kılavuz" 0 {Hızlı kılavuz yardım sayfasını göster}
menuText T HelpHints "İpuçları" 0 {İpuçları yardım sayfasını göster}
menuText T HelpContact "İletişim Bilgileri" 1 {İletişim bilgileri yardım sayfasını göster}
menuText T HelpTip "Günün İpucu" 0 {Yararlı bir Scid ipucu göster}
menuText T HelpStartup "Başlangıç ​​Penceresi" 0 {Başlangıç ​​penceresini göster}
menuText T HelpAbout "Hakkında" 0 {ScidCommunity hakkında bilgiler}
menuText T UpdateCheck "Güncellemeleri Kontrol Et" 0 {ScidCommunity'nin yeni bir sürümünü kontrol edin}
translate T UpdateChecking "Güncellemeler kontrol ediliyor..."
translate T UpdateUpToDate "ScidCommunity'nin (%s) en son sürümünü çalıştırıyorsunuz."
translate T UpdateAvailable "ScidCommunity'nin yeni bir sürümü mevcut: %s\n\nŞu anda %s çalıştırıyorsunuz."
translate T UpdateDownloadInstall "İndir ve Yükle"
translate T UpdateViewRelease "Sürüm Notlarını Görüntüle"
translate T UpdateNotNow "Şimdi değil"
translate T UpdateCheckFailed "scidCommunity güncellemeleri kontrol edemedi. Lütfen internet bağlantınızı kontrol edip tekrar deneyin."
translate T UpdateInstallConfirm "scidCommunity %s indirilecek ve kurulacak.\n\nscidCommunity, indirme işlemi tamamlandığında kapanacak, ardından yükleyiciyi çalıştıracak."
translate T UpdateDownloading "ScidCommunity %s indiriliyor..."
translate T UpdateDownloaded "İndirildi %s"
translate T UpdateDownloadFailed "Güncellemenin indirilmesi başarısız oldu. Lütfen daha sonra tekrar deneyin."

# Toolbar tooltips:
menuText T RotateBoard "Tahtayı döndür" 0 {Tahtayı döndür}

# Game info box popup menu:
menuText T GInfoHideNext "Sonraki Hamleyi Gizle" 0
menuText T GInfoMaterial "Malzeme Değerlerini Göster" 0
menuText T GInfoFEN "FEN'i göster" 5
menuText T GInfoMarks "Renkli Kareleri ve Okları Göster" 5
menuText T GInfoWrap "Uzun Çizgileri Sar" 0
menuText T GInfoFullComment "Yorumun Tamamını Göster" 10
menuText T GInfoPhotos "Fotoğrafları Göster" 5
menuText T GInfoTBNothing "Masa tabanları: Hiçbir şey" 12
menuText T GInfoTBResult "Tablo Tabanları: Yalnızca Sonuç" 12
menuText T GInfoTBAll "Tablo Tabanları: Sonuç ve En İyi Hareketler" 19
menuText T GInfoDelete "Bu Oyunu Sil (Un)Sil" 4
menuText T GInfoMark "Bu Oyunu İşaretle (Kaldır)" 4
menuText T GInfoInformant "Bilgilendirici değerlerini yapılandırma" 0

# General buttons:
translate T QuickFindShortcutHint {Ctrl+K}
translate T QuickFindCatAll {Tüm}
translate T QuickFindCatCmd {Komutlar}
translate T QuickFindCatWin {Windows}
translate T QuickFindCatDb {Veritabanları}
translate T QuickFindCatChess {Oyunlar ve EKO}
translate T QuickFindCatPlay {Oyun ve Motorlar}
translate T QuickFindCatPref {Tercihler}
translate T QuickFindCatHelp {Yardım}
translate T QuickFindSecCmd {Komutlar ve Menüler}
translate T QuickFindSecWin {Pencereler ve Bölmeler}
translate T QuickFindSecDb {Veritabanları, Dosyalar ve Yer İmleri}
translate T QuickFindSecChess {Oyunlar, Oyuncular ve Açılışlar (ECO)}
translate T QuickFindSecPlay {Motorlar, Oyun ve Eğitim}
translate T QuickFindSecPref {Tercihler}
translate T QuickFindSecHelp {Yardım}
translate T QuickFindPrefixCmd {> Komutlar}
translate T QuickFindPrefixWin {kazanmak: Windows}
translate T QuickFindPrefixDb {db: Veritabanları}
translate T QuickFindPrefixEco {eko: Açılışlar}
translate T QuickFindPrefixPlayer {oyuncu: Oyuncular}
translate T QuickFindPrefixGame {oyun: Oyunlar}
translate T QuickFindPrefixEng {tur: Motorlar}
translate T QuickFindPrefixPref {tercih: Tercihler}
translate T QuickFindPrefixHelp {? Yardım}
translate T QuickFindViewList {Liste}
translate T QuickFindViewGrid {Izgara}
translate T QuickFindShowMore {Daha fazlasını göster (+%d)}
translate T QuickFindShowLess {Daha az göster}
translate T QuickFindSuggested {Önerilen}
translate T QuickFindScopedPrefixes {Kapsamlı Önekler}
translate T QuickFindRecentSearches {Son Aramalar}
translate T QuickFindClearHistory {Temizlemek}
translate T QuickFindNoHistory {Yeni arama yok}
translate T QuickFindNoResults {Eşleşen öğe yok}
translate T QuickFindCountAll {%d sonuçlar}
translate T QuickFindCountTop {Tepe %d ile ilgili %d}
translate T QuickFindEmptyHint {Eşleşme bulunamadı. Başka bir anahtar kelime deneyin veya kategoriyi değiştirin.}
translate T QuickFindFooterHint {↑↓ Gezin · Giriş Aç · Sekme Filtresi · Esc Kapat}
translate T QuickFindBadgeOpen {Açık}
translate T QuickFindFocusWindow {Odaklan veya göster}
translate T QuickFindOpenWindow {Pencereyi aç}
translate T QuickFindActive {Aktif}
translate T QuickFindSearchGamesFmt {Mevcut Veritabanında Oyun Ara: %s}
translate T QuickFindSearchGamesSub {Mevcut veritabanını filtreleyin ve Oyun Listesini açın}
translate T QuickFindUciEngine {UCI Motoru · Analizi başlat}
translate T QuickFindReasonPlayMode {Oynatma modu}
translate T QuickFindReasonNotRunning {Çalışmıyor}
translate T QuickFindReasonClipbase {Klip tabanı}
translate T QuickFindReasonReadOnly {Salt okunur}
translate T QuickFindReasonNoGame {Oyun yüklenmedi}
translate T QuickFindReasonEmptyDb {Veritabanını boşalt}
translate T QuickFindReasonUnavailable {Kullanılamıyor}

translate T LichessOpenExplore {Lichess OpenExplore}
translate T LichessTitle {Lichess Açılış Gezgini}
translate T LichessApiTokenReq {Lichess API Jetonu (gerekli):}
translate T LichessDatabase {Veritabanı:}
translate T LichessMasters {Ustalar}
translate T LichessGames {Lichess Oyunları}
translate T LichessPlayer {Oyuncu}
translate T LichessNumMoves {Hareket sayısı:}
translate T LichessTopGames {En iyi oyunlar:}
translate T LichessRecentGames {Son oyunlar:}
translate T LichessSinceYear {yıldan beri:}
translate T LichessUntilYear {yılına kadar:}
translate T LichessSinceMonth {(YYYY-AA) tarihinden bu yana:}
translate T LichessUntilMonth {(YYYY-AA) tarihine kadar:}
translate T LichessTimeControls {Zaman Kontrolleri}
translate T LichessRatingGroups {Derecelendirme Grupları}
translate T LichessPlayerName {Oyuncu kullanıcı adı:}
translate T LichessPlayerColor {Oyuncu rengi:}
translate T LichessWhite {Beyaz}
translate T LichessBlack {Siyah}
translate T LichessGameModes {Oyun Modları}
translate T LichessRated {derecelendirildi}
translate T LichessCasual {Gündelik}
translate T LichessTokenRequired {Bir Lichess API jetonu gereklidir.\n\nMart 2026 itibarıyla Lichess, Açılış Gezgini'ne erişmek için bir API jetonuna ihtiyaç duymaktadır. Lütfen jetonunuzu yukarıdaki "Lichess API Token" alanına girin.\n\nTokenınızı şu adreste oluşturabilirsiniz: https://lichess.org/account/oauth/token}
translate T LichessPlayerRequired {Lütfen Player veritabanı için bir Lichess kullanıcı adı girin.}
translate T LichessQuerying {Lichess Sorgulanıyor Explorer Açılıyor...}
translate T LichessFailedQuery {Lichess Açılış Gezgini sorgulanamadı:\n%s}
translate T LichessPositionNotFound {%s veritabanında konum bulunamadı.\n\nAPI şunu döndürdü:\n%s}
translate T LichessResultsTitle {Lichess Açılış Gezgini - %s Veritabanı}
translate T LichessSummaryInfo {Toplam: %s oyun |  Beyaz kazanır: %s (%s%%) |  Beraberlik: %s (%s%%) |  Siyah galibiyet: %s (%s%%)}
translate T LichessNoGamesFound {Bu pozisyona uygun oyun bulunamadı.}
translate T LichessMoves {Hareketler:}
translate T LichessColMove {Taşınmak}
translate T LichessColWhite {Beyaz}
translate T LichessColDraws {Beraberlik}
translate T LichessColBlack {Siyah}
translate T LichessColTotal {Toplam}
translate T LichessColWinPct {Kazanç%}
translate T LichessColAvgRating {Ort. Derecelendirme}
translate T LichessColECO {EKO}
translate T LichessColOpening {Açılış}
translate T LichessTopGamesTitle {En Popüler Oyunlar:}
translate T LichessRecentGamesTitle {Son Oyunlar:}
translate T LichessColWinner {Kazanan}
translate T LichessColWhiteRating {W.Değerlendirmesi}
translate T LichessColBlackRating {B.Derecelendirme}
translate T LichessColDate {Tarih}
translate T LichessLoadGameConfirm {%s vs %s oyunu (ID: %s) klip tabanına yüklensin mi?}
translate T LichessLoadGameTitle {Oyunu Yükle}
translate T LichessFetchGameFailed {%s oyunu getirilemedi:\n%s}
translate T LichessGameNotFound {%s oyunu Lichess'te bulunamadı.}
translate T LichessImportFailed {Oyun içe aktarılamadı:\n%s}
translate T LichessGameLoaded {Oyun, Clipbase'e başarıyla yüklendi.}

# Lichess Puzzles
translate T LichessPuzzlesTitle {Lichess Bulmacaları}
translate T LichessPuzzlesDailyTitle {Günlük Bulmaca}
translate T LichessPuzzlesQuerying {Lichess bulmacaları sorgulanıyor...}
translate T LichessPuzzlesFailed {Lichess bulmacaları sorgulanamadı:\n%s}
translate T LichessPuzzlesParseError {Bulmaca verileri ayrıştırılamadı}
translate T LichessPuzzlesLoadError {Bulmaca konumu yüklenemedi}
translate T LichessPuzzlesSolve {Sıra sende! En iyi hamleyi bulun.}
translate T LichessPuzzlesCorrect {İyi hamle!}
translate T LichessPuzzlesWrong {Hareket bu değil; başka bir şey deneyin.}
translate T LichessPuzzlesBestMove {En iyi hamle!  Devam etmek...}
translate T LichessPuzzlesSolved {Bulmaca çözüldü! Tebrikler!}
translate T LichessPuzzlesPlaying {Bulmaca çözmek...}
translate T LichessPuzzlesStop {Durmak}
translate T LichessPuzzlesNew {Yeni Bulmaca}
translate T LichessPuzzlesHint {Bir İpucu Alın}
translate T LichessPuzzlesViewSolution {Çözümü Görüntüle}
translate T LichessPuzzlesHintMsg {%s'deki parçaya bakın.}
translate T LichessPuzzlesSolutionMsg {Çözüm:\n%s}
translate T LichessPuzzlesDifficulty {Zorluk:}
translate T LichessPuzzlesDiffEasiest {Çok kolay}
translate T LichessPuzzlesDiffEasier {Kolay}
translate T LichessPuzzlesDiffNormal {Normal}
translate T LichessPuzzlesDiffHarder {Zor}
translate T LichessPuzzlesDiffHardest {Çok zor}
translate T LichessPuzzlesColor {Şu şekilde oynayın:}
translate T LichessPuzzlesNextColor {Sonraki bulmaca rengi:}
translate T LichessPuzzlesSideToMove {Taşınacak taraf}
translate T LichessPuzzlesSolvedTitle {Bulmaca Çözüldü!}
translate T LichessPuzzlesTheme {Tema:}
translate T LichessPuzzlesMix {Sağlıklı karışım}
translate T LichessPuzzlesId {Bulmaca Kimliği}
translate T LichessPuzzlesPlays {Oynatmalar}
translate T LichessPuzzlesThemes {Temalar}
translate T LichessPuzzlesPerf {Tip}
translate T LichessPuzzlesClock {Saat}
translate T LichessPuzzlesRated {derecelendirildi}
translate T LichessPuzzlesGame {Oyun}
translate T LichessPuzzlesNoNew {Bu ayarlar için yeni bulmaca bulunamadı.\n\nTemayı, zorluğu veya bulmaca rengini değiştirmeyi deneyin.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate T ObuilderTitle {Oluşturucuyu Açma}
translate T ObuilderIntro {Açık oyuna tahta pozisyonundan itibaren çalışılması gereken temel hatları ekler. Bir oyun veri tabanı hamleleri verir: Güçlü oyuncular sizinkileri seçer, karşılaşmanız muhtemel olanlar ise rakibinizinkidir. Lichess bulutunun motor değerlendirmeleri bunları kontrol eder ve her satırın nerede bittiğine karar verir. Zaten oyunda olan hamleler kalır.}
translate T ObuilderRepertoire {Repertuvar}
translate T ObuilderLevel {Kapsam}
translate T ObuilderLevelTip {Dosyanın rakibin yanıtlarından kaç tanesini kapsadığı. Hareketlerinizi seçmez: Rakiplerinizin ortalama Elo'su ve stili seçer. Hızlı hazırlık: Maçtan önce gözden geçirilecek birkaç satır. Kulüp: Cevaplar en sık karşılandı. Turnuva: Çalışılacak ve oynanacak bir dosya. Ansiklopedik: nadir yanıtlar da. Her seçim Gelişmiş alanları doldurur.}
translate T ObuilderLevelDesc_quick {Oyundan önce gözden geçirilecek yalnızca ana yanıtlar: %s satıra kadar, %s derine doğru hareket eder}
translate T ObuilderLevelDesc_club {En sık karşılaşacağınız yanıtlar: %s satıra kadar, %s derine doğru hareket eder}
translate T ObuilderLevelDesc_tournament {Ayrıca daha az yaygın yanıtlar sayesinde daha az rakip sizi şaşırtabilir: %s satıra kadar, %s derine doğru hareket eder}
translate T ObuilderLevelDesc_encyclopedic {Neredeyse çalınan her şey, nadir yanıtlar da: %s satıra kadar, %s derine doğru hareket eder}
translate T ObuilderLevel_quick {Hızlı hazırlık}
translate T ObuilderLevel_club {Kulüp}
translate T ObuilderLevel_tournament {Turnuva}
translate T ObuilderLevel_encyclopedic {Ansiklopedik}
translate T ObuilderCustom {Gelenek}
translate T ObuilderOppElo {Rakiplerinizin ortalama Elo'su}
translate T ObuilderOppEloHelp {Daha güçlü oyuncularla da tanışacak mısın? Elo'yu değil Kapsamı Artırın.}
translate T ObuilderOppEloTip {Beklediğiniz rakiplerin ortalama puanı: bir etkinlik için o etkinliğin; aksi takdirde geçen yılki rakiplerinizin durumu. Her iki tarafa da karar verir. Cevapları, 200 puan dahilindeki rakiplerin son oyunlarına göre değerlendiriliyor; bunlar ne kadar az olursa, tüm veritabanı o kadar fazla sayılır. Hareketleriniz en az bu derecelendirmeye sahip oyuncular tarafından seçilen hamlelerdir (2400'den itibaren: en az 2400, bunun üzerinde oyun sayısı çok azdır). Dosya daha güçlü rakiplere karşı da geçerli: ortalama rakiplere göre daha az sıklıkta bırakıyorlar. 0 = her rakip.}
translate T ObuilderStyle {Hareketlerinizin tarzı}
translate T ObuilderStyle_main {Ana hatlar}
translate T ObuilderStyleDesc_main {Güçlü oyuncuların en çok oynadığı hamleler}
translate T ObuilderStyleTip_main {Her hamlenizde, tarafınızın en azından rakibinizin Elo'suna göre derecelendirildiği oyunlarda en sık oynanan hamle (Gelişmiş: Benim hamlelerim için Minimum Elo).}
translate T ObuilderStyle_trending {Trend olan}
translate T ObuilderStyleDesc_trending {Güçlü oyuncuların son yıllarda en çok tercih ettiği şey}
translate T ObuilderStyleTip_trending {Son yılların güçlü oyuncu oyunları arasında en yüksek paya sahip hamle (İleri Düzey: Son yıllar).}
translate T ObuilderStyle_sidelines {Kenarlar}
translate T ObuilderStyleDesc_sidelines {Daha az oynanan ama sağlam hareketler: Rakibi şaşırtıyorlar}
translate T ObuilderStyleTip_sidelines {Oyunların %2-15'inin en az ana hamle kadar iyi olduğu bir hamle: bulut değerlendirmesine göre (en iyinin 0,3'ü içinde) bir tane olduğunda, aksi takdirde yeşil veya ! / !? kitap hamlesi, aksi takdirde oyun sayısına ve yüksek performansa göre düzeltilmiş bir puan.}
translate T ObuilderStyle_sharp {Keskin}
translate T ObuilderStyleDesc_sharp {Karmaşık konumlar ve belirleyici sonuçlar}
translate T ObuilderStyleTip_sharp {Az sayıda beraberlik ve en az %45 puan; zıt kanatlarda rok yapan krallar onun lehine sayılır.}
translate T ObuilderStyle_gambits {Kumar}
translate T ObuilderStyleDesc_gambits {Girişim ve gelişim için verilen materyal}
translate T ObuilderStyleTip_gambits {En çok oynanan devam oyununda sizin tarafınız birkaç yarım hamle içinde en az bir piyon geridedir; yine de en az %42 puan almalı ve bulut değerlendirmesine göre -0,7'den daha kötü olmamalıdır.}
translate T ObuilderStyle_solid {Sağlam}
translate T ObuilderStyleDesc_solid {Sessiz pozisyonlar, takaslar ve az risk}
translate T ObuilderStyleTip_solid {Çok sayıda beraberlik, en az %48'lik bir skor ve birkaç yarım hamlede taşların değiştirilmesi.}
translate T ObuilderStyleFallback {%s konumlarında stil hiçbir hareket bulamadı: Burada ana çizgiler kullanıldı.}
translate T ObuilderSources {Kaynaklar}
translate T ObuilderDatabase {Referans veritabanı}
translate T ObuilderDatabaseTip {İstatistiklerin geldiği oyunlar. Açık bir Ağaç penceresinin veritabanı ilk olarak seçilir.}
translate T ObuilderDatabaseHelp {Temel: Her hareket ve yüzde oyunlardan gelir. Ne kadar büyük ve yeni olursa o kadar iyidir.}
translate T ObuilderBook {Kitap}
translate T ObuilderBookTip {Bir OpenBook Rich (.obr) kitabı hamleleri değerlendirir: kırmızı ve ? /?! olanlar asla seçilmez, yeşil ve ! / !? olanlar Kenar Hatları için ses sayılır. Herhangi bir kitap, Polyglot (.bin) da veritabanında oyun bulunmayan bir satırın son hamlesini verir.}
translate T ObuilderNoBook {Kitap yok}
translate T ObuilderOtherBook {Diğer...}
translate T ObuilderNoBookHint {Oyunlar ve bulut değerlendirmesi tek başına karar verir. Best, iyi ve kötü hamleleri işaretleyen bir ChessBase .ctg kitabıdır (Araçlar: CTG'yi OBR'ye dönüştürün); biri olmadan Elo2400.bin programıyla birlikte gelir.}
translate T ObuilderObrHint {Kötü olarak işaretlediği hamleler asla seçilmez, iyi olarak işaretlediği hamleler ise sağlam kenar hareketleri olarak sayılır.}
translate T ObuilderBinHint {Veritabanında oyun bulunmayan bir satırı sonlandırır: Elo2400.bin, 2400'den fazla oyuncunun seçtiği şeyle. En iyisi, iyi ve kötü hamleleri de işaretleyen bir ChessBase .ctg kitabıdır: Araçlar: CTG'yi OBR'ye dönüştürün.}
translate T ObuilderBookMove {kitap}
translate T ObuilderCloudEval {Lichess bulut değerlendirmesi}
translate T ObuilderCloudEvalHelp {Bir motorun Yan Hatlar, Gambitler ve her hattın sonu hakkındaki görüşü. Pozisyonlar (FEN) lichess.org'a gönderilir.}
translate T ObuilderCloudEvalTip {Ücretsiz ve hesap olmadan. Kenar Hatları ve Gambitlerin kalitesi için, her satırın sonunda bir değerlendirme sembolü ve veritabanında oyun bulunmayan son hamleniz için kullanılır. Derin pozisyonlar çoğunlukla eksiktir; bir ağ olmadan dosya yine de oluşturulur.}
translate T ObuilderEvalDown {Lichess yanıt vermedi: dosya bulut değerlendirmesi olmadan oluşturuldu.}
translate T ObuilderEvalMove {bulut değerlendirmesi}
translate T ObuilderReplyStats {Her yanıtın ne sıklıkta oynatıldığını yazın}
translate T ObuilderReplyStatsHelp {Yalnızca rakibin birden fazla yanıtı olduğu durumlarda, örneğin: 3.Fc4 {Af6 %52, Bc5 %43 (52919 oyun)}}
translate T ObuilderReplyStatsTip {Yanıtlardan önceki yorum, her birinin ne sıklıkta oynandığını bir bakışta size bildirir. Sayılar, Ağaç penceresinde olduğu gibi, derleme gününde tüm veritabanının sayılarıdır; Sıra şu şekildedir; ilk önce büyük ihtimalle bugün rakiplerinizden gelen yanıtlar (bkz. onların Elo'su): Geçmişte daha çok oynanan bir yanıtı geride bırakan yanıt "yakın zamanda önde" diyor. Daha temiz bir gösterim için (örneğin, dosya bir maskeye girecekse) bunu kapatın.}
translate T ObuilderAdvanced {Gelişmiş}
translate T ObuilderOpt_pCutoff {Olasılık eşiği}
translate T ObuilderOptHelp_pCutoff {Rakibin yanıtı yalnızca başlangıç ​​pozisyonundaki oyunların en azından bu payı buna ulaşırsa dahil edilir. Daha düşük = daha büyük dosya.}
translate T ObuilderOptTip_pCutoff {Pay yalnızca rakibin seçimlerini sayar: kendi hamleleriniz onu azaltmaz. Hızlı hazırlığın değeri birkaç kısa satırdır; Turnuva bir turnuva oyuncusunun dosyasıdır.}
translate T ObuilderOpt_minGames {Asgari oyunlar}
translate T ObuilderOptHelp_minGames {Daha az oyunda oynanan bir cevap girmiyor: bir alışkanlığı tesadüfen ayırt edemeyecek kadar az.}
translate T ObuilderOptTip_minGames {Referans veri tabanının tamamında sayıldı. En çok oynanan yanıt bir istisnadır: Çizgi, hamleleriniz için minimum oyunlara kadar devam eder.}
translate T ObuilderOpt_minGamesMine {Hareketleriniz için minimum oyunlar}
translate T ObuilderOptHelp_minGamesMine {Hareketlerinizden biri ancak güçlü oyuncuların onu en az bu kadar çok kez oynaması durumunda adaydır. Daha az oyunla bir hat durur.}
translate T ObuilderOptTip_minGamesMine {Güçlü oyuncuların oyunları arasında herhangi bir hareket olmazsa veritabanındaki tüm oyunlar kullanılır.}
translate T ObuilderOpt_maxPly {Maksimum derinlik}
translate T ObuilderOptHelp_maxPly {Başlangıç ​​pozisyonunun ötesinde yarım hareketler.}
translate T ObuilderOptTip_maxPly {Sıra size geldiğinde duran bir çizgi yine de sondaki hamlenizi alır.}
translate T ObuilderOpt_maxLines {Maksimum satırlar}
translate T ObuilderOptHelp_maxLines {Satır sayısında bir sınır: en olası olanlar tutulur.}
translate T ObuilderOptTip_maxLines {Çizgiler ilk önce en olası pozisyondan büyütülür, böylece başlık, nerede olurlarsa olsunlar en nadir olanları keser.}
translate T ObuilderOpt_maxReplies {Pozisyon başına yanıtlar}
translate T ObuilderOptHelp_maxReplies {Her pozisyon için en fazla kaç rakip cevap verir.}
translate T ObuilderOptTip_maxReplies {En çok oynanan yanıtlar ilk sırada gelir.}
translate T ObuilderOpt_myAlternatives {Alternatifleriniz}
translate T ObuilderOptHelp_myAlternatives {Tarafınız için ana hamlenizin yanında ikinci seçimler.}
translate T ObuilderOptTip_myAlternatives {0 = yalnızca bir hareket. Bir alternatif, olasılığı aşağıdaki ağırlıkla çarpılarak başlar, dolayısıyla çizgileri daha kısadır.}
translate T ObuilderOpt_altFactor {Alternatiflerin ağırlığı}
translate T ObuilderOptHelp_altFactor {0 ile 1 arasında: İkinci tercihlerinizin satırları ne kadar düşük olursa o kadar kısa olur.}
translate T ObuilderOptTip_altFactor {Bir alternatifin olasılığı, pozisyonun olasılığı çarpı bu ağırlıktır.}
translate T ObuilderOpt_theoryElo {Hareketlerim için minimum Elo}
translate T ObuilderOptHelp_theoryElo {Hareketleriniz en az bu puana sahip oyuncuların oyunlarından seçilir. 0 = rakiplerinizin Elo'su.}
translate T ObuilderOptTip_theoryElo {0 ile rakiplerinizin 2400'e kadar olan ortalama Elo'sunu takip eder. Karşılaştığınız oyunculardan daha güçlü oyunculardan öğrenmek için bir sayı yazın.}
translate T ObuilderOpt_trendYears {Son yıllar}
translate T ObuilderOptHelp_trendYears {Rakibin yanıtları ve Trend tarzı açısından son yılların kaç tanesi güncel sayılır.}
translate T ObuilderOptTip_trendYears {Cari yıldan geriye doğru sayıldı. Moda değişiyor: Yirmi yıl önce yaygın olan bir yanıta bugün pek rastlanmayabilir.}
translate T ObuilderOpt_modelGames {Modeli oyunlar}
translate T ObuilderOptHelp_modelGames {Her satırı, sizin tarafınızdan kazanılan, öğrenebileceğiniz bir oyunla bitirir (hiçbir galibiyetin çok değerli olmadığı bir beraberlik).}
translate T ObuilderOptTip_modelGames {Tercih edilenler, her şeyden önce kendi tarafınızda ve çok daha zayıf olmayan ve son yıllardaki bir rakibe karşı güçlü oyunculardır. Kaybedilen bir oyun asla gösterilmez.}
translate T ObuilderOpt_extendMain {Satırlara devam et}
translate T ObuilderOptHelp_extendMain {Eşiğin altında bir çizgi durmak yerine en çok çalınan yanıtla devam eder.}
translate T ObuilderOpt_extendFloor {Çizgiler ne kadar devam ediyor}
translate T ObuilderOptHelp_extendFloor {Bir çizgi eşiğin altına doğru gidiyor ve olasılığı en azından eşiğin bu kadarı kadar.}
translate T ObuilderOptTip_extendFloor {Nadir çizgiler ona daha yakın başlar ve ana olanlardan daha erken biter. Daha yüksek = daha kısa çizgiler; 0 = maksimum derinliğe kadar.}
translate T ObuilderOptTip_extendMain {Eşik daha sonra dosyanın nereye dallanacağına karar verir; çizgiler bir süre devam ederse, olasılıkları da o kadar artar.}
translate T ObuilderCriticals {Nadir ama tehlikeli yanıtlar ekleyin}
translate T ObuilderCriticalsHelp {Tuzaklar, doğal yanıtınızın çözemediği hareketler, cezalandırılacak hatalar: "Zor" veya "Hata" olarak işaretlenmiş kısa bir çizgi}
translate T ObuilderCriticalsTip {Bir tuzak (bunu oynayan, kendi puanının üzerinde puan alır), doğal yanıtınızın başarısız olduğu bir yanıt, yalnızca tek bir iyi yanıtı olan bir yanıt veya cezalandırılmaya değer bir hata (hızlı, bariz olmayan bir galibiyet veya keskin bir pozisyon). Son ikisinin bulut değerlendirmesine ihtiyacı var.}
translate T ObuilderCritTrap {Zor: oyuncuları kendi reytinglerinin üzerinde %s Elo puanı alıyor}
translate T ObuilderCritNatural {Zor: doğal %s puanları %s%%, %s %s%%}
translate T ObuilderCritOnly {Zor: yalnızca %s tutar}
translate T ObuilderCritError {Hata: cezalandır (%s)}
translate T ObuilderRareLevel {Sizin seviyenizde nadir: %s%% son oyunların %s-%s, %s%% tüm oyunların}
translate T ObuilderRareNow {Şimdi nadir: %s%% son oyunların, %s%% tüm oyunların}
translate T ObuilderStyled {Tarz: %s}
translate T ObuilderRefMain {Ana hatlar: %s%%, %s oyunlar}
translate T ObuilderRefBest {Motorun en iyisi: %s, %s derinlikteki bir sonraki hamleden önce %s}
translate T ObuilderRefOtb {Genel olarak en iyisi: puanlar %s%% diğer hamlelerle karşılaştırıldığında oyuncuların reytinglerinin tahmin ettiğinden daha fazla (%s oyunlar)}
translate T ObuilderBuild {İnşa etmek}
translate T ObuilderSearching {Veritabanında arama yapılıyor...}
translate T ObuilderProgress {Konumlar: %s, satırlar: %s}
translate T ObuilderCancelled {İptal edildi: oyuna hiçbir şey eklenmedi}
translate T ObuilderMoved {Pano yapım sırasında değişti: oyuna hiçbir şey eklenmedi}
translate T ObuilderSummary {Şimdi oyunda: %s çizgiler, %s hamleler, %s derin yarım hamleler}
translate T ObuilderFromStart {Başlangıç ​​pozisyonundan}
translate T ObuilderGames {%s oyun}
translate T ObuilderAhead {yakın zamanda %s öncesinde}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate T WoodpeckerTitle {Ağaçkakan Yöntemi}
translate T WoodpeckerColName {Ayarlamak}
translate T WoodpeckerColExercises {Egzersizler}
translate T WoodpeckerColCycle {Döngü}
translate T WoodpeckerColProgress {Bu döngü}
translate T WoodpeckerColLast {Son oturum}
translate T WoodpeckerColDays {Günler}
translate T WoodpeckerColTime {Çözme zamanı}
translate T WoodpeckerColResults {çözüldü/başarısız oldu}
translate T WoodpeckerColPct {Gol}
translate T WoodpeckerColDate {Tarih}
translate T WoodpeckerColDuration {Süre}
translate T WoodpeckerColPoints {Puanlar}
translate T WoodpeckerNew {Yeni set...}
translate T WoodpeckerOpenDatabase {Bulmaca Veritabanını Aç}
translate T WoodpeckerTrain {Tren}
translate T WoodpeckerEvaluate {Değerlendirmek...}
translate T WoodpeckerStats {İstatistikler}
translate T WoodpeckerDelete {Silmek}
translate T WoodpeckerContinue {Devam et (Giriş)}
translate T WoodpeckerSessionOptions {Oturum}
translate T WoodpeckerAutoPause {Her egzersizden sonra duraklayın}
translate T WoodpeckerNoIdlePause {Boştayken duraklamayın (saat çalışmaya devam eder)}
translate T WoodpeckerPausedAfter {Egzersizden sonra ara verildi. Çözümde ilerleyin ve ardından Devam (Enter) tuşuna basın.}
translate T WoodpeckerPause {Duraklat}
translate T WoodpeckerResume {Sürdürmek}
translate T WoodpeckerEnd {Oturumu sonlandır}
translate T WoodpeckerNoSets {Henüz set yok: Scid'deki bulmacalarla başlamak, Lichess'dan daha fazlasını indirmek veya bir PGN kitabı kullanmak için Yeni set'e basın.}
translate T WoodpeckerUnrated {%d / %d egzersizlerin hiçbirinde ! / !! puanlar: Bu bonusları kazanmak için seti değerlendirin (önceki oturumlar da yeniden puanlanır).}
translate T WoodpeckerCycleOver {%d döngüsü tamamlandı. %s'a kadar dinlenin, ardından yarım günle bir sonraki döngü başlar.}
translate T WoodpeckerCycleLine {Döngü %d: %d/%d tamamlandı, %d gün planlandı, son tarih %s.}
translate T WoodpeckerQuotaLine {Bugün: %d / %d alıştırmalar.}
translate T WoodpeckerQuotaRaised {Biraz geridesiniz: bugünün hedefi %d yerine %d.}
translate T WoodpeckerDeadlineMoved {Aradan sonra son tarih %d gün kaydırılarak %s'e kaydırıldı; günlük hedef %d'dir.}
translate T WoodpeckerOverStretch {Döngü planlanan uzunluğunun iki katına ulaştı: son tarih %s'da kaldı ve günlük hedef %d'dir.}
translate T WoodpeckerDeleteAsk {"%s" kümesi veritabanı ve istatistikleriyle birlikte silinsin mi?}
translate T WoodpeckerNewTitle {Yeni Ağaçkakan seti}
translate T WoodpeckerName {İsim}
translate T WoodpeckerFromLichess {Lichess'dan Bulmacalar}
translate T WoodpeckerFromPuzzles {Scid'e dahil bulmacalar (derecelendirilmiş Lichess bulmacalar)}
translate T WoodpeckerAdvanced {Gelişmiş}
translate T WoodpeckerUseLichess {Dahil edilen setler yerine Lichess'dan bulmacalar alın}
translate T WoodpeckerPicking {Bulmacaları seçiyorum...}
translate T WoodpeckerShortAsk {Sadece %d arasında %d İstenilen bulmacalar Scid'in içerdiği bulmacalar arasında sizin seviyenizde bırakılmıştır.

Diğerini indir %d Lichess'ten mi?

Hayır: Bulunan bulmacalarla set oluşturulur.}
translate T WoodpeckerNoPuzzles {Bu seviye, tema ve taraf için hiçbir bulmaca kalmadı.}
translate T WoodpeckerCount {Egzersizler}
translate T WoodpeckerDifficulty {Zorluk}
translate T WoodpeckerTheme {Tema}
translate T WoodpeckerThemeMix {Karışık (önerilir)}
translate T WoodpeckerColor {Taraf}
translate T WoodpeckerColor_both {İkisi birden}
translate T WoodpeckerColor_white {Beyaz}
translate T WoodpeckerColor_black {Siyah}
translate T WoodpeckerToken {Lichess jetonu}
translate T WoodpeckerFromFile {PGN veya Scid veritabanı (örneğin bir kitap)}
translate T WoodpeckerFileHelp {Bir kurulum pozisyonundan başlayan her oyun bir alıştırma haline gelir: Ana çizgisi çözümdür, varyasyonlar göz ardı edilir. Yazarın! Ve !! tutulur.}
translate T WoodpeckerDays1 {İlk döngü (günler)}
translate T WoodpeckerRestDays {Döngüler (günler) arasında dinlenme}
translate T WoodpeckerDaysHelp {Daha sonraki her döngü bir öncekinin günlerinin yarısını alır: amaç her döngüde çözüm süresini yarıya indirmektir.}
translate T WoodpeckerLoad {Yaklaşık %d, %d gün boyunca günde bir egzersiz yapar.}
translate T WoodpeckerLoadOneDay {Bir günde tüm %d egzersizler.}
translate T WoodpeckerLoadLeft {Hakkında %d için bir gün egzersiz yapın %d günler kaldı.}
translate T WoodpeckerCircle {İç çember...}
translate T WoodpeckerCircleTitle {iç daire}
translate T WoodpeckerCircleIntro {Tüm set için yeterli zamanınız yok mu? Yalnızca ilk alıştırmalarını saklayın: bunlar, olağan dinlenme günleri ve istatistiklerle birlikte istediğiniz sıklıkta tekrarlayabileceğiniz döngünüz haline gelir. Hiçbir şey silinmez: diğer alıştırmalar siz onlarla ne yapacağınıza karar verene kadar bekler.}
translate T WoodpeckerCircleSize {Çemberdeki egzersizler}
translate T WoodpeckerCircleOf {/%d}
translate T WoodpeckerCircleDaysLeft {%d döngüsünde kalan gün sayısı}
translate T WoodpeckerCircleDaysNext {Döngünün günleri %d}
translate T WoodpeckerCircleRest {Diğer %d alıştırmalar:}
translate T WoodpeckerCircleKeep {Onları bu sette kilitli tutun}
translate T WoodpeckerCircleMove {Şimdi onları yeni bir sete taşıyın}
translate T WoodpeckerCircleGive {Onları birlikte verilen bulmacalara geri verin}
translate T WoodpeckerCircleKeepHelp {Tavsiye edilen. Sette yanlarında kalıyorlar! Ve !! ve döngülerin dışında bırakılırlar. Bunları daha sonra Inner Circle ile açın...: Daha sonra çemberin ardından gelirler.}
translate T WoodpeckerCircleMoveHelp {Kendi programlarına göre eğitilmiş, kendilerine ait bir grup haline gelirler; bu set yalnızca daireyi tutar.}
translate T WoodpeckerCircleGiveHelp {Bu seti tamamen terk ederler ve yeni bir set onları tekrar çizebilir. Bunlara ilişkin istatistikleriniz kalır.}
translate T WoodpeckerCircleOpenNow {Bu döngü daireyi bitirir ve ardından %d açılan alıştırmalarla devam eder. Daha sonraki her döngü bu düzeni korur: önce daire, sonra diğerleri.}
translate T WoodpeckerCircleOpenNext {%d döngüsünden itibaren her döngüde tüm %d alıştırmalar bulunur: önce daire, sonra açık olanlar.}
translate T WoodpeckerCircleNewName {Yeni setin adı}
translate T WoodpeckerCircleStart {Çemberi başlat}
translate T WoodpeckerCircleState {Bu set bir iç çemberi eğitir: ilk %d alıştırmalar. Diğer %d kilitli. Onlara ne olmalı?}
translate T WoodpeckerCircleOpenHere {Daireden sonra bunları bu sette açın}
translate T WoodpeckerCircleOpenMove {Onları yeni bir kümeye taşıyın}
translate T WoodpeckerCircleOpenGive {Onları birlikte verilen bulmacalara geri verin}
translate T WoodpeckerCircleOpen {Açık}
translate T WoodpeckerCircleGiveAsk {Dahil edilen bulmacalara %d alıştırmalar geri verilsin mi? Bu seti tamamen terk ederler (istatistikleriniz kalır) ve yeni bir set onları tekrar çekebilir.}
translate T WoodpeckerCirclePart {%s, bölüm 2}
translate T WoodpeckerCircleNote {İç çember: ilk %d egzersizleri yaparsınız; %d tane daha kilitli (İç daire... onları açmak için).}
translate T WoodpeckerCircleNone {Bu döngüde iç çember için çok az egzersiz var.}
translate T WoodpeckerCircleMoved {%d egzersizleri yeni "%s" setine taşındı.}
translate T WoodpeckerDanger {Tehlike bölgesi}
translate T WoodpeckerReset {İstatistikleri sıfırla...}
translate T WoodpeckerResetTitle {İstatistikleri sıfırla}
translate T WoodpeckerResetAsk {"%s" işlemi sanki yeniymiş gibi 1. döngüden tekrar başlatılsın mı?

Şu ana kadarki istatistikleriniz (oynanan %d alıştırmalar) setin klasöründe arşivlenir, silinmez: "İstatistikleri geri yükle" onları geri getirir. Egzersizler ve onların! Ve !! oldukları gibi kal. Bir iç daire kaldırılır, böylece döngü yeniden bütün olur.}
translate T WoodpeckerResetDo {Sıfırla}
translate T WoodpeckerRestore {%s istatistiklerini geri yükle...}
translate T WoodpeckerRestoreAsk {%s tarihinde bir kenara bırakılan istatistikler geri getirilsin mi?}
translate T WoodpeckerRestoreSwap {Mevcut olanlar (oynanan %d egzersizler) yerlerine bir kenara konur, böylece geri dönebilirsiniz.}
translate T WoodpeckerCreate {Yaratmak}
translate T WoodpeckerBadNumber {Geçerli bir numara değil: %s}
translate T WoodpeckerNoDifficulty {En az bir zorluk derecesi ve bir dizi alıştırma seçin.}
translate T WoodpeckerDownloading {Lichess adresinden bulmacalar indiriliyor...}
translate T WoodpeckerBuilding {Setin veritabanı oluşturuluyor...}
translate T WoodpeckerCreateFailed {Küme oluşturulamadı:
%s}
translate T WoodpeckerCreated {Oluşturulan set: %d alıştırmalar.}
translate T WoodpeckerFewer {Lichess verdi %d arasında %d bulmacalar istendi.}
translate T WoodpeckerNoFile {%s okunamıyor}
translate T WoodpeckerSkipped {%d oyun atlandı (kurulum konumu yok veya hareket yok).}
translate T WoodpeckerMarksIncluded {Anahtar hareket ediyor! Ve !! zaten işaretlenmiş olduğundan başlayabilirsiniz. Seti yine kendi menüsünden kendi motorunuzla değerlendirebilirsiniz.}
translate T WoodpeckerEvalRecommended {Şimdi incelemeyle birlikte değerlendirelim mi? Şiddetle tavsiye edilir: önemli hamleleri işaretler! ve !!, bonus puan kazandırır. Egzersiz başına yaklaşık bir saniye sürer ve daha sonra da yapılabilir.}
translate T WoodpeckerLevel_easiest {En kolay}
translate T WoodpeckerLevel_easier {Daha kolay}
translate T WoodpeckerLevel_normal {Normal}
translate T WoodpeckerLevel_harder {Daha güçlü}
translate T WoodpeckerLevel_hardest {En zor}
translate T WoodpeckerEvalBusy {Bir değerlendirme zaten çalışıyor.}
translate T WoodpeckerSomeAnnotated {Ek açıklamalar zaten mevcut %d ile ilgili %d egzersizler. Diğerlerini incelemeyle tamamlamak mı yoksa incelemeyle her şeyin üzerine yazmak mı istiyorsunuz?}
translate T WoodpeckerComplete {İncelemeyi tamamlayın}
translate T WoodpeckerOverwrite {İncelemenin üzerine yaz}
translate T WoodpeckerAllAnnotated {Tüm %d alıştırmalara zaten açıklama eklenmiştir, dolayısıyla inceleme isteğe bağlıdır. İncelemenin notları yazarın işaretlerinin üzerine yazılsın mı?}
translate T WoodpeckerKeep {Ek açıklamaları saklayın}
translate T WoodpeckerEvaluating {Seti değerlendiriyoruz...}
translate T WoodpeckerEvalPhase_deep {İnceleme: çözümleri arama}
translate T WoodpeckerEvalPhase_shallow {İnceleme: hangi hareketler açıktır}
translate T WoodpeckerEvalPhase_write {İşaretlerin yazılması}
translate T WoodpeckerEvalDone {Yapılan değerlendirme: %d alıştırmalar; %d işaretli hamleler ! ve %d işaretli !!, bulunacak %d hareketlerden.}
translate T WoodpeckerNoEngine {Hiçbir UCI motoru yapılandırılmamış (Araçlar > Motorlar).}
translate T WoodpeckerEvalAsk {Bu motorla %d alıştırmaları değerlendirin:}
translate T WoodpeckerOtherMode {Başka bir eğitim veya oyun tahtayı kullanmaktır.}
translate T WoodpeckerDatabaseBusy {Tahtayı başka bir oyun veya eğitim kullanırken setin veri tabanı okunamaz. Bitirin, sonra tekrar deneyin.}
translate T WoodpeckerDatabaseUnsaved {Setin veritabanında kaydedilmemiş değişiklikler var. Devam etmeden önce bunları kaydedin veya atın.}
translate T WoodpeckerNoSlot {Oturum için boş veritabanı yuvası yok: veritabanını kapatın ve yeniden deneyin.
(%s)}
translate T WoodpeckerRestAsk {Dinlenme günleri %s tarihinde bitiyor. Yine de %d döngüsü başlatılsın mı?}
translate T WoodpeckerUnratedShort {%d egzersizleri değerlendirilmez: orada yalnızca satır sayılır.}
translate T WoodpeckerRes1 {çözüldü}
translate T WoodpeckerRes2 {arızalı}
translate T WoodpeckerPaceHead {Ortalama}
translate T WoodpeckerPacePer {egzersiz başına}
translate T WoodpeckerPaceTarget {hedef %s s}
translate T WoodpeckerCardStreak {Rüzgâr gibi geçmek}
translate T WoodpeckerCardPoints {Puanlar}
translate T WoodpeckerCardDeadline {Son teslim tarihi}
translate T WoodpeckerStreakSub {art arda temizlemek}
translate T WoodpeckerPointsSub {mümkün olanın}
translate T WoodpeckerDaysLeft {kalan günler}
translate T WoodpeckerExercise {Egzersiz yapmak %d ile ilgili %d}
translate T WoodpeckerWhiteToMove {Hareket etmek için beyaz}
translate T WoodpeckerBlackToMove {Hareket etmek için siyah}
translate T WoodpeckerYourMove {Hareketin.}
translate T WoodpeckerSolved {Çözüldü!}
translate T WoodpeckerFailed {Arızalı.}
translate T WoodpeckerPoints {+%s / %s}
translate T WoodpeckerNoMarks {(değerlendirilmedi: henüz ! / !! bonus yok)}
translate T WoodpeckerQuotaDone {Bugünkü hedefe ulaşıldı! Devam edin veya oturumu sonlandırın.}
translate T WoodpeckerSolutionShown {Çözümü tahtada veya kartta adım adım ilerleyin ve ardından Enter tuşuna basın.}
translate T WoodpeckerPaused {Duraklatıldı.}
translate T WoodpeckerAutoPaused {Duraklatıldı: iki dakika boyunca hareket yok. Uzakta geçirilen süre sayılmaz.}
translate T WoodpeckerSessionOver {Oturum bitti}
translate T WoodpeckerCycleComplete {%d döngüsü tamamlandı!}
translate T WoodpeckerSumDate {Tarih}
translate T WoodpeckerSumDuration {Süre}
translate T WoodpeckerSumExercises {Tamamlanan egzersizler}
translate T WoodpeckerSumPoints {%s / %s nokta}
translate T WoodpeckerSumAvg {Egzersiz başına ortalama}
translate T WoodpeckerSumQuota {Bugünkü hedef}
translate T WoodpeckerSumCompare {Önceki döngüye göre: %d daha hızlı, %d daha yavaş, %d hatalar düzeltildi, %d yeni hatalar.}
translate T WoodpeckerSumReview {İncelemek için: alıştırmalar %s}
translate T WoodpeckerCyclesTitle {Döngüler}
translate T WoodpeckerSessionsTitle {Oturumlar}
translate T WoodpeckerStatsNote {Puanlar değerlendirme notlarını %d kullanır. Önceki oturumlar aynı puanlarla yeniden puanlanır, böylece döngüler adil bir şekilde karşılaştırılır.}
translate T WoodpeckerNoData {Henüz döngü yok}
translate T WoodpeckerChartLegend {çubuklar: çözüm süresi kesikli: hedef (önceki döngü yarıya indirildi)}
translate T WoodpeckerTagline {Aynı seti her seferinde daha hızlı, tekrar tekrar çözün.}
translate T WoodpeckerExit {Oturumdan ayrıl}
translate T WoodpeckerMore {Daha fazla egzersiz}
translate T WoodpeckerToday {Bugün}
translate T WoodpeckerCycleShort {%d döngüsü}
translate T WoodpeckerDaysPlanned {%d gün planlandı}
translate T WoodpeckerExercisesShort {egzersizler}
translate T WoodpeckerDeadline {son tarih %s}
translate T WoodpeckerHidden {Çözüm burada görünecek.}
translate T WoodpeckerSumCycle {Döngü}
translate T WoodpeckerTokenSave {Kaydet ve kontrol et}
translate T WoodpeckerTokenCreate {Bir jeton oluşturun (kapsam bulmacası:oku)}
translate T WoodpeckerTokenOk {✓ Token çalışıyor: %s.}
translate T WoodpeckerTokenRating {Bulmaca derecelendirmesi %s.}
translate T WoodpeckerTokenNoScope {Bu belirteçte bulmaca:okuma kapsamı yok: yukarıdaki bağlantıyla bir tane oluşturun.}
translate T WoodpeckerTokenInvalid {Lichess bu jetonu bilmiyor.}
translate T WoodpeckerTokenUnchecked {Belirteç kontrol edilemedi (bağlantı yok mu?). Olduğu gibi kullanılacaktır.}
translate T WoodpeckerTokenChecking {Jeton kontrol ediliyor...}
translate T WoodpeckerTokenMissing {Jeton yok mu? Yukarıda girilen bulmaca derecelendirmesi (Lichess profili, Bulmacalar) ile de çalışır. İndirme işlemi daha yavaştır ve Lichess'da çözdüğünüz bulmacalar karşınıza çıkabilir; jetonla daha hızlıdır.}
translate T WoodpeckerPreset_automatic {Otomatik (daha kolay)}
translate T WoodpeckerPreset_standard {Standart (önerilen)}
translate T WoodpeckerPreset_challenge {Zorlu}
translate T WoodpeckerPreset_tough {Zorlu (çoğunlukla seviyenizin üzerinde)}
translate T WoodpeckerPreset_custom {Gelenek...}
translate T WoodpeckerPresetHelp_automatic {Çoğunlukla basit taktikler, bunları bir kerede görmek: Kitabın ilk amacı.}
translate T WoodpeckerPresetHelp_standard {Dörtte biri daha kolay, çoğu sizin seviyenize yakın, birkaçı daha zor - kitabın Kolay ve Orta bölümlerinin oranı.}
translate T WoodpeckerPresetHelp_challenge {Güçlü oyuncular için seviyenizin civarında ve üstünde (kitabın Gelişmiş bölümü gibi).}
translate T WoodpeckerPresetHelp_tough {Çoğunlukla sizin seviyenizin çok üstünde, esnemek isteyen güçlü oyuncular için.}
translate T WoodpeckerPresetHelp_custom {Her Lichess seviyenin payını kendiniz seçin.}
translate T WoodpeckerPresetRating {Seviyeler Lichess bulmaca puanınıza (%s) bağlıdır.}
translate T WoodpeckerPresetNoRating {Seviyeler Lichess bulmaca puanınıza bağlıdır.}
translate T WoodpeckerRatingAsk {Lichess bulmaca puanınız}
translate T WoodpeckerBadRating {Lichess bulmaca puanınızı (400-3200) girin: Bu, Lichess profilinizde, Bulmacalar altında bulunur.}
translate T WoodpeckerPresetStated {Seviyeler girdiğiniz derecelendirmeye bağlıdır (%s).}
translate T WoodpeckerDataDir {Ağaçkakan Yöntemi veri klasörü (boş: Scid'inki)}
translate T WoodpeckerNoDataDir {Ağaçkakan veri klasörü bulunamıyor:\n%s\n\nSürücü bağlı mı? Klasör Seçenekler > Kaynaklar'da ayarlanır.}
translate T WoodpeckerDataDirMove {%d Ağaçkakan kümeleri önceki veri klasöründe:\n%s\n\nBunlar yenisine taşınsın mı?\n%s\n\nHayır: yeni klasör boş başlar ve kümeler oldukları yerde kalır.}
translate T WoodpeckerDataDirHasSets {Yeni veri klasörü zaten %d kümeleri içeriyor (başka bir bilgisayardan senkronize edilmiş mi?):\n%s\n\nScid bunları kullanıyor. Önceki klasörün kümeleri şu konumda kalır:\n%s}

# Board screenshot
menuText T ToolsScreenshot "Pano Ekran Görüntüsü" 0 \
  {Geçerli pano konumunu PNG görüntüsü olarak kaydedin}
translate T ScreenshotTitle {Pano Ekran Görüntüsü}
translate T ScreenshotFileType {PNG görüntüleri}
translate T ScreenshotOverwrite {Bu isimde bir dosya zaten mevcut. Üzerine yazılsın mı?}
translate T ScreenshotError {Ekran görüntüsü kaydedilemedi.}
translate T ScreenshotSaved {Pano ekran görüntüsü kaydedildi:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText T ToolsPublishLichessStudy "Mevcut Oyunu Lichess Çalışmasında Yayınla..." 0 \
  {Mevcut oyunu Lichess çalışmalarınızdan birinin yeni bir bölümü olarak yayınlayın}
translate T LichessStudyTitle {Lichess çalışmaya yayınla}
translate T LichessStudyToPublish {Yayınlamak için: %s (oyun başına bir bölüm)}
translate T LichessStudyToken {Lichess belirteci:}
translate T LichessStudyCreateToken {Bir belirteç oluşturun (study:read ve study:write kapsamlarını kapsar)}
translate T LichessStudySearch {Arama çalışması:}
translate T LichessStudyChapterSettings {Bölüm ayarları}
translate T LichessStudyOrientation {Oryantasyon:}
translate T LichessStudyOrientationAuto {Otomatik}
translate T LichessStudyAnalysisMode {Analiz modu:}
translate T LichessStudyModeNormal {Normal analiz}
translate T LichessStudyModeConceal {Sonraki hamleleri gizle}
translate T LichessStudyModePractice {Bilgisayarla pratik yapın}
translate T LichessStudyModeGamebook {İnteraktif ders}
translate T LichessStudyCreateNew {Veya yeni bir çalışma oluşturun}
translate T LichessStudyName {İsim:}
translate T LichessStudyVisibility {Görünürlük:}
translate T LichessStudyVisPrivate {Özel}
translate T LichessStudyVisUnlisted {Liste dışı}
translate T LichessStudyVisPublic {Halk}
translate T LichessStudyCreateAndPublish {Oluşturun ve yayınlayın}
translate T LichessStudyAddByLink {Katkıda bulunduğunuz çalışma (link):}
translate T LichessStudyUnnamed {%s çalış}
translate T LichessStudyAddButton {Eklemek}
translate T LichessStudyReload {Listeyi yeniden yükle}
translate T LichessStudyPublishButton {Yayınla}
translate T LichessStudyPublishGames {Lichess çalışmaya yayınla (%s)...}
translate T LichessStudyAddedByLink {bağlantıyla eklendi}

translate T LichessStudyNeedToken {Lichess jetonunuzu yapıştırın ve "Kaydet"e basın.}
translate T LichessStudyLoading {Çalışmalarınız yükleniyor...}
translate T LichessStudyAccountStatus {Hesap %s: %s çalışmaları. Birini seçin ve "Yayınla"ya basın.}
translate T LichessStudyTokenInvalid {Belirteç geçersiz karakterler içeriyor: onu Lichess'dan tekrar kopyalayın.}
translate T LichessStudySaveTokenFirst {Önce Lichess jetonunuzu kaydedin.}
translate T LichessStudyChecking {%s çalışması kontrol ediliyor...}
translate T LichessStudyPickStudy {Önce listeden bir çalışma seçin.}
translate T LichessStudyAddLinkPrompt {Bir çalışmanın bağlantısını yapıştırın, ör. https://lichess.org/study/AbCd1234}
translate T LichessStudyNameLength {Çalışma adı 2 ila 100 karakter uzunluğunda olmalıdır.}
translate T LichessStudyCreating {"%s" çalışması oluşturuluyor...}
translate T LichessStudyCreateFailed {"%s" çalışması oluşturulamadı: %s\n\nHiçbir şey yayınlanmadı.}
translate T LichessStudyDbClosed {Veritabanı artık açık değil.}
translate T LichessStudyTooManyGames {%s oyun seçtiniz, ancak bir Lichess çalışma en fazla %s bölüm içeriyor.}
translate T LichessStudyNoGame {Panoda oyun yok.\n\nVeritabanından oyun yayınlamak için, Oyunları Oyun Listesinden seçin ve sağ tıklama menüsünü kullanın.}
translate T LichessStudyNoUsername {Lichess yanıtındaki kullanıcı adı okunamıyor.}
translate T LichessStudyCurlNotFound {curl bulunamadı: Lichess ile konuşmak gerekiyor.}
translate T LichessStudyGameNotFound {Oyun %s veritabanında bulunamadı.}
translate T LichessStudyCannotRead {Oyun okunamıyor %s: %s}

translate T LichessStudyFull {çalışma dolu: bir Lichess çalışma en fazla %s bölüm içerir.}
translate T LichessStudyNoAnswer {Lichess'dan yanıt yok: İnternet bağlantınızı kontrol edin.}
translate T LichessStudy401 {Geçersiz veya süresi dolmuş jeton (401).}
translate T LichessStudy403 {İzin reddedildi (403): belirtecin study:read/study:write kapsamları yok veya bu çalışmaya yazamazsınız.}
translate T LichessStudy404 {Çalışma bulunamadı (404) veya özeldir ve üye değilsiniz.}
translate T LichessStudy429 {Lichess (429)'a çok fazla istek var: bir dakika bekleyin ve tekrar deneyin.}
translate T LichessStudyHttpError {Lichess (HTTP %s): %s}
translate T LichessStudyUnexpected {Lichess (HTTP %s) tarafından beklenmeyen yanıt. %s}
translate T LichessStudyNetworkError {Ağ hatası: %s}

translate T LichessStudyOvfFree {"%s"sadece var %s ücretsiz bölümler %s (Lichess sınırı), ancak yayınlamak istiyorsunuz %s oyunlar.}
translate T LichessStudyOvfFull {"%s" dolu: bir Lichess çalışma en fazla %s bölüm içerir.}
translate T LichessStudyOvfQuestion {%s\n\nNe yapmak istiyorsunuz?}
translate T LichessStudyOvfFirst {Burada yalnızca ilk %s oyunu yayınlayın (%s yayınlanmayacak)}
translate T LichessStudyOvfSplit {İlk %s oyunu burada ve diğerini %s yeni bir çalışmada yayınlayın}
translate T LichessStudyOvfAllNew {Tüm %s oyunları yeni bir çalışmada yayınlayın}
translate T LichessStudyOvfName {Yeni çalışma adı:}

translate T LichessStudyCancelled {Yayınlama iptal edildi: hiçbir şey yayınlanmadı.}
translate T LichessStudyCheckingFree {"%s"daki ücretsiz bölümler kontrol ediliyor...}
translate T LichessStudyPublishing {%s oyun/oyunlar "%s"da yayınlanıyor...}
translate T LichessStudyGamesNotPublished {Çalışma dolduğu için yayınlanmayan oyunlar: %s.}
translate T LichessStudyEmptyNew {Yeni "%s" çalışması oluşturuldu ancak oyunların (%s) hiçbirini içermiyor.}
translate T LichessStudyNothingPublished {Hiçbir şey yayınlanmadı.%s}
translate T LichessStudyReport {Oluşturuldu %s ile ilgili %s bölümler (%s).%s\n\nÇalışma tarayıcınızda açılsın mı?}
translate T LichessStudyReportItem {%s içinde "%s"}
translate T LichessStudyNoChapters {Hiçbir bölüm oluşturulmadı.%s}
translate T LichessStudyReports {Lichess şunu bildirir: %s}

translate T About {Hakkında}
translate T AboutConfigDir {Yapılandırma dizini: %s}
translate T Back {Geri}
translate T Apply {Uygula}
translate T Browse {Göz at}
translate T Cancel {İptal etmek}
translate T Continue {Devam etmek}
translate T Clear {Temizlemek}
translate T Close {Kapalı}
translate T Contents {İçindekiler}
translate T Defaults {Varsayılanlar}
translate T InvertSearch {Aramayı Ters Çevir}
translate T Delete {Silmek}
translate T Graph {Grafik}
translate T Help {Yardım}
translate T Hide {Saklamak}
translate T Import {İçe aktarmak}
translate T Index {Dizin}
translate T LoadGame {Oyunu Yükle}
translate T PgnOpenInViewer {PGN Görüntüleyicide Aç}
translate T MergeGame {Oyunu Birleştir}
translate T MergeVariation {Varyasyonu Birleştir}
translate T MergeVariationIn {Varyasyonu Birleştir}
translate T MergeGames {Oyunları Birleştir}
translate T MergeIncludeVars {Varyasyonları ve yorumları dahil edin}
translate T MergeUpToMove {Harekete geçin:}
translate T MergeUnsavedGame {açık oyun, henüz kaydedilmedi}
translate T MergeChooseGame {Listeden birleştirilecek oyunu seçin.}
translate T MergeNothingNew {Bu oyunda zaten tüm bu hamleler var.}
translate T Preview {Önizleme}
translate T Revert {Geri al}
translate T Rename {Yeniden isimlendirmek}
translate T Save {Kaydetmek}
translate T Presets {Ön ayarlar}
translate T SavePreset {Arama ön ayarını kaydet}
translate T PresetName {Ön ayar adı:}
translate T Search {Aramak}
translate T Stop {Durmak}
translate T Store {Mağaza}
translate T Update {Güncelleme}
translate T ChangeOrient {Pencere yönünü değiştir}
translate T ShowIcons {Simgeleri Göster}
translate T None {Hiçbiri}
translate T First {Birinci}
translate T Current {Akım}
translate T Last {Son}

# General messages:
translate T game {oyun}
translate T games {oyunlar}
translate T move {taşınmak}
translate T moves {hamle}
translate T all {Tümü}
translate T Yes {Evet}
translate T No {HAYIR}
translate T AreYouSure {Emin misin?}
translate T Both {İkisi birden}
translate T King {Kral}
translate T Queen {Kraliçe}
translate T Rook {Kale}
translate T Bishop {Piskopos}
translate T Knight {Şövalye}
translate T Pawn {Piyon}
translate T White {Beyaz}
translate T Black {Siyah}
translate T Player {Oyuncu}
translate T Rating {Derecelendirme}
translate T RatingDiff {Derecelendirme farkı (Beyaz - Siyah)}
translate T AverageRating {Ortalama Derecelendirme}
translate T Event {Etkinlik}
translate T Site {Alan}
translate T Country {Ülke}
translate T IgnoreColors {Renkleri yoksay}
translate T Date {Tarih}
translate T EventDate {Etkinlik tarihi}
translate T Decade {On yıl}
translate T Year {Yıl}
translate T Month {Ay}
translate T Months {Ocak Şubat Mart Nisan Mayıs Haziran Temmuz Ağustos Eylül Ekim Kasım Aralık}
translate T Days {Paz Pzt Sal Çrş Per Cum Cmt}
translate T YearToToday {-1Y}
translate T YearToTodayTooltip {Tarihi 1 yıl öncesinden bugüne ayarla}
translate T Result {Sonuç}
translate T Round {Yuvarlak}
translate T Length {Uzunluk}
translate T ECOCode {EKO kodu}
translate T ECO {EKO}
translate T Deleted {Silindi}
translate T SearchResults {Arama Sonuçları}
translate T OpeningTheDatabase {Veritabanı açılıyor}
translate T Database {Veritabanı}
translate T MenuDatabaseSlot {Temel %d: %s}
translate T MenuImportIntoSlot {%d içine: %s}
translate T Filter {Filtre}
translate T noGames {oyun yok}
translate T allGames {tüm oyunlar}
translate T empty {boş}
translate T clipbase {klip tabanı}
translate T score {Gol}
translate T StartPos {Başlangıç ​​konumu}
translate T Total {Toplam}
translate T readonly {salt okunur}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate T DbDlBusy {Bir oyun koleksiyonu zaten içe aktarılıyor. Lütfen bitmesini bekleyin.}
translate T DbDlTarget {Oyunları yerleştirin:}
translate T DbDlNewBase {Yeni bir veritabanı}
translate T DbDlNoDuplicates {Açık bir veritabanında zaten bulunan oyunlar (aynı oyuncular, tarih, sonuç ve hamleler) atlanır, bu nedenle daha sonra tekrar içe aktarıldığında yalnızca yeni oyunlar eklenir.}
translate T DbDlNewBaseTitle {Yeni veritabanını adlandırın}
translate T DbDlBaseOpen {%s veritabanı açık. Kapatın veya başka bir ad seçin.}
translate T DbDlConfirm {Toplam %d dosya, %s indirilecek ve paketten çıkarılacak. Paketlenmemiş oyunlar, içe aktarılırken bunun birkaç katı kadar boş disk alanına ihtiyaç duyar. Devam etmek?}
translate T DbDlDownloading {%s indiriliyor: %s / %s}
translate T DbDlDownloadingNoSize {%s indiriliyor: %s}
translate T DbDlUnpacking {%s paketini açıyoruz...}
translate T DbDlFailed {%s indirilemedi:
%s}
translate T DbDlUnreachable {Sunucuya ulaşılamadı veya dosya artık mevcut değil.}
translate T DbDlIncomplete {Dosyanın tamamı ulaşmadan indirme işlemi durduruldu.}
translate T DbDlNoDownloader {İndirmek için curl veya Tcl tls paketi gerekiyor.}
translate T DbDlNo7z {Bir .7z dosyasının paketini açmak için 7-Zip (7zz, 7z veya 7za) veya bsdtar gerekir. Bunlardan birini yükleyin veya dosyayı kendiniz açın ve içindeki .pgn veya .si5 dosyasını seçin.}
translate T DbDlUnpackFailed {%s paketi açılamadı:
%s}
translate T DbDlNoGames {%s içinde hiçbir PGN dosyası veya Scid veritabanı bulunamadı.}
translate T DbDlNeedPgn {Bu dosya bir Scid veritabanıdır ve yalnızca yeni bir veritabanı haline gelebilir. Açık bir veritabanına oyun eklemek için bunun yerine PGN dosyalarından birini indirin.}
translate T DbDlExists {%s zaten mevcut. Yeni veritabanı için başka bir ad seçin.}
translate T DbDlLumbraBrowser {Lumbra'nın Gigabase'i yalnızca artık tarayıcınızda açılacak olan web sayfasından indirilebilir.}
translate T DbDlLumbraNew {Yeni bir veritabanı için "Lumbra's Gigabase OTB, si5 - Scid 5.0" (veya "Online") veya PGN dosyalarından birini indirin.}
translate T DbDlLumbraUpdate {Veritabanını güncel hale getirmek için "OTB kısmi %d" gibi bir PGN dosyası indirin. Veritabanında zaten bulunan oyunlar atlanır.}
translate T DbDlLumbraThenChoose {İndirme işlemi bittiğinde indirilen dosyayı seçeceksiniz.}
translate T DbDlLumbraWaiting {İndirme işlemi tamamlandığında Tamam'a tıklayın ve indirilen dosyayı seçin.}
translate T DbDlLumbraFiles {Lumbra'nın Gigabase dosyaları}
translate T DbDlChooseFile {İndirilen Lumbra'nın Gigabase dosyasını seçin}
translate T DbImportTwicLatest {TWIC'i İçe Aktar (En Son)}
translate T DbImportTwicCurrentYear {TWIC'i içe aktar (Geçerli Yıl)}
translate T DbImportTwicAll {TWIC'i İçe Aktar (Tüm Sayılar)}
translate T DbDlTwicChecking {En son TWIC sorunu kontrol ediliyor...}
translate T DbDlTwicProgress {TWIC #%d (%d / %d) indiriliyor...}
translate T DbDlTwicUnpacking {TWIC #%d (%d / %d) paketini açma ve birleştirme...}
translate T DbDlTwicMissing {%d / %d TWIC sorunları indirilemedi:
%s

İndirilen sayılar içe aktarılsın mı?}

# Import games (skip duplicates):
translate T ImportInto {Şuraya aktar:}
translate T ImportStripComments {İçe aktarılan oyunlardaki yorumları kaldır}
translate T Clipbase {Klip tabanı}
translate T NoWritableDatabases {Açık yazılabilir veritabanları yok. Lütfen önce bir veritabanı açın veya oluşturun.}
translate T Imported {İthal}
translate T Updated {Güncellendi}
translate T Into {içine}
translate T Skipped {Atlandı}
translate T DuplicateGame {yinelenen oyun}
translate T DuplicateGames {yinelenen oyunlar}
translate T PgnErrorsWarnings {PGN hataları/uyarıları:}
translate T NoPgnErrorsWarnings {PGN hatası veya uyarısı olmadan.}
translate T NoPgnGameFound {Yapıştırılacak metinde PGN oyunu bulunmuyor.}
translate T AddGamesConfirm {"%2$s" veritabanına %1$d oyunlar eklensin mi?}
translate T NoGameSelected {Listede oyun seçilmedi}
translate T GameCopied {Oyun panoya kopyalandı}
translate T GamesCopied {%d oyun panoya kopyalandı}
translate T GamePasted {Oyun panodan yapıştırıldı}
translate T GamesPasted {Panodan yapıştırılan %d oyun}

# Standard error messages:
translate T ErrNotOpen {Bu açık bir veritabanı değil.}
translate T ErrReadOnly {Bu veritabanı salt okunurdur; değiştirilemez.}
translate T ErrSearchInterrupted {Arama kesintiye uğradı; sonuçlar eksik.}
translate T ErrNoClockComments {Bu oyunda [%clk] saat yorumu bulunamadı.    Bu özelliği kullanmak için Yorumlar Penceresini (Ctrl+E) kullanarak saat sürelerini ekleyin.}
translate T WebInterfaceMissing {Web arayüzü (scid-web) bu ​​kurulumun bir parçası değildir. 5.1.4.88 sürümünden sonraki sürüm paketleriyle birlikte gelir.}
translate T WebInterfaceFailed {Web arayüzü başlatılamadı:}
translate T WebInterfaceOpenBases {ScidCommunity'de açılan veritabanları web arayüzünde salt okunur olarak açılır. Oyunları tarayıcıdan kaydetmek için önce veritabanını buradan kapatın.\n\nTarayıcıda açılan bir veritabanı, web arayüzü durana kadar burada açılamaz.}
translate T WebInterfaceOpenBasesWin {ScidCommunity'de açık olan veritabanları web arayüzünde açılamaz. Tarayıcıda bir veritabanı kullanmak için önce burayı kapatın.\n\nTarayıcıda açılan bir veritabanı, web arayüzü durana kadar burada açılamaz.}
translate T ErrFileInUse {Hata: Dosya zaten kullanımda. Lütfen bu veritabanını kullanan diğer uygulamaları kapatın.}

# Drag and drop
translate T DndCannotOpenUri {URI açılamıyor}
translate T DndInvalidUri {Geçersiz URI}
translate T DndUriRejected {URI reddedildi}
translate T DndUriRejectedDetail {Scid veritabanları (.si5, .si4, .si3) veya PGN/EPD dosyaları.}
translate T DndEmptyUriList {Bırakılan URI listesinde dosya bulunamadı}
translate T DndOwnerDidntRespond {Bırakma başarısız oldu: seçim sahibi yanıt vermedi}




# Game information:
translate T twin {ikiz}
translate T deleted {silindi}
translate T comment {Yorum}
translate T hidden {gizlenmiş}
translate T LastMove {Son hamle}
translate T NextMove {Sonraki}
translate T GameStart {Oyunun başlangıcı}
translate T LineStart {Satır başlangıcı}
translate T GameEnd {Oyunun sonu}
translate T LineEnd {Satır sonu}

# Player information:
translate T PInfoAll {<b>Tüm</b> oyunlar için sonuçlar}
translate T PInfoFilter {<b>Filtre</b> oyunları için sonuçlar}
translate T PInfoAgainst {Karşı sonuçlar}
translate T PInfoMostWhite {Beyaz olarak en yaygın açılışlar}
translate T PInfoMostBlack {Siyah olarak en yaygın açılışlar}
translate T PInfoRating {Derecelendirme geçmişi}
translate T PInfoBio {Biyografi}
translate T PInfoEditInfo {Bilgileri Düzenle}
translate T PInfoEloFile {Dosya}

# Tablebase information:
translate T Draw {Çizmek}
translate T with {ile}
translate T only {sadece}
translate T lose {kaybetmek}
translate T loses {kaybeder}

# Tip of the day:
translate T Tip {Uç}
translate T TipAtStartup {Başlangıçta ipucu}
translate T TipConvertPGN {PGN dosyalarını dönüştürerek daha iyi performans elde edebilirsiniz}

# Tree window menus:
menuText T TreeFile "Dosya" 0
menuText T TreeFileFillWithBase "Önbelleği tabanla doldur" 0 {Önbellek dosyasını mevcut tabandaki tüm oyunlarla doldurun}
menuText T TreeFileFillWithGame "Önbelleği oyunla doldur" 0 {Önbellek dosyasını mevcut tabandaki mevcut oyunla doldurun}
menuText T TreeFileSetCacheSize "Önbellek boyutu" 0 {Önbellek boyutunu ayarlayın}
menuText T TreeFileCacheInfo "Önbellek bilgisi" 0 {Önbellek kullanımı hakkında bilgi alın}
menuText T TreeFileSave "Önbellek Dosyasını Kaydet" 0 {Ağaç önbelleği (.stc) dosyasını kaydedin}
menuText T TreeFileFill "Önbellek Dosyasını Doldur" 0 \
  {Önbellek dosyasını ortak açılış konumlarıyla doldurun}
menuText T TreeFileBest "En İyi Oyunlar Listesi" 0 {En iyi ağaç oyunları listesini göster}
menuText T TreeFileGraph "Grafik Penceresi" 0 {Bu ağaç dalının grafiğini göster}
menuText T TreeFileCopy "Ağaç Metnini Panoya Kopyala" 1 \
  {Ağaç istatistiklerini panoya kopyalayın}
menuText T TreeFileClose "Ağaç Penceresini Kapat" 0 {Ağaç penceresini kapat}
menuText T TreeMask "Maske" 0
menuText T TreeMaskNew "Yeni" 0 {Yeni maske}
menuText T TreeMaskOpen "Açık" 0 {Maskeyi aç}
menuText T TreeMaskOpenRecent "Sonuncuyu aç" 0 {Son maskeyi aç}
menuText T TreeMaskSave "Kaydetmek" 0 {Maskeyi kaydet}
menuText T TreeMaskClose "Kapalı" 0 {Maskeyi kapat}
menuText T TreeMaskFillWithGame "Oyunla doldurun" 0 {Maskeyi oyunla doldurun}
menuText T TreeMaskFillWithBase "Baz ile doldurun" 0 {Maskeyi tabandaki tüm oyunlarla doldur}
menuText T TreeMaskInfo "Bilgi" 0 {Mevcut maskenin istatistiklerini göster}
menuText T TreeMaskDisplay "Maske haritasını görüntüle" 0 {Maske verilerini ağaç biçiminde göster}
menuText T TreeMaskSearch "Aramak" 0 {Mevcut maskede ara}
menuText T TreeSort "Düzenlemek" 0
menuText T TreeSortAlpha "Alfabetik" 0
menuText T TreeSortECO "EKO Kodu" 0
menuText T TreeSortFreq "Sıklık" 0
menuText T TreeSortScore "Gol" 0
menuText T TreeOpt "Seçenekler" 0
menuText T TreeOptSlowmode "yavaş mod" 0 {Güncellemeler için yavaş mod (yüksek doğruluk)}
menuText T TreeOptFastmode "Hızlı mod" 0 {Güncellemeler için hızlı mod (hareket aktarımı yok)}
menuText T TreeOptFastAndSlowmode "Hızlı ve yavaş mod" 0 {Güncellemeler için hızlı mod ve ardından yavaş mod}
menuText T TreeOptStartStop "Otomatik yenileme" 0 {Ağaç penceresinin otomatik olarak yenilenmesini açar/kapatır}
menuText T TreeOptLock "Kilit" 0 {Ağacı geçerli veritabanına kilitleme/kilidini açma}
menuText T TreeOptAutoLoadMask "Son maskeyi otomatik yükle" 0 \
  {Bir ağaç penceresi açıldığında en son kullanılan maskeyi otomatik olarak aç}
menuText T TreeOptTraining "Eğitim" 0 {Ağaç eğitimi modunu aç/kapat}
menuText T TreeOptDepth "Derinliği taşı" 0 {Ağaçta görüntülenecek yarım hamle sayısı (1-4)}
menuText T TreeOptAutosave "Önbellek Dosyasını Otomatik Kaydet" 0 \
  {Ağaç penceresini kapatırken önbellek dosyasını otomatik olarak kaydet}
menuText T TreeHelp "Yardım" 0
menuText T TreeHelpTree "Ağaç Yardımı" 0
menuText T TreeHelpIndex "Yardım Dizini" 0
menuText T TreeFindGames "Açıklamalı oyunları bul" 0 {Bu hamlenin bir açıklama ile oynandığı oyunların listesini oluştur}
translate T SaveCache {Önbelleği Kaydet}
translate T Training {Eğitim}
translate T PlayFromHere {Buradan oyna}
translate T PlayFromHereHelp {Motor, zaman veya derinlik sınırına ilk ulaşıldığında yanıt verir. Sıfır, o alan için sınır olmadığı anlamına gelir.}
translate T PlayFromHereLimit {Zaman ve derinlik sınırını ayarlayın}
translate T PlayFromHereBusy {Mevcut incelemeyi bitirin veya önce Oyunu Bitirin.}
translate T TreeTrainingEndOfLine {Hattın sonuna ulaşıldı.}
translate T TreeTrainingMoveNotInBase {Bu hamle veritabanında yok.}
translate T LockTree {Kilit}
translate T TreeDepth {Ağaç derinliği (yarım hamle):}
translate T TreeLocked {kilitli}
translate T TreeTimingSearch {aramak}
translate T TreeTimingStats {istatistikler}
translate T TreeBest {En iyi}
translate T TreeBestGames {En İyi Ağaç Oyunları}
translate T TreeFindAnyAnn {herhangi bir açıklama}
translate T TreeFindStalePos {Geçerli konum artık açıklama eklenmiş ağaç konumuyla eşleşmiyor.\nOna geri dönün ve tekrar deneyin.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate T TreeTitleRow \
{                              ECO Frekans Puanını Taşı AvElo Perf avLen AvYıl %Çekimler      %Win}
translate T TreeTotal {TOPLAM}
translate T TreeWindowTitle {Ağaç}
translate T DoYouWantToSaveFirst {Önce kaydetmek ister misiniz?}
translate T AddToMask {Maskeye Ekle}
translate T RemoveFromMask {Maskeden Kaldır}
translate T AddThisMoveToMask {Bu hareketi Mask'a ekle}
translate T SearchMask {Maskede Ara}
translate T DisplayMask {Ekran Maskesi}
translate T Nag {Nag kodu}
translate T Marker {işaretleyici}
translate T Include {Katmak}
translate T Exclude {Hariç tutmak}
translate T MainLine {Ana hat}
translate T Bookmark {Yer imi}
translate T NewLine {Yeni satır}
translate T ToBeVerified {Doğrulanacak}
translate T ToTrain {Eğitmek}
translate T Dubious {Şüpheli}
translate T ToRemove {Kaldırmak için}
translate T NoMarker {İşaretçi yok}
translate T ColorMarker {Renk}
translate T WhiteMark {Beyaz}
translate T GreenMark {Yeşil}
translate T YellowMark {Sarı}
translate T BlueMark {Mavi}
translate T RedMark {Kırmızı}
translate T CommentMove {Yorum taşıma}
translate T CommentPosition {Yorum konumu}
translate T AddMoveToMaskFirst {Önce maskeye taşımayı ekleyin}
translate T OpenAMaskFileFirst {Önce bir maske dosyası açın}
translate T Positions {Pozisyonlar}
translate T Moves {Hareketler}

# Finder window:
menuText T FinderFile "Dosya" 0
menuText T FinderFileSubdirs "Alt Dizinlere Bakın" 0
menuText T FinderFileClose "Dosya Bulucuyu Kapat" 0
menuText T FinderSort "Düzenlemek" 0
menuText T FinderSortType "Tip" 0
menuText T FinderSortSize "Boyut" 0
menuText T FinderSortMod "Değiştirildi" 0
menuText T FinderSortName "İsim" 0
menuText T FinderSortPath "Yol" 0
menuText T FinderTypes "Türler" 0
menuText T FinderTypesScid "Scid Veritabanları" 0
menuText T FinderTypesOld "Eski Formatlı Scid Veritabanları" 0
menuText T FinderTypesPGN "PGN Dosyaları" 0
menuText T FinderTypesEPD "EPD Dosyaları" 0
menuText T FinderTypesRep "Repertuar Dosyaları" 0
menuText T FinderHelp "Yardım" 0
menuText T FinderHelpFinder "Dosya Bulucu Yardımı" 0
menuText T FinderHelpIndex "Yardım Dizini" 0
translate T FileFinder {Dosya Bulucu}
translate T FinderDir {Rehber}
translate T FinderDirs {Dizinler}
translate T FinderFiles {Dosyalar}
translate T FinderUpDir {yukarı}
translate T FinderCtxOpen {Açık}
translate T FinderCtxBackup {Yedekleme}
translate T FinderCtxCopy {Kopyala}
translate T FinderCtxMove {Taşınmak}
translate T FinderCtxDelete {Silmek}

# Player finder:
menuText T PListFile "Dosya" 0
menuText T PListFileUpdate "Güncelleme" 0
menuText T PListFileClose "Oyuncu Bulucuyu Kapat" 0
menuText T PListSort "Düzenlemek" 0
menuText T PListSortName "İsim" 0
menuText T PListSortElo "elo" 0
menuText T PListSortGames "Oyunlar" 0
menuText T PListSortOldest "En eski" 0
menuText T PListSortNewest "En yeni" 2

# Tournament finder:
menuText T TmtFile "Dosya" 0
menuText T TmtFileUpdate "Güncelleme" 0
menuText T TmtFileClose "Turnuva Bulucuyu Kapat" 0
menuText T TmtSort "Düzenlemek" 0
menuText T TmtSortDate "Tarih" 0
menuText T TmtSortPlayers "Oyuncular" 0
menuText T TmtSortGames "Oyunlar" 0
menuText T TmtSortElo "elo" 0
menuText T TmtSortSite "Alan" 0
menuText T TmtSortEvent "Etkinlik" 1
menuText T TmtSortWinner "Kazanan" 0
translate T TmtLimit "Liste Sınırı"
translate T TmtMeanElo "Elo demek"
translate T TmtNone "Eşleşen turnuva bulunamadı."

# Graph windows:
menuText T GraphFile "Dosya" 0
menuText T GraphFileColor "Renkli PostScript olarak kaydet..." 8
menuText T GraphFileGrey "Gri tonlamalı PostScript olarak kaydet..." 8
menuText T GraphFileClose "Pencereyi Kapat" 6
menuText T GraphOptions "Seçenekler" 0
menuText T GraphOptionsWhite "Beyaz" 0
menuText T GraphOptionsBlack "Siyah" 0
menuText T GraphOptionsBoth "İkisi birden" 1
menuText T GraphOptionsPInfo "Oyuncu Bilgisi oynatıcısı" 0
menuText T GraphOptionsEloFile "Derecelendirme dosyasından Elo" 0
menuText T GraphOptionsEloDB "Veritabanından Elo" 0
translate T GraphFilterTitle "Filtre Grafiği: konuma ulaşan oyunların yüzdesi"
translate T GraphAbsFilterTitle "Filtre Grafiği: oyunların sıklığı"
translate T GraphWinPctTitle "Filtre Grafiği: yıllara göre mevcut konumda kazanma yüzdesi (1-0 ve 0-1)"
translate T ConfigureFilter "Yıl, Derecelendirme ve Hareketler için X Eksenlerini Yapılandırma"
translate T FilterEstimate "Tahmin etmek"
translate T TitleFilterGraph "scidCommunity: Filtre Grafiği"
translate T WinPct "Kazanç %"
translate T GraphLine "Çizgi Grafiği"
translate T GraphBar "Çubuk Grafik"
translate T GraphPopup "Açılır Pano"
translate T PgnVarClose {Tüm varyantları kapat}
translate T PgnVarOpen {Tüm çeşitleri aç}
translate T PgnEvaluate {Değerlendirmek}
translate T PgnSaveEval {Değerlendirmeyi Kaydet}
translate T PgnOptShort "Kısa (3 satırlı) Başlık"
translate T PgnOptSymbols "Sembolik Açıklamalar"
translate T PgnOptIndentC "Yorumları Girintilendir"
translate T PgnOptIndentV "Girinti Çeşitleri"
translate T PgnOptColumn "Sütun Stili (satır başına bir hareket)"
translate T PgnOptSpace "Hareket Numaralarından Sonra Boşluk"
translate T PgnOptStripMarks "Renkli Kare/Ok Kodlarını Çıkarın"
translate T PgnOptBoldMainLine "Ana Satır Hareketleri için Kalın Metin Kullanın"
translate T PgnOptCenter "Mevcut Hareketi Ortala"

# Analysis window:
translate T AddAllVariations {Tüm Varyasyonları Ekle}
translate T AddMove {Taşıma Ekle}
translate T RemoveMove {Taşımayı Kaldır}
translate T Annotate {Açıklama ekle}
translate T FinishGame {Oyunu bitir}
translate T StartEngine {Motoru çalıştır}
translate T LockEngine {Motoru mevcut konuma kilitle}
translate T AnalysisCommand {Analiz Komutu}
translate T PreviousChoices {Önceki Seçimler}
translate T AnnotateTime {Saniye cinsinden hareket başına süre.}
translate T AnnotateAll {Her iki tarafın hamleleri için}
translate T AnnotateWhite {Yalnızca Beyaz hamleleri için}
translate T AnnotateBlack {Yalnızca Siyah hamleler için}
translate T AnnotateBlundersOnlyScoreChange {Analiz raporları hata veriyor ve puan şu şekilde değişiyor:}
translate T LowPriority {Düşük CPU Önceliği}
translate T ConfigureInformant {Muhbir değerleri}
translate T Informant!? {İlginç hareket}
translate T Informant? {Kötü hareket}
translate T Informant?? {Hata}
translate T Informant?! {Şüpheli hamle}
translate T Informant+= {Beyazın hafif bir avantajı var}
translate T Informant+/- {Beyazın bariz bir avantajı var}
translate T Informant+- {Beyaz'ın belirleyici bir avantajı var}
translate T Informant+-- {Beyazın ezici bir avantajı var}
translate T AnalysisAutoCommentTooltip {Oyunun tamamı için yapay zeka yorumları oluşturun}
translate T MoveLabelBest {En iyi}
translate T MoveLabelExcellent {Mükemmel}
translate T MoveLabelGood {İyi}
translate T MoveLabelInaccuracy {İsabetsizlik}
translate T MoveLabelMistake {Hata}
translate T MoveLabelBlunder {Ağır hata}
translate T MoveLabelBrilliant {Muhteşem}
translate T MoveLabelGreat {Harika}
translate T MoveLabelMiss {Kaçırılan fırsat}
translate T MoveLabelForced {Zorunlu}
translate T MoveLabelBook {Teori}
translate T GameComment {Oyun Yorumu}
translate T GameCommentTooltip {Açıklamalı hareketler için oyunu tarayın ve AI özeti oluşturun}
translate T ReviewGameButton {Oyun incelemesi}
translate T ReviewGameButtonTooltip {Mevcut hattaki her hamleyi incele ve etiketle}
translate T ReviewMoveButton {Hamle yorumu}
translate T ReviewMoveButtonTooltip {Buradan oynanan hamleyi etiketle ve yaz}
translate T ReviewSettings {İnceleme ayarları}
translate T ReviewSettingsTooltip {Configure the review settings}
translate T ToolsWhatThreat {Tehdit ne?}
translate T ToolsWhatThreatTooltip {Motora, sıra kimdeyse onun neyi tehdit ettiğini sor}
translate T WhatThreatRunning {Zaten bir tehdit analizi çalışıyor.}
translate T WhatThreatNoEngine {Yapılandırılmış motor yok. Araçlar -> Motor Listesi'nden birini seçin ya da önce bir motor penceresi açın.}
translate T WhatThreatNoPosition {Bakılacak bir konum yok.}
translate T WhatThreatNoMove {Burada yorumlanacak bir hamle yok. Önce oyundaki bir hamleye gidin.}
translate T WhatThreatFailed {Tehdit analizi çalıştırılamadı: %s}
translate T WhatThreatNothingForcing {%s için burada zorlayıcı bir şey yok: hiçbir hamle materyal kazandırmıyor ve şah çekmiyor.}
translate T ReviewVerifier {Doğrulama motoru}
translate T ReviewVerifierOff {Kapalı (doğrulama yok)}
translate T ReviewVarLines {Yazılacak varyantlar}
translate T ReviewVarCp {Varyant aralığı (cp)}
translate T ReviewReplaceMarks {Çakışan notları ve değerlendirmeleri değiştirin}
translate T ReviewLabelsTab {Etiketler}
translate T ReviewLabelsIntro {Bunlar, incelemenin oyunun hamle yorumlarına hangi kelimeleri yazacağını seçer (Oyun İncelemesi, toplu açıklama ekleme ve Benzer şekilde Hareket Yorumu); [%eval …] her zaman yazılır; tahta işaretleri bu kutular tarafından değiştirilmez.}
translate T ReviewLabelDescBest {en üstteki hareket, motorun ilk tercihi}
translate T ReviewLabelDescExcellent {kayma, %2'den az kazanma şansı kaybedildi}
translate T ReviewLabelDescGood {kayma, %2-5 kazanma şansı kaybedildi}
translate T ReviewLabelDescInaccuracy {bir hata, %5-10 kazanma şansı kaybedilir}
translate T ReviewLabelDescMistake {bir hata, %10-20 kazanma şansı kaybedilir}
translate T ReviewLabelDescBlunder {bir hata, %20 veya daha fazla kazanma şansının kaybedilmesi}
translate T ReviewLabelDescBrilliant {sağlam bir fedakarlık, en iyi hamle ve zaten kazanmamak}
translate T ReviewLabelDescGreat {tek hamle oyunu devam ettirmek veya kaybedilen bir pozisyonu kurtarmaktır}
translate T ReviewLabelDescMiss {kazanma avantajının çöpe atılması}
translate T ReviewLabelDescForced {tek yasal hamle, başka hamle oynanamaz}
translate T ReviewLabelDescBook {bir kitap hareketi, açılış kitabını takip ediyor}
translate T ReviewMoveWait {İnceleme derinliğini bekle}
translate T ReviewMovetime {Süre sınırı (ms)}
translate T ReviewCloudAdopted {%s from the cloud}
translate T ReviewCloudEval {Cloud pre-pass}
translate T ReviewEstimatedRating {performans değerlendirmesi (bu partiden)}
translate T ReviewOpeningMoves {Açılış hamleleri}
translate T ReviewFromPreset {%s (motor profilinden)}
translate T ReviewProgress {%s / %s konumu inceleniyor}
translate T ReviewWaitForDepth {%s derinliği bekleniyor}
translate T ReviewFailed {İnceleme başarısız: %s}
translate T ReviewCoach {Antrenör metni}
translate T ReviewCoachProgress {%s / %s işaretlendi · metin %s / %s}
translate T ReviewCoachStreamWaiting {Cevabı bekliyorum...}
translate T ReviewWriting {İnceleme yazılıyor...}
translate T ReviewCoachSettings {Antrenör ayarları...}
translate T ReviewTab {Gözden geçirmek}
translate T ReviewCoachTab {Koç}
translate T CoachRequestCeilingLabel {Toplam süre sınırı (saniye):}
translate T CoachRequestCeilingHint {Bu kadar süre sonra tüm istek, yanıt vermeye devam ederken bile durdurulur. Sınırsızlık, yavaş bir modelin ne kadar uzun süre ihtiyaç duysa da bitirmesine izin vermez.}
translate T CoachCeilingNoLimit {Sınır yok}
translate T CoachIdleTimeoutLabel {(dakika) boyunca yanıt alınamayınca pes edin:}
translate T CoachIdleTimeoutHint {Bu kadar dakika boyunca hiçbir veri gelmezse istek durdurulur ve yeniden denenir (0 onu kapatır). Yukarıdaki toplam süre sınırı, halen gelmekte olan bir yanıtı yine de durdurabilir.}
translate T CoachEffortLabel {Muhakeme çabası:}
translate T CoachEffortOllamaHint {Ollama'nın bu model için düşünce ayarı.}
translate T CoachEffortOllamaUnreadHint {Modelin düşünme kontrolleri okunamadı; doğru veya yanlış Ollama'nın düşünce ayarı olarak gönderilir.}
translate T CoachEffortOpenAIHint {Bu uç noktanın bu model için kabul ettiği değerler. Kabul etmediği bir değer isteğin başarısız olmasına neden olabilir.}
translate T CoachEffortOpenAIUnknownHint {Bu uç nokta, muhakeme seviyelerini tanıtmaz; bunlar genel adlardır, garantili bir liste değildir.}
translate T CoachEffortPGSHint {Reasoning_efor olarak gönderildi. model varsayılanı hiçbir şey göndermez; hiçbiri modelin onu desteklediği yerde düşünmeyi bırakmıyor ve daha yüksek düzeyler daha fazla düşünmeyi talep ediyor.}
translate T CoachEffortPGSThinkOff {Bu model için belgelenmiştir: varsayılan olarak düşünmez; Düşünmeyi etkinleştirmek için yüksek veya maksimum seçeneğini seçin.}
translate T CoachEffortPGSThinkOn {Bu model için belgelenmiştir: varsayılan olarak düşünür; Hızlı ve doğrudan bir yanıt için hiçbirini seçin.}
translate T CoachThinkingLevelLabel {Düşünme seviyesi:}
translate T CoachThinkingBudgetLabel {Düşünme bütçesi:}
translate T CoachEffortGeminiLevelHint {Model cevap vermeden önce ne kadar düşünebilir?}
translate T CoachEffortGeminiBudgetHint {Modelin düşünmeye harcayabileceği jetonlar veya modelin izin verdiği yerde düşünmeyi kapatmak için 0.}
translate T CoachEffortDeepSeekHint {DeepSeek'in bu talebe yönelik muhakeme çabası.}
translate T CoachModelsLoading {Modeller yükleniyor...}
translate T CoachModelsNeedKey {Model listesini yüklemek için önce bir API anahtarı girin.}
translate T CoachModelsNeedEndpoint {Model listesini yüklemek için önce bir uç nokta girin.}
translate T CoachModelsFailed {Model listesi şuradan yüklenemedi:}
translate T CoachPresetLabel {Ön ayar:}
translate T CoachPresetSaveAs {Farklı kaydet...}
translate T CoachPresetUpdate {Güncelleme}
translate T CoachPresetDelete {Silmek}
translate T CoachPresetName {Ön ayar adı:}
translate T CoachPresetSaveTitle {Ön ayarı kaydet}
translate T ReviewCoachNoModel {Antrenör metni açık, ancak model yapılandırılmamış. İnceleme ayarlarını açın ve sağlayıcı ile modeli seçmek için Coach sekmesini seçin.}
translate T ReviewCoachKept {İnceleme iptal edildi: %s / %s antrenör notu korundu.}
translate T ReviewCoachFailed {Koçun düzyazısı: %s / %s yanıtları başarısız oldu; %s düzyazıyla geri döndü. İlk başarısızlık şuydu: %s}
translate T ReviewCoachDiscarded {İnceleme tamamlandı, ancak antrenör metni atıldı: model yazarken başka bir oyun açıldı.}
translate T ReviewCoachSummaryLabel {Özet}
translate T ReviewCoachLevelLabel {Seviye}
translate T ReviewCoachOpeningLabel {Açılış}
translate T ReviewCoachOpeningPhase {Açılış aşaması}
translate T ReviewCoachMiddlegamePhase {Oyun ortası aşaması}
translate T ReviewCoachEndgamePhase {Oyun sonu aşaması}
translate T ReviewCoachPhase {%d-%d hareket eder - doğruluk W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate T ReviewReportMarker {Oyun incelemesi}
translate T ReviewReportSide {%s: %s%% doğruluk, ACPL %d}
translate T ReviewReportKeyMoments {Önemli anlar: %s}
translate T ReviewReportPhases {Aşamalar: %s}
translate T ReviewReportPhase {%s %d-%d hareket eder (%s %.1f / %s %.1f)}
translate T ReviewReportOpening {açılış}
translate T ReviewReportMiddlegame {oyun ortası}
translate T ReviewReportEndgame {oyun sonu}
translate T TimeMs {Zaman(ms)}


# Book window
translate T Book {Kitap}
translate T OtherBookMoves {Rakibin kitabı}
translate T OtherBookMovesTooltip {Rakibin cevap vereceği hamleler}
translate T Alphabetical {Alfabetik}
translate T BookCount {Kitaplar}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate T ObrBookMove {Taşınmak}
translate T ObrBookGames {Oyunlar}
translate T ObrBookFrequency {Sıklık}
translate T ObrBookScore {Gol}
translate T ObrBookWDB {G/G/B%}
translate T ObrBookElo {elo}
translate T ObrBookPerf {Mükemmel}
translate T ObrBookNoStats {(istatistik yok)}
translate T ObrBookDetail {%s %d oyunlar (frekans %.1f%%): +%d =%d -%d (Beyaz/Beraberlik/Siyah) puan %.1f%% Elo %s Perf %s renk %s 0x'i işaretler%02X}
translate T ObrColourRed {kırmızı}
translate T ObrColourBlue {mavi}
translate T ObrColourGreen {yeşil}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate T CtgChooseSource {CTG kitabını (.ctg) seçin: .cto ve .ctb dosyaları aynı klasörde olmalıdır}
translate T CtgChooseDest {OBR kitabının nereye kaydedileceğini seçin (.obr)}
translate T CtgConverting {Dönüştürme}
translate T CtgConvertDone {Kitap kaydedildi:}

# Configure Engines dialog:
translate T EngineList {Motorları Yapılandırma}
translate T EngineName {İsim}
translate T EngineCmd {Emretmek}
translate T EngineArgs {Parametreler}
translate T EngineLimits {Sınırlar}
translate T EngineLimitsHint {Boş alan sınır yok demektir.}
translate T EngineLimitsInvalid {Derinlik 1-500 ve süre sınırı 1-3600000 ms olmalıdır; boş alan sınır yok demektir.}
translate T EngineDir {Rehber}
translate T EngineElo {elo}
translate T EngineTime {Tarih}
translate T EngineNew {Yeni}
translate T EngineEdit {Düzenlemek}
translate T EngineRequired {Kalın yazılan alanların doldurulması zorunludur; diğerleri isteğe bağlıdır}
translate T EngineNameInUse {%s adlı bir motor zaten var. Bu motor %s olarak kaydedilsin mi?}
translate T EngineProtocol {İletişim protokolü}
translate T EngineNotation {Hareketlerin notasyonu}
translate T EngineFlipEvaluation {Değerlendirme perspektifini çevir}
translate T EngineShowLog {İletişim günlüğünü göster}
translate T EboardGuideReplay {E-board: rehberli tekrar}
translate T EboardGuideReplayTip {Hamleyi yaptıktan sonra tahta yanar, oyunun bir sonraki hamlesine geçin}
translate T EboardGuidePause {E-board: bir sonraki hamleden önce duraklama (saniye)}
translate T EboardGuidePauseTip {Bir hamle yaptıktan sonra, tahta bir sonraki hamleyi yakmadan önce düşünme zamanı}
translate T EboardGuidePauseAnnotated {E-board: açıklamalı hareketlerde durma}
translate T EboardGuidePauseAnnotatedTip {Bir hamlede yorum veya açıklama işareti (!!, !, !?, ?!, ?, ??) varsa, bir sonraki hamleyi yakmadan önce İleri'yi bekleyin.}
translate T EngineNetworkd {Uzak bağlantıları kabul et}
translate T EngineSelect {Mevcut motoru seçin}
translate T EngineAddLocal {Yerel bir motor ekleyin}
translate T EngineAddRemote {Uzak motor ekleme}
translate T EngineReload {Mevcut motoru yeniden yükleyin}
translate T EngineClone {Geçerli motorun bir kopyasını oluşturun}
translate T EngineDuplicate {Çoğalt}
translate T EngineDelete {Mevcut motoru sil}
translate T EngineOpenWindow {Motor Penceresini Aç}
translate T EngineShortcut {Kısayol}
translate T EngineShortcutNone {Hiçbiri}
translate T EngineShortcutWindow {Pencere %s (%s)}
translate T EngineShortcutKeys {Kısayol Tuşları}
translate T EngineShortcutKeysHelp {Her motor penceresini başlatan anahtarı seçin. Değiştir...'e, ardından istediğiniz tuş kombinasyonuna basın. Zaten başka bir komut tarafından kullanılan bir anahtar reddedildi.}
translate T EngineShortcutChange {Değiştirmek...}
translate T EngineShortcutReset {F2 ve F3'e sıfırla}
translate T EngineShortcutPress {Motor Penceresi için yeni tuş kombinasyonuna basın %s.\nÇış iptal edilir.}
translate T EngineShortcutInUse {%s anahtarı zaten başka bir komut tarafından kullanılıyor. Başka birini seç.}
translate T EngineShortcutUnsafe {Bir işlev tuşu veya Ctrl, Alt veya Command içeren bir tuş birleşimini seçin.}
translate T EngineShortcutReserved {Bu anahtar işletim sistemi veya metin düzenleme tarafından ayrılmıştır. Başka birini seç.}

# PGN window menus:
menuText T PgnFile "Dosya" 0
menuText T PgnFileCopy "Oyunu Panoya Kopyala" 0
menuText T PgnFilePrint "Dosyaya Yazdır..." 0
menuText T PgnFileClose "PGN Penceresini Kapat" 10
menuText T PgnOpt "Görüntülemek" 0
menuText T PgnOptColor "Renkli Ekran" 0
menuText T PgnOptShort "Kısa (3 satırlı) Başlık" 0
menuText T PgnOptSymbols "Sembolik Açıklamalar" 1
menuText T PgnOptIndentC "Yorumları Girintilendir" 0
menuText T PgnOptIndentV "Girinti Çeşitleri" 7
menuText T PgnOptColumn "Sütun Stili (satır başına bir hareket)" 1
menuText T PgnOptSpace "Hareket Numaralarından Sonra Boşluk" 1
menuText T PgnOptStripMarks "Renkli Kare/Ok Kodlarını Çıkarın" 1
menuText T PgnOptBoldMainLine "Ana Satır Hareketleri için Kalın Metin Kullanın" 4
menuText T PgnOptCenter "Mevcut Hareketi Ortala" 7
menuText T PgnColor "Renkler" 0
menuText T PgnColorHeader "Başlık..." 0
menuText T PgnColorAnno "Ek açıklamalar..." 0
menuText T PgnColorComments "Yorumlar..." 0
menuText T PgnColorVars "Varyasyonlar..." 0
menuText T PgnColorBackground "Arka plan..." 0
menuText T PgnColorMain "Ana hat..." 0
menuText T PgnColorCurrent "Mevcut hareketin arka planı..." 1
menuText T PgnHelp "Yardım" 0
menuText T PgnHelpPgn "PGN Yardımı" 0
menuText T PgnHelpIndex "Dizin" 0
translate T PgnWindowTitle {Gösterim - oyun %u}

# Notation pane (PGN window) button tooltips:
translate T TBLookupTooltip {Lichess'te Tablo Tabanı Araması}
translate T LichessEvalTooltip {Mevcut konum için Lichess bulut değerlendirmesi}
translate T LichessUploadTooltip {Oyunu Lichess.org'a yükleyin}
translate T ChessComTooltip {Oyunu Chess.com analiz panosunda açın}
translate T ChessDBTooltip {ChessDB.cn'de mevcut pozisyonu aç}
translate T LichessOpenExTooltip {Geçerli konum için Lichess Açılış Gezgini}
translate T LichessMonitorTooltip {Canlı güncellemeleri duraklatın/devam ettirin}

# Crosstable window menus:
menuText T CrosstabFile "Dosya" 0
menuText T CrosstabFileText "Metin Dosyasına Yazdır..." 9
menuText T CrosstabFileHtml "HTML Dosyasına Yazdır..." 9
menuText T CrosstabFileClose "Çapraz Tablo Penceresini Kapat" 0
menuText T CrosstabEdit "Düzenlemek" 0
menuText T CrosstabEditEvent "Etkinlik" 0
menuText T CrosstabEditSite "Alan" 0
menuText T CrosstabEditDate "Tarih" 0
menuText T CrosstabOpt "Görüntülemek" 0
menuText T CrosstabOptAll "Her şeyi oyna" 0
menuText T CrosstabOptSwiss "İsviçre" 0
menuText T CrosstabOptKnockout "Nakavt" 0
menuText T CrosstabOptAuto "Otomatik" 1
menuText T CrosstabOptAges "Yıllar cinsinden yaşlar" 8
menuText T CrosstabOptNats "Milliyetler" 0
menuText T CrosstabOptRatings "Derecelendirmeler" 0
menuText T CrosstabOptTitles "Başlıklar" 0
menuText T CrosstabOptBreaks "Tie-Break Skorları" 4
menuText T CrosstabOptDeleted "Silinen Oyunları Dahil Et" 8
menuText T CrosstabOptColors "Renkler (Yalnızca İsviçre tablosu)" 0
menuText T CrosstabOptColumnNumbers "Numaralı Sütunlar (Yalnızca tümünü oynat tablosu)" 2
menuText T CrosstabOptGroup "Grup Puanları" 0
menuText T CrosstabSort "Düzenlemek" 0
menuText T CrosstabSortName "İsim" 0
menuText T CrosstabSortRating "Derecelendirme" 0
menuText T CrosstabSortScore "Gol" 0
menuText T CrosstabColor "Renk" 0
menuText T CrosstabColorPlain "Düz Metin" 0
menuText T CrosstabColorHyper "Köprü metni" 0
menuText T CrosstabHelp "Yardım" 0
menuText T CrosstabHelpCross "Çapraz Tablo Yardımı" 0
menuText T CrosstabHelpIndex "Yardım Dizini" 0
translate T SetFilter {Filtreyi Ayarla}
translate T AddToFilter {Filtreye Ekle}
translate T Swiss {İsviçre}
translate T Category {Kategori}

# Opening report window menus:
menuText T OprepFile "Dosya" 0
menuText T OprepFileText "Metin Dosyasına Yazdır..." 9
menuText T OprepFileHtml "HTML Dosyasına Yazdır..." 9
menuText T OprepFileOptions "Seçenekler..." 0
menuText T OprepFileClose "Rapor Penceresini Kapat" 0
menuText T OprepFavorites "Favoriler" 1
menuText T OprepFavoritesAdd "Rapor Ekle..." 0
menuText T OprepFavoritesEdit "Rapor Sık Kullanılanlarını Düzenle..." 0
menuText T OprepFavoritesGenerate "Rapor Oluştur..." 0
menuText T OprepHelp "Yardım" 0
menuText T OprepHelpReport "Rapor Yardımını Açma" 0
menuText T OprepHelpIndex "Yardım Dizini" 0

# Header search:
translate T HeaderSearch {Başlık Arama}
translate T EndSideToMove {Oyunun sonunda hareket edilecek taraf}
translate T GamesWithNoECO {ECO'su olmayan oyunlar mı?}
translate T GameLength {Oyun uzunluğu}
translate T FindGamesWith {Bayraklı oyunları bulun}
translate T StdStart {Standart olmayan başlangıç}
translate T Promotions {Promosyonlar}
translate T Variations {Varyasyonlar}
translate T Annotations {Ek açıklamalar}
translate T DeleteFlag {Bayrağı sil}
translate T WhiteOpFlag {Beyaz açılış}
translate T BlackOpFlag {Siyah açılış}
translate T MiddlegameFlag {Oyun Ortası}
translate T EndgameFlag {Oyun Sonu}
translate T NoveltyFlag {Yenilik}
translate T PawnFlag {Piyon yapısı}
translate T TacticsFlag {Taktikler}
translate T QsideFlag {Kraliçe kanadı oyunu}
translate T KsideFlag {Şah kanadı oyunu}
translate T BrilliancyFlag {parlaklık}
translate T BlunderFlag {Hata}
translate T UserFlag {Kullanıcı}
translate T PgnContains {PGN metin içeriyor}
translate T PgnTag {Etiket}
translate T TagContains {içerir}
translate T TagValuesTip {Bu etiketin tüm değerlerini (örneğin, tüm ek açıklamaları) ve her birinin oyun sayısını listeleyin}
translate T TagValuesNone {Hiçbir oyunda "%s" etiketi yoktur.}
translate T TagValuesTotal {%1$s adlar, %2$s oyunlar}
translate T EcoCodesTotal {%1$s kodları, %2$s oyunlar}
translate T TagValuesWritten {Metin ile}
translate T TagValuesReplaceTip {Listeden bir veya daha fazla ad seçin ve bunları bununla değiştirin}
translate T TagValuesConfirm {%2$s oyunların "%1$s" etiketi "%3$s" olarak değiştirilsin mi?}
translate T Variant {Varyant}
translate T Annotator {Yorumcu}
translate T Cmnts {Yalnızca açıklamalı oyunlar}

# Game list window:
translate T GlistNumber {Sayı}
translate T GlistWhite {Beyaz}
translate T GlistBlack {Siyah}
translate T GlistWElo {W-Elo}
translate T GlistBElo {B-Elo}
translate T GlistEvent {Etkinlik}
translate T GlistSite {Alan}
translate T GlistRound {Yuvarlak}
translate T GlistDate {Tarih}
translate T GlistYear {Yıl}
translate T GlistEDate {EtkinlikTarihi}
translate T GlistResult {Sonuç}
translate T GlistLength {Uzunluk}
translate T GlistCountry {Ülke}
translate T GlistECO {EKO}
translate T GlistOpening {Açılış}
translate T GlistEndMaterial {Son Malzeme}
translate T GlistDeleted {Silindi}
translate T GlistFlags {Bayraklar}
translate T GlistVars {Varyasyonlar}
translate T GlistComments {Yorumlar}
translate T GlistAnnos {Ek açıklamalar}
translate T GlistStart {Başlangıç}
translate T GlistGameNumber {Oyun numarası}
translate T GlistAverageElo {Ortalama Elo}
translate T GlistRating {Derecelendirme}
translate T GlistFindText {Metin bul}
translate T GlistMoveField {Taşınmak}
translate T GlistEditField {Yapılandır}
translate T GlistAddField {Eklemek}
translate T GlistDeleteField {Kaldırmak}
translate T GlistWidth {Genişlik}
translate T GlistAlign {Hizala}
translate T GlistAlignL {Hizala: sola}
translate T GlistAlignR {Hizala: sağa}
translate T GlistAlignC {Hizala: merkeze}
translate T GlistColor {Renk}
translate T GlistSep {Ayırıcı}
translate T GlistCurrentSep {-- Akım --}
translate T GlistNewSort {Yeni}
translate T GlistAddToSort {Eklemek}

# base sorting
translate T GsortSort {Düzenlemek...}
translate T GsortDate {Tarih}
translate T GsortYear {Yıl}
translate T GsortEvent {Etkinlik}
translate T GsortSite {Alan}
translate T GsortRound {Yuvarlak}
translate T GsortWhiteName {Beyaz İsim}
translate T GsortBlackName {Siyah İsim}
translate T GsortECO {EKO}
translate T GsortResult {Sonuç}
translate T GsortMoveCount {Hareket Sayısı}
translate T GsortAverageElo {Ortalama Elo}
translate T GsortCountry {Ülke}
translate T GsortDeleted {Silindi}
translate T GsortEventDate {Etkinlik Tarihi}
translate T GsortWhiteElo {Beyaz Elo}
translate T GsortBlackElo {Siyah Elo}
translate T GsortComments {Yorumlar}
translate T GsortVariations {Varyasyonlar}
translate T GsortNAGs {NAG'ler}
translate T GsortAscending {Artan}
translate T GsortDescending {Azalan}
translate T GsortAdd {Eklemek}
translate T GsortStore {Mağaza}
translate T GsortLoad {Yük}

# menu shown with right mouse button down on game list.
translate T GlistRemoveSelectedFromFilter {Seçilen Oyunları Filtreden Kaldır}
translate T GlistExportSelected {Seçilen Oyunları Dışa Aktar...}
translate T GlistRemoveThisGameFromFilter  {Bu oyunu Filtreden kaldır}
translate T GlistRemoveGameAndAboveFromFilter  {Oyunu (ve üzerindeki her şeyi) Filtreden kaldır}
translate T GlistRemoveGameAndBelowFromFilter  {Oyunu (ve altındakilerin tamamını) Filtreden kaldır}
translate T GlistDeleteGame {(Un)Bu oyunu sil}
translate T GlistDeleteAllGames {Filtredeki tüm oyunları sil}
translate T GlistUndeleteAllGames {Filtredeki tüm oyunların silinmesini geri al}
translate T GlistMergeGameInBase {Oyunu Birleştir}

# Maintenance window:
translate T DatabaseName {Veritabanı Adı:}
translate T TypeIcon {Tür Simgesi:}
translate T NumOfGames {Oyunlar:}
translate T NumDeletedGames {Silinen oyunlar:}
translate T NumFilterGames {Filtredeki oyunlar:}
translate T YearRange {Yıl aralığı:}
translate T RatingRange {Derecelendirme aralığı:}
translate T Description {Tanım}
translate T Flag {Bayrak}
translate T CustomFlags {Özel bayraklar}
translate T DeleteCurrent {Mevcut oyunu sil}
translate T DeleteFilter {Filtre oyunlarını sil}
translate T DeleteAll {Tüm oyunları sil}
translate T UndeleteCurrent {Mevcut oyunun silinmesini geri al}
translate T UndeleteFilter {Filtre oyunlarını silmeyi geri al}
translate T UndeleteAll {Tüm oyunları silmeyi geri al}
translate T DeleteTwins {İkiz oyunları sil}
translate T MarkCurrent {Mevcut oyunu işaretle}
translate T MarkFilter {Filtre oyunlarını işaretle}
translate T MarkAll {Tüm oyunları işaretle}
translate T UnmarkCurrent {Mevcut oyunun işaretini kaldır}
translate T UnmarkFilter {Filtre oyunlarının işaretini kaldır}
translate T UnmarkAll {Tüm oyunların işaretini kaldır}
translate T Spellchecking {Yazım denetimi}
translate T Players {Oyuncular}
translate T Events {Olaylar}
translate T Sites {Siteler}
translate T Rounds {Turlar}
translate T DatabaseOps {Veritabanı işlemleri}
translate T ReclassifyGames {ECO sınıflandırmalı oyunlar}
translate T CompactDatabase {Kompakt veritabanı}
translate T SortDatabase {Veritabanını sırala}
translate T AddEloRatings {Elo derecelendirmeleri ekleyin}
translate T AutoloadGame {Oyun numarasını otomatik yükle}
translate T StripTags {PGN etiketlerini soyun}
translate T StripTag {Şerit etiketi}
translate T Cleaner {Temizleyici}
translate T CleanerHelp {Scid Cleaner, aşağıdaki listeden seçtiğiniz tüm bakım eylemlerini mevcut veritabanında gerçekleştirecektir.
Bu işlevleri seçerseniz, ECO sınıflandırması ve ikiz silme iletişim kutularındaki mevcut ayarlar geçerli olacaktır.}
translate T CleanerConfirm {Temizleyici bakımı bir kez başlatıldığında kesintiye uğratılamaz!

Seçtiğiniz işlevlere ve bunların geçerli ayarlarına bağlı olarak, büyük bir veritabanında bu işlem uzun zaman alabilir.

Seçtiğiniz bakım işlevlerini başlatmak istediğinizden emin misiniz?}
# Twinchecker
translate T TwinCheckUndelete {çevirmek; "u" her ikisinin de silinmesini geri alır)}
translate T TwinCheckprevPair {Önceki çift}
translate T TwinChecknextPair {Sonraki çift}
translate T TwinChecker {scidCommunity: İkiz oyun denetleyicisi}
translate T TwinCheckTournament {Turnuvadaki oyunlar:}
translate T TwinCheckNoTwin {İkiz yok}
translate T TwinCheckNoTwinfound {Bu oyun için ikiz bulunamadı.\nBu pencereyi kullanarak ikizleri göstermek için öncelikle "İkiz oyunları sil..." işlevini kullanmanız gerekir.}
translate T TwinCheckTag {Etiketleri paylaş...}
translate T TwinCheckFound1 {Scid $sonuç ikiz oyunlarını buldu}
translate T TwinCheckFound2 {ve silme bayraklarını ayarlayın}
translate T TwinCheckNoDelete {Bu veritabanında silinecek oyun yok.}
translate T TwinCriteria1 {İkiz oyunları bulmaya yönelik ayarlarınız, benzer hareketlere sahip ikiz olmayan oyunların ikiz olarak işaretlenmesine neden olabilir.}
translate T TwinCriteria2 {"Aynı hamleler" için "Hayır"ı seçerseniz renkler, etkinlik, site, tur, yıl ve ay ayarları için "Evet"i seçmeniz önerilir.\nYine de devam edip ikizleri silmek istiyor musunuz?}
translate T TwinCriteria3 {"Aynı site", "aynı tur" ve "aynı yıl" ayarlarından en az ikisi için "Evet" seçeneğini belirtmeniz önerilir.\nYine de devam edip ikizleri silmek istiyor musunuz?}
translate T TwinCriteriaConfirm {scidCommunity: İkiz ayarlarını onaylayın}
translate T TwinChangeTag "Aşağıdaki oyun etiketlerini değiştirin:\n\n"
translate T AllocRatingDescription "Bu komut, bu veritabanındaki oyunlara Elo derecelendirmeleri eklemek için mevcut yazım denetimi dosyasını kullanacaktır. Bir oyuncunun geçerli derecelendirmesi olmadığı ancak oyun sırasındaki puanının yazım denetimi dosyasında listelendiği her yerde, bu derecelendirme eklenecektir."
translate T RatingOverride "Mevcut sıfır olmayan derecelendirmelerin üzerine yaz"
translate T AddRatings "Derecelendirmeleri şuraya ekleyin:"
translate T AddedRatings {Scid, $g oyunlara $r Elo derecelendirmeleri ekledi.}

#Bookmark editor
translate T NewSubmenu "Yeni alt menü"

# Comment editor:
translate T AnnotationSymbols  {Ek Açıklama Sembolleri:}
translate T NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate T Comment {Yorum:}
translate T Format {Biçim}
translate T Bold {Gözü pek}
translate T Italic {İtalik}
translate T Underline {Altı çizili}
translate T TextColor {Metin rengi...}
translate T CommentDefaultColor {Varsayılan yorum rengi...}
translate T CommentFont {Yazı tipi...}
translate T RemoveFormatting {Biçimlendirmeyi kaldır}
translate T Family {Aile}
translate T Size {Boyut}
translate T FontSizeWarning {Yazı tipi boyutu pozitif bir tam sayı olmalıdır.}
translate T Green {Yeşil}
translate T Blue {Mavi}
translate T Red {Kırmızı}
translate T Brown {Kahverengi}
translate T CustomColor {Özel renk...}
translate T InsertMark {İşaret ekle}
translate T InsertMarkHelp {İşaret ekle/kaldır: Rengi, türü ve kareyi seçin.
Oku ekle/kaldır: İki kareye sağ tıklayın.}

# Nag buttons in comment editor:
translate T GoodMove {İyi hamle}
translate T PoorMove {Kötü hareket}
translate T ExcellentMove {Mükemmel hareket}
translate T Blunder {Hata}
translate T InterestingMove {İlginç hareket}
translate T DubiousMove {Şüpheli hamle}
translate T WhiteDecisiveAdvantage {Beyaz'ın belirleyici bir avantajı var}
translate T BlackDecisiveAdvantage {Siyahın belirleyici bir avantajı var}
translate T WhiteClearAdvantage {Beyazın bariz bir avantajı var}
translate T BlackClearAdvantage {Siyahın bariz bir avantajı var}
translate T WhiteSlightAdvantage {Beyazın hafif bir avantajı var}
translate T BlackSlightAdvantage {Siyahın hafif bir avantajı var}
translate T WhiteCrushing {Beyazın ezici bir avantajı var}
translate T BlackCrushing {Siyahın ezici bir avantajı var}
translate T Equality {Eşitlik}
translate T Unclear {Belirsiz}
translate T Diagram {Diyagram}
translate T OnlyMove {Sadece hareket et}
translate T ActiveEquality {Eşit şans, aktif pozisyon}
translate T WhiteInitiative {Beyazın inisiyatifi var}
translate T BlackInitiative {Siyahın inisiyatifi var}
translate T WhiteAttack {Beyazın atağı var}
translate T BlackAttack {Siyahın atağı var}
translate T BetterIs {Daha iyi}
translate T WorseMove {Daha kötü hamle}
translate T EquivalentMove {Eşdeğer hareket}

# Board search:
translate T BoardSearch {Pano Arama}
translate T FilterOperation {Mevcut filtrede çalışma:}
translate T SearchAllOpenDatabases {Tüm açık veritabanları}
translate T SearchAllSkipped {Bir hatanın ardından arama durduruldu. %d açık veritabanları aranmadı.}

# Choosing the databases a search runs on:
translate T SelectDatabases {Veritabanları}
translate T DBSelectTitle {Aranacak veritabanları}
translate T SelectDBPreset {Ön ayar:}
translate T DBColumnName {İsim}
translate T DBColumnStatus {Durum}
translate T DBColumnGames {Oyunlar}
translate T DBColumnMemory {Hafıza}
translate T DBColumnFile {Dosya}
translate T DBColumnFolder {Dosya}
translate T DBStatusOpen {#%s'ı aç}
translate T DBStatusClosed {Açık değil}
translate T DBSelectNone {Veritabanı seçilmedi}
translate T DBSelectOne {%s (Veritabanı %s)}
translate T DBSelectOneClosed {%s (açık değil)}
translate T DBSelectMany {%s veritabanları — %s açık değil}
translate T DBSelectPicked {%s seçildi — %s açık değil}
translate T DBSelectSearchMany {%s veritabanlarının filtreleri aranıyor.}
translate T DBSelectFailedOpen {%s veritabanları açılamadı ve aranmadı: %s}
translate T DBSelectSets {Görünümler}
translate T DBSelectSetsHint {Bir görünüm, bir aramanın sonucunu çeşitli veritabanlarında gösterir. Hassaslaştırmak için tekrar içinde arama yapın.}
translate T DBSelectSet {görüş}
translate T DBSelectSetUse {Bu görünümde ara}
translate T DBSelectSetClose {Görünümü kapat}
translate T MergedListTitle {Birleştirilmiş oyun listesi}
translate T MergedViewTitle {%s görüntüle}
translate T MergedPrev {Önceki sayfa}
translate T MergedNext {Sonraki sayfa}
translate T MergedStatus {%s veritabanları, %s oyunları; %s gösteriliyor}
translate T Number {Sayı}
translate T MergedCopyPgn {Oyunları PGN olarak kopyala}
translate T MergedOneList {Varsayılan olarak tek liste}
translate T MergedDatabases {Veritabanları (%s)}
translate T MergedPagerAuto {Otomatik (%s satırlar)}
translate T MergedPagerAll {Tüm oyunlar}
translate T MergedPagerCustom {Özel… %s}
translate T MergedPagerCustomAsk {Gelenek…}
translate T MergedPagerRows {Sayfa başına oyunlar:}
translate T MergedPagerPage {Sayfa %s ile ilgili %s}
translate T MergedMembersTitle {Veritabanları}
translate T MergedMembersAdd {Veritabanı ekle…}
translate T MergedMembersRemove {Kaldırmak}
translate T MergedNoSet {Bu görünümün bir aramanın sonucu değildir, dolayısıyla düzenlenecek veritabanları yoktur.}
translate T MergedChainGone {Bu görünümü sağlayan aramalar artık mevcut olan bir veri tabanının aynı görünüme kavuşturulamaz.}
translate T MergedReplay {Aramalar %s zayıflamaya uygulanıyor}
translate T MergedStaleDatabase {Bu listedeki bir veri tabanının saklanması. Listeyi değiştirmek için tekrar arayın.}
translate T MergedFlagFailed {%s / %s oyun değiştirilmedi: %s}
translate T SearchSetName {Görüntüle %s · %s}
translate T DBPresetReplace {Bu ada sahip bir ön ayar mevcuttur; Kaydet onun yerini alır.}
translate T DBPresetHint {Seçilen veritabanlarından önceden doldurulmuş; aynı veritabanlarına ikinci bir ön ayarı kaydetmek için adı düzenleyin.}
translate T DBPresetDelete {"%s" ön ayarı silinsin mi?}
translate T SearchResultGone {Bu sonucun geldiği oyun artık o veritabanında değil.}
translate T FilterAnd {VE (Filtreyi kısıtla)}
translate T FilterOr {VEYA (Filtreye ekle)}
translate T FilterIgnore {IGNORE (Filtreyi sıfırla)}
translate T FilterInvert {Ters çevir}
translate T SearchType {Arama türü:}
translate T SearchBoardExact {Tam konum (tüm parçalar aynı karelerde)}
translate T SearchBoardPawns {Piyonlar (aynı malzeme, tüm piyonlar aynı karelerde)}
translate T SearchBoardFiles {Dosyalar (aynı malzeme, tüm piyonlar aynı dosyalar üzerinde)}
translate T SearchBoardAny {Herhangi biri (her yerde aynı malzeme, piyonlar ve parçalar)}
translate T SearchInRefDatabase {Referans veritabanında ara}
translate T LookInVars {Varyasyonlara bakın}

# Moves search:
translate T MovesSearchHint {SAN sırayla hareket eder; e4 e5 Af3. "?" herhangi bir hareketle eşleşir.}
translate T LastMoveIsMate {Son hamle dostum}

# Material search:
translate T MaterialSearch {Malzeme Arama}
translate T Material {Malzeme}
translate T Patterns {Desenler}
translate T Zero {Sıfır}
translate T Any {Herhangi}
translate T CurrentBoard {Mevcut Yönetim Kurulu}
translate T CommonEndings {Ortak Sonlar}
translate T CommonPatterns {Ortak Desenler}
translate T MaterialDiff {Malzeme farkı}
translate T squares {kareler}
translate T SameColor {Aynı renk}
translate T OppColor {Zıt renk}
translate T Either {Herhangi biri}
translate T MoveNumberRange {Numara aralığını taşı}
translate T MatchForAtLeast {En azından eşleş}
translate T HalfMoves {yarım hamle}

# Common endings in material search:
translate T EndingPawns {Piyon sonları}
translate T EndingRookVsPawns {Kale ve Piyon(lar)}
translate T EndingRookPawnVsRook {Kale ve 1 Piyon Kaleye Karşı}
translate T EndingRookPawnsVsRook {Kale ve Piyon(lar) Kaleye Karşı}
translate T EndingRooks {Kale ve Kale sonları}
translate T EndingRooksPassedA {Geçilmiş bir piyonla Kale vs. Kale sonları}
translate T EndingRooksDouble {Çift Kale sonları}
translate T EndingBishops {Bishop vs. Bishop sonları}
translate T EndingBishopVsKnight {Piskopos ve Şövalye sonları}
translate T EndingKnights {Şövalye vs. Şövalye sonları}
translate T EndingQueens {Kraliçe vs. Kraliçe sonları}
translate T EndingQueenPawnVsQueen {Vezir ve 1 Piyon Vezir'e Karşı}
translate T BishopPairVsKnightPair {İki Fil, İki At'a Karşı oyun ortası}

# Common patterns in material search:
translate T PatternWhiteIQP {Beyaz IQP}
translate T PatternWhiteIQPBreakE6 {Beyaz IQP: d4-d5 kırılması vs. e6}
translate T PatternWhiteIQPBreakC6 {Beyaz IQP: d4-d5 kırılması vs. c6}
translate T PatternBlackIQP {Siyah IQP}
translate T PatternWhiteBlackIQP {Beyaz IQP ve Siyah IQP}
translate T PatternCoupleC3D4 {Beyaz c3+d4 İzole Piyon Çifti}
translate T PatternHangingC5D5 {c5 ve d5'te Siyah Asılı Piyonlar}
translate T PatternMaroczy {Maroczy Center (c4 ve e4'te Piyonlarla)}
translate T PatternRookSacC3 {c3'te Kale Kurban}
translate T PatternKc1Kg8 {O-O-O'ya karşı O-O (Şc1'e karşı Şg8)}
translate T PatternKg1Kc8 {O-O'ya karşı O-O-O (Şg1'e karşı Şc8)}
translate T PatternLightFian {Işık Kare Fianchettos (Fil-g2 ve Piskopos-b7)}
translate T PatternDarkFian {Karanlık Kare Fianchettos (Fil-b2 ve Piskopos-g7)}
translate T PatternFourFian {Dört Fianchetto (b2,g2,b7,g7'deki Filler)}

# Game saving:
translate T SaveExtraTagsHint {Ekstra Etiketler: (örnek format: Açıklayıcı "Anand, V")}
translate T Today {Bugün}
translate T ClassifyGame {Oyunu sınıflandır}

# Setup position:
translate T EmptyBoard {Boş tahta}
translate T InitialBoard {İlk tahta}
translate T Chess960Position: {Satranç960 konumu (0-959):}
translate T SideToMove {Taşınacak taraf}
translate T MoveNumber {Numarayı taşı}
translate T Castling {Rok yapma}
translate T EnPassantFile {En Passant dosyası}
translate T ClearFen {FEN'i temizle}
translate T PasteFen {FEN'i yapıştır}

translate T SaveAndContinue {Kaydet ve devam et}
translate T DiscardChangesAndContinue {Değişiklikleri atın ve devam edin}
translate T GoBack {Geri gitmek}

# Replace move dialog:
translate T ReplaceMove {Taşımayı değiştir}
translate T AddNewVar {Yeni varyasyon ekle}
translate T NewMainLine {Yeni Ana Hat}
translate T ReplaceMoveMessage {Burada zaten bir hareket var.

Ondan sonraki tüm hamleleri atarak onu değiştirebilir veya hamlenizi yeni bir varyasyon olarak ekleyebilirsiniz.

(Seçenekler:Hareketler menüsündeki "Hareketleri değiştirmeden önce sor" seçeneğini kapatarak gelecekte bu mesajın görülmesini önleyebilirsiniz.)}

# Make database read-only dialog:
translate T ReadOnlyDialog {Bu veritabanını salt okunur yaparsanız hiçbir değişikliğe izin verilmeyecektir.
Hiçbir oyun kaydedilemez, değiştirilemez ve silme işaretleri değiştirilemez.
Herhangi bir sıralama veya ECO sınıflandırması sonucu geçici olacaktır.

Veritabanını kapatıp açarak kolaylıkla tekrar yazılabilir hale getirebilirsiniz.

Bu veritabanını gerçekten salt okunur yapmak istiyor musunuz?}

# Clear game dialog:
translate T ClearGameDialog {Bu oyun değiştirildi.

Gerçekten devam edip yapılan değişiklikleri silmek istiyor musunuz?}

# Exit dialog:
translate T ExitDialog {Gerçekten Scid'den çıkmak istiyor musun?}
translate T ExitUnsaved {Aşağıdaki veritabanlarında kaydedilmemiş oyun değişiklikleri var. Şimdi çıkarsanız bu değişiklikler kaybolacak.}

# Import window:
translate T PasteCurrentGame {Mevcut oyunu yapıştır}
translate T ImportHelp1 {Yukarıdaki çerçeveye PGN formatında bir oyun girin veya yapıştırın.}
translate T ImportHelp2 {Oyunu içe aktarırken oluşan hatalar burada gösterilecektir.}
translate T OverwriteExistingMoves {Mevcut hamlelerin üzerine yazılsın mı?}

# ECO Browser:
translate T ECOAllSections {tüm ECO bölümleri}
translate T ECOSection {EKO bölümü}
translate T ECOSummary {Özet}
translate T ECOFrequency {Alt kodların sıklığı}

# Opening Report:
translate T OprepReportFor {Şunun için rapor:}
translate T OprepTitle {Açılış Raporu}
translate T OprepReport {Rapor}
translate T OprepGenerated {Tarafından oluşturuldu}
translate T OprepStatsHist {İstatistik ve Tarih}
translate T OprepStats {İstatistikler}
translate T OprepStatAll {Tüm rapor oyunları}
translate T OprepStatBoth {Her ikisi de derecelendirildi}
translate T OprepStatSince {O zamandan beri}
translate T OprepOldest {En eski oyunlar}
translate T OprepNewest {En yeni oyunlar}
translate T OprepPopular {Mevcut popülerlik}
translate T OprepFreqAll {Tüm yıllardaki sıklık:}
translate T OprepFreq1   {1 yıldan bugüne:}
translate T OprepFreq5   {5 yıldan bugüne:}
translate T OprepFreq10  {10 yıl sonra bugün:}
translate T OprepEvery {her %u oyunda bir kez}
translate T OprepUp {tüm yıllardan %u%s artış}
translate T OprepDown {tüm yıllardan %u%s düşüş}
translate T OprepSame {tüm yıllardan beri değişiklik yok}
translate T OprepMostFrequent {En sık oynayanlar}
translate T OprepMostFrequentOpponents {En sık rakipler}
translate T OprepRatingsPerf {Derecelendirmeler ve Performans}
translate T OprepAvgPerf {Ortalama derecelendirmeler ve performans}
translate T OprepWRating {Beyaz derecelendirmesi}
translate T OprepBRating {Siyah derecelendirmesi}
translate T OprepWPerf {Beyaz performansı}
translate T OprepBPerf {Siyah performansı}
translate T OprepHighRating {En yüksek ortalama puana sahip oyunlar}
translate T OprepTrends {Sonuç Eğilimleri}
translate T OprepResults {Sonuç uzunlukları ve frekansları}
translate T OprepLength {Oyun uzunluğu}
translate T OprepFrequency {Sıklık}
translate T OprepWWins {Beyaz kazanır:}
translate T OprepBWins {Siyah kazanır:}
translate T OprepDraws {Çekilişler:}
translate T OprepWholeDB {tüm veritabanı}
translate T OprepShortest {En kısa galibiyet}
translate T OprepMovesThemes {Hareketler ve Temalar}
translate T OprepMoveOrders {Rapor konumuna ulaşan siparişleri taşıyın}
translate T OprepMoveOrdersOne \
  {Bu konuma ulaşan tek bir hamle emri vardı:}
translate T OprepMoveOrdersAll \
  {Bu konuma ulaşan %u hamle emri vardı:}
translate T OprepMoveOrdersMany \
  {Bu pozisyona ulaşan %u hamle emri vardı. En üstteki %u:}
translate T OprepMovesFrom {Rapor konumundan hareket eder}
translate T OprepMostFrequentEcoCodes {En sık kullanılan ECO kodları}
translate T OprepThemes {Konumsal Temalar}
translate T OprepThemeDescription {Her oyunun ilk %u hamlesindeki temaların sıklığı}
translate T OprepThemeSameCastling {Aynı tarafta rok yapma}
translate T OprepThemeOppCastling {Karşıt rok}
translate T OprepThemeNoCastling {Her iki kral da kaleyi terk etti}
translate T OprepThemeKPawnStorm {Şah kanadı piyon fırtınası}
translate T OprepThemeQueenswap {Kraliçeler değişti}
translate T OprepThemeWIQP {Beyaz İzole Vezir Piyon}
translate T OprepThemeBIQP {Siyah İzole Vezir Piyon}
translate T OprepThemeWP567 {Beyaz Piyon 5/6/7. Sırada}
translate T OprepThemeBP234 {2/3/4. Sıradaki Kara Piyon}
translate T OprepThemeOpenCDE {c/d/e dosyasını aç}
translate T OprepTheme1BishopPair {Sadece bir tarafta Bishop çifti var}
translate T OprepEndgames {Oyunsonları}
translate T OprepReportGames {Oyunları bildir}
translate T OprepAllGames    {Tüm oyunlar}
translate T OprepEndClass {Her oyunun sonunda materyal}
translate T OprepTheoryTable {Teori Tablosu}
translate T OprepTableComment {En yüksek puan alan %u oyundan oluşturuldu.}
translate T OprepExtraMoves {Teori tablosundaki ekstra not hareketleri}
translate T OprepMaxGames {Teori tablosundaki maksimum oyunlar}
translate T OprepMergeMoves {Birleştirilmiş oyunlar için taşıma sınırı}
translate T OprepMergeUnique {Yalnızca benzersiz oyunları birleştir}
translate T OprepViewHTML {HTML'yi görüntüle}

# Player Report:
translate T PReportTitle {Oyuncu Raporu}
translate T PReportColorWhite {Beyaz parçalarla}
translate T PReportColorBlack {Siyah parçalarla}
translate T PReportMoves {%s'dan sonra}
translate T PReportOpenings {Açılışlar}
translate T PReportClipbase {Klip tabanını boşaltın ve eşleşen oyunları ona kopyalayın}

# Piece Tracker window:
translate T TrackerSelectSingle {Farenin sol tuşu bu parçayı seçer.}
translate T TrackerSelectPair {Farenin sol tuşu bu parçayı seçer; sağ tuş aynı zamanda kardeşini de seçer.}
translate T TrackerSelectPawn {Farenin sol tuşu bu piyonu seçer; sağ tuş 8 piyonun tamamını seçer.}
translate T TrackerStat {İstatistik}
translate T TrackerGames {Kareye hamle yapılan oyunların %'si}
translate T TrackerTime {Her karede zaman yüzdesi}
translate T TrackerMoves {Hareketler}
translate T TrackerMovesStart {İzlemenin başlaması gereken hareket numarasını girin.}
translate T TrackerMovesStop {İzlemenin durması gereken hareket numarasını girin.}

# Game selection dialogs:
translate T SelectAllGames {Veritabanındaki tüm oyunlar}
translate T SelectFilterGames {Yalnızca filtredeki oyunlar}
translate T SelectTournamentGames {Yalnızca mevcut turnuvadaki oyunlar}
translate T SelectOlderGames {Sadece eski oyunlar}

# Delete Twins window:
translate T TwinsNote {İkiz olabilmek için iki oyunun en az aynı iki oyuncuya sahip olması gerekir ve aşağıda belirleyebileceğiniz kriterler vardır. Bir çift ikiz bulunduğunda daha kısa olan oyun silinir. İpucu: İkiz tespitini iyileştirdiğinden, ikizleri silmeden önce veritabanında yazım denetimi yapmak en iyisidir.}
translate T TwinsCriteria {Kriterler: İkiz oyunların sahip olması gerekenler...}
translate T TwinsWhich {Hangi oyunları inceleyin}
translate T TwinsColors {Aynı oyuncu renkleri}
translate T TwinsEvent {Aynı olay}
translate T TwinsSite {Aynı site}
translate T TwinsRound {Aynı tur}
translate T TwinsYear {Aynı yıl}
translate T TwinsMonth {Aynı ay}
translate T TwinsDay {Aynı gün}
translate T TwinsResult {Aynı sonuç}
translate T TwinsECO {Aynı ECO kodu}
translate T TwinsMoves {Aynı hareketler}
translate T TwinsPlayers {Oyuncu adlarının karşılaştırılması}
translate T TwinsPlayersExact {Tam eşleşme}
translate T TwinsPlayersPrefix {Sadece ilk 4 harf}
translate T TwinsWhen {İkiz oyunları silerken}
translate T TwinsSkipShort {5 hamlenin altındaki tüm oyunları yoksay}
translate T TwinsUndelete {Önce tüm oyunların silinmesini geri alın}
translate T TwinsSetFilter {Silinen tüm ikiz oyunlara filtre ayarla}
translate T TwinsComments {Oyunları her zaman yorumlarla birlikte tutun}
translate T TwinsVars {Oyunları her zaman varyasyonlarla saklayın}
translate T TwinsDeleteWhich {Oyunu sil}
translate T TwinsDeleteShorter {Daha kısa oyun}
translate T TwinsDeleteOlder {Daha küçük oyun numarası}
translate T TwinsDeleteNewer {Daha büyük oyun numarası}
translate T TwinsDelete {Oyunları sil}

# Name editor window:
translate T NameEditType {Düzenlenecek adın türü}
translate T NameEditSelect {Düzenlenecek oyunlar}
translate T NameEditReplace {Yer değiştirmek}
translate T NameEditWith {ile}
translate T NameEditMatches {Eşleşmeler: Seçmek için Ctrl+1 ila Ctrl+9 tuşlarına basın}
translate T NameEditWildcard {İsimler için joker karakter: * = herhangi bir karakter (1* = 1 ile başlar, *Whelan = Whelan ile biter)}

# Check games window:
translate T CheckGames {Oyunları kontrol et}
translate T CheckGamesWhich {Oyunları kontrol et}
translate T CheckAll {Tüm oyunlar}
translate T CheckSelectFilterGames {Yalnızca filtredeki oyunlar}

# Classify window:
translate T Classify {Sınıflandırmak}
translate T ClassifyWhich {ECO-Hangi oyunları sınıflandırın}
translate T ClassifyAll {Tüm oyunlar (eski ECO kodlarının üzerine yazın)}
translate T ClassifyYear {Geçen yıl oynanan tüm oyunlar}
translate T ClassifyMonth {Geçen ay oynanan tüm oyunlar}
translate T ClassifyNew {Yalnızca henüz ECO kodu olmayan oyunlar}
translate T ClassifyCodes {Kullanılacak ECO Kodları}
translate T ClassifyBasic {Yalnızca temel kodlar ("B12", ...)}
translate T ClassifyExtended {Scid uzantıları ("B12j", ...)}
translate T ClassifyResult {ECO sınıflandırması tamamlandı: $result oyun(lar)ı güncellendi.}

# Compaction:
translate T NameFile {Ad dosyası}
translate T GameFile {Oyun dosyası}
translate T Names {İsimler}
translate T Unused {Kullanılmayan}
translate T SizeKb {Boyut (kb)}
translate T CurrentState {Mevcut Durum}
translate T AfterCompaction {Sıkıştırmadan sonra}
translate T CompactNames {Kompakt ad dosyası}
translate T CompactGames {Kompakt oyun dosyası}
translate T NoUnusedNames "Kullanılmayan ad olmadığından ad dosyası zaten tamamen sıkıştırılmıştır."
translate T NoUnusedGames "Oyun dosyası zaten tamamen sıkıştırılmıştır."
translate T GameFileCompacted {Veritabanının oyun dosyası sıkıştırıldı.}

# Sorting:
translate T SortCriteria {Kriterler}
translate T AddCriteria {Kriter ekle}
translate T CommonSorts {Yaygın türler}
translate T Sort {Düzenlemek}

# Exporting:
translate T AddToExistingFile {Mevcut bir dosyaya oyun ekleme}
translate T ExportComments {Yorumları dışa aktar}
translate T ExportVariations {İhracat varyasyonları}
translate T IndentComments {Yorumları girintile}
translate T IndentVariations {Girinti varyasyonları}
translate T ExportColumnStyle {Sütun stili (satır başına bir hareket)}
translate T ExportSymbolStyle {Sembolik açıklama stili:}
translate T ExportStripMarks {Yorumlardaki kare/ok işareti\nkodlarını kaldırın}
translate T OptionsExportEol {Satır sonları:}
translate T OptionsExportEolNative {Yerli}
translate T OptionsPGNExport {PGN Dışa Aktarımı}
translate T OptionsTagOrderIntro {Oyun yazarken kalan PGN etiketlerinin sırası. Yedi Etiket Listesi her zaman PGN standardına göre ilk olarak yazılır.}
translate T OptionsTagOrderStr {Yedi Etiket Listesi (sabit): Etkinlik, Site, Tarih, Yuvarlak, Beyaz, Siyah, Sonuç}
translate T OptionsTagOrderWhite {Beyaz derecelendirmesi}
translate T OptionsTagOrderBlack {Siyah derecelendirmesi}
translate T OptionsTagOrderOthers {Diğer etiketler}
translate T OptionsTagOrderSort {Diğer etiketleri alfabetik olarak sıralayın (aksi takdirde orijinal sıra)}
translate T Up {Yukarı}
translate T Down {Aşağı}

# Goto game/move dialogs:
translate T LoadGameNumber {Yüklenecek oyun numarasını girin:}
translate T GotoMoveNumber {Hareket numarasına git:}

# Copy games dialog:
translate T CopyAllGames {Tüm oyunları şuraya kopyala:}
translate T CopyGames {Oyunları kopyala}
translate T CopyConfirm {Gerçekten kopyalamak istiyor musun?
 [::utils::thousands $nGamesToCopy] filtrelenmiş oyunlar
 "$fromName" veritabanında
 "$targetName" veritabanına mı?}
translate T CopyErr {Oyunlar kopyalanamıyor}
translate T CopyErrSource {kaynak veritabanı}
translate T CopyErrTarget {hedef veritabanı}
translate T CopyErrNoGames {Filtresinde oyun yok}
translate T CopyErrReadOnly {salt okunurdur}
translate T CopyErrNotOpen {açık değil}

# Colors:
translate T LightSquares {Açık kareler}
translate T DarkSquares {Koyu kareler}
translate T PickColorFromScreen {Ekrandan renk seç}
translate T SaveCurrentColors {Mevcut renkleri kaydet}
translate T SaveCurrentColorsHint {Mevcut pano renklerini ön ayar listesine ekleyin}
translate T RemoveSavedColor {Kaydedilen bu renk ön ayarını kaldırın}
translate T ColorPresetExists {Bu renkler zaten %d ön ayarı olarak kaydedildi}
translate T SelectedSquares {Seçilen kareler}
translate T SuggestedSquares {Önerilen hareket kareleri}
translate T WhitePieces {Beyaz parçalar}
translate T BlackPieces {Siyah parçalar}
translate T WhiteBorder {Beyaz kenarlık}
translate T BlackBorder {Siyah kenarlık}

# Novelty window:
translate T FindNovelty {Yenilik Bul}
translate T Novelty {Yenilik}
translate T NoveltyInterrupt {Yenilik arayışı kesintiye uğradı}
translate T NoveltyNone {Bu oyun için herhangi bir yenilik bulunamadı}
translate T NoveltyHelp {Scid, mevcut oyunda seçilen veritabanında veya ECO açılış kitabında bulunmayan bir konuma ulaşan ilk hamleyi bulacaktır.}

# Sounds configuration:
translate T SoundsFolder {Ses Dosyaları Klasörü}
translate T SoundsFolderHelp {Klasör King.wav, a.wav, 1.wav, vb. dosyalarını içermelidir.}
translate T SoundsTheme {Ses teması}
translate T SoundsThemeDefault {Varsayılan (Scid)}
translate T SoundsThemeHelp {Hareket/olay sesleri seçilen temadan gelir. Özel bir tema eklemek için kendi seslerinizin bulunduğu bir klasörü temalar dizinine kopyalayın.}
translate T SoundsAnnounceOptions {Duyuru Seçeneklerini Taşı}
translate T SoundsAnnounceNew {Yeni hamleleri yapıldıkça duyurun}
translate T SoundsMoveSoundOnly {Yalnızca sesi taşı (duyuruları devre dışı bırak)}
translate T SoundsAnnounceForward {Bir hamle ileri giderken hamleleri duyurun}
translate T SoundsAnnounceBack {Geri çekilirken veya bir hamle geri giderken duyurun}
translate T SoundsAnnotationCues {İlerlerken ek açıklamalar (!!, !, !?, ?!, ?, ??) ve yorumlar için sesli ipuçları}
translate T SoundsSoundDisabled {Scid başlangıçta Snack ses paketini bulamadı;\nSes devre dışı.}

# Upgrading databases:
translate T Upgrading {Yükseltme}
translate T ConfirmOpenNew {Bu, Scid 4'te açılamayan eski formatlı (Scid 3) bir veritabanıdır, ancak yeni formatlı (Scid 4) versiyonu zaten oluşturulmuştur.

Veritabanının yeni formatlı sürümünü açmak istiyor musunuz?}
translate T ConfirmUpgrade {Bu eski formatlı (Scid 3) bir veritabanıdır. Scid 4'te kullanılmadan önce veritabanının yeni formatlı bir sürümü oluşturulmalıdır.

Yükseltme, veritabanının yeni bir sürümünü oluşturacak ve ardından orijinal dosyaları kaldıracaktır.

Bu biraz zaman alabilir ancak yalnızca bir kez yapılması yeterlidir. Çok uzun sürerse iptal edebilirsiniz.

Bu veritabanını şimdi yükseltmek istiyor musunuz?}

# Recent files options:
translate T RecentFilesMenu {Dosya menüsündeki son dosyaların sayısı}
translate T RecentFilesExtra {Ekstra alt menüdeki son dosyaların sayısı}

# My Player Names options:
translate T MyPlayerNamesDescription {Tercih ettiğiniz oyuncu adlarının listesini her satıra bir ad gelecek şekilde aşağıya girin. Joker karakterlere (örneğin herhangi bir tek karakter için "?", herhangi bir karakter dizisi için "*") izin verilir.
Listede bir oyuncu bulunan bir oyun her yüklendiğinde, oyunu o oyuncunun bakış açısından göstermek için gerekirse ana pencere satranç tahtası döndürülecektir.}

# Computer Tournament:
translate T configComp {Turnuvayı Yapılandır}
translate T Tournament {Turnuva}
translate T Available {Mevcut}
translate T Selected {Seçildi}
translate T RoundRobin {Yuvarlak Robin}
translate T Gauntlet {Eldiven}
translate T CompGameNext {Sonraki oyun:}
translate T TimeperGame {Oyun Başına Süre}
translate T TimeperMove {Hareket başına süre}
translate T compStoreTime {Mağaza Süresi:}
translate T Clock {Saat}
translate T compConcurrent {Eşzamanlı oyunlar:}
translate T compShowBoards {Panoları Göster}
translate T compCarousel {Atlıkarınca sistemi}
translate T compSaveEval {Değerlendirmeyi kaydet}
translate T compCanceledGames {İptal edilen veya zaman aşımına uğrayan oyunlar:}
translate T Replay {Tekrar oynat}
translate T compStart {Başlangıç}
translate T compSave {Her oyundan sonra kaydet}
translate T compStop {Eylemin bitiminden sonra dur. oyun}
translate T compRunning {Turnuva devam ediyor}
translate T Restart {Tekrar başlat}
translate T compFinished {Turnuva bitti}
translate T compStopped {Turnuva durduruldu}
translate T compForceDraw {Çekmeye Zorla}
translate T compForceResign {İstifaya Zorla}
translate T compAfterMove {Taşındıktan sonra:}
translate T compNumMoves {Hareket Sayısı:}
translate T compScoreLess {Puan <:}
translate T compScoreGreater {Puan >:}
translate T compRepeatReverse {Ters yönde tekrarla}

#Coach
translate T showblunderexists {hatanın var olduğunu göster}
translate T showblundervalue {gaf değerini göster}
translate T showscore {puanı göster}
translate T coachgame {antrenör oyunu}
translate T white {beyaz}
translate T black {siyah}
translate T both {ikisi birden}
translate T configurePlayEngine {Motora Karşı Oyna}
translate T UseChessClock {Satranç saatini kullan}
translate T Play {Oynamak}
translate T Noblunder {Hata yok}
translate T blunder {gaf}
translate T Noinfo {-- Bilgi yok --}
translate T moveblunderthreshold {kayıp daha büyükse hamle bir hatadır}
translate T limitanalysis {motor analiz süresini sınırlayın}
translate T seconds {saniye}
translate T Abort {İptal et}
translate T Resume {Sürdürmek}
translate T OutOfOpening {Açılış dışı}
translate T NotFollowedLine {Çizgiyi takip etmedin}
translate T DoYouWantContinue {Devam etmek istiyor musun?}
translate T CoachIsWatching {Koç izliyor}
translate T Ponder {Kalıcı düşünme}
translate T LimitELO {ELO gücünü sınırlayın}
translate T DubiousMovePlayedTakeBack {Şüpheli bir hamle yapıldı, geri almak ister misin?}
translate T WeakMovePlayedTakeBack {Zayıf hamle oynandı, geri almak ister misin?}
translate T BadMovePlayedTakeBack {Kötü hamle oynandı, geri almak ister misin?}
translate T Iresign {istifa ediyorum}
translate T ResultSaved {Sonuç kaydedildi}
translate T yourmoveisnotgood {hareketin iyi değil}
translate T EndOfVar {Varyasyonun sonu}
translate T Openingtrainer {Açılış eğitmeni}
translate T DisplayCM {Aday hareketlerini görüntüle}
translate T DisplayCMValue {Aday hamle değerini görüntüle}
translate T DisplayOpeningStats {İstatistikleri göster}
translate T ShowReport {Raporu göster}
translate T NumberOfGoodMovesPlayed {iyi hamleler oynandı}
translate T NumberOfDubiousMovesPlayed {oynanan şüpheli hamleler}
translate T NumberOfMovesPlayedNotInRepertoire {repertuvarda çalınmayan hareketler}
translate T NumberOfTimesPositionEncountered {karşılaşılan konum sayısı}
translate T PlayerBestMove  {Yalnızca en iyi hamlelere izin ver}
translate T OpponentBestMove {Rakip en iyi hamleleri oynuyor}
translate T OnlyFlaggedLines {Yalnızca işaretli hatlar}
translate T resetStats {İstatistikleri sıfırla}
translate T Repertoiretrainingconfiguration {Repertuar eğitimi yapılandırması}
translate T Loadingrepertoire {Repertuar yükleniyor}
translate T Movesloaded {Yüklenen hamleler}
translate T Repertoirenotfound {Repertuar bulunamadı}
translate T Openfirstrepertoirewithtype {İlk önce simge/türün sağ tarafa ayarlandığı bir repertuar veritabanını açın}
translate T Movenotinrepertoire {Repertuarda olmayan hareket}
translate T PositionsInRepertoire {Repertuardaki pozisyonlar}
translate T PositionsNotPlayed {Oynanmayan pozisyonlar}
translate T PositionsPlayed {Oynanan pozisyonlar}
translate T Success {Başarı}
translate T DubiousMoves {Şüpheli hareketler}
translate T OutOfRepertoire {Repertuar Dışı}
translate T ConfigureTactics {Taktikleri yapılandırın}
translate T ResetScores {Puanları sıfırla}
translate T LoadingBase {Yükleme tabanı}
translate T Tactics {Taktikler}
translate T ShowSolution {Çözümü göster}
translate T NextExercise {Sonraki egzersiz}
translate T PrevExercise {Önceki egzersiz}
translate T StopTraining {Antrenmanı durdur}
translate T Next {Sonraki}
translate T ResettingScore {Puan sıfırlanıyor}
translate T LoadingGame {Oyun yükleniyor}
translate T MateFound {Eş bulundu}
translate T BestSolutionNotFound {En iyi çözüm bulunamadı!}
translate T MateNotFound {Arkadaş bulunamadı}
translate T ShorterMateExists {Daha kısa eş mevcut}
translate T ScorePlayed {Oynanan puan}
translate T Expected {beklenen}
translate T ChooseTrainingBase {Eğitim tabanını seçin}
translate T Thinking {Düşünme}
translate T AnalyzeDone {Analiz tamamlandı}
translate T WinWonGame {Kazan kazan oyunu}
translate T TacticsEngineStartFail {Taktik motoru başlatılamadı: %s}
translate T TacticsEngineGone {Taktik motoru durdu: %s}
translate T TacticsNoAssessment {Motor bu pozisyon için değerlendirme döndürmedi}
translate T Lines {çizgiler}
translate T ConfigureUCIengine {UCI motorunu yapılandırma}
translate T SpecificOpening {Özel açılış}
translate T StartNewGame {Yeni oyuna başla}
translate T Opening {Açılış}
translate T StartFromCurrentPosition {Geçerli konumdan başla}
translate T ShowDigitalClock {Show digital clock}
translate T ClockFromGame {Start from the time recorded in the game}
translate T ClocksContinued {Clocks continued from the game}
translate T ClocksRestarted {Clocks restarted}
translate T FixedDepth {Sabit derinlik}
translate T Nodes {Düğümler}
translate T Depth {Derinlik}
translate T Time {Zaman}
translate T SecondsPerMove {Hareket başına saniye}
translate T Engine {Motor}
translate T TimeMode {Zaman modu}
translate T TimeBonus {Zaman + bonus}
translate T TimeMin {dk.}
translate T TimeSec {saniye}
translate T AllExercisesDone {Tüm egzersizler yapıldı}
translate T FindOpeningErrors {Açılış hatalarını bulun}
translate T MarkTacticalExercises {Taktik egzersizleri işaretleyin}
translate T UseBook {Kitabı kullan}
translate T MultiPV {Çoklu varyasyonlar}
translate T Hash {Karma bellek}
translate T OwnBook {Motor kitabını kullan}
translate T BookFile {Açılış kitabı}
translate T AddScoreToShortAnnotations {Ek açıklamalara puan ekleyin}
translate T AddScoreToAllMoves {Tüm hamlelere puan ekle}
translate T Export {İhracat}
translate T BookPartiallyLoaded {Kitap kısmen yüklendi}
# Opening names used in tacgame.tcl
translate T Reti {Reti}
translate T English {İngilizce}
translate T d4Nf6Miscellaneous {1.d4 Af6 Çeşitli}
translate T Trompowsky {Trompowsky}
translate T Budapest {Budapeşte}
translate T OldIndian {Eski Hint}
translate T BenkoGambit {Benko Gambiti}
translate T ModernBenoni {Modern Benoni}
translate T DutchDefence {Hollanda Savunması}
translate T Scandinavian {İskandinav}
translate T AlekhineDefence {Alekhine Savunması}
translate T Pirc {Pirc}
translate T CaroKann {Caro-Kann}
translate T CaroKannAdvance {Caro-Kann İlerlemesi}
translate T Sicilian {Sicilya}
translate T SicilianAlapin {Sicilyalı Alapin}
translate T SicilianClosed {Sicilya Kapalı}
translate T SicilianRauzer {Sicilyalı Rauzer}
translate T SicilianDragon {Sicilya Ejderhası}
translate T SicilianScheveningen {Sicilyalı Scheveningen}
translate T SicilianNajdorf {Sicilyalı Najdorf}
translate T OpenGame {Oyunu Aç}
translate T Vienna {Viyana}
translate T KingsGambit {Şah Gambiti}
translate T RussianGame {Rus Oyunu}
translate T ItalianTwoKnights {İtalyanca/İki Şövalye}
translate T Spanish {İspanyol}
translate T SpanishExchange {İspanyol Değişimi}
translate T SpanishOpen {İspanya Açık}
translate T SpanishClosed {İspanyolca Kapalı}
translate T FrenchDefence {Fransız Savunması}
translate T FrenchAdvance {Fransız Avansı}
translate T FrenchTarrasch {Fransız Tarrasch'ı}
translate T FrenchWinawer {Fransız Winawer}
translate T FrenchExchange {Fransız Değişimi}
translate T QueensPawn {Kraliçe'nin Piyonu}
translate T Slav {Slav}
translate T QGA {QGA}
translate T QGD {QGD}
translate T QGDExchange {QGD Değişimi}
translate T SemiSlav {Yarı Slav}
translate T QGDwithBg5 {Bg5 ile QGD}
translate T QGDOrthodox {QGD Ortodoks}
translate T Grunfeld {Grünfeld}
translate T GrunfeldExchange {Grünfeld Borsası}
translate T GrunfeldRussian {Grünfeld Rusça}
translate T Catalan {Katalanca}
translate T CatalanOpen {Katalan Açık}
translate T CatalanClosed {Katalanca Kapalı}
translate T QueensIndian {Kraliçe'nin Hint}
translate T NimzoIndian {Nimzo-Hint}
translate T NimzoIndianClassical {Nimzo-Hint Klasik}
translate T NimzoIndianRubinstein {Nimzo-Hint Rubinstein}
translate T KingsIndian {Kral Hint}
translate T KingsIndianSamisch {Kralın Hint Sämisch'i}
translate T KingsIndianMainLine {King'in Hint Ana Hattı}

# FICS
translate T ConfigureFics {FICS'i yapılandırma}
translate T FICSGuest {Misafir olarak giriş yap}
translate T FICSServerPort {Sunucu bağlantı noktası}
translate T FICSServerAddress {IP Adresi}
translate T FICSRefresh {Yenile}
translate T FICSTimesealPort {Zaman mühürü bağlantı noktası}
translate T FICSSilence {Konsol filtresi}
translate T FICSOffers {Teklifler}
translate T FICSConsole {Konsol}
translate T FICSGames {Oyunlar}
translate T FICSUnobserve {Oyunu izlemeyi bırak}
translate T FICSProfile {Geçmişinizi ve profilinizi görüntüleyin}
translate T FICSRelayedGames {Aktarılan oyunlar}
translate T FICSFindOpponent {Rakip bul}
translate T FICSTakeback {Geri alma}
translate T FICSTakeback2 {Geri alma 2}
translate T FICSInitTime {Başlangıç ​​zamanı (dak)}
translate T FICSIncrement {Artış (sn)}
translate T FICSRatedGame {Puanlı Oyun}
translate T FICSAutoColour {otomatik}
translate T FICSManualConfirm {manuel olarak onayla}
translate T FICSFilterFormula {Formülle filtrele}
translate T FICSIssueSeek {Sorun arama}
translate T FICSChallenge {Meydan okumak}
translate T FICSAccept {Kabul ediyor musun?}
translate T FICSDecline {reddetmek}
translate T FICSColour {Renk}
translate T FICSSend {Göndermek}
translate T FICSConnect {Bağlamak}
translate T FICSdefaultuservars {Varsayılan değişkenleri kullan}
translate T FICSObserveconfirm {Oyunu gözlemlemek ister misin?}
translate T FICSpremove {Ön taşımayı etkinleştir}
translate T FICSObserve {Gözlemlemek}
translate T FICSRatedGames {Puanlı Oyunlar}
translate T FICSUnratedGames {Derecelendirilmemiş Oyunlar}
translate T FICSRated {derecelendirildi}
translate T FICSUnrated {Derecelendirilmemiş}
translate T FICSRegisteredPlayer {Yalnızca kayıtlı oyuncu}
translate T FICSFreePlayer {Yalnızca ücretsiz oynatıcı}
translate T FICSNetError {Ağ hatası\Bağlanılamıyor}
translate T OptionsFICS {FICS}
translate T FICSTerminalColor {Terminal rengi}
translate T FICSTextColor {Metin rengi}

# Game review

# Correspondence Chess Dialogs:
translate T CCDlgCGeneraloptions {Genel Seçenekler}
translate T CCDlgLoginName  {Giriş Adı:}
translate T CCDlgPassword   {Şifre:}
translate T CCDlgShowPassword {Şifreyi göster}

# Rotate the board (board context menu)
translate T IERotate  {Döndür}

translate T Board {Pano}
translate T showGameInfo {Oyun bilgilerini göster}
translate T autoResizeBoard {Tahtanın otomatik olarak yeniden boyutlandırılması}
translate T DockTop {Yukarıya taşı}
translate T DockBottom {En alta taşı}
translate T DockLeft {Sola git}
translate T DockRight {Sağa git}
translate T Undock {Bağlantıyı kes}
translate T Dock {Yerleştir}

# Switcher window
translate T AboutDatabase {Bu Veritabanı Hakkında}
translate T ChangeIcon {Veritabanı simgesini seçin...}
translate T NewGameListWindow {Yeni Oyun Listesi Penceresi}
translate T LoadatStartup {Başlangıçta yükle}

# Gamelist window
translate T ShowHideDB {Veritabanlarını Göster/Gizle}
translate T ChangeFilter {Filtreyi değiştir}
translate T ChangeLayout {Sıralama kriterlerini ve sütun düzenini Yükle/Kaydet/Değiştir}
translate T ShowHideStatistic {İstatistikleri Göster/Gizle}
translate T BoardFilter {Yalnızca mevcut tahta konumuyla eşleşen oyunları göster}
translate T CopyGameTo {Oyunu Kopyala}
translate T FindBar {Çubuğu Bul}
translate T FindCurrentGame {Mevcut oyunu bul}
translate T DeleteGame {Oyunu sil}
translate T UndeleteGame {Oyunun silinmesini geri al}
translate T ResetSort {Sıralamayı sıfırla}
translate T LayoutExists {'%s' düzeni zaten mevcut.}
translate T ConfirmDeleteLayout {'%s' düzenini silmek istediğinizden emin misiniz?}
translate T NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate T ConfirmStripGames {Seçili %d oyundaki ek açıklamalar kaldırılsın mı?}

translate T ConvertNullMove {Boş hareketleri yorumlara dönüştürün}
translate T ExportNagComments {Yorum olarak Lichess göz ardı edilen sembolleri (daha iyi hamle, daha kötü hamle...) yazın}
translate T SetupBoard {Kurulum Panosu}
translate T Rotate {Döndür}
translate T SwitchColors {Renkleri değiştir}
translate T FlipBoard {Çevirme Tahtası}
translate T Board3D {3D Tahta}
translate T Board3DReset {Sıfırla}
translate T Board3DResetTip {Kamerayı varsayılan görünüme sıfırla}
translate T Board3DZoomIn {Yakınlaştır}
translate T Board3DZoomOut {Uzaklaştır}
translate T Board3DDragToRotate {Döndürmek için sürükleyin}
translate T Board3DScrollToZoom {Yakınlaştırmak için kaydırın}
translate T ImportPGN {PGN oyununu içe aktar}
translate T ImportingFiles {PGN dosyalarını içe aktarma}
translate T ImportingFrom {Şuradan içe aktarılıyor:}
translate T ImportingIn {Oyunları içe aktar}
translate T ChessBaseDatabases {ChessBase veritabanları}
translate T ExportToChessBase {ChessBase'e aktar}
translate T ChessBaseExportNote {ChessBase 17 (2022) ve sonrasında açılan, 2CBH formatında bir ChessBase veritabanı oluşturur.}
translate T ExportingTo {Şuraya aktarılıyor:}
translate T Exported {Dışa aktarıldı}
translate T ExportLeftOut {Dışarıda bırakıldığında, ChessBase bunları depolayamaz: %d etiketleri, %d ekstra NAG'ler, yeşil, sarı veya kırmızı olmayan %d kareler veya oklar.}
translate T ImportExportFolderTitle {Veritabanlarını İçe veya Dışa Aktarma}
translate T SourceFolder {Kaynak klasörü:}
translate T DestinationFolder {Hedef klasör:}
translate T KeepFolderStructure {Klasör yapısını koru}
translate T KeepFolderStructureHelp {Kaynağın her alt klasörü, hedefteki aynı alt klasörü alır.}
translate T AllInOneFolder {Hepsi tek bir klasörde}
translate T AllInOneFolderHelp {Her veritabanı doğrudan hedef klasöre gider; tekrarlanan isimler _2, _3 alır...}
translate T ConvertFolderNote {Alt klasörler dahil her .pgn, .2cbh ve .cbh dosyası yeni bir Scid veritabanı (.si5) haline gelir. Zaten hedefte bulunan veritabanlarına dokunulmaz.}
translate T FolderImport {İçe Aktarma: PGN ve ChessBase dosyaları Scid veritabanları haline gelir}
translate T FolderExport {Dışa aktarma: Scid veritabanları ChessBase veritabanlarına (2CBH) dönüşür}
translate T ExportFolderNote {Alt klasörler dahil her Scid veritabanı (.si5), yeni bir ChessBase veritabanı (.2cbh) haline gelir. Zaten hedefte bulunan veritabanlarına dokunulmaz.}
translate T Convert {Dönüştürmek}
translate T ChooseBothFolders {Mevcut bir kaynak klasörü ve mevcut bir hedef klasörü seçin.}
translate T AlreadyExistsSkipped {atlandı, zaten var}
translate T CannotRemoveFile {Kısmi bir veritabanı dosyası kaldırılamadı:}
translate T ConvertFolderDone {Oluşturulan veritabanları: %d, atlandı: %d, başarısız oldu: %d.}
translate T PgnAndChessBase {PGN ve ChessBase dosyaları}
translate T ImportErrorsWarnings {Hatalar/uyarılar:}
translate T NoImportErrorsWarnings {hiçbir hata veya uyarı olmadan.}
translate T UseLastTag {Son\noyunun etiketlerini kullan}
translate T Random {Rastgele}
translate T BackToMainline {Ana hatta geri dön}
translate T LeaveVariant {Varyantı bırak}
translate T Autoplay {Otomatik oynatma}
translate T ShowHideCoords {Koordinasyonu Göster/Gizle.}
translate T ShowHideEvalBar {Değerlendirme Çubuğunu Göster/Gizle}
translate T ShowHideMaterial {Materyali Göster/Gizle}
translate T SelectMarker {İşaretçiyi Seçin}
translate T FullScreen {Tam ekran}
translate T FilterStatistic {Filtre İstatistikleri}
translate T MakeCorrections {Düzeltmeler Yap}
translate T Surnames {Soyadları}
translate T Ambiguous {belirsiz}

#Preferences Dialog
translate T OptionsToolbar "Araç Çubuğu"
translate T OptionsBoard "Satranç tahtası"
translate T OptionsAnalysis {Analiz}
translate T OptionsSearch {Aramak}
translate T OptionsSearchKeepAbove {Arama pencerelerini ana pencerenin üstünde tutun}
translate T OptionsSearchCloseAfter {Aramadan sonra arama penceresini kapatma}
translate T OptionsMisc {Çeşitli}
translate T OptionsQuickFindOwnRow {Hızlı Bul çubuğunu kendi satırına yerleştirin}
translate T OptionsQuickFindOwnRowDesc {Hızlı Bul arama çubuğunu, üst çubuktaki Yardım'ın yanında değil, menü çubuğunun altında ayrı bir satırda gösterin.}
translate T OptionsEvalBarRange {Değerlendirme Çubuğu Aralığı}
translate T OptionsBoardSize "Tahta boyutu"
translate T OptionsBoardPieces "Parça Stili"
translate T OptionsInternationalization "Uluslararasılaşma"
translate T OptionsTablebaseDir "En fazla 4 tablo tabanı klasörü seçin:"

# Evaluation bar
translate T BestMoveArrow "En iyi hamle oku"
translate T NewLocalEngine "+ Yeni motor ..."

# Batch Annotate
translate T BatchAnnotate {Toplu Açıklama Ekleme}
translate T BatchEngineSelection {Motor Seçimi}
translate T BatchChessEngine {Satranç Motoru:}
translate T BatchNumberOfInstances {Örnek Sayısı:}
translate T BatchTimePerMove {Hareket başına süre (sn):}
translate T BatchAnnotateBlunders {Yalnızca hatalara açıklama ekleyin}
translate T BatchBlunderThreshold {Hata eşiği:}
translate T BatchVariationLength {Değişim uzunluğu (hamleler):}
translate T BatchOpeningBook {Açılış Kitabı}
translate T BatchUseBook {Kitabı Kullan}
translate T BatchAnnotateVariations {Varyasyonlara açıklama ekleyin}
translate T BatchShortAnnotations {Kısa açıklamalar}
translate T BatchAddScoreToShort {Kısa ek açıklamalara puan ekleyin}
translate T BatchClearOld {Eski yorumları ve varyasyonları temizle}
translate T BatchInitializingEngines {Motorlar başlatılıyor...}
translate T BatchAnalyzingGames {Oyunlar Analiz Ediliyor...}
translate T BatchProgress {Toplu Açıklama İlerleme Durumu}
translate T BatchComplete {Toplu Açıklama Tamamlandı!}
translate T BatchCancelled {Toplu Açıklama İptal Edildi}
translate T BatchStart {Başlangıç}
translate T BatchCancel {İptal etmek}
translate T BatchCompleted {tamamlanmış}
translate T BatchGames {oyunlar}
translate T BatchProcessed {işlenmiş}
translate T BatchUnscoredPlies {hükümsüz yarım hamleler: %s}
translate T TablebaseWindow {Tablo Tabanı Penceresi}
translate T TBWinMoves {--- Kazandıran Hareketler ---}
translate T TBDrawMoves {--- Çizim Hareketleri ---}
translate T TBLossMoves {--- Kaybetme Hareketleri ---}
translate T TBUnknownMoves {--- Bilinmeyen Hareketler ---}
translate T TBNoMoves {Yasal hamle bulunamadı.}
translate T TBTooMany {Çok fazla parça. Lichess masa tabanı 7 parçaya kadar destekler.}
translate T TBQuerying {Lichess API'si sorgulanıyor...}
translate T TBError {Lichess'i sorgulamak için curl başlatılırken hata oluştu.}
translate T TBQueryError {Tablo tabanı API'sinden geçersiz yanıt.}
translate T TBNotFound {Tablo tabanında konum bulunamadı veya API hatası.}
translate T TBCategory {Pozisyon Kategorisi:}
translate T TBTrainingHidden {(Eğitim modu; sonuçlar gizlenir)}
translate T TBRefresh {Yenile}
translate T TBLookupTitle {Tablo Tabanı Araması}
translate T TBResultTitle {Lichess Oyun Sonu Tablo Tabanı Sonucu}
translate T TBPosition {Konum:}
translate T TBBestMove {En İyi Hareket: %s}
translate T TBLookupFailed {Tablo tabanı sorgulanamadı: %s}
translate T TBEmptyResponse {Tablo tabanı boş bir yanıt döndürdü.\n\nBu genellikle isteğin engellendiği (proxy, güvenlik duvarı veya antivirüs) veya ağ bağlantısının başarısız olduğu anlamına gelir. Lütfen tekrar deneyin.}
translate T TBUnexpectedResponse {Tablo tabanından beklenmeyen yanıt:}
translate T TBNoCategory {Tablo tabanı yanıtı okunamadı (kategori alanı yok):}
translate T TBWin {Bu konum %s için **kazanıyor**.}
translate T TBWinDTZ {Pozisyon, bir sonraki ele geçirme veya piyon hamlesine kadar %s yarım hamlede kazanılabilir.}
translate T TBWinMate {%s yarım hamlede zorunlu montaj ilişkisi.}
translate T TBLoss {Bu konum %s için **kaybediyor** (%s için kazanıyor).}
translate T TBLossDTZ {%s, bir sonraki ele geçirme veya piyon hamlesine kadar %s yarı hamlede kazanabilir.}
translate T TBLossMate {%s, %s yarı hamlelerde zorunlu bir montaj ilişkisine sahip.}
translate T TBDraw {Bu pozisyon mükemmel bir oyunla **berabereliktir**.}
translate T TBCursedWin {Bu pozisyon %s için **lanetli bir kazançtır**.}
translate T TBCursedWinWhy {Teknik olarak kazanırken, rakip hata yapmadığı sürece dönüşümden önce 50 hamle kuralına ulaşılacaktır.}
translate T TBBlessedLoss {Bu pozisyon %s için **kutlu bir kayıptır**.}
translate T TBBlessedLossWhy {Teknik olarak kaybederken, %s mükemmel savunma ile 50 hamle kuralına göre beraberliği zorlayabilir.}
translate T TBMaybeWin {Bu pozisyon %s için **muhtemelen bir kazançtır** (8 kişilik kısmi analiz).}
translate T TBMaybeWinWhy {Bu 8 kişilik pozisyon için tablo temeli analizi henüz tamamlanmadı, ancak mevcut veriler kazanan bir pozisyona işaret ediyor.}
translate T TBMaybeLoss {Bu pozisyon %s için **olası bir kayıptır** (8 kişilik kısmi analiz).}
translate T TBMaybeLossWhy {Bu 8 kişilik pozisyon için tablo temeli analizi tamamlanmadı, ancak mevcut veriler kaybedilen bir pozisyona işaret ediyor.}
translate T TBDistanceToConversion {Dönüşüme olan mesafe: %s yarım hamle.}
translate T TBOutsideCoverage {Bu konum tablo tabanı kapsamının dışındadır.}
translate T TBSyzygyWin {Bu konum %s için **kazançtır**, ancak 50 hamle kuralı beraberliğe izin verebilir.}
translate T TBSyzygyWinWhy {Masa tabanının bir sonraki ele geçirme veya piyon hamlesine olan mesafesi yuvarlanır, dolayısıyla galibiyetin zamanında gelip gelmediğini söyleyemez.}
translate T TBSyzygyLoss {Bu konum %s için **kaybediyor**, ancak 50 hamle kuralı beraberliğe izin verebilir.}
translate T TBSyzygyLossWhy {Masa tabanının bir sonraki ele geçirme veya piyon hareketine olan mesafesi yuvarlanır, dolayısıyla %s'ın zaman içinde kazanıp kazanmadığını söyleyemez.}

# ICCF (International Correspondence Chess Federation)
menuText T ToolsTrainICCF "ICCF'de oynayın" 0 {ICCF'de oynayın}
translate T ICCFTitle {ICCF'de oynayın}
translate T ICCFLogin {Kullanıcı adı}
translate T ICCFPassword {Şifre}
translate T ICCFConnect {Bağlamak}
translate T ICCFClose {Kapalı}
translate T ICCFUpdateGames {Oyunları Güncelle}
translate T ICCFSendMoves {Hareket Gönder}
translate T ICCFEvaluate {Değerlendirmek}
translate T ICCFEvaluating {Oyunu değerlendirme %s ile ilgili %s...}
translate T ICCFEvaluated {Değerlendirildi: %s hamle eklendi, %s atlandı, %s başarısız oldu}
translate T ICCFEvaluateNoEngine {Motor mevcut değildir. Önce Motorları Yapılandır'daki F2 kısayoluna bir motor atayın.}
translate T ICCFYourMessage {Mesajınız}
translate T ICCFGameID {Oyun}
translate T ICCFOpponent {Rakip}
translate T ICCFEvent {Etkinlik}
translate T ICCFLastMove {Son Hareket}
translate T ICCFSent {Gönderilmiş}
translate T ICCFYourMove {Hareketiniz}
translate T ICCFOfferDraw {Remi Teklif Et}
translate T ICCFResign {İstifa etmek}
translate T ICCFWaiting {Beklemek}
translate T ICCFYourTurn {Sıra sende}
translate T ICCFCredentialsNeeded {Lütfen ICCF kullanıcı adınızı ve şifrenizi girin.}
translate T ICCFUpdating {Oyunlar ICCF sunucusundan alınıyor...}
translate T ICCFGamesUpdated {Oyunlar: %s eklendi, %s hamle güncellendi, %s güncel}
translate T ICCFSendingMoves {Hareketler ICCF sunucusuna gönderiliyor...}
translate T ICCFMovesSent {Gönderilen hamleler: %s başarılı, %s başarısız}
translate T ICCFNoGamesFound {Oyun bulunamadı.}
translate T ICCFFilterError {Filtre hatası.}
translate T ICCFConnectionFailed {ICCF sunucusuna bağlanılamadı. Ağınızı kontrol edin.}
translate T ICCFAuthFailed {Kimlik doğrulama başarısız oldu. Kullanıcı adınızı ve şifrenizi kontrol edin.}
translate T ICCFNeedUpdate {Sunucudan güncel oyun verilerini almak için lütfen önce "Oyunları Güncelle"ye basın.}
translate T ICCFNoDatabase {Şu anda hiçbir veritabanı açık değil. Lütfen önce bir veritabanı açın.}
translate T ICCFMyTime {Saatim}
translate T ICCFOppTime {Opp Saati}
translate T ICCFDrawOffered {Çekiliş Teklif Edildi}
# LSS (Lechenicher SchachServer)
menuText T ToolsTrainLSS "LSS'de oyna" 0 {Lechenicher SchachServer'da oynayın}
translate T LSSTitle {LSS'de Oynayın - Lechenicher SchachServer}
translate T LSSConfigure {LSS'yi yapılandırma}
translate T LSSServer {LSS Sunucusu}
translate T LSSLogin {Kullanıcı adı}
translate T LSSPassword {Şifre}
translate T LSSConnect {Bağlamak}
translate T LSSClose {Kapalı}
translate T LSSUpdateGames {Oyunları Güncelle}
translate T LSSSendMoves {Hareket Gönder}
translate T LSSEvaluate {Değerlendirmek}
translate T LSSEvaluating {Oyunu değerlendirme %s ile ilgili %s...}
translate T LSSEvaluated {Değerlendirildi: %s hamle eklendi, %s atlandı, %s başarısız oldu}
translate T LSSEvaluateNoEngine {Motor mevcut değildir. Önce Motorları Yapılandır'daki F2 kısayoluna bir motor atayın.}
translate T LSSGamesList {Oyun Listesi}
translate T LSSOpponentMessage {Rakibin Mesajı}
translate T LSSYourMessage {Mesajınız}
translate T LSSGameID {Oyun}
translate T LSSOpponent {Rakip}
translate T LSSTime {Zaman}
translate T LSSWhiteElo {WElo}
translate T LSSBlackElo {BElo}
translate T LSSEvent {Etkinlik}
translate T LSSLastMove {Son Hareket}
translate T LSSSent {Gönderilmiş}
translate T LSSYourMove {Hareketiniz}
translate T LSSOfferDraw {Teklif Çekilişi}
translate T LSSResign {İstifa etmek}
translate T LSSWaiting {Beklemek}
translate T LSSYourTurn {Sıra sende}
translate T LSSCredentialsNeeded {Lütfen LSS kullanıcı adınızı ve şifrenizi girin.}
translate T LSSUpdating {LSS sunucusundan oyunlar getiriliyor...}
translate T LSSGamesUpdated {Oyunlar: %s eklendi, %s hamle güncellendi, %s güncel}
translate T LSSSendingMoves {Hareketler LSS sunucusuna gönderiliyor...}
translate T LSSMovesSent {Gönderilen hamleler: %s başarılı, %s başarısız}
translate T LSSNoGamesFound {Oyun bulunamadı.}
translate T LSSFilterError {Filtre hatası.}
translate T LSSConnectionFailed {LSS sunucusuna bağlanılamadı. Ağınızı kontrol edin.}
translate T LSSAuthFailed {Kimlik doğrulama başarısız oldu. Kullanıcı adınızı ve şifrenizi kontrol edin.}
translate T LSSNeedUpdate {Sunucudan güncel oyun verilerini almak için lütfen önce "Oyunları Güncelle"ye basın.}
translate T LSSNoDatabase {Şu anda hiçbir veritabanı açık değil. Lütfen önce bir veritabanı açın.}
translate T LSSGameNumber {LSS}
translate T LSSMyTime {Benim Zamanım}
translate T LSSOppTime {Rakip Zamanı}
translate T LSSDrawOffered {Çekiliş Teklif Edildi}

# RTF Export and Import
translate T RtfExportTitle {RTF Dosyasına Aktar}
translate T RtfExportError {RTF'ye aktarma hatası}
translate T RtfImportTitle {RTF Dosyasını İçe Aktar}
translate T RtfImportError {RTF dosyası içe aktarılırken hata oluştu}
translate T RtfNotScidFile {Bu dosya scidCommunity tarafından yorum formatıyla dışa aktarılmadı veya bozuk.}
translate T RtfImportSuccess {Oyun başarıyla pano veritabanına aktarıldı.}
translate T RtfImportSuccessMulti {%d oyun başarıyla pano veritabanına aktarıldı.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate T ReviewProgressTitle {İlerlemeyi gözden geçirin}
translate T ReviewProgressIdle {Hiçbir inceleme yürütülmüyor}
translate T ReviewProgressGameOf {oyun %s / %s}
translate T ReviewProgressEngineWindow {Motor camları %s}
translate T ReviewProgressRapid {Hızlı açıklama ekleme}
translate T FinishGameGameChanged {Oyunu Bitir çalışırken oyun değişti; hiçbir şey yazılmadı}
translate T FinishGameAtEnd {Bitiş Oyunu ana çizginin sonundan başlar; ilk önce oyunun sonuna git}
# CQL search:
translate T CQLQuery {CQL sorgusu}
translate T CQLQueryHint {CQL sorgusu, ör. cql() mate veya cql(:gamenumber 1 10) K. Ctrl+Enter arar.}
translate T CQLQueryEmpty {Aramadan önce bir CQL sorgusu girin.}
translate T CQLSearchFailed {CQL araması başarısız oldu:}
translate T CQLUnreadableGames {%d oyun okunamadı}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate T NagLimitReached {This move already carries the maximum number of annotation symbols}

translate T StackTitle {Yığını düzenle}
translate T StackEdit {Yığını düzenle}
translate T StackChain {Zincir}
translate T StackWholeChain {Tüm zincire uygulanır}
translate T StackEvaluates {Olarak değerlendirir}
translate T StackStep {Adım}
translate T StackOperator {Operatör}
translate T StackGroup {Grup}
translate T StackUngroup {Grubu çöz}
translate T StackGroupNeeds {Grup, aynı listede yer alan adımları tamamlar; bunlar farklı parantezlerin içindedir. İlk önce bunların grubunu çözün.}
translate T StackMatchInverted {Maç tersine döndü}
translate T StackNegate {Yığını reddet}
translate T StackApply {Uygula ve yeniden çalıştır}
translate T StackInvert {Ters çevir}
translate T StackInvertHint {yukarıdaki sonucun tamamlayıcısı}
translate T StackRemoved {%s oyun kaldırıldı}
translate T StackRemovedOne {1 oyun}
translate T StackRemove {Kaldırmak}
translate T StackNone {Zincirin tamamına hiçbir şey uygulanmaz.}
translate T StackNothing {Yeniden çalıştırılacak bir şey yok.}
translate T StackFreeTip {Yeniden çalıştırılacak bir şey yok: ipucundan önceki adımlar zaten %s veritabanlarında mevcut.}
translate T StackRerun {Yeniden çalıştırmalar %s ile ilgili %s içeri adım atmak %s veritabanları.}
translate T StackReplaying {Yığını yeniden uygulama}
translate T StackReplayingBase {Yığın %s öğesine yeniden uygulanıyor}
translate T StackReapplying {Adımın yeniden uygulanması %s ile ilgili %s: %s}
translate T StackEarlier {… %s daha önce}
translate T StackInvertLine {tüm sonucu tersine çevir}
translate T StackRemoveLine {daha sonra %s oyunu kaldırın}
translate T StackRemoveLineOne {ardından 1 oyunu kaldırın}
translate T StackHeader {Başlık araması}
translate T StackPosition {Konum}
translate T StackCQL {CQL}
translate T StackTags {Etiketler}
translate T MergedRemoveFromFilter {Filtreden kaldır}

# Download Manager
translate T DmTabEngines {Motorlar}
translate T DmTabDatabases {Veritabanları}
translate T DmTabStudies {Çalışmalar}
translate T DmTabLocal {Yerel}
translate T DmTabCloud {Bulut}
translate T DmTabOtherLucas {Diğer (Lucas Satranç)}
translate T DmTabEndgames {Oyunsonları}
translate T DmTabOpenings {Açılışlar}
translate T DmTabMiddlegames {Orta oyunlar}
translate T DmTabGameCollections {Oyun Koleksiyonları}
translate T DmTabTournaments {Turnuva Oyunları}
translate T DmDetails {Detaylar}
translate T DmOpenWebsite {Web Sitesini Aç}
translate T DmFilter {Filtre}
translate T DmShowAvailOnly {Yalnızca mevcut olanı göster}
translate T DmLoadLocalEngine {Yerel Motoru Yükle...}
translate T DmOpenLocalDb {Yerel Dosyayı Aç...}
translate T DmOpenLocalPgn {Yerel PGN'yi aç...}
translate T DmCloudHint {Konumları doğrudan Motor Penceresi (F2 / F3) içinde analiz etmek için Motor Listenize bir bulut değerlendirme hizmeti ekleyin.}
translate T DmCloudEngine {Bulut Motoru}
translate T DmColName {İsim}
translate T DmColVersion {Sürüm}
translate T DmColReleaseDate {Yayın tarihi}
translate T DmColOwner {Mal sahibi}
translate T DmColSize {Boyut}
translate T DmColSource {Kaynak}
translate T DmColStatus {Durum}
translate T DmColLucasElo {Lucas ELO ayarları}
translate T DmColProvider {Sağlayıcı URL'si}
translate T DmColType {Tip}
translate T DmColGames {Oyunlar}
translate T DmColPlayers {Oyuncular}
translate T DmColMethod {Yöntem}
translate T DmColTitle {Başlık}
translate T DmColAuthor {Yazar}
translate T DmStatusInstalled {Yüklendi}
translate T DmStatusAdded {Eklendi}
translate T DmStatusAvailable {Mevcut}
translate T DmStatusUnavailable {Kullanılamıyor}
translate T DmInstall {Düzenlemek}
translate T DmReinstall {Yeniden yükle}
translate T DmRemove {Kaldırmak}
translate T DmAdd {Eklemek}
translate T DmReady {Hazır.}
translate T DmCancelling {Durduruluyor...}
translate T DmSelectItemHint {Ayrıntıları görüntülemek ve yüklemek için yukarıdan bir öğe seçin.}
translate T DmBrowseLichess {Lichess'a göz atın...}
translate T DmBrowseListudy {Listeye Göz Atın...}
translate T DmDirectImport {URL'ye / Kimliğe veya Lichess Kullanıcı Adına göre içe aktar}
translate T DmStudyUrlLabel {Çalışma URL'si / Kimliği:}
translate T DmImportUrl {İçe aktarmak}
translate T DmLichessUserLabel {Lichess Kullanıcı:}
translate T DmFetchUser {Gidip getirmek}
translate T DmCloudAdded {"%s" bulut motoru eklendi.}
translate T DmCloudAddedMsg {Bulut motoru "%s" Motor Listenize eklendi.

Araçlar > Motorları Yapılandır'dan veya doğrudan "Motor Penceresini Aç" düğmesinden açabilirsiniz.}
translate T DmEngineInstalledMsg {"%s" motoru kuruldu ve Motor Listenize eklendi.

Konum: %s}
translate T DmLocalEngineLoadedMsg {Yerel UCI motoru "%s" yüklendi ve Motor Listenize eklendi.

Konum: %s}
translate T DmRemoveConfirm {"%s" Motor Listenizden kaldırılsın mı?}
translate T DmRemoveConfirmFiles {"%s" Motor Listenizden kaldırılsın mı?

Diskteki indirilen motor klasörünü de silmek için Evet'i tıklayın:
%s

Yalnızca Motor Listesi ön ayarını kaldırmak için Hayır'a veya bunu korumak için İptal'e tıklayın.}
translate T DmRemoved {"%s" kaldırıldı.}
translate T DmRemovedFolderLeft {"%s", Motor Listenizden kaldırıldı, ancak klasörü silinemedi (motor hala çalışıyor mu?). Kendiniz silebilirsiniz:
%s}
translate T DmInstallFailed {"%s" yüklenemedi:

%s}
translate T DmStudyUrlEmpty {Bir Lichess çalışma URL'si/kimliği (ör. https://lichess.org/study/ZkCxh0nB) veya bir Listudy çalışma URL'si girin.}
translate T DmStudyUrlInvalid {Tanınmayan çalışma bağlantısı veya kimliği. Bir Lichess çalışma URL'si/kimliği veya bir Listudy çalışma URL'si (https://listudy.org/en/studies/...) yapıştırın.}
translate T DmLichessUserEmpty {Herkese açık çalışmalarını listelemek için bir Lichess kullanıcı adı girin.}
translate T DmLichessUserNone {Lichess kullanıcısı "%s" için kamuya açık hiçbir çalışma bulunamadı.}
translate T DmLichessUserFound {Yüklendi %d tarafından yapılan kamu çalışmaları %s.}
translate T DmCancelCloseConfirm {Şu anda bir indirme işlemi yapılıyor. Durdurulup İndirme Yöneticisi kapatılsın mı?}
}
# end of english.tcl


############################################################
#
# Turkish tip of the day
# Machine-translated scaffold - please review and correct.

set tips(T) {
  {
    scidCommunity'de 40'tan fazla <a Index> yardım sayfası </a> bulunur ve çoğu scidCommunity penceresinde <b>F1</b> tuşuna basıldığında o pencereyle ilgili yardım sayfası oluşturulur.
  }
  {
    Bazı scidCommunity pencerelerinde (örneğin oyun bilgi alanı, veritabanı <a Switcher> değiştirici </a>) sağ fare düğmesi menüsü bulunur. Bir pencerenin olup olmadığını ve hangi işlevlerin mevcut olduğunu görmek için her pencerede sağ fare düğmesine basmayı deneyin.
  }
  {
    scidCommunity size satranç hamlelerine girmenin birden fazla yolunu sunarak size en uygun olanı seçmenize olanak tanır. Fareyi (hareket önerisiyle veya öneri olmadan) veya klavyeyi (hareket tamamlamayla veya tamamlama olmadan) kullanabilirsiniz. Ayrıntılar için <a Moves>satranç hamlelerine girme</a> yardım sayfasını okuyun.
  }
  {
    Sık açtığınız birkaç veritabanınız varsa, her biri için bir <a Bookmarks>yer imi</a> ekleyin; ardından yer imleri menüsünü kullanarak bunları daha hızlı açabilirsiniz.
  }
  {
    <b>Dosya</b> menüsündeki <b>Açık Lichess Turnuvası</b> özelliğini kullanarak büyük satranç turnuvalarını gerçek zamanlı olarak takip edebilirsiniz. scidCommunity sizin için canlı oyunları otomatik olarak izleyecek ve güncelleyecektir.
  }
  {
    <a PGN>PGN penceresini</a> kullanarak mevcut oyunun tüm hamlelerini (her türlü varyasyon ve yorumla birlikte) görebilirsiniz. PGN penceresinde, farenin sol tuşuna tıklayarak herhangi bir hamleye gidebilir veya o pozisyonun önizlemesini görmek için farenin orta veya sağ tuşunu kullanabilirsiniz.
  }
  {
    <a Switcher>veritabanı değiştirici</a> penceresinde sol fare düğmesiyle sürükleyip bırakarak oyunları bir veritabanından diğerine kopyalayabilirsiniz.
  }
  {
    scidCommunity, Gzip ile sıkıştırılmış olsalar bile (.gz dosya adı son ekiyle) PGN dosyalarını açabilir. PGN dosyaları salt okunur olarak açılır, bu nedenle scidCommunity'de bir PGN dosyasını düzenlemek istiyorsanız yeni bir scidCommunity veritabanı oluşturun ve <a Switcher>veritabanı değiştiriciyi </a> kullanarak PGN dosyası oyunlarını ona kopyalayın.
  }
  {
    <a Tree>ağaç</a> penceresiyle sıklıkla kullandığınız büyük bir veritabanınız varsa, ağaç penceresi Dosya menüsünden <b>Önbellek dosyasını doldur</b> seçeneğini seçmeniz faydalı olacaktır. Bu, birçok yaygın açılış pozisyonuna ilişkin ağaç istatistiklerini hatırlayacak ve veritabanı için ağaca erişimi daha hızlı hale getirecektir.
  }
  {
    <a Tree>ağaç</a> penceresi size mevcut konumdan oynanan tüm hamleleri gösterebilir, ancak aynı zamanda bu konuma ulaşan tüm hamle emirlerini de görmek istiyorsanız, bunları bir <a OpReport>açılış raporu</a> oluşturarak bulabilirsiniz.
  }
  {
    Kendi oyunlarınızı çevrimiçi sitelerden hızlı bir şekilde içe aktarmak için, <b>Dosya</b> menüsünden <b>Lichess'imi içe aktar</b> veya <b> chess.com'umu içe aktar</b> seçeneğini kullanın. Oyunlarınızı tam meta verilerle indirmek için kullanıcı adınızı ve başlangıç ​​tarihinizi girmeniz yeterlidir.
  }
  {
    <a GameList>oyun listesi</a> penceresinde, genişliğini ayarlamak için her sütunun başlığı üzerinde sol veya sağ fare düğmesine basın.
  }
  {
    ile <a PInfo>oyuncu bilgisi</a> penceresinde (açmak için ana pencere satranç tahtasının altındaki oyun bilgi alanında bulunan oyuncu adlarından birinin üzerine tıklamanız yeterlidir), <a Searches Filter>filtre</a> görüntülenen herhangi bir değere tıklandığında belirli bir sonuca sahip belirli bir oyuncunun tüm oyunlarını içermek <red>kırmızı metinle</red>.
  }
  {
    Bir açıklığı incelerken şunları yapmak çok yararlı olabilir: <a Searches Board>pano araması</a> ile <b>Piyonlar</b> veya <b>Dosyalar</b> Önemli bir açılış pozisyonundaki seçenek, aynı piyon yapısına ulaşan diğer açılışları ortaya çıkarabilir.
  }
  {
    Oyun bilgi alanında (satranç tahtasının altında), onu özelleştirmek üzere bir menü oluşturmak için farenin sağ tuşuna basabilirsiniz. Örneğin, hamleleri tahmin eden bir oyun oynayarak scidCommunity'nin antrenman için yararlı olan bir sonraki hamleyi gizlemesini sağlayabilirsiniz.
  }
  {
    Büyük bir veritabanında sıklıkla çok sayıda veritabanı <a Maintenance>bakımı</a> yapıyorsanız, <a Maintenance Cleaner>temizleyiciyi</a> kullanarak birkaç bakım işini aynı anda yapabilirsiniz.
  }
  {
    <a PGN>PGN penceresi</a>, mevcut oyununuzu <b>Lichess.org</b> veya <b>Chess.com</b> adresine yüklemek için hızlı erişim düğmeleri içerir. Bu, güçlü bulut tabanlı motor analizi ve paylaşım özelliklerini anında kullanmanıza olanak tanır.
  }
  {
    Çoğu oyunun EventDate'e sahip olduğu geniş bir veritabanınız varsa ve oyunların tarih sırasına göre olmasını istiyorsanız, şunu göz önünde bulundurun: <a Sorting>sıralama</a> bunu EventDate, ardından Date yerine Event, ardından Event olarak yapın, çünkü bu aynı turnuvadaki farklı tarihlerdeki oyunları bir arada tutmaya yardımcı olacaktır (tabii ki hepsinin aynı EventDate'e sahip olduğunu varsayarak).
  }
  {
    <a Maintenance Twins>İkiz oyunları </a> silmeden önce, veritabanınızda <a Maintenance Spellcheck>yazım denetimi yapmak</a> iyi bir fikirdir çünkü bu, scidCommunity'nin daha fazla ikiz bulmasını ve bunları silinmek üzere işaretlemesini sağlayacaktır.
  }
  {
    <a Flags>Bayraklar</a>, piyon yapısı, taktikler vb. gibi daha sonra aramak isteyebileceğiniz özellikleri içeren veritabanı oyunlarını işaretlemek için kullanışlıdır. <a Searches Header>başlık araması</a> ile bayraklara göre arama yapabilirsiniz.
  }
  {
    Belirli bir konuma ulaşan en öne çıkan oyunları (yüksek reytingli rakiplerle) bulmak için <a Tree>ağaç</a> penceresini açın ve oradan en iyi oyunlar listesini açın. Hatta en iyi oyunlar listesini yalnızca belirli bir sonuca sahip oyunları gösterecek şekilde kısıtlayabilirsiniz.
  }
  {
    <b>ChessDB.cn</b> bulut veritabanına başvurmak için <a PGN>PGN penceresinde</a> <b>chessdb Engine Tree</b> düğmesini kullanın. Neredeyse her açılış için milyarlarca önceden analiz edilmiş pozisyon ve bilgisayar değerlendirmesi içerir.
  }
  {
    Geniş bir oyun veritabanını kullanarak bir açılışı incelemenin harika bir yolu, <a Tree>ağaç</a> penceresinde eğitim modunu açmak, ardından hangi satırların sıklıkla oluştuğunu görmek için veritabanına karşı oynamaktır.
  }
  {
    İki veritabanınız açıksa ve ikinci veritabanından bir oyunu incelerken ilk veritabanının <a Tree>tree</a> istatistiklerini görmek istiyorsanız, ağaç penceresindeki <b>Lock</b> butonuna basarak onu ilk veritabanına kilitleyin ve ardından ikinci veritabanına geçin.
  }
  {
    <a Tmt>turnuva bulucu</a> yalnızca belirli bir turnuvayı bulmak için yararlı olmakla kalmaz, aynı zamanda belirli bir oyuncunun yakın zamanda hangi turnuvalarda yarıştığını görmek veya belirli bir ülkede oynanan en iyi turnuvalara göz atmak için de kullanılabilir.
  }
  {
    <a Searches Material>Malzeme/Desen</a> arama penceresinde tanımlanan ve açılışlar veya oyun ortası çalışmaları için faydalı bulabileceğiniz bir dizi ortak kalıp vardır.
  }
  {
    <a Searches Material>Malzeme/Desen</a> arama penceresinde belirli bir maddi durum ararken, aranan durumun yalnızca kısa süreliğine meydana geldiği oyunları ortadan kaldırmak için aramayı en az birkaç yarım hamleyle eşleşen oyunlarla sınırlamak genellikle yararlıdır.
  }
  {
    7 veya daha az taşla oyunsonuna ulaşırsanız, <b>Masa Tabanı</b> düğmesi <a PGN>PGN penceresi</a> Lichess'in oyunsonu tablo tabanlarından mükemmel analizler elde etmek için.
  }
  {
    Yanlışlıkla değiştirmek istemediğiniz önemli bir veritabanınız varsa, açtıktan sonra <b>Dosya</b> menüsünden <b>Salt Okunur...</b> öğesini seçin veya dosya izinlerini salt okunur olacak şekilde değiştirin.
  }
  {
    XBoard veya WinBoard (veya standart FEN gösteriminde bir satranç pozisyonunu panoya kopyalayabilen başka bir satranç programı) kullanıyorsanız ve mevcut satranç pozisyonunu scidCommunity'ye kopyalamak istiyorsanız, en hızlı ve en kolay yol, XBoard/WinBoard'daki Dosya menüsünden <b>Pozisyonu Kopyala</b> seçeneğini seçmek ve ardından scidCommunity'deki Düzen menüsünden <b>Başlangıç ​​tahtasını yapıştır</b> seçeneğini seçmektir.
  }
  {
    <a Searches Header>başlık aramasında</a>, oyuncu/etkinlik/site/tur adları büyük/küçük harfe duyarlı değildir ve adın herhangi bir yerinde eşleşir. Arama metnini "tırnak içinde" girerek bunun yerine büyük/küçük harfe duyarlı bir joker karakter araması yapmayı seçebilirsiniz (burada "?" = herhangi bir tek karakter ve "*" = sıfır veya daha fazla karakter). Örneğin, Belçika'da oynanan ancak Belgrad'da oynanmayan tüm oyunları bulmak için site alanına "*BEL" (tırnak karakterleriyle birlikte) yazın.
  }
  {
    Bir oyundaki bir hamleyi, kendisinden sonra oynanan tüm hamleleri kaybetmeden düzeltmek istiyorsanız, <a Import>İçe Aktar</a> penceresini açın, <b>Geçerli oyunu yapıştır</b> düğmesine basın, yanlış hamleyi düzenleyin ve ardından <b>İçe Aktar</b> tuşuna basın.
  }
  {
    Yüklü bir ECO sınıflandırma dosyanız varsa, <b>Oyun</b> menüsünde (kısayol: Ctrl+Shift+D) <b>Açılışı tanımla</b> ile mevcut oyunda en derin sınıflandırılmış konuma gidebilirsiniz.
  }
  {
    <b>Araçlar</b> menüsündeki <b>TWIC Oyunlarını İndir</b> seçeneğini kullanarak dünyanın dört bir yanındaki en yeni oyunlardan haberdar olun. <b>The Week In Chess</b>'den en son haftalık PGN'yi otomatik olarak indirir ve açar.
  }
  {
    Bir dosyayı açmadan önce dosyanın boyutunu veya son değiştirilme tarihini kontrol etmek istiyorsanız, dosyayı açmak için <a Finder>dosya bulucuyu</a> kullanın.
  }
  {
    <a OpReport>açılış raporu</a>, belirli bir pozisyon hakkında daha fazla bilgi edinmek için harikadır. Ne kadar iyi puan aldığını, sık sık kısa çekilişlere yol açıp açmadığını ve ortak konumsal temaları görebilirsiniz.
  }
  {
    <a Comment>yorum düzenleyicisini</a> kullanmanıza gerek kalmadan klavye kısayollarıyla en yaygın açıklama sembollerini (!, !?, +=, vb.) geçerli harekete veya konuma ekleyebilirsiniz; örneğin, "!" yazın. ardından "!" eklemek için Return tuşuna basın. ek açıklama sembolü. Ayrıntılar için <a Moves>Satranç hamlelerine girme</a> yardım sayfasına bakın.
  }
  {
    <a Tree>ağacı</a> ile bir veri tabanındaki açılışlara göz atıyorsanız, İstatistikler penceresini (kısayol: Ctrl+I) açarak mevcut açılışın son zamanlarda ve yüksek puan alan oyuncular arasında ne kadar iyi puan aldığına dair yararlı bir genel bakış görebilirsiniz.
  }
  {
    bir süre sonra <a Searches>aramak</a>tuşunu basılı tutarak eşleşen tüm oyunlara kolayca göz atabilirsiniz. <b>Ctrl</b> ve tuşuna basmak <b>Yukarı</b> veya <b>Aşağı</b> önceki veya sonrakini yükleme tuşu <a Searches Filter>filtre</a> oyun.
  }
  {
    Seçenek menüsündeki ilgili giriş kontrol edilerek Windows yerleştirilebilir. Sekmeler bir not defterinden diğerine sürüklenip bırakılabilir ve sekme widget'ına sağ tıklanarak düzenlenebilir.
  }
}
