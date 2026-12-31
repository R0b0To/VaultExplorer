// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'Mostra richiesta di connessione USB';

  @override
  String get usbAttachPromptSubtitle =>
      'Mostra il prompt di Android quando colleghi un\'unità USB. «Monta unità USB» funziona anche se disattivato.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'Impossibile aggiornare l’impostazione di connessione USB.';

  @override
  String get cancel => 'Annulla';

  @override
  String get close => 'Chiudi';

  @override
  String get search => 'Cerca';

  @override
  String get goBack => 'Indietro';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Vai alla pagina';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Numero di pagina (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Pagina';

  @override
  String get pdfViewerGoButton => 'Vai';

  @override
  String get pdfViewerPrintTooltip => 'Stampa documento';

  @override
  String get pdfViewerPrintFailed => 'Stampa non riuscita';

  @override
  String get pdfViewerLoadingDocument => 'Caricamento documento…';

  @override
  String get pdfViewerCannotOpenTitle => 'Impossibile aprire il PDF';

  @override
  String get pdfViewerEditUnavailable =>
      'La modifica non è disponibile per questo documento';

  @override
  String get paste => 'Incolla';

  @override
  String get clear => 'Cancella';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — Tocca per i dettagli, tieni premuto per incollare';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — Dettagli appunti';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Origine: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Vault';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count altri elementi',
      one: '+1 altro elemento',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Parametri avanzati';

  @override
  String get encryptionAlgorithmLabel => 'Algoritmo di cifratura';

  @override
  String get hashAlgorithmLabel => 'Algoritmo di hash';

  @override
  String get clipboardVerbCopying => 'Copia';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' da \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste =>
      'Apri un contenitore per incollare';

  @override
  String get keyfilesOptionalLabel => 'File chiave (opzionale)';

  @override
  String get addFile => 'Aggiungi file';

  @override
  String get noKeyfilesAttached => 'Nessun file chiave allegato';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trasferimenti',
      one: '1 trasferimento',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel =>
      'Dimensione miniature (risoluzione)';

  @override
  String get jpegCompressionQualityLabel => 'Qualità di compressione JPEG';

  @override
  String get done => 'Fatto';

  @override
  String get confirm => 'Conferma';

  @override
  String get couldNotPickKeyfiles => 'Impossibile selezionare i file chiave';

  @override
  String get filesystemLabelEncryptedVault => 'questo vault cifrato';

  @override
  String get filesystemLabelThisContainer => 'questo contenitore';

  @override
  String get nounFile => 'file';

  @override
  String get nounFolder => 'cartella';

  @override
  String get nounFileCapitalized => 'File';

  @override
  String get nounFolderCapitalized => 'Cartella';

  @override
  String get unitBytes => 'byte';

  @override
  String get unitCharacters => 'caratteri';

  @override
  String get validationEmptyName => 'Il nome non può essere vuoto.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '\"$name\" è riservato e non può essere usato come nome di $noun.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '\"$char\" alla posizione $position non è consentito su $fsLabel.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'Posizione $position: il carattere di controllo (codice $code) non è consentito su $fsLabel.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '\"$name\" è un nome di dispositivo riservato su $fsLabel (CON, PRN, AUX, NUL, COM0–9, LPT0–9), con o senza estensione.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return 'I nomi di $noun non possono terminare con uno spazio su $fsLabel';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return 'I nomi di $noun non possono terminare con un \".\" su $fsLabel';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'Questo nome è lungo $length $unit; $fsLabel consente al massimo $maxLength $unit per nome di $noun.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'Il percorso completo è lungo $length caratteri; $fsLabel consente al massimo $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'Esiste già qui un $noun chiamato \"$name\".';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'Esiste già qui un $existingNoun chiamato \"$name\" — non può condividere il nome con un $candidateNoun.';
  }

  @override
  String get readOnlyContainerWarning =>
      'Questo contenitore è montato in sola lettura.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Proteggi volume nascosto';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Previene i danni causati dalla scrittura sul volume esterno';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare $count elementi?',
      one: 'Eliminare 1 elemento?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'Questi elementi e tutto il contenuto delle cartelle verranno eliminati definitivamente.';

  @override
  String get deleteFilesWarning =>
      'Questi elementi verranno eliminati definitivamente dal volume.';

  @override
  String get delete => 'Elimina';

  @override
  String get remove => 'Rimuovi';

  @override
  String get create => 'Crea';

  @override
  String get rename => 'Rinomina';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rinomina $count elementi',
      one: 'Rinomina 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'Nuova cartella';

  @override
  String get newTextFileTitle => 'Nuovo file di testo';

  @override
  String get folderNameHint => 'Nome cartella';

  @override
  String get filenameHint => 'nomefile.txt';

  @override
  String get newNameHint => 'Nuovo nome';

  @override
  String get baseNameHint => 'Nome base';

  @override
  String couldntCreateItem(String name) {
    return 'Impossibile creare \"$name\" — verifica che il contenitore sia ancora montato';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Impossibile creare \"$name\" — scrittura nel contenitore non riuscita';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'Impossibile rinominare \"$name\" — potrebbe esistere già un elemento con questo nome';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile rinominare $count elementi: $reason',
      one: 'Impossibile rinominare 1 elemento: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile rinominare $count elementi',
      one: 'Impossibile rinominare 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Inserisci una dimensione valida maggiore di 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'La dimensione del volume nascosto deve essere inferiore a quella del volume esterno';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'La dimensione del volume nascosto è troppo grande per questo contenitore';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'Un volume nascosto richiede una password o un file chiave propri.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'Le credenziali del volume nascosto (password, PIM, file chiave) non possono coincidere con quelle del volume esterno.';

  @override
  String get vaultItemTypePassword => 'Password';

  @override
  String get vaultItemTypePaymentCard => 'Carta di pagamento';

  @override
  String get vaultItemTypeIdentity => 'Identità';

  @override
  String get vaultItemTypeSecureNote => 'Nota sicura';

  @override
  String get vaultItemTypeBankAccount => 'Conto bancario';

  @override
  String get vaultItemTypeSoftwareLicense => 'Licenza software';

  @override
  String get fieldUsernameEmail => 'Nome utente / Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldWebsiteUrl => 'URL sito web';

  @override
  String get fieldTotpSecret => 'Chiave segreta TOTP (2FA)';

  @override
  String get fieldNotes => 'Note';

  @override
  String get fieldCardholderName => 'Nome intestatario';

  @override
  String get fieldCardNumber => 'Numero carta';

  @override
  String get fieldExpiryMMYY => 'Scadenza (MM/AA)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'Banca emittente';

  @override
  String get fieldFullName => 'Nome completo';

  @override
  String get fieldDateOfBirth => 'Data di nascita';

  @override
  String get fieldNationality => 'Nazionalità';

  @override
  String get fieldPassportNumber => 'Numero passaporto';

  @override
  String get fieldPassportExpiry => 'Scadenza passaporto';

  @override
  String get fieldNationalIdSsn => 'Carta d\'identità / Codice fiscale';

  @override
  String get fieldDriversLicense => 'Patente di guida';

  @override
  String get fieldAddress => 'Indirizzo';

  @override
  String get fieldPhone => 'Telefono';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldNote => 'Nota';

  @override
  String get fieldBankName => 'Nome banca';

  @override
  String get fieldAccountHolder => 'Intestatario del conto';

  @override
  String get fieldAccountNumber => 'Numero di conto';

  @override
  String get fieldRoutingSortCode => 'Codice ABI / Sort Code';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Tipo di conto';

  @override
  String get fieldProductName => 'Nome prodotto';

  @override
  String get fieldLicenseKey => 'Chiave di licenza';

  @override
  String get fieldRegisteredTo => 'Registrato a';

  @override
  String get fieldPurchaseDate => 'Data di acquisto';

  @override
  String get fieldExpiryRenewalDate => 'Data di scadenza / rinnovo';

  @override
  String get fieldDownloadUrl => 'URL di download';

  @override
  String get fieldRegistrationEmail => 'Email di registrazione';

  @override
  String get titleRequired => 'Il titolo è obbligatorio';

  @override
  String newTypeTitle(String typeLabel) {
    return 'Nuovo $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return 'Modifica $title';
  }

  @override
  String get save => 'Salva';

  @override
  String typeNameHint(String typeLabel) {
    return 'Nome $typeLabel';
  }

  @override
  String get titleSectionLabel => 'Titolo';

  @override
  String get fieldsSectionLabel => 'Campi';

  @override
  String get encryptedStorageHint =>
      'Tutti i campi sono memorizzati cifrati all\'interno del contenitore.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel copiato';
  }

  @override
  String get copy => 'Copia';

  @override
  String get failedToSaveCheckMounted =>
      'Salvataggio non riuscito — verifica che il contenitore sia ancora montato';

  @override
  String get discardChangesTitle => 'Annullare le modifiche?';

  @override
  String get discardChangesMessage =>
      'Le modifiche non salvate andranno perse.';

  @override
  String get discard => 'Annulla modifiche';

  @override
  String get keepEditing => 'Continua a modificare';

  @override
  String get deleteItemTitle => 'Eliminare l\'elemento?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\" verrà eliminato definitivamente dal vault.';
  }

  @override
  String get removeFromBookmarks => 'Rimuovi dai preferiti';

  @override
  String get edit => 'Modifica';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label copiato negli appunti';
  }

  @override
  String get noFieldsFilledIn =>
      'Nessun campo compilato.\nTocca Modifica per aggiungere dettagli.';

  @override
  String get sectionLabelDetails => 'Dettagli';

  @override
  String get sectionLabelInfo => 'Info';

  @override
  String get metaLabelType => 'Tipo';

  @override
  String get metaLabelCreated => 'Creato';

  @override
  String get metaLabelModified => 'Modificato';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'Copia $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip =>
      'Sola lettura — impossibile aggiungere elementi';

  @override
  String get extractArchive => 'Estrai archivio';

  @override
  String get verbArchive => 'Archivia';

  @override
  String get verbArchived => 'Archiviato';

  @override
  String get verbExtracted => 'Estratto';

  @override
  String get verbArchiving => 'Archiviazione';

  @override
  String get verbExtracting => 'Estrazione';

  @override
  String get fileOpExtractingArchive => 'Estrazione dell\'archivio…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'Estrazione di $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Archiviazione… ($bytes)';
  }

  @override
  String get newItemTooltip => 'Nuovo elemento';

  @override
  String get camera => 'Fotocamera';

  @override
  String get importFiles => 'Importa file';

  @override
  String get importFolder => 'Importa cartella';

  @override
  String get secureItem => 'Elemento sicuro';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle =>
      'Accesso all\'archiviazione necessario';

  @override
  String get archiveExplorerGrantAccess => 'Concedi accesso';

  @override
  String get fileAssocInAppTextEditor => 'Editor di testo integrato';

  @override
  String get fileAssocInAppMediaViewer =>
      'Visualizzatore multimediale integrato';

  @override
  String fileAssocAppPrefix(String name) {
    return 'App: $name';
  }

  @override
  String get fileAssocExternalApp => 'App esterna';

  @override
  String get appSettingsTitle => 'Impostazioni app';

  @override
  String get sectionSecurityPrivacy => 'Sicurezza e privacy';

  @override
  String get sectionAppearanceInterface => 'Aspetto e interfaccia';

  @override
  String get sectionVaultFileHandling => 'Vault e gestione file';

  @override
  String get masterPasswordTitle => 'Password principale';

  @override
  String get masterPasswordActiveSubtitle =>
      'Attiva — tocca l\'interruttore per rimuoverla';

  @override
  String get newPasswordLabel => 'Nuova password';

  @override
  String get masterPasswordFieldLabel => 'Password principale';

  @override
  String get confirmPasswordLabel => 'Conferma password';

  @override
  String get setPassword => 'Imposta password';

  @override
  String get biometricUnlockTitle => 'Sblocco biometrico';

  @override
  String get autoLockContainersTitle => 'Blocco automatico contenitori';

  @override
  String get autoLockContainersSubtitle =>
      'Blocca automaticamente i vault aperti dopo un periodo di inattività';

  @override
  String get autoLockTimeoutLabel => 'Tempo di blocco automatico';

  @override
  String get immediately => 'Immediatamente';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'Personalizzata…';

  @override
  String get customDurationDialogTitle => 'Durata personalizzata';

  @override
  String get sessionOnlyVaultsTitle => 'Non salvare l\'elenco dei vault';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Mantiene i vault aggiunti o aperti solo finché non chiudi l\'app; nulla che li identifichi viene scritto su disco';

  @override
  String get closeToTrayTitle => 'Chiudi nell\'area di notifica';

  @override
  String get closeToTraySubtitle =>
      'Chiudendo la finestra l\'app resta nascosta nell\'area di notifica invece di uscire. Usa il menu dell\'icona per uscire.';

  @override
  String get trayMenuShow => 'Mostra VaultExplorer';

  @override
  String get trayMenuQuit => 'Esci';

  @override
  String get blockScreenshotsTitle => 'Blocca screenshot';

  @override
  String get blockScreenshotsSubtitle =>
      'Impedisce gli screenshot e nasconde l\'anteprima nelle app recenti';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Impedisce screenshot e registrazioni dello schermo';

  @override
  String get scramblePinPadTitle => 'Mescola il tastierino PIN';

  @override
  String get scramblePinPadSubtitle =>
      'Dispone le cifre in ordine casuale quando inserisci il PIN per sbloccare';

  @override
  String get hidePatternTraceTitle => 'Nascondi la traccia dello schema';

  @override
  String get hidePatternTraceSubtitle =>
      'Non mostra linee né punti mentre disegni lo schema di sblocco';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Mantieni i contenitori aperti in background';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'Le chiavi restano in memoria fino al blocco.';

  @override
  String get lightModeTitle =>
      'Modalità leggera (libera memoria in background)';

  @override
  String get lightModeSubtitle =>
      'Libera memoria chiudendo l\'interfaccia dell\'app dopo il tempo scelto trascorso in background. La riapertura richiede un istante e le modifiche non salvate vanno perse.';

  @override
  String get lightModeDelayLabel => 'Chiudi l\'interfaccia dopo';

  @override
  String get lightModeStatusReady =>
      'Pronto: l\'interfaccia si chiuderà dopo il tempo scelto in background.';

  @override
  String get lightModeStatusScreenLock =>
      'Non attivo: un vault sbloccato si blocca dopo un periodo di inattività, cosa che richiede l\'interfaccia. Imposta la sua chiusura automatica su “Mai” o “Solo blocco schermo”, oppure il blocco automatico globale su “Solo blocco schermo” o “Immediatamente”.';

  @override
  String get lightModeStatusKeepRunning =>
      'Non attivo: attiva “Mantieni i contenitori aperti in background” (o condividi un vault con altre app) affinché i vault sbloccati restino disponibili.';

  @override
  String get lightModeStatusUsb => 'Non attivo: un vault USB è sbloccato.';

  @override
  String get lightModeStatusBusy =>
      'Non attivo al momento: è in corso un\'operazione sui file, una riproduzione multimediale o una registrazione.';

  @override
  String get memoryProfileTitle => 'Uso della memoria';

  @override
  String get memoryProfileSubtitle =>
      'Livelli più bassi liberano memoria ma ricaricano le immagini più spesso. Auto sceglie un livello in base al dispositivo.';

  @override
  String get memoryProfileAuto => 'Auto';

  @override
  String get memoryProfileLow => 'Basso';

  @override
  String get memoryProfileBalanced => 'Bilanciato';

  @override
  String get memoryProfileHigh => 'Alto';

  @override
  String get notificationPermissionDeniedMessage =>
      'Permesso notifiche negato. I vault restano aperti, ma senza notifica.';

  @override
  String get discreteModeTitle => 'Modalità mascherata';

  @override
  String get discreteModeActiveSubtitle =>
      'Attiva — l\'app appare attualmente come \"Archive Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'Maschera questa app come browser di archivi zip nella schermata Home';

  @override
  String get enableDiscreteModeTitle => 'Attivare la modalità mascherata?';

  @override
  String get disableDiscreteModeTitle => 'Disattivare la modalità mascherata?';

  @override
  String get enableDiscreteModeMessage =>
      'Icona e nome dell\'app diventeranno \"Archive Explorer\", un browser ed estrattore di zip.\n\nPer aprire il vault, tieni premuto il titolo per 2 secondi.';

  @override
  String get disableDiscreteModeMessage =>
      'Icona e nome torneranno a \"Vault Explorer\".';

  @override
  String get enable => 'Attiva';

  @override
  String get disable => 'Disattiva';

  @override
  String get discreteModeEnabledSnack =>
      'Modalità mascherata attivata. L\'app si chiuderà — riaprila dalla nuova icona.';

  @override
  String get discreteModeDisabledSnack =>
      'Modalità mascherata disattivata. L\'app si chiuderà — riaprila dalla nuova icona.';

  @override
  String get failedToChangeDiscreteMode =>
      'Impossibile modificare la modalità mascherata';

  @override
  String get cacheDerivedKeysTitle =>
      'Memorizza nella cache le chiavi derivate per impostazione predefinita';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Memorizza il materiale della chiave derivata nel Keystore per sblocchi più rapidi';

  @override
  String get appThemeLabel => 'Tema dell\'app';

  @override
  String get systemDefault => 'Predefinito di sistema';

  @override
  String get lightTheme => 'Tema chiaro';

  @override
  String get darkTheme => 'Tema scuro';

  @override
  String get useMaterialYouTitle => 'Usa Material You';

  @override
  String get useMaterialYouSubtitle =>
      'Abbina i colori dell\'app allo sfondo (Android 12+)';

  @override
  String get sortContainersByLabel => 'Ordina contenitori per';

  @override
  String get autoOpenOnUnlockTitle => 'Apertura automatica allo sblocco';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Apri automaticamente dopo aver sbloccato un vault';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Sblocca solo il vault e resta sulla dashboard';

  @override
  String get enableJsHtmlTitle => 'Attiva JavaScript nel visualizzatore HTML';

  @override
  String get jsEnabledSubtitle => 'JavaScript attivato per i file HTML locali';

  @override
  String get jsDisabledSubtitle =>
      'JavaScript disattivato per i file HTML locali';

  @override
  String get fastStorageAccessTitle => 'Accesso rapido all\'archiviazione';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'Accesso a tutti i file concesso (velocità massima)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Concedi l\'accesso a tutti i file nelle impostazioni di sistema per la massima velocità';

  @override
  String get showStorageLocationsTitle =>
      'Mostra le posizioni di archiviazione nella barra laterale';

  @override
  String get showStorageLocationsSubtitle =>
      'Mostra Archiviazione locale e le posizioni aggiunte. Archiviazione locale richiede l\'accesso a tutti i file.';

  @override
  String get localStorageCardTitle => 'Archiviazione locale';

  @override
  String get enableFastStorageAccessTitle =>
      'Attiva accesso rapido all\'archiviazione';

  @override
  String get enableFastStorageAccessMessage =>
      '«Accesso a tutti i file» abilita operazioni dirette sui file e velocizza i vault a cartella.';

  @override
  String get disableStorageAccessTitle =>
      'Disattiva accesso all\'archiviazione';

  @override
  String get disableStorageAccessMessage =>
      'Android richiede di disattivare «Accesso a tutti i file» nelle impostazioni di sistema. Aprire le impostazioni?';

  @override
  String get enableStoragePermissionLegacyTitle =>
      'Consenti accesso all\'archiviazione';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'Il permesso di archiviazione abilita operazioni dirette sui file e velocizza i vault a cartella. Android chiederà conferma.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android richiede di disattivare il permesso di archiviazione nelle impostazioni di sistema. Aprire le impostazioni?';

  @override
  String get openSettings => 'Apri impostazioni';

  @override
  String get useThisPasswordButton => 'Usa questa password';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Generatore di password';

  @override
  String get androidFileProviderTitle => 'Provider file Android';

  @override
  String get androidFileProviderSubtitle =>
      'Esponi i nuovi contenitori al selettore file di Android per impostazione predefinita';

  @override
  String get thumbnailCachingDefaultLabel => 'Cache miniature (predefinita)';

  @override
  String get thumbnailQualityDefaultLabel => 'Qualità miniature (predefinita)';

  @override
  String get fileAssociationsHeader => 'Associazioni file';

  @override
  String get noFileAssociationsYet => 'Nessuna associazione file salvata.';

  @override
  String get defaultActionsHeader =>
      'Azioni predefinite per l\'apertura di file non standard:';

  @override
  String get removeAssociationTooltip => 'Rimuovi associazione';

  @override
  String get sectionBackupRestore => 'Backup';

  @override
  String get exportSettingsTitle => 'Esporta impostazioni';

  @override
  String get exportSettingsSubtitle =>
      'Salva in un file le impostazioni di app, gestore file, lettore multimediale ed editor di testo. Skin facoltative.';

  @override
  String get importSettingsTitle => 'Importa impostazioni';

  @override
  String get importSettingsSubtitle =>
      'Ripristina da un file le impostazioni dell\'app, del gestore file, del lettore multimediale e dell\'editor di testo';

  @override
  String get importSettingsConfirmTitle => 'Importare le impostazioni?';

  @override
  String get importSettingsConfirmMessage =>
      'Sostituisce le impostazioni dell\'app. Skin e layout restano invariati. Non annullabile.';

  @override
  String get exportSettingsOnlyTitle => 'Solo impostazioni';

  @override
  String get exportSettingsOnlySubtitle =>
      'Impostazioni dell\'app, del gestore file, del lettore multimediale e dell\'editor di testo';

  @override
  String get exportSettingsWithSkinsTitle => 'Impostazioni e skin';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'Salva anche le tue skin personalizzate dell\'app';

  @override
  String get importSettingsConfirmFullMessage =>
      'Sostituisce le impostazioni di app, gestore file, lettore multimediale ed editor di testo, layout incluso. Le skin restano invariate. Non annullabile.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Sostituisce le impostazioni di app, gestore file, lettore multimediale ed editor di testo, layout incluso, e aggiunge le skin di questo file. Quelle già presenti vengono sostituite. Non annullabile.';

  @override
  String get exportSettingsSuccessMessage => 'Impostazioni esportate';

  @override
  String get importSettingsSuccessMessage => 'Impostazioni importate';

  @override
  String get exportSettingsErrorMessage =>
      'Impossibile esportare le impostazioni';

  @override
  String get importSettingsInvalidFileMessage =>
      'Questo file non è un\'esportazione di impostazioni valida';

  @override
  String get sectionDebug => 'Debug';

  @override
  String get debugLoggingTitle => 'Log di debug';

  @override
  String get debugLoggingSubtitle =>
      'Registra log diagnostici dettagliati per le operazioni sui contenitori';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => 'Visualizza e salva i log del dispositivo';

  @override
  String logcatSavedMessage(String path) {
    return 'Log salvato in $path';
  }

  @override
  String get logcatSaveErrorMessage => 'Impossibile salvare il log';

  @override
  String get logcatCopiedMessage => 'Log copiato negli appunti';

  @override
  String get logcatUnavailableMessage =>
      'Logcat non è disponibile su questo dispositivo';

  @override
  String get logcatEmptyMessage => 'In attesa di righe di log…';

  @override
  String get logcatClearTooltip => 'Cancella log';

  @override
  String get logcatSaveTooltip => 'Salva log';

  @override
  String get logcatFilterAppOnly => 'Solo app';

  @override
  String get logcatFilterAll => 'Tutti i log';

  @override
  String get logcatSearchHint => 'Cerca nei log…';

  @override
  String get logcatClearedMessage => 'Log cancellati';

  @override
  String get logcatCopyTooltip => 'Copia log';

  @override
  String get retryButton => 'Riprova';

  @override
  String get aboutAppTitle => 'Informazioni su VaultExplorer';

  @override
  String get failedToSaveSettings => 'Impossibile salvare le impostazioni';

  @override
  String get masterPasswordSetSnack => 'Password principale impostata';

  @override
  String get passwordCannotBeEmpty => 'La password non può essere vuota';

  @override
  String get atLeast4CharsRequired => 'Sono richiesti almeno 4 caratteri';

  @override
  String get passwordsDoNotMatch => 'Le password non corrispondono';

  @override
  String get failedToHashPassword =>
      'Impossibile calcolare l\'hash della password — riprova';

  @override
  String get languageLabel => 'Lingua';

  @override
  String get biometricNotAvailable =>
      'Autenticazione biometrica non disponibile su questo dispositivo';

  @override
  String get biometricsChangedFallbackMessage =>
      'Biometria del dispositivo cambiata: sblocco biometrico disattivato. Usa la password.';

  @override
  String get unlockVaultExplorerReason => 'Sblocca VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'Errore biometrico: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondi',
      one: '1 secondo',
    );
    return 'Troppi tentativi falliti. Riprova tra $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt =>
      'Inserisci la tua password principale';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts tentativi falliti',
      one: '1 tentativo fallito',
    );
    return 'Password errata. Bloccato per ${seconds}s a causa di $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts tentativi falliti',
      one: '1 tentativo fallito',
    );
    return 'Password errata ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle =>
      'Inserisci la tua password principale per continuare';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Password principale';

  @override
  String get unlock => 'Sblocca';

  @override
  String get connectAtLeast4Dots => 'Collega almeno 4 punti';

  @override
  String get patternsDontMatch => 'Gli schemi non corrispondono — riprova';

  @override
  String get drawUnlockPatternTitle => 'Disegna lo schema di sblocco';

  @override
  String get confirmPatternTitle => 'Conferma il tuo schema';

  @override
  String get drawSamePatternAgain => 'Disegna di nuovo lo stesso schema';

  @override
  String get enterAtLeast4Digits => 'Inserisci almeno 4 cifre';

  @override
  String get pinsDontMatch => 'I PIN non corrispondono — riprova';

  @override
  String get createUnlockPinTitle => 'Crea il tuo PIN di sblocco';

  @override
  String get confirmPinTitle => 'Conferma il tuo PIN';

  @override
  String get enterSamePinAgain => 'Inserisci di nuovo lo stesso PIN';

  @override
  String get enterUnlockPinTitle => 'Inserisci il PIN di sblocco';

  @override
  String get noPinConfiguredMessage =>
      'Nessun PIN configurato. Inserisci la password manualmente.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Troppi tentativi falliti. Bloccato per ${seconds}s.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Configurazione delle credenziali sicure. Sblocca manualmente una volta per consentire l\'accesso con PIN.';

  @override
  String get setPinButton => 'Imposta PIN';

  @override
  String get changePinButton => 'Cambia PIN';

  @override
  String get pinSetupRequiredBeforeSaving => 'Imposta un PIN prima di salvare.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'Imposta un PIN qui sopra prima di salvare.';

  @override
  String get verifyPinTitle => 'Verifica PIN';

  @override
  String get incorrectPinError => 'PIN errato';

  @override
  String get moreOptionsTooltip => 'Altre opzioni';

  @override
  String get containerAlreadyMounted => 'Questo contenitore è già montato.';

  @override
  String get noVaultFolderFormatDetected =>
      'Nessun masterkey.cryptomator, gocryptfs.conf o cryfs.config in questa cartella.';

  @override
  String get savedContainerSettingsNotFound =>
      'Impossibile trovare le impostazioni salvate per questo contenitore.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'Impossibile aggiornare la posizione del contenitore: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'Selezione file non riuscita: $error';
  }

  @override
  String get passwordOrKeyfilesRequired =>
      'È richiesta una password o dei file chiave';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Password errata o vault non valido';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Password errata o contenitore non valido';

  @override
  String get decryptingLabel => 'Decifratura…';

  @override
  String get loadingContainerFromStorage =>
      'Caricamento del contenitore… Quelli grandi o nel cloud possono richiedere tempo.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Tentativo dello slot chiave $attempted di $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Tentativo dello slot chiave…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Verifica della credenziale $attempted di $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown =>
      'Verifica della credenziale…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'Tentativo con $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Monta contenitore';

  @override
  String formatContainerLabel(String format) {
    return 'Contenitore $format';
  }

  @override
  String formatVaultLabel(String format) {
    return 'Vault $format';
  }

  @override
  String get encryptedContainerLabel => 'Contenitore cifrato';

  @override
  String get tapToSelectVaultFolder =>
      'Tocca per selezionare la cartella del vault…';

  @override
  String get tapToSelectContainerFile =>
      'Tocca per selezionare il file contenitore…';

  @override
  String get containerMissingTitle => 'Contenitore mancante';

  @override
  String get containerMissingExplanation =>
      'Il contenitore è stato spostato o eliminato, oppure la sua memoria è scollegata.';

  @override
  String get retryButtonLabel => 'Riprova';

  @override
  String get locateFileButtonLabel => 'Individua file';

  @override
  String get usePasswordButtonLabel => 'Usa password';

  @override
  String get authenticateButtonLabel => 'Autentica';

  @override
  String get usePasswordInsteadButtonLabel => 'Usa invece la password';

  @override
  String get usingSavedPasswordTooltip => 'Utilizzo della password salvata';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'Per i contenitori LUKS il file chiave sostituisce la password.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Monta senza consentire modifiche a questo contenitore';

  @override
  String get rememberContainerLabel => 'Ricorda contenitore';

  @override
  String get rememberContainerSubtitle =>
      'Fissa il contenitore sulla dashboard per un accesso rapido';

  @override
  String get cancelUnlockButtonLabel => 'Annulla sblocco';

  @override
  String get biometricSubjectContainer => 'contenitore';

  @override
  String get biometricSubjectUsbDrive => 'unità USB';

  @override
  String get usbNoSavedCredentialsMessage =>
      'Nessuna password salvata trovata. Inseriscila manualmente.';

  @override
  String get decryptingDriveLabel => 'Decifratura unità…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'Riconnetti \"$label\"';
  }

  @override
  String get unlockUsbDriveTitle => 'Sblocca unità USB';

  @override
  String get noUsbStorageDetectedTitle => 'Nessuna archiviazione USB rilevata';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Autenticati per sbloccare $subject';
  }

  @override
  String get noPatternConfiguredMessage =>
      'Nessuno schema configurato. Inserisci la password manualmente.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Troppi tentativi falliti. Bloccato per ${seconds}s.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Configurazione delle credenziali sicure. Sblocca manualmente una volta per consentire l\'accesso biometrico.';

  @override
  String get initSecureCredsPatternMessage =>
      'Configurazione delle credenziali sicure. Sblocca manualmente una volta per consentire l\'accesso con schema.';

  @override
  String get mountExistingContainerTitle => 'Monta contenitore esistente';

  @override
  String get mountUsbDriveTitle => 'Monta unità USB';

  @override
  String get mountUsbDriveSubtitle =>
      'Sblocca un contenitore su un\'unità flash OTG';

  @override
  String get formatUsbDriveTitle => 'Formatta unità USB';

  @override
  String get formatUsbDriveSubtitle =>
      'Cancella un\'unità e crea su di essa un nuovo contenitore cifrato';

  @override
  String get createNewContainerTitle => 'Crea nuovo contenitore';

  @override
  String get lockBeforeRemovingWarning =>
      'Blocca il contenitore prima di rimuoverlo.';

  @override
  String get settingsTooltip => 'Impostazioni';

  @override
  String get addVaultFabLabel => 'Aggiungi vault';

  @override
  String removedLabelUndo(String label) {
    return '\"$label\" rimosso';
  }

  @override
  String get undo => 'Annulla';

  @override
  String get pdfViewerNoSourceProvided => 'Nessuna origine PDF fornita.';

  @override
  String get pdfViewerFileEmpty => 'Il file PDF è vuoto o illeggibile.';

  @override
  String get pdfViewerNoDocumentLoaded => 'Nessun documento PDF caricato.';

  @override
  String get add => 'Aggiungi';

  @override
  String get reset => 'Ripristina';

  @override
  String couldNotExpose(String name) {
    return 'Impossibile esporre \"$name\".';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\" è ora disponibile per altre app.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'Impossibile smontare \"$name\".';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fissati $count elementi',
      one: 'Fissato 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimossi dai fissati $count elementi',
      one: 'Rimosso dai fissati 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Montaggio in sola lettura — le miniature vengono mostrate ma non salvate nel contenitore in questa sessione.';

  @override
  String failedLoadingFolder(String type) {
    return 'Caricamento cartella non riuscito: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Lettura archivio non riuscita: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Protetto da password';

  @override
  String get archivePasswordPromptMessage =>
      'Archivio protetto da password. Inserisci la password per visualizzarlo.';

  @override
  String get failedToReadFileFromArchive =>
      'Lettura del file dall\'archivio non riuscita';

  @override
  String failedToExtractFile(String type) {
    return 'Estrazione file non riuscita: $type';
  }

  @override
  String get failedToReadSecureItem =>
      'Lettura dell\'elemento sicuro non riuscita';

  @override
  String get openFileDialogTitle => 'Apri file';

  @override
  String chooseHowToOpen(String name) {
    return 'Scegli come aprire \"$name\":';
  }

  @override
  String get openAsEllipsis => 'Apri come…';

  @override
  String get chooseFileTypeToOpenAs => 'Scegli il tipo di file con cui aprire';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Ricorda sempre la scelta per i file .$ext';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Ricorda sempre la scelta per i file senza estensione';

  @override
  String get openAsDialogTitle => 'Apri come';

  @override
  String get mimeTypeText => 'Testo';

  @override
  String get mimeTypeImage => 'Immagine';

  @override
  String get mimeTypeVideo => 'Video';

  @override
  String get mimeTypeAudio => 'Audio';

  @override
  String get mimeTypeArchive => 'Archivio';

  @override
  String get mimeTypeOther => 'Altro';

  @override
  String get scanningSubfoldersForMedia =>
      'Scansione delle sottocartelle per contenuti multimediali…';

  @override
  String get noMediaFilesFoundRecursive =>
      'Nessun file multimediale trovato in questa cartella o nelle sue sottocartelle';

  @override
  String failedToScanSubfolders(String error) {
    return 'Scansione delle sottocartelle non riuscita: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Scansione delle sottocartelle per i contenuti multimediali… $count controllate';
  }

  @override
  String get mediaScanCancelled =>
      'Scansione dei contenuti multimediali annullata';

  @override
  String get mediaScanLimitReached =>
      'Scansione interrotta dopo molte cartelle. Nessun file multimediale trovato.';

  @override
  String get noAppFoundForFileType =>
      'Nessuna app trovata per questo tipo di file';

  @override
  String couldNotOpenFile(String name) {
    return 'Impossibile aprire \"$name\"';
  }

  @override
  String get couldNotShareFiles => 'Impossibile condividere i file selezionati';

  @override
  String get readOnlyCantMove =>
      'Contenitore in sola lettura — impossibile spostare elementi.';

  @override
  String get readOnlyCantPaste =>
      'Contenitore in sola lettura — impossibile incollare elementi.';

  @override
  String get clipboardSourceInvalid => 'L\'origine degli appunti non è valida';

  @override
  String get crossContainerPasteNotConfigured =>
      'L\'incolla tra contenitori diversi non è configurato.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Entrambi i contenitori devono restare montati per incollare dall\'uno all\'altro.';

  @override
  String get readOnlyCantDelete =>
      'Contenitore in sola lettura — impossibile eliminare elementi.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esportati $count file',
      one: 'Esportato 1 file',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'Esportazione annullata o non riuscita';

  @override
  String get deleteOriginalTitle => 'Eliminare l\'originale?';

  @override
  String get deleteOriginalFolderMessage =>
      'Importata. Eliminare la cartella originale dal dispositivo?';

  @override
  String get deleteOriginalFilesMessage =>
      'Importati. Eliminare i file originali dal dispositivo?';

  @override
  String get keepOriginal => 'Mantieni originale';

  @override
  String get deleteOriginalButton => 'Elimina originale';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminati $count elementi originali',
      one: 'Eliminato 1 elemento originale',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals =>
      'Impossibile eliminare in modo sicuro gli originali';

  @override
  String get videoCapturedEncrypted => 'Video salvato';

  @override
  String get photoCapturedEncrypted => 'Foto salvata';

  @override
  String cameraCaptureFailed(String type) {
    return 'Acquisizione dalla fotocamera non riuscita: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'Estrarre tutti i file nella cartella \"$folder\"?';
  }

  @override
  String get extract => 'Estrai';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estratti $count file',
      one: 'Estratto 1 file',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Estrazione non riuscita: $type';
  }

  @override
  String get archiveSelectionAction => 'Archivia';

  @override
  String get createArchiveTitle => 'Crea archivio';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Archiviazione non riuscita: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Cifra i nomi dei file';

  @override
  String get closeSearchTooltip => 'Chiudi ricerca';

  @override
  String get searchInThisFolderTooltip => 'Cerca in questa cartella';

  @override
  String get playMediaHereTooltip => 'Riproduci contenuti multimediali qui';

  @override
  String get rootFolderLabel => 'Radice';

  @override
  String folderPickerFailed(String error) {
    return 'Selezione cartella non riuscita: $error';
  }

  @override
  String get addAVaultTitle => 'Aggiungi un vault';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Seleziona prima una cartella di destinazione vuota';

  @override
  String get passwordRequired => 'È richiesta una password';

  @override
  String get vaultCreatedSuccessfully => 'Vault creato con successo.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Creazione del vault non riuscita — la cartella deve essere vuota.';

  @override
  String get unknownErrorOccurred => 'Si è verificato un errore sconosciuto';

  @override
  String get containerNameRequired => 'Il nome del contenitore è obbligatorio';

  @override
  String get enterValidSizeGreaterThanZero =>
      'Inserisci una dimensione valida maggiore di 0';

  @override
  String get passwordOrKeyfileRequired =>
      'È richiesta una password o almeno un file chiave';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'Le password del volume standard non corrispondono';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'Le password del volume nascosto non corrispondono';

  @override
  String get containerFileCreatedSuccessfully =>
      'File contenitore creato con successo.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Creazione del contenitore annullata o non riuscita.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'Spazio libero insufficiente. Servono $needed, disponibili $available.';
  }

  @override
  String get vaultKindContainerFile => 'File contenitore';

  @override
  String get vaultKindFolderVault => 'Vault a cartella';

  @override
  String get formatFileSystemLabel => 'Formatta file system';

  @override
  String get containerFormatLabel => 'Formato contenitore';

  @override
  String get fileNameLabel => 'Nome file';

  @override
  String get containerSizeLabel => 'Dimensione contenitore';

  @override
  String get unitLabel => 'Unità';

  @override
  String get passwordFieldLabel => 'Password';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Conferma password';

  @override
  String get hiddenVolumeHeader => 'Volume nascosto';

  @override
  String get createHiddenVolumeToggleTitle => 'Crea volume nascosto';

  @override
  String get createInvisibleSecondaryVolume =>
      'Crea un volume secondario invisibile';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Imposta prima la password o i file chiave esterni per attivare';

  @override
  String get hiddenPasswordLabel => 'Password nascosta';

  @override
  String get confirmHiddenPasswordLabel => 'Conferma password nascosta';

  @override
  String get hiddenSizeLabel => 'Dimensione nascosta';

  @override
  String get unitMbMegabytes => 'MB (Megabyte)';

  @override
  String get unitGbGigabytes => 'GB (Gigabyte)';

  @override
  String get hiddenFileSystemLabel => 'File system nascosto';

  @override
  String get vaultFormatLabel => 'Formato vault';

  @override
  String get gocryptfsCipherLabel => 'Cifrario del contenuto';

  @override
  String get gocryptfsNamesRandomIvOption =>
      'Casuale per cartella (predefinito)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Deterministico (per cartelle sincronizzate)';

  @override
  String get cryfsCipherLabel => 'Cifrario del contenuto';

  @override
  String get cryfsBlockSizeLabel => 'Dimensione blocco';

  @override
  String get destinationFolderLabel => 'Cartella di destinazione';

  @override
  String get selectEmptyFolderLabel => 'Seleziona una cartella vuota';

  @override
  String get tapToChooseVaultLocation =>
      'Tocca per scegliere dove verrà creato il vault…';

  @override
  String get folderVaultLimitationsNote =>
      'I vault a cartella non supportano file chiave, PIM, volumi nascosti né cifrari VeraCrypt/LUKS.';

  @override
  String get createVaultButton => 'Crea vault';

  @override
  String get createContainerButton => 'Crea contenitore';

  @override
  String get vaultCreationInProgressWait =>
      'Creazione del vault in corso. Attendere.';

  @override
  String get containerCreationInProgressWait =>
      'Creazione del contenitore in corso. Attendere.';

  @override
  String get createEncryptedVaultTitle => 'Crea vault cifrato';

  @override
  String get createEncryptedContainerTitle => 'Crea contenitore cifrato';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      'Impossibile leggere la capacità dell\'unità — inserisci la dimensione manualmente.';

  @override
  String get selectUsbDriveFirst => 'Seleziona prima un\'unità USB';

  @override
  String eraseDeviceTitle(String name) {
    return 'Cancellare \"$name\"?';
  }

  @override
  String get eraseDeviceMessage =>
      'Cancella definitivamente tutto su questa unità USB e lo sostituisce con un nuovo contenitore cifrato. Non annullabile.';

  @override
  String get eraseAndCreateButton => 'Cancella e crea';

  @override
  String get usbPermissionRequiredToContinue =>
      'È richiesta l\'autorizzazione USB per continuare';

  @override
  String get usbContainerCreatedSnack =>
      'Contenitore USB creato. Usa \"Monta unità USB\" per sbloccarlo.';

  @override
  String get usbContainerCreationFailed =>
      'Creazione del contenitore USB non riuscita.';

  @override
  String get formattingErasesEverythingWarning =>
      'La formattazione cancella tutto sull\'unità.';

  @override
  String get selectUsbDriveLabel => 'Seleziona unità USB';

  @override
  String get noUsbStorageDetected => 'Nessuna archiviazione USB rilevata';

  @override
  String get connectOtgDriveToFormat => 'Collega un\'unità OTG da formattare';

  @override
  String get refreshListButton => 'Aggiorna elenco';

  @override
  String get readyToFormat => 'Pronto per la formattazione';

  @override
  String get permissionRequired => 'Autorizzazione richiesta';

  @override
  String get readingDriveCapacity => 'Lettura capacità unità…';

  @override
  String get mustNotExceedDriveCapacity =>
      'Non deve superare la capacità effettiva dell\'unità.';

  @override
  String get quickFormatTitle => 'Formattazione rapida';

  @override
  String get quickFormatDescription =>
      'Salta il riempimento con zeri. Più veloce, ma i vecchi dati non vengono cancellati in modo sicuro.';

  @override
  String get eraseAndCreateContainerButton => 'Cancella e crea contenitore';

  @override
  String get usbContainerCreationInProgressWait =>
      'Creazione del contenitore in corso. Attendere.';

  @override
  String get formatUsbDriveScreenTitle => 'Formatta unità USB';

  @override
  String get playlistTransitionAnimationLabel =>
      'Animazione transizione playlist';

  @override
  String get playlistTransitionSlideLabel => 'Scorrimento (predefinito)';

  @override
  String get playlistTransitionFadeLabel => 'Dissolvenza';

  @override
  String get playlistTransitionZoomLabel => 'Zoom e scala';

  @override
  String get playlistTransitionDepthLabel => 'Pila in profondità';

  @override
  String get playlistTransitionCubeLabel => 'Cubo 3D';

  @override
  String get playlistTransitionFlipLabel => 'Capovolgimento 3D';

  @override
  String get useBackupHeaderToggleTitle => 'Usa intestazione di backup';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Usa l\'header di backup alla fine del volume se quello principale è danneggiato.';

  @override
  String get keepCurrentOption => 'Mantieni attuale';

  @override
  String get toolExpandVolumeSubtitle =>
      'Ingrandisce un volume standard, come il Volume Expander desktop';

  @override
  String get luksToolsExpandNote =>
      'Esegui prima un backup del contenitore. Supporta LUKS1 e LUKS2. NTFS ed ext2/3/4 possono essere estesi sul posto; FAT ed exFAT no. Lo spazio aggiunto può essere riempito con zeri cifrati. Un file chiave sostituisce la password.';

  @override
  String get bitlockerToolsExpandNote =>
      'Esegui prima un backup del contenitore. Questa operazione riscrive i metadati BitLocker per coprire lo spazio aggiunto; prova prima su una copia. Funziona con volumi BitLocker completamente cifrati (Windows 7 o successivo), come file raw o all\'interno di un VHD/VHDX fisso o dinamico. Per le immagini disco, inserisci la nuova dimensione totale; anche il disco virtuale e la sua ultima partizione (MBR o GPT) vengono ingranditi, quindi la partizione BitLocker deve essere l\'ultima. BitLocker To Go e la cifratura del solo spazio utilizzato non sono supportati. NTFS può essere esteso sul posto; FAT ed exFAT no. Lo spazio aggiunto può essere riempito con zeri cifrati. Sblocca con la password o la chiave di ripristino di 48 cifre.';

  @override
  String get bitlockerToolsPasswordLabel => 'Password o chiave di ripristino';

  @override
  String get toolHiddenInExistingTitle => 'Aggiungi volume nascosto';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Crea un volume nascosto all’interno di un volume standard esistente';

  @override
  String get vcToolsNoContainer => 'Nessun contenitore selezionato';

  @override
  String get vcToolsPasswordLabel => 'Password del volume';

  @override
  String get vcToolsPimLabel => 'PIM (facoltativo)';

  @override
  String get vcToolsInitFreeSpace => 'Inizializza nuovo spazio';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Riempie lo spazio aggiunto con dati cifrati, rendendolo indistinguibile dal resto. Disattiva per un\'estensione rapida.';

  @override
  String get vcToolsExpandAction => 'Espandi volume';

  @override
  String get vcToolsExpandNote =>
      'Prima viene ingrandito il contenitore, poi il file system occupa il nuovo spazio, se possibile (NTFS, ext2/3/4). FAT ed exFAT non possono essere estesi sul posto; il nuovo spazio resta non allocato. Esegui prima un backup.';

  @override
  String get vcToolsExpandDone => 'Volume espanso';

  @override
  String get vcToolsGrowFsToggle => 'Estendi anche il file system';

  @override
  String get vcToolsGrowFsToggleHint =>
      'Permette ai volumi NTFS ed ext2/3/4 di usare subito il nuovo spazio, senza riformattare.';

  @override
  String get vcToolsGrowFsOnlyAction => 'Estendi solo il file system';

  @override
  String get vcToolsFsGrown =>
      'File system esteso: lo spazio aggiunto è pronto all’uso.';

  @override
  String get vcToolsFsAlreadyFills =>
      'Il file system occupa già tutto il volume.';

  @override
  String get vcToolsFsUnsupported =>
      'Questo file system non può essere esteso sul posto (FAT, exFAT). Il nuovo spazio resta non allocato fino alla riformattazione; esegui prima un backup dei file.';

  @override
  String get vcToolsFsBusy =>
      'Ci sono ancora file aperti. Chiudili, blocca il volume e riprova “Estendi solo il file system”.';

  @override
  String get vcToolsFsNeedsCheck =>
      'Il file system richiede un controllo. Esegui “Controlla e ripara”, poi usa “Estendi solo il file system”.';

  @override
  String get vcToolsFsFailed =>
      'Impossibile estendere il file system. Il volume stesso è stato esteso; esegui “Controlla e ripara” prima di usarlo.';

  @override
  String get vcToolsAnalyzeAction => 'Controlla spazio libero';

  @override
  String get vcToolsMaxHidden => 'Volume nascosto più grande possibile';

  @override
  String get vcToolsNoRoom =>
      'Nessuno spazio per un volume nascosto: la fine del volume esterno è in uso.';

  @override
  String get vcToolsHiddenSizeLabel => 'Dimensione volume nascosto (MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Password volume nascosto';

  @override
  String get vcToolsHiddenConfirmLabel => 'Conferma password volume nascosto';

  @override
  String get vcToolsHiddenFsLabel => 'File system del volume nascosto';

  @override
  String get vcToolsQuickFormat => 'Formattazione rapida';

  @override
  String get vcToolsCreateHiddenAction => 'Crea volume nascosto';

  @override
  String get vcToolsHiddenDone => 'Volume nascosto creato';

  @override
  String get vcToolsHiddenNote =>
      'Il volume nascosto usa lo spazio libero alla fine del volume esterno. Monta sempre il volume esterno con la protezione del volume nascosto quando ci scrivi, altrimenti il volume nascosto può essere sovrascritto.';

  @override
  String get vcToolsPasswordsDiffer => 'Le password non corrispondono.';

  @override
  String get vcToolsInvalidSize => 'Inserisci una dimensione valida.';

  @override
  String get vcToolsCredentialsRequired =>
      'Inserisci la password del volume o aggiungi un file chiave.';

  @override
  String get readOnlyModeLabel => 'Modalità sola lettura';

  @override
  String get alwaysOpenReadOnlyLabel => 'Sempre in sola lettura';

  @override
  String get changePasswordTitle => 'Cambia password';

  @override
  String get confirmNewPasswordLabel => 'Conferma nuova password';

  @override
  String get mediaDiagnosticsTitle => 'Diagnostica multimediale';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'Sola lettura';

  @override
  String get textEditorCaretScrubberLabel =>
      'Trascina verso sinistra o destra per spostare il cursore';

  @override
  String get textEditorFindTooltip => 'Cerca nel file';

  @override
  String get textEditorFindHint => 'Cerca';

  @override
  String get textEditorReplaceHint => 'Sostituisci';

  @override
  String get textEditorToggleReplaceTooltip => 'Mostra/nascondi sostituisci';

  @override
  String get textEditorPreviousMatchTooltip => 'Corrispondenza precedente';

  @override
  String get textEditorNextMatchTooltip => 'Corrispondenza successiva';

  @override
  String get textEditorCaseSensitiveTooltip => 'Maiuscole/minuscole';

  @override
  String get textEditorRegexTooltip => 'Usa espressione regolare';

  @override
  String get textEditorCloseFindTooltip => 'Chiudi ricerca';

  @override
  String get textEditorNoMatches => 'Nessun risultato';

  @override
  String get textEditorReplaceAllButton => 'Sostituisci tutto';

  @override
  String get textEditorMoreActionsTooltip => 'Altre azioni';

  @override
  String get textEditorGoToLineMenuItem => 'Vai alla riga…';

  @override
  String get textEditorGoToStartMenuItem => 'Vai all\'inizio';

  @override
  String get textEditorGoToEndMenuItem => 'Vai alla fine';

  @override
  String get textEditorFormatDocumentMenuItem => 'Formatta documento';

  @override
  String get textEditorMinifyJsonMenuItem => 'Minifica JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'Impossibile formattare questo file: controlla prima che sia valido';

  @override
  String get textEditorGoToLineDialogTitle => 'Vai alla riga';

  @override
  String get textEditorGoToLineFieldLabel => 'Numero di riga';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Inserisci un numero di riga compreso tra 1 e $maxLine';
  }

  @override
  String get goToLineButton => 'Vai';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi selezionati',
      one: '1 elemento selezionato',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get deselectAll => 'Deseleziona tutto';

  @override
  String get layoutModeMasonry => 'Mosaico';

  @override
  String get conflictResolutionTitle => 'Conflitto file';

  @override
  String get replaceExistingFile => 'Sostituisci il file esistente';

  @override
  String get sortContainersModeManual => 'Manuale (trascina per riordinare)';

  @override
  String get sortContainersModeUnlockStatus =>
      'Stato di sblocco (sbloccati per primi)';

  @override
  String get sortContainersModeNameAZ => 'Nome (A–Z)';

  @override
  String get sortContainersModeNameZA => 'Nome (Z–A)';

  @override
  String get sortContainersModeNewest => 'Più recenti per primi';

  @override
  String get sortContainersModeOldest => 'Meno recenti per primi';

  @override
  String get thumbnailCacheAppCacheLabel => 'Cache dell\'app';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Cifrate nella cache dell\'app. Veloce; svuotata automaticamente quando lo spazio scarseggia.';

  @override
  String get thumbnailCacheInContainerLabel => 'Nel contenitore';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Salvate nel contenitore cifrato. Protetto, ma le scritture sono più lente.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Cartella nascosta';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'Salvate in una cartella nascosta .thumbcache nella radice. Non viene svuotata automaticamente.';

  @override
  String get thumbnailCacheDisabledLabel => 'Disattivata';

  @override
  String get thumbnailCacheDisabledDesc =>
      'Nessuna cache su disco. Le miniature vengono rigenerate a ogni caricamento.';

  @override
  String get unlockContainerTitle => 'Sblocca contenitore';

  @override
  String get standardVolumeSlotName => 'Volume standard';

  @override
  String get passwordLabel => 'Password';

  @override
  String get unlockVaultButtonLabel => 'Sblocca vault';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS usa migliaia di piccoli file a blocchi. Senza l\'accesso diretto all\'archiviazione è molto più lento.';

  @override
  String get folderVaultStorageAccessWarning =>
      'L\'accesso diretto all\'archiviazione è disattivato. I vault a cartella potrebbero essere più lenti.';

  @override
  String get unlockDriveButton => 'Sblocca unità';

  @override
  String get selectAllAction => 'Seleziona tutto';

  @override
  String get clearSelectionAction => 'Cancella selezione';

  @override
  String get clearSelectionTooltip => 'Cancella selezione';

  @override
  String get selectionOptionsTooltip => 'Opzioni di selezione';

  @override
  String get readOnlyContainerTooltip => 'Contenitore in sola lettura';

  @override
  String get moveAction => 'Sposta';

  @override
  String get renameAction => 'Rinomina';

  @override
  String get exportToDeviceAction => 'Esporta sul dispositivo';

  @override
  String get openWithAppAction => 'Apri con app';

  @override
  String get shareAction => 'Condividi';

  @override
  String get pinAction => 'Fissa';

  @override
  String get pinSelectedAction => 'Fissa selezionati';

  @override
  String get unpinAction => 'Rimuovi dai fissati';

  @override
  String get unpinSelectedAction => 'Rimuovi selezionati dai fissati';

  @override
  String get documentProviderSettingsMenu => 'Impostazioni provider documenti';

  @override
  String get exposeAsDocumentProviderMenu => 'Esponi come provider documenti';

  @override
  String get searchInThisFolderHint => 'Cerca in questa cartella…';

  @override
  String get clearTooltip => 'Cancella';

  @override
  String get backToDashboardTooltip => 'Torna alla dashboard';

  @override
  String get cancelPasteButton => 'Annulla incolla';

  @override
  String get cancelImportButton => 'Annulla importazione';

  @override
  String get continueButton => 'Continua';

  @override
  String get skipButton => 'Salta';

  @override
  String get keepBothButton => 'Mantieni entrambi';

  @override
  String get clearAllButton => 'Cancella tutto';

  @override
  String get autoMountWhenUnlocksTitle =>
      'Monta automaticamente allo sblocco del contenitore';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Esponi di nuovo automaticamente questa cartella la prossima volta';

  @override
  String get unmountButton => 'Smonta';

  @override
  String get filtersMenuItem => 'Filtri';

  @override
  String get sortOptionsTooltip => 'Opzioni di ordinamento';

  @override
  String get layoutOptionsTooltip => 'Opzioni di layout';

  @override
  String get lockContainerTooltip => 'Blocca contenitore';

  @override
  String get renameTooltip => 'Rinomina';

  @override
  String get cancelUpdatingPasswordTooltip => 'Annulla aggiornamento password';

  @override
  String get unlockSettingsButton => 'Sblocca impostazioni';

  @override
  String get updateSavedCredentialsButton => 'Aggiorna credenziali salvate';

  @override
  String get verifyCredentialsTitle => 'Verifica credenziali';

  @override
  String get verifyButton => 'Verifica';

  @override
  String get displayNameTitle => 'Nome visualizzato';

  @override
  String get containerNameHint => 'Nome contenitore';

  @override
  String get deleteFileDialogTitle => 'Eliminare il file?';

  @override
  String get deleteFilePermanentWarning =>
      'Questa azione è permanente e non può essere annullata.';

  @override
  String get unsavedChangesTitle => 'Modifiche non salvate';

  @override
  String get unsavedChangesMessage =>
      'Modifiche non salvate. Salvare prima di chiudere?';

  @override
  String get discardButton => 'Annulla modifiche';

  @override
  String get decryptingFileContent => 'Decifratura del contenuto del file...';

  @override
  String get cannotOpenFile => 'Impossibile aprire il file';

  @override
  String get changesSavedSuccessfully => 'Modifiche salvate con successo';

  @override
  String saveFailedWithError(String error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String linesCount(int count) {
    return 'Righe: $count';
  }

  @override
  String charsCount(int count) {
    return 'Caratteri: $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Impossibile decifrare il file dal vault.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'Il file non sembra essere un file di testo valido.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Impossibile riscrivere il file nel vault.';

  @override
  String get markdownViewerPreviewTooltip => 'Anteprima';

  @override
  String get markdownEmptyPreviewMessage =>
      'Nessuna anteprima disponibile al momento.';

  @override
  String get backTooltip => 'Indietro';

  @override
  String get forwardTooltip => 'Avanti';

  @override
  String get reloadTooltip => 'Ricarica';

  @override
  String get optionsTooltip => 'Opzioni';

  @override
  String get htmlViewerErrorTitle => 'Impossibile visualizzare questa pagina';

  @override
  String get htmlViewerLoadFailedMessage => 'Caricamento del file non riuscito';

  @override
  String get enableJavaScriptDialogTitle => 'Attivare JavaScript?';

  @override
  String get enableJavaScriptDialogMessage =>
      'La pagina potrà eseguire i propri script locali. Continua a non avere accesso alla rete.';

  @override
  String get disableJavaScriptMenu => 'Disattiva JavaScript';

  @override
  String get enableJavaScriptMenu => 'Attiva JavaScript';

  @override
  String get enterFullscreenMenu => 'Attiva schermo intero';

  @override
  String get thisFolderMenu => 'Questa cartella';

  @override
  String get allInclSubfoldersMenu => 'Tutto (incluse sottocartelle)';

  @override
  String get disableShuffleMenu => 'Disattiva riproduzione casuale';

  @override
  String get shufflePlaylistMenu => 'Riproduzione casuale playlist';

  @override
  String get playlistOptionsTooltip => 'Opzioni playlist';

  @override
  String get screenOrientationMenu => 'Orientamento schermo';

  @override
  String get playlistTransitionMenu => 'Transizione playlist';

  @override
  String get renameFileMenu => 'Rinomina file';

  @override
  String get deleteFileMenu => 'Elimina file';

  @override
  String get thumbnailCarouselTooltip => 'Carosello miniature';

  @override
  String get advancedSettingsTooltip => 'Impostazioni avanzate';

  @override
  String get previousTooltip => 'Precedente';

  @override
  String get nextTooltip => 'Successivo';

  @override
  String get diagnosticsCopiedToClipboard =>
      'Diagnostica copiata negli appunti';

  @override
  String get diagnosticsErrorLabel => 'Errore';

  @override
  String get diagnosticsStateBuffering => 'Buffering';

  @override
  String get diagnosticsStatePlaying => 'In riproduzione';

  @override
  String get diagnosticsStatePaused => 'In pausa';

  @override
  String get rotate90Label => 'Ruota di 90°';

  @override
  String get imageFitModeLabel => 'Modalità adattamento immagine';

  @override
  String get slideshowDelayLabel => 'Ritardo presentazione';

  @override
  String get playbackSpeedLabel => 'Velocità di riproduzione';

  @override
  String get subtitlesLabel => 'Sottotitoli';

  @override
  String get playbackSettingsTitle => 'Impostazioni di riproduzione';

  @override
  String get imageFitContain => 'Contieni';

  @override
  String get imageFitWidth => 'Adatta larghezza';

  @override
  String get imageFitHeight => 'Adatta altezza';

  @override
  String nSecondsDelay(int n) {
    return '$n secondi';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '${speed}x (normale)';
  }

  @override
  String playbackSpeedValue(String speed) {
    return '${speed}x';
  }

  @override
  String slideshowDelaySecondsValue(int seconds) {
    return '${seconds}s';
  }

  @override
  String rotationDegreesValue(int degrees) {
    return '$degrees°';
  }

  @override
  String get sourceCodeTooltip => 'Codice sorgente';

  @override
  String get donateTooltip => 'Dona';

  @override
  String get shareAppTooltip => 'Condividi app';

  @override
  String get resetToDefaultsTooltip => 'Ripristina impostazioni predefinite';

  @override
  String get staticLabel => 'Statico';

  @override
  String get unmuteTooltip => 'Riattiva audio';

  @override
  String get muteTooltip => 'Disattiva audio';

  @override
  String get clearThumbnailCacheDialogTitle =>
      'Cancellare la cache delle miniature?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Elimina le miniature in cache di questo vault. Vengono rigenerate quando sfogli i contenuti multimediali.';

  @override
  String get clearCacheButton => 'Cancella cache';

  @override
  String get appCacheClearedUnlockMessage =>
      'Cache dell\'app cancellata. Sblocca il contenitore per cancellare la cache interna.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'Tutte le cache delle miniature sono state cancellate con successo.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'Cache dell\'app cancellata, ma non è stato possibile cancellare quella interna al contenitore.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Impossibile cancellare le cache delle miniature.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Autenticati per modificare le impostazioni';

  @override
  String get usbVaultSettingsTitle => 'Impostazioni vault USB';

  @override
  String get vaultSettingsTitle => 'Impostazioni vault';

  @override
  String get generalSectionHeader => 'Generale';

  @override
  String get securityCredentialsSectionHeader => 'Sicurezza e credenziali';

  @override
  String get securityOptionsLockedTitle => 'Opzioni di sicurezza bloccate';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Autenticati con le credenziali originali per modificare le impostazioni di sicurezza.';

  @override
  String get unlockCredentialsLabel => 'Credenziali di sblocco';

  @override
  String get unavailableSuffixLabel => '(Non disponibile)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Configura uno schema prima di salvare.';

  @override
  String get changePatternButton => 'Cambia schema';

  @override
  String get setPatternButton => 'Imposta schema';

  @override
  String get cacheDerivedKeyLabel => 'Memorizza nella cache la chiave derivata';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'Salta il KDF scrypt di CryFS la prossima volta (chiave mantenuta nell\'Android Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Riutilizza il materiale della chiave nell\'Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => 'Durata della chiave in cache';

  @override
  String get cacheDerivedKeyLifetimeNever => 'Finché non lo disattivo';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Rimossa automaticamente il $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Fissa l\'algoritmo per saltare il rilevamento automatico allo sblocco.';

  @override
  String get changeContainerPasswordTitle => 'Cambia password del contenitore';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'Le credenziali BitLocker non possono essere modificate qui. Usa \"Gestisci BitLocker\" su Windows.';

  @override
  String get systemIntegrationSectionHeader => 'Sistema e integrazione';

  @override
  String get autoLockDurationLabel => 'Durata blocco automatico';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Rimane aperto anche quando l\'app si blocca o lo schermo si spegne';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Segue le impostazioni di blocco automatico dell\'app e di blocco schermo';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Esponi i contenuti al selettore file di sistema quando sbloccato';

  @override
  String get thumbnailStorageSectionHeader => 'Archiviazione miniature';

  @override
  String get cacheModeLabel => 'Modalità cache';

  @override
  String get useGlobalDefaultSubtitle => 'Usa impostazione globale predefinita';

  @override
  String get thumbnailQualityLabel => 'Qualità miniature';

  @override
  String get clearThumbnailCacheTitle => 'Cancella cache miniature';

  @override
  String get vaultInformationSectionHeader => 'Informazioni sul vault';

  @override
  String get vaultInformationTileTitle => 'Visualizza dettagli del vault';

  @override
  String get vaultInfoLocationLabel => 'Posizione';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Sblocco necessario';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Sblocca questo vault per visualizzarne i dettagli tecnici.';

  @override
  String get vaultInfoLoadFailedTitle =>
      'Impossibile caricare le informazioni sul vault';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Si è verificato un errore durante la lettura dei dettagli di questo vault.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Dimensione del volume';

  @override
  String get vaultInfoFileSystemLabel => 'File system';

  @override
  String get vaultInfoReadOnlyLabel => 'Sola lettura';

  @override
  String get vaultInfoLuksVersionLabel => 'Versione LUKS';

  @override
  String get vaultInfoSectorSizeLabel => 'Dimensione settore';

  @override
  String get vaultInfoVaultFormatLabel => 'Formato del vault';

  @override
  String get vaultInfoCipherComboLabel => 'Combinazione di cifratura';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Soglia di accorciamento nomi file';

  @override
  String get vaultInfoFormatVersionLabel => 'Versione del formato';

  @override
  String get vaultInfoContentCipherLabel => 'Cifratura del contenuto';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Nomi dei file';

  @override
  String get vaultInfoPlaintextNamesValue => 'In chiaro';

  @override
  String get vaultInfoEncryptedNamesValue => 'Cifrati';

  @override
  String get vaultInfoBlockCipherLabel => 'Cifrario a blocchi';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Creato con';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => 'Ultima apertura con';

  @override
  String get vaultInfoYesValue => 'Sì';

  @override
  String get vaultInfoNoValue => 'No';

  @override
  String get vaultInfoBitlockerNote =>
      'I metadati dell\'header BitLocker non vengono analizzati, quindi cifrario e versione non sono disponibili.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Configura uno schema qui sopra prima di salvare.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'Questo metodo di sblocco richiede una password, oppure \"Memorizza nella cache la chiave derivata\" con file chiave.';

  @override
  String get saveConfigurationButton => 'Salva configurazione';

  @override
  String get incorrectPatternError => 'Schema errato';

  @override
  String get verifyPatternTitle => 'Verifica schema';

  @override
  String get verificationFailedError => 'Verifica non riuscita';

  @override
  String get incorrectCredentialsError => 'Credenziali errate';

  @override
  String get containerPasswordOptionalLabel =>
      'Password del contenitore (opzionale solo con file chiave)';

  @override
  String get pimOptionalLabel => 'PIM (opzionale)';

  @override
  String get usbDriveLockedLabel => 'Unità USB · Bloccata';

  @override
  String get lockedContainerLabel => 'Contenitore bloccato';

  @override
  String get operationInProgressWaitMessage =>
      'Un\'operazione è in corso. Attendi prima di bloccare.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Blocco non riuscito: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'Sono richiesti una nuova password o dei file chiave.';

  @override
  String get newPasswordsDoNotMatch => 'Le nuove password non corrispondono.';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'Password cambiata con successo.';

  @override
  String get failedToChangePasswordMessage =>
      'Impossibile cambiare la password. Verifica le credenziali precedenti.';

  @override
  String get currentCredentialsSectionHeader => 'Credenziali attuali';

  @override
  String get oldPasswordLabel => 'Vecchia password';

  @override
  String get oldPimOptionalLabel => 'Vecchio PIM (opzionale)';

  @override
  String get newCredentialsSectionHeader => 'Nuove credenziali';

  @override
  String get newPimOptionalLabel => 'Nuovo PIM (opzionale)';

  @override
  String get noContainersYetTitle => 'Ancora nessun contenitore';

  @override
  String get dashboardEmptyStateMessage =>
      'Monta un contenitore VeraCrypt, collega un\'unità USB o crea un nuovo vault.';

  @override
  String get sortFieldName => 'Nome';

  @override
  String get sortFieldSize => 'Dimensione';

  @override
  String get sortFieldType => 'Tipo';

  @override
  String get sortFieldDate => 'Data';

  @override
  String get layoutModeDetailedList => 'Elenco dettagliato';

  @override
  String get layoutModeCompactList => 'Elenco compatto';

  @override
  String get layoutModeGalleryGrid => 'Griglia galleria';

  @override
  String get galleryModeAction => 'Galleria';

  @override
  String get galleryModeTooltip => 'Modalità galleria';

  @override
  String get optionsAction => 'Opzioni';

  @override
  String get optionsActionTooltip => 'Opzioni';

  @override
  String get dateToday => 'Oggi';

  @override
  String get dateYesterday => 'Ieri';

  @override
  String get dateEarlier => 'In precedenza';

  @override
  String get readOnlyCantDeleteTooltip =>
      'Sola lettura — impossibile eliminare';

  @override
  String get readOnlyCantMoveTooltip => 'Sola lettura — impossibile spostare';

  @override
  String get readOnlyCantRenameTooltip =>
      'Sola lettura — impossibile rinominare';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (calcolo in corso…)';
  }

  @override
  String get sizeCalculatingLabel => 'calcolo in corso…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Modifica gli elementi sicuri per rinominarli';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Gli elementi del vault non possono essere aperti in app esterne';

  @override
  String get itemsCannotBeSharedMessage =>
      'Questi elementi non possono essere condivisi con altre app';

  @override
  String get mountedReadOnlyTooltip => 'Montato in sola lettura';

  @override
  String get readOnlyBadgeAbbreviation => 'SL';

  @override
  String freeSpaceLabel(String bytes) {
    return '$bytes liberi';
  }

  @override
  String get filteredLabel => 'filtrato';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartelle',
      one: '1 cartella',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'Tutti i file';

  @override
  String get filterImagesOption => 'Immagini';

  @override
  String get filterVideosOption => 'Video';

  @override
  String get filterAudioOption => 'Audio';

  @override
  String get filterDocumentsOption => 'Documenti';

  @override
  String get folderExposedAsStorageExplanation =>
      'Questa cartella è esposta come posizione di archiviazione, quindi altre app possono esplorarne i file.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi esistono già',
      one: '1 elemento esiste già',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Scegli un\'azione per ogni elemento o applicane una a tutti.';

  @override
  String get skipAllChipLabel => 'Salta tutti';

  @override
  String get overwriteAllChipLabel => 'Sovrascrivi tutti';

  @override
  String get overwriteItemDropdownLabel => 'Sovrascrivi';

  @override
  String get overwriteFolderDropdownLabel => 'Sovrascrivi cartella';

  @override
  String get fileOpsTransfersInProgressTitle => 'Trasferimenti in corso';

  @override
  String get fileOpsRecentTransfersTitle => 'Trasferimenti recenti';

  @override
  String get fileOpsNoRecentTransfersMessage => 'Nessun trasferimento recente';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Copie, spostamenti ed eliminazioni appariranno qui durante l\'esecuzione.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    return 'Mostra dettagli';
  }

  @override
  String get fileOpsDismissTooltip => 'Ignora';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi non riusciti:',
      one: '1 elemento non riuscito:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ altri $count';
  }

  @override
  String get transferActivityTooltip => 'Trasferimenti';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/s';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '~$time rimanente';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'Errore nella lettura del file: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Anteprima non disponibile per questo tipo di file.';

  @override
  String get avifFailedToRenderMessage =>
      'Impossibile visualizzare il file AVIF';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Impossibile caricare l\'immagine cifrata';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Impossibile caricare l\'immagine cifrata: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'Questa immagine è troppo grande per l\'anteprima';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'Memoria insufficiente per l\'anteprima di questa immagine. Chiudi altre app e riprova.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Formato immagine non valido o danneggiato.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current di $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current di $total  ·  scansione…';
  }

  @override
  String get mediaViewerScanningLabel => 'Scansione…';

  @override
  String get mediaFileDeletedMessage => 'File eliminato con successo';

  @override
  String get mediaFileDeleteFailedMessage => 'Impossibile eliminare il file';

  @override
  String get mediaFileRenamedMessage => 'File rinominato con successo';

  @override
  String get aboutScreenTitle => 'Informazioni';

  @override
  String get couldNotOpenLinkMessage => 'Impossibile aprire il link';

  @override
  String get fileManagerSettingsTitle => 'Impostazioni file manager';

  @override
  String get showMediaThumbnailsLabel => 'Mostra miniature multimediali';

  @override
  String get showMediaThumbnailsDesc =>
      'Mostra le miniature di immagini e video nella vista elenco';

  @override
  String get showFileNamesLabel => 'Mostra nomi file';

  @override
  String get showFileNamesDesc =>
      'Mostra etichette di testo sotto gli elementi nella vista a griglia';

  @override
  String get showBreadcrumbBarLabel => 'Mostra barra breadcrumb';

  @override
  String get showBreadcrumbBarDesc =>
      'Barra di navigazione del percorso in cima al browser';

  @override
  String get showStatsBarLabel => 'Mostra barra statistiche';

  @override
  String get showStatsBarDesc => 'Banner con numero di file e spazio libero';

  @override
  String get autoStartPlaylistModeLabel =>
      'Avvia automaticamente la modalità playlist';

  @override
  String get autoStartPlaylistModeDesc =>
      'Avvia in modalità playlist quando apri un elemento multimediale';

  @override
  String get showPlaylistCarouselLabel => 'Mostra carosello playlist';

  @override
  String get pauseLabel => 'Pausa';

  @override
  String get playLabel => 'Riproduci';

  @override
  String get emptyFolderTitle => 'Cartella vuota';

  @override
  String get emptyFolderMessage =>
      'Usa l\'azione Aggiungi per creare file o importarli dal dispositivo.';

  @override
  String get noResultsTitle => 'Nessun risultato';

  @override
  String noResultsForQueryMessage(String query) {
    return 'Niente in questa cartella corrisponde a \"$query\".';
  }

  @override
  String get playlistScrollModeMenu => 'Modalità scorrimento playlist';

  @override
  String get playlistScrollHorizontalLabel => 'Orizzontale';

  @override
  String get playlistScrollVerticalPageLabel => 'Verticale a pagine';

  @override
  String get playlistScrollVerticalContinuousLabel => 'Verticale continuo';

  @override
  String get redoTooltip => 'Ripeti';

  @override
  String get autosavingLabel => 'Salvataggio automatico…';

  @override
  String get savingLabel => 'Salvataggio…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Fotocamera disconnessa: $message';
  }

  @override
  String get unknownErrorFallback => 'errore sconosciuto';

  @override
  String get panoramaModeWide => 'Ampio';

  @override
  String get panoramaStitching => 'Unione in corso…';

  @override
  String panoramaShotCount(int count) {
    return 'Scatti: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor =>
      'In attesa del sensore di movimento…';

  @override
  String get panoramaStartSphereHint =>
      'Tocca l’otturatore, poi punta ogni punto';

  @override
  String get panoramaStartWideHint =>
      'Tocca l’otturatore, poi ruota lentamente e in modo uniforme';

  @override
  String get panoramaHoldStillHint => 'Resta fermo…';

  @override
  String get panoramaKeepVerticallyAlignedHint =>
      'Mantieni l’allineamento verticale';

  @override
  String get panoramaKeepLevelHint => 'Tieni il telefono in piano';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Punta un punto (o resta fermo per scattare)';

  @override
  String get panoramaSlowDownHint => 'Rallenta';

  @override
  String get panoramaAimAtDotHint => 'Punta un punto';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Segui la linea — tocca $done per terminare';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'Questo dispositivo non ha un sensore di movimento per i panorami';

  @override
  String get panoramaRearCameraRequiredError =>
      'Per i panorami serve la fotocamera posteriore';

  @override
  String get panoramaNotEnoughPhotosError =>
      'Foto insufficienti. Continua a ruotare ancora un po’.';

  @override
  String get panoramaStitchFailedError => 'Impossibile unire il panorama';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Servono i permessi per fotocamera e microfono.';

  @override
  String cameraErrorMessage(String error) {
    return 'Errore fotocamera: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage =>
      'Acquisizione della foto non riuscita';

  @override
  String get cameraRecordingFailedMessage => 'Registrazione non riuscita';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Registrazione non riuscita: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'La registrazione era troppo breve per essere salvata';

  @override
  String get cameraCouldNotSaveRecordingMessage =>
      'Impossibile salvare la registrazione';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'Impossibile salvare la cattura. È ancora disponibile per riprovare.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'Spazio insufficiente nel vault. Liberane e riprova.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'Impossibile salvare la registrazione: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Applicazione';

  @override
  String get aboutTagline => 'Gratis · Open source · Vault cifrato offline';

  @override
  String get aboutVersionTitle => 'Versione';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => 'Novità';

  @override
  String get aboutWhatsNewSubtitle =>
      'Vedi le modifiche recenti e le note di rilascio';

  @override
  String get aboutPrivacySecurityTitle => 'Privacy e sicurezza';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'Nessuna telemetria, la decifratura avviene in memoria';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'Nessuna telemetria, decifratura in memoria e cosa può comunque conservare il sistema';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'Nessun accesso alla rete, la decifratura avviene in memoria';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Formati supportati';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt e LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Volumi standard e nascosti, PIM personalizzato, file chiave, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker e BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'Supporto per passphrase utente e chiave di recupero numerica a 48 cifre';

  @override
  String get aboutDirectoryVaultsTitle => 'Vault a cartella';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM e SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 e AES-SIV), CryFS (v0.10+, 21 cifrari)';

  @override
  String get aboutVhdTitle => 'Dischi rigidi virtuali (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'Traduzione BAT per immagini disco fisse ed espandibili dinamiche';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Motore nativo';

  @override
  String get aboutCompiledLibrariesTitle => 'Librerie C++ compilate';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (crittografia hardware ARMv8 e SHA-2)\n• libavif e libgav1 (decodificatore immagini AVIF nativo)\n• libarchive v3.8.9 (motore per archivi ZIP, 7-Zip, RAR e TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 ed exFAT)\n• Tuxera NTFS-3G e mkntfs integrato\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (scansione codici QR)\n• cJSON v1.7.18 (metadati LUKS2 e Cryptomator)';

  @override
  String get aboutCommunitySectionHeader => 'Community e open source';

  @override
  String get aboutReportIssueTitle => 'Segnala un problema';

  @override
  String get aboutReportIssueSubtitle =>
      'Hai trovato un bug? Invia una segnalazione su GitHub';

  @override
  String get reportIssueSheetTitle => 'Segnala un problema';

  @override
  String get reportIssueSheetSubtitle =>
      'Scegli l\'opzione più vicina — apre un modulo GitHub precompilato';

  @override
  String get reportIssueBugTitle => 'Segnalazione di bug';

  @override
  String get reportIssueContainerTitle => 'Problema Vault/Contenitore';

  @override
  String get reportIssueContainerSubtitle =>
      'Problema di sblocco, montaggio o specifico del formato';

  @override
  String get reportIssueFeatureTitle => 'Richiesta di funzionalità';

  @override
  String get reportIssueOtherTitle => 'Qualcos\'altro';

  @override
  String get reportIssueOtherSubtitle => 'Sfoglia tutti i modelli su GitHub';

  @override
  String get aboutContributorsTitle => 'Collaboratori';

  @override
  String get aboutContributorsSubtitle =>
      'Le persone che hanno contribuito a realizzare VaultExplorer';

  @override
  String get aboutLicensesTitle => 'Licenze open source';

  @override
  String get aboutLicensesSubtitle =>
      'Librerie di terze parti usate in questa app';

  @override
  String get aboutFooterMadeWithLove => 'Realizzato con ❤ per la privacy.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — un vault gratuito, open source e offline per Android e desktop.\n\nMemorizza password, note e file all\'interno di un contenitore cifrato (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Link condivisibile copiato negli appunti';

  @override
  String get aboutPrivacySheetTitle => 'Privacy e sicurezza dei dati';

  @override
  String get aboutPrivacySheetSubtitle =>
      'Design di sicurezza al 100% offline, in memoria locale';

  @override
  String get privacyPointNoNetworkTitle => 'Nessun accesso alla rete richiesto';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer non richiede il permesso android.permission.INTERNET, quindi non può usare alcuna rete.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer non ha analisi né telemetria. La riproduzione multimediale raggiunge il lettore integrato tramite una connessione esclusivamente locale su questo computer, protetta da un token casuale.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'Decifratura e ricifratura avvengono in memoria. Alcune azioni scrivono dati leggibili su questo computer: l\'esportazione, l\'apertura di un file in un\'altra app e l\'anteprima di un file dall\'interno di un archivio. Le anteprime degli archivi usano una cartella privata che solo il tuo account può aprire; viene svuotata quando blocchi il vault o chiudi l\'app. Le modifiche di grandi dimensioni ai vault CryFS vengono tenute in memoria o in un file temporaneo cifrato.';

  @override
  String get privacyPointSavedVaultsTitleDesktop => 'Elenco dei vault salvati';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'I nomi, i percorsi e i metodi di sblocco dei vault che scegli di ricordare sono conservati in un file cifrato nella cartella locale dei dati delle applicazioni del tuo account, non in Documenti né in alcuna cartella sincronizzata. Attiva «Non salvare l\'elenco dei vault» nelle Impostazioni per mantenerli solo in memoria. Le versioni precedenti salvavano questo elenco in chiaro in Documenti; se quella cartella è sincronizzata nel cloud, elimina lì il vecchio file containers_v2.json.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'Cosa può comunque conservare il sistema';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Tutto ciò che esporti, apri in un\'altra app, monti o copi all\'esterno esce dalla protezione di VaultExplorer: l\'app destinataria può conservarne una copia e il sistema operativo può mantenere elenchi di file recenti, dump di arresto o di memoria e tracce di installazione. Usa queste azioni solo per ciò che ti serve.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Decifrato in memoria';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'Decifratura e ricifratura avvengono in memoria. Le poche operazioni che richiedono un file temporaneo, come registrare video o esportare, lo tengono nell\'archiviazione privata dell\'app e lo azzerano al termine.';

  @override
  String get privacyPointNoAnalyticsTitle => 'Nessuna analisi o telemetria';

  @override
  String get privacyPointNoAnalyticsBody =>
      'Nessun report di arresti anomali, tracciamento dell\'uso o SDK di terze parti raccoglie dati su di te o sul tuo dispositivo.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'I segreti restano nell\'archivio credenziali del sistema';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Le password e le chiavi memorizzate vengono salvate con la protezione delle credenziali del sistema operativo (Windows DPAPI o il portachiavi Linux), non nei file di VaultExplorer.';

  @override
  String get privacyPointKeystoreTitle =>
      'I segreti restano nell\'Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Password, schemi e chiavi derivate in cache memorizzati sono cifrati con AES-GCM tramite una chiave nell\'Android Keystore (supportata dall\'hardware dove disponibile).';

  @override
  String get privacyPointPosixTitle =>
      'Accelerazione POSIX e accesso all\'archiviazione';

  @override
  String get privacyPointPosixBody =>
      'I file dei vault a cartella vengono letti e scritti direttamente quando possibile, aggirando il più lento livello SAF di Android.';

  @override
  String get privacyPointScreenClipboardTitle => 'Protezione schermo e appunti';

  @override
  String get privacyPointScreenClipboardBody =>
      'Blocco dell\'anteprima delle app recenti, blocco facoltativo degli screenshot (FLAG_SECURE) e pulizia automatica degli appunti corrotti quando la finestra ottiene il focus. Le password copiate dagli elementi del vault vengono contrassegnate come sensibili su Android 13+ e cancellate automaticamente dopo 30 secondi se non utilizzate.';

  @override
  String get privacyPointMaskModeTitle => 'Modalità mascherata';

  @override
  String get privacyPointMaskModeBody =>
      'Può camuffare l\'app da gestore file locale funzionante, con icona e nome diversi. Tieni premuto il titolo per 2 secondi per accedere al vault.';

  @override
  String get privacyPointExternalLinksTitle =>
      'I link esterni si aprono nel browser';

  @override
  String get privacyPointExternalLinksBody =>
      'I link si aprono nel browser predefinito.';

  @override
  String get truncatedListingWarning =>
      'Vengono mostrati i primi 50.000 elementi — questa cartella ne contiene altri.';

  @override
  String get masonryStyleLabel => 'Disposizione del mosaico';

  @override
  String get masonryStyleRows => 'Righe giustificate';

  @override
  String get masonryStyleColumns => 'Colonne';

  @override
  String get gridCornerStyleLabel => 'Angoli delle miniature';

  @override
  String get gridCornerRoundedLabel => 'Arrotondati';

  @override
  String get gridCornerSquareLabel => 'Squadrati';

  @override
  String get gridSpacingLabel => 'Spaziatura miniature';

  @override
  String get gridSpacingNone => 'Nessuno';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'Adatta alla dimensione delle celle';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Dimensione automatica · qualità $quality%';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size px · qualità $quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Layout barra degli strumenti';

  @override
  String get listViewOptionsSectionHeader => 'Opzioni vista elenco';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Colonne vista elenco dettagliato';

  @override
  String get galleryGridViewSectionHeader => 'Vista griglia galleria';

  @override
  String get browserLayoutSectionHeader => 'Layout browser';

  @override
  String get mediaViewerSectionHeader => 'Visualizzatore multimediale';

  @override
  String get viewModeAction => 'Modalità visualizzazione';

  @override
  String get sortAction => 'Ordina';

  @override
  String get playMediaAction => 'Riproduci contenuto multimediale';

  @override
  String get libraryTabAlbums => 'Album';

  @override
  String get libraryTabArtists => 'Artisti';

  @override
  String get libraryTabGenres => 'Generi';

  @override
  String get libraryTabTracks => 'Brani';

  @override
  String get libraryTabFolders => 'Cartelle';

  @override
  String get nowPlayingQueue => 'Coda di riproduzione';

  @override
  String get nowPlayingShuffle => 'Casuale';

  @override
  String get nowPlayingRepeatOff => 'Ripetizione disattivata';

  @override
  String get nowPlayingRepeatAll => 'Ripeti tutto';

  @override
  String get nowPlayingRepeatOne => 'Ripeti questo brano';

  @override
  String get nowPlayingOpenViewer => 'Apri nel lettore multimediale';

  @override
  String get nowPlayingCollapse => 'Riduci lettore';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartelle',
      one: '1 cartella',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Cerca musica';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file audio finora',
      one: '1 file audio finora',
    );
    return 'Scansione delle cartelle in corso... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Lettura tag in corso... $read di $total';
  }

  @override
  String get libraryScanStop => 'Interrompi';

  @override
  String get libraryEmptyTitle => 'Nessun brano trovato';

  @override
  String get libraryEmptyMessage =>
      'Nessun file audio in questo vault, oppure le sue cartelle non sono leggibili.';

  @override
  String get libraryNoResults => 'Nessun risultato corrispondente alla ricerca';

  @override
  String get libraryUnknownArtist => 'Artista sconosciuto';

  @override
  String get libraryUnknownAlbum => 'Album sconosciuto';

  @override
  String get libraryUnknownGenre => 'Genere sconosciuto';

  @override
  String get libraryVariousArtists => 'Artisti vari';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brani',
      one: '1 brano',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count album',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'Riproduci';

  @override
  String get libraryShuffleAll => 'Riproduzione casuale';

  @override
  String get libraryMenuRescan => 'Cerca modifiche';

  @override
  String get libraryMenuRebuild => 'Rileggi tutti i tag';

  @override
  String get libraryMenuDeleteSaved => 'Elimina indice salvato';

  @override
  String get libraryMenuDeleteSavedDone => 'Indice salvato eliminato';

  @override
  String get libraryIncompleteNote =>
      'Alcune cartelle non sono state lette, quindi potrebbero essere ancora elencati file rimossi.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile leggere $count file',
      one: 'Impossibile leggere 1 file',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'Ordina';

  @override
  String get librarySortTitle => 'Titolo';

  @override
  String get librarySortArtist => 'Artista';

  @override
  String get librarySortYear => 'Anno';

  @override
  String get librarySortRecentlyAdded => 'Aggiunti di recente';

  @override
  String get librarySortName => 'Nome';

  @override
  String get librarySortTrackCount => 'Numero di brani';

  @override
  String get librarySortLength => 'Durata';

  @override
  String get librarySortReverse => 'Ordine inverso';

  @override
  String get musicModeAction => 'Modalità musica';

  @override
  String get musicModeMenuFolders => 'Cartelle musicali';

  @override
  String get musicModeMenuTurnOff => 'Disattiva modalità musica';

  @override
  String get libraryStorageInVault => 'Indice salvato in questa cassaforte';

  @override
  String get libraryStorageThisDevice =>
      'Indice salvato crittografato su questo dispositivo';

  @override
  String get musicScopeMessage =>
      'Scegli cosa includere nella modalità musica.';

  @override
  String get musicScopeAll => 'Tutto in questa posizione';

  @override
  String get musicScopeAllHint =>
      'Esamina tutte le cartelle. Più lento su posizioni molto ampie.';

  @override
  String get musicScopeChoose => 'Solo alcune cartelle';

  @override
  String get musicScopeAddFolder => 'Aggiungi una cartella';

  @override
  String get musicScopeNoFolders => 'Nessuna cartella ancora selezionata';

  @override
  String get musicScopeStart => 'Avvia';

  @override
  String get musicScopePickerAdd => 'Aggiungi questa cartella';

  @override
  String get musicScopePickerEmpty => 'Nessuna sottocartella presente';

  @override
  String get musicScopePickerRoot => 'Livello principale';

  @override
  String get musicScopeRemoveFolder => 'Rimuovi cartella';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artisti',
      one: '1 artista',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count generi',
      one: '1 genere',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brani',
      one: '1 brano',
    );
    return 'Riproduzione di $_temp0 da $source. Gli altri sono in altre posizioni.';
  }

  @override
  String get musicCoverChoose => 'Scegli un\'immagine di copertina';

  @override
  String get musicCoverRemove => 'Rimuovi copertina personalizzata';

  @override
  String get musicCoverFailed =>
      'Impossibile utilizzare questa immagine come copertina';

  @override
  String get musicMiniPrevious => 'Precedente';

  @override
  String get musicMiniNext => 'Successivo';

  @override
  String get musicMiniPlay => 'Riproduci';

  @override
  String get musicMiniPause => 'Pausa';

  @override
  String get musicMiniStop => 'Interrompi riproduzione';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free liberi / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Vol $volId · Montato';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Capacità utilizzabile dell\'unità: $mb MB. Non deve essere superata.';
  }

  @override
  String get unlockMethodManualPassword => 'Password manuale';

  @override
  String get unlockMethodRememberPassword => 'Ricorda password';

  @override
  String get unlockMethodBiometrics => 'Sblocco biometrico';

  @override
  String get unlockMethodPattern => 'Sblocco con schema';

  @override
  String get unlockMethodPin => 'Sblocco con PIN';

  @override
  String get unlockMethodSubtitlePassword => 'Digita la password ogni volta';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Memorizzata in modo sicuro nell\'Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Usa impronta digitale o volto per sbloccare';

  @override
  String get unlockMethodSubtitlePattern => 'Disegna uno schema per sbloccare';

  @override
  String get unlockMethodSubtitlePin => 'Inserisci un PIN per sbloccare';

  @override
  String get videoDecoderUnavailableError =>
      'Decodificatore video non disponibile — conflitto sul codec hardware';

  @override
  String get mediaStreamInitFailedError =>
      'Inizializzazione dello stream multimediale non riuscita';

  @override
  String get invalidAvifImage => 'Immagine AVIF non valida';

  @override
  String get verbImport => 'Importa';

  @override
  String get verbImported => 'Importato';

  @override
  String get verbExported => 'Esportato';

  @override
  String get verbMoved => 'Spostato';

  @override
  String get verbCopied => 'Copiato';

  @override
  String get verbDeleted => 'Eliminato';

  @override
  String get verbImporting => 'Importazione';

  @override
  String get verbExporting => 'Esportazione';

  @override
  String get verbMoving => 'Spostamento';

  @override
  String get verbCopying => 'Copia';

  @override
  String get verbDeleting => 'Eliminazione';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi $verb',
      one: '1 elemento $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count saltati';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count non riusciti';
  }

  @override
  String get statusCancelled => 'Annullato';

  @override
  String get statusFailed => 'Non riuscito';

  @override
  String get statusCompleted => 'Completato';

  @override
  String get fileOpCheckingSpace => 'Controllo spazio disponibile…';

  @override
  String get fileOpResolvingConflicts => 'Risoluzione conflitti…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'Spazio insufficiente — servono $required, disponibili solo $free';
  }

  @override
  String get fileOpMoveFailed => 'Spostamento non riuscito';

  @override
  String get fileOpCopyFailed => 'Copia non riuscita';

  @override
  String get fileOpDeleteFailed => 'Eliminazione non riuscita';

  @override
  String get fileOpDiskFull => 'Disco pieno';

  @override
  String get fileOpImporting => 'Importazione…';

  @override
  String get fileOpExporting => 'Esportazione…';

  @override
  String fileOpImportingName(String name) {
    return 'Importazione di $name…';
  }

  @override
  String fileOpExportingName(String name) {
    return 'Esportazione di $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return 'Spostamento di $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'Copia di $name…';
  }

  @override
  String get fileOpDeleting => 'Eliminazione…';

  @override
  String fileOpDeletingName(String name) {
    return 'Eliminazione di $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi rimossi',
      one: '1 elemento rimosso',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'Cerca in tutte le sottocartelle…';

  @override
  String get deepSearchEnabledTooltip =>
      'Ricerca nelle sottocartelle — tocca per limitare alla cartella corrente';

  @override
  String get deepSearchDisabledTooltip =>
      'Ricerca nella cartella corrente — tocca per cercare nelle sottocartelle';

  @override
  String get filterAction => 'Filtra';

  @override
  String get bookmarkAction => 'Aggiungi ai preferiti';

  @override
  String get unbookmarkAction => 'Rimuovi dai preferiti';

  @override
  String get bookmarkSelectedAction => 'Aggiungi selezionati ai preferiti';

  @override
  String get unbookmarkSelectedAction => 'Rimuovi selezionati dai preferiti';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiunti $count elementi ai preferiti',
      one: 'Aggiunto 1 elemento ai preferiti',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimossi $count elementi dai preferiti',
      one: 'Rimosso 1 elemento dai preferiti',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Mostra barra dei preferiti';

  @override
  String get showBookmarkBarDesc =>
      'Mostra gli elementi preferiti in una barra o barra laterale dei preferiti';

  @override
  String get bookmarkBarSectionHeader => 'Barra dei preferiti';

  @override
  String get noBookmarksYet => 'Ancora nessun elemento preferito salvato';

  @override
  String get reorderBookmarksTitle => 'Riordina preferiti';

  @override
  String get drawerBookmarksSectionTitle => 'Preferiti';

  @override
  String get openAction => 'Apri';

  @override
  String get bookmarkTargetMissing => 'L’elemento nei preferiti non esiste più';

  @override
  String get navBarVaultsLabel => 'Vault';

  @override
  String get navBarToolsLabel => 'Strumenti';

  @override
  String get toolsSearchHint => 'Cerca strumenti…';

  @override
  String get toolsSectionContainerUtilities => 'Utilità contenitore';

  @override
  String get toolsSectionFileCryptography => 'Crittografia file';

  @override
  String get toolsSectionStorageDiagnostics => 'Archiviazione e diagnostica';

  @override
  String get toolContainerSplitterTitle => 'Dividi e unisci';

  @override
  String get toolContainerSplitterSubtitle =>
      'Dividi un contenitore in parti, oppure riuniscile';

  @override
  String get toolContainerRepairTitle => 'Controlla e ripara';

  @override
  String get toolContainerRepairSubtitle =>
      'Diagnostica problemi di intestazione o file system';

  @override
  String get toolSingleFileCryptoTitle => 'Cifra / Decifra file';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Proteggi uno o più file senza un contenitore completo';

  @override
  String get toolStorageAnalyzerTitle => 'Analizzatore archiviazione';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'Scopri cosa occupa spazio nell’archiviazione locale o in un vault montato.';

  @override
  String get toolDuplicateFinderTitle => 'Ricerca file duplicati';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Trova e rimuovi file duplicati identici byte per byte per recuperare spazio';

  @override
  String get toolHashVerifierTitle => 'Checksum e verifica hash file';

  @override
  String get toolHashVerifierSubtitle =>
      'Verifica che i file di grandi dimensioni non siano danneggiati usando i checksum MD5/SHA';

  @override
  String get hashVerifierModeCompute => 'Calcola';

  @override
  String get hashVerifierModeVerify => 'Verifica';

  @override
  String get hashVerifierSelectSourceTitle => 'Seleziona origine file';

  @override
  String get hashVerifierAlgorithmsLabel => 'Algoritmi';

  @override
  String get hashVerifierNoAlgorithmSelected => 'Seleziona almeno un algoritmo';

  @override
  String get hashVerifierFilesLabel => 'File da sottoporre a hash';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Calcola $count hash',
      one: 'Calcola hash',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'File $current di $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Annullato.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile calcolare l\'hash di $count file',
      one: 'Impossibile calcolare l\'hash di 1 file',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'Copiato negli appunti';

  @override
  String get hashVerifierExportManifestButton => 'Esporta come manifesto';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Algoritmo del manifesto';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Salvato in $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Carica manifesto';

  @override
  String get hashVerifierChangeManifestButton => 'Cambia';

  @override
  String get hashVerifierManifestLabel => 'File manifesto';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '1 voce',
      zero: 'Nessuna voce',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'Aggiungi tutti i file da questa cartella';

  @override
  String get hashVerifierAddFilesToVerifyButton =>
      'Aggiungi file da verificare';

  @override
  String get hashVerifierVerifyAllButton => 'Verifica tutto';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Verifica del file $current di $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok corrispondenti, $mismatch non corrispondenti, $missing mancanti';
  }

  @override
  String get hashVerifierStatusMatch => 'Corrispondente';

  @override
  String get hashVerifierStatusMismatch => 'Non corrispondente';

  @override
  String get hashVerifierStatusMissing => 'File non aggiunto';

  @override
  String get hashVerifierStatusPending => 'Non ancora verificato';

  @override
  String get hashVerifierExpectedLabel => 'Previsto';

  @override
  String get hashVerifierActualLabel => 'Effettivo';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file aggiuntivi non elencati nel manifesto',
      one: '1 file aggiuntivo non elencato nel manifesto',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Carica un file manifesto per iniziare';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'Nessuna voce di checksum trovata in questo file';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'Impossibile leggere il manifesto: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiunti $count file dalla cartella del vault',
      one: 'Aggiunto 1 file dalla cartella del vault',
      zero: 'Nessun nuovo file trovato',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Vault';

  @override
  String get hashVerifierVaultPickerLabel => 'Vault';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'Nessun vault attualmente montato';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Controlla l\'intero vault';

  @override
  String get hashVerifierVaultScanningLabel => 'Scansione del vault…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file trovati',
      one: '1 file trovato',
      zero: 'Nessun file trovato ancora',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'Controllare l\'intero vault?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Avvia controllo';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Controllo $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => 'Controllo del vault completato';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file controllati',
      one: '1 file controllato',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$size elaborati';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count riusciti',
      one: '1 riuscito',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non riusciti',
      one: '1 non riuscito',
      zero: '0 non riusciti',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Trascorso: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage =>
      'Controllo del vault annullato.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Controllo del vault non riuscito: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'Nuovo controllo';

  @override
  String get hashVerifierVaultActionComputeTitle => 'Calcola l\'intero vault';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Verifica l\'intero vault';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Verificare un intero vault richiede un manifest proveniente da un vault.';

  @override
  String get duplicateFinderTargetLabel => 'Vault di destinazione';

  @override
  String get duplicateFinderTargetAllVaults => 'Tutti i vault aperti';

  @override
  String get duplicateFinderStartScan => 'Avvia scansione';

  @override
  String get duplicateFinderCancelScan => 'Annulla scansione';

  @override
  String get duplicateFinderRescan => 'Ripeti scansione';

  @override
  String get duplicateFinderScanningStage1 =>
      'Fase 1: indicizzazione e raggruppamento per dimensione...';

  @override
  String get duplicateFinderScanningStage2 =>
      'Fase 2: controllo delle intestazioni parziali dei file...';

  @override
  String get duplicateFinderScanningStage3 =>
      'Fase 3: verifica completa degli hash byte per byte...';

  @override
  String get duplicateFinderNoDuplicatesTitle =>
      'Nessun file duplicato trovato';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'Nessun duplicato — tutti i file analizzati sono unici.';

  @override
  String get duplicateFinderSelectRedundant => 'Seleziona ridondanti';

  @override
  String get duplicateFinderSelectAll => 'Seleziona tutto';

  @override
  String get duplicateFinderOriginalLabel => 'Originale';

  @override
  String get duplicateFinderDuplicateLabel => 'Duplicato';

  @override
  String get duplicateFinderConfirmDeleteTitle => 'Eliminare i file duplicati?';

  @override
  String get duplicateFinderSearchHint =>
      'Cerca duplicati per nome file o percorso...';

  @override
  String get toolNotImplementedYetMessage =>
      'Non ancora disponibile — arriverà in un prossimo aggiornamento.';

  @override
  String get splitJoinModeSplit => 'Dividi';

  @override
  String get splitJoinModeJoin => 'Unisci';

  @override
  String get splitSourceFileLabel => 'File di origine';

  @override
  String get splitChunkSizeLabel => 'Dimensione parti';

  @override
  String get splitChunkSizeCustomLabel => 'Dimensione personalizzata (MB)';

  @override
  String get splitChunkSizeFourMb => '4 MB';

  @override
  String get splitChunkSizeCloud8mb => '8 MB';

  @override
  String get splitChunkSizeCloud32mb => '32 MB';

  @override
  String get splitChunkSizeCloud => '100 MB';

  @override
  String get splitChunkSizeFat32 => '2 GB';

  @override
  String get splitChunkSizeFourGb => '4 GB';

  @override
  String get splitChunkSizeCustom => 'Personalizzata';

  @override
  String get splitContainerButton => 'Dividi contenitore';

  @override
  String get joinFirstPartLabel => 'Prima parte';

  @override
  String get joinOutputFileNameLabel => 'Nome file di output';

  @override
  String get joinContainerButton => 'Unisci file';

  @override
  String get chooseFileButton => 'Scegli file';

  @override
  String get chooseFolderButton => 'Scegli cartella';

  @override
  String get noFileSelectedLabel => 'Nessun file selezionato';

  @override
  String get noFolderSelectedLabel => 'Nessuna cartella selezionata';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'Contenitore diviso con successo';

  @override
  String get joinContainerSuccessMessage => 'File uniti con successo';

  @override
  String get cryptoDirectionEncrypt => 'Cifra';

  @override
  String get cryptoDirectionDecrypt => 'Decifra';

  @override
  String get singleFileCryptoInputFileLabel => 'File di input';

  @override
  String get singleFileCryptoCipherLabel => 'Cifrario';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Elimina i file originali dopo la cifratura';

  @override
  String get agePassphraseOnly =>
      'I file age sono protetti solo da una passphrase. Non è possibile usare file chiave.';

  @override
  String get ageNotPassphraseError =>
      'Questo file age è cifrato per una chiave pubblica, non con una passphrase, quindi non può essere aperto qui.';

  @override
  String get ageWorkFactorError =>
      'Il fattore di lavoro della password di questo file age è superiore a quello supportato dall’app.';

  @override
  String get qrBackupButton => 'Backup su carta (QR / PDF)';

  @override
  String get qrBackupTitle => 'Backup su carta';

  @override
  String get qrBackupHint =>
      'Questo codice contiene il file cifrato, non la passphrase. Salvalo o stampalo e conserva la passphrase altrove.';

  @override
  String get qrBackupFailedError =>
      'Impossibile creare il codice QR. Un codice contiene al massimo circa 1,9 KiB, quindi il file potrebbe essere troppo grande.';

  @override
  String get qrNotAgeError => 'Quel codice QR non contiene un file age.';

  @override
  String get cryptoAddTextButton => 'Aggiungi testo';

  @override
  String get cryptoPasteTextButton => 'Incolla testo';

  @override
  String get cryptoTextFieldLabel => 'Testo da cifrare';

  @override
  String get cryptoPasteFieldLabel => 'Testo cifrato';

  @override
  String get cryptoTextNameLabel => 'Nome';

  @override
  String get cryptoRemoveTextTooltip => 'Rimuovi testo';

  @override
  String get cryptoTextMemoryNote =>
      'Resta in memoria. Viene salvato solo il risultato cifrato.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi selezionati',
      one: '1 elemento selezionato',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Cifra testo';

  @override
  String get cryptoDecryptTextButton => 'Decifra testo';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cifra $count elementi',
      one: 'Cifra 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Decifra $count elementi',
      one: 'Decifra 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Mostra a schermo senza salvare';

  @override
  String get cryptoDecryptAndShowButton => 'Decifra e mostra';

  @override
  String get cryptoEmptyTextError => 'Prima scrivi o incolla del testo.';

  @override
  String get cryptoNotArmoredError =>
      'Non è un blocco di testo age completo. Includi le righe BEGIN ed END.';

  @override
  String get cryptoViewTooLargeError =>
      'Troppo grande da mostrare. Disattiva «Mostra a schermo» per salvarlo come file.';

  @override
  String get cryptoCopiedMessage => 'Copiato';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size di $max byte: entra in un backup su carta';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size di $max byte: troppo lungo per un backup su carta';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'Si apre solo in VaultExplorer. Si possono usare keyfile.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'Formato AES Crypt (.aes). Altre app AES Crypt possono aprirlo se non usi keyfile.';

  @override
  String get cryptoCipherNoteAge =>
      'Formato standard age: si apre anche con age, rage e altri strumenti age. Si può stampare come backup su carta.';

  @override
  String get paperBackupTitleLabel => 'Titolo';

  @override
  String get paperBackupNotesLabel => 'Note';

  @override
  String get paperBackupClearTextWarning =>
      'Titolo e note vengono stampati in chiaro. Non scriverci il segreto né la passphrase.';

  @override
  String get paperBackupDefaultTitle => 'Backup di testo cifrato';

  @override
  String get paperBackupCopyText => 'Copia testo';

  @override
  String get paperBackupSaveImage => 'Salva PNG';

  @override
  String get paperBackupSavePdf => 'Salva PDF';

  @override
  String get paperBackupPdfSaved => 'PDF salvato';

  @override
  String get paperBackupInstructions =>
      'Per recuperare: scansiona il codice con VaultExplorer (Decifra, poi Scansiona codice QR), oppure ricopia il blocco qui sotto in un file di testo esattamente come stampato. Aprilo con la passphrase in VaultExplorer o con lo strumento age: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cifra $count file',
      one: 'Cifra file',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Decifra $count file',
      one: 'Decifra file',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fatto — $count file elaborati',
      one: 'Fatto',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$succeeded di $total file elaborati — $failed non riusciti';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Aggiungi file';

  @override
  String get singleFileCryptoClearFilesButton => 'Cancella';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file selezionati',
      one: '1 file selezionato',
      zero: 'Nessun file selezionato',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'File $current di $total';
  }

  @override
  String get repairTargetStepTitle => 'Scegli una destinazione';

  @override
  String get repairTargetUnmountedFileOption => 'File non montato';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Ripristina un\'intestazione di backup su un contenitore che non hai aperto';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Esegui un controllo del file system su un vault già aperto';

  @override
  String get repairNoMountedVolumes => 'Nessun vault attualmente montato';

  @override
  String get repairScanButton => 'Esegui scansione diagnostica';

  @override
  String get repairDiagnosisHealthy => 'Nessun problema trovato';

  @override
  String get repairDiagnosisHeaderCorrupted => 'Intestazione danneggiata';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'File system sporco / smontaggio non pulito';

  @override
  String get repairRestoreBackupHeaderButton =>
      'Ripristina intestazione di backup';

  @override
  String get repairRunFilesystemCheckButton =>
      'Esegui controllo e correzione del file system';

  @override
  String get repairActionSucceededMessage =>
      'Riparazione completata con successo';

  @override
  String get repairActionFailedMessage =>
      'L\'azione di riparazione non è riuscita';

  @override
  String get storageAnalyzerTargetLabel => 'Volume';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Niente da analizzare';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Apri prima Archiviazione locale o monta un vault.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$used di $total usati';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'Per tipo di file';

  @override
  String get storageAnalyzerScanningMessage => 'Scansione del volume…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'Scansione interrotta dopo $count file — i risultati potrebbero essere incompleti.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'Nessun file trovato';

  @override
  String get storageCategoryImages => 'Immagini';

  @override
  String get storageCategoryVideos => 'Video';

  @override
  String get storageCategoryAudio => 'Audio';

  @override
  String get storageCategoryArchives => 'Archivi';

  @override
  String get storageAnalyzerTabMap => 'Mappa';

  @override
  String get storageAnalyzerTabFolders => 'Cartelle';

  @override
  String get storageAnalyzerTabTypes => 'Tipi';

  @override
  String get storageAnalyzerTabCleanup => 'Pulizia';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free liberi';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Contenuto della cassaforte: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files file · $size finora';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Alcune cartelle non sono state lette completamente, quindi i totali potrebbero essere troppo bassi.';

  @override
  String get storageAnalyzerStaleNotice =>
      'Questo volume è stato modificato dopo la scansione.';

  @override
  String get storageAnalyzerUpOneLevel => 'Livello superiore';

  @override
  String get storageAnalyzerEmptyFolder => 'Questa cartella è vuota.';

  @override
  String get storageAnalyzerMapHint =>
      'Tocca una cartella per aprirla. Tieni premuto per selezionare.';

  @override
  String get storageAnalyzerSortFiles => 'Numero di file';

  @override
  String get storageAnalyzerAllTypes => 'Tutti i tipi';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'File più grandi · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Suggerimenti';

  @override
  String get storageAnalyzerCleanupLarge => 'File grandi';

  @override
  String get storageAnalyzerCleanupStale => 'Non modificati da oltre un anno';

  @override
  String get storageAnalyzerCleanupTemp => 'File temporanei e superflui';

  @override
  String get storageAnalyzerCleanupEmpty => 'Cartelle vuote';

  @override
  String get storageAnalyzerCleanupReview => 'Controlla';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Nessun elemento evidente da eliminare. Questo volume sembra in ordine.';

  @override
  String get storageAnalyzerBiggestFiles => 'File più grandi';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Sfoglia i file più grandi su questo volume';

  @override
  String get storageAnalyzerAllSuggestions => 'Tutti i suggerimenti';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count selezionati · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Elimina definitivamente gli elementi selezionati e libera $size. Non annullabile.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Elimina definitivamente gli elementi selezionati ($files file, compreso il contenuto delle cartelle) e libera $size. Non annullabile.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return '$size liberati';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return 'Eliminati $deleted, ma non è stato possibile eliminare $failed. Liberati $size.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'Non è stato eliminato nulla.';

  @override
  String get storageAnalyzerDeleteError =>
      'Impossibile eliminare gli elementi selezionati.';

  @override
  String get storageAnalyzerRescanFolder =>
      'Scansiona di nuovo questa cartella';

  @override
  String get storageAnalyzerSelectAction => 'Seleziona';

  @override
  String get storageAnalyzerSelectAllHere =>
      'Seleziona tutto in questa cartella';

  @override
  String get storageAnalyzerOpenFolder => 'Apri cartella';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Generatore file chiave e passphrase';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Genera passphrase Diceware, password personalizzate e file chiave ad alta entropia';

  @override
  String get tabPassphrase => 'Passphrase';

  @override
  String get tabKeyfile => 'File chiave';

  @override
  String get modeDiceware => 'Passphrase Diceware';

  @override
  String get modeCustomPassword => 'Password personalizzata';

  @override
  String get keyfileTypeBinary => 'File chiave binario (.key)';

  @override
  String get keyfileTypeImage => 'File chiave immagine rumore (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Passphrase copiata negli appunti protetti';

  @override
  String get copyFingerprintSuccess => 'Impronta SHA-256 copiata negli appunti';

  @override
  String get saveKeyfileToVault => 'Salva nel vault montato';

  @override
  String get exportKeyfileToStorage =>
      'Esporta nell\'archiviazione del dispositivo';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'Nessun vault aperto disponibile. Monta prima un vault.';

  @override
  String get keyfileSelectDestinationVaultTitle =>
      'Seleziona vault di destinazione';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'ID volume: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'File chiave esportato in $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'File chiave salvato in $vaultName: $path';
  }

  @override
  String get keyfileWriteFailedMessage =>
      'Impossibile scrivere il file chiave nel vault';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Errore nel salvataggio nel vault: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Segreto generato';

  @override
  String get copyToClipboardTooltip => 'Copia negli appunti';

  @override
  String get generateNewTooltip => 'Genera nuovo';

  @override
  String get passphraseStrengthWeak => 'Debole';

  @override
  String get passphraseStrengthGood => 'Buona';

  @override
  String get passphraseStrengthStrong => 'Forte';

  @override
  String get passphraseStrengthUnbreakable => 'Inviolabile';

  @override
  String get passphraseCrackTimeInstant => '< 1 secondo';

  @override
  String get passphraseCrackTimeShort => 'Alcuni giorni / mesi';

  @override
  String get passphraseCrackTimeCenturies => 'Diversi secoli';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Milioni di anni';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Robustezza: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '$bits bit di entropia';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Tempo di violazione stimato: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'Opzioni EFF Diceware';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Numero di parole: $count parole';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits bit';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count parole';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Separatore parole';

  @override
  String get dicewareSeparatorHyphen => 'Trattino ( - )';

  @override
  String get dicewareSeparatorSpace => 'Spazio (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Trattino basso ( _ )';

  @override
  String get dicewareSeparatorDot => 'Punto ( . )';

  @override
  String get dicewareSeparatorSlash => 'Barra ( / )';

  @override
  String get dicewareWordCasingLabel => 'Maiuscole/minuscole parole';

  @override
  String get dicewareCasingLowercase => 'minuscolo';

  @override
  String get dicewareCasingTitleCase => 'Iniziale maiuscola';

  @override
  String get dicewareCasingUppercase => 'MAIUSCOLO';

  @override
  String get dicewareAppendDigitLabel => 'Aggiungi cifra casuale (0-9)';

  @override
  String get dicewareAppendSymbolLabel => 'Aggiungi simbolo casuale (!@#\$%)';

  @override
  String get customPasswordOptionsTitle => 'Opzioni password personalizzata';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Lunghezza: $length caratteri';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length caratteri';
  }

  @override
  String get customPasswordUppercaseLabel => 'Lettere maiuscole (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Lettere minuscole (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Numeri (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Simboli (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Escludi caratteri ambigui (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Dimensione file chiave binario';

  @override
  String get keyfileImageResolutionTitle => 'Risoluzione immagine rumore';

  @override
  String get keyfilePresetBytes64 => '64 byte (standard VeraCrypt)';

  @override
  String get keyfilePresetBytes256 => '256 byte';

  @override
  String get keyfilePresetBytes2048 => '2 KB';

  @override
  String get keyfilePresetBytes64kb => '64 KB';

  @override
  String get keyfilePresetBytes1mb => '1 MB (limite massimo)';

  @override
  String get keyfilePresetRes64 => '64 x 64 pixel (~16 KB)';

  @override
  String get keyfilePresetRes256 => '256 x 256 pixel (~256 KB)';

  @override
  String get keyfilePresetRes512 => '512 x 512 pixel (~1 MB)';

  @override
  String get keyfileGenerateNewTooltip => 'Genera nuovo file chiave';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Dimensione: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'Impronta SHA-256';

  @override
  String get keyfileCopyFingerprintTooltip => 'Copia impronta';

  @override
  String get duplicateFinderNoVaultsTitle => 'Nessun vault montato';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Monta almeno un vault per cercare i duplicati.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return 'Eliminare definitivamente $count file duplicati ($size) dai tuoi vault? Non annullabile.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton =>
      'Elimina definitivamente';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return 'Eliminati con successo $count file duplicati.';
  }

  @override
  String get duplicateFinderIntroTitle =>
      'Ricerca a 3 fasi per contenuto identico';

  @override
  String get duplicateFinderStagesDescription =>
      '• Fase 1: raggruppamento per dimensione (scansione istantanea dei metadati)\n• Fase 2: controllo intestazione parziale (SHA-256 su 16 KB di intestazione)\n• Fase 3: verifica completa dell\'hash (corrispondenza esatta byte per byte SHA-256)';

  @override
  String get duplicateFinderScanningVaultFallback => 'Scansione del vault...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Elaborazione: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'File analizzati: $scanned | Duplicati trovati: $groups gruppi ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '$count gruppi di duplicati trovati';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies copie trovate • Risparmia $saved di spazio';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '$count vault selezionati';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Gruppo $groupIndex: $size ($count copie trovate)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Spazio recuperabile: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'Anteprima file';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'Impossibile aprire l\'anteprima del file per $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Errore nell\'anteprima del file: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '$count file selezionati';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$size da liberare';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Elimina selezionati ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Cartella radice';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Seleziona file ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'La cartella è vuota';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'Seleziona $count file';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Seleziona cartella ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'Nessuna sottocartella qui';

  @override
  String get vaultFolderPickerConfirmRootButton => 'Seleziona cartella radice';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'Seleziona \"$folderName\"';
  }

  @override
  String get singleFileCryptoSelectInputTitle => 'Seleziona file di input';

  @override
  String get singleFileCryptoFromDeviceTitle =>
      'Dall\'archiviazione del dispositivo';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Scegli i file dal dispositivo usando il selettore file di sistema';

  @override
  String get singleFileCryptoFromVaultTitle => 'Da un vault montato';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Scegli i file da un contenitore cifrato aperto';

  @override
  String get singleFileCryptoSelectDestinationTitle =>
      'Seleziona cartella di destinazione';

  @override
  String get singleFileCryptoDeviceFolderTitle =>
      'Cartella nell\'archiviazione del dispositivo';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Salva l\'output in una cartella nell\'archiviazione del dispositivo';

  @override
  String get singleFileCryptoVaultFolderTitle => 'Cartella nel vault montato';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Salva l\'output all\'interno di un contenitore cifrato aperto';

  @override
  String get toolsSectionBackupSync => 'Backup e sincronizzazione';

  @override
  String get toolVaultSyncTitle => 'Sincronizzazione vault';

  @override
  String get toolVaultSyncSubtitle =>
      'Confronta due vault e copia ciò che manca o è più recente';

  @override
  String get vaultSyncTapToSelect =>
      'Tocca per selezionare un vault e una cartella';

  @override
  String get vaultSyncSwapTooltip => 'Scambia i due archivi';

  @override
  String get vaultSyncIntroTitle => 'Confronta due vault';

  @override
  String get vaultSyncCompareButton => 'Confronta';

  @override
  String get vaultSyncComparingLabel => 'Confronto dei vault…';

  @override
  String get vaultSyncScanFailedTitle => 'Impossibile leggere una cartella';

  @override
  String get vaultSyncScanFailedMessage =>
      'Una cartella del vault non è stata letta, quindi il confronto si è interrotto. Nulla è stato modificato. Blocca e sblocca il vault, poi confronta di nuovo.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Cartelle analizzate: $dirs | Differenze trovate: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Già sincronizzati';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'Tutti i $count file corrispondenti sono identici su entrambi i lati.';
  }

  @override
  String get vaultSyncRecompareButton => 'Confronta di nuovo';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '$count differenze trovate';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count file già corrispondono su entrambi i lati';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count da rivedere';
  }

  @override
  String get vaultSyncDirectionLabel => 'Direzione di sincronizzazione';

  @override
  String get vaultSyncDirectionTwoWay => 'Bidirezionale';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Copia i file mancanti e le versioni più recenti sull’altro lato.';

  @override
  String get vaultSyncStatusConflict => 'Da rivedere';

  @override
  String get vaultSyncStatusTypeMismatch => 'Tipo non corrispondente';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'File da un lato, cartella dall\'altro — risolvi nel browser di file';

  @override
  String get vaultSyncChangeActionTooltip =>
      'Cambia azione di sincronizzazione';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count modifiche in coda';
  }

  @override
  String get vaultSyncSyncNowButton => 'Sincronizza ora';

  @override
  String get vaultSyncConfirmTitle => 'Avviare la sincronizzazione?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Copia $count elementi ($bytes) tra i due lati. I file con lo stesso nome vengono sovrascritti.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'Seleziona vault e cartella $side';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'Le cartelle non possono essere uguali né annidate.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'I file copiati da un vault a $targets vengono salvati non cifrati.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Vault crittografato';

  @override
  String get vaultSyncTargetKindDevice =>
      'Memoria del dispositivo · non crittografata';

  @override
  String get vaultSyncTargetKindProvider =>
      'Provider di documenti · non crittografato';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Abilita l\'accesso alla memoria locale';

  @override
  String get vaultSyncNoStoragesTitle =>
      'Ancora nessun archivio da sincronizzare';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Aggiungi una cartella o un provider con +, oppure monta un vault.';

  @override
  String get vaultSyncReadOnlyBadge => 'Sola lettura';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Vault in sola lettura — impossibile copiarvi file';

  @override
  String get vaultSyncSyncingButton => 'Sincronizzazione…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Spazio insufficiente';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'Spazio insufficiente su $side: servono $required, liberi $free.';
  }

  @override
  String get removeMasterPasswordTitle => 'Rimuovi password principale';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Inserisci la tua password principale attuale per confermare la rimozione:';

  @override
  String get incorrectPassword => 'Password errata';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Ricorda layout e ordinamento per cartella';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Salva layout (elenco, griglia, masonry) e ordinamento per ogni cartella';

  @override
  String get defaultFolderLayoutLabel => 'Layout predefinito delle cartelle';

  @override
  String get fileInfoAction => 'Info';

  @override
  String get goToLocationAction => 'Vai alla posizione';

  @override
  String get copyPathAction => 'Copia percorso';

  @override
  String get automationTileTitle => 'Automazione';

  @override
  String get automationTileSubtitle =>
      'Consenti all\'automazione di sbloccare, bloccare, importare o esportare file da questo vault';

  @override
  String get automationScreenTitle => 'Automazione (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'L\'automazione non è ancora disponibile per i vault collegati via USB.';

  @override
  String get automationThisVaultSectionHeader => 'Questo vault';

  @override
  String get automationAccessLabel => 'Accesso automazione';

  @override
  String get automationPasswordSectionHeader => 'Password di automazione';

  @override
  String get automationPasswordStoredHint =>
      'Una password è salvata per UNLOCK_VAULT automatico. Salvane una nuova per sostituirla, oppure salva vuoto per cancellarla. L\'automazione può anche inviare una password nel broadcast.';

  @override
  String get automationPasswordNotStoredHint =>
      'Facoltativa. Senza, l\'automazione deve inviare una password a ogni broadcast UNLOCK_VAULT.';

  @override
  String get automationNewPasswordFieldLabel => 'Nuova password';

  @override
  String get automationPasswordFieldLabel => 'Password';

  @override
  String get automationClearPasswordButton => 'Cancella password memorizzata';

  @override
  String get automationSavePasswordButton => 'Salva password';

  @override
  String get automationTokenSectionHeader => 'Token API';

  @override
  String get automationTokenDescription =>
      'Condiviso da tutti i vault con accesso all\'automazione. Viene rinviato a ogni broadcast; un token errato o mancante viene ignorato senza avviso.';

  @override
  String get automationRegenerateTokenButton => 'Rigenera token';

  @override
  String get automationRegenerateTokenDialogTitle => 'Rigenerare il token?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'I profili Tasker e le macro MacroDroid che usano il token attuale smettono di funzionare senza avviso finché non li aggiorni.';

  @override
  String get automationRegenerateConfirmLabel => 'Rigenera';

  @override
  String get automationTokenRegeneratedMessage => 'Token rigenerato.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'Impossibile rigenerare il token.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'Impossibile aggiornare le impostazioni di automazione.';

  @override
  String get automationSavePasswordFailedMessage =>
      'Impossibile salvare la password di automazione.';

  @override
  String get automationPasswordClearedMessage =>
      'Password di automazione cancellata.';

  @override
  String get automationPasswordSavedMessage =>
      'Password di automazione salvata.';

  @override
  String get automationConfigSectionHeader => 'Stringhe di configurazione';

  @override
  String get automationConfigIntro =>
      'Tocca un valore per copiarlo. In Tasker usa \"Send Intent\"; in MacroDroid usa \"Intent\" con Intent Type impostato su Broadcast. Activity o Service falliscono con \"unable to find explicit activity class\".';

  @override
  String get automationConfigPackageLabel => 'Nome del pacchetto';

  @override
  String get automationConfigClassLabel => 'Classe receiver';

  @override
  String get automationConfigVaultUriLabel => 'URI di questo vault';

  @override
  String get automationConfigActionsSectionHeader => 'Azioni broadcast';

  @override
  String get automationActionUnlockLabel => 'Sblocca vault';

  @override
  String get automationActionLockLabel => 'Blocca vault';

  @override
  String get automationActionImportLabel => 'Importa file';

  @override
  String get automationActionExportLabel => 'Esporta file';

  @override
  String get automationActionWipeLabel => 'Elimina file';

  @override
  String get automationActionEmergencyLockLabel =>
      'Blocco di emergenza (Livello 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Purga di emergenza';

  @override
  String get automationTierOffLabel => 'Disattivata';

  @override
  String get automationTierOffSubtitle =>
      'L\'automazione non può accedere a questo vault';

  @override
  String get automationTierLifecycleLabel => 'Solo sblocco/blocco';

  @override
  String get automationTierLifecycleSubtitle =>
      'L\'automazione può solo sbloccare e bloccare questo vault, nient\'altro';

  @override
  String get automationTierFullLabel =>
      'Sblocco/blocco + importazione-esportazione file + sincronizzazione';

  @override
  String get automationTierFullSubtitle =>
      'L\'automazione può anche sincronizzare cartelle e importare o esportare file mentre questo vault è sbloccato';

  @override
  String get automationTutorialLinkLabel =>
      'Leggi il tutorial completo passo dopo passo';

  @override
  String get showHiddenFilesLabel => 'Mostra file nascosti';

  @override
  String get showHiddenFilesDesc =>
      'Mostra file nascosti e cartelle di sistema';

  @override
  String get dontAskAgain => 'Non chiedere più';

  @override
  String get deleteAfterImportLabel => 'Elimina i file dopo l\'importazione';

  @override
  String get deleteAfterImportModeAsk => 'Chiedi ogni volta';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Chiedi se eliminare i file originali dopo l\'importazione';

  @override
  String get deleteAfterImportModeKeep =>
      'Mantieni gli originali (non eliminare)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Non eliminare mai i file originali e non chiedere';

  @override
  String get deleteAfterImportModeDelete =>
      'Elimina automaticamente gli originali';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Elimina automaticamente i file originali dal dispositivo dopo l\'importazione';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Eliminazione dei file dopo l’importazione per questo vault';

  @override
  String get deleteAfterImportInheritGlobal => 'Eredita impostazione globale';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Impostazione globale in uso: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Chiedi ogni volta';

  @override
  String get deleteAfterImportVaultKeep => 'Mantieni sempre i file di origine';

  @override
  String get deleteAfterImportVaultDelete => 'Elimina sempre i file di origine';

  @override
  String get wizardBackButton => 'Indietro';

  @override
  String get wizardNextButton => 'Avanti';

  @override
  String get wizardStepBasicInfoTitle => 'Informazioni di base';

  @override
  String get wizardStepReviewTitle => 'Riepilogo';

  @override
  String get wizardCreateTypePrompt => 'Cosa vuoi creare?';

  @override
  String get wizardChooseFormatPrompt => 'Scegli un formato del contenitore';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Dettagli di crittografia';

  @override
  String get wizardSummaryTitle => 'Riepilogo';

  @override
  String get wizardSummaryPasswordLabel => 'Password';

  @override
  String get wizardPasswordSetValue => 'Impostata';

  @override
  String get wizardPasswordNotSetValue => 'Non impostata (uso di file chiave)';

  @override
  String get wizardSummaryKeyfilesLabel => 'File chiave';

  @override
  String get wizardSummaryPimDefaultValue => 'Predefinito';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'Unità USB';

  @override
  String get sectionKeyStorageIntegration =>
      'Archiviazione chiavi e accesso al sistema';

  @override
  String get advancedOptionsTitle => 'Opzioni avanzate';

  @override
  String get audioTrackTitle => 'Traccia audio';

  @override
  String get noAudioTracksAvailable => 'Nessuna traccia audio disponibile';

  @override
  String trackNumberLabel(int number) {
    return 'Traccia $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Sottotitolo $number';
  }

  @override
  String get offLabel => 'Disattivato';

  @override
  String get externalSubtitlesLabel => 'Sottotitoli esterni (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'P';

  @override
  String get subtitleSizeMedium => 'M';

  @override
  String get subtitleSizeLarge => 'G';

  @override
  String get subtitleSizeExtraLarge => 'XL';

  @override
  String get subtitlePositionLabel => 'Posizione';

  @override
  String get subtitlePositionBottom => 'In basso';

  @override
  String get subtitlePositionLower => 'Terzo inferiore';

  @override
  String get subtitlePositionCenter => 'Centro';

  @override
  String get subtitlePositionTop => 'In alto';

  @override
  String get editImageAction => 'Modifica immagine';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'Questo formato immagine non è supportato per la modifica.';

  @override
  String get cropToolLabel => 'Ritaglia';

  @override
  String get drawToolLabel => 'Disegna';

  @override
  String get textToolLabel => 'Testo';

  @override
  String get redactToolLabel => 'Oscura';

  @override
  String get rotateRightTooltip => 'Ruota a destra';

  @override
  String get cropAspectFreeLabel => 'Libero';

  @override
  String get cropAspectSquareLabel => 'Quadrato';

  @override
  String get cropAspectOriginalLabel => 'Originale';

  @override
  String get resetImageTooltip => 'Ripristina originale';

  @override
  String get resetImageConfirmTitle => 'Ripristinare l\'immagine?';

  @override
  String get resetImageConfirmMessage =>
      'Annulla tutte le modifiche di ritaglio e disegno di questa sessione.';

  @override
  String get addTextAnnotationTitle => 'Aggiungi testo';

  @override
  String get addTextAnnotationHint => 'Scrivi qualcosa…';

  @override
  String get saveImageSheetTitle => 'Salva modifiche';

  @override
  String get saveAsNewFileOption => 'Salva come nuovo file';

  @override
  String get overwriteOriginalOption => 'Sovrascrivi originale';

  @override
  String get newFileNameLabel => 'Nome del file';

  @override
  String get imageEditorPngNoteMessage =>
      'Le immagini modificate vengono salvate come PNG.';

  @override
  String get imageSavedMessage => 'Immagine salvata';

  @override
  String imageSaveFailedMessage(String error) {
    return 'Impossibile salvare l\'immagine: $error';
  }

  @override
  String get advancedRenameButton => 'Avanzate';

  @override
  String get advancedRenameBatchTitle => 'Ridenominazione in blocco';

  @override
  String get advancedRenameRulesTab => 'Regole';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Anteprima ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Cerca e sostituisci';

  @override
  String get advancedRenameFindTextLabel => 'Trova testo';

  @override
  String get advancedRenameFindTextHint =>
      'Inserisci testo o pattern da cercare...';

  @override
  String get advancedRenameReplaceWithLabel => 'Sostituisci con';

  @override
  String get advancedRenameReplaceWithHint => 'Nuovo testo o variabili...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Inserisci token di variabile dinamica';

  @override
  String get advancedRenameDateTimeTokens => 'TOKEN DI DATA E ORA';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Data standard ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Anno a 4 cifre ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Mese ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'Giorno del mese ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Ora ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'IDENTIFICATORI DINAMICI';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'UUID v4 univoco ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Alfanumerico casuale (8 caratteri)';

  @override
  String get advancedRenameRandomDigits => 'Cifre casuali (6 cifre)';

  @override
  String get advancedRenameEmbeddedCounter => 'CONTATORE INTEGRATO';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Contatore con zeri ($token)';
  }

  @override
  String get advancedRenameRegex => 'Regex';

  @override
  String get advancedRenameMatchCase => 'Distingui maiuscole/minuscole';

  @override
  String get advancedRenameAllOccurrences => 'Tutte le occorrenze';

  @override
  String get advancedRenameScopeFormatting => 'Ambito e formattazione';

  @override
  String get advancedRenameApplyChangesTo => 'Applica modifiche a';

  @override
  String get advancedRenameFilename => 'Nome file';

  @override
  String get advancedRenameExtension => 'Estensione';

  @override
  String get advancedRenameBoth => 'Entrambi';

  @override
  String get advancedRenameCaseTransformation =>
      'Trasformazione maiuscole/minuscole';

  @override
  String get advancedRenameNoChange => 'Nessuna modifica';

  @override
  String get advancedRenameTitleCase => 'Iniziali Maiuscole';

  @override
  String get advancedRenameCapitalize => 'Iniziale maiuscola';

  @override
  String get advancedRenameSequentialCounter => 'Contatore sequenziale';

  @override
  String get advancedRenameCounterDescription =>
      'Aggiungi numeri progressivi all\'inizio o alla fine';

  @override
  String get advancedRenameSuffix => 'Suffisso (fine)';

  @override
  String get advancedRenamePrefix => 'Prefisso (inizio)';

  @override
  String get advancedRenameStartAt => 'Inizia da';

  @override
  String get advancedRenameDigits => 'Cifre';

  @override
  String get advancedRenameDigitsHint => 'es. 2 (01)';

  @override
  String get advancedRenameSeparator => 'Separatore';

  @override
  String get advancedRenameSeparatorHint => '_ o -';

  @override
  String get advancedRenameLivePreview => 'Anteprima dal vivo';

  @override
  String get advancedRenameDeselect => 'Deseleziona';

  @override
  String get advancedRenameSelectAll => 'Seleziona tutto';

  @override
  String get advancedRenameNoFilesSelected => 'Nessun file selezionato';

  @override
  String get advancedRenameNameConflictDetected => 'Rilevato conflitto di nomi';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'Controlla la scheda Anteprima per correggere';

  @override
  String get advancedRenameReadyToRename => 'Pronto per rinominare';

  @override
  String get advancedRenameErrorsDetected => 'Errori rilevati';

  @override
  String advancedRenameApply(int count) {
    return 'Applica ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Conflitto di nome all\'interno del batch.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'In conflitto con un file non selezionato.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid pronti per rinominare (su $total totali)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid di $total pronti';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return 'Rinominati $succeeded elementi ($failed falliti).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return 'Rinominati con successo $count elementi.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'gennaio|febbraio|marzo|aprile|maggio|giugno|luglio|agosto|settembre|ottobre|novembre|dicembre';

  @override
  String get advancedRenameMonthsAbbr =>
      'gen|feb|mar|apr|mag|giu|lug|ago|set|ott|nov|dic';

  @override
  String get advancedRenameDaysFull =>
      'lunedì|martedì|mercoledì|giovedì|venerdì|sabato|domenica';

  @override
  String get advancedRenameDaysAbbr => 'lun|mar|mer|gio|ven|sab|dom';

  @override
  String get advancedRenameResolveConflicts =>
      'Risolvi i conflitti di nome prima di applicare';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed di $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'File chiave e PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Salvato insieme alla password di automazione e usato allo stesso modo per UNLOCK_VAULT, per vault VeraCrypt/LUKS che richiedono un file chiave o un PIM non predefinito.';

  @override
  String get automationSavePimButton => 'Salva PIM';

  @override
  String get automationCameraDescription =>
      'Consente all\'automazione di attivare TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING per questo vault. Disattivato per impostazione predefinita, anche con accesso completo: una foto non richiede alcun indicatore sullo schermo, quindi è un consenso separato.';

  @override
  String get automationOverlayPermissionTitle => 'Mostra sopra altre app';

  @override
  String get automationPimSavedMessage => 'PIM salvato';

  @override
  String get automationActionImportFolderLabel => 'Importa cartella';

  @override
  String get automationActionExportFolderLabel => 'Esporta cartella';

  @override
  String get automationActionTakePhotoLabel => 'Scatta foto';

  @override
  String get automationActionStartAudioRecordingLabel =>
      'Avvia registrazione audio';

  @override
  String get automationActionStopAudioRecordingLabel =>
      'Interrompi registrazione audio';

  @override
  String get filePropertiesSectionHeader => 'PROPRIETÀ FILE';

  @override
  String get fullPathLabel => 'Percorso completo';

  @override
  String get modifiedLabel => 'Modificato';

  @override
  String get vaultLabel => 'Vault';

  @override
  String get mediaDimensionsSectionHeader => 'MEDIA E DIMENSIONI';

  @override
  String get resolutionLabel => 'Risoluzione';

  @override
  String get aspectRatioLabel => 'Proporzioni';

  @override
  String get formatLabel => 'Formato';

  @override
  String get exifCameraDataSectionHeader => 'DATI EXIF E FOTOCAMERA';

  @override
  String get cameraLabel => 'Fotocamera';

  @override
  String get lensLabel => 'Obiettivo';

  @override
  String get dateTakenLabel => 'Data scatto';

  @override
  String get shutterSpeedLabel => 'Tempo di posa';

  @override
  String get apertureLabel => 'Apertura';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Lunghezza focale';

  @override
  String get flashLabel => 'Flash';

  @override
  String get softwareLabel => 'Software';

  @override
  String get gpsLocationLabel => 'Posizione GPS';

  @override
  String get integrityChecksumSectionHeader => 'INTEGRITÀ E CHECKSUM';

  @override
  String get computingHashMessage => 'Calcolo hash…';

  @override
  String get copyDiagnosticsButton => 'Copia diagnostica';

  @override
  String get hwAcceleratedBadge => 'ACCELERAZIONE HW';

  @override
  String get swDecoderBadge => 'DECODER SW';

  @override
  String get videoDecoderHardwareSection => 'DECODER VIDEO E HARDWARE';

  @override
  String get decoderNameLabel => 'Nome decoder';

  @override
  String get accelerationLabel => 'Accelerazione';

  @override
  String get hardwareGpuDirect => 'Hardware (GPU diretta)';

  @override
  String get softwareCpuFallback => 'Software (fallback CPU)';

  @override
  String get unknownValue => 'Sconosciuto';

  @override
  String get framerateLabel => 'Frame rate';

  @override
  String get variableOrUnknown => 'Variabile / Sconosciuto';

  @override
  String get videoCodecLabel => 'Codec video';

  @override
  String get autoDetected => 'Rilevato automaticamente';

  @override
  String get colorFormatLabel => 'Formato colore';

  @override
  String get initLatencyLabel => 'Latenza di inizializzazione';

  @override
  String get audioEngineSection => 'MOTORE AUDIO';

  @override
  String get audioDecoderLabel => 'Decoder audio';

  @override
  String get audioCodecLabel => 'Codec audio';

  @override
  String get pipelineHealthSection => 'PIPELINE E STATO';

  @override
  String get playbackStateLabel => 'Stato di riproduzione';

  @override
  String get decryptedBufferLabel => 'Buffer decifrato';

  @override
  String secondsCached(String seconds) {
    return '$seconds s memorizzati nella cache';
  }

  @override
  String get droppedFramesLabel => 'Frame scartati';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotogrammi',
      one: '1 fotogramma',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Archiviazione di origine';

  @override
  String directJniStreamSource(int volId) {
    return 'Flusso JNI C++ diretto (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'File';

  @override
  String get filesPermissionMessage =>
      'Consenti l\'accesso per sfogliare i file sul tuo dispositivo.';

  @override
  String get filesEmptyMessage => 'Questa cartella è vuota.';

  @override
  String get filesDeleteFailed => 'Impossibile eliminare';

  @override
  String get toolHeaderBackupTitle => 'Backup dell\'intestazione';

  @override
  String get toolHeaderBackupSubtitle =>
      'Esegui il backup o ripristina le intestazioni dei contenitori e le configurazioni dei vault';

  @override
  String get headerBackupModeExport => 'Salva un backup';

  @override
  String get headerBackupModeRestore => 'Ripristina un backup';

  @override
  String get headerBackupPickExportTarget =>
      'Scegli di cosa eseguire il backup.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Scegli su cosa ripristinare il backup.';

  @override
  String get headerBackupTargetContainerSubtitle => 'VeraCrypt, LUKS1 o LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS o Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'L\'header di un contenitore contiene il suo materiale di chiavi. Se va perso (settori danneggiati, scrittura non riuscita), i dati sono irrecuperabili anche se integri. I vault a cartella lo conservano in un piccolo file di configurazione nella radice. Conserva il backup separato dal contenitore.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'Il ripristino sovrascrive l\'header (o il file di configurazione) della destinazione con il backup. Il backup viene prima verificato per questo formato, ma controlla di aver scelto la destinazione giusta.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'Questo contenitore non è integro ($diagnosis); il backup avrà lo stesso problema. Esegui prima “Controlla e ripara”, oppure fai comunque il backup se è la tua unica possibilità.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Esegui backup comunque';

  @override
  String get headerBackupExportHeader => 'Esporta intestazione';

  @override
  String get headerBackupSavedBanner =>
      'Backup salvato. Conservalo separato dal contenitore.';

  @override
  String get headerBackupSaveBackupFile => 'Salva file di backup';

  @override
  String get headerBackupPickBackupFile => 'Scegli file di backup';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'Questo backup è per un vault a cartella, ma la destinazione è un file contenitore.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'Questo backup è per un file contenitore, ma la destinazione è un vault a cartella.';

  @override
  String get headerBackupRestoredSuccess => 'Intestazione ripristinata.';

  @override
  String get headerBackupRestore => 'Ripristina';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'backup eseguito il $date';
  }

  @override
  String get headerBackupLogIdle =>
      'L\'output del registro della console rimane inattivo...';

  @override
  String get compositeCreateScreenTitle => 'Crea contenitore composito';

  @override
  String get compositeProcessingStatus => 'Elaborazione in corso…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'File portatori ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Aggiungi file portatori';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Seleziona immagini, video, audio o documenti';

  @override
  String get compositeBrowseButtonLabel => 'Sfoglia';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • Allocabile: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Analisi in corso…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Capacità utile totale';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Distribuita su $count file (allineata a settori da 512 B)';
  }

  @override
  String get compositePimFieldLabel =>
      'PIM (Moltiplicatore di iterazioni personale)';

  @override
  String get compositeRememberContainerTitle => 'Ricorda questo contenitore';

  @override
  String get compositeRememberContainerSubtitle =>
      'Fissalo nella dashboard per non dover riselezionare questi file. I file collegati vengono salvati cifrati su questo dispositivo.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Crittografia e file system';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Algoritmo di crittografia';

  @override
  String get compositeHashAlgorithmLabel => 'Algoritmo hash (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Tipo di file system';

  @override
  String get compositeQuickFormatTitle => 'Formattazione rapida';

  @override
  String get compositeQuickFormatSubtitle =>
      'Salta il riempimento con zeri dello spazio allocato nei file portatori';

  @override
  String get compositeCreateContainerButton => 'Crea contenitore';

  @override
  String get compositeCreateSuccessMessage =>
      'Contenitore composito creato con successo!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Contenitore composito ($count file)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'Hai già un contenitore composito? Sblocca e monta';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Composito ($count portatori)';
  }

  @override
  String get compositeBadgeSingleCarrier =>
      'Portatore composito (1 selezionato)';

  @override
  String get compositeBadgeDefault => 'Contenitore composito';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Rilevato carrier composito. Per sbloccare servono tutti i file carrier.';

  @override
  String get compositeCarriersMissingTitle =>
      'File portatori compositi mancanti';

  @override
  String get compositeCarriersMissingExplanation =>
      'Uno o più file carrier sono stati spostati o non sono accessibili.';

  @override
  String get compositeRelocateCarriersButton => 'Ricollega file portatori';

  @override
  String get generateStrongPasswordTooltip => 'Genera password complessa';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB (predefinito)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'I parametri del volume nascosto si impostano nel passaggio successivo.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'Un volume nascosto risiede nello spazio libero del volume esterno. La sua password e i suoi file chiave DEVONO essere diversi da quelli del volume esterno.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Credenziali del volume nascosto';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Dimensione e formato del volume nascosto';

  @override
  String get shareSheetIntegrationTitle => 'Integrazione menu Condividi';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Consente ad altre app di condividere file in un vault tramite il menu Condividi di Android.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'Impossibile aggiornare l\'integrazione del menu Condividi.';

  @override
  String get autoLockOnShareImportTitle =>
      'Blocco automatico dopo importazione';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Blocca di nuovo un vault sbloccato solo per importare un file condiviso';

  @override
  String get shareImportExpiredMessage =>
      'Nulla da importare: la richiesta di condivisione è scaduta.';

  @override
  String get sharedFileDefaultDisplayName => 'File condiviso';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importazione di $count file in $destination',
      one: 'Importazione di 1 file in $destination',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file salvati in $destination',
      one: '1 file salvato in $destination',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage =>
      'Impossibile salvare il file condiviso.';

  @override
  String get saveToVaultTitle => 'Salva nella cassaforte';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'Nessuna cassaforte presente. Aggiungine prima una dalla dashboard.';

  @override
  String get vaultStatusUnlocked => 'Sbloccata';

  @override
  String get vaultStatusLocked => 'Bloccata';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Furtività e capacità';

  @override
  String get compositeCarrierGrowthSliderTitle => 'Crescita dei file vettore';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent% per file';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ultra invisibile (~5%): I file aumentano appena. Del tutto indistinguibile dalle normali variazioni del sensore della fotocamera.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Consigliato (~10%): Bilancia la furtività con una buona capacità utilizzabile della cassaforte.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'Capacità elevata (~20%+): Massimizza lo spazio della cassaforte, ma i file vettore aumentano notevolmente.';

  @override
  String get emergencyPanicTitle => 'Panico di emergenza e coercizione';

  @override
  String get emergencyPanicSubtitle =>
      'Trigger di panico, riquadro Impostazioni rapide, PanicKit e sblocco sotto coercizione';

  @override
  String get sectionPanicTiers => 'Livello di eliminazione panico';

  @override
  String get panicTierSessionLabel => 'Livello 1: Eliminazione sessione';

  @override
  String get panicTierSessionSubtitle =>
      'Smonta i vault, azzera la memoria, elimina le password memorizzate';

  @override
  String get panicTierCredentialLabel => 'Livello 2: Eliminazione credenziali';

  @override
  String get panicTierCredentialSubtitle =>
      'Cancella l\'elenco dei vault, reimposta blocco principale e impostazioni, svuota il Keystore';

  @override
  String get panicTierNuclearLabel =>
      'Livello 3: Cancellazione totale (nucleare)';

  @override
  String get panicTierNuclearSubtitle =>
      'Riempie di zeri e distrugge tutta l\'archiviazione dell\'app, poi richiede la disinstallazione';

  @override
  String get panicQuickTileTitle => 'Riquadro Impostazioni rapide';

  @override
  String get panicQuickTileSubtitle =>
      'Attiva il riquadro rapido di sistema per avviare immediatamente il livello di panico configurato';

  @override
  String get triggerPanicNowTitle => 'Attiva panico adesso';

  @override
  String get triggerPanicNowSubtitle =>
      'Esegue immediatamente il livello di eliminazione panico configurato';

  @override
  String get triggerPanicConfirmTitle => 'Attivare il panico di emergenza?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Esegue $tier subito. I contenitori aperti e le credenziali vengono eliminati in base a questo livello.';
  }

  @override
  String get triggerPanicButton => 'Attiva panico';

  @override
  String get sectionPanicBootTrigger => 'Cancella al riavvio';

  @override
  String get panicBootTriggerLevelLabel => 'Livello da eseguire al riavvio';

  @override
  String get panicBootTriggerArmTitle => 'Arma per il prossimo avvio';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Attivo — $tier viene eseguito al prossimo avvio, poi si disarma';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Disattivo — il riavvio del dispositivo avverrà normalmente';

  @override
  String get panicBootTriggerConfirmTitle =>
      'Armare la cancellazione al riavvio?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'Al prossimo avvio — compreso un normale riavvio o un aggiornamento automatico — $tier viene eseguito automaticamente prima che apri l\'app. Scatta una sola volta, poi si disarma.';
  }

  @override
  String get panicBootTriggerArmButton => 'Arma';

  @override
  String get panicBootTriggerArmedSuccessMessage => 'Trigger di avvio armato';

  @override
  String get panicBootTriggerDisarmedSuccessMessage =>
      'Trigger di avvio disarmato';

  @override
  String get sectionPanicKit => 'Ricevitore PanicKit';

  @override
  String get panicKitEnableSubtitle =>
      'Consenti alle app di panico associate (es. Ripple, Wasted) di attivare il panico';

  @override
  String get panicKitEnforcePairingTitle => 'Imponi abbinamento app';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Verifica l\'identità del pacchetto e il digest SHA-256 del certificato a ogni attivazione';

  @override
  String get panicKitPairedAppLabel => 'App di attivazione abbinata';

  @override
  String get panicKitNoAppPaired => 'Nessuna app di attivazione abbinata';

  @override
  String get panicKitUnpairButton => 'Disabbona';

  @override
  String get panicKitUnpairSuccess => 'Attivatore PanicKit disabbinato';

  @override
  String get sectionDuressUnlock => 'Coercizione sblocco principale';

  @override
  String get duressPasswordTitle => 'Password di coercizione';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Attiva — inserire questa password nella schermata di blocco avvia l\'azione di coercizione';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Inserisci una password distinta nella schermata di blocco per attivare azioni di emergenza';

  @override
  String get removeDuressPasswordButton => 'Rimuovi password di coercizione';

  @override
  String get duressPasswordSetSuccess => 'Password di coercizione configurata';

  @override
  String get duressPasswordRemovedSuccess => 'Password di coercizione rimossa';

  @override
  String get duressPinConfiguredTitle => 'PIN di coercizione';

  @override
  String get duressPinConfiguredSubtitle =>
      'Attivo — inserire questo PIN sul tastierino avvia l\'azione di coercizione';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Inserisci un PIN distinto sul tastierino per attivare azioni di emergenza';

  @override
  String get removeDuressPinButton => 'Rimuovi PIN di coercizione';

  @override
  String get duressPinSetSuccess => 'PIN di coercizione configurato';

  @override
  String get duressPinRemovedSuccess => 'PIN di coercizione rimosso';

  @override
  String get duressPatternTitle => 'Sequenza di coercizione';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Attiva — tracciare questa sequenza avvia l\'azione di coercizione';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Traccia una sequenza distinta nella schermata di blocco per attivare azioni di emergenza';

  @override
  String get removeDuressPatternButton => 'Rimuovi sequenza di coercizione';

  @override
  String get duressPatternSetSuccess => 'Sequenza di coercizione configurata';

  @override
  String get duressPatternRemovedSuccess => 'Sequenza di coercizione rimossa';

  @override
  String get duressMatchesMasterPasswordError =>
      'La password di coercizione non può coincidere con la master password';

  @override
  String get duressMatchesMasterPinError =>
      'Non può coincidere con il PIN principale';

  @override
  String get duressMatchesMasterPatternError =>
      'Non può coincidere con la sequenza principale';

  @override
  String get masterMatchesDuressPasswordError =>
      'La master password non può coincidere con la password di coercizione';

  @override
  String get masterMatchesDuressPinError =>
      'Non può coincidere con il PIN di coercizione';

  @override
  String get masterMatchesDuressPatternError =>
      'Non può coincidere con la sequenza di coercizione';

  @override
  String get toolCompositeContainerTitle => 'Contenitore composito';

  @override
  String get toolCompositeContainerSubtitle =>
      'Incorpora e monta una cassaforte crittografata su più file multimediali';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'La modifica della password non è supportata per i contenitori compositi';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'Nessun file vettore trovato per il contenitore composito';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Credenziali errate o mancata corrispondenza del set di file vettori';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Credenziali errate o contenitore non valido';

  @override
  String get repairTargetFolderVaultOption => 'Cassaforte di cartelle';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS o Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'Nessun problema trovato: contenuto di tutti i file verificato.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'Nessun problema strutturale. Esegui una scansione approfondita con la password per verificare anche il contenuto dei file.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemi trovati',
      one: '1 problema trovato',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (solo struttura: esegui una scansione approfondita per il controllo completo)';

  @override
  String get repairDeepScanWithPasswordButton =>
      'Scansione approfondita con password';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Riepilogo riparazione: $fixed corretti, $recovered recuperati in /LOST+FOUND, $removed rimossi.';
  }

  @override
  String get repairAndRecoverVaultButton => 'Ripara e recupera cassaforte';

  @override
  String get repairScanAgainButton => 'Scansiona di nuovo';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Purga di emergenza completata ($count bloccati).';
  }

  @override
  String get usbPermissionRequiredError => 'Autorizzazione USB richiesta';

  @override
  String get logcatScrollToBottomTooltip => 'Scorri fino in fondo';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe',
      one: '1 riga',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'Lo spazio allocabile è troppo piccolo (richiesto minimo 300 KB)';

  @override
  String get compositeInitializingStatusMessage =>
      'Inizializzazione del volume composito VeraCrypt…';

  @override
  String get compositeCreationFailedError =>
      'Creazione del contenitore composito non riuscita';

  @override
  String get compositeSelectCarriersFirstError =>
      'Seleziona prima i file vettori';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Password o file chiave richiesti';

  @override
  String get compositeMountingStatusMessage =>
      'Montaggio del volume composito…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Autenticazione non riuscita o set di file vettori non corrispondente';

  @override
  String get layoutModeColumnedList => 'Elenco a colonne';

  @override
  String get longFileNameDisplayLabel => 'Nomi di file lunghi';

  @override
  String get longFileNameEllipsizeStartLabel => 'Puntini all\'inizio';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Accorcia l\'inizio dei nomi lunghi; la fine e l\'estensione restano visibili.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'Puntini al centro';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Accorcia il centro dei nomi lunghi; l\'inizio e l\'estensione restano visibili.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Puntini alla fine';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Accorcia la fine dei nomi lunghi; l\'inizio resta visibile.';

  @override
  String get longFileNameMarqueeLabel => 'Scorrimento continuo';

  @override
  String get longFileNameMarqueeDesc =>
      'Scorre avanti e indietro il nome completo.';

  @override
  String get showItemActionsMenuLabel => 'Mostra menu a 3 punti sugli elementi';

  @override
  String get showItemActionsMenuDesc =>
      'Mostra un menu a 3 puntini su file e cartelle nelle viste elenco, griglia e masonry';

  @override
  String get gridAspectRatioLabel => 'Proporzioni griglia';

  @override
  String get gridAspectSquareLabel => '1:1 (Quadrato)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (Orizzontale)';

  @override
  String get gridAspectPortraitLabel => '9:16 (Verticale)';

  @override
  String get autoHideAppBarLabel => 'Nascondi barra superiore allo scorrimento';

  @override
  String get autoHideAppBarDesc =>
      'Nascondi la barra superiore quando scorri verso il basso';

  @override
  String get autoHideToolbarLabel =>
      'Nascondi automaticamente la barra degli strumenti allo scorrimento';

  @override
  String get autoHideToolbarDesc =>
      'Nascondi la barra degli strumenti inferiore quando scorri verso il basso';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'Nascondi automaticamente la barra del percorso allo scorrimento';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Nascondi la barra del percorso quando scorri verso il basso';

  @override
  String get useFabForToolbarLabel => 'Usa pulsante fluttuante per la barra';

  @override
  String get useFabForToolbarDesc =>
      'Sostituisci la barra inferiore con un pulsante flottante';

  @override
  String get bottomSelectionBarLabel => 'Mostra barra di selezione in basso';

  @override
  String get bottomSelectionBarDesc =>
      'Mostra la barra degli strumenti di selezione in basso anziché in alto';

  @override
  String get clipboardFabTapToPaste =>
      'Tocca per incollare, tieni premuto per i dettagli';

  @override
  String get storageLocationsTitle => 'Posizioni di archiviazione';

  @override
  String get addStorageLocationTitle => 'Aggiungi posizione di archiviazione';

  @override
  String get renameStorageLocationTitle => 'Rinomina posizione';

  @override
  String get removeStorageLocationTitle => 'Rimuovi posizione';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'Rimuovere \"$name\" dalle posizioni di archiviazione? I suoi file non vengono eliminati.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'Questa è l\'archiviazione dei vault dell\'app stessa e non può essere aggiunta come posizione esterna. Aprila dall\'elenco dei vault.';

  @override
  String get internalStorageSubtitle => 'Memoria interna';

  @override
  String get mediaViewerActionPlayPause => 'Riproduci / Pausa';

  @override
  String get mediaViewerActionPlaybackMode => 'Modalità di riproduzione';

  @override
  String get mediaViewerActionBookmark => 'Segnalibro';

  @override
  String get mediaViewerActionDiagnostics => 'Diagnostica';

  @override
  String get mediaViewerCustomizeControls => 'Personalizza i controlli...';

  @override
  String get mediaPlayerControlsTitle => 'Controlli lettore multimediale';

  @override
  String get resumePlaybackTitle => 'Riprendi riproduzione';

  @override
  String get resumePlaybackAskEveryTime => 'Chiedi ogni volta';

  @override
  String get resumePlaybackNever => 'Mai';

  @override
  String get resumePlaybackAlways => 'Sempre';

  @override
  String get resumePlaybackPromptTitle => 'Riprendere la riproduzione?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'Continuare da $position?';
  }

  @override
  String get resumePlaybackStartOver => 'Ricomincia da capo';

  @override
  String get resumePlaybackResume => 'Riprendi';

  @override
  String get pictureInPictureTitle => 'Picture-in-picture automatico';

  @override
  String get pictureInPictureAction => 'Picture-in-picture';

  @override
  String get mediaViewerActionLockControls => 'Blocca i controlli';

  @override
  String get mediaViewerHoldToUnlock => 'Tieni premuto per sbloccare';

  @override
  String get keepAudioPlayingTitle => 'Continua l’audio dopo la chiusura';

  @override
  String get mediaControlsResetSuccess =>
      'Controlli multimediali ripristinati ai valori predefiniti';

  @override
  String get playbackAndDisplayHeader => 'Riproduzione e visualizzazione';

  @override
  String get showProgressBarTitle => 'Mostra barra di avanzamento (scrubber)';

  @override
  String get scrubPreviewStyleTitle =>
      'Stile dell’anteprima durante il trascinamento';

  @override
  String get scrubPreviewMiniBoxLabel => 'Riquadro piccolo';

  @override
  String get scrubPreviewMiniBoxDesc =>
      'Piccola miniatura sopra la barra di avanzamento';

  @override
  String get scrubPreviewFullscreenLabel => 'Schermo intero';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Un fotogramma grande riempie lo schermo mentre trascini la barra di avanzamento';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Mostra controlli di riproduzione sulle foto';

  @override
  String get statusBadgeTitle => 'Badge di stato';

  @override
  String get statusBadgeSubtitle =>
      'Mostra il conto alla rovescia della presentazione mentre è in riproduzione';

  @override
  String get topBarActionsHeader => 'Azioni barra superiore';

  @override
  String get topBarActionsEmptyHint =>
      'Trascina qui le azioni per fissarle nella barra superiore';

  @override
  String get bottomDockActionsHeader => 'Azioni barra inferiore (Dock)';

  @override
  String get bottomDockActionsEmptyHint =>
      'Trascina qui le azioni per fissarle nella barra inferiore';

  @override
  String get moreMenuActionsHeader => 'Azioni menu Altro (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'Trascina qui le azioni per il menu a discesa della barra superiore';

  @override
  String get advancedSettingsActionsHeader =>
      'Azioni impostazioni avanzate (Overflow)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Trascina qui le azioni per il pannello delle impostazioni avanzate';

  @override
  String get moveToAdvancedSettingsTooltip => 'Sposta in Impostazioni avanzate';

  @override
  String get vaultsSectionTitle => 'Cassaforti';

  @override
  String get lockVaultTooltip => 'Blocca cassaforte';

  @override
  String get lockAllVaultsTitle => 'Blocca tutto';

  @override
  String get contentsLabel => 'Contenuto';

  @override
  String get totalSizeLabel => 'Dimensione totale';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
      zero: 'Vuota',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Calcolo in corso…';

  @override
  String get videoGesturesHeader => 'Gesti video e zoom';

  @override
  String get swipeToSeekTitle => 'Scorri per cercare';

  @override
  String get swipeToDismissTitle => 'Scorri per chiudere';

  @override
  String get edgeSwipeBrightnessTitle => 'Gesto scorrimento luminosità';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Scorri vicino al bordo sinistro per regolare la luminosità dello schermo';

  @override
  String get edgeSwipeVolumeTitle => 'Gesto scorrimento volume';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Scorri vicino al bordo destro per regolare il volume';

  @override
  String get edgeSwipeHudTitle => 'Mostra indicatore gesti';

  @override
  String get edgeSwipeWidthTitle => 'Larghezza zona bordo';

  @override
  String get pinchZoomOutTitle => 'Consenti riduzione zoom';

  @override
  String get minZoomTitle => 'Livello minimo di zoom';

  @override
  String get holdSpeedMultiplierTitle =>
      'Velocità avanzamento rapido alla pressione';

  @override
  String get defaultAspectRatioTitle => 'Proporzioni predefinite';

  @override
  String get aspectRatioModeLabel => 'Proporzioni';

  @override
  String get aspectRatioBestFit => 'Adatta al meglio';

  @override
  String get aspectRatioFill => 'Riempi';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'Centro';

  @override
  String get autoSyncMenuAction => 'Sincronizzazione automatica…';

  @override
  String get autoSyncSheetTitle => 'Sincronizzazione automatica';

  @override
  String get autoSyncSheetIntro =>
      'Mantiene sincronizzate questa cartella e un\'altra. Se un file è cambiato su entrambi i lati, vengono mantenute entrambe le versioni, salvo diversa scelta.';

  @override
  String get autoSyncTargetSection => 'Sincronizza con';

  @override
  String get autoSyncChooseFolder => 'Scegli una cartella';

  @override
  String get autoSyncTargetNotSetHere =>
      'Questa regola è stata creata su un altro dispositivo. Scegli la cartella da usare qui.';

  @override
  String get autoSyncPickerSideLabel => 'Destinazione di sincronizzazione';

  @override
  String get autoSyncDirectionSection => 'Direzione';

  @override
  String get autoSyncDirectionTwoWay => 'In entrambe le direzioni';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'Le modifiche su un lato vengono copiate sull\'altro.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Da vault a cartella';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Backup: la cartella segue il vault. Le modifiche nella cartella non vengono copiate indietro.';

  @override
  String get autoSyncDirectionTargetToVault => 'Da cartella a vault';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Importazione: il vault segue la cartella. Le modifiche nel vault non vengono copiate indietro.';

  @override
  String get autoSyncConflictSection =>
      'Se entrambi i lati hanno modificato un file';

  @override
  String get autoSyncConflictKeepBoth => 'Conserva entrambe le versioni';

  @override
  String get autoSyncConflictKeepBothHint =>
      'L\'altra versione viene conservata come copia rinominata su entrambi i lati.';

  @override
  String get autoSyncConflictKeepNewer => 'Conserva la più recente';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Le conserva entrambe se non riesce a capire quale sia più recente.';

  @override
  String get autoSyncConflictVaultWins => 'Vince la versione del vault';

  @override
  String get autoSyncConflictVaultWinsHint =>
      'La versione della cartella viene sostituita.';

  @override
  String get autoSyncConflictTargetWins => 'Vince la versione della cartella';

  @override
  String get autoSyncConflictTargetWinsHint =>
      'La versione del vault viene sostituita.';

  @override
  String get autoSyncOptionsSection => 'Opzioni';

  @override
  String get autoSyncOnUnlockTitle => 'Sincronizza allo sblocco del vault';

  @override
  String get autoSyncLiveTitle => 'Mantieni sincronizzato mentre è sbloccato';

  @override
  String get autoSyncLiveSubtitle =>
      'Controlla periodicamente le modifiche mentre il vault è aperto. Non tutte le modifiche vengono rilevate subito.';

  @override
  String get autoSyncDeleteTitle => 'Copia anche le eliminazioni';

  @override
  String get autoSyncDeleteSubtitle =>
      'Eliminare un file da un lato lo elimina anche dall\'altro. Le eliminazioni vengono sospese se una cartella appare inaspettatamente vuota.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Elimina i file sorgente dopo l’importazione';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Solo da cartella a vault. Un file sorgente viene eliminato dopo che la copia nel vault è confermata e il suo SHA-256 coincide.';

  @override
  String get autoSyncIgnoreLabel =>
      'Ignora file e cartelle che corrispondono a';

  @override
  String get autoSyncIgnoreHelper =>
      'Un modello per riga: *.tmp corrisponde ai nomi ovunque; node_modules salta quella cartella ovunque; Projects/old salta quel percorso dalla radice di sincronizzazione.';

  @override
  String get autoSyncNeverSynced => 'Non ancora sincronizzato';

  @override
  String autoSyncLastSynced(String time) {
    return 'Ultima sincronizzazione: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied copiati · $deleted eliminati · $kept conflitti conservati';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'File che non è stato possibile sincronizzare: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Eliminazioni sospese: una cartella sembrava inaspettatamente vuota o sarebbero stati eliminati troppi file.';

  @override
  String get autoSyncReportIncomplete =>
      'Non è stato possibile leggere una parte di una cartella, quindi quei file sono stati lasciati invariati.';

  @override
  String get autoSyncSyncNow => 'Sincronizza ora';

  @override
  String get autoSyncRemove => 'Rimuovi la sincronizzazione automatica';

  @override
  String get autoSyncRemoveTitle => 'Rimuovere la sincronizzazione automatica?';

  @override
  String get autoSyncRemoveMessage =>
      'La sincronizzazione di questa cartella si interrompe. I file in entrambe le cartelle restano invariati.';

  @override
  String get autoSyncSaved => 'Sincronizzazione automatica salvata';

  @override
  String get autoSyncStarted => 'Sincronizzazione avviata';

  @override
  String get autoSyncRemoved => 'Sincronizzazione automatica rimossa';

  @override
  String get autoSyncSaveFailed =>
      'Impossibile salvare le impostazioni di sincronizzazione automatica';

  @override
  String get autoSyncUnavailable =>
      'La sincronizzazione non è al momento disponibile per questo vault.';

  @override
  String get autoSyncProblemNoTarget =>
      'Scegli una cartella con cui sincronizzare.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'La cartella di sincronizzazione non può essere dentro questa cartella né contenerla.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'Questa cartella, o una che la contiene o si trova al suo interno, ha già la sincronizzazione automatica.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'Questa cartella contiene i dati cifrati di un vault. Sblocca quel vault e sceglilo dall\'elenco dei vault.';

  @override
  String get autoSyncReadOnlyNotice =>
      'Questo vault è di sola lettura, quindi non è possibile salvare la sincronizzazione automatica.';

  @override
  String get autoSyncConfigUnreadable =>
      'Impossibile leggere le impostazioni di sincronizzazione automatica di questo vault.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Sincronizzazione con $target · $done di $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Alcune cartelle non si sono sincronizzate del tutto. Vedi le impostazioni di sincronizzazione automatica della cartella per i dettagli.';

  @override
  String autoSyncAttentionOne(String folder) {
    return 'Sincronizzazione incompleta: $folder';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Cartelle non sincronizzate del tutto: $count';
  }

  @override
  String get autoSyncReviewAction => 'Controlla';

  @override
  String get autoSyncNotificationTitle => 'Sincronizzazione delle cartelle';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done di $total file';
  }

  @override
  String get quickCaptureSettingsTitle => 'Cattura rapida';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Riquadro Impostazioni rapide e collegamento nella schermata Home per catturare direttamente in un vault';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Apre la fotocamera direttamente dalle Impostazioni rapide, senza chiedere PIN o schema. Devi comunque scegliere e sbloccare un vault prima di salvare.';

  @override
  String get quickCaptureAddShortcutTitle => 'Aggiungi alla schermata Home';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Blocca un\'icona di Cattura rapida nella schermata Home, se il launcher lo supporta';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Richiesto: controlla la schermata Home';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Il tuo launcher non supporta il blocco dei collegamenti';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name salvato in $destination';
  }

  @override
  String get appLockBehaviorTitle => 'Comportamento blocco app';

  @override
  String get lockAppOnScreenOffTitle =>
      'Blocca l\'app allo spegnimento dello schermo';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Mostra la schermata di blocco non appena lo schermo si spegne';

  @override
  String get settingsHubStorageSubtitle =>
      'Accesso all\'archiviazione, servizio in background e menu condividi';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Apertura automatica, miniature e associazioni file';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Backup impostazioni, log di debug e logcat';

  @override
  String get toolPasswordInterchangeTitle => 'Importa / esporta password';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Sposta accessi, carte e note da o verso KeePass, Bitwarden e altri gestori di password';

  @override
  String get toolsSectionPasswordManager => 'Gestore password';

  @override
  String get passwordInterchangeExportTab => 'Esporta';

  @override
  String get passwordInterchangeImportTab => 'Importa';

  @override
  String get passwordInterchangeSourceHeader => 'Da';

  @override
  String get passwordInterchangeChooseFolder =>
      'Scegli una cartella della cassaforte';

  @override
  String get passwordInterchangeIncludeSubfolders => 'Includi sottocartelle';

  @override
  String get passwordInterchangeFormatLabel => 'Formato file';

  @override
  String get passwordInterchangeConfirmPassword => 'Conferma password';

  @override
  String get passwordInterchangePasswordsDontMatch =>
      'Le password non coincidono';

  @override
  String get passwordInterchangeRunExport => 'Esporta';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi pronti per l\'esportazione',
      one: '1 elemento pronto per l\'esportazione',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Salva sul dispositivo…';

  @override
  String get passwordInterchangeSaved => 'Salvato.';

  @override
  String get passwordInterchangeFileHeader => 'File';

  @override
  String get passwordInterchangeChooseFile => 'Scegli un file…';

  @override
  String get passwordInterchangeReadFile => 'Leggi file';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trovati $count elementi',
      one: 'Trovato 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Seleziona tutto';

  @override
  String get passwordInterchangeSelectNone => 'Deseleziona tutto';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile leggere $count righe',
      one: 'Impossibile leggere 1 riga',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Salva in';

  @override
  String get passwordInterchangeMirrorFolders => 'Ricrea cartelle';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count elementi',
      one: 'Importa 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importati $count elementi',
      one: 'Importato 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi sono stati ignorati',
      one: '1 elemento è stato ignorato',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Blocco per inattività: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Si blocca dopo $duration di inattività (si azzera usando l\'app)';
  }

  @override
  String get badgeExperimental => 'Sperimentale';

  @override
  String get createCompositeHintPrompt =>
      'Nascondere una cassaforte allegando le sue parti ad altri file?';

  @override
  String get createCompositeHintAction => 'Apri procedura guidata composita';

  @override
  String get plainDiskImageNotice =>
      'Immagine disco non cifrata — non serve alcuna password per montarla.';

  @override
  String storageLocationUnavailable(String name) {
    return 'La posizione di archiviazione \"$name\" non è disponibile o è disconnessa.';
  }

  @override
  String get fieldIssuer => 'Emittente';

  @override
  String get fieldAuthenticatorAccount => 'Account';

  @override
  String get fieldSecretKey => 'Chiave segreta';

  @override
  String get fieldTotpAlgorithm => 'Algoritmo (predefinito: SHA1)';

  @override
  String get fieldTotpDigits => 'Cifre (predefinito: 6)';

  @override
  String get fieldTotpPeriod =>
      'Intervallo di aggiornamento, secondi (predefinito: 30)';

  @override
  String get authenticatorScreenTitle => 'Autenticatore';

  @override
  String get authenticatorEmptyStateTitle =>
      'Nessun codice autenticatore presente';

  @override
  String get authenticatorEmptyStateMessage =>
      'Aggiungi un segreto TOTP a un elemento password, o crea un elemento Autenticatore, in un vault sbloccato per vedere qui i codici in tempo reale.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Sblocca una cassaforte per vedere qui i suoi elementi e codici.';

  @override
  String get authenticatorCodeLabel => 'Codice';

  @override
  String get authenticatorInvalidSecretError => 'Segreto non valido';

  @override
  String get authenticatorAddButtonTooltip => 'Aggiungi autenticatore';

  @override
  String get authenticatorChooseVaultTitle => 'Scegli una cassaforte';

  @override
  String get authenticatorOpenItemTooltip => 'Apri elemento';

  @override
  String get authenticatorNextCodeLabel => 'Codice successivo';

  @override
  String get authenticatorNextCodePrefix => 'Succ.';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Copia codice successivo';

  @override
  String get authenticatorSettingsTitle => 'Impostazioni elementi sicuri';

  @override
  String get authenticatorEnableTitle => 'Attiva elementi sicuri';

  @override
  String get authenticatorEnableSubtitle =>
      'Cerca elementi sicuri e codici 2FA nelle casseforti aperte';

  @override
  String get authenticatorShowCodesTitle => 'Mostra codici di verifica';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Mostra le cifre invece di mascherarle per motivi di privacy';

  @override
  String get authenticatorSearchPlacementLabel => 'Posizione barra di ricerca';

  @override
  String get authenticatorPlacementBottom => 'In basso';

  @override
  String get authenticatorPlacementTop => 'In alto';

  @override
  String get authenticatorInterchangeSection => 'Importa ed esporta';

  @override
  String get scanQrCodeTooltip => 'Scansiona codice QR';

  @override
  String get qrScannerTitle => 'Scansiona codice QR';

  @override
  String get qrScannerHint => 'Allinea il codice QR nella cornice';

  @override
  String get qrCodeScannedSuccess => 'Codice QR scansionato con successo';

  @override
  String get invalidQrCodeError => 'Codice QR 2FA non valido';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Si blocca non appena lo schermo si spegne o l\'app passa in background';

  @override
  String get autoLockIndicatorLocksImmediately => 'Blocco immediato';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => 'Lascia come trovato';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Blocca solo se il vault era bloccato prima del salvataggio';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Blocca sempre';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Blocca il vault immediatamente dopo il salvataggio';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Mantieni sbloccato';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Lascia il vault sbloccato e segui i timer di blocco automatico';

  @override
  String get textEditorThemeMenuItem => 'Aspetto dell\'editor…';

  @override
  String get textEditorThemeSheetTitle => 'Aspetto dell\'editor';

  @override
  String get textEditorBackgroundSectionTitle => 'Sfondo';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Tema della sintassi';

  @override
  String get textEditorBackgroundMatchTheme => 'Come il tema';

  @override
  String get textEditorBackgroundAmoledBlack => 'Nero AMOLED';

  @override
  String get textEditorBackgroundDarkSlate => 'Ardesia scuro';

  @override
  String get textEditorBackgroundClassicLight => 'Chiaro classico';

  @override
  String get textEditorBackgroundSepia => 'Seppia';

  @override
  String get textEditorSyntaxThemeAuto => 'Automatico';

  @override
  String get textEditorSyntaxThemeOneDark => 'One Dark';

  @override
  String get textEditorSyntaxThemeDracula => 'Dracula';

  @override
  String get textEditorSyntaxThemeGithubLight => 'GitHub Light';

  @override
  String get textEditorSyntaxThemeMonokai => 'Monokai';

  @override
  String get textEditorSyntaxThemeNord => 'Nord';

  @override
  String get textEditorRelativeLineNumbersLabel => 'Numeri di riga relativi';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Mostra la distanza di ciascuna riga dal cursore anziché il numero assoluto';

  @override
  String get textEditorAutoSaveLabel => 'Salvataggio automatico';

  @override
  String get textEditorShowLineNumbersLabel => 'Mostra numeri di riga';

  @override
  String get textEditorShowAccessoryBarLabel =>
      'Mostra barra scorciatoie tastiera';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Dimensione carattere: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel =>
      'Personalizza simboli scorciatoie';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Modifica e riordina i simboli mostrati';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Personalizza simboli';

  @override
  String get textEditorCustomizeKeyBarHint => 'Simboli separati da spazio';

  @override
  String get textEditorSaveAsMenuItem => 'Salva con nome…';

  @override
  String get textEditorSaveAsDialogTitle => 'Salva con nome';

  @override
  String get textEditorSaveAsButton => 'Salva con nome';

  @override
  String get textEditorFileAlreadyExistsError =>
      'Un file con questo nome esiste già qui';

  @override
  String get textEditorProjectFilesTitle => 'File di progetto';

  @override
  String get textEditorResetToDefault => 'Ripristina predefiniti';

  @override
  String get textEditorLivePreviewTitle => 'Anteprima dal vivo';

  @override
  String get textEditorReadOnly => 'Sola lettura';

  @override
  String get selectImageTitle => 'Seleziona immagine';

  @override
  String get noImagesFoundMessage =>
      'Nessuna immagine trovata in questa cartella.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Mostra barra dei simboli';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Mostra scorciatoie per caratteri e punteggiatura';

  @override
  String get textEditorShowActionsBarLabel => 'Mostra barra delle azioni';

  @override
  String get textEditorCustomizeActionsLabel =>
      'Personalizza pulsanti di azione';

  @override
  String get textEditorCustomizeActionsTitle => 'Personalizza azioni';

  @override
  String get actionRedo => 'Ripeti';

  @override
  String get actionCursorLeft => 'Cursore a sinistra';

  @override
  String get actionCursorRight => 'Cursore a destra';

  @override
  String get actionSelectWord => 'Seleziona parola';

  @override
  String get actionCut => 'Taglia';

  @override
  String get actionFind => 'Trova e sostituisci';

  @override
  String get actionWordWrap => 'A capo automatico';

  @override
  String get actionGoToLine => 'Vai alla riga';

  @override
  String get actionGoToStart => 'Vai all\'inizio';

  @override
  String get actionGoToEnd => 'Vai alla fine';

  @override
  String get actionIndent => 'Aumenta rientro';

  @override
  String get actionOutdent => 'Riduci rientro';

  @override
  String get actionFormat => 'Formatta codice';

  @override
  String get actionReadOnly => 'Sola lettura';

  @override
  String get screenLockOnlyAutoLockOption => 'Solo blocco schermo';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Si blocca solo quando lo schermo si spegne — non quando l\'app passa in background';

  @override
  String get authenticatorScanQrSubtitle =>
      'Scansiona un codice singolo o un codice QR di trasferimento di Google Authenticator';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Importa da backup di Aegis, 2FAS, Bitwarden, Ente, Proton o andOTP';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return '$count account importati da Google Authenticator';
  }

  @override
  String get authenticatorMultiQrTitle => 'Rilevati ulteriori codici QR';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator ha suddiviso questa esportazione in più codici QR. Scansionare il successivo?';

  @override
  String get authenticatorScanNextQr => 'Scansiona successivo';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Impossibile importare il QR di Google Authenticator: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Necessario solo se questo backup è protetto da password';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Compilato con il primo account ($title). Per importarli tutti, scansiona dalla schermata Elementi sicuri.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Vault in sola lettura — il contatore HOTP non può avanzare.';

  @override
  String get authenticatorHotpSaveError =>
      'Impossibile salvare il nuovo contatore HOTP.';

  @override
  String get authenticatorGenerateNextCode => 'Genera codice successivo';

  @override
  String get actionSelectAll => 'Seleziona tutto';

  @override
  String get textEditorSelectAllMenuItem => 'Seleziona tutto';

  @override
  String get textEditorShowCaretScrubberLabel =>
      'Mostra barra di scorrimento del cursore';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Barra di scorrimento per spostare con precisione il cursore';

  @override
  String get textEditorShowStatusBarLabel => 'Mostra barra di stato';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'Riga $line, Col $column';
  }

  @override
  String get textEditorNewFileTooltip => 'Nuovo file';

  @override
  String get textEditorCloseOtherTabs => 'Chiudi le altre';

  @override
  String get textEditorCloseAllTabs => 'Chiudi tutto';

  @override
  String get textEditorRevertToSaved => 'Ripristina versione salvata';

  @override
  String get textEditorRevertDialogTitle => 'Annullare le modifiche?';

  @override
  String get textEditorRevertDialogMessage =>
      'Scartare le modifiche non salvate e ricaricare il file dal vault?';

  @override
  String get revertButton => 'Ripristina';

  @override
  String get textEditorNewFolderTooltip => 'Nuova cartella';

  @override
  String get textEditorNewFolderFieldLabel => 'Nome della cartella';

  @override
  String get textEditorRenameMenuItem => 'Rinomina';

  @override
  String get textEditorRenameDialogTitle => 'Rinomina';

  @override
  String get textEditorMoveToMenuItem => 'Sposta in...';

  @override
  String get textEditorMoveToDialogTitle => 'Sposta nella cartella';

  @override
  String get textEditorMoveHereButton => 'Sposta qui';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return 'Eliminare \"$name\"? Non annullabile.';
  }

  @override
  String get videoEditorEditAction => 'Modifica video';

  @override
  String get videoEditorExportAction => 'Esporta';

  @override
  String get videoEditorTimelineLabel => 'Sequenza temporale video';

  @override
  String get videoEditorSetStart => 'Imposta inizio';

  @override
  String get videoEditorSetEnd => 'Imposta fine';

  @override
  String get videoEditorAddSegment => 'Aggiungi';

  @override
  String get videoEditorSplit => 'Dividi';

  @override
  String get videoEditorModeKeep => 'Mantieni';

  @override
  String get videoEditorModeCutOut => 'Taglia';

  @override
  String get videoEditorNoSegments =>
      'Nessun segmento presente. Sposta il cursore di riproduzione e tocca Aggiungi.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Output: $count clip · $duration',
      one: 'Output: 1 clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid =>
      'Ciò renderebbe il segmento troppo corto.';

  @override
  String get videoEditorNoRoom => 'Non c\'è spazio per un segmento qui.';

  @override
  String get videoEditorNothingToExport => 'Niente da esportare.';

  @override
  String get videoEditorReadOnly =>
      'Questa cassaforte è di sola lettura, quindi il video modificato non può essere salvato.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'Impossibile aprire questo video: $message';
  }

  @override
  String get videoEditorZoomIn => 'Ingrandisci';

  @override
  String get videoEditorZoomOut => 'Rimpicciolisci';

  @override
  String get videoEditorZoomFit => 'Adatta allo schermo';

  @override
  String get videoEditorPrevFrame => 'Fotogramma precedente';

  @override
  String get videoEditorNextFrame => 'Fotogramma successivo';

  @override
  String get videoEditorPrevKeyframe => 'Fotogramma chiave precedente';

  @override
  String get videoEditorNextKeyframe => 'Fotogramma chiave successivo';

  @override
  String get videoEditorExporting => 'Esportazione video';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Taglio clip $current di $total';
  }

  @override
  String get videoEditorCuttingOne => 'Taglio in corso…';

  @override
  String get videoEditorSaving => 'Salvataggio in corso…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video salvati',
      one: '1 video salvato',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'Impossibile copiare alcune tracce audio.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Esportazione non riuscita: $message';
  }

  @override
  String get videoEditorExportCancelled => 'Esportazione annullata';

  @override
  String get videoEditorExportTitle => 'Esporta';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clip · $duration',
      one: '1 clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => 'Unisci in un unico video';

  @override
  String get videoEditorExportSeparate => 'Salva come video separati';

  @override
  String get videoEditorLosslessNote =>
      'I tagli sono senza perdita: nulla viene ricodificato. Ogni clip inizia dal keyframe prima del punto di inizio e termina al keyframe dopo il punto di fine. Le barre sotto la timeline mostrano cosa verrà salvato.';

  @override
  String get videoEditorAnalyzing => 'Analisi del video…';

  @override
  String get videoEditorDiscardTitle => 'Scartare le modifiche?';

  @override
  String get videoEditorDiscardMessage => 'Modifiche non salvate. Scartarle?';

  @override
  String get videoEditorDiscardAction => 'Scarta';

  @override
  String get videoEditorPreviewCut => 'Anteprima taglio';

  @override
  String get videoEditorSegments => 'Segmenti';

  @override
  String get videoEditorReplaceOriginal => 'Sostituisci video originale';

  @override
  String get videoEditorCustomFileName => 'Nome del file di output';

  @override
  String get videoEditorSubtitlesWarning =>
      'Le tracce di sottotitoli incorporate non possono essere mantenute in un\'esportazione senza perdita.';

  @override
  String get videoEditorRemoveSection => 'Rimuovi sezione';

  @override
  String get fileSkinScreenTitle => 'Skin del file manager';

  @override
  String get fileSkinSectionHeader => 'Aspetto';

  @override
  String get fileSkinEntryTitle => 'Skin';

  @override
  String get fileSkinPreviewHeader => 'Anteprima';

  @override
  String get fileSkinPresetsHeader => 'Skin';

  @override
  String get fileSkinFoldersHeader => 'Cartelle';

  @override
  String get fileSkinTextHeader => 'Testo';

  @override
  String get fileSkinIconStyleLabel => 'Stile icone';

  @override
  String get fileSkinContainerLabel => 'Sfondo icone';

  @override
  String get fileSkinIconColorLabel => 'Colore icone';

  @override
  String get fileSkinCustomIconColorLabel => 'Colore icone personalizzato';

  @override
  String get fileSkinNameColorLabel => 'Colore nomi';

  @override
  String get fileSkinDetailsColorLabel => 'Colore dettagli';

  @override
  String get fileSkinMonospaceLabel => 'Nomi a spaziatura fissa';

  @override
  String get fileSkinMonospaceDesc =>
      'Usa un carattere a larghezza fissa per i nomi di file e cartelle';

  @override
  String get fileSkinIconFamilyDefault => 'Predefinito';

  @override
  String get fileSkinIconFamilyRounded => 'Arrotondato';

  @override
  String get fileSkinIconFamilySharp => 'Angolare';

  @override
  String get fileSkinContainerFilled => 'Pieno';

  @override
  String get fileSkinContainerOutlined => 'Contorno';

  @override
  String get fileSkinContainerNone => 'Nessuno';

  @override
  String get fileSkinColorAuto => 'Automatico';

  @override
  String get fileSkinColorAccent => 'Accento del tema';

  @override
  String get fileSkinColorNeutral => 'Neutro';

  @override
  String get fileSkinColorCustom => 'Personalizzato';

  @override
  String get fileSkinColorDefault => 'Predefinito';

  @override
  String get fileSkinPresetClassic => 'Classico';

  @override
  String get fileSkinPresetMinimalOutline => 'Contorno minimale';

  @override
  String get fileSkinPresetFrames => 'Cornici';

  @override
  String get fileSkinPresetVivid => 'Vivace';

  @override
  String get fileSkinPresetTerminal => 'Terminale';

  @override
  String get fileSkinPresetCustom => 'Personalizzato';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Rimuovi l\'archivio per continuare. Gli archivi non possono essere carrier compositi, perché aggiungere un vault può danneggiarli.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Archivio non supportato: rimuovilo dalla selezione.';

  @override
  String get videoEditorKeepModeDescription =>
      'Esporta i segmenti selezionati ed escludi tutto il resto.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Rimuovi i segmenti selezionati ed esporta il resto del video.';

  @override
  String get tapEdgesToNavigateTitle => 'Tocca i bordi per navigare';

  @override
  String get doubleTapPlayPauseTitle => 'Doppio tocco per riprodurre/pausa';

  @override
  String get doubleTapSkipTitle => 'Doppio tocco per saltare';

  @override
  String get doubleTapSkipDurationTitle => 'Durata del salto';

  @override
  String get loopPlaylistTitle => 'Ripeti playlist';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Mostra i nomi dei file nelle notifiche multimediali';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Mostra i nomi dei file decifrati nella notifica, nella schermata di blocco e sui dispositivi connessi.';

  @override
  String get textEditorEncodingTooltip => 'Codifica del testo';

  @override
  String get textEditorEncodingEncodeError =>
      'Alcuni caratteri non possono essere salvati con questa codifica.';

  @override
  String get textEditorShowTabBarLabel => 'Mostra schede dell’editor';

  @override
  String get textEditorAutoHideTabBarLabel =>
      'Nascondi schede durante lo scorrimento';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Nascondi la barra delle schede scorrendo verso il basso e mostrala di nuovo scorrendo verso l’alto.';

  @override
  String get lockWaitingForOperationsMessage =>
      'Attendo che le operazioni in corso terminino prima di bloccare…';

  @override
  String get mirrorSyncActivityLabel =>
      'Salvataggio delle modifiche del vault nell’archivio';

  @override
  String get seekGestureSensitivityTitle => 'Sensibilità del gesto di ricerca';

  @override
  String get volumeGestureSensitivityTitle =>
      'Sensibilità del gesto del volume';

  @override
  String get brightnessGestureSensitivityTitle =>
      'Sensibilità del gesto della luminosità';

  @override
  String get thumbnailSettingsHeader => 'Generazione miniature';

  @override
  String get thumbnailGenerationStrategyTitle =>
      'Strategia del fotogramma miniatura';

  @override
  String get thumbnailFirstFrameOption => 'Primo fotogramma';

  @override
  String get thumbnailPercentageFrameOption => 'Fotogramma in una posizione';

  @override
  String get thumbnailHybridOption => 'Ibrida (salta l’apertura vuota)';

  @override
  String get thumbnailFramePositionTitle =>
      'Posizione preferita del fotogramma';

  @override
  String get volumeBoostHeader => 'Potenziamento volume';

  @override
  String get volumeBoostTitle => 'Attiva il potenziamento del volume';

  @override
  String get volumeBoostGainTitle => 'Livello di potenziamento';

  @override
  String get decoderSelectionHeader => 'Selezione decoder';

  @override
  String get videoDecoderTitle => 'Decoder video';

  @override
  String get audioDecoderTitle => 'Decoder audio';

  @override
  String get decoderAutoOption => 'Automatico';

  @override
  String get decoderHardwareOption => 'Hardware';

  @override
  String get decoderSoftwareOption => 'Software';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'Eliminare i file dalla radice della memoria locale?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'Questa sincronizzazione unidirezionale analizza l\'intera radice dell\'archiviazione locale. Con «Elimina i file sorgente dopo l\'importazione» attivo, i file copiati nel vault e verificati con SHA-256 vengono rimossi dal dispositivo. Continua solo se vuoi eliminare quegli originali.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'Ho capito';

  @override
  String get autoSyncScheduledTitle =>
      'Esegui ogni giorno con il vault bloccato';

  @override
  String get autoSyncScheduledSubtitle =>
      'Viene eseguita in background con l\'app chiusa. Android può ritardarla o interrompere un\'esecuzione lunga. Il vault viene bloccato di nuovo al termine.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Richiede l’accesso completo all’automazione e una password del vault salvata.';

  @override
  String get autoSyncScheduledConfigure => 'Configura l’accesso in background';

  @override
  String get autoSyncScheduleWarningTitle =>
      'Attivare la sincronizzazione pianificata?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'L\'app sblocca questo vault in background una volta al giorno e lo blocca dopo la sincronizzazione. Android può ritardare le esecuzioni. Con l\'eliminazione dopo l\'importazione attiva, un file sorgente viene rimosso solo dopo che la copia nel vault è confermata e dimensione e SHA-256 coincidono.';

  @override
  String get autoSyncScheduleEnable => 'Attiva pianificazione';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Consenti le notifiche così Android può mostrare “Syncing vault...” durante la sincronizzazione in background.';

  @override
  String get autoSyncScheduleFailed =>
      'Regola salvata, ma non è stato possibile attivare la sincronizzazione pianificata.';

  @override
  String get autoSyncSavedScheduled =>
      'Regola e pianificazione giornaliera salvate.';

  @override
  String get autoSyncScheduledTimeTitle => 'Orario di esecuzione giornaliero';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Ora locale del dispositivo. Per provare, scegli un orario tra uno o due minuti; Android potrebbe eseguirla più tardi.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'Consentire allarmi esatti per la sincronizzazione giornaliera?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android richiede l\'accesso a «Sveglie e promemoria» per avviare una sincronizzazione giornaliera con l\'app chiusa. Consentilo nella schermata successiva, torna qui e riattiva la sincronizzazione pianificata.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Apri impostazioni';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Impossibile aprire le impostazioni delle sveglie di Android. Attiva manualmente «Sveglie e promemoria» per Vault Explorer, poi riprova.';

  @override
  String get localStoragePermissionTitle =>
      'Consenti l’accesso alla memoria locale';

  @override
  String get localStorageGrantAccess => 'Consenti accesso';

  @override
  String get hideStorageLocationsTitle =>
      'Nascondere le posizioni di archiviazione?';

  @override
  String get hideStorageLocationsPrompt =>
      'L\'accesso a tutti i file non è stato concesso. Nascondere Archiviazione locale e le posizioni aggiunte dalla barra laterale? Puoi mostrarli di nuovo in Impostazioni.';

  @override
  String get hide => 'Nascondi';

  @override
  String get adjustmentsSheetTitle => 'Regolazioni';

  @override
  String get adjustmentBrightness => 'Luminosità';

  @override
  String get adjustmentContrast => 'Contrasto';

  @override
  String get adjustmentSaturation => 'Saturazione';

  @override
  String get adjustmentHue => 'Tonalità';

  @override
  String get adjustmentGamma => 'Gamma';

  @override
  String get adjustmentsApplyToAll => 'Applica a tutti i file';

  @override
  String get adjustmentsCompareHold => 'Tieni premuto per confrontare';

  @override
  String get adjustmentPresetVivid => 'Vivido';

  @override
  String get adjustmentPresetBlackAndWhite => 'B/N';

  @override
  String get adjustmentPresetWarm => 'Caldo';

  @override
  String get adjustmentPresetCool => 'Freddo';

  @override
  String get videoFilePropertiesSectionHeader => 'VIDEO E AUDIO';

  @override
  String get durationLabel => 'Durata';

  @override
  String get rotationLabel => 'Rotazione';

  @override
  String get videoBitrateLabel => 'Bitrate video';

  @override
  String get audioBitrateLabel => 'Bitrate audio';

  @override
  String get sampleRateLabel => 'Frequenza di campionamento';

  @override
  String get audioChannelsLabel => 'Canali audio';

  @override
  String get subtitleTracksLabel => 'Tracce sottotitoli';

  @override
  String get skinActionAccent => 'Accento azioni';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Evidenziazione per icone di azione, controlli attivi, avanzamento e collegamenti.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Testo e icone sui pulsanti in risalto';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Primo piano per pulsanti riempiti con il colore di accento delle azioni.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'Sfondo di selezione e riquadri icone';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'I file selezionati e i riquadri del formato del vault usano questo colore. Il pulsante mobile ha un\'impostazione dedicata.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Testo e icone sui colori di selezione';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Primo piano per riquadri di icone e altre superfici del contenitore primario.';

  @override
  String get skinSteadyMainAccent => 'Accento principale costante';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'Un accento primario che rimane identico su superfici chiare e scure.';

  @override
  String get skinMutedSteadyMainAccent => 'Accento principale costante tenue';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'Una versione più morbida dell\'accento primario costante.';

  @override
  String get skinTextOnSteadyMainAccent =>
      'Testo su accento principale costante';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Primo piano per i colori primari fissi.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Testo tenue su accento principale costante';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Primo piano secondario per i colori primari fissi.';

  @override
  String get skinSecondaryAccent => 'Accento secondario';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Azioni di supporto ed evidenziazioni meno evidenti.';

  @override
  String get skinTextOnSecondaryAccent => 'Testo su accento secondario';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Etichette e icone su aree colorate secondarie.';

  @override
  String get skinSecondaryBackground => 'Sfondo secondario';

  @override
  String get skinSoftFillForSupportingContent =>
      'Riempimento tenue per contenuti di supporto.';

  @override
  String get skinTextOnSecondaryBackgrounds => 'Testo su sfondi secondari';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Primo piano per contenitori secondari.';

  @override
  String get skinSteadySecondaryAccent => 'Accento secondario costante';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'Un accento secondario che rimane identico tra le superfici.';

  @override
  String get skinMutedSteadySecondaryAccent =>
      'Accento secondario costante tenue';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'Una versione più morbida dell\'accento secondario costante.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Testo su accento secondario costante';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Primo piano per colori secondari fissi.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Testo tenue su accento secondario costante';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Primo piano secondario per colori secondari fissi.';

  @override
  String get skinExtraAccentColor => 'Colore di accento extra';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Evidenziazioni decorative e accenti a contrasto.';

  @override
  String get skinTextOnExtraAccent => 'Testo su accento extra';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Etichette e icone su aree di colore terziario.';

  @override
  String get skinExtraAccentBackground => 'Sfondo di accento extra';

  @override
  String get skinSoftFillForTertiaryContent =>
      'Riempimento tenue per contenuti terziari.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Testo su sfondi di accento extra';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Primo piano per contenitori terziari.';

  @override
  String get skinSteadyExtraAccent => 'Accento extra costante';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'Un accento terziario che rimane identico tra le superfici.';

  @override
  String get skinMutedSteadyExtraAccent => 'Accento extra costante tenue';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'Una versione più morbida dell\'accento terziario costante.';

  @override
  String get skinTextOnSteadyExtraAccent => 'Testo su accento extra costante';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Primo piano per colori terziari fissi.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Testo tenue su accento extra costante';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Primo piano secondario per colori terziari fissi.';

  @override
  String get skinErrorColor => 'Colore di errore';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Errori, azioni distruttive e input non validi.';

  @override
  String get skinTextOnErrorColor => 'Testo su colore di errore';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Etichette e icone su aree di colore di errore.';

  @override
  String get skinErrorBackground => 'Sfondo di errore';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'Riempimento tenue dietro i messaggi di errore.';

  @override
  String get skinTextOnErrorBackgrounds => 'Testo su sfondi di errore';

  @override
  String get skinForegroundForErrorContainers =>
      'Primo piano per contenitori di errore.';

  @override
  String get skinPageBackground => 'Sfondo pagina';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'Lo sfondo principale dietro il contenuto dell\'app.';

  @override
  String get skinMainTextAndIcons => 'Testo e icone principali';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Contenuto principale disegnato su sfondi di pagina e scheda.';

  @override
  String get skinDimmedBackground => 'Sfondo oscurato';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'Il livello di superficie neutra più scuro.';

  @override
  String get skinBrightBackground => 'Sfondo chiaro';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'Il livello di superficie neutra più chiaro.';

  @override
  String get skinDeepestCardLayer => 'Livello scheda più profondo';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'Il contenitore di superficie più basso e discreto.';

  @override
  String get skinLowCardLayer => 'Livello scheda basso';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Schede discrete e aree incassate.';

  @override
  String get skinStandardCardLayer => 'Livello scheda standard';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Schede comuni e contenuti raggruppati.';

  @override
  String get skinRaisedCardLayer => 'Livello scheda in rilievo';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Schede in rilievo, menu e barre dell\'app.';

  @override
  String get skinTopCardLayer => 'Livello scheda superiore';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Pannelli in evidenza e superfici selezionate.';

  @override
  String get skinSecondaryTextAndIcons => 'Testo e icone secondari';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Dettagli, suggerimenti ed etichette di supporto.';

  @override
  String get skinStrongBorder => 'Bordo marcato';

  @override
  String get skinVisibleBordersAndSeparators => 'Bordi e separatori visibili.';

  @override
  String get skinSubtleBorder => 'Bordo sottile';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Contorni discreti e separatori a bassa enfasi.';

  @override
  String get skinShadowTint => 'Tonalità ombra';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Tonalità usata dalle superfici in rilievo.';

  @override
  String get skinModalBackdrop => 'Sfondo modale';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Tinta dietro finestre di dialogo e fogli modali.';

  @override
  String get skinInvertedSurface => 'Superficie invertita';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'Una superficie a contrasto per elementi inversi.';

  @override
  String get skinTextOnInvertedSurfaces => 'Testo su superfici invertite';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Primo piano utilizzato su superfici inverse.';

  @override
  String get skinInvertedMainAccent => 'Accento principale invertito';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Accento primario utilizzato su superfici inverse.';

  @override
  String get skinElevationTint => 'Tonalità di elevazione';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Tonalità applicata alle superfici in rilievo.';

  @override
  String get skinSuccessColor => 'Colore di successo';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Azioni completate e stato positivo.';

  @override
  String get skinTextOnSuccessColor => 'Testo su colore di successo';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Primo piano per contenuti colorati con colore di successo.';

  @override
  String get skinSuccessBackground => 'Sfondo di successo';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'Riempimento tenue dietro i messaggi di stato positivo.';

  @override
  String get skinTextOnSuccessBackgrounds => 'Testo su sfondi di successo';

  @override
  String get skinForegroundForSuccessContainers =>
      'Primo piano per contenitori di successo.';

  @override
  String get skinWarningColor => 'Colore di avviso';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Attenzione, cautela e stato in sospeso.';

  @override
  String get skinTextOnWarningColor => 'Testo su colore di avviso';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Primo piano per contenuti di colore avviso.';

  @override
  String get skinWarningBackground => 'Sfondo di avviso';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'Riempimento tenue dietro i messaggi di avviso.';

  @override
  String get skinTextOnWarningBackgrounds => 'Testo su sfondi di avviso';

  @override
  String get skinForegroundForWarningContainers =>
      'Primo piano per contenitori di avviso.';

  @override
  String get skinBookmarkColor => 'Colore segnalibro';

  @override
  String get skinSavedAndBookmarkedItems =>
      'Elementi salvati e aggiunti ai preferiti.';

  @override
  String get skinMainActions => 'Azioni principali';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Pulsanti primari, selezioni e accenti primari fissi.';

  @override
  String get skinSupportingAccents => 'Accenti di supporto';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Evidenziazioni secondarie e terziarie e relativi colori del testo.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Messaggi di errore e stati distruttivi o non validi.';

  @override
  String get skinPagesCardsAndText => 'Pagine, schede e testo';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'Sfondi dell\'app, schede, menu e testo in primo piano.';

  @override
  String get skinBordersAndOverlays => 'Bordi e sovrapposizioni';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Contorni, ombre e sfondi modali.';

  @override
  String get skinCustomizeSkin => 'Personalizza skin';

  @override
  String get skinLight => 'Chiaro';

  @override
  String get skinDark => 'Scuro';

  @override
  String get skinEditor => 'Editor';

  @override
  String get skinSkinDetails => 'Dettagli skin';

  @override
  String get skinSkinName => 'Nome skin';

  @override
  String get skinMyCustomSkin => 'La mia skin personalizzata';

  @override
  String get skinLightColors => 'Colori chiari';

  @override
  String get skinDarkColors => 'Colori scuri';

  @override
  String get skinPageAndActions => 'Pagina e azioni';

  @override
  String get skinAppBar => 'Barra dell\'app';

  @override
  String get skinTitleAndIcons => 'Titolo e icone';

  @override
  String get skinFloatingActionButton => 'Pulsante di azione mobile';

  @override
  String get skinButtonFill => 'Riempimento pulsante';

  @override
  String get skinButtonIcon => 'Icona pulsante';

  @override
  String get skinFineTuneAppColors => 'Perfeziona i colori dell\'app';

  @override
  String get skinStatusAndBookmarkColors => 'Colori di stato e segnalibri';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'La skin personalizzata è attiva immediatamente, mentre Gestore file ed Editor sono impostati per seguire la skin dell\'app.';

  @override
  String get skinEditorBackground => 'Sfondo editor';

  @override
  String get skinEditorLineNumbers => 'Numeri di riga dell\'editor';

  @override
  String get skinEditorTextColor => 'Colore del testo del codice';

  @override
  String get skinEditorCursor => 'Cursore editor';

  @override
  String get skinEditorSelectionHighlight => 'Evidenziazione selezione editor';

  @override
  String get skinEditorKeywords => 'Parole chiave';

  @override
  String get skinEditorTypes => 'Tipi e classi';

  @override
  String get skinEditorStrings => 'Stringhe';

  @override
  String get skinEditorNumbers => 'Numeri e valori';

  @override
  String get skinEditorFunctions => 'Funzioni e metodi';

  @override
  String get skinEditorComments => 'Commenti';

  @override
  String get textEditorColorsSectionTitle => 'Colori e carattere dell\'editor';

  @override
  String get textEditorSyntaxColorsSectionTitle =>
      'Colori degli elementi della sintassi';

  @override
  String get textEditorColorsCustomized => 'Colori personalizzati attivi';

  @override
  String get textEditorFollowAppSkinNotice =>
      'I colori dell\'editor seguono il tema attivo dell\'app.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Personalizza i colori in modo indipendente';

  @override
  String get textEditorDefaultFromTheme => 'Predefinito (dal tema)';

  @override
  String get skinFileManager => 'Gestore file';

  @override
  String get skinDetailsTextColor => 'Colore testo dei dettagli';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Usa il colore del testo di supporto dell\'app';

  @override
  String get skinCustomColor => 'Colore personalizzato';

  @override
  String get skinMonospaceFileNames => 'Nomi dei file a spaziatura fissa';

  @override
  String get skinBackgroundBehindTheIcon => 'Sfondo dietro l\'icona';

  @override
  String get skinIconColorSource => 'Sorgente colore dell\'icona';

  @override
  String get skinUseTheAppSMainTextColor =>
      'Usa il colore del testo principale dell\'app';

  @override
  String get skinTextEditor => 'Editor di testo';

  @override
  String get skinEditorBackgroundTemplate => 'Modello di sfondo dell\'editor';

  @override
  String get skinSyntaxTemplate => 'Modello di sintassi';

  @override
  String get skinDefaultVaultExplorerIcons =>
      'Icone predefinite di Vault Explorer';

  @override
  String get skinSolidIcons => 'Icone piene';

  @override
  String get skinRoundedIcons => 'Icone arrotondate';

  @override
  String get skinOutlineIcons => 'Icone a tratto';

  @override
  String get skinSquareCornerIcons => 'Icone ad angoli retti';

  @override
  String get skinTintedTileBehindTheIcon => 'Riquadro colorato dietro l\'icona';

  @override
  String get skinOutlinedTileBehindTheIcon =>
      'Riquadro con bordo dietro l\'icona';

  @override
  String get skinNoTile => 'Nessun riquadro';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Automatico (tipo di file o colore cartella)';

  @override
  String get skinUseTheMainAppAccent => 'Usa l\'accento principale dell\'app';

  @override
  String get skinUseAMutedNeutralColor => 'Usa un colore neutro tenue';

  @override
  String get skinChooseAColorBelow => 'Scegli un colore qui sotto';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Usa lo sfondo del tema della sintassi';

  @override
  String get skinPureBlack => 'Nero puro';

  @override
  String get skinDarkSlate => 'Ardesia scura';

  @override
  String get skinCleanWhite => 'Bianco puro';

  @override
  String get skinWarmSepia => 'Seppia caldo';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Automatico (adatta al tema chiaro o scuro)';

  @override
  String get skinRemoveSkin => 'Rimuovere la skin?';

  @override
  String get skinAppSkin => 'Skin dell\'app';

  @override
  String get skinImportSkins => 'Importa skin';

  @override
  String get skinExportSkins => 'Esporta skin';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Scegli un aspetto coordinato per l\'app, il gestore file e l\'editor. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'I temi di sistema chiaro e scuro usano varianti di tavolozza abbinate.';

  @override
  String get skinEditCurrentSkin => 'Modifica skin attuale';

  @override
  String get skinCreateASkinFromThisLook => 'Crea una skin da questo aspetto';

  @override
  String get skinYourSkins => 'Le tue skin';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Colori personalizzati per app, gestore file ed editor';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Colori Material con varianti chiare e scure';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'Editor nero assoluto e superfici dell\'app scure con la tavolozza di accenti OLED';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'I tuoi colori modificabili per app, gestore file ed editor';

  @override
  String get skinSkinActions => 'Azioni della skin';

  @override
  String get skinEditSkin => 'Modifica skin';

  @override
  String get skinExportSkin => 'Esporta skin';

  @override
  String get skinRemoveSkinf09101 => 'Rimuovi skin';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Trascina attorno all\'anello per scegliere una tonalità, quindi spostati all\'interno per regolare l\'ombra.';

  @override
  String get skinQuickColors => 'Colori rapidi';

  @override
  String get skinEnterAnExactColor => 'Inserisci un colore esatto';

  @override
  String get skinOptionalRGBOrARGBValue => 'Valore RGB o ARGB facoltativo';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'Usa questo valore';

  @override
  String get skinDefaultLightDark => 'Predefinito Chiaro / Scuro';

  @override
  String get skinOLEDPureBlack => 'OLED Nero puro';

  @override
  String get skinCustomSkin => 'Skin personalizzata';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# skin importate.',
      one: 'Una skin importata.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'Impossibile importare la skin: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'Impossibile esportare la skin: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '“$skin” verrà rimossa dalle tue skin salvate.';
  }

  @override
  String skinIconColorForItem(String item) {
    return 'Colore icona di $item';
  }

  @override
  String skinNameColorForItem(String item) {
    return 'Colore nome di $item';
  }

  @override
  String get skinExportedSingle => 'Skin esportata.';

  @override
  String get skinExportedMultiple => 'Skin esportate.';

  @override
  String get skinExportSkinsOnly => 'Solo skin';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Colori e stili delle icone. Sicuro da condividere.';

  @override
  String get skinExportSkinsAndInterface => 'Skin e interfaccia';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'Salva anche modalità tema, layout di barra degli strumenti e griglia, aspetto dell\'editor e layout del visualizzatore multimediale. Per i tuoi backup personali.';

  @override
  String get skinAppearanceExported => 'Skin e interfaccia esportate.';

  @override
  String get skinImportInterfaceTitle =>
      'Applicare le impostazioni dell\'interfaccia?';

  @override
  String get skinImportInterfaceMessage =>
      'Questo file contiene anche impostazioni dell\'interfaccia. Applicarle sostituisce la modalità tema, il layout di barra degli strumenti e griglia, l\'aspetto dell\'editor e il layout del visualizzatore multimediale attuali.';

  @override
  String get skinImportInterfaceApply => 'Applica';

  @override
  String get skinInterfaceApplied =>
      'Impostazioni dell\'interfaccia applicate.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'Impossibile aprire le impostazioni dell\'app. Apri Impostazioni > App > VaultExplorer > Batteria e scegli «Senza restrizioni».';

  @override
  String get apkOpenPackageInstaller => 'Programma di installazione pacchetti';

  @override
  String get apkOpenAsZip => 'Apri come ZIP';

  @override
  String get audioEditorEditAction => 'Modifica audio';

  @override
  String get audioEditorTimelineLabel => 'Timeline audio';

  @override
  String get audioEditorAnalyzing => 'Lettura dell\'audio…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'Impossibile aprire questo file audio: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'Questo vault è di sola lettura, quindi l\'audio modificato non può essere salvato.';

  @override
  String get audioEditorExporting => 'Esportazione dell\'audio';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file audio salvati',
      one: '1 file audio salvato',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'Unisci in un unico file';

  @override
  String get audioEditorExportSeparate => 'Salva come file separati';

  @override
  String get audioEditorReplaceOriginal => 'Sostituisci audio originale';

  @override
  String get audioEditorLosslessNote =>
      'I tagli sono senza perdita: l\'audio viene copiato, non ricodificato. I tagli cadono sul frame audio più vicino, a pochi millisecondi di distanza. Tag e copertina non vengono mantenuti.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Rimuovi i segmenti selezionati ed esporta ciò che resta.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return 'I file $format non possono essere modificati su questo dispositivo. Puoi riprodurre il file ma non esportarlo.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Punto di taglio precedente';

  @override
  String get audioEditorNextCutPoint => 'Punto di taglio successivo';

  @override
  String get audioEditorStepBack => 'Passo indietro';

  @override
  String get audioEditorStepForward => 'Passo avanti';

  @override
  String audioEditorReencodeBanner(String format) {
    return 'L\'audio $format non può essere copiato così com\'è, quindi l\'esportazione lo ricodifica in AAC (.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'Questo formato non può essere copiato, quindi l\'audio esportato viene ricodificato in AAC. La qualità resta alta ma non è identica bit per bit. I tagli cadono esattamente dove li imposti. Tag e copertina non vengono mantenuti.';

  @override
  String get mediaViewerActionAbLoop => 'Ripetizione A-B';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A impostato a $time. Tocca di nuovo per impostare B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Ripetizione $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'Ripetizione A-B disattivata';

  @override
  String get skinEditorPanelBackground => 'Sfondo dei pannelli dell’editor';

  @override
  String get skinFollowAppSkin => 'Segui il tema dell’app';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'Il file manager segue il tema dell’app';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Modificando un predefinito o uno stile qui sotto, verrà salvato un tema indipendente per il file manager e sarà disattivato “Segui il tema dell’app”.';

  @override
  String get skinFileManagerIndependentTitle =>
      'Il file manager usa un tema indipendente';

  @override
  String get skinFileManagerIndependentDescription =>
      'Attiva “Segui il tema dell’app” per applicare questo tema anche lì.';

  @override
  String get skinChooseOrCreateSkin => 'Scegli o crea un tema';

  @override
  String get skinSkinShortcutCustomDescription =>
      'Modifica colori e token condivisi dell’app. Le personalizzazioni del componente restano in questa pagina.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Esplora i temi integrati o creane uno personalizzato partendo da questo aspetto.';

  @override
  String get fileSkinComponentStyling => 'Stile dei componenti';

  @override
  String get textEditorStyling => 'Stile dell’editor';

  @override
  String get audioFilePropertiesSectionHeader => 'AUDIO';

  @override
  String get audioTagsSectionHeader => 'INFO BRANO';

  @override
  String get artistLabel => 'Artista';

  @override
  String get albumLabel => 'Album';

  @override
  String get yearLabel => 'Anno';

  @override
  String get genreLabel => 'Genere';

  @override
  String get audioTrackLabel => 'Traccia';

  @override
  String get bitDepthLabel => 'Profondità di bit';

  @override
  String get colorModeLabel => 'Modalità colore';

  @override
  String get transparencyLabel => 'Trasparenza';

  @override
  String get animationLabel => 'Animazione';

  @override
  String get orientationLabel => 'Orientamento';

  @override
  String get densityLabel => 'Densità di pixel';

  @override
  String get encodingLabel => 'Codifica';

  @override
  String get skinEditorInterfaceText => 'Testo dell’interfaccia dell’editor';

  @override
  String get equalizerTitle => 'Equalizzatore';

  @override
  String get equalizerPresetCustom => 'Personalizzato';

  @override
  String get equalizerPreampLabel => 'Preamplificazione';

  @override
  String get equalizerPreventClippingTitle => 'Evita la distorsione';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Abbassa il volume complessivo quanto basta perché le bande potenziate non distorcano';

  @override
  String get equalizerPresetFlat => 'Piatto';

  @override
  String get equalizerPresetBassBoost => 'Bassi potenziati';

  @override
  String get equalizerPresetTrebleBoost => 'Alti potenziati';

  @override
  String get equalizerPresetVoice => 'Voce';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetJazz => 'Jazz';

  @override
  String get equalizerPresetClassical => 'Classica';

  @override
  String get equalizerPresetElectronic => 'Elettronica';

  @override
  String get equalizerPresetLoudness => 'Loudness';

  @override
  String get audioRecorder => 'Registratore audio';

  @override
  String get audioCapturedEncrypted => 'Audio salvato';

  @override
  String get audioMicPermissionRequiredMessage =>
      'È richiesta l\'autorizzazione per il microfono per registrare audio.';

  @override
  String get audioRecordingAllowMicrophone => 'Consenti microfono';

  @override
  String get audioRecordingStartTooltip => 'Avvia registrazione';

  @override
  String get audioRecordingStopTooltip => 'Interrompi registrazione';

  @override
  String get audioRecordingPauseTooltip => 'Pausa';

  @override
  String get audioRecordingResumeTooltip => 'Riprendi';

  @override
  String get audioRecordingDiscardTitle => 'Annullare la registrazione?';

  @override
  String get audioRecordingDiscardMessage =>
      'Questa registrazione non salvata verrà eliminata definitivamente.';

  @override
  String get skinAreaDashboard => 'Dashboard';

  @override
  String get skinAreaDrawer => 'Menu laterale';

  @override
  String get skinSharedPaletteTitle => 'Tavolozza condivisa';

  @override
  String get skinPagesTitle => 'Colori pagina';

  @override
  String get skinResetPageColors => 'Ripristina colori pagina';

  @override
  String get inPlaceEditDone => 'Fine';

  @override
  String get inPlaceEditTitle => 'Disponi controlli';

  @override
  String get inPlaceEditHint =>
      'Trascina le azioni tra le barre o tocca per disporre';

  @override
  String get inPlaceEditTopDock => 'Barra superiore';

  @override
  String get inPlaceEditBottomDock => 'Barra inferiore';

  @override
  String get inPlaceEditDragToRemove => 'Trascina qui per rimuovere';

  @override
  String get inPlaceEditAddToTop => 'Aggiungi alla barra superiore';

  @override
  String get inPlaceEditAddToBottom => 'Aggiungi alla barra inferiore';

  @override
  String get inPlaceEditEmptyDock => 'Rilascia le azioni qui';

  @override
  String get inPlaceEditPlayerSettings => 'Impostazioni lettore';

  @override
  String get inPlaceEditMoveToMore => 'Sposta nel menu Altro';

  @override
  String get inPlaceEditMoveToAdvanced => 'Sposta in Impostazioni avanzate';

  @override
  String get inPlaceEditHideAction => 'Nascondi azione';

  @override
  String get inPlaceEditHidden => 'Nascosto';

  @override
  String get textEditorAutoHideAppBarLabel =>
      'Nascondi automaticamente barra superiore';

  @override
  String get textEditorCopyToMenuItem => 'Copia in...';

  @override
  String get textEditorCopyToDialogTitle => 'Copia nella cartella';

  @override
  String get textEditorCopyHereButton => 'Copia qui';

  @override
  String get textEditorDuplicateMenuItem => 'Crea una copia';

  @override
  String get textEditorCopiedSuccessfully => 'Copiato con successo';

  @override
  String get textEditorSearchFilesHint => 'Filtra file…';

  @override
  String get audioRecordingQualityLabel => 'Qualità di registrazione audio';

  @override
  String get audioRecordingQualityVoice => 'Voce';

  @override
  String get audioRecordingQualityStandard => 'Standard';

  @override
  String get audioRecordingQualityHigh => 'Alta';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · mono';
  }

  @override
  String get audioEditorCompressTitle => 'Dimensione del file';

  @override
  String get audioEditorCompressOriginal => 'Originale';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Dimensione stimata: circa $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Ricodifica in AAC a un bitrate inferiore: file più piccolo, qualità ridotta. I tagli cadono esattamente dove li imposti. Tag e copertina non vengono mantenuti.';

  @override
  String get entropyStepTitle => 'Aggiungi casualità';

  @override
  String get entropyIntro =>
      'Trascina il dito sul pad con tratti vari e imprevedibili. I tuoi movimenti vengono mescolati alle chiavi di cifratura e ai salt insieme al generatore casuale sicuro del dispositivo, senza mai sostituirlo.';

  @override
  String get entropyPadHint => 'Disegna qui con il dito';

  @override
  String get entropyPadSemantics =>
      'Area di casualità. Trascina il dito sopra per raccogliere movimento casuale.';

  @override
  String entropyProgress(int percent) {
    return 'Raccolta della casualità… $percent%';
  }

  @override
  String get entropyComplete =>
      'Casualità sufficiente. Continua a muoverti per aggiungerne altra, oppure prosegui.';

  @override
  String get entropySkippedStatus =>
      'Saltato. Viene usato solo il generatore casuale sicuro del dispositivo. Disegna sul pad per aggiungere di nuovo casualità.';

  @override
  String get entropyPoolLabel => 'Pool casuale';

  @override
  String get entropySkip => 'Salta e usa solo il generatore del dispositivo';

  @override
  String get entropyReviewLabel => 'Casualità';

  @override
  String get entropyReviewUserAdded =>
      'Movimento touch + generatore del dispositivo';

  @override
  String get entropyReviewDeviceOnly => 'Solo generatore del dispositivo';

  @override
  String get automationCaptureSectionHeader => 'Fotocamera e microfono';

  @override
  String get automationAllowCaptureTitle =>
      'Consenti acquisizione da fotocamera e microfono';

  @override
  String get automationPermissionsSectionHeader => 'Autorizzazioni';

  @override
  String get automationPermissionsIntro =>
      'Sono permessi di Android, quindi valgono per l\'intera app, non solo per questo vault. Sono elencati solo quelli che la configurazione di questo vault può usare, con il relativo stato.';

  @override
  String get automationPermSetupNeededTitle => 'Configurazione richiesta';

  @override
  String get automationPermAlmostReadyTitle => 'Quasi pronto';

  @override
  String get automationPermReadyTitle => 'Pronto';

  @override
  String get automationPermReadyMessage =>
      'Tutto il necessario per l\'automazione di questa cassaforte è pronto.';

  @override
  String get automationPermGrantButton => 'Concedi';

  @override
  String get automationPermGranted => 'Concesso';

  @override
  String get automationPermTagRequired => 'Obbligatorio';

  @override
  String get automationPermTagRecommended => 'Consigliato';

  @override
  String get automationPermTagOptional => 'Facoltativo';

  @override
  String get automationPermDeniedMessage =>
      'Permesso non concesso. Se Android non lo richiede di nuovo, attivalo nelle impostazioni dell\'app.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'Impossibile aprire le impostazioni dell\'app. Apri Impostazioni > App > VaultExplorer > Autorizzazioni.';

  @override
  String get automationPermBatteryTitle =>
      'Utilizzo batteria senza restrizioni';

  @override
  String get automationPermBatteryDescription =>
      'Consente all\'automazione di sbloccare questa cassaforte mentre VaultExplorer è completamente chiuso. Senza di esso, Android potrebbe bloccare l\'azione.';

  @override
  String get automationPermNotificationsTitle => 'Notifiche';

  @override
  String get automationPermNotificationsDescription =>
      'Mostra l\'avanzamento di importazioni, esportazioni e sincronizzazione, oltre all\'indicatore durante una registrazione in corso.';

  @override
  String get automationPermAllFilesTitle => 'Accesso a tutti i file';

  @override
  String get automationPermAllFilesDescription =>
      'Consente alle azioni di importazione ed esportazione di usare percorsi file standard come /storage/emulated/0/…. Non necessario per i collegamenti content://.';

  @override
  String get automationPermCameraTitle => 'Fotocamera';

  @override
  String get automationPermCameraDescription =>
      'Foto e video acquisiti dall\'automazione.';

  @override
  String get automationPermMicrophoneTitle => 'Microfono';

  @override
  String get automationPermMicrophoneDescription =>
      'Registrazioni audio e audio dei video. Verificato anche per l\'acquisizione di foto e video.';

  @override
  String get automationPermOverlayDescription =>
      'Necessario solo se la tua app di automazione avvia l\'acquisizione di foto o video tramite un Broadcast su Android 14+. Non necessario quando punta direttamente all\'attività di acquisizione.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mancano $count permessi richiesti. Alcune azioni di automazione falliscono finché non vengono concessi.',
      one:
          'Manca 1 permesso richiesto. Alcune azioni di automazione falliscono finché non viene concesso.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count impostazioni consigliate sono disattivate. L\'automazione funziona, ma potrebbe essere meno affidabile.',
      one:
          '1 impostazione consigliata è disattivata. L\'automazione funziona, ma potrebbe essere meno affidabile.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'Reimposta dimensione al cambio di layout';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Ripristina i valori predefiniti di zoom elenco e colonne griglia/masonry quando cambi layout';

  @override
  String get resetVaultThumbnailsTitle =>
      'Ripristina tutti i vault all’impostazione predefinita';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Fa seguire a ogni vault le impostazioni predefinite delle miniature qui sopra, inclusi i vault con impostazioni proprie.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vault hanno impostazioni delle miniature personalizzate. Usare quelle predefinite?',
      one:
          '1 vault ha impostazioni delle miniature personalizzate. Usare quelle predefinite?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vault ora seguono l’impostazione predefinita',
      one: '1 vault ora segue l’impostazione predefinita',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Regola gli angoli';

  @override
  String get scanResultTitle => 'Pagina scansionata';

  @override
  String get scanAutoDetectButton => 'Rileva automaticamente';

  @override
  String get scanFullImageButton => 'Immagine intera';

  @override
  String get scanFilterColor => 'Colore';

  @override
  String get scanFilterGrayscale => 'Scala di grigi';

  @override
  String get scanHintSearching => 'Inquadra un documento';

  @override
  String get scanHintFound => 'Documento rilevato';

  @override
  String get scanNoDocumentFound =>
      'Nessun documento rilevato. Trascina gli angoli per adattarli alla pagina.';

  @override
  String get scanProcessingFailed => 'Impossibile elaborare questa pagina';

  @override
  String get scanDetectingEdges => 'Rilevamento dei bordi…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Immagini';

  @override
  String get scanPdfFailed => 'Impossibile creare il PDF';

  @override
  String get settingsSearchHint => 'Cerca nelle impostazioni';

  @override
  String get settingsSearchClear => 'Cancella ricerca';

  @override
  String get settingsSearchNoResults => 'Nessuna impostazione corrispondente';

  @override
  String get settingsSearchNoResultsHint =>
      'Prova con un\'altra parola o controlla l\'ortografia.';

  @override
  String get settingsSearchUnavailable =>
      'Questa opzione compare solo quando è attiva un\'impostazione correlata.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Compressione di $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'Spazio libero insufficiente — richiesti $required, solo $available disponibili.';
  }

  @override
  String get createArchiveNameLabel => 'Nome archivio';

  @override
  String get createArchiveNameHint => 'archivio';

  @override
  String get createArchiveSelectFormatTooltip => 'Seleziona formato';

  @override
  String get createArchivePasswordLabel => 'Password (facoltativa)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Conferma password';

  @override
  String get passphraseStrengthFair => 'Discreta';

  @override
  String get createArchiveCompressionLevel => 'Livello di compressione';

  @override
  String get createArchiveSplitVolumes => 'Dividi in volumi';

  @override
  String get createArchiveSplitVolumeNone => 'Nessuno';

  @override
  String get createArchiveCustomVolumeSizeLabel =>
      'Dimensione volume personalizzata (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'es. 50';

  @override
  String get archiveCompressionStoreTitle =>
      'Memorizza (0) — Nessuna compressione';

  @override
  String get archiveCompressionFastTitle => 'Veloce (1–3) — Rapida';

  @override
  String get archiveCompressionNormalTitle => 'Normale (5) — Bilanciata';

  @override
  String get archiveCompressionUltraTitle => 'Ultra (9) — Dimensione minima';

  @override
  String get fileAssocDocumentViewer => 'Visualizzatore di documenti integrato';

  @override
  String get archiveCompressionMethodLabel => 'Metodo di compressione';

  @override
  String get browserTabsEnabledTitle => 'Usa le schede del gestore file';

  @override
  String get browserTabsEnabledSubtitle =>
      'Mantieni aperte più posizioni e passa dall’una all’altra.';

  @override
  String get browserTabNew => 'Nuova scheda';

  @override
  String get browserTabClose => 'Chiudi scheda';

  @override
  String get browserTabCloseOthers => 'Chiudi altre schede';

  @override
  String get browserTabDuplicate => 'Duplica scheda';

  @override
  String get browserTabMoveToOtherPane => 'Sposta nell\'altro riquadro';

  @override
  String get browserTabOpenInNewTab => 'Apri in una nuova scheda';

  @override
  String browserTabLimitReached(int max) {
    return 'Limite di schede raggiunto ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Chiudi schede a sinistra';

  @override
  String get browserTabCloseToRight => 'Chiudi schede a destra';

  @override
  String get dualPaneEnabledTitle => 'Usa doppio riquadro';

  @override
  String get dualPaneEnabledSubtitle =>
      'Mostra due schede aperte affiancate quando lo schermo è abbastanza largo. Richiede le schede del gestore file.';

  @override
  String get pressBackAgainToExit => 'Premi di nuovo indietro per uscire';

  @override
  String get tabEdgeSwipeLabel => 'Gesto di scorrimento tra schede';

  @override
  String get tabSwipeBetweenTabsTitle => 'Scorri tra le schede';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Scorri lateralmente su una cartella per passare alla scheda successiva o precedente.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'Le schede cambiano solo dalla barra delle schede. I due gesti qui sotto funzionano quindi ovunque sullo schermo.';

  @override
  String get tabSwipeRightOnFirstTab =>
      'Scorri verso destra sulla prima scheda';

  @override
  String get tabSwipeRightAnywhere => 'Scorri verso destra ovunque';

  @override
  String get tabSwipeLeftOnLastTab =>
      'Scorri verso sinistra sull’ultima scheda';

  @override
  String get tabSwipeLeftAnywhere => 'Scorri verso sinistra ovunque';

  @override
  String get tabSwipeActionNewTab => 'Apri una nuova scheda';

  @override
  String get tabSwipeActionOpenDrawer => 'Apri il menu laterale';

  @override
  String get hideSidebarTooltip => 'Nascondi menu laterale';

  @override
  String get showSidebarTooltip => 'Mostra menu laterale';

  @override
  String get tabSwipeActionLoopFirst => 'Passa ciclicamente alla prima scheda';

  @override
  String get tabSwipeActionLoopLast => 'Passa ciclicamente all’ultima scheda';

  @override
  String get tabSwipeActionNothing => 'Non fare nulla';

  @override
  String get tabSwipeRightNothingDesc =>
      'Il menu laterale si apre comunque dal bordo sinistro dello schermo e dal pulsante del menu.';

  @override
  String get tabSwipeRightLoopDesc =>
      'Il menu laterale si apre dal bordo sinistro dello schermo o dal pulsante del menu. Con una sola scheda, questo gesto lo apre al suo posto.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'Le nuove schede si aprono comunque dalla barra delle schede.';

  @override
  String get tabSwipePreviewFirstTab => 'Prima scheda';

  @override
  String get tabSwipePreviewLastTab => 'Ultima scheda';

  @override
  String get appBarAtBottomLabel => 'Mostra la barra superiore in basso';

  @override
  String get appBarAtBottomDesc =>
      'Sposta la barra superiore dalla parte alta dello schermo a quella bassa, dove il pollice la raggiunge più facilmente.';

  @override
  String get sectionNavigation => 'Navigazione';

  @override
  String get predictiveBackAnimationsLabel =>
      'Animazioni di ritorno predittivo';

  @override
  String get predictiveBackAnimationsDesc =>
      'Mostra anteprime interattive e animazioni quando si torna indietro.';

  @override
  String get selectByIconLabel => 'Seleziona toccando l’icona';

  @override
  String get selectByIconDesc =>
      'Nella vista elenco, toccare l’icona di un file o di una cartella la seleziona. Se disattivato, toccare l’icona non fa nulla.';

  @override
  String get doubleClickToOpenLabel => 'Doppio clic per aprire';

  @override
  String get doubleClickToOpenDesc =>
      'Un clic seleziona un elemento e un doppio clic lo apre, come in un file manager desktop. Se disattivato, un singolo tocco o clic lo apre.';

  @override
  String get showFileExtensionsLabel => 'Mostra le estensioni dei file';

  @override
  String get showFileExtensionsDesc =>
      'Mostra l’estensione alla fine dei nomi dei file. Durante la ricerca le estensioni vengono sempre mostrate.';

  @override
  String get itemActionsMenuTitle => 'Azioni dell’elemento';

  @override
  String get itemActionsQuickRowHeader => 'Riga delle azioni rapide';

  @override
  String get itemActionsMenuListHeader => 'Elenco del menu';

  @override
  String get itemActionsMoveToQuickRow =>
      'Sposta nella riga delle azioni rapide';

  @override
  String get itemActionsMoveToMenuList => 'Sposta nell’elenco del menu';

  @override
  String get skinEditStarted =>
      'L\'editor delle skin è attivo. Usa i pulsanti mobili in qualsiasi schermata per scegliere un colore e modificarlo.';

  @override
  String get skinEditSaved => 'Skin salvata';

  @override
  String get skinEditPickTooltip => 'Scegli un elemento da ricolorare';

  @override
  String get skinEditPickStopTooltip =>
      'Smetti di scegliere e usa l\'app normalmente';

  @override
  String get skinEditDoneTooltip => 'Salva e chiudi l\'editor delle skin';

  @override
  String get skinEditHint =>
      'Tocca un elemento per cambiarne il colore. Tocca di nuovo il contagocce per usare l\'app normalmente.';

  @override
  String get skinEditLayersTitle => 'Colori in questo punto';

  @override
  String get skinEditAlsoUsedBy => 'Lo stesso colore è usato anche da';

  @override
  String get skinEditClosest =>
      'Nessuna corrispondenza esatta per questo colore; questo è il colore della skin più vicino.';

  @override
  String get skinEditNoMatch =>
      'Questo punto non usa direttamente un colore della skin. Scegli un colore dall\'elenco.';

  @override
  String get skinEditAllColors => 'Tutti i colori';

  @override
  String get skinEditBackToEditor => 'Torna all\'editor dei colori';

  @override
  String get skinEditStatusInherited => 'Ereditato';

  @override
  String get skinEditReset => 'Ripristina';

  @override
  String get skinEditMoreOptions => 'Tutti i colori e le opzioni';

  @override
  String get skinEditCollapse => 'Comprimi pannello';

  @override
  String get skinEditExpand => 'Espandi pannello';

  @override
  String skinEditPageColors(String page) {
    return 'Colori di $page';
  }

  @override
  String get skinEditDockTop => 'Sposta il pannello in alto';

  @override
  String get skinEditDockBottom => 'Sposta il pannello in basso';

  @override
  String get skinEditEditorIndependent =>
      'L\'editor di testo usa colori propri, quindi le modifiche non vi compariranno finché non segue la skin dell\'app.';

  @override
  String get cameraKeepShootingTooltip =>
      'Continua a scattare dopo ogni acquisizione';

  @override
  String get cameraSegmentLengthOff => 'Disattivato';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Dividi la registrazione in parti salvate man mano';

  @override
  String get cameraFrameRateAuto => 'Auto';

  @override
  String get cameraSegmentSpaceMessage =>
      'Spazio insufficiente nel vault. La registrazione si è interrotta; la parte che non è stato possibile salvare viene conservata per la revisione.';

  @override
  String get audioSegmentedStopTitle => 'Interrompere la registrazione?';

  @override
  String get audioSegmentedStopMessage =>
      'Le parti registrate finora sono già salvate nel vault. Fermare ora e salvare il resto?';

  @override
  String get audioSegmentedStopAction => 'Interrompi e salva';

  @override
  String get audioUnsavedPartsTitle => 'Alcune parti non sono state salvate';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parti registrate non sono state salvate.',
      one: '1 parte registrata non è stata salvata.',
    );
    return '$_temp0 Libera spazio e riprova, oppure scartale.';
  }

  @override
  String get segmentRetrySave => 'Riprova';

  @override
  String get imageEditorActionAuto => 'Auto';

  @override
  String get imageEditorActionFlip => 'Rifletti';

  @override
  String get imageEditorActionRotate => 'Ruota';

  @override
  String get imageEditorActionColor => 'Colore';

  @override
  String get imageEditorActionOpacity => 'Opacità';

  @override
  String get imageEditorActionStyle => 'Stile';

  @override
  String get imageEditorExportSave => 'Esporta / Salva';

  @override
  String get imageEditorRevertOriginal => 'Ripristina originale';

  @override
  String get imageEditorTuneImageToolLabel => 'Calibra immagine';

  @override
  String get imageEditorLooksToolLabel => 'Stili';

  @override
  String get imageEditorLookCurrent => 'Attuale';

  @override
  String get imageEditorLookPortrait => 'Ritratto';

  @override
  String get imageEditorLookDramatic => 'Drammatico';

  @override
  String get imageEditorLookVintage => 'Vintage';

  @override
  String get imageEditorTuneAmbiance => 'Atmosfera';

  @override
  String get imageEditorTuneWarmth => 'Temperatura';

  @override
  String get imageEditorTuneShadows => 'Ombre';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'Angolo';

  @override
  String get imageEditorTextPlaceholder =>
      'TOCCA DUE VOLTE PER MODIFICARE IL TESTO';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Foto $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Metti in pausa la registrazione';

  @override
  String get cameraResumeRecordingTooltip => 'Riprendi la registrazione';

  @override
  String get cameraSnapshotTooltip =>
      'Scatta una foto durante la registrazione';

  @override
  String get cameraPauseFailedMessage =>
      'Impossibile mettere in pausa o riprendere la registrazione';

  @override
  String get floatingPlayerTitle => 'Lettore video flottante';

  @override
  String get floatingPlayerSubtitle =>
      'Chiudendo il lettore, il video continua in una piccola finestra che puoi spostare.';

  @override
  String get keepScreenOnPlaybackTitle =>
      'Mantieni lo schermo acceso durante la riproduzione';

  @override
  String get keepScreenOnImagesTitle =>
      'Mantieni lo schermo acceso per le immagini';

  @override
  String get keepScreenOnImagesIdleTitle =>
      'Interrompi dopo questo tempo senza tocchi';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'Lo schermo resta acceso finché un’immagine è aperta, quindi un blocco che aspetta lo spegnimento dello schermo non scatterà';

  @override
  String get floatingPlayerExpandTooltip => 'Espandi';

  @override
  String get floatingPlayerAudioOnly => 'Solo audio';

  @override
  String get masterLockTitle => 'Blocco principale';

  @override
  String get masterLockInactiveSubtitle =>
      'Richiedi una password, un PIN o uno schema per aprire l\'app';

  @override
  String get masterLockChooseTitle => 'Scegli come bloccare l\'app';

  @override
  String get masterLockBackupTitle => 'Aggiungi uno sblocco di riserva';

  @override
  String get masterLockBackupMessage =>
      'Lo sblocco biometrico richiede una password, un PIN o uno schema di riserva. Impostane uno anche.';

  @override
  String get masterCredentialPassword => 'Password';

  @override
  String get masterCredentialPattern => 'Schema';

  @override
  String get masterCredentialSet => 'Impostato';

  @override
  String get masterCredentialNotSet => 'Non impostato';

  @override
  String get duressMasterLockRequired =>
      'È necessario attivare un blocco principale in Sicurezza prima di configurare lo sblocco sotto coercizione.';

  @override
  String get skinTokenGroupSurface => 'Superfici';

  @override
  String get skinTokenGroupContent => 'Testo e icone';

  @override
  String get skinTokenGroupBorder => 'Bordi';

  @override
  String get skinTokenGroupChrome => 'Barra superiore';

  @override
  String get skinTokenGroupAction => 'Pulsanti';

  @override
  String get skinTokenGroupControl => 'Interruttori e cursori';

  @override
  String get skinTokenGroupChoice => 'Chip e segmenti';

  @override
  String get skinTokenGroupSelection => 'Elementi selezionati';

  @override
  String get skinTokenGroupOverlay => 'Menu, finestre e fogli';

  @override
  String get skinTokenGroupFloating => 'Elementi fluttuanti';

  @override
  String get skinTokenSurfacePage => 'Sfondo pagina';

  @override
  String get skinTokenSurfaceCard => 'Schede e righe';

  @override
  String get skinTokenSurfaceCardActive => 'Scheda attiva';

  @override
  String get skinTokenSurfaceTile => 'Riquadri e miniature';

  @override
  String get skinTokenSurfaceField => 'Campi di testo';

  @override
  String get skinTokenContentPrimary => 'Testo principale';

  @override
  String get skinTokenContentSecondary => 'Testo secondario';

  @override
  String get skinTokenContentIcon => 'Icone';

  @override
  String get skinTokenBorderDivider => 'Separatori';

  @override
  String get skinTokenBorderOutline => 'Contorni';

  @override
  String get skinTokenBorderFocus => 'Bordo di attivazione';

  @override
  String get skinTokenChromeOnTopBar => 'Testo e icone della barra superiore';

  @override
  String get skinTokenActionPrimary => 'Pulsanti pieni';

  @override
  String get skinTokenActionOnPrimary => 'Etichetta pulsante pieno';

  @override
  String get skinTokenActionTonal => 'Pulsanti in rilievo';

  @override
  String get skinTokenActionOnTonal => 'Etichetta pulsante in rilievo';

  @override
  String get skinTokenActionText => 'Pulsanti di testo e con contorno';

  @override
  String get skinTokenControlActive => 'Controllo attivo';

  @override
  String get skinTokenControlOnActive => 'Cursore interruttore e spunta';

  @override
  String get skinTokenControlTrack => 'Traccia del controllo';

  @override
  String get skinTokenControlInactive => 'Controllo inattivo';

  @override
  String get skinTokenChoiceBackground => 'Chip';

  @override
  String get skinTokenChoiceSelected => 'Chip selezionato';

  @override
  String get skinTokenChoiceOnSelected => 'Etichetta chip selezionato';

  @override
  String get skinTokenChoiceBorder => 'Bordo del chip';

  @override
  String get skinTokenSelectionFill => 'Riga selezionata';

  @override
  String get skinTokenSelectionOn => 'Testo e icone di riga selezionata';

  @override
  String get skinTokenOverlayMenu => 'Menu';

  @override
  String get skinTokenOverlayOnMenu => 'Testo del menu';

  @override
  String get skinTokenOverlayDialog => 'Finestre di dialogo';

  @override
  String get skinTokenOverlayOnDialog => 'Titolo finestra di dialogo';

  @override
  String get skinTokenOverlaySheet => 'Fogli inferiori';

  @override
  String get skinTokenOverlayOnSheet => 'Testo foglio inferiore';

  @override
  String get skinTokenOverlayScrim => 'Oscuramento dietro i dialoghi';

  @override
  String get skinTokenFloatingFab => 'Pulsante circolare aggiungi';

  @override
  String get skinTokenFloatingOnFab => 'Icona pulsante circolare aggiungi';

  @override
  String get skinTokenFloatingToast => 'Pillola di notifica';

  @override
  String get skinTokenFloatingOnToast => 'Testo pillola di notifica';

  @override
  String get skinTokenFloatingTooltip => 'Suggerimenti a comparsa';

  @override
  String get skinTokenFloatingOnTooltip => 'Testo del suggerimento';

  @override
  String get skinTokenGroupAccent => 'Colori di accento';

  @override
  String get skinTokenGroupStatus => 'Stato ed errori';

  @override
  String get skinTokenSurfacePanel => 'Pannelli';

  @override
  String get skinTokenChromeBar => 'Barre e schede';

  @override
  String get skinTokenAccentPrimary => 'Accento';

  @override
  String get skinTokenAccentSecondary => 'Accento secondario';

  @override
  String get skinTokenAccentTertiary => 'Accento terziario';

  @override
  String get skinTokenAccentTertiaryContainer =>
      'Riempimento accento terziario';

  @override
  String get skinTokenAccentOnTertiaryContainer =>
      'Testo riempimento accento terziario';

  @override
  String get skinTokenStatusDanger => 'Errori ed eliminazione';

  @override
  String get skinTokenStatusOnDanger => 'Testo su colore di errore';

  @override
  String get skinTokenStatusDangerContainer =>
      'Riempimento messaggio di errore';

  @override
  String get skinTokenStatusOnDangerContainer => 'Testo messaggio di errore';

  @override
  String get skinTokenStatusInfo => 'Riempimento messaggio informativo';

  @override
  String get skinTokenStatusOnInfo => 'Testo messaggio informativo';

  @override
  String get bookReaderOpenFailed => 'Impossibile aprire questo libro';

  @override
  String get comicNoPages => 'Nessuna immagine trovata in questo fumetto';

  @override
  String get comicPageLoadFailed => 'Impossibile caricare questa pagina';

  @override
  String get comicReadingDirectionRtl => 'Lettura da destra a sinistra';

  @override
  String get comicReadingDirectionLtr => 'Lettura da sinistra a destra';

  @override
  String get epubTextSize => 'Dimensione del testo';

  @override
  String get epubThemeOriginal => 'Originale';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Capitolo $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Impostazioni lettore';

  @override
  String get bookReaderTextSection => 'Testo';

  @override
  String get bookReaderReadingModeTitle => 'Modalità di lettura';

  @override
  String get bookReaderPageFlippingLabel => 'Cambio pagina';

  @override
  String get bookReaderColorModeLabel => 'Modalità colore';

  @override
  String get bookReaderTextDirectionLabel => 'Direzione del testo';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'Due pagine in orizzontale';

  @override
  String get bookReaderPageMarginsLabel => 'Margini pagina';

  @override
  String get bookReaderFontFaceLabel => 'Carattere';

  @override
  String get bookReaderFontPublisherDefault => 'Predefinito dell’editore';

  @override
  String get bookReaderFontSerif => 'Con grazie';

  @override
  String get bookReaderFontSansSerif => 'Senza grazie';

  @override
  String get bookReaderFontMonospace => 'Monospaziato';

  @override
  String get bookReaderFontWeightLabel => 'Spessore carattere';

  @override
  String get bookReaderLineSpacingLabel => 'Interlinea';

  @override
  String get bookReaderTextAlignmentLabel => 'Allineamento testo';

  @override
  String get bookReaderTextAlignLeft => 'Sinistra';

  @override
  String get bookReaderTextAlignJustified => 'Giustificato';

  @override
  String get bookReaderTextAlignCenter => 'Centrato';

  @override
  String get bookReaderTextAlignRight => 'Destra';

  @override
  String get comicReaderModeSinglePage => 'Pagina singola';

  @override
  String get comicReaderModeTwoPageSpread => 'Doppia pagina';

  @override
  String get vaultSyncBrowseAllButton => 'Sfoglia tutti gli elementi';

  @override
  String get vaultSyncExplorerTitle => 'Sfoglia entrambi gli archivi';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Niente da mostrare';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'Nessun elemento di questa cartella corrisponde al filtro.';

  @override
  String get vaultSyncExplorerLoadFailedTitle =>
      'Impossibile leggere questa cartella';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'Non è stato possibile elencare uno dei due archivi. Assicurati che entrambi siano sbloccati e collegati, poi riprova.';

  @override
  String get vaultSyncFilterAll => 'Tutti';

  @override
  String get vaultSyncFilterDifferences => 'Differenze';

  @override
  String get vaultSyncFilterNewer => 'Copia più recente';

  @override
  String get vaultSyncFilterConflicts => 'Da rivedere';

  @override
  String get vaultSyncFilterDeletions => 'Eliminazioni';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'Nessun elemento corrisponde al filtro.';

  @override
  String get vaultSyncSortTooltip => 'Ordina';

  @override
  String get vaultSyncSortPath => 'Percorso';

  @override
  String get vaultSyncSortSize => 'Più grandi prima';

  @override
  String get vaultSyncSortModified => 'Più recenti prima';

  @override
  String get vaultSyncSortStatus => 'Stato';

  @override
  String get vaultSyncStatusInSync => 'Sincronizzato';

  @override
  String get vaultSyncStatusFolder => 'Cartella';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eliminazioni',
      one: '1 eliminazione',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare definitivamente $count elementi? Non annullabile.',
      one: 'Eliminare definitivamente 1 elemento? Non annullabile.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'I risultati potrebbero non essere aggiornati dopo l\'eliminazione. Confronta di nuovo per aggiornarli.';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count selezionati';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Apri la copia in $side';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Apri cartella';

  @override
  String get vaultSyncShowInFolderAction => 'Mostra nella cartella';

  @override
  String get vaultSyncDeleteFromBothAction => 'Elimina da entrambi gli archivi';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left e $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Elimina definitivamente questi elementi da $where, compreso il contenuto delle cartelle. Non annullabile.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi eliminati',
      one: '1 elemento eliminato',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return '$deleted eliminati, ma non è stato possibile eliminarne $failed';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Copiato';

  @override
  String get vaultSyncCopyFailedMessage =>
      'Alcuni elementi non sono stati copiati. Controlla l\'elenco dei trasferimenti per i dettagli.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'Impossibile aprire $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'Non presente in questo archivio';

  @override
  String get vaultSyncDetailsFolder => 'Cartella';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Più recente in $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count solo in $storage';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count più recenti in $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Cartella — solo in $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'Copia unidirezionale';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Copia i file nuovi e aggiornati nella direzione indicata; la sorgente resta invariata.';

  @override
  String get vaultSyncDirectionMirror => 'Sincronizzazione speculare';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Sostituisce la destinazione con una copia esatta; gli elementi presenti solo nella destinazione vengono eliminati.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Copia → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Copia ora in $storage';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Elimina da $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Elimina da $storage durante la sincronizzazione';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Solo in $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Scegli il primo archivio';

  @override
  String get vaultSyncChooseSecondStorage => 'Scegli il secondo archivio';

  @override
  String get vaultSyncChangeButton => 'Cambia';

  @override
  String get vaultSyncChooseButton => 'Scegli';

  @override
  String get vaultSyncChooseStorageTitle => 'Scegli un archivio';

  @override
  String get vaultSyncChooseStorageHint =>
      'Scegli prima un archivio, poi la cartella al suo interno da confrontare.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Attuale';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Cartella in $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Direzione';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Elimina file';

  @override
  String get vaultSyncDirectionSourceLabel => 'Sorgente';

  @override
  String get vaultSyncDirectionTargetLabel => 'Destinazione';

  @override
  String get vaultSyncDirectionSwapButton => 'Inverti';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'Consigliato';

  @override
  String get categoriesSectionTitle => 'Categorie';

  @override
  String get categoryShortcutsTitle => 'Scorciatoie delle categorie';

  @override
  String get categoryShortcutsEnable => 'Mostra scorciatoie delle categorie';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Immagini, video, audio e documenti da tutte le memorie, nel pannello laterale';

  @override
  String get categoryShortcutsRestore => 'Ripristina scorciatoie predefinite';

  @override
  String get categorySourceAll => 'Tutte le memorie';

  @override
  String get categorySourceTooltip => 'Scegli sorgente';

  @override
  String get categoryFolderStructure =>
      'Mostra struttura originale delle cartelle';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scansione in corso… $count cartelle controllate',
      one: 'Scansione in corso… 1 cartella controllata',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'Nessun file trovato in questa categoria';

  @override
  String get categoryNoVaultsUnlocked => 'Nessuna cassaforte è sbloccata';

  @override
  String get categoryScanLimitReached =>
      'I risultati potrebbero essere incompleti: la scansione ha raggiunto il limite.';

  @override
  String get categoryShareOneSource =>
      'Seleziona i file da una sola memoria alla volta per condividerli.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file pronti da incollare',
      one: '1 file pronto da incollare',
    );
    return '$_temp0 — apri una cartella per incollare';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'Mantieni l\'indice delle categorie nelle casseforti';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Salvato cifrato nella cartella di configurazione di ogni vault quando apri una categoria, così i file compaiono subito la volta successiva. Nulla viene salvato sul telefono.';

  @override
  String get categoryIndexClear => 'Cancella indici delle categorie';

  @override
  String get categoryIndexClearSubtitle =>
      'Rimuove l’indice da ogni cassaforte sbloccata';

  @override
  String get categoryIndexCleared => 'Indici delle categorie cancellati';

  @override
  String get lockFlushRefusedTitle => 'Impossibile scrivere sul dispositivo';

  @override
  String lockFlushRefusedMessage(String name) {
    return '$name non è stato bloccato perché il dispositivo non ha accettato le ultime modifiche. Sono ancora in attesa nell\'app. Controlla la connessione e riprova, oppure blocca comunque e scartale.';
  }

  @override
  String get lockAnywayButton => 'Blocca comunque';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi non sono mostrati',
      one: '1 elemento non è mostrato',
      zero: 'Nessun elemento è mostrato',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Dettagli';

  @override
  String get vaultListingSymbolicLinksTitle => 'Scorciatoie';

  @override
  String get vaultListingSymbolicLinksNote =>
      'I collegamenti aprono la loro destinazione al tocco. Le destinazioni relative restano in questo vault; quelle assolute o interrotte non possono essere aperte.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Elementi non mostrati';

  @override
  String get vaultListingHiddenEntriesBody =>
      'Questi elementi esistono nel vault, ma non è stato possibile elencarli. Spesso un’app di sincronizzazione crea copie in conflitto (ad esempio \"name (1)\") oppure un caricamento non è terminato. Puoi risolvere le copie in conflitto con Cryptomator su un computer. Qui non è stato modificato né eliminato nulla.';

  @override
  String get vaultListingTargetUnreadable => '(destinazione non leggibile)';

  @override
  String get vaultListingLinkTargetCopied =>
      'Destinazione del collegamento copiata';

  @override
  String get galleryFilterTooltip => 'Filtra';

  @override
  String get galleryFilterMenuOpen => 'Filtra…';

  @override
  String get galleryFilterClearAll => 'Rimuovi filtri';

  @override
  String get galleryFilterClear => 'Cancella';

  @override
  String get galleryFilterMatchAny => 'Qualsiasi';

  @override
  String get galleryFilterMatchAll => 'Tutti';

  @override
  String get galleryFoldersMenu => 'Cartelle della galleria';

  @override
  String get galleryFoldersHint =>
      'Scegli quali cartelle scansiona la galleria (sottocartelle incluse). Se non ne scegli nessuna, viene scansionato l\'intero archivio.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$shown di $total mostrati';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Totale: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Lettura dei dettagli delle foto: $done di $total. Tag, luoghi e fotocamere compaiono man mano.';
  }

  @override
  String get galleryFilterSearchHint =>
      'Cerca tag, luoghi, fotocamere, cartelle…';

  @override
  String get galleryFilterTapHint =>
      'Tocca per mostrare solo questi, tieni premuto per nascondere.';

  @override
  String get galleryFilterGroupBy => 'Raggruppa per';

  @override
  String galleryFilterShowAll(int count) {
    return 'Tutti ($count)';
  }

  @override
  String get galleryFilterShowFewer => 'Meno';

  @override
  String get galleryGroupNone => 'Nessuno';

  @override
  String get galleryGroupDay => 'Giorno';

  @override
  String get galleryGroupMonth => 'Mese';

  @override
  String get galleryGroupYear => 'Anno';

  @override
  String get galleryGroupFolder => 'Cartella';

  @override
  String get galleryGroupType => 'Tipo';

  @override
  String get galleryGroupPlace => 'Luogo';

  @override
  String get galleryGroupCamera => 'Fotocamera';

  @override
  String get galleryFilterSectionType => 'Tipo';

  @override
  String get galleryFilterSectionTags => 'Tag';

  @override
  String get galleryFilterSectionPlaces => 'Luoghi';

  @override
  String get galleryFilterSectionCameras => 'Fotocamere';

  @override
  String get galleryFilterSectionRating => 'Valutazione';

  @override
  String get galleryFilterSectionSize => 'Dimensione file';

  @override
  String get galleryFilterSectionFolders => 'Cartelle';

  @override
  String get galleryFilterSectionMissing => 'Mancanti';

  @override
  String get galleryTypePhotos => 'Foto';

  @override
  String get galleryTypeVideos => 'Video';

  @override
  String get galleryTypeAnimated => 'Animate';

  @override
  String get galleryOrientationLandscape => 'Orizzontale';

  @override
  String get galleryOrientationPortrait => 'Verticale';

  @override
  String get galleryOrientationSquare => 'Quadrata';

  @override
  String get gallerySizeSmall => 'Meno di 1 MB';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => 'Oltre 10 MB';

  @override
  String get galleryMissingLocation => 'Senza posizione';

  @override
  String get galleryMissingTags => 'Senza tag';

  @override
  String get galleryMissingCamera => 'Senza dati fotocamera';

  @override
  String get galleryMissingDateTaken => 'Senza data di scatto';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Città più vicina, entro $km km';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'Nessuna città entro $km km: raggruppato per coordinate';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Esegui il backup dei file chiave allo sblocco';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Conserva una copia di masterkey.cryptomator e vault.cryptomator accanto agli originali, come Cryptomator sul computer. Vale dal prossimo sblocco. Le sessioni in sola lettura non scrivono mai.';

  @override
  String get cryptomatorUpgradeTitle => 'Aggiorna il formato della cassaforte';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'Questa cassaforte usa il vecchio formato 7.';

  @override
  String get cryptomatorUpgradeLockFirst =>
      'Blocca la cassaforte per aggiornarla';

  @override
  String get cryptomatorUpgradeWarning =>
      'L’aggiornamento converte questa cassaforte al formato 8. Non si può annullare e le versioni di Cryptomator precedenti alla 1.6 non potranno più aprirla.\n\nUna copia del file chiave attuale viene conservata come masterkey.cryptomator.<id>.bkup. Se un’altra app sincronizza questa cassaforte, lascia prima che finisca la sincronizzazione.';

  @override
  String get cryptomatorUpgradeConfirm => 'Capisco che non si può annullare';

  @override
  String get cryptomatorUpgradeAction => 'Aggiorna';

  @override
  String get cryptomatorUpgradedMessage => 'Cassaforte aggiornata al formato 8';

  @override
  String get cryptomatorUpgradeUnlockedError => 'Blocca prima la cassaforte';

  @override
  String get cryptomatorConfigMissingWarning =>
      'Manca vault.cryptomator. Se un\'altra app sincronizza questo vault, attendi che finisca e riprova. Non eseguire l\'aggiornamento.';

  @override
  String get cryptomatorUpgradeFailedMessage =>
      'Impossibile aggiornare la cassaforte';

  @override
  String get newSymbolicLinkTitle => 'Nuovo collegamento simbolico';

  @override
  String get symbolicLinkNameHint => 'Nome del collegamento';

  @override
  String get symbolicLinkTargetHint => 'Punta a';

  @override
  String get symbolicLinkTargetHelper =>
      'Salvato così com\'è. Le destinazioni relative vengono risolte all\'interno di questo vault all\'apertura; quelle assolute non vengono seguite.';

  @override
  String get symbolicLinkTargetTooLong =>
      'La destinazione è troppo lunga (massimo 32.767 byte)';

  @override
  String get symbolicLinkTargetInvalid =>
      'La destinazione non può contenere un carattere nullo';

  @override
  String get symbolicLinkNameTaken =>
      'Esiste già un file, una cartella o un collegamento con questo nome';

  @override
  String get deleteSymbolicLinkTitle => 'Eliminare il collegamento simbolico?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'Eliminare il collegamento \"$name\"? Viene rimosso solo il collegamento, non ciò a cui punta.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Rinomina collegamento simbolico';

  @override
  String get symbolicLinkBrowseTarget => 'Sfoglia vault';

  @override
  String get symbolicLinkSelectTargetTitle =>
      'Scegli la destinazione del collegamento';

  @override
  String get symbolicLinkSelectThisFolder => 'Seleziona questa cartella';

  @override
  String get symbolicLinkPickerLoadError =>
      'Impossibile caricare questa cartella';

  @override
  String get shortcutBadge => 'Collegamento';

  @override
  String get emptyFolder => 'Questa cartella è vuota';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Usa un percorso relativo all\'interno di questo contenitore. La destinazione può mancare; rinominare o eliminare il collegamento non la modifica.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'La destinazione deve essere un percorso relativo che rimane all’interno di questo contenitore.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'Da qui non è possibile creare una destinazione relativa. Digita la destinazione.';

  @override
  String get editMetadataAction => 'Modifica metadati';

  @override
  String get editTagsAction => 'Modifica tag';

  @override
  String get editDateTimeAction => 'Modifica data e ora';

  @override
  String get removeMetadataAction => 'Rimuovi metadati';

  @override
  String get metadataFormatsNote =>
      'Tag, date e rimozione vengono scritti nelle immagini JPEG, PNG e WebP, e le date nelle HEIC. Gli altri file ricevono solo una nuova data di modifica.';

  @override
  String get metadataReadOnlyMessage => 'Questa cassaforte è di sola lettura';

  @override
  String get tagsAddHint => 'Aggiungi tag separati da virgole';

  @override
  String get tagsNoneYet => 'Nessun tag';

  @override
  String get dateModeSet => 'Imposta';

  @override
  String get dateModeShift => 'Sposta';

  @override
  String get dateModeFromModified => 'Dalla data di modifica';

  @override
  String get dateModeFromName => 'Dal nome del file';

  @override
  String get dateShiftLater => 'Più tardi';

  @override
  String get dateShiftEarlier => 'Prima';

  @override
  String get dateDaysLabel => 'Giorni';

  @override
  String get dateHoursLabel => 'Ore';

  @override
  String get dateMinutesLabel => 'Minuti';

  @override
  String get dateAlsoSetModified =>
      'Imposta anche la data di modifica del file';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched di $total nomi di file contengono una data';
  }

  @override
  String get stripExifLabel => 'Exif (fotocamera, data, posizione)';

  @override
  String get stripXmpLabel => 'XMP (tag, valutazione, dati di modifica)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (didascalie, crediti)';

  @override
  String get stripCommentsLabel => 'Commenti';

  @override
  String get stripIccLabel => 'Profilo colore (può cambiare i colori)';

  @override
  String get stripKeepOrientationLabel => 'Mantieni orientamento';

  @override
  String get stripKeepOrientationDesc =>
      'Senza, le foto scattate di lato possono apparire ruotate';

  @override
  String get stripWarning =>
      'Questo riscrive i file e non può essere annullato.';

  @override
  String metadataProgress(int done, int total) {
    return 'Aggiornamento di $done su $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file aggiornati',
      one: '1 file aggiornato',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Nulla da modificare';

  @override
  String metadataResultSkipped(int count) {
    return '$count ignorati (non supportati)';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count non riusciti';
  }

  @override
  String get showNoMediaFoldersLabel => 'Mostra cartelle .nomedia';

  @override
  String get showNoMediaFoldersDesc =>
      'Includi le cartelle contrassegnate con .nomedia, che le app galleria di solito saltano';

  @override
  String get motionPhotoCopyNote =>
      'La copia modificata è un\'immagine fissa. Il file originale, i suoi metadati EXIF e l\'eventuale video incorporato restano invariati.';

  @override
  String get galleryMetadataIndexStorageLabel =>
      'Gallery metadata index storage';

  @override
  String get galleryMetadataAppStorageOption => 'App storage';

  @override
  String get galleryMetadataSectionHeader => 'Gallery Metadata Index';

  @override
  String get galleryMetadataUseGlobalDefaultTitle =>
      'Use app-wide gallery index setting';

  @override
  String get musicIndexSectionHeader => 'Music Index';

  @override
  String get musicIndexStorageLabel => 'Music index storage';

  @override
  String get musicIndexUseGlobalDefaultTitle =>
      'Use app-wide music index setting';

  @override
  String get musicIndexAppStorageOption => 'App storage';

  @override
  String get musicIndexInVaultOption => 'Inside vault';

  @override
  String get musicIndexHiddenFolderOption => 'Hidden folder';

  @override
  String get libraryStorageHiddenFolder =>
      'Index saved in an unencrypted hidden folder';

  @override
  String get libraryStorageDisabled =>
      'Saved music index is disabled; tracks are rescanned each time.';

  @override
  String get galleryMetadataClearAction => 'Clear saved gallery index';

  @override
  String get galleryMetadataClearConfirmTitle =>
      'Clear gallery metadata index?';

  @override
  String get galleryMetadataClearConfirmMessage =>
      'Elimina i dettagli delle foto salvati. L\'indice viene ricostruito mentre sfogli.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Elimina i dettagli dei brani salvati. La Modalità musica ricostruisce l\'indice alla prossima apertura.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'Copia nell\'archiviazione dell\'app cancellata. Apri il vault con accesso in scrittura per cancellare la copia dell\'indice al suo interno.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Elimina le miniature in cache di Archiviazione locale. Vengono rigenerate quando sfogli i contenuti multimediali.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Rilevato: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Sembra non cifrato; questo strumento richiede un contenitore cifrato';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'Non rilevato automaticamente; si presume VeraCrypt';

  @override
  String get vcToolsManualFormat => 'Imposta manualmente';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'Spazio libero insufficiente sul dispositivo per questa dimensione.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'Nuova dimensione: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'Nuova dimensione: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'Dimensione file';

  @override
  String get vcToolsCurrentSize => 'Dimensione attuale';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Spazio libero sul dispositivo: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead =>
      'Imposta invece la dimensione totale esatta';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'Per un’immagine disco (VHD/VHDX), inserisci la nuova dimensione totale del disco virtuale, non la dimensione del file.';

  @override
  String get vcToolsNewTotalSize => 'Nuova dimensione totale';

  @override
  String get vcToolsAddSize => 'Aggiungi';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Raddoppia';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'La nuova dimensione deve essere superiore a quella attuale.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'Spazio libero insufficiente sul dispositivo.';

  @override
  String get vcToolsContainerSectionHeader => 'Contenitore';

  @override
  String get vcToolsCredentialsSectionHeader => 'Credenziali';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Opzioni volume';

  @override
  String get vcToolsDetectingFormat => 'Rilevamento in corso…';

  @override
  String get indexesAndThumbnailsTitle => 'Indici e miniature';

  @override
  String get resetFileManagerSettingsTitle =>
      'Ripristinare le impostazioni di gestione file?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Ripristina ogni opzione di questa schermata ai valori predefiniti, inclusi schede, layout, barra degli strumenti, griglia, miniature, visualizzatore e skin. File, segnalibri e scelte per cartella restano invariati.';

  @override
  String get dropImportOverlayLabel =>
      'Rilascia per importare in questa cartella';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi rilasciati non possono essere importati',
      one: '1 elemento rilasciato non può essere importato',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Rilascia un contenitore o una cartella vault per aggiungerlo';

  @override
  String get dropVaultUnsupported =>
      'Rilascia file contenitore o una sola cartella vault.';

  @override
  String get pathFieldHint => 'Digita un percorso';

  @override
  String get editPathTooltip => 'Modifica percorso';

  @override
  String get goToPathTooltip => 'Vai';

  @override
  String get pathOutsideStorage =>
      'Questo percorso è fuori da questa archiviazione';

  @override
  String pathNotFound(String path) {
    return 'Percorso non trovato: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'Apri in una nuova finestra';

  @override
  String get storageLocationLabel => 'Posizione di archiviazione';

  @override
  String get storageLocationPicked => 'Scegli posizione';

  @override
  String get storageLocationAppStorage => 'Archivio dell\'app';

  @override
  String get appStorageCreateNote =>
      'Conservato nell\'archiviazione privata dell\'app, accessibile solo a essa. Disinstallare l\'app o cancellarne i dati lo elimina, quindi fai un backup di ciò che è importante.';

  @override
  String get vaultNameLabel => 'Nome del vault';

  @override
  String get vaultNameRequired => 'Il nome del vault è obbligatorio';

  @override
  String get moveToAppStorageTile => 'Sposta nell\'archivio dell\'app';

  @override
  String get moveToAppStorageSubtitle =>
      'Tieni questo vault nell\'archivio privato dell\'app';

  @override
  String get moveOutOfAppStorageTile => 'Sposta fuori dall\'archivio dell\'app';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Salva questo vault in una posizione a tua scelta';

  @override
  String get relocateSaveChangesFirst =>
      'Salva o annulla le modifiche prima di spostare il vault.';

  @override
  String get relocateToAppStorageTitle => 'Spostare nell\'archivio dell\'app?';

  @override
  String get relocateToAppStorageBody =>
      'Il vault viene copiato nell\'archiviazione privata dell\'app e verificato byte per byte prima di tutto. Password salvata e impostazioni vengono spostate con esso.';

  @override
  String get relocateFromAppStorageTitle =>
      'Spostare fuori dall\'archivio dell\'app?';

  @override
  String get relocateFromAppStorageBody =>
      'Scegli tu dove salvare il vault. Viene copiato lì e verificato byte per byte prima di tutto. Password salvata e impostazioni vengono spostate con esso.';

  @override
  String get appStorageRiskNote =>
      'I vault nell\'archiviazione dell\'app vengono eliminati se disinstalli l\'app, ne cancelli i dati o esegui la cancellazione di emergenza. Fai un backup di ciò che è importante.';

  @override
  String get relocateDeleteOriginal =>
      'Elimina l\'originale dopo la verifica della copia';

  @override
  String get relocatePhaseCopying => 'Copia e controllo del vault…';

  @override
  String get relocatePhaseSwitching => 'Passaggio alla nuova posizione…';

  @override
  String get relocatePhaseFinishing => 'Completamento…';

  @override
  String get relocatedToAppStorage =>
      'Vault spostato nell\'archivio dell\'app.';

  @override
  String get relocatedFromAppStorage =>
      'Vault spostato fuori dall\'archivio dell\'app.';

  @override
  String get relocateNoteBiometricsDropped =>
      'Lo sblocco biometrico non è stato trasferito. Sblocca con la password e configura di nuovo la biometria.';

  @override
  String get relocateNoteAutomationReset =>
      'L\'accesso all\'automazione di questo vault è stato reimpostato. Riattivalo nelle sue impostazioni di automazione.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'Non è stato possibile eliminare l\'originale, che si trova ancora nella posizione precedente. Puoi eliminarlo tu stesso.';

  @override
  String get relocateErrorUnlocked => 'Blocca il vault prima di spostarlo.';

  @override
  String get relocateErrorUnsupported =>
      'Questo tipo di vault non può essere spostato.';

  @override
  String get relocateErrorSplit =>
      'I contenitori suddivisi non possono essere spostati. Unisci prima le parti.';

  @override
  String get relocateErrorNotVaultFolder =>
      'Questa cartella non contiene il file di configurazione di un vault.';

  @override
  String get relocateErrorVerifyFailed =>
      'La copia non corrispondeva all\'originale ed è stata scartata. Nulla è cambiato.';

  @override
  String get relocateErrorSwitchFailed =>
      'La copia è stata creata ma l\'app non è riuscita a passare a essa, quindi è stata rimossa. Nulla è cambiato.';

  @override
  String relocateErrorGeneric(String details) {
    return 'Impossibile spostare il vault. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'Eliminare questo vault?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '\"$name\" è archiviato nell\'app, quindi rimuoverlo lo elimina definitivamente. Non esiste un\'altra copia, a meno che tu non abbia fatto un backup.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Sposta fuori invece';

  @override
  String get deleteAppStorageVaultFailed => 'Impossibile eliminare il vault.';

  @override
  String get dateModeToModified => 'Modifica dalla data scatto';

  @override
  String get dateToModifiedNote =>
      'Imposta la data di modifica di ogni file sulla sua data di scatto. I file senza data di scatto vengono saltati. I file stessi non vengono modificati.';

  @override
  String get dashboardColumnFree => 'Spazio libero';

  @override
  String get dashboardColumnUsage => 'Utilizzo';

  @override
  String get newTabBehaviorLabel => 'All\'apertura di una nuova scheda';

  @override
  String get newTabBehaviorDuplicate => 'Duplica la scheda corrente';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Apre una copia della scheda in primo piano nella stessa posizione.';

  @override
  String get newTabBehaviorPrompt => 'Chiedi dove aprire';

  @override
  String get newTabBehaviorPromptDesc =>
      'Mostra un elenco di posizioni disponibili tra cui scegliere.';

  @override
  String get newTabBehaviorSpecificStorage => 'Apri una posizione specifica';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Apre sempre la posizione scelta sotto. Se non è possibile aprirla, ti viene chiesto cosa fare.';

  @override
  String get newTabStorageLabel => 'Posizione delle nuove schede';

  @override
  String get newTabStorageUnavailable => 'Posizione non disponibile';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Aperto in sola lettura perché Android ha concesso solo l’accesso in lettura a questo file.';

  @override
  String get mountDriveTitle => 'Mount drive';

  @override
  String get mountDriveSubtitle =>
      'Unlock a BitLocker, VeraCrypt or LUKS disk or partition';

  @override
  String get unlockDriveTitle => 'Unlock Drive';

  @override
  String reconnectDriveTitle(String label) {
    return 'Reconnect \"$label\"';
  }

  @override
  String get noDrivesDetectedTitle => 'No drives found';

  @override
  String get drivesNeedAccessNote =>
      'Alcune unità sono elencate ma non possono essere aperte. La lettura diretta di un disco richiede root o il gruppo \"disk\" su Linux, oppure i diritti di amministratore su Windows.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent% completato';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb $items da $source a $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb $items da $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb $items in $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Velocità: $speed/s';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Tempo rimanente: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Elementi rimanenti: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Elementi rimanenti: $count';
  }

  @override
  String get drawerArrangeTitle => 'Riordina il menu laterale';

  @override
  String get drawerArrangeRestore => 'Ripristina ordine predefinito';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Scegli l\'ordine di cassaforti, preferiti, archiviazione e categorie';

  @override
  String get backgroundRecordingVideoLabel => 'Registrazione video in corso';

  @override
  String get backgroundRecordingAudioLabel => 'Registrazione audio in corso';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Continua a registrare in background';

  @override
  String get backgroundRecordingReturnLabel => 'Torna al registratore';

  @override
  String get backgroundRecordingBusyMessage =>
      'Una registrazione è già in corso. Interrompila prima di avviarne un\'altra.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'Personalizza Home';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Mostra, nascondi e riordina le sezioni della pagina Home';

  @override
  String get homeArrangeRestore => 'Ripristina predefiniti';

  @override
  String get homeAllSectionsHiddenTitle => 'Nulla da mostrare nella Home';

  @override
  String get homeAllSectionsHiddenMessage =>
      'Tutte le sezioni sono nascoste. Personalizza la Home da qui o tieni premuto Home nel menu laterale.';

  @override
  String get homeBookmarksEmptyMessage => 'Nessun segnalibro ancora';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'Impossibile caricare il PDF nella sandbox sicura. Il documento non può essere visualizzato.';

  @override
  String get pdfViewerRendererCrashed =>
      'Il renderer PDF si è arrestato in modo imprevisto durante l\'elaborazione di questo documento. Il documento è stato chiuso per proteggere il tuo vault.';

  @override
  String get quickCaptureSaveTargetTitle => 'Dove vuoi salvarlo?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Vault';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Sblocca un vault e salva al suo interno.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'Archivio dell\'app';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'Nessuno sblocco necessario. Resta cifrato nell\'app finché non lo sposti in un vault.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Cartella del dispositivo';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Salvato come normale file non cifrato in $folder. Le altre app e chiunque abbia il telefono in mano possono vederlo.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'La cartella scelta non è più utilizzabile. Sceglila di nuovo nelle impostazioni di Cattura rapida.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Salvato nell\'archivio dell\'app. Spostalo in un vault quando hai tempo.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Salvato in $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => 'Salva senza sbloccare';

  @override
  String get quickCaptureInboxToggleTitle => 'Offri l\'archivio dell\'app';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Mantiene le catture cifrate nell\'app finché non hai tempo di spostarle in un vault.';

  @override
  String get quickCaptureDeviceToggleTitle =>
      'Offri una cartella del dispositivo';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Salva file non cifrati che altre app possono vedere. Solo per catture che puoi lasciare senza protezione.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'Nessuna cartella scelta';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'Non disponibile. Scegli di nuovo la cartella.';

  @override
  String get quickCaptureInboxEntryTitle => 'Catture in attesa';

  @override
  String get quickCaptureInboxEntryEmpty => 'Niente in attesa';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'In attesa di essere spostate in un vault: $count';
  }

  @override
  String get captureInboxIntro =>
      'Sono state salvate senza sbloccare un vault. Restano cifrate nell\'app finché non le sposti in un vault.';

  @override
  String get captureInboxEmpty => 'Nessuna cattura in attesa.';

  @override
  String get captureInboxMoveAll => 'Sposta tutto in un vault';

  @override
  String get captureInboxMoveOne => 'Sposta in un vault';

  @override
  String get captureInboxPhoto => 'Foto';

  @override
  String get captureInboxUnreadableTitle => 'Impossibile aprirla';

  @override
  String get captureInboxUnreadableHint =>
      'La sua chiave non esiste più, quindi può solo essere eliminata.';

  @override
  String get captureInboxDeleteTitle => 'Eliminare questa cattura?';

  @override
  String get captureInboxDeleteBody =>
      'Verrà cancellata definitivamente. L\'operazione non può essere annullata.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Spostato in $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'Impossibile spostare tutte le catture. Quelle rimaste sono ancora qui.';

  @override
  String get animatedThumbnailsLabel => 'Miniature animate';

  @override
  String get animatedThumbnailsOffOption => 'Disattivato';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF e video';

  @override
  String get quickCaptureDefaultTargetTitle => 'Al salvataggio';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Chiedi ogni volta';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Come l\'ultima volta';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Tieni premuto il pulsante ✓ per scegliere un altro posto solo per una cattura.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Salva nell\'archivio dell\'app subito dopo ogni scatto';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'Senza anteprima e senza domande: ogni foto o video concluso viene subito cifrato e salvato nell\'archivio dell\'app, così puoi continuare a scattare. Richiede l\'archivio dell\'app.';

  @override
  String get quickCaptureStashSavedToast => 'Salvato nell\'archivio dell\'app';

  @override
  String get actionVerifyHash => 'Verifica hash';

  @override
  String get actionAnalyzeDirectory => 'Analizza cartella';

  @override
  String get fileOpDiskFullKept =>
      'Disco pieno — i file già copiati sono stati mantenuti. Libera spazio, poi riprendi.';

  @override
  String get fileOpDestinationFailing =>
      'La destinazione continua a rifiutare le scritture, quindi il trasferimento è stato interrotto. I file già copiati sono stati mantenuti.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — non completato';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '$done di $total file completati';
  }

  @override
  String get transferStopLock => 'In pausa al blocco del vault';

  @override
  String get transferStopProcessEnded => 'Interrotto alla chiusura dell\'app';

  @override
  String get transferResumeButton => 'Riprendi';

  @override
  String get transferRetryFailedButton => 'Riprova i file non riusciti';

  @override
  String transferUnlockToResume(String name) {
    return 'Sblocca $name per riprendere';
  }

  @override
  String transferNamesHidden(String name) {
    return 'I nomi dei file sono nascosti finché $name non viene sbloccato';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done completati · $failed non riusciti · $pending in attesa';
  }

  @override
  String get transferFileDone => 'Completato';

  @override
  String get transferFileFailed => 'Non riuscito';

  @override
  String get transferFilePending => 'In attesa';

  @override
  String get transferFileRunning => 'Copia in corso';

  @override
  String get transferReasonSourceMissing => 'Originale non trovato';

  @override
  String get transferReasonUnreadableSource =>
      'Impossibile leggere l\'originale';

  @override
  String get transferReasonCopyFailed => 'Impossibile copiare';

  @override
  String get transferReasonDestinationWrite =>
      'Impossibile scrivere nella destinazione';

  @override
  String get transferReasonDiskFull => 'Spazio insufficiente';

  @override
  String get transferReasonParentFolder => 'Impossibile creare la sua cartella';

  @override
  String get transferReasonUnexpected => 'Errore imprevisto';

  @override
  String get transferReasonMoveFailed => 'Impossibile spostare';

  @override
  String get transferOriginalNotRemoved =>
      'Copiato, ma non è stato possibile rimuovere l\'originale';

  @override
  String get transferOriginalsKept =>
      'Gli originali vengono mantenuti finché non è stato copiato ogni file';

  @override
  String get transferFileIncomplete =>
      'File incompleto nella destinazione, sostituito quando riprendi';

  @override
  String get transferDiscardTitle => 'Scartare questo trasferimento?';

  @override
  String get transferDiscardBody =>
      'I file già copiati restano dove sono. Non verrà copiato né rimosso altro.';

  @override
  String get transferDiscardIncompleteBody =>
      'I file già copiati restano dove sono. Alcuni file nella destinazione sono incompleti e non verranno ripuliti una volta scartato questo trasferimento. Non verrà copiato né rimosso altro.';

  @override
  String get transferDiscardConfirm => 'Scarta';

  @override
  String get transferReasonSourceChanged => 'Originale modificato';

  @override
  String get transferReasonAccessDenied =>
      'Accesso all’archiviazione necessario';

  @override
  String transferStorageUnavailable(String name) {
    return '$name non è disponibile';
  }

  @override
  String get localTransferRecordsTitle =>
      'Riprendi le copie locali dopo il riavvio';

  @override
  String get localTransferRecordsSubtitle =>
      'Conserva un registro cifrato delle copie incomplete tra cartelle del dispositivo';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'Il livello 2 distrugge anche i vault nell\'archivio dell\'app';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Disattivato: i file dei vault restano sul dispositivo, ma l\'app li dimentica. Attivato: vengono anche riempiti di zeri ed eliminati. Il livello 3 li distrugge sempre.';

  @override
  String get mountAppStorageVaultTitle =>
      'Aggiungi un vault dall\'archivio dell\'app';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Trova un vault nell\'archivio dell\'app tramite la sua password';

  @override
  String get appStorageRecoverTitle => 'Vault nell\'archivio dell\'app';

  @override
  String get appStorageRecoverBody =>
      'Inserisci una password. Ogni vault nell\'archivio dell\'app che si apre con essa viene aggiunto di nuovo all\'elenco. Se non se ne apre nessuno, non succede nulla e non viene mostrato nulla.';

  @override
  String get appStorageRecoverAction => 'Trova e aggiungi vault';

  @override
  String get appStorageRecoverSearching => 'Ricerca nell\'archivio dell\'app…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'Scartare questa eliminazione?';

  @override
  String get transferDiscardDeleteBody =>
      'Gli elementi già eliminati restano eliminati. Non verrà eliminato altro.';

  @override
  String get autoSyncScheduledTitleDesktop =>
      'Run daily while the vault is unlocked';

  @override
  String get autoSyncScheduledSubtitleDesktop =>
      'Runs at the time below while this vault is unlocked and the app is open. If it is locked or the app is closed at that time, the run is skipped.';

  @override
  String get autoSyncScheduledTimeSubtitleDesktop =>
      'Your computer\'s local time. The run starts within a minute of it.';

  @override
  String get transferPickFolderAgain => 'Scegli di nuovo la cartella';

  @override
  String transferFolderAccessLost(String name) {
    return 'L’accesso a $name è andato perso. Scegli di nuovo la cartella per continuare.';
  }

  @override
  String get transferFolderNotSame =>
      'Non è la cartella in cui sono stati copiati i file.';

  @override
  String get autoSyncIncludeLabel =>
      'Sincronizza solo gli elementi corrispondenti';

  @override
  String get autoSyncIncludeHelper =>
      'Lascia vuoto per sincronizzare tutto. Un modello per riga: *.pdf seleziona quei file ovunque; Photos seleziona tutto ciò che si trova nelle cartelle con quel nome; Projects/2024 seleziona quel percorso dalla radice di sincronizzazione. L\'elenco di esclusione qui sotto ha comunque la precedenza.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Elimina i file del vault dopo l’esportazione';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Solo da vault a cartella. Un file del vault viene eliminato dopo che la copia nella cartella è confermata e il suo SHA-256 coincide. La copia nella cartella non è cifrata.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'Rimuovere i file dal vault?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'Con questa opzione attiva, ogni file che questa regola copia fuori dal vault viene eliminato dal vault dopo che la copia nella cartella è verificata con SHA-256. La copia nella cartella resta l’unica e VaultExplorer non la cifra. Continua solo se vuoi rimuovere le copie dal vault.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'Non usato mentre i file sorgente vengono eliminati dopo la copia.';

  @override
  String get transferImportPickAgain =>
      'Scegli di nuovo i file per importare il resto.';

  @override
  String get transferReasonInvalidName => 'Nome non consentito qui';

  @override
  String get transferArchiveRestart =>
      'Riparte dall’inizio. Potrebbe restare un archivio parziale.';

  @override
  String get transferExtractRestart =>
      'Riparte dall’inizio. Alcuni file potrebbero essere già estratti.';

  @override
  String get transferArchiveRemovePartial => 'Rimuovi archivio parziale';

  @override
  String get transferArchiveRemoveConfirm =>
      'Eliminare questo archivio? Era in scrittura quando l’app si è fermata e potrebbe essere incompleto.';

  @override
  String get dropImportCannotDropHere => 'Qui non è possibile rilasciare file.';

  @override
  String get sectionMessages => 'Messaggi';

  @override
  String get toastModeLabel => 'Messaggi a comparsa';

  @override
  String get toastModeAll => 'Tutti';

  @override
  String get toastModeAllDesc => 'Conferme, avvisi ed errori';

  @override
  String get toastModeProblems => 'Solo problemi';

  @override
  String get toastModeProblemsDesc => 'Avvisi ed errori';

  @override
  String get toastModeOffDesc => 'Nessuno, nemmeno gli errori';

  @override
  String get mountLocationTitle => 'Posizione di montaggio';

  @override
  String get mountLocationAutomatic => 'Automatico';

  @override
  String get mountLocationAutomaticWindows =>
      'Una lettera di unità libera, da Z: in giù';

  @override
  String get mountLocationAutomaticLinux =>
      'Una cartella nella directory dei dati dell\'app';

  @override
  String get mountLocationDriveLetter => 'Lettera di unità';

  @override
  String get mountLocationDriveLetterHint =>
      'Il primo vault riceve questa lettera; gli altri prendono le lettere libere successive';

  @override
  String get mountLocationFolder => 'Cartella';

  @override
  String get mountLocationFolderHint =>
      'Ogni vault viene montato come sottocartella propria della cartella scelta';

  @override
  String get mountFolderTitle => 'Cartella di montaggio';

  @override
  String get desktopExposeVaultWindowsTitle => 'Esponi come unità o cartella';

  @override
  String get desktopExposeVaultLinuxTitle => 'Esponi come cartella';

  @override
  String get desktopExposeVaultSubtitle =>
      'Rendi i file decifrati disponibili nel file manager di sistema mentre è sbloccata';

  @override
  String get desktopDefaultExposeTitle => 'Esponi casseforti allo sblocco';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Monta automaticamente le casseforti come unità o cartella se non personalizzato';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Monta automaticamente le casseforti come cartelle se non personalizzato';

  @override
  String get mountLocationUseGlobalDefault => 'Usa predefinito globale';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'Segue le impostazioni ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows =>
      'Automatico (da Z: a scendere)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Cartella predefinita app';

  @override
  String get mountLocationChooseFolder => 'Scegli cartella…';

  @override
  String get desktopMountActiveAtLabel => 'Montato in';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'Montaggio di sistema non disponibile: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'Esponi nel file manager';

  @override
  String get desktopExposedFolderSettingsMenu => 'Impostazioni montaggio';

  @override
  String get mirrorCacheSettingsTitle => 'Cache di archiviazione';

  @override
  String get mirrorCacheSettingsSubtitle => 'Copie temporanee di file esterni';

  @override
  String get mirrorCacheExplain =>
      'I file delle cartelle cloud e di altre cartelle esterne vengono copiati qui mentre sono in uso. Le schede SD e le unità USB vengono lette direttamente.';

  @override
  String get mirrorCacheInUseTitle => 'In uso';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used di $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Svuota cache';

  @override
  String get mirrorCacheClearSubtitle =>
      'I file vengono scaricati di nuovo quando servono';

  @override
  String mirrorCacheClearedMessage(String size) {
    return 'Liberati $size';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'Impossibile svuotare la cache';

  @override
  String get mirrorCacheLimitSection => 'Limite di dimensione';

  @override
  String get mirrorCacheLimitAuto => 'Automatico';

  @override
  String get mirrorCacheLimitAutoSubtitle => 'Si adatta allo spazio libero';

  @override
  String get mirrorCacheLoadFailed => 'Info cache non disponibili';

  @override
  String get trayMenuNewWindow => 'Nuova finestra';

  @override
  String get sectionMusicPlayer => 'Lettore musicale';

  @override
  String get useWaveformTimelineTitle => 'Timeline a forma d\'onda';

  @override
  String get useAmbientBackgroundTitle => 'Sfondo ambientale';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Colora lo sfondo dei lettori musicali con i colori della copertina.';

  @override
  String get exposureLockConflictTitle =>
      'Si blocca prima che altre app possano usarlo';

  @override
  String get exposureLockConflictMessage =>
      'Un vault impostato su «Immediatamente» si blocca nel momento in cui esci da questa app, e le altre app possono raggiungere un vault esposto solo mentre questa app è in background. «Solo blocco schermo» lo mantiene disponibile finché lo schermo non si spegne.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      'Usa «Solo blocco schermo»';

  @override
  String get exposureLockConflictKeepImmediately => 'Mantieni «Immediatamente»';

  @override
  String get exposureLockConflictHint =>
      'Impostato su «Immediatamente», questo vault si blocca appena esci dall\'app, quindi le altre app non possono usarlo. «Solo blocco schermo» lo mantiene disponibile finché lo schermo non si spegne.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Si blocca quando blocchi il computer o va in sospensione, e quando torni all\'app dopo averla lasciata';

  @override
  String get exposureLockConflictHintInherited =>
      'Questo vault segue il blocco «Immediatamente» dell\'intera app, quindi si blocca appena esci dall\'app e le altre app non possono usarlo. «Solo blocco schermo» lo mantiene disponibile finché lo schermo non si spegne.';

  @override
  String get sectionReset => 'Ripristino';

  @override
  String get eraseAppDataTitle => 'Cancella tutti i dati dell’app';

  @override
  String get eraseAppDataSubtitle =>
      'Elimina da questo computer impostazioni, password salvate ed elenco dei vault. I file dei vault restano.';

  @override
  String get eraseAppDataConfirmBody =>
      'Verranno eliminati impostazioni, blocco dell’app, password salvate ed elenco dei vault di questo account utente. I file dei vault non vengono eliminati. Chiudi prima ogni altra copia di VaultExplorer in esecuzione. Al termine l’app si chiude. L’operazione non è reversibile.';

  @override
  String get eraseAppDataConfirmAction => 'Cancella e chiudi';

  @override
  String get eraseAppDataLockFirst =>
      'Blocca tutti i vault prima di cancellare i dati dell’app.';

  @override
  String eraseAppDataFailed(String items) {
    return 'Non è stato possibile cancellare alcuni dati. Chiudi VaultExplorer e rimuovili a mano:\n$items';
  }

  @override
  String get defaultFolderSetTitle =>
      'Imposta come cartella di destinazione predefinita';

  @override
  String get defaultFolderSetSubtitle =>
      'Questa cartella verrà selezionata automaticamente la prossima volta. Puoi comunque sceglierne un’altra per una singola operazione.';

  @override
  String get defaultFolderBadge => 'Predefinita';

  @override
  String get chooseDifferentFolderButton => 'Scegli un’altra cartella';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Usa la cartella predefinita: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Rimuovi predefinita';

  @override
  String get defaultFolderUnavailableMessage =>
      'La cartella predefinita non è più disponibile. Scegli di nuovo una cartella.';

  @override
  String get defaultFolderSheetTitle => 'Cartella di destinazione';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Salva in $folder';
  }

  @override
  String get qrImportDialogTitle => 'Importa codice QR';

  @override
  String get qrImportDialogHint =>
      'Scegli un’immagine del codice QR oppure incolla uno screenshot con Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'Scegli immagine…';

  @override
  String get qrImportPasteFromClipboard => 'Incolla dagli appunti';

  @override
  String get qrImportReading => 'Lettura dell’immagine…';

  @override
  String get qrImportNoCodeFound =>
      'Nessun codice QR trovato in questa immagine. Prova con una più nitida o più grande.';

  @override
  String get qrImportUnsupportedPicture =>
      'Questo tipo di immagine non può essere letto. Usa PNG, JPEG o WebP.';

  @override
  String get qrImportClipboardEmpty =>
      'Gli appunti non contengono un’immagine.';

  @override
  String get qrImportFailed => 'Impossibile leggere questa immagine.';

  @override
  String get qrImportPictureTypes => 'Immagini';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'Da un’immagine o dagli appunti: un singolo codice o un codice QR di trasferimento di Google Authenticator';

  @override
  String get maskHideAfterTitle => 'Nascondi il vault dopo l’uscita';

  @override
  String get maskHideAfterConfirmTitle =>
      'Mantenere il vault aperto dopo l’uscita?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Chiunque usi il tuo telefono sbloccato può aprire il vault in questo periodo. Spegnere lo schermo o tenere premuto il titolo lo nasconde.';

  @override
  String get maskHideAfterConfirmButton => 'Mantieni aperto';

  @override
  String get maskHideAfterLockConflictTitle =>
      'I vault si bloccano quando esci';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'Le loro schede si chiudono appena esci dall’app, quindi resta visibile solo l’archiviazione locale. Bloccare invece i vault dopo $time?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Blocca dopo $time';
  }

  @override
  String get credentialsSectionHeader => 'Compilazione e passkey';

  @override
  String get credentialsAutofillTitle => 'Compilazione automatica';

  @override
  String get credentialsPasskeysTitle => 'Passkey';

  @override
  String get credentialsPasskeysSubtitle => 'Si imposta in Android';

  @override
  String get credentialsKeyboardTitle => 'Tastiera privata';

  @override
  String get credentialsStatusOn => 'Attivo';

  @override
  String get credentialsStatusOff => 'Disattivo';

  @override
  String get credentialsVerifyTitle => 'Verifica prima di compilare';

  @override
  String get credentialsKeyboardLettersTitle =>
      'Lettere sulla tastiera privata';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Aggiunge un tasto ABC per scrivere a mano';

  @override
  String get credentialsOpenFailed => 'Impossibile aprire le impostazioni';

  @override
  String get fieldPasskey => 'Passkey';

  @override
  String get credentialsAutoLockHint =>
      'Il blocco “Immediatamente” chiude le casseforti prima della compilazione.';

  @override
  String get authenticatorTabCodes => 'Codici';

  @override
  String get authenticatorTabItems => 'Tutti';

  @override
  String get itemsFilterAll => 'Tutti';

  @override
  String get itemsAllVaults => 'Tutte le casseforti';

  @override
  String get itemsSortRecentlyModified => 'Modificati di recente';

  @override
  String get itemsEmptyStateTitle => 'Ancora nessun elemento';

  @override
  String get itemsEmptyStateMessage =>
      'Qui compaiono accessi, note, carte e altri elementi sicuri delle casseforti aperte.';

  @override
  String get secureItemsTitle => 'Elementi sicuri';

  @override
  String get customFieldsSectionLabel => 'Campi personalizzati';

  @override
  String get addCustomField => 'Aggiungi campo personalizzato';

  @override
  String get customFieldNameLabel => 'Nome del campo';

  @override
  String get customFieldValueLabel => 'Valore';

  @override
  String get customFieldHideValue => 'Nascondi valore';

  @override
  String get customFieldNameRequired =>
      'Assegna un nome a ogni campo personalizzato.';

  @override
  String customFieldNameInUse(String name) {
    return 'Esiste già un campo chiamato \"$name\".';
  }

  @override
  String get qrResultAuthenticatorCode => 'Codice authenticator';

  @override
  String get qrResultAuthenticatorExport => 'Esportazione authenticator';

  @override
  String get qrResultAgeFile => 'File age';

  @override
  String get qrResultLink => 'Link';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'Rete Wi-Fi';

  @override
  String get qrResultContact => 'Contatto';

  @override
  String get qrResultText => 'Testo';

  @override
  String get qrActionCopyPassword => 'Copia password';

  @override
  String get qrActionSaveFile => 'Salva file';

  @override
  String get qrNeedsVault => 'Sblocca prima un vault';

  @override
  String get qrOpenFailed => 'Nessuna app può aprirlo';

  @override
  String get qrSaveFailed => 'Impossibile salvare';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Account trovati: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'Importare in «$vault»?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name salvato';
  }

  @override
  String get decryptPromptTitle => 'File cifrato';

  @override
  String get decryptPromptViewOnly => 'Solo visualizza';

  @override
  String get decryptPromptViewOnlyHint =>
      'Decifrato in memoria. Non viene creato alcun file.';

  @override
  String get decryptPromptDecryptHere => 'Decifra qui';

  @override
  String get decryptPromptDeleteEncrypted => 'Elimina poi il file cifrato';

  @override
  String get decryptPromptTooLarge =>
      'Troppo grande per visualizzarlo senza salvarlo. Usa «Decifra qui».';

  @override
  String get decryptPromptFailed => 'Impossibile decifrare il file';

  @override
  String get decryptPromptDone => 'File decifrato';

  @override
  String get otpQrWarning => 'Chi lo scansiona può generare i tuoi codici.';

  @override
  String get otpQrShow => 'Mostra';

  @override
  String get otpQrFailed => 'Impossibile creare il codice QR';

  @override
  String get additionalWebsiteLabel => 'Altro sito web';

  @override
  String get addWebsiteButton => 'Aggiungi sito web';

  @override
  String get passkeysSectionLabel => 'Passkey';

  @override
  String get passkeyRemovalHint =>
      'Le passkey rimosse vengono eliminate al salvataggio. L\'operazione non si può annullare.';

  @override
  String get attachmentsSectionLabel => 'Allegati';

  @override
  String get attachFileButton => 'Allega file';

  @override
  String attachmentsTooLarge(int limit) {
    return 'Un elemento può contenere fino a $limit MB di file.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'Impossibile leggere $name.';
  }

  @override
  String get attachmentSaveCopy => 'Salva una copia';

  @override
  String attachmentSaved(String name) {
    return '$name salvato';
  }

  @override
  String get attachmentSaveFailed => 'Impossibile salvare il file.';

  @override
  String get attachmentCopyTitle => 'Salvare una copia non cifrata?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name verrà salvato fuori dalla cassaforte, dove non è cifrato. Un file con lo stesso nome in quella cartella viene sostituito.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count allegati non sono inclusi: solo le esportazioni KeePass (.kdbx) possono contenere file.',
      one:
          '1 allegato non è incluso: solo le esportazioni KeePass (.kdbx) possono contenere file.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Passkey con cui quell’app non può accedere (tipo di chiave non supportato): $count. Conservale anche nella tua cassaforte.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Facoltativa. Lascia vuoto per esportare senza crittografia.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Codici esclusi perché questa app non li accetta: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'Mostra codici QR';

  @override
  String get passwordInterchangeQrInstructions =>
      'In Google Authenticator, scegli Trasferisci account, poi Importa account, e scansiona ogni codice.';

  @override
  String get passwordInterchangeQrFailed =>
      'Impossibile generare questo codice QR.';

  @override
  String get textEditorEditSource => 'Modifica sorgente';

  @override
  String get keyboardShortcutsTitle => 'Scorciatoie da tastiera';

  @override
  String get keyboardShortcutsSubtitle =>
      'Visualizza e riassegna le scorciatoie da tastiera';

  @override
  String get keyboardShortcutsSearchHint => 'Cerca scorciatoie o tasti';

  @override
  String get keyboardShortcutsFilterAll => 'Tutte';

  @override
  String get keyboardShortcutsResetAll => 'Ripristina tutto';

  @override
  String get keyboardShortcutsResetAllTitle =>
      'Ripristinare tutte le scorciatoie?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'Ripristina ogni scorciatoia da tastiera alla combinazione predefinita.';

  @override
  String get keyboardShortcutsResetOneTooltip => 'Ripristina predefinito';

  @override
  String get keyboardShortcutsModifiedLabel => 'Modificata';

  @override
  String get keyboardShortcutsUnboundLabel => 'Non assegnata';

  @override
  String get keyboardShortcutsFixedLabel => 'Fissa';

  @override
  String get keyboardShortcutsNoResults => 'Nessuna scorciatoia corrispondente';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rilevati $count conflitti tra scorciatoie. Riassegna o rimuovi i tasti evidenziati.',
      one:
          'Rilevato 1 conflitto tra scorciatoie. Riassegna o rimuovi il tasto evidenziato.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'In conflitto con $other';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'Premi una combinazione di tasti';

  @override
  String get keyboardShortcutsRebindHint =>
      'Premi Esc per annullare oppure usa un pulsante qui sotto per rimuovere o ripristinare.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Attuale: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'Predefinita: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Cancella';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Usa Esc';

  @override
  String get keyboardShortcutsReplaceButton => 'Sostituisci';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys è già usata da \"$action\" ($group). Sostituendola verrà rimossa da lì.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys è già usata da $others. Sostituendola verrà rimossa da lì.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'App e schede';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'Gestore file';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Visualizzatore multimediale';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Editor di testo';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'Visualizzatore PDF';

  @override
  String get keyboardShortcutsGroupComicReader => 'Lettore fumetti e libri';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Editor immagini';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Autenticatore';

  @override
  String get shortcutAppOpenSettings => 'Apri impostazioni';

  @override
  String get shortcutAppShowShortcuts => 'Mostra scorciatoie da tastiera';

  @override
  String get shortcutAppNewWindow => 'Nuova finestra';

  @override
  String get shortcutTabNew => 'Nuova scheda';

  @override
  String get shortcutTabClose => 'Chiudi scheda';

  @override
  String get shortcutTabNext => 'Scheda successiva';

  @override
  String get shortcutTabPrevious => 'Scheda precedente';

  @override
  String get shortcutTabJump => 'Vai alla scheda 1–8 / ultima scheda';

  @override
  String get shortcutBrowserBack => 'Indietro';

  @override
  String get shortcutBrowserForward => 'Avanti';

  @override
  String get shortcutBrowserUp => 'Cartella superiore';

  @override
  String get shortcutBrowserEditPath => 'Modifica percorso';

  @override
  String get shortcutBrowserSearch => 'Cerca nella cartella';

  @override
  String get shortcutBrowserRefresh => 'Aggiorna';

  @override
  String get shortcutBrowserNewFolder => 'Nuova cartella';

  @override
  String get shortcutBrowserSelectAll => 'Seleziona tutto';

  @override
  String get shortcutBrowserCopy => 'Copia';

  @override
  String get shortcutBrowserCut => 'Taglia';

  @override
  String get shortcutBrowserPaste => 'Incolla';

  @override
  String get shortcutBrowserRename => 'Rinomina';

  @override
  String get shortcutBrowserDelete => 'Elimina';

  @override
  String get shortcutBrowserOpen => 'Apri elemento selezionato';

  @override
  String get shortcutBrowserClearSelection => 'Deseleziona tutto';

  @override
  String get shortcutBrowserJumpFirst => 'Vai al primo elemento';

  @override
  String get shortcutBrowserJumpLast => 'Vai all\'ultimo elemento';

  @override
  String get shortcutBrowserArrows =>
      'Sposta selezione (tieni Maiusc per estendere)';

  @override
  String get shortcutBrowserTypeAhead => 'Vai all\'elemento per nome';

  @override
  String get shortcutBrowserTypeAheadKey => 'Digita lettere';

  @override
  String get shortcutMediaPlayPause => 'Riproduci / pausa';

  @override
  String get shortcutMediaSeekBack => 'Indietro di 5 s / immagine precedente';

  @override
  String get shortcutMediaSeekForward => 'Avanti di 5 s / immagine successiva';

  @override
  String get shortcutMediaSeekHint =>
      'Tieni Maiusc per saltare di 30 s nei video';

  @override
  String get shortcutMediaSeekBack10 => 'Indietro di 10 s';

  @override
  String get shortcutMediaSeekForward10 => 'Avanti di 10 s';

  @override
  String get shortcutMediaVolumeUp => 'Alza volume';

  @override
  String get shortcutMediaVolumeDown => 'Abbassa volume';

  @override
  String get shortcutMediaMute => 'Disattiva / riattiva audio';

  @override
  String get shortcutMediaSpeedDown => 'Riproduzione più lenta';

  @override
  String get shortcutMediaSpeedUp => 'Riproduzione più veloce';

  @override
  String get shortcutMediaJumpStart => 'Vai all\'inizio';

  @override
  String get shortcutMediaJumpEnd => 'Vai alla fine';

  @override
  String get shortcutMediaSubtitles => 'Attiva / disattiva sottotitoli';

  @override
  String get shortcutMediaAbLoop => 'Ripetizione A-B';

  @override
  String get shortcutMediaNext => 'File successivo';

  @override
  String get shortcutMediaPrevious => 'File precedente';

  @override
  String get shortcutMediaCopyImage => 'Copia immagine negli appunti';

  @override
  String get shortcutMediaRotate => 'Ruota di 90°';

  @override
  String get shortcutMediaFileInfo => 'Info file';

  @override
  String get shortcutMediaBookmark => 'Segnalibro';

  @override
  String get shortcutMediaThumbnails => 'Carosello miniature';

  @override
  String get shortcutMediaOpenWith => 'Apri con app';

  @override
  String get shortcutMediaRename => 'Rinomina';

  @override
  String get shortcutMediaDelete => 'Elimina';

  @override
  String get shortcutMediaToggleUi => 'Mostra / nascondi controlli';

  @override
  String get shortcutMediaFullscreen => 'Schermo intero';

  @override
  String get shortcutMediaClose => 'Chiudi carosello / visualizzatore';

  @override
  String get shortcutMediaJumpPercent => 'Vai allo 0%–90% del video';

  @override
  String get shortcutEditorSave => 'Salva';

  @override
  String get shortcutEditorFind => 'Trova';

  @override
  String get shortcutEditorFindNext => 'Trova successivo (testo formattato)';

  @override
  String get shortcutEditorFindPrevious =>
      'Trova precedente (testo formattato)';

  @override
  String get shortcutEditorGoToLine => 'Vai alla riga';

  @override
  String get shortcutEditorUndo => 'Annulla';

  @override
  String get shortcutEditorRedo => 'Ripeti';

  @override
  String get shortcutEditorSelectAll => 'Seleziona tutto';

  @override
  String get shortcutEditorToggleComment => 'Attiva / disattiva commento';

  @override
  String get shortcutEditorWordWrap => 'A capo automatico';

  @override
  String get shortcutEditorMoveLineUp => 'Sposta riga in su';

  @override
  String get shortcutEditorMoveLineDown => 'Sposta riga in giù';

  @override
  String get shortcutEditorIndent => 'Aumenta rientro';

  @override
  String get shortcutEditorOutdent => 'Riduci rientro';

  @override
  String get shortcutEditorCloseTab => 'Chiudi scheda';

  @override
  String get shortcutEditorNextTab => 'Scheda successiva';

  @override
  String get shortcutEditorPreviousTab => 'Scheda precedente';

  @override
  String get shortcutPdfFind => 'Trova';

  @override
  String get shortcutPdfFindNext => 'Trova successivo';

  @override
  String get shortcutPdfFindPrevious => 'Trova precedente';

  @override
  String get shortcutPdfPrint => 'Stampa';

  @override
  String get shortcutPdfZoomIn => 'Ingrandisci';

  @override
  String get shortcutPdfZoomOut => 'Riduci';

  @override
  String get shortcutPdfFitZoom => 'Adatta alla finestra';

  @override
  String get shortcutPdfCopy => 'Copia selezione';

  @override
  String get shortcutPdfSelectAll => 'Seleziona tutto';

  @override
  String get shortcutPdfPageNext => 'Schermata successiva';

  @override
  String get shortcutPdfPagePrevious => 'Schermata precedente';

  @override
  String get shortcutPdfFirstPage => 'Prima pagina';

  @override
  String get shortcutPdfLastPage => 'Ultima pagina';

  @override
  String get shortcutPdfScroll => 'Scorri verticalmente';

  @override
  String get shortcutPdfPanOrTurn => 'Sposta o gira pagina';

  @override
  String get shortcutPdfClose => 'Chiudi ricerca o visualizzatore';

  @override
  String get shortcutComicNextPage => 'Pagina successiva';

  @override
  String get shortcutComicPreviousPage => 'Pagina precedente';

  @override
  String get shortcutComicScrollDown => 'Scorri in basso';

  @override
  String get shortcutComicScrollUp => 'Scorri in alto';

  @override
  String get shortcutComicFirstPage => 'Prima pagina';

  @override
  String get shortcutComicLastPage => 'Ultima pagina';

  @override
  String get shortcutComicTurnDirection =>
      'Gira pagina (segue la direzione di lettura)';

  @override
  String get shortcutComicClose => 'Chiudi lettore';

  @override
  String get shortcutImageEditorUndo => 'Annulla';

  @override
  String get shortcutImageEditorSave => 'Salva';

  @override
  String get shortcutImageEditorClose => 'Annulla strumento o chiudi';

  @override
  String get shortcutAuthSearch => 'Attiva ricerca';

  @override
  String get shortcutAuthRefresh => 'Aggiorna';

  @override
  String get rootFolderFull =>
      'La cartella principale è piena, anche se c’è ancora spazio libero. Elimina alcuni file o spostali in una sottocartella, quindi riprova.';

  @override
  String get externalReadCompatTitle => 'Modalità compatibilità app esterne';

  @override
  String get externalReadCompatSubtitle =>
      'Risolve schermate nere o errori di riproduzione nelle app esterne sui dispositivi in cui lo streaming non funziona. Apertura più lenta: decifra prima l’intero file, richiede spazio libero pari alla dimensione del file + 256 MB e scrive una copia temporanea scollegata nell’archiviazione privata dell’app (eliminata al blocco del vault).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'Impossibile aggiornare la modalità compatibilità app esterne';

  @override
  String get externalReadPrepareTitle => 'Preparazione del file…';

  @override
  String get externalReadPrepareStarting => 'Preparazione…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done di $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Annullamento…';

  @override
  String get externalReadCacheTitle => 'Copie temporanee';

  @override
  String get externalReadCacheSubtitle =>
      'Cancella le copie nella cache anche mentre i vault restano sbloccati. Le app esterne che ne stanno leggendo una si interromperanno e dovranno riaprirla.';

  @override
  String get externalReadCacheClearButton => 'Cancella';

  @override
  String get externalReadCacheLoadFailed => 'Utilizzo non disponibile';

  @override
  String get textEditorDefaultEncodingLabel => 'Codifica predefinita';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Usata per i file senza BOM che non sono in UTF-8 valido';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '$encoding non è supportata su questa piattaforma; verrà usata UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => 'Cerca codifiche…';
}
