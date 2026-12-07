// Command-line tool: stdout is its output.
// ignore_for_file: avoid_print

// tool/update_l10n_keys.dart
import 'dart:convert';
import 'dart:io';

/// Add your English keys and ARB metadata here.
/// Keys starting with '@' are metadata descriptions and are only added to app_en.arb.
///
/// Example:
///   'myKey': 'My English Value',
///   '@myKey': {
///     'description': 'Description for translators',
///   },
const Map<String, dynamic> enMetadataAndValues = {
  'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM & SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 ciphers)",
  'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (ARMv8 Hardware Crypto & SHA-2)\n• libavif & libgav1 (Native AVIF Image Decoder)\n• libarchive v3.8.9 (ZIP, 7-Zip, RAR & TAR Archive Engine)\n• ChaN FatFs v4.0.4 (FAT12/16/32 & exFAT)\n• Tuxera NTFS-3G & embedded mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR code scanning)\n• cJSON v1.7.18 (LUKS2 & Cryptomator metadata)",
  'aboutShareText': "VaultExplorer — a free, open-source, offline vault for Android and desktop.\n\nStore passwords, notes, and files inside an encrypted container (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
  'mountLocationTitle': "Mount location",
  '@mountLocationTitle': {
    'description': "Desktop settings row: where unlocked vaults are mounted as folders or drives",
  },
  'mountLocationAutomatic': "Automatic",
  '@mountLocationAutomatic': {
    'description': "Mount location choice: let the app pick",
  },
  'mountLocationAutomaticWindows': "A free drive letter, from Z: downwards",
  '@mountLocationAutomaticWindows': {
    'description': "Explains the automatic mount location on Windows",
  },
  'mountLocationAutomaticLinux': "A folder in the app's data directory",
  '@mountLocationAutomaticLinux': {
    'description': "Explains the automatic mount location on Linux",
  },
  'mountLocationDriveLetter': "Drive letter",
  '@mountLocationDriveLetter': {
    'description': "Mount location choice and row title (Windows): mount vaults as a drive letter",
  },
  'mountLocationDriveLetterHint': "The first vault gets this letter; the next ones take the free letters after it",
  '@mountLocationDriveLetterHint': {
    'description': "Explains how the chosen drive letter is used when several vaults are mounted",
  },
  'mountLocationFolder': "Folder",
  '@mountLocationFolder': {
    'description': "Mount location choice: mount vaults as sub-folders of a folder the user picks",
  },
  'mountLocationFolderHint': "Each vault is mounted as its own sub-folder of the folder you choose",
  '@mountLocationFolderHint': {
    'description': "Explains the folder mount location",
  },
  'mountFolderTitle': "Mount folder",
  '@mountFolderTitle': {
    'description': "Settings row title: the folder vaults are mounted in; its subtitle is the folder path",
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM و SIV_CTRMAC)، gocryptfs (v2 AES-GCM و XChaCha20 و AES-SIV)، CryFS (v0.10+، 21 خوارزمية تشفير)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (تشفير الأجهزة ARMv8 و SHA-2)\n• libavif و libgav1 (وحدة فك ترميز صور AVIF الأصلية)\n• libarchive v3.8.9 (محرك الأرشيفات ZIP و 7-Zip و RAR و TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 و exFAT)\n• Tuxera NTFS-3G و mkntfs المدمج\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish، Serpent، Camellia، Kuznyechik، Whirlpool، Streebog، BLAKE2s، Argon2id/i)\n• ZXing-C++ v3.1.1 (مسح رموز QR)\n• cJSON v1.7.18 (بيانات وصفية لـ LUKS2 و Cryptomator)",
    'aboutShareText': "VaultExplorer — خزنة مجانية ومفتوحة المصدر وتعمل دون اتصال لأجهزة Android وسطح المكتب.\n\nخزّن كلمات المرور والملاحظات والملفات داخل حاوية مشفّرة (VeraCrypt وLUKS وBitLocker وCryptomator وgocryptfs وCryFS).\n\n{url}",
    'mountLocationTitle': "موقع التركيب",
    'mountLocationAutomatic': "تلقائي",
    'mountLocationAutomaticWindows': "حرف محرك أقراص متاح، بدءًا من Z: تنازليًا",
    'mountLocationAutomaticLinux': "مجلد داخل دليل بيانات التطبيق",
    'mountLocationDriveLetter': "حرف محرك الأقراص",
    'mountLocationDriveLetterHint': "تحصل الخزنة الأولى على هذا الحرف، وتأخذ التالية الأحرف المتاحة بعده",
    'mountLocationFolder': "مجلد",
    'mountLocationFolderHint': "تُركَّب كل خزنة كمجلد فرعي خاص بها داخل المجلد الذي تختاره",
    'mountFolderTitle': "مجلد التركيب",
  },
  'de': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM & SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 Chiffren)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (ARMv8-Hardwarekryptografie & SHA-2)\n• libavif & libgav1 (nativer AVIF-Bilddecoder)\n• libarchive v3.8.9 (Archiv-Engine für ZIP, 7-Zip, RAR & TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 & exFAT)\n• Tuxera NTFS-3G & eingebettetes mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR-Code-Scan)\n• cJSON v1.7.18 (LUKS2- & Cryptomator-Metadaten)",
    'aboutShareText': "VaultExplorer — ein kostenloser, quelloffener, Offline-Tresor für Android und Desktop.\n\nSpeichern Sie Passwörter, Notizen und Dateien in einem verschlüsselten Container (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
    'mountLocationTitle': "Einhängepunkt",
    'mountLocationAutomatic': "Automatisch",
    'mountLocationAutomaticWindows': "Ein freier Laufwerksbuchstabe, von Z: abwärts",
    'mountLocationAutomaticLinux': "Ein Ordner im Datenverzeichnis der App",
    'mountLocationDriveLetter': "Laufwerksbuchstabe",
    'mountLocationDriveLetterHint': "Der erste Tresor erhält diesen Buchstaben, die weiteren die freien Buchstaben danach",
    'mountLocationFolder': "Ordner",
    'mountLocationFolderHint': "Jeder Tresor wird als eigener Unterordner des gewählten Ordners eingehängt",
    'mountFolderTitle': "Einhängeordner",
  },
  'es': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM y SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 y AES-SIV), CryFS (v0.10+, 21 cifrados)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (criptografía por hardware ARMv8 y SHA-2)\n• libavif y libgav1 (decodificador nativo de imágenes AVIF)\n• libarchive v3.8.9 (motor de archivos ZIP, 7-Zip, RAR y TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 y exFAT)\n• Tuxera NTFS-3G y mkntfs integrado\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• E/S virtual de Dislocker (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (lectura de códigos QR)\n• cJSON v1.7.18 (metadatos de LUKS2 y Cryptomator)",
    'aboutShareText': "VaultExplorer — una bóveda gratuita, de código abierto y sin conexión para Android y escritorio.\n\nGuarda contraseñas, notas y archivos dentro de un contenedor cifrado (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
    'mountLocationTitle': "Ubicación de montaje",
    'mountLocationAutomatic': "Automático",
    'mountLocationAutomaticWindows': "Una letra de unidad libre, desde Z: hacia abajo",
    'mountLocationAutomaticLinux': "Una carpeta en el directorio de datos de la app",
    'mountLocationDriveLetter': "Letra de unidad",
    'mountLocationDriveLetterHint': "La primera bóveda usa esta letra; las siguientes toman las letras libres que vienen después",
    'mountLocationFolder': "Carpeta",
    'mountLocationFolderHint': "Cada bóveda se monta como su propia subcarpeta de la carpeta que elija",
    'mountFolderTitle': "Carpeta de montaje",
  },
  'fr': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM et SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 et AES-SIV), CryFS (v0.10+, 21 chiffrements)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (cryptographie matérielle ARMv8 et SHA-2)\n• libavif et libgav1 (décodeur d'image AVIF natif)\n• libarchive v3.8.9 (moteur d'archives ZIP, 7-Zip, RAR et TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 et exFAT)\n• Tuxera NTFS-3G et mkntfs embarqué\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (lecture de codes QR)\n• cJSON v1.7.18 (métadonnées LUKS2 et Cryptomator)",
    'aboutShareText': "VaultExplorer — un coffre gratuit, open source et hors ligne pour Android et ordinateur.\n\nStockez mots de passe, notes et fichiers dans un conteneur chiffré (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
    'mountLocationTitle': "Emplacement de montage",
    'mountLocationAutomatic': "Automatique",
    'mountLocationAutomaticWindows': "Une lettre de lecteur libre, de Z: vers le bas",
    'mountLocationAutomaticLinux': "Un dossier dans le répertoire de données de l'application",
    'mountLocationDriveLetter': "Lettre de lecteur",
    'mountLocationDriveLetterHint': "Le premier coffre reçoit cette lettre ; les suivants prennent les lettres libres qui suivent",
    'mountLocationFolder': "Dossier",
    'mountLocationFolderHint': "Chaque coffre est monté dans son propre sous-dossier du dossier choisi",
    'mountFolderTitle': "Dossier de montage",
  },
  'it': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM e SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 e AES-SIV), CryFS (v0.10+, 21 cifrari)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (crittografia hardware ARMv8 e SHA-2)\n• libavif e libgav1 (decodificatore immagini AVIF nativo)\n• libarchive v3.8.9 (motore per archivi ZIP, 7-Zip, RAR e TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 ed exFAT)\n• Tuxera NTFS-3G e mkntfs integrato\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (scansione codici QR)\n• cJSON v1.7.18 (metadati LUKS2 e Cryptomator)",
    'aboutShareText': "VaultExplorer — un vault gratuito, open source e offline per Android e desktop.\n\nMemorizza password, note e file all'interno di un contenitore cifrato (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
    'mountLocationTitle': "Posizione di montaggio",
    'mountLocationAutomatic': "Automatico",
    'mountLocationAutomaticWindows': "Una lettera di unità libera, da Z: in giù",
    'mountLocationAutomaticLinux': "Una cartella nella directory dei dati dell'app",
    'mountLocationDriveLetter': "Lettera di unità",
    'mountLocationDriveLetterHint': "Il primo vault riceve questa lettera; gli altri prendono le lettere libere successive",
    'mountLocationFolder': "Cartella",
    'mountLocationFolderHint': "Ogni vault viene montato come sottocartella propria della cartella scelta",
    'mountFolderTitle': "Cartella di montaggio",
  },
  'ja': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator（v7/v8 SIV_GCM および SIV_CTRMAC）、gocryptfs（v2 AES-GCM、XChaCha20、AES-SIV）、CryFS（v0.10+、暗号21種）",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7（ARMv8ハードウェア暗号化 & SHA-2）\n• libavif & libgav1（ネイティブAVIF画像デコーダー）\n• libarchive v3.8.9（ZIP、7-Zip、RAR、TARアーカイブエンジン）\n• ChaN FatFs v4.0.4（FAT12/16/32 & exFAT）\n• Tuxera NTFS-3G & 組み込みmkntfs\n• e2fsprogs v1.47.4 libext2fs（ext2/ext3/ext4）\n• Dislocker Virtual I/O（BitLocker FVE / To Go）\n• VeraCrypt 1.26.29（Twofish、Serpent、Camellia、Kuznyechik、Whirlpool、Streebog、BLAKE2s、Argon2id/i）\n• ZXing-C++ v3.1.1 （QRコード読み取り）\n• cJSON v1.7.18（LUKS2 & Cryptomatorのメタデータ）",
    'aboutShareText': "VaultExplorer — Androidとデスクトップ向けの無料・オープンソース・オフライン保管庫。\n\nパスワード、メモ、ファイルを暗号化コンテナ（VeraCrypt、LUKS、BitLocker、Cryptomator、gocryptfs、CryFS）内に保存できます。\n\n{url}",
    'mountLocationTitle': "マウント先",
    'mountLocationAutomatic': "自動",
    'mountLocationAutomaticWindows': "空いているドライブ文字（Z: から順に下へ）",
    'mountLocationAutomaticLinux': "アプリのデータディレクトリ内のフォルダ",
    'mountLocationDriveLetter': "ドライブ文字",
    'mountLocationDriveLetterHint': "最初の保管庫にこの文字が割り当てられ、以降は後ろの空いている文字が使われます",
    'mountLocationFolder': "フォルダ",
    'mountLocationFolderHint': "各保管庫は、選択したフォルダ内の専用サブフォルダとしてマウントされます",
    'mountFolderTitle': "マウント用フォルダ",
  },
  'ko': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator(v7/v8 SIV_GCM 및 SIV_CTRMAC), gocryptfs(v2 AES-GCM, XChaCha20 및 AES-SIV), CryFS(v0.10+, 암호 21종)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7(ARMv8 하드웨어 암호화 및 SHA-2)\n• libavif 및 libgav1(네이티브 AVIF 이미지 디코더)\n• libarchive v3.8.9(ZIP, 7-Zip, RAR 및 TAR 압축 엔진)\n• ChaN FatFs v4.0.4(FAT12/16/32 및 exFAT)\n• Tuxera NTFS-3G 및 내장 mkntfs\n• e2fsprogs v1.47.4 libext2fs(ext2/ext3/ext4)\n• Dislocker Virtual I/O(BitLocker FVE / To Go)\n• VeraCrypt 1.26.29(Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR 코드 스캔)\n• cJSON v1.7.18(LUKS2 및 Cryptomator 메타데이터)",
    'aboutShareText': "VaultExplorer — Android 및 데스크톱용 무료 오픈 소스 오프라인 볼트입니다.\n\n암호화된 컨테이너(VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS) 안에 비밀번호, 메모, 파일을 저장하세요.\n\n{url}",
    'mountLocationTitle': "마운트 위치",
    'mountLocationAutomatic': "자동",
    'mountLocationAutomaticWindows': "사용 가능한 드라이브 문자 (Z:부터 아래로)",
    'mountLocationAutomaticLinux': "앱 데이터 디렉터리 안의 폴더",
    'mountLocationDriveLetter': "드라이브 문자",
    'mountLocationDriveLetterHint': "첫 번째 볼트가 이 문자를 사용하고, 이후 볼트는 뒤따르는 사용 가능한 문자를 사용합니다",
    'mountLocationFolder': "폴더",
    'mountLocationFolderHint': "각 볼트는 선택한 폴더의 하위 폴더로 마운트됩니다",
    'mountFolderTitle': "마운트 폴더",
  },
  'pt': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM e SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 e AES-SIV), CryFS (v0.10+, 21 cifras)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (Criptografia por Hardware ARMv8 e SHA-2)\n• libavif e libgav1 (Decodificador Nativo de Imagem AVIF)\n• libarchive v3.8.9 (Mecanismo de Arquivos ZIP, 7-Zip, RAR e TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 e exFAT)\n• Tuxera NTFS-3G e mkntfs embutido\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (leitura de códigos QR)\n• cJSON v1.7.18 (metadados LUKS2 e Cryptomator)",
    'aboutShareText': "VaultExplorer — um cofre gratuito, de código aberto e offline para Android e desktop.\n\nArmazene senhas, notas e arquivos dentro de um contêiner criptografado (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
    'mountLocationTitle': "Local de montagem",
    'mountLocationAutomatic': "Automático",
    'mountLocationAutomaticWindows': "Uma letra de unidade livre, de Z: para baixo",
    'mountLocationAutomaticLinux': "Uma pasta no diretório de dados do app",
    'mountLocationDriveLetter': "Letra da unidade",
    'mountLocationDriveLetterHint': "O primeiro cofre recebe esta letra; os seguintes usam as letras livres depois dela",
    'mountLocationFolder': "Pasta",
    'mountLocationFolderHint': "Cada cofre é montado como uma subpasta própria da pasta escolhida",
    'mountFolderTitle': "Pasta de montagem",
  },
  'tr': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM ve SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 ve AES-SIV), CryFS (v0.10+, 21 şifre)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (ARMv8 donanım kriptosu ve SHA-2)\n• libavif ve libgav1 (yerel AVIF resim çözücü)\n• libarchive v3.8.9 (ZIP, 7-Zip, RAR ve TAR arşiv motoru)\n• ChaN FatFs v4.0.4 (FAT12/16/32 ve exFAT)\n• Tuxera NTFS-3G ve gömülü mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR kod tarama)\n• cJSON v1.7.18 (LUKS2 ve Cryptomator meta verileri)",
    'aboutShareText': "VaultExplorer — Android ve masaüstü için ücretsiz, açık kaynaklı, çevrimdışı bir kasa.\n\nParolalarını, notlarını ve dosyalarını şifreli bir kapsayıcıda sakla (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
    'mountLocationTitle': "Bağlama konumu",
    'mountLocationAutomatic': "Otomatik",
    'mountLocationAutomaticWindows': "Boş bir sürücü harfi, Z: harfinden geriye doğru",
    'mountLocationAutomaticLinux': "Uygulamanın veri dizinindeki bir klasör",
    'mountLocationDriveLetter': "Sürücü harfi",
    'mountLocationDriveLetterHint': "İlk kasa bu harfi alır, sonrakiler ondan sonraki boş harfleri kullanır",
    'mountLocationFolder': "Klasör",
    'mountLocationFolderHint': "Her kasa, seçtiğiniz klasörün kendi alt klasörü olarak bağlanır",
    'mountFolderTitle': "Bağlama klasörü",
  },
  'uk': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator (v7/v8 SIV_GCM & SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 шифр)",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7 (Апаратне шифрування ARMv8 та SHA-2)\n• libavif & libgav1 (Нативний декодер AVIF)\n• libarchive v3.8.9 (Рушій архівів ZIP, 7-Zip, RAR та TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 та exFAT)\n• Tuxera NTFS-3G & вбудований mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (сканування QR-кодів)\n• cJSON v1.7.18 (метадані LUKS2 та Cryptomator)",
    'aboutShareText': "VaultExplorer — безкоштовне, відкрите та автономне зашифроване сховище для Android і ПК.\n\nЗберігайте паролі, нотатки та файли всередині зашифрованих контейнерів (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}",
    'mountLocationTitle': "Розташування монтування",
    'mountLocationAutomatic': "Автоматично",
    'mountLocationAutomaticWindows': "Вільна літера диска, від Z: вниз",
    'mountLocationAutomaticLinux': "Тека в каталозі даних застосунку",
    'mountLocationDriveLetter': "Літера диска",
    'mountLocationDriveLetterHint': "Перше сховище отримує цю літеру, наступні — вільні літери після неї",
    'mountLocationFolder': "Тека",
    'mountLocationFolderHint': "Кожне сховище монтується як окрема підтека обраної теки",
    'mountFolderTitle': "Тека монтування",
  },
  'zh': {
    'aboutDirectoryVaultsSubtitle': "Cryptomator（v7/v8 SIV_GCM 与 SIV_CTRMAC）、gocryptfs（v2 AES-GCM、XChaCha20 与 AES-SIV）、CryFS（v0.10+，21 种密码）",
    'aboutCompiledLibrariesBody': "• mbedTLS v3.6.7（ARMv8硬件加密与SHA-2）\n• libavif 与 libgav1（原生AVIF图像解码器）\n• libarchive v3.8.9（ZIP、7-Zip、RAR 与 TAR 归档引擎）\n• ChaN FatFs v4.0.4（FAT12/16/32 与 exFAT）\n• Tuxera NTFS-3G 与内置mkntfs\n• e2fsprogs v1.47.4 libext2fs（ext2/ext3/ext4）\n• Dislocker Virtual I/O（BitLocker FVE / To Go）\n• VeraCrypt 1.26.29（Twofish、Serpent、Camellia、Kuznyechik、Whirlpool、Streebog、BLAKE2s、Argon2id/i）\n• ZXing-C++ v3.1.1 （二维码扫描）\n• cJSON v1.7.18（LUKS2 与 Cryptomator 元数据）",
    'aboutShareText': "VaultExplorer——一款适用于 Android 和桌面端的免费开源离线保险库应用。\n\n将密码、笔记和文件存储在加密容器（VeraCrypt、LUKS、BitLocker、Cryptomator、gocryptfs、CryFS）中。\n\n{url}",
    'mountLocationTitle': "挂载位置",
    'mountLocationAutomatic': "自动",
    'mountLocationAutomaticWindows': "空闲的盘符，从 Z: 开始向前",
    'mountLocationAutomaticLinux': "应用数据目录中的文件夹",
    'mountLocationDriveLetter': "盘符",
    'mountLocationDriveLetterHint': "第一个保险库使用此盘符，之后的使用其后的空闲盘符",
    'mountLocationFolder': "文件夹",
    'mountLocationFolderHint': "每个保险库都会作为所选文件夹的独立子文件夹挂载",
    'mountFolderTitle': "挂载文件夹",
  },
};

void main() async {
  if (enMetadataAndValues.isEmpty) {
    print('No keys defined in "enMetadataAndValues". Nothing to update.');
    return;
  }

  final l10nDir = _findL10nDirectory();
  if (l10nDir == null) {
    stderr.writeln('Error: Could not find directory containing app_en.arb.');
    exit(1);
  }

  print('Targeting l10n directory: ${l10nDir.path}');

  // 1. Update primary language: app_en.arb
  final enFile = File('${l10nDir.path}/app_en.arb');
  if (enFile.existsSync()) {
    _updateArb(enFile, enMetadataAndValues);
    print('Updated: app_en.arb');
  } else {
    stderr.writeln('Error: Main language file app_en.arb not found in ${l10nDir.path}');
    exit(1);
  }

  // 2. Update secondary languages configured in localizedValues
  for (final lang in localizedValues.keys) {
    final file = File('${l10nDir.path}/app_$lang.arb');
    if (!file.existsSync()) {
      print('Notice: app_$lang.arb not found at ${file.path}, skipping.');
      continue;
    }

    final translations = localizedValues[lang] ?? {};
    final Map<String, dynamic> toInsert = {};

    for (final entry in enMetadataAndValues.entries) {
      if (entry.key.startsWith('@')) continue; // Metadata belongs only in app_en.arb
      toInsert[entry.key] = translations[entry.key] ?? entry.value;
    }
    for (final extra in translations.entries) {
      toInsert.putIfAbsent(extra.key, () => extra.value);
    }

    _updateArb(file, toInsert);
    print('Updated: app_$lang.arb');
  }

  print('\nARB files updated successfully.');
  print('Run "flutter gen-l10n" to regenerate localization Dart bindings.');
}

Directory? _findL10nDirectory() {
  final candidates = [
    Directory('lib/l10n'),
    Directory('l10n'),
    Directory('../lib/l10n'),
  ];
  for (final dir in candidates) {
    if (dir.existsSync() && File('${dir.path}/app_en.arb').existsSync()) {
      return dir;
    }
  }
  return null;
}

void _updateArb(File file, Map<String, dynamic> newEntries) {
  final content = file.readAsStringSync();
  final Map<String, dynamic> jsonMap = json.decode(content);

  bool modified = false;
  for (final entry in newEntries.entries) {
    if (jsonMap[entry.key] != entry.value) {
      jsonMap[entry.key] = entry.value;
      modified = true;
    }
  }

  if (modified) {
    const encoder = JsonEncoder.withIndent('  ');
    file.writeAsStringSync('${encoder.convert(jsonMap)}\n');
  }
}