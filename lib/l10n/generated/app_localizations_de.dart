// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'USB-Verbindungshinweis anzeigen';

  @override
  String get usbAttachPromptSubtitle =>
      'Android-Hinweis beim Anschließen eines USB-Laufwerks anzeigen. „USB-Laufwerk einbinden“ funktioniert auch bei deaktivierter Option.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'Die USB-Verbindungseinstellung konnte nicht geändert werden.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get search => 'Suchen';

  @override
  String get goBack => 'Zurück';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Zu Seite gehen';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Seitenzahl (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Seite';

  @override
  String get pdfViewerGoButton => 'Los';

  @override
  String get pdfViewerPrintTooltip => 'Dokument drucken';

  @override
  String get pdfViewerPrintFailed => 'Drucken fehlgeschlagen';

  @override
  String get pdfViewerLoadingDocument => 'Dokument wird geladen…';

  @override
  String get pdfViewerCannotOpenTitle => 'PDF kann nicht geöffnet werden';

  @override
  String get pdfViewerEditUnavailable =>
      'Bearbeitung ist für dieses Dokument nicht verfügbar';

  @override
  String get paste => 'Einfügen';

  @override
  String get clear => 'Leeren';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — Tippen für Details, lange drücken zum Einfügen';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — Zwischenablage-Details';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Quelle: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Tresor';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count weitere Elemente',
      one: '+1 weiteres Element',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Erweiterte Parameter';

  @override
  String get encryptionAlgorithmLabel => 'Verschlüsselungsalgorithmus';

  @override
  String get hashAlgorithmLabel => 'Hash-Algorithmus';

  @override
  String get clipboardVerbCopying => 'Wird kopiert';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' aus \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste => 'Container zum Einfügen öffnen';

  @override
  String get keyfilesOptionalLabel => 'Schlüsseldateien (optional)';

  @override
  String get addFile => 'Datei hinzufügen';

  @override
  String get noKeyfilesAttached => 'Keine Schlüsseldateien angehängt';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übertragungen',
      one: '1 Übertragung',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel =>
      'Miniaturansicht-Größe (Auflösung)';

  @override
  String get jpegCompressionQualityLabel => 'JPEG-Kompressionsqualität';

  @override
  String get done => 'Fertig';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get couldNotPickKeyfiles =>
      'Schlüsseldateien konnten nicht ausgewählt werden';

  @override
  String get filesystemLabelEncryptedVault => 'diesem verschlüsselten Tresor';

  @override
  String get filesystemLabelThisContainer => 'diesem Container';

  @override
  String get nounFile => 'Datei';

  @override
  String get nounFolder => 'Ordner';

  @override
  String get nounFileCapitalized => 'Datei';

  @override
  String get nounFolderCapitalized => 'Ordner';

  @override
  String get unitBytes => 'Bytes';

  @override
  String get unitCharacters => 'Zeichen';

  @override
  String get validationEmptyName => 'Der Name darf nicht leer sein.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '„$name“ ist reserviert und kann nicht als $noun-Name verwendet werden.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '„$char“ an Position $position ist auf $fsLabel nicht erlaubt.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'Position $position: Steuerzeichen (Code $code) auf $fsLabel nicht erlaubt.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '„$name“ ist auf $fsLabel ein reservierter Gerätename (CON, PRN, AUX, NUL, COM0–9, LPT0–9), mit oder ohne Erweiterung.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return '$noun-Namen dürfen auf $fsLabel nicht mit einem Leerzeichen enden';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return '$noun-Namen dürfen auf $fsLabel nicht mit einem \".\" enden';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'Dieser Name ist $length $unit lang; $fsLabel erlaubt maximal $maxLength $unit pro $noun-Name.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'Der vollständige Pfad ist $length Zeichen lang; $fsLabel erlaubt maximal $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'Ein $noun mit dem Namen \"$name\" existiert hier bereits.';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'Ein $existingNoun mit dem Namen \"$name\" existiert hier bereits — er kann sich den Namen nicht mit einem $candidateNoun teilen.';
  }

  @override
  String get readOnlyContainerWarning =>
      'Dieser Container ist schreibgeschützt eingebunden.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Verstecktes Volume schützen';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Schäden durch Schreibvorgänge auf das äußere Volume verhindern';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente löschen?',
      one: '1 Element löschen?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'Diese Elemente und alle Ordnerinhalte werden endgültig gelöscht.';

  @override
  String get deleteFilesWarning =>
      'Diese Elemente werden endgültig aus dem Volume gelöscht.';

  @override
  String get delete => 'Löschen';

  @override
  String get remove => 'Entfernen';

  @override
  String get create => 'Erstellen';

  @override
  String get rename => 'Umbenennen';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente umbenennen',
      one: '1 Element umbenennen',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'Neuer Ordner';

  @override
  String get newTextFileTitle => 'Neue Textdatei';

  @override
  String get folderNameHint => 'Ordnername';

  @override
  String get filenameHint => 'dateiname.txt';

  @override
  String get newNameHint => 'Neuer Name';

  @override
  String get baseNameHint => 'Basisname';

  @override
  String couldntCreateItem(String name) {
    return '\"$name\" konnte nicht erstellt werden — prüfen Sie, ob der Container noch eingebunden ist';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return '\"$name\" konnte nicht umbenannt werden — möglicherweise existiert bereits ein Element mit diesem Namen';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente konnten nicht umbenannt werden: $reason',
      one: '1 Element konnte nicht umbenannt werden: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente konnten nicht umbenannt werden',
      one: '1 Element konnte nicht umbenannt werden',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Geben Sie eine gültige versteckte Größe größer als 0 ein';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'Die Größe des versteckten Volumes muss kleiner als die des äußeren Volumes sein';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'Die Größe des versteckten Volumes ist für diese Containergröße zu groß';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'Ein verstecktes Volume benötigt ein eigenes Passwort oder eine eigene Schlüsseldatei.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'Die Zugangsdaten des versteckten Volumes (Passwort, PIM, Schlüsseldateien) dürfen nicht mit denen des äußeren Volumes übereinstimmen.';

  @override
  String get vaultItemTypePassword => 'Passwort';

  @override
  String get vaultItemTypePaymentCard => 'Zahlungskarte';

  @override
  String get vaultItemTypeIdentity => 'Identität';

  @override
  String get vaultItemTypeSecureNote => 'Sichere Notiz';

  @override
  String get vaultItemTypeBankAccount => 'Bankkonto';

  @override
  String get vaultItemTypeSoftwareLicense => 'Softwarelizenz';

  @override
  String get fieldUsernameEmail => 'Benutzername / E-Mail';

  @override
  String get fieldPassword => 'Passwort';

  @override
  String get fieldWebsiteUrl => 'Website-URL';

  @override
  String get fieldTotpSecret => 'TOTP-Geheimnis (2FA)';

  @override
  String get fieldNotes => 'Notizen';

  @override
  String get fieldCardholderName => 'Name des Karteninhabers';

  @override
  String get fieldCardNumber => 'Kartennummer';

  @override
  String get fieldExpiryMMYY => 'Ablaufdatum (MM/JJ)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'Ausstellende Bank';

  @override
  String get fieldFullName => 'Vollständiger Name';

  @override
  String get fieldDateOfBirth => 'Geburtsdatum';

  @override
  String get fieldNationality => 'Staatsangehörigkeit';

  @override
  String get fieldPassportNumber => 'Reisepassnummer';

  @override
  String get fieldPassportExpiry => 'Reisepass-Ablaufdatum';

  @override
  String get fieldNationalIdSsn =>
      'Personalausweis / Sozialversicherungsnummer';

  @override
  String get fieldDriversLicense => 'Führerschein';

  @override
  String get fieldAddress => 'Adresse';

  @override
  String get fieldPhone => 'Telefon';

  @override
  String get fieldEmail => 'E-Mail';

  @override
  String get fieldNote => 'Notiz';

  @override
  String get fieldBankName => 'Bankname';

  @override
  String get fieldAccountHolder => 'Kontoinhaber';

  @override
  String get fieldAccountNumber => 'Kontonummer';

  @override
  String get fieldRoutingSortCode => 'Bankleitzahl';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Kontotyp';

  @override
  String get fieldProductName => 'Produktname';

  @override
  String get fieldLicenseKey => 'Lizenzschlüssel';

  @override
  String get fieldRegisteredTo => 'Registriert auf';

  @override
  String get fieldPurchaseDate => 'Kaufdatum';

  @override
  String get fieldExpiryRenewalDate => 'Ablauf-/Verlängerungsdatum';

  @override
  String get fieldDownloadUrl => 'Download-URL';

  @override
  String get fieldRegistrationEmail => 'Registrierungs-E-Mail';

  @override
  String get titleRequired => 'Titel ist erforderlich';

  @override
  String newTypeTitle(String typeLabel) {
    return 'Neu: $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return '$title bearbeiten';
  }

  @override
  String get save => 'Speichern';

  @override
  String typeNameHint(String typeLabel) {
    return '$typeLabel-Name';
  }

  @override
  String get titleSectionLabel => 'Titel';

  @override
  String get fieldsSectionLabel => 'Felder';

  @override
  String get encryptedStorageHint =>
      'Alle Felder werden verschlüsselt im Container gespeichert.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel kopiert';
  }

  @override
  String get copy => 'Kopieren';

  @override
  String get failedToSaveCheckMounted =>
      'Speichern fehlgeschlagen — prüfen Sie, ob der Container noch eingebunden ist';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discardChangesMessage =>
      'Ihre nicht gespeicherten Änderungen gehen verloren.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get deleteItemTitle => 'Element löschen?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\" wird dauerhaft aus dem Tresor gelöscht.';
  }

  @override
  String get removeFromBookmarks => 'Aus Lesezeichen entfernen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label in die Zwischenablage kopiert';
  }

  @override
  String get noFieldsFilledIn =>
      'Keine Felder ausgefüllt.\nTippen Sie auf Bearbeiten, um Details hinzuzufügen.';

  @override
  String get sectionLabelDetails => 'Details';

  @override
  String get sectionLabelInfo => 'Info';

  @override
  String get metaLabelType => 'Typ';

  @override
  String get metaLabelCreated => 'Erstellt';

  @override
  String get metaLabelModified => 'Geändert';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return '$fieldLabel kopieren';
  }

  @override
  String get readOnlyCantAddItemsTooltip =>
      'Schreibgeschützt — Elemente können nicht hinzugefügt werden';

  @override
  String get extractArchive => 'Archiv extrahieren';

  @override
  String get verbArchive => 'Archivieren';

  @override
  String get verbArchived => 'Archiviert';

  @override
  String get verbExtracted => 'Extrahiert';

  @override
  String get verbArchiving => 'Wird archiviert';

  @override
  String get verbExtracting => 'Wird extrahiert';

  @override
  String get fileOpExtractingArchive => 'Archiv wird extrahiert…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return '$name wird extrahiert…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Wird archiviert… ($bytes)';
  }

  @override
  String get newItemTooltip => 'Neues Element';

  @override
  String get camera => 'Kamera';

  @override
  String get importFiles => 'Dateien importieren';

  @override
  String get importFolder => 'Ordner importieren';

  @override
  String get secureItem => 'Sicheres Element';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archiv-Explorer';

  @override
  String get archiveExplorerPermissionTitle => 'Speicherzugriff erforderlich';

  @override
  String get archiveExplorerGrantAccess => 'Zugriff gewähren';

  @override
  String get fileAssocInAppTextEditor => 'Interner Text-Editor';

  @override
  String get fileAssocInAppMediaViewer => 'Interner Medienbetrachter';

  @override
  String fileAssocAppPrefix(String name) {
    return 'App: $name';
  }

  @override
  String get fileAssocExternalApp => 'Externe App';

  @override
  String get appSettingsTitle => 'App-Einstellungen';

  @override
  String get sectionSecurityPrivacy => 'Sicherheit & Datenschutz';

  @override
  String get sectionAppearanceInterface => 'Erscheinungsbild & Oberfläche';

  @override
  String get sectionVaultFileHandling => 'Tresor- & Dateiverwaltung';

  @override
  String get masterPasswordTitle => 'Master-Passwort';

  @override
  String get masterPasswordActiveSubtitle => 'Aktiv — zum Entfernen umschalten';

  @override
  String get newPasswordLabel => 'Neues Passwort';

  @override
  String get masterPasswordFieldLabel => 'Master-Passwort';

  @override
  String get confirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get setPassword => 'Passwort festlegen';

  @override
  String get biometricUnlockTitle => 'Biometrische Entsperrung';

  @override
  String get autoLockContainersTitle => 'Container automatisch sperren';

  @override
  String get autoLockContainersSubtitle =>
      'Geöffnete Tresore nach Inaktivität automatisch sperren';

  @override
  String get autoLockTimeoutLabel => 'Zeitlimit für automatische Sperre';

  @override
  String get immediately => 'Sofort';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'Benutzerdefiniert…';

  @override
  String get customDurationDialogTitle => 'Benutzerdefinierte Dauer';

  @override
  String get sessionOnlyVaultsTitle => 'Tresorliste nicht speichern';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Hinzugefügte oder geöffnete Tresore nur bis zum Schließen der App behalten; nichts, was sie identifiziert, wird auf die Festplatte geschrieben';

  @override
  String get closeToTrayTitle => 'In den Infobereich schließen';

  @override
  String get closeToTraySubtitle =>
      'Beim Schließen des Fensters wird die App im Infobereich ausgeblendet, statt beendet zu werden. Zum Beenden das Menü des Symbols verwenden.';

  @override
  String get trayMenuShow => 'VaultExplorer anzeigen';

  @override
  String get trayMenuQuit => 'Beenden';

  @override
  String get blockScreenshotsTitle => 'Screenshots blockieren';

  @override
  String get blockScreenshotsSubtitle =>
      'Screenshots verhindern und Vorschau in letzten Apps ausblenden';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Screenshots und Bildschirmaufnahmen verhindern';

  @override
  String get scramblePinPadTitle => 'PIN-Tasten mischen';

  @override
  String get scramblePinPadSubtitle =>
      'Ziffern bei der PIN-Eingabe zum Entsperren zufällig anordnen';

  @override
  String get hidePatternTraceTitle => 'Musterspur ausblenden';

  @override
  String get hidePatternTraceSubtitle =>
      'Beim Zeichnen des Entsperrmusters keine Linien und Punkte anzeigen';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Container im Hintergrund geöffnet halten';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'Schlüssel bleiben bis zum Sperren im Speicher.';

  @override
  String get lightModeTitle =>
      'Leichtmodus (Speicher im Hintergrund freigeben)';

  @override
  String get lightModeSubtitle =>
      'Gibt Speicher frei, indem die Oberfläche der App geschlossen wird, sobald sie die gewählte Zeit im Hintergrund war. Das erneute Öffnen dauert einen Moment, und nicht gespeicherte Änderungen gehen verloren.';

  @override
  String get lightModeDelayLabel => 'Oberfläche schließen nach';

  @override
  String get lightModeStatusReady =>
      'Bereit: Die Oberfläche wird nach der gewählten Zeit im Hintergrund geschlossen.';

  @override
  String get lightModeStatusScreenLock =>
      'Nicht aktiv: Ein entsperrter Tresor sperrt sich nach einer Zeit ohne Aktivität selbst, wofür die Oberfläche nötig ist. Sein automatisches Schließen muss auf „Nie“ oder „Nur Bildschirmsperre“ stehen, oder die allgemeine automatische Sperre auf „Nur Bildschirmsperre“ oder „Sofort“.';

  @override
  String get lightModeStatusKeepRunning =>
      'Nicht aktiv: „Container im Hintergrund geöffnet halten“ aktivieren (oder einen Tresor mit anderen Apps teilen), damit entsperrte Tresore verfügbar bleiben.';

  @override
  String get lightModeStatusUsb => 'Nicht aktiv: Ein USB-Tresor ist entsperrt.';

  @override
  String get lightModeStatusBusy =>
      'Gerade nicht aktiv: Ein Dateivorgang, eine Medienwiedergabe oder eine Aufnahme läuft.';

  @override
  String get memoryProfileTitle => 'Speichernutzung';

  @override
  String get memoryProfileSubtitle =>
      'Niedrigere Stufen geben Speicher frei, laden Bilder aber häufiger neu. Automatisch wählt eine Stufe passend zum Gerät.';

  @override
  String get memoryProfileAuto => 'Automatisch';

  @override
  String get memoryProfileLow => 'Niedrig';

  @override
  String get memoryProfileBalanced => 'Ausgewogen';

  @override
  String get memoryProfileHigh => 'Hoch';

  @override
  String get notificationPermissionDeniedMessage =>
      'Benachrichtigungsberechtigung verweigert. Tresore bleiben geöffnet, aber ohne Benachrichtigung.';

  @override
  String get discreteModeTitle => 'Tarnmodus';

  @override
  String get discreteModeActiveSubtitle =>
      'Aktiv — die App erscheint derzeit als \"Archiv-Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'Diese App auf dem Startbildschirm als Zip-Archiv-Browser tarnen';

  @override
  String get enableDiscreteModeTitle => 'Tarnmodus aktivieren?';

  @override
  String get disableDiscreteModeTitle => 'Tarnmodus deaktivieren?';

  @override
  String get enableDiscreteModeMessage =>
      'Symbol und Name der App ändern sich zu „Archiv-Explorer“, einem ZIP-Browser und -Entpacker.\n\nZum Öffnen des Tresors den Titel 2 Sekunden lang gedrückt halten.';

  @override
  String get disableDiscreteModeMessage =>
      'Symbol und Name wechseln zurück zu „Vault Explorer“.';

  @override
  String get enable => 'Aktivieren';

  @override
  String get disable => 'Deaktivieren';

  @override
  String get discreteModeEnabledSnack =>
      'Tarnmodus aktiviert. Die App wird geschlossen — über das neue Symbol erneut öffnen.';

  @override
  String get discreteModeDisabledSnack =>
      'Tarnmodus deaktiviert. Die App wird geschlossen — über das neue Symbol erneut öffnen.';

  @override
  String get failedToChangeDiscreteMode =>
      'Tarnmodus konnte nicht geändert werden';

  @override
  String get cacheDerivedKeysTitle =>
      'Abgeleitete Schlüssel standardmäßig zwischenspeichern';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Abgeleitetes Schlüsselmaterial im Keystore speichern für schnellere Entsperrung';

  @override
  String get appThemeLabel => 'App-Design';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get lightTheme => 'Helles Design';

  @override
  String get darkTheme => 'Dunkles Design';

  @override
  String get useMaterialYouTitle => 'Material You verwenden';

  @override
  String get useMaterialYouSubtitle =>
      'App-Farben an Ihr Hintergrundbild anpassen (Android 12+)';

  @override
  String get sortContainersByLabel => 'Container sortieren nach';

  @override
  String get autoOpenOnUnlockTitle => 'Automatisch öffnen nach Entsperrung';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Nach dem Entsperren eines Tresors automatisch öffnen';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Nur Tresor entsperren und auf dem Dashboard bleiben';

  @override
  String get enableJsHtmlTitle => 'JavaScript im HTML-Betrachter aktivieren';

  @override
  String get jsEnabledSubtitle =>
      'JavaScript für lokale HTML-Dateien aktiviert';

  @override
  String get jsDisabledSubtitle =>
      'JavaScript für lokale HTML-Dateien deaktiviert';

  @override
  String get fastStorageAccessTitle => 'Schneller Speicherzugriff';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'Zugriff auf alle Dateien gewährt (maximale Geschwindigkeit)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Gewähren Sie in den Systemeinstellungen Zugriff auf alle Dateien für optimale Geschwindigkeit';

  @override
  String get showStorageLocationsTitle =>
      'Speicherorte in der Seitenleiste anzeigen';

  @override
  String get showStorageLocationsSubtitle =>
      'Lokalen Speicher und hinzugefügte Orte anzeigen. Lokaler Speicher benötigt Zugriff auf alle Dateien.';

  @override
  String get localStorageCardTitle => 'Lokaler Speicher';

  @override
  String get enableFastStorageAccessTitle =>
      'Schnellen Speicherzugriff aktivieren';

  @override
  String get enableFastStorageAccessMessage =>
      '„Zugriff auf alle Dateien“ ermöglicht direkte Dateioperationen und beschleunigt Ordner-Tresore.';

  @override
  String get disableStorageAccessTitle => 'Speicherzugriff deaktivieren';

  @override
  String get disableStorageAccessMessage =>
      'Android verlangt, „Zugriff auf alle Dateien“ in den Systemeinstellungen zu deaktivieren. Einstellungen öffnen?';

  @override
  String get enableStoragePermissionLegacyTitle => 'Speicherzugriff erlauben';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'Die Speicherberechtigung ermöglicht direkte Dateioperationen und beschleunigt Ordner-Tresore. Android bittet um Bestätigung.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android verlangt, die Speicherberechtigung in den Systemeinstellungen zu deaktivieren. Einstellungen öffnen?';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get useThisPasswordButton => 'Dieses Passwort verwenden';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Passwort-Generator';

  @override
  String get androidFileProviderTitle => 'Android-Dateianbieter';

  @override
  String get androidFileProviderSubtitle =>
      'Neue Container standardmäßig für die Android-Dateiauswahl freigeben';

  @override
  String get thumbnailCachingDefaultLabel =>
      'Miniaturansicht-Zwischenspeicherung (Standard)';

  @override
  String get thumbnailQualityDefaultLabel =>
      'Miniaturansicht-Qualität (Standard)';

  @override
  String get fileAssociationsHeader => 'Dateizuordnungen';

  @override
  String get noFileAssociationsYet => 'Keine gespeicherten Dateizuordnungen.';

  @override
  String get defaultActionsHeader =>
      'Standardaktionen beim Öffnen nicht standardmäßiger Dateien:';

  @override
  String get removeAssociationTooltip => 'Zuordnung entfernen';

  @override
  String get sectionBackupRestore => 'Sicherung';

  @override
  String get exportSettingsTitle => 'Einstellungen exportieren';

  @override
  String get exportSettingsSubtitle =>
      'App-, Dateimanager-, Mediaplayer- und Texteditor-Einstellungen in einer Datei speichern. Skins optional.';

  @override
  String get importSettingsTitle => 'Einstellungen importieren';

  @override
  String get importSettingsSubtitle =>
      'App-, Dateimanager-, Mediaplayer- und Texteditor-Einstellungen aus einer Datei wiederherstellen';

  @override
  String get importSettingsConfirmTitle => 'Einstellungen importieren?';

  @override
  String get importSettingsConfirmMessage =>
      'Ersetzt die App-Einstellungen. Skins und Layout bleiben erhalten. Nicht rückgängig zu machen.';

  @override
  String get exportSettingsOnlyTitle => 'Nur Einstellungen';

  @override
  String get exportSettingsOnlySubtitle =>
      'App-, Dateimanager-, Mediaplayer- und Texteditor-Einstellungen';

  @override
  String get exportSettingsWithSkinsTitle => 'Einstellungen und Skins';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'Speichert auch Ihre eigenen App-Skins';

  @override
  String get importSettingsConfirmFullMessage =>
      'Ersetzt App-, Dateimanager-, Mediaplayer- und Texteditor-Einstellungen samt Layout. Skins bleiben erhalten. Nicht rückgängig zu machen.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Ersetzt App-, Dateimanager-, Mediaplayer- und Texteditor-Einstellungen samt Layout und fügt die Skins dieser Datei hinzu. Vorhandene Skins werden ersetzt. Nicht rückgängig zu machen.';

  @override
  String get exportSettingsSuccessMessage => 'Einstellungen exportiert';

  @override
  String get importSettingsSuccessMessage => 'Einstellungen importiert';

  @override
  String get exportSettingsErrorMessage =>
      'Einstellungen konnten nicht exportiert werden';

  @override
  String get importSettingsInvalidFileMessage =>
      'Diese Datei ist kein gültiger Einstellungsexport';

  @override
  String get sectionDebug => 'Debug';

  @override
  String get debugLoggingTitle => 'Debug-Protokollierung';

  @override
  String get debugLoggingSubtitle =>
      'Detaillierte Diagnoseprotokolle für Containervorgänge aufzeichnen';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => 'Geräteprotokolle anzeigen und speichern';

  @override
  String logcatSavedMessage(String path) {
    return 'Protokoll gespeichert unter $path';
  }

  @override
  String get logcatSaveErrorMessage =>
      'Protokoll konnte nicht gespeichert werden';

  @override
  String get logcatCopiedMessage => 'Protokoll in die Zwischenablage kopiert';

  @override
  String get logcatUnavailableMessage =>
      'Logcat ist auf diesem Gerät nicht verfügbar';

  @override
  String get logcatEmptyMessage => 'Warten auf Protokollzeilen…';

  @override
  String get logcatClearTooltip => 'Protokoll leeren';

  @override
  String get logcatSaveTooltip => 'Protokoll speichern';

  @override
  String get logcatFilterAppOnly => 'Nur App';

  @override
  String get logcatFilterAll => 'Alle Protokolle';

  @override
  String get logcatSearchHint => 'Protokolle durchsuchen…';

  @override
  String get logcatClearedMessage => 'Protokolle gelöscht';

  @override
  String get logcatCopyTooltip => 'Protokoll kopieren';

  @override
  String get retryButton => 'Wiederholen';

  @override
  String get aboutAppTitle => 'Über VaultExplorer';

  @override
  String get failedToSaveSettings =>
      'Einstellungen konnten nicht gespeichert werden';

  @override
  String get masterPasswordSetSnack => 'Master-Passwort festgelegt';

  @override
  String get passwordCannotBeEmpty => 'Passwort darf nicht leer sein';

  @override
  String get atLeast4CharsRequired => 'Mindestens 4 Zeichen erforderlich';

  @override
  String get passwordsDoNotMatch => 'Passwörter stimmen nicht überein';

  @override
  String get failedToHashPassword =>
      'Passwort-Hash konnte nicht erstellt werden — bitte erneut versuchen';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get biometricNotAvailable =>
      'Biometrie auf diesem Gerät nicht verfügbar';

  @override
  String get biometricsChangedFallbackMessage =>
      'Die Geräte-Biometrie hat sich geändert, die biometrische Entsperrung wurde deaktiviert. Passwort verwenden.';

  @override
  String get unlockVaultExplorerReason => 'VaultExplorer entsperren';

  @override
  String biometricErrorWithCode(String code) {
    return 'Biometrie-Fehler: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds Sekunden',
      one: '1 Sekunde',
    );
    return 'Zu viele fehlgeschlagene Versuche. Erneut versuchen in $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt => 'Geben Sie Ihr Master-Passwort ein';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts fehlgeschlagenen Versuchen',
      one: '1 fehlgeschlagenem Versuch',
    );
    return 'Falsches Passwort. Gesperrt für ${seconds}s nach $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts fehlgeschlagene Versuche',
      one: '1 fehlgeschlagener Versuch',
    );
    return 'Falsches Passwort ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle =>
      'Geben Sie Ihr Master-Passwort ein, um fortzufahren';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Master-Passwort';

  @override
  String get unlock => 'Entsperren';

  @override
  String get connectAtLeast4Dots => 'Mindestens 4 Punkte verbinden';

  @override
  String get patternsDontMatch =>
      'Muster stimmen nicht überein — bitte erneut versuchen';

  @override
  String get drawUnlockPatternTitle => 'Entsperrmuster zeichnen';

  @override
  String get confirmPatternTitle => 'Bestätigen Sie Ihr Muster';

  @override
  String get drawSamePatternAgain => 'Zeichnen Sie das gleiche Muster erneut';

  @override
  String get enterAtLeast4Digits => 'Mindestens 4 Ziffern eingeben';

  @override
  String get pinsDontMatch => 'PINs stimmen nicht überein — erneut versuchen';

  @override
  String get createUnlockPinTitle => 'Entsperr-PIN erstellen';

  @override
  String get confirmPinTitle => 'PIN bestätigen';

  @override
  String get enterSamePinAgain => 'Denselben PIN erneut eingeben';

  @override
  String get enterUnlockPinTitle => 'Entsperr-PIN eingeben';

  @override
  String get noPinConfiguredMessage =>
      'Kein PIN konfiguriert. Bitte Passwort manuell eingeben.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Zu viele Fehlversuche. Gesperrt für ${seconds}s.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Sichere Anmeldedaten werden eingerichtet. Einmal manuell entsperren, um den PIN-Zugriff zu erlauben.';

  @override
  String get setPinButton => 'PIN festlegen';

  @override
  String get changePinButton => 'PIN ändern';

  @override
  String get pinSetupRequiredBeforeSaving =>
      'Richten Sie vor dem Speichern einen PIN ein.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'Richten Sie oben vor dem Speichern einen PIN ein.';

  @override
  String get verifyPinTitle => 'PIN überprüfen';

  @override
  String get incorrectPinError => 'Falscher PIN';

  @override
  String get moreOptionsTooltip => 'Weitere Optionen';

  @override
  String get containerAlreadyMounted =>
      'Dieser Container ist bereits eingebunden.';

  @override
  String get noVaultFolderFormatDetected =>
      'Weder masterkey.cryptomator noch gocryptfs.conf oder cryfs.config in diesem Ordner.';

  @override
  String get savedContainerSettingsNotFound =>
      'Gespeicherte Einstellungen für diesen Container konnten nicht gefunden werden.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'Der Containerspeicherort konnte nicht aktualisiert werden: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'Dateiauswahl fehlgeschlagen: $error';
  }

  @override
  String get passwordOrKeyfilesRequired =>
      'Passwort oder Schlüsseldateien erforderlich';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Falsches Passwort oder ungültiger Tresor';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Falsches Passwort oder ungültiger Container';

  @override
  String get decryptingLabel => 'Wird entschlüsselt…';

  @override
  String get loadingContainerFromStorage =>
      'Container wird geladen … Große oder Cloud-Container können dauern.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Keyslot $attempted von $total wird versucht…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Keyslot wird versucht…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Anmeldedaten $attempted von $total werden überprüft…';
  }

  @override
  String get bitlockerCredentialProgressUnknown =>
      'Anmeldedaten werden überprüft…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return '$algo wird versucht ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Container einbinden';

  @override
  String formatContainerLabel(String format) {
    return '$format-Container';
  }

  @override
  String formatVaultLabel(String format) {
    return '$format-Tresor';
  }

  @override
  String get encryptedContainerLabel => 'Verschlüsselter Container';

  @override
  String get tapToSelectVaultFolder => 'Tippen, um Tresorordner auszuwählen…';

  @override
  String get tapToSelectContainerFile =>
      'Tippen, um Container-Datei auszuwählen…';

  @override
  String get containerMissingTitle => 'Container fehlt';

  @override
  String get containerMissingExplanation =>
      'Der Container wurde verschoben oder gelöscht, oder sein Speicher ist getrennt.';

  @override
  String get retryButtonLabel => 'Erneut versuchen';

  @override
  String get locateFileButtonLabel => 'Datei suchen';

  @override
  String get usePasswordButtonLabel => 'Passwort verwenden';

  @override
  String get authenticateButtonLabel => 'Authentifizieren';

  @override
  String get usePasswordInsteadButtonLabel => 'Stattdessen Passwort verwenden';

  @override
  String get usingSavedPasswordTooltip =>
      'Gespeichertes Passwort wird verwendet';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'Bei LUKS-Containern ersetzt die Schlüsseldatei das Passwort.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Einbinden, ohne Änderungen an diesem Container zuzulassen';

  @override
  String get rememberContainerLabel => 'Container merken';

  @override
  String get rememberContainerSubtitle =>
      'Container für schnellen Zugriff auf dem Dashboard anheften';

  @override
  String get cancelUnlockButtonLabel => 'Entsperren abbrechen';

  @override
  String get biometricSubjectContainer => 'Container';

  @override
  String get biometricSubjectUsbDrive => 'USB-Laufwerk';

  @override
  String get usbNoSavedCredentialsMessage =>
      'Kein gespeichertes Passwort gefunden. Bitte manuell eingeben.';

  @override
  String get decryptingDriveLabel => 'Laufwerk wird entschlüsselt…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return '\"$label\" erneut verbinden';
  }

  @override
  String get unlockUsbDriveTitle => 'USB-Laufwerk entsperren';

  @override
  String get noUsbStorageDetectedTitle => 'Kein USB-Speicher erkannt';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Authentifizieren, um $subject zu entsperren';
  }

  @override
  String get noPatternConfiguredMessage =>
      'Kein Muster konfiguriert. Bitte Passwort manuell eingeben.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Zu viele fehlgeschlagene Versuche. Gesperrt für ${seconds}s.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Sichere Anmeldedaten werden eingerichtet. Einmal manuell entsperren, um den biometrischen Zugriff zu erlauben.';

  @override
  String get initSecureCredsPatternMessage =>
      'Sichere Anmeldedaten werden eingerichtet. Einmal manuell entsperren, um den Zugriff per Muster zu erlauben.';

  @override
  String get mountExistingContainerTitle => 'Vorhandenen Container einbinden';

  @override
  String get mountUsbDriveTitle => 'USB-Laufwerk einbinden';

  @override
  String get mountUsbDriveSubtitle =>
      'Einen Container auf einem OTG-USB-Stick entsperren';

  @override
  String get formatUsbDriveTitle => 'USB-Laufwerk formatieren';

  @override
  String get formatUsbDriveSubtitle =>
      'Ein Laufwerk löschen und einen neuen verschlüsselten Container darauf erstellen';

  @override
  String get createNewContainerTitle => 'Neuen Container erstellen';

  @override
  String get lockBeforeRemovingWarning =>
      'Sperren Sie den Container, bevor Sie ihn entfernen.';

  @override
  String get settingsTooltip => 'Einstellungen';

  @override
  String get addVaultFabLabel => 'Tresor hinzufügen';

  @override
  String removedLabelUndo(String label) {
    return '\"$label\" entfernt';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get pdfViewerNoSourceProvided => 'Keine PDF-Quelle angegeben.';

  @override
  String get pdfViewerFileEmpty => 'PDF-Datei ist leer oder nicht lesbar.';

  @override
  String get pdfViewerNoDocumentLoaded => 'Kein PDF-Dokument geladen.';

  @override
  String get add => 'Hinzufügen';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String couldNotExpose(String name) {
    return '\"$name\" konnte nicht freigegeben werden.';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\" ist jetzt für andere Apps verfügbar.';
  }

  @override
  String couldNotUnmount(String name) {
    return '\"$name\" konnte nicht ausgehängt werden.';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente angeheftet',
      one: '1 Element angeheftet',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente gelöst',
      one: '1 Element gelöst',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Schreibgeschützt eingebunden — Miniaturansichten werden angezeigt, aber in dieser Sitzung nicht im Container gespeichert.';

  @override
  String failedLoadingFolder(String type) {
    return 'Ordner konnte nicht geladen werden: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Archiv konnte nicht gelesen werden: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Passwortgeschützt';

  @override
  String get archivePasswordPromptMessage =>
      'Passwortgeschütztes Archiv. Passwort zum Anzeigen eingeben.';

  @override
  String get failedToReadFileFromArchive =>
      'Datei konnte nicht aus dem Archiv gelesen werden';

  @override
  String failedToExtractFile(String type) {
    return 'Datei konnte nicht extrahiert werden: $type';
  }

  @override
  String get failedToReadSecureItem =>
      'Sicheres Element konnte nicht gelesen werden';

  @override
  String get openFileDialogTitle => 'Datei öffnen';

  @override
  String chooseHowToOpen(String name) {
    return 'Wählen Sie, wie \"$name\" geöffnet werden soll:';
  }

  @override
  String get openAsEllipsis => 'Öffnen als…';

  @override
  String get chooseFileTypeToOpenAs =>
      'Wählen Sie den Dateityp, als der geöffnet werden soll';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Auswahl für .$ext-Dateien immer merken';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Auswahl für Dateien ohne Erweiterung immer merken';

  @override
  String get openAsDialogTitle => 'Öffnen als';

  @override
  String get mimeTypeText => 'Text';

  @override
  String get mimeTypeImage => 'Bild';

  @override
  String get mimeTypeVideo => 'Video';

  @override
  String get mimeTypeAudio => 'Audio';

  @override
  String get mimeTypeArchive => 'Archiv';

  @override
  String get mimeTypeOther => 'Sonstiges';

  @override
  String get scanningSubfoldersForMedia =>
      'Unterordner werden nach Medien durchsucht…';

  @override
  String get noMediaFilesFoundRecursive =>
      'Keine Mediendateien in diesem Ordner oder seinen Unterordnern gefunden';

  @override
  String failedToScanSubfolders(String error) {
    return 'Unterordner konnten nicht durchsucht werden: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Unterordner werden nach Medien durchsucht… $count geprüft';
  }

  @override
  String get mediaScanCancelled => 'Medienscan abgebrochen';

  @override
  String get mediaScanLimitReached =>
      'Suche nach vielen Ordnern gestoppt. Keine Medien gefunden.';

  @override
  String get noAppFoundForFileType => 'Keine App für diesen Dateityp gefunden';

  @override
  String couldNotOpenFile(String name) {
    return '\"$name\" konnte nicht geöffnet werden';
  }

  @override
  String get couldNotShareFiles =>
      'Die ausgewählten Dateien konnten nicht geteilt werden';

  @override
  String get readOnlyCantMove =>
      'Schreibgeschützter Container — Elemente können nicht verschoben werden.';

  @override
  String get readOnlyCantPaste =>
      'Schreibgeschützter Container — Elemente können nicht eingefügt werden.';

  @override
  String get clipboardSourceInvalid => 'Quelle der Zwischenablage ist ungültig';

  @override
  String get crossContainerPasteNotConfigured =>
      'Containerübergreifendes Einfügen ist nicht konfiguriert.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Beide Container müssen eingebunden bleiben, um dazwischen einzufügen.';

  @override
  String get readOnlyCantDelete =>
      'Schreibgeschützter Container — Elemente können nicht gelöscht werden.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien exportiert',
      one: '1 Datei exportiert',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed =>
      'Export abgebrochen oder fehlgeschlagen';

  @override
  String get deleteOriginalTitle => 'Original löschen?';

  @override
  String get deleteOriginalFolderMessage =>
      'Importiert. Originalordner vom Gerät löschen?';

  @override
  String get deleteOriginalFilesMessage =>
      'Importiert. Originaldateien vom Gerät löschen?';

  @override
  String get keepOriginal => 'Original behalten';

  @override
  String get deleteOriginalButton => 'Original löschen';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Originalelemente gelöscht',
      one: '1 Originalelement gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals =>
      'Original(e) konnte(n) nicht sicher gelöscht werden';

  @override
  String get videoCapturedEncrypted => 'Video gespeichert';

  @override
  String get photoCapturedEncrypted => 'Foto gespeichert';

  @override
  String cameraCaptureFailed(String type) {
    return 'Kameraaufnahme fehlgeschlagen: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'Alle Dateien in den Ordner \"$folder\" extrahieren?';
  }

  @override
  String get extract => 'Extrahieren';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien extrahiert',
      one: '1 Datei extrahiert',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Extraktion fehlgeschlagen: $type';
  }

  @override
  String get archiveSelectionAction => 'Archivieren';

  @override
  String get createArchiveTitle => 'Archiv erstellen';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Archivierung fehlgeschlagen: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Dateinamen verschlüsseln';

  @override
  String get closeSearchTooltip => 'Suche schließen';

  @override
  String get searchInThisFolderTooltip => 'In diesem Ordner suchen';

  @override
  String get playMediaHereTooltip => 'Medien hier abspielen';

  @override
  String get rootFolderLabel => 'Stammverzeichnis';

  @override
  String folderPickerFailed(String error) {
    return 'Ordnerauswahl fehlgeschlagen: $error';
  }

  @override
  String get addAVaultTitle => 'Tresor hinzufügen';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Wählen Sie zuerst einen leeren Zielordner aus';

  @override
  String get passwordRequired => 'Ein Passwort ist erforderlich';

  @override
  String get vaultCreatedSuccessfully => 'Tresor erfolgreich erstellt.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Tresor-Erstellung fehlgeschlagen — der Ordner muss leer sein.';

  @override
  String get unknownErrorOccurred => 'Unbekannter Fehler aufgetreten';

  @override
  String get containerNameRequired => 'Containername ist erforderlich';

  @override
  String get enterValidSizeGreaterThanZero =>
      'Geben Sie eine gültige Größe größer als 0 ein';

  @override
  String get passwordOrKeyfileRequired =>
      'Ein Passwort oder mindestens eine Schlüsseldatei ist erforderlich';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'Passwörter des Standard-Volumes stimmen nicht überein';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'Passwörter des versteckten Volumes stimmen nicht überein';

  @override
  String get containerFileCreatedSuccessfully =>
      'Container-Datei erfolgreich erstellt.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Container-Erstellung abgebrochen oder fehlgeschlagen.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'Nicht genug freier Speicher. Benötigt: $needed, verfügbar: $available.';
  }

  @override
  String get vaultKindContainerFile => 'Container-Datei';

  @override
  String get vaultKindFolderVault => 'Ordner-Tresor';

  @override
  String get formatFileSystemLabel => 'Dateisystem formatieren';

  @override
  String get containerFormatLabel => 'Container-Format';

  @override
  String get fileNameLabel => 'Dateiname';

  @override
  String get containerSizeLabel => 'Containergröße';

  @override
  String get unitLabel => 'Einheit';

  @override
  String get passwordFieldLabel => 'Passwort';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Passwort bestätigen';

  @override
  String get hiddenVolumeHeader => 'Verstecktes Volume';

  @override
  String get createHiddenVolumeToggleTitle => 'Verstecktes Volume erstellen';

  @override
  String get createInvisibleSecondaryVolume =>
      'Ein unsichtbares sekundäres Volume erstellen';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Zum Aktivieren zuerst äußeres Passwort oder Schlüsseldateien festlegen';

  @override
  String get hiddenPasswordLabel => 'Verstecktes Passwort';

  @override
  String get confirmHiddenPasswordLabel => 'Verstecktes Passwort bestätigen';

  @override
  String get hiddenSizeLabel => 'Versteckte Größe';

  @override
  String get unitMbMegabytes => 'MB (Megabyte)';

  @override
  String get unitGbGigabytes => 'GB (Gigabyte)';

  @override
  String get hiddenFileSystemLabel => 'Verstecktes Dateisystem';

  @override
  String get vaultFormatLabel => 'Tresorformat';

  @override
  String get gocryptfsCipherLabel => 'Inhaltsverschlüsselung';

  @override
  String get gocryptfsNamesRandomIvOption => 'Zufällig pro Ordner (Standard)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Deterministisch (für synchronisierte Ordner)';

  @override
  String get cryfsCipherLabel => 'Inhaltsverschlüsselung';

  @override
  String get cryfsBlockSizeLabel => 'Blockgröße';

  @override
  String get destinationFolderLabel => 'Zielordner';

  @override
  String get selectEmptyFolderLabel => 'Einen leeren Ordner auswählen';

  @override
  String get tapToChooseVaultLocation =>
      'Tippen, um Speicherort des Tresors auszuwählen…';

  @override
  String get folderVaultLimitationsNote =>
      'Ordner-Tresore unterstützen keine Schlüsseldateien, PIM, versteckten Volumes oder VeraCrypt/LUKS-Verschlüsselungen.';

  @override
  String get createVaultButton => 'Tresor erstellen';

  @override
  String get createContainerButton => 'Container erstellen';

  @override
  String get vaultCreationInProgressWait =>
      'Tresor-Erstellung läuft. Bitte warten.';

  @override
  String get containerCreationInProgressWait =>
      'Container-Erstellung läuft. Bitte warten.';

  @override
  String get createEncryptedVaultTitle => 'Verschlüsselten Tresor erstellen';

  @override
  String get createEncryptedContainerTitle =>
      'Verschlüsselten Container erstellen';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      'Laufwerkskapazität konnte nicht gelesen werden — Größe manuell eingeben.';

  @override
  String get selectUsbDriveFirst => 'Wählen Sie zuerst ein USB-Laufwerk aus';

  @override
  String eraseDeviceTitle(String name) {
    return '\"$name\" löschen?';
  }

  @override
  String get eraseDeviceMessage =>
      'Dadurch wird alles auf diesem USB-Laufwerk endgültig gelöscht und durch einen neuen verschlüsselten Container ersetzt. Nicht rückgängig zu machen.';

  @override
  String get eraseAndCreateButton => 'Löschen & erstellen';

  @override
  String get usbPermissionRequiredToContinue =>
      'USB-Berechtigung ist zum Fortfahren erforderlich';

  @override
  String get usbContainerCreatedSnack =>
      'USB-Container erstellt. Verwenden Sie \"USB-Laufwerk einbinden\", um ihn zu entsperren.';

  @override
  String get usbContainerCreationFailed =>
      'USB-Container-Erstellung fehlgeschlagen.';

  @override
  String get formattingErasesEverythingWarning =>
      'Beim Formatieren wird alles auf dem Laufwerk gelöscht.';

  @override
  String get selectUsbDriveLabel => 'USB-Laufwerk auswählen';

  @override
  String get noUsbStorageDetected => 'Kein USB-Speicher erkannt';

  @override
  String get connectOtgDriveToFormat =>
      'Ein OTG-Laufwerk zum Formatieren verbinden';

  @override
  String get refreshListButton => 'Liste aktualisieren';

  @override
  String get readyToFormat => 'Bereit zum Formatieren';

  @override
  String get permissionRequired => 'Berechtigung erforderlich';

  @override
  String get readingDriveCapacity => 'Laufwerkskapazität wird gelesen…';

  @override
  String get mustNotExceedDriveCapacity =>
      'Darf die tatsächliche Kapazität des Laufwerks nicht überschreiten.';

  @override
  String get quickFormatTitle => 'Schnellformatierung';

  @override
  String get quickFormatDescription =>
      'Überspringt das Nullen. Schneller, aber alte Daten werden nicht sicher gelöscht.';

  @override
  String get eraseAndCreateContainerButton => 'Löschen & Container erstellen';

  @override
  String get usbContainerCreationInProgressWait =>
      'Container-Erstellung läuft. Bitte warten.';

  @override
  String get formatUsbDriveScreenTitle => 'USB-Laufwerk formatieren';

  @override
  String get playlistTransitionAnimationLabel => 'Playlist-Übergangsanimation';

  @override
  String get playlistTransitionSlideLabel => 'Schieben (Standard)';

  @override
  String get playlistTransitionFadeLabel => 'Überblenden';

  @override
  String get playlistTransitionZoomLabel => 'Zoom & Skalierung';

  @override
  String get playlistTransitionDepthLabel => 'Tiefenstapel';

  @override
  String get playlistTransitionCubeLabel => '3D-Würfel';

  @override
  String get playlistTransitionFlipLabel => '3D-Flip';

  @override
  String get useBackupHeaderToggleTitle => 'Backup-Header verwenden';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Sicherungs-Header am Ende des Volumes verwenden, falls der Haupt-Header beschädigt ist.';

  @override
  String get keepCurrentOption => 'Aktuelle beibehalten';

  @override
  String get toolExpandVolumeSubtitle =>
      'Standard-Volume vergrößern, wie der Volume Expander am Desktop';

  @override
  String get luksToolsExpandNote =>
      'Zuerst den Container sichern. Unterstützt LUKS1 und LUKS2. NTFS und ext2/3/4 lassen sich direkt vergrößern, FAT und exFAT nicht. Der neue Platz kann mit verschlüsselten Nullen gefüllt werden. Eine Schlüsseldatei ersetzt das Passwort.';

  @override
  String get bitlockerToolsExpandNote =>
      'Zuerst den Container sichern. BitLocker-Metadaten werden neu geschrieben, um den neuen Platz abzudecken; vorher an einer Kopie testen. Funktioniert mit vollständig verschlüsselten BitLocker-Volumes (Windows 7+), als Rohdatei oder in einer festen oder dynamischen VHD/VHDX. Bei Datenträgerabbildern die neue Gesamtgröße eingeben; die virtuelle Festplatte und ihre letzte Partition (MBR oder GPT) wachsen mit, daher muss die BitLocker-Partition die letzte sein. BitLocker To Go und Verschlüsselung nur des belegten Speichers werden nicht unterstützt. NTFS lässt sich direkt vergrößern, FAT und exFAT nicht. Der neue Platz kann mit verschlüsselten Nullen gefüllt werden. Entsperren mit Passwort oder 48-stelligem Wiederherstellungsschlüssel.';

  @override
  String get bitlockerToolsPasswordLabel =>
      'Passwort oder Wiederherstellungsschlüssel';

  @override
  String get toolHiddenInExistingTitle => 'Verstecktes Volume hinzufügen';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Ein verstecktes Volume in einem bestehenden Standard-Volume erstellen';

  @override
  String get vcToolsNoContainer => 'Kein Container ausgewählt';

  @override
  String get vcToolsPasswordLabel => 'Volume-Passwort';

  @override
  String get vcToolsPimLabel => 'PIM (optional)';

  @override
  String get vcToolsInitFreeSpace => 'Neuen Speicherbereich initialisieren';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Füllt den neuen Platz mit verschlüsselten Daten, sodass er sich nicht vom Rest unterscheiden lässt. Für schnelles Vergrößern ausschalten.';

  @override
  String get vcToolsExpandAction => 'Volume vergrößern';

  @override
  String get vcToolsExpandNote =>
      'Zuerst wird der Container vergrößert, dann wächst das Dateisystem, wenn möglich, in den neuen Platz (NTFS, ext2/3/4). FAT und exFAT lassen sich nicht direkt vergrößern; der neue Platz bleibt nicht zugewiesen. Vorher sichern.';

  @override
  String get vcToolsExpandDone => 'Volume vergrößert';

  @override
  String get vcToolsGrowFsToggle => 'Dateisystem ebenfalls erweitern';

  @override
  String get vcToolsGrowFsToggleHint =>
      'NTFS- und ext2/3/4-Volumes nutzen den neuen Platz sofort, ohne Neuformatierung.';

  @override
  String get vcToolsGrowFsOnlyAction => 'Nur Dateisystem erweitern';

  @override
  String get vcToolsFsGrown =>
      'Dateisystem erweitert: Der hinzugefügte Platz ist nutzbar.';

  @override
  String get vcToolsFsAlreadyFills =>
      'Das Dateisystem füllt das Volume bereits aus.';

  @override
  String get vcToolsFsUnsupported =>
      'Dieses Dateisystem lässt sich nicht direkt vergrößern (FAT, exFAT). Der neue Platz bleibt bis zur Neuformatierung nicht zugewiesen; vorher Dateien sichern.';

  @override
  String get vcToolsFsBusy =>
      'Es sind noch Dateien geöffnet. Schließen, Volume sperren und dann „Nur Dateisystem erweitern“ erneut versuchen.';

  @override
  String get vcToolsFsNeedsCheck =>
      'Das Dateisystem muss geprüft werden. „Prüfen & Reparieren“ ausführen, dann „Nur Dateisystem erweitern“ verwenden.';

  @override
  String get vcToolsFsFailed =>
      'Das Dateisystem konnte nicht vergrößert werden. Das Volume selbst ist erweitert; vor der Nutzung „Prüfen & Reparieren“ ausführen.';

  @override
  String get vcToolsAnalyzeAction => 'Freien Speicher prüfen';

  @override
  String get vcToolsMaxHidden => 'Größtmögliches verstecktes Volume';

  @override
  String get vcToolsNoRoom =>
      'Kein Platz für ein verstecktes Volume: Das Ende des äußeren Volumes ist belegt.';

  @override
  String get vcToolsHiddenSizeLabel => 'Größe des versteckten Volumes (MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Passwort für verstecktes Volume';

  @override
  String get vcToolsHiddenConfirmLabel =>
      'Passwort für verstecktes Volume bestätigen';

  @override
  String get vcToolsHiddenFsLabel => 'Dateisystem des versteckten Volumes';

  @override
  String get vcToolsQuickFormat => 'Schnellformatierung';

  @override
  String get vcToolsCreateHiddenAction => 'Verstecktes Volume erstellen';

  @override
  String get vcToolsHiddenDone => 'Verstecktes Volume erstellt';

  @override
  String get vcToolsHiddenNote =>
      'Das versteckte Volume nutzt den freien Platz am Ende des äußeren Volumes. Beim Schreiben das äußere Volume immer mit Schutz des versteckten Volumes einbinden, sonst kann das versteckte Volume überschrieben werden.';

  @override
  String get vcToolsPasswordsDiffer => 'Die Passwörter stimmen nicht überein.';

  @override
  String get vcToolsInvalidSize => 'Geben Sie eine gültige Größe ein.';

  @override
  String get vcToolsCredentialsRequired =>
      'Geben Sie das Volume-Passwort ein oder fügen Sie eine Schlüsseldatei hinzu.';

  @override
  String get readOnlyModeLabel => 'Schreibgeschützter Modus';

  @override
  String get alwaysOpenReadOnlyLabel => 'Immer schreibgeschützt';

  @override
  String get changePasswordTitle => 'Passwort ändern';

  @override
  String get confirmNewPasswordLabel => 'Neues Passwort bestätigen';

  @override
  String get mediaDiagnosticsTitle => 'Mediendiagnose';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'Schreibgeschützt';

  @override
  String get textEditorCaretScrubberLabel =>
      'Nach links oder rechts ziehen, um den Cursor zu bewegen';

  @override
  String get textEditorFindTooltip => 'In Datei suchen';

  @override
  String get textEditorFindHint => 'Suchen';

  @override
  String get textEditorReplaceHint => 'Ersetzen';

  @override
  String get textEditorToggleReplaceTooltip => 'Ersetzen umschalten';

  @override
  String get textEditorPreviousMatchTooltip => 'Vorheriger Treffer';

  @override
  String get textEditorNextMatchTooltip => 'Nächster Treffer';

  @override
  String get textEditorCaseSensitiveTooltip => 'Groß-/Kleinschreibung beachten';

  @override
  String get textEditorRegexTooltip => 'Regulären Ausdruck verwenden';

  @override
  String get textEditorCloseFindTooltip => 'Suche schließen';

  @override
  String get textEditorNoMatches => 'Keine Ergebnisse';

  @override
  String get textEditorReplaceAllButton => 'Alle ersetzen';

  @override
  String get textEditorMoreActionsTooltip => 'Weitere Aktionen';

  @override
  String get textEditorGoToLineMenuItem => 'Gehe zu Zeile…';

  @override
  String get textEditorGoToStartMenuItem => 'Zum Anfang';

  @override
  String get textEditorGoToEndMenuItem => 'Zum Ende';

  @override
  String get textEditorFormatDocumentMenuItem => 'Dokument formatieren';

  @override
  String get textEditorMinifyJsonMenuItem => 'JSON minimieren';

  @override
  String get textEditorFormatFailedMessage =>
      'Datei konnte nicht formatiert werden – prüfen Sie zuerst, ob sie gültig ist';

  @override
  String get textEditorGoToLineDialogTitle => 'Gehe zu Zeile';

  @override
  String get textEditorGoToLineFieldLabel => 'Zeilennummer';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Geben Sie eine Zeilennummer zwischen 1 und $maxLine ein';
  }

  @override
  String get goToLineButton => 'Los';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente ausgewählt',
      one: '1 Element ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get deselectAll => 'Auswahl aufheben';

  @override
  String get layoutModeMasonry => 'Mauerwerk-Ansicht';

  @override
  String get conflictResolutionTitle => 'Dateikonflikt';

  @override
  String get replaceExistingFile => 'Vorhandene Datei ersetzen';

  @override
  String get sortContainersModeManual => 'Manuell (zum Umordnen ziehen)';

  @override
  String get sortContainersModeUnlockStatus =>
      'Entsperrstatus (zuerst entsperrt)';

  @override
  String get sortContainersModeNameAZ => 'Name (A–Z)';

  @override
  String get sortContainersModeNameZA => 'Name (Z–A)';

  @override
  String get sortContainersModeNewest => 'Neueste zuerst';

  @override
  String get sortContainersModeOldest => 'Älteste zuerst';

  @override
  String get thumbnailCacheAppCacheLabel => 'App-Cache';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Verschlüsselt im App-Cache. Schnell; wird bei Speichermangel automatisch geleert.';

  @override
  String get thumbnailCacheInContainerLabel => 'Im Container';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Im verschlüsselten Container gespeichert. Geschützt, aber Schreibvorgänge sind langsamer.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Versteckter Ordner';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'In einem versteckten Ordner .thumbcache im Stammverzeichnis gespeichert. Wird nicht automatisch geleert.';

  @override
  String get thumbnailCacheDisabledLabel => 'Deaktiviert';

  @override
  String get thumbnailCacheDisabledDesc =>
      'Kein Festplatten-Cache. Miniaturansichten werden bei jedem Laden neu erstellt.';

  @override
  String get unlockContainerTitle => 'Container entsperren';

  @override
  String get standardVolumeSlotName => 'Standard-Volume';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get unlockVaultButtonLabel => 'Tresor entsperren';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS verwendet Tausende kleiner Blockdateien. Ohne direkten Speicherzugriff ist es deutlich langsamer.';

  @override
  String get folderVaultStorageAccessWarning =>
      'Direkter Speicherzugriff ist deaktiviert. Ordner-Tresore können langsamer sein.';

  @override
  String get unlockDriveButton => 'Laufwerk entsperren';

  @override
  String get selectAllAction => 'Alle auswählen';

  @override
  String get clearSelectionAction => 'Auswahl löschen';

  @override
  String get clearSelectionTooltip => 'Auswahl löschen';

  @override
  String get selectionOptionsTooltip => 'Auswahloptionen';

  @override
  String get readOnlyContainerTooltip => 'Schreibgeschützter Container';

  @override
  String get moveAction => 'Verschieben';

  @override
  String get renameAction => 'Umbenennen';

  @override
  String get exportToDeviceAction => 'Auf Gerät exportieren';

  @override
  String get openWithAppAction => 'Mit App öffnen';

  @override
  String get shareAction => 'Teilen';

  @override
  String get pinAction => 'Anheften';

  @override
  String get pinSelectedAction => 'Ausgewählte anheften';

  @override
  String get unpinAction => 'Lösen';

  @override
  String get unpinSelectedAction => 'Ausgewählte lösen';

  @override
  String get documentProviderSettingsMenu => 'Dokumentanbieter-Einstellungen';

  @override
  String get exposeAsDocumentProviderMenu => 'Als Dokumentanbieter freigeben';

  @override
  String get searchInThisFolderHint => 'In diesem Ordner suchen…';

  @override
  String get clearTooltip => 'Löschen';

  @override
  String get backToDashboardTooltip => 'Zurück zum Dashboard';

  @override
  String get cancelPasteButton => 'Einfügen abbrechen';

  @override
  String get cancelImportButton => 'Importieren abbrechen';

  @override
  String get continueButton => 'Weiter';

  @override
  String get skipButton => 'Überspringen';

  @override
  String get keepBothButton => 'Beide behalten';

  @override
  String get clearAllButton => 'Alle löschen';

  @override
  String get autoMountWhenUnlocksTitle =>
      'Automatisch einbinden, wenn Container entsperrt wird';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Diesen Ordner beim nächsten Mal automatisch wieder freigeben';

  @override
  String get unmountButton => 'Aushängen';

  @override
  String get filtersMenuItem => 'Filter';

  @override
  String get sortOptionsTooltip => 'Sortieroptionen';

  @override
  String get layoutOptionsTooltip => 'Layoutoptionen';

  @override
  String get lockContainerTooltip => 'Container sperren';

  @override
  String get renameTooltip => 'Umbenennen';

  @override
  String get cancelUpdatingPasswordTooltip =>
      'Passwortaktualisierung abbrechen';

  @override
  String get unlockSettingsButton => 'Entsperreinstellungen';

  @override
  String get updateSavedCredentialsButton =>
      'Gespeicherte Anmeldedaten aktualisieren';

  @override
  String get verifyCredentialsTitle => 'Anmeldedaten überprüfen';

  @override
  String get verifyButton => 'Überprüfen';

  @override
  String get displayNameTitle => 'Anzeigename';

  @override
  String get containerNameHint => 'Containername';

  @override
  String get deleteFileDialogTitle => 'Datei löschen?';

  @override
  String get deleteFilePermanentWarning =>
      'Diese Aktion ist endgültig und kann nicht rückgängig gemacht werden.';

  @override
  String get unsavedChangesTitle => 'Nicht gespeicherte Änderungen';

  @override
  String get unsavedChangesMessage =>
      'Nicht gespeicherte Änderungen. Vor dem Schließen speichern?';

  @override
  String get discardButton => 'Verwerfen';

  @override
  String get decryptingFileContent => 'Dateiinhalt wird entschlüsselt...';

  @override
  String get cannotOpenFile => 'Datei kann nicht geöffnet werden';

  @override
  String get changesSavedSuccessfully => 'Änderungen erfolgreich gespeichert';

  @override
  String saveFailedWithError(String error) {
    return 'Speichern fehlgeschlagen: $error';
  }

  @override
  String linesCount(int count) {
    return 'Zeilen: $count';
  }

  @override
  String charsCount(int count) {
    return 'Zeichen: $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Datei konnte nicht aus dem Tresor entschlüsselt werden.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'Die Datei scheint keine gültige Textdatei zu sein.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Datei konnte nicht in den Tresor zurückgeschrieben werden.';

  @override
  String get markdownViewerPreviewTooltip => 'Vorschau';

  @override
  String get markdownEmptyPreviewMessage => 'Noch keine Vorschau verfügbar.';

  @override
  String get backTooltip => 'Zurück';

  @override
  String get forwardTooltip => 'Vor';

  @override
  String get reloadTooltip => 'Neu laden';

  @override
  String get optionsTooltip => 'Optionen';

  @override
  String get htmlViewerErrorTitle => 'Diese Seite kann nicht angezeigt werden';

  @override
  String get htmlViewerLoadFailedMessage => 'Datei konnte nicht geladen werden';

  @override
  String get enableJavaScriptDialogTitle => 'JavaScript aktivieren?';

  @override
  String get enableJavaScriptDialogMessage =>
      'Die Seite darf eigene lokale Skripte ausführen. Sie hat weiterhin keinen Netzwerkzugriff.';

  @override
  String get disableJavaScriptMenu => 'JavaScript deaktivieren';

  @override
  String get enableJavaScriptMenu => 'JavaScript aktivieren';

  @override
  String get enterFullscreenMenu => 'Vollbild aktivieren';

  @override
  String get thisFolderMenu => 'Dieser Ordner';

  @override
  String get allInclSubfoldersMenu => 'Alle (inkl. Unterordner)';

  @override
  String get disableShuffleMenu => 'Zufallswiedergabe deaktivieren';

  @override
  String get shufflePlaylistMenu => 'Playlist mischen';

  @override
  String get playlistOptionsTooltip => 'Playlist-Optionen';

  @override
  String get screenOrientationMenu => 'Bildschirmausrichtung';

  @override
  String get playlistTransitionMenu => 'Playlist-Übergang';

  @override
  String get renameFileMenu => 'Datei umbenennen';

  @override
  String get deleteFileMenu => 'Datei löschen';

  @override
  String get thumbnailCarouselTooltip => 'Miniaturansicht-Karussell';

  @override
  String get advancedSettingsTooltip => 'Erweiterte Einstellungen';

  @override
  String get previousTooltip => 'Vorherige';

  @override
  String get nextTooltip => 'Nächste';

  @override
  String get diagnosticsCopiedToClipboard =>
      'Diagnose in die Zwischenablage kopiert';

  @override
  String get diagnosticsErrorLabel => 'Fehler';

  @override
  String get diagnosticsStateBuffering => 'Puffern';

  @override
  String get diagnosticsStatePlaying => 'Wiedergabe';

  @override
  String get diagnosticsStatePaused => 'Pausiert';

  @override
  String get rotate90Label => 'Um 90° drehen';

  @override
  String get imageFitModeLabel => 'Bildanpassungsmodus';

  @override
  String get slideshowDelayLabel => 'Diashow-Verzögerung';

  @override
  String get playbackSpeedLabel => 'Wiedergabegeschwindigkeit';

  @override
  String get subtitlesLabel => 'Untertitel';

  @override
  String get playbackSettingsTitle => 'Wiedergabeeinstellungen';

  @override
  String get imageFitContain => 'Einpassen';

  @override
  String get imageFitWidth => 'Breite anpassen';

  @override
  String get imageFitHeight => 'Höhe anpassen';

  @override
  String nSecondsDelay(int n) {
    return '$n Sekunden';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '${speed}x (Normal)';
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
  String get sourceCodeTooltip => 'Quellcode';

  @override
  String get donateTooltip => 'Spenden';

  @override
  String get shareAppTooltip => 'App teilen';

  @override
  String get resetToDefaultsTooltip => 'Auf Standard zurücksetzen';

  @override
  String get staticLabel => 'Statisch';

  @override
  String get unmuteTooltip => 'Ton ein';

  @override
  String get muteTooltip => 'Ton aus';

  @override
  String get clearThumbnailCacheDialogTitle => 'Miniaturansicht-Cache leeren?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Löscht die zwischengespeicherten Miniaturansichten dieses Tresors. Sie werden beim Durchsuchen der Medien neu erstellt.';

  @override
  String get clearCacheButton => 'Cache leeren';

  @override
  String get appCacheClearedUnlockMessage =>
      'App-Cache geleert. Container entsperren, um den internen Cache zu leeren.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'Alle Miniaturansicht-Caches erfolgreich geleert.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'App-Cache geleert, aber der interne Cache des Containers konnte nicht geleert werden.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Miniaturansicht-Caches konnten nicht geleert werden.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Authentifizieren, um Einstellungen zu ändern';

  @override
  String get usbVaultSettingsTitle => 'USB-Tresor-Einstellungen';

  @override
  String get vaultSettingsTitle => 'Tresor-Einstellungen';

  @override
  String get generalSectionHeader => 'Allgemein';

  @override
  String get securityCredentialsSectionHeader => 'Sicherheit & Anmeldedaten';

  @override
  String get securityOptionsLockedTitle => 'Sicherheitsoptionen gesperrt';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Mit den ursprünglichen Zugangsdaten authentifizieren, um Sicherheitseinstellungen zu ändern.';

  @override
  String get unlockCredentialsLabel => 'Entsperr-Anmeldedaten';

  @override
  String get unavailableSuffixLabel => '(Nicht verfügbar)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Richten Sie ein Muster ein, bevor Sie speichern.';

  @override
  String get changePatternButton => 'Muster ändern';

  @override
  String get setPatternButton => 'Muster festlegen';

  @override
  String get cacheDerivedKeyLabel => 'Abgeleiteten Schlüssel zwischenspeichern';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'CryFS-scrypt-KDF beim nächsten Mal überspringen (Schlüssel im Android Keystore gespeichert)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Schlüsselmaterial im Android Keystore wiederverwenden';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle =>
      'Lebensdauer des zwischengespeicherten Schlüssels';

  @override
  String get cacheDerivedKeyLifetimeNever => 'Bis ich es ausschalte';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Wird automatisch am $date entfernt';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Algorithmus fixieren, um die automatische Erkennung beim Entsperren zu überspringen.';

  @override
  String get changeContainerPasswordTitle => 'Container-Passwort ändern';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'BitLocker-Zugangsdaten können hier nicht geändert werden. Unter Windows „BitLocker verwalten“ verwenden.';

  @override
  String get systemIntegrationSectionHeader => 'System & Integration';

  @override
  String get autoLockDurationLabel => 'Dauer bis automatische Sperre';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Bleibt geöffnet, selbst wenn die App gesperrt oder der Bildschirm ausgeschaltet wird';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Folgt den Einstellungen der App für automatische Sperre und Bildschirmsperre';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Inhalt bei Entsperrung für die Systemdateiauswahl freigeben';

  @override
  String get thumbnailStorageSectionHeader => 'Miniaturansicht-Speicherung';

  @override
  String get cacheModeLabel => 'Cache-Modus';

  @override
  String get useGlobalDefaultSubtitle => 'Globalen Standard verwenden';

  @override
  String get thumbnailQualityLabel => 'Miniaturansicht-Qualität';

  @override
  String get clearThumbnailCacheTitle => 'Miniaturansicht-Cache leeren';

  @override
  String get vaultInformationSectionHeader => 'Tresorinformationen';

  @override
  String get vaultInformationTileTitle => 'Tresordetails anzeigen';

  @override
  String get vaultInfoLocationLabel => 'Speicherort';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Entsperren erforderlich';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Entsperren Sie diesen Tresor, um die technischen Details anzuzeigen.';

  @override
  String get vaultInfoLoadFailedTitle =>
      'Tresorinformationen konnten nicht geladen werden';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Beim Lesen der Tresordetails ist ein Fehler aufgetreten.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Datenträgergröße';

  @override
  String get vaultInfoFileSystemLabel => 'Dateisystem';

  @override
  String get vaultInfoReadOnlyLabel => 'Schreibgeschützt';

  @override
  String get vaultInfoLuksVersionLabel => 'LUKS-Version';

  @override
  String get vaultInfoSectorSizeLabel => 'Sektorgröße';

  @override
  String get vaultInfoVaultFormatLabel => 'Tresorformat';

  @override
  String get vaultInfoCipherComboLabel => 'Verschlüsselungskombination';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Schwellenwert für Dateinamenkürzung';

  @override
  String get vaultInfoFormatVersionLabel => 'Formatversion';

  @override
  String get vaultInfoContentCipherLabel => 'Inhaltsverschlüsselung';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Dateinamen';

  @override
  String get vaultInfoPlaintextNamesValue => 'Klartext';

  @override
  String get vaultInfoEncryptedNamesValue => 'Verschlüsselt';

  @override
  String get vaultInfoBlockCipherLabel => 'Blockverschlüsselung';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Erstellt mit';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => 'Zuletzt geöffnet mit';

  @override
  String get vaultInfoYesValue => 'Ja';

  @override
  String get vaultInfoNoValue => 'Nein';

  @override
  String get vaultInfoBitlockerNote =>
      'BitLocker-Header-Metadaten werden nicht ausgewertet, daher sind keine Angaben zu Verschlüsselung und Version verfügbar.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Richten Sie oben ein Muster ein, bevor Sie speichern.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'Diese Entsperrmethode benötigt ein Passwort oder „Abgeleiteten Schlüssel zwischenspeichern“ mit Schlüsseldateien.';

  @override
  String get saveConfigurationButton => 'Konfiguration speichern';

  @override
  String get incorrectPatternError => 'Falsches Muster';

  @override
  String get verifyPatternTitle => 'Muster überprüfen';

  @override
  String get verificationFailedError => 'Überprüfung fehlgeschlagen';

  @override
  String get incorrectCredentialsError => 'Falsche Anmeldedaten';

  @override
  String get containerPasswordOptionalLabel =>
      'Container-Passwort (optional bei reiner Schlüsseldatei)';

  @override
  String get pimOptionalLabel => 'PIM (optional)';

  @override
  String get usbDriveLockedLabel => 'USB-Laufwerk · Gesperrt';

  @override
  String get lockedContainerLabel => 'Gesperrter Container';

  @override
  String get operationInProgressWaitMessage =>
      'Ein Vorgang läuft. Bitte warten Sie vor dem Sperren.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Sperren fehlgeschlagen: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'Neues Passwort oder Schlüsseldateien sind erforderlich.';

  @override
  String get newPasswordsDoNotMatch => 'Neue Passwörter stimmen nicht überein.';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'Passwort erfolgreich geändert.';

  @override
  String get failedToChangePasswordMessage =>
      'Passwort konnte nicht geändert werden. Überprüfen Sie die alten Anmeldedaten.';

  @override
  String get currentCredentialsSectionHeader => 'Aktuelle Anmeldedaten';

  @override
  String get oldPasswordLabel => 'Altes Passwort';

  @override
  String get oldPimOptionalLabel => 'Alte PIM (optional)';

  @override
  String get newCredentialsSectionHeader => 'Neue Anmeldedaten';

  @override
  String get newPimOptionalLabel => 'Neue PIM (optional)';

  @override
  String get noContainersYetTitle => 'Noch keine Container';

  @override
  String get dashboardEmptyStateMessage =>
      'Einen VeraCrypt-Container einbinden, ein USB-Laufwerk anschließen oder einen neuen Tresor erstellen.';

  @override
  String get sortFieldName => 'Name';

  @override
  String get sortFieldSize => 'Größe';

  @override
  String get sortFieldType => 'Typ';

  @override
  String get sortFieldDate => 'Datum';

  @override
  String get layoutModeDetailedList => 'Detaillierte Liste';

  @override
  String get layoutModeCompactList => 'Kompakte Liste';

  @override
  String get layoutModeGalleryGrid => 'Galerie-Raster';

  @override
  String get galleryModeAction => 'Galerie';

  @override
  String get galleryModeTooltip => 'Galeriemodus';

  @override
  String get optionsAction => 'Optionen';

  @override
  String get optionsActionTooltip => 'Optionen';

  @override
  String get dateToday => 'Heute';

  @override
  String get dateYesterday => 'Gestern';

  @override
  String get dateEarlier => 'Früher';

  @override
  String get readOnlyCantDeleteTooltip =>
      'Schreibgeschützt — Löschen nicht möglich';

  @override
  String get readOnlyCantMoveTooltip =>
      'Schreibgeschützt — Verschieben nicht möglich';

  @override
  String get readOnlyCantRenameTooltip =>
      'Schreibgeschützt — Umbenennen nicht möglich';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (wird berechnet…)';
  }

  @override
  String get sizeCalculatingLabel => 'wird berechnet…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Sichere Elemente zum Umbenennen bearbeiten';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Tresor-Elemente können nicht in externen Apps geöffnet werden';

  @override
  String get itemsCannotBeSharedMessage =>
      'Diese Elemente können nicht mit anderen Apps geteilt werden';

  @override
  String get mountedReadOnlyTooltip => 'Schreibgeschützt eingebunden';

  @override
  String get readOnlyBadgeAbbreviation => 'SG';

  @override
  String freeSpaceLabel(String bytes) {
    return '$bytes frei';
  }

  @override
  String get filteredLabel => 'gefiltert';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ordner',
      one: '1 Ordner',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'Alle Dateien';

  @override
  String get filterImagesOption => 'Bilder';

  @override
  String get filterVideosOption => 'Videos';

  @override
  String get filterAudioOption => 'Audio';

  @override
  String get filterDocumentsOption => 'Dokumente';

  @override
  String get folderExposedAsStorageExplanation =>
      'Dieser Ordner wird als Speicherort bereitgestellt, sodass andere Apps seine Dateien durchsuchen können.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente existieren bereits',
      one: '1 Element existiert bereits',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Für jedes Element eine Aktion wählen oder eine für alle übernehmen.';

  @override
  String get skipAllChipLabel => 'Alle überspringen';

  @override
  String get overwriteAllChipLabel => 'Alle überschreiben';

  @override
  String get overwriteItemDropdownLabel => 'Überschreiben';

  @override
  String get overwriteFolderDropdownLabel => 'Ordner überschreiben';

  @override
  String get fileOpsTransfersInProgressTitle => 'Übertragungen laufen';

  @override
  String get fileOpsRecentTransfersTitle => 'Letzte Übertragungen';

  @override
  String get fileOpsNoRecentTransfersMessage =>
      'Keine kürzlichen Übertragungen';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Kopien, Verschiebungen und Löschungen werden hier angezeigt, während sie laufen.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    return 'Details anzeigen';
  }

  @override
  String get fileOpsDismissTooltip => 'Verwerfen';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente fehlgeschlagen:',
      one: '1 Element fehlgeschlagen:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ $count weitere';
  }

  @override
  String get transferActivityTooltip => 'Übertragungen';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/s';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '~$time verbleibend';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'Fehler beim Lesen der Datei: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Für diesen Dateityp ist keine Vorschau verfügbar.';

  @override
  String get avifFailedToRenderMessage => 'AVIF konnte nicht gerendert werden';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Verschlüsseltes Bild konnte nicht geladen werden';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Verschlüsseltes Bild konnte nicht geladen werden: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'Dieses Bild ist zu groß für eine Vorschau';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'Nicht genug Speicher für die Vorschau dieses Bildes. Andere Apps schließen und erneut versuchen.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Ungültiges oder beschädigtes Bildformat.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current von $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current von $total  ·  wird gescannt…';
  }

  @override
  String get mediaViewerScanningLabel => 'Wird gescannt…';

  @override
  String get mediaFileDeletedMessage => 'Datei erfolgreich gelöscht';

  @override
  String get mediaFileDeleteFailedMessage =>
      'Datei konnte nicht gelöscht werden';

  @override
  String get mediaFileRenamedMessage => 'Datei erfolgreich umbenannt';

  @override
  String get aboutScreenTitle => 'Über';

  @override
  String get couldNotOpenLinkMessage => 'Link konnte nicht geöffnet werden';

  @override
  String get fileManagerSettingsTitle => 'Dateimanager-Einstellungen';

  @override
  String get showMediaThumbnailsLabel => 'Medienminiaturen anzeigen';

  @override
  String get showMediaThumbnailsDesc =>
      'Miniaturansichten von Bildern und Videos in der Listenansicht anzeigen';

  @override
  String get showFileNamesLabel => 'Dateinamen anzeigen';

  @override
  String get showFileNamesDesc =>
      'Textbeschriftungen unter Elementen im Rasterlayout anzeigen';

  @override
  String get showBreadcrumbBarLabel => 'Pfadleiste anzeigen';

  @override
  String get showBreadcrumbBarDesc => 'Pfad-Navigationsleiste oben im Browser';

  @override
  String get showStatsBarLabel => 'Statusleiste anzeigen';

  @override
  String get showStatsBarDesc =>
      'Infobanner mit Dateianzahl und freiem Speicherplatz';

  @override
  String get autoStartPlaylistModeLabel =>
      'Wiedergabelistenmodus automatisch starten';

  @override
  String get autoStartPlaylistModeDesc =>
      'Beim Öffnen eines Medienelements im Wiedergabelistenmodus starten';

  @override
  String get showPlaylistCarouselLabel => 'Wiedergabelisten-Karussell anzeigen';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get playLabel => 'Wiedergabe';

  @override
  String get emptyFolderTitle => 'Leerer Ordner';

  @override
  String get emptyFolderMessage =>
      'Verwenden Sie die Aktion „Hinzufügen“, um Dateien zu erstellen oder vom Gerät zu importieren.';

  @override
  String get noResultsTitle => 'Keine Ergebnisse';

  @override
  String noResultsForQueryMessage(String query) {
    return 'Nichts in diesem Ordner entspricht „$query“.';
  }

  @override
  String get playlistScrollModeMenu => 'Wiedergabelisten-Scrollmodus';

  @override
  String get playlistScrollHorizontalLabel => 'Horizontal';

  @override
  String get playlistScrollVerticalPageLabel => 'Vertikal seitenweise';

  @override
  String get playlistScrollVerticalContinuousLabel => 'Vertikal fortlaufend';

  @override
  String get redoTooltip => 'Wiederholen';

  @override
  String get autosavingLabel => 'Automatisches Speichern…';

  @override
  String get savingLabel => 'Wird gespeichert…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Kamera getrennt: $message';
  }

  @override
  String get unknownErrorFallback => 'unbekannter Fehler';

  @override
  String get panoramaModeWide => 'Breit';

  @override
  String get panoramaStitching => 'Panorama wird zusammengesetzt…';

  @override
  String panoramaShotCount(int count) {
    return 'Aufnahmen: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor => 'Warte auf den Bewegungssensor…';

  @override
  String get panoramaStartSphereHint =>
      'Tippe auf den Auslöser und richte das Gerät nacheinander auf jeden Punkt';

  @override
  String get panoramaStartWideHint =>
      'Tippe auf den Auslöser und schwenke dann gleichmäßig';

  @override
  String get panoramaHoldStillHint => 'Stillhalten…';

  @override
  String get panoramaKeepVerticallyAlignedHint => 'Senkrecht ausrichten';

  @override
  String get panoramaKeepLevelHint => 'Halte das Smartphone waagerecht';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Auf einen Punkt zielen (oder stillhalten, um auszulösen)';

  @override
  String get panoramaSlowDownHint => 'Langsamer bewegen';

  @override
  String get panoramaAimAtDotHint => 'Auf einen Punkt zielen';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Folge der Linie — tippe zum Beenden auf $done';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'Dieses Gerät hat keinen Bewegungssensor für Panoramen';

  @override
  String get panoramaRearCameraRequiredError =>
      'Für Panoramen wird die Rückkamera benötigt';

  @override
  String get panoramaNotEnoughPhotosError =>
      'Zu wenige Fotos. Schwenke noch etwas weiter.';

  @override
  String get panoramaStitchFailedError =>
      'Panorama konnte nicht zusammengesetzt werden';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Kamera- und Mikrofonberechtigung erforderlich.';

  @override
  String cameraErrorMessage(String error) {
    return 'Kamerafehler: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => 'Fotoaufnahme fehlgeschlagen';

  @override
  String get cameraRecordingFailedMessage => 'Aufnahme fehlgeschlagen';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Aufnahme fehlgeschlagen: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'Aufnahme war zu kurz zum Speichern';

  @override
  String get cameraCouldNotSaveRecordingMessage =>
      'Aufnahme konnte nicht gespeichert werden';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'Aufnahme konnte nicht gespeichert werden. Sie ist weiterhin zum erneuten Versuch verfügbar.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'Nicht genug Platz im Tresor. Speicher freigeben und erneut versuchen.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'Aufnahme konnte nicht gespeichert werden: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Anwendung';

  @override
  String get aboutTagline =>
      'Kostenlos · Open Source · Offline verschlüsselter Tresor';

  @override
  String get aboutVersionTitle => 'Version';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => 'Neuigkeiten';

  @override
  String get aboutWhatsNewSubtitle =>
      'Aktuelle Änderungen und Versionshinweise ansehen';

  @override
  String get aboutPrivacySecurityTitle => 'Datenschutz & Sicherheit';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'Keine Telemetrie, Entschlüsselung erfolgt im Speicher';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'Keine Telemetrie, Entschlüsselung im Arbeitsspeicher und was das System behalten kann';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'Kein Netzwerkzugriff, Entschlüsselung erfolgt im Speicher';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Unterstützte Formate';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt & LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Standard- und versteckte Volumes, benutzerdefinierter PIM, Schlüsseldateien, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker & BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'Benutzerkennwörter und Unterstützung für 48-stellige numerische Wiederherstellungsschlüssel';

  @override
  String get aboutDirectoryVaultsTitle => 'Ordner-Tresore';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM & SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 Chiffren)';

  @override
  String get aboutVhdTitle => 'Virtuelle Festplatten (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'BAT-Übersetzung für feste und dynamisch erweiterbare Datenträgerabbilder';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Native Kern-Engine';

  @override
  String get aboutCompiledLibrariesTitle => 'Kompilierte C++-Bibliotheken';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (ARMv8-Hardwarekryptografie & SHA-2)\n• libavif & libgav1 (nativer AVIF-Bilddecoder)\n• libarchive v3.8.9 (Archiv-Engine für ZIP, 7-Zip, RAR & TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 & exFAT)\n• Tuxera NTFS-3G & eingebettetes mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR-Code-Scan)\n• cJSON v1.7.18 (LUKS2- & Cryptomator-Metadaten)';

  @override
  String get aboutCommunitySectionHeader => 'Community & Open Source';

  @override
  String get aboutReportIssueTitle => 'Problem melden';

  @override
  String get aboutReportIssueSubtitle =>
      'Einen Fehler gefunden? Ein Issue auf GitHub einreichen';

  @override
  String get reportIssueSheetTitle => 'Problem melden';

  @override
  String get reportIssueSheetSubtitle =>
      'Die passendste Option wählen — öffnet ein vorausgefülltes GitHub-Formular';

  @override
  String get reportIssueBugTitle => 'Fehlerbericht';

  @override
  String get reportIssueContainerTitle => 'Container-/Tresor-Problem';

  @override
  String get reportIssueContainerSubtitle =>
      'Problem beim Entsperren, Einbinden oder formatspezifisches Problem';

  @override
  String get reportIssueFeatureTitle => 'Funktionswunsch';

  @override
  String get reportIssueOtherTitle => 'Etwas anderes';

  @override
  String get reportIssueOtherSubtitle => 'Alle Vorlagen auf GitHub durchsuchen';

  @override
  String get aboutContributorsTitle => 'Mitwirkende';

  @override
  String get aboutContributorsSubtitle =>
      'Menschen, die beim Erstellen von VaultExplorer geholfen haben';

  @override
  String get aboutLicensesTitle => 'Open-Source-Lizenzen';

  @override
  String get aboutLicensesSubtitle =>
      'In dieser App verwendete Bibliotheken von Drittanbietern';

  @override
  String get aboutFooterMadeWithLove => 'Mit ❤ für den Datenschutz gemacht.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — ein kostenloser, quelloffener, Offline-Tresor für Android und Desktop.\n\nSpeichern Sie Passwörter, Notizen und Dateien in einem verschlüsselten Container (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Teilbaren Link in die Zwischenablage kopiert';

  @override
  String get aboutPrivacySheetTitle => 'Datenschutz & Datensicherheit';

  @override
  String get aboutPrivacySheetSubtitle =>
      '100 % offline, lokal gespeichertes Sicherheitskonzept';

  @override
  String get privacyPointNoNetworkTitle => 'Kein Netzwerkzugriff erforderlich';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer fordert die Berechtigung android.permission.INTERNET nicht an und kann daher kein Netzwerk nutzen.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer enthält weder Analysen noch Telemetrie. Die Medienwiedergabe erreicht den integrierten Player über eine rein lokale Verbindung auf diesem Computer, die durch ein zufälliges Token geschützt ist.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'Entschlüsselung und Neuverschlüsselung finden im Arbeitsspeicher statt. Einige wenige Aktionen legen lesbare Daten auf diesem Computer ab: das Exportieren, das Öffnen einer Datei in einer anderen App und die Vorschau einer Datei aus einem Archiv. Archivvorschauen nutzen einen privaten Ordner, den nur Ihr Konto öffnen kann; er wird geleert, wenn Sie den Tresor sperren oder die App schließen. Große Änderungen an CryFS-Tresoren werden im Arbeitsspeicher oder in einer verschlüsselten Auslagerungsdatei gehalten.';

  @override
  String get privacyPointSavedVaultsTitleDesktop => 'Gespeicherte Tresorliste';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'Namen, Pfade und Entsperrmethoden der Tresore, die Sie sich merken möchten, werden in einer verschlüsselten Datei im lokalen Anwendungsdaten-Ordner Ihres Kontos gespeichert, nicht in „Dokumente“ oder einem synchronisierten Ordner. Aktivieren Sie in den Einstellungen „Tresorliste nicht speichern“, um sie nur im Arbeitsspeicher zu halten. Ältere Versionen haben diese Liste unverschlüsselt in „Dokumente“ gespeichert; falls dieser Ordner mit der Cloud synchronisiert wird, löschen Sie dort die alte Datei containers_v2.json.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'Was das System dennoch behalten kann';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Alles, was Sie exportieren, in einer anderen App öffnen, einhängen oder herauskopieren, verlässt den Schutz von VaultExplorer: Die empfangende App kann eine Kopie behalten, und Ihr Betriebssystem speichert möglicherweise Listen zuletzt verwendeter Dateien, Absturz- oder Speicherabbilder sowie Installationsspuren. Nutzen Sie diese Aktionen nur für das, was Sie wirklich brauchen.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Im Speicher entschlüsselt';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'Ent- und Neuverschlüsselung erfolgen im Arbeitsspeicher. Die wenigen Vorgänge, die eine temporäre Datei brauchen (etwa Videoaufnahme oder Export), legen sie im privaten App-Speicher ab und überschreiben sie danach mit Nullen.';

  @override
  String get privacyPointNoAnalyticsTitle => 'Keine Analyse oder Telemetrie';

  @override
  String get privacyPointNoAnalyticsBody =>
      'Keine Absturzberichte, kein Nutzungs-Tracking und keine Drittanbieter-SDKs, die Daten über dich oder dein Gerät erfassen.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'Geheimnisse bleiben im Anmeldeinformationsspeicher des Systems';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Gemerkte Passwörter und Schlüssel werden mit dem Anmeldeinformationsschutz Ihres Betriebssystems (Windows DPAPI oder der Linux-Schlüsselbund) gespeichert, nicht in eigenen Dateien von VaultExplorer.';

  @override
  String get privacyPointKeystoreTitle =>
      'Geheimnisse bleiben im Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Gespeicherte Passwörter, Muster und zwischengespeicherte abgeleitete Schlüssel werden mit AES-GCM und einem Schlüssel im Android Keystore verschlüsselt (hardwaregestützt, sofern unterstützt).';

  @override
  String get privacyPointPosixTitle => 'POSIX-Beschleunigung & Speicherzugriff';

  @override
  String get privacyPointPosixBody =>
      'Dateien in Ordner-Tresoren werden wenn möglich direkt gelesen und geschrieben, an Androids langsamerer SAF-Schicht vorbei.';

  @override
  String get privacyPointScreenClipboardTitle =>
      'Bildschirm- & Zwischenablageschutz';

  @override
  String get privacyPointScreenClipboardBody =>
      'Blockierung der Task-Switcher-Vorschau, optionale Screenshot-Blockierung (FLAG_SECURE) sowie automatische Bereinigung beschädigter Zwischenablagen bei Fensterfokus. Aus Tresor-Elementen kopierte Passwörter werden ab Android 13 als sensibel markiert und nach 30 Sekunden automatisch gelöscht, wenn sie unangetastet bleiben.';

  @override
  String get privacyPointMaskModeTitle => 'Maskenmodus';

  @override
  String get privacyPointMaskModeBody =>
      'Tarnt die App optional als funktionierenden lokalen Dateimanager mit anderem Symbol und Namen. Den Titel 2 Sekunden gedrückt halten, um den Tresor zu öffnen.';

  @override
  String get privacyPointExternalLinksTitle =>
      'Externe Links öffnen im Browser';

  @override
  String get privacyPointExternalLinksBody =>
      'Links werden im Standardbrowser geöffnet.';

  @override
  String get truncatedListingWarning =>
      'Die ersten 50.000 Elemente werden angezeigt — dieser Ordner enthält weitere Dateien.';

  @override
  String get masonryStyleLabel => 'Mauerwerk-Layout';

  @override
  String get masonryStyleRows => 'Bündige Zeilen';

  @override
  String get masonryStyleColumns => 'Spalten';

  @override
  String get gridCornerStyleLabel => 'Ecken der Miniaturansichten';

  @override
  String get gridCornerRoundedLabel => 'Abgerundet';

  @override
  String get gridCornerSquareLabel => 'Eckig';

  @override
  String get gridSpacingLabel => 'Abstand der Miniaturansichten';

  @override
  String get gridSpacingNone => 'Keiner';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'An Rasterzellengröße anpassen';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Automatische Größe · $quality % Qualität';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size px · $quality% Qualität';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Symbolleisten-Layout';

  @override
  String get listViewOptionsSectionHeader => 'Listenansicht-Optionen';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Spalten der detaillierten Listenansicht';

  @override
  String get galleryGridViewSectionHeader => 'Galerie-Rasteransicht';

  @override
  String get browserLayoutSectionHeader => 'Browser-Layout';

  @override
  String get mediaViewerSectionHeader => 'Medienbetrachter';

  @override
  String get viewModeAction => 'Ansichtsmodus';

  @override
  String get sortAction => 'Sortieren';

  @override
  String get playMediaAction => 'Medien abspielen';

  @override
  String get libraryTabAlbums => 'Alben';

  @override
  String get libraryTabArtists => 'Künstler';

  @override
  String get libraryTabGenres => 'Genres';

  @override
  String get libraryTabTracks => 'Titel';

  @override
  String get libraryTabFolders => 'Ordner';

  @override
  String get nowPlayingQueue => 'Warteschlange';

  @override
  String get nowPlayingShuffle => 'Zufallswiedergabe';

  @override
  String get nowPlayingRepeatOff => 'Wiederholung aus';

  @override
  String get nowPlayingRepeatAll => 'Alle wiederholen';

  @override
  String get nowPlayingRepeatOne => 'Diesen Titel wiederholen';

  @override
  String get nowPlayingOpenViewer => 'Im Mediaplayer öffnen';

  @override
  String get nowPlayingCollapse => 'Player minimieren';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ordner',
      one: '1 Ordner',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Musik suchen';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bisher $count Audiodateien',
      one: 'bisher 1 Audiodatei',
    );
    return 'Ordner werden durchsucht... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Tags werden gelesen... $read von $total';
  }

  @override
  String get libraryScanStop => 'Stopp';

  @override
  String get libraryEmptyTitle => 'Keine Musik gefunden';

  @override
  String get libraryEmptyMessage =>
      'Keine Audiodateien in diesem Tresor, oder ihre Ordner konnten nicht gelesen werden.';

  @override
  String get libraryNoResults => 'Keine Treffer für Ihre Suche';

  @override
  String get libraryUnknownArtist => 'Unbekannter Künstler';

  @override
  String get libraryUnknownAlbum => 'Unbekanntes Album';

  @override
  String get libraryUnknownGenre => 'Unbekanntes Genre';

  @override
  String get libraryVariousArtists => 'Verschiedene Künstler';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Alben',
      one: '1 Album',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'Wiedergabe';

  @override
  String get libraryShuffleAll => 'Zufallswiedergabe';

  @override
  String get libraryMenuRescan => 'Nach Änderungen suchen';

  @override
  String get libraryMenuRebuild => 'Alle Tags neu einlesen';

  @override
  String get libraryMenuDeleteSaved => 'Gespeicherten Index löschen';

  @override
  String get libraryMenuDeleteSavedDone => 'Gespeicherter Index gelöscht';

  @override
  String get libraryIncompleteNote =>
      'Einige Ordner konnten nicht gelesen werden, daher werden möglicherweise gelöschte Dateien noch angezeigt.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien konnten nicht gelesen werden',
      one: '1 Datei konnte nicht gelesen werden',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'Sortieren';

  @override
  String get librarySortTitle => 'Titel';

  @override
  String get librarySortArtist => 'Künstler';

  @override
  String get librarySortYear => 'Jahr';

  @override
  String get librarySortRecentlyAdded => 'Kürzlich hinzugefügt';

  @override
  String get librarySortName => 'Name';

  @override
  String get librarySortTrackCount => 'Anzahl der Titel';

  @override
  String get librarySortLength => 'Dauer';

  @override
  String get librarySortReverse => 'Umgekehrte Reihenfolge';

  @override
  String get musicModeAction => 'Musikmodus';

  @override
  String get musicModeMenuFolders => 'Musikordner';

  @override
  String get musicModeMenuTurnOff => 'Musikmodus deaktivieren';

  @override
  String get libraryStorageInVault => 'Index in diesem Tresor gespeichert';

  @override
  String get libraryStorageThisDevice =>
      'Index verschlüsselt auf diesem Gerät gespeichert';

  @override
  String get musicScopeMessage =>
      'Wählen Sie aus, was der Musikmodus enthalten soll.';

  @override
  String get musicScopeAll => 'Alles an diesem Speicherort';

  @override
  String get musicScopeAllHint =>
      'Durchsucht alle Ordner. Bei großen Speicherorten langsamer.';

  @override
  String get musicScopeChoose => 'Nur bestimmte Ordner';

  @override
  String get musicScopeAddFolder => 'Ordner hinzufügen';

  @override
  String get musicScopeNoFolders => 'Noch keine Ordner ausgewählt';

  @override
  String get musicScopeStart => 'Starten';

  @override
  String get musicScopePickerAdd => 'Diesen Ordner hinzufügen';

  @override
  String get musicScopePickerEmpty => 'Keine Unterordner vorhanden';

  @override
  String get musicScopePickerRoot => 'Oberste Ebene';

  @override
  String get musicScopeRemoveFolder => 'Ordner entfernen';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Künstler',
      one: '1 Künstler',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Genres',
      one: '1 Genre',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return 'Es werden $_temp0 aus $source abgespielt. Der Rest liegt an anderen Orten.';
  }

  @override
  String get musicCoverChoose => 'Coverbild auswählen';

  @override
  String get musicCoverRemove => 'Benutzerdefiniertes Cover entfernen';

  @override
  String get musicCoverFailed =>
      'Dieses Bild konnte nicht als Cover verwendet werden';

  @override
  String get musicMiniPrevious => 'Vorheriger Titel';

  @override
  String get musicMiniNext => 'Nächster Titel';

  @override
  String get musicMiniPlay => 'Abspielen';

  @override
  String get musicMiniPause => 'Pause';

  @override
  String get musicMiniStop => 'Wiedergabe stoppen';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free frei / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Vol $volId · Eingebunden';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Nutzbare Laufwerkskapazität: $mb MB. Darf nicht überschritten werden.';
  }

  @override
  String get unlockMethodManualPassword => 'Manuelles Passwort';

  @override
  String get unlockMethodRememberPassword => 'Passwort merken';

  @override
  String get unlockMethodBiometrics => 'Biometrische Entsperrung';

  @override
  String get unlockMethodPattern => 'Muster-Entsperrung';

  @override
  String get unlockMethodPin => 'PIN-Entsperrung';

  @override
  String get unlockMethodSubtitlePassword => 'Das Passwort jedes Mal eingeben';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Sicher im Android Keystore gespeichert';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Fingerabdruck oder Gesicht zum Entsperren verwenden';

  @override
  String get unlockMethodSubtitlePattern =>
      'Zum Entsperren ein Muster zeichnen';

  @override
  String get unlockMethodSubtitlePin => 'PIN zum Entsperren eingeben';

  @override
  String get videoDecoderUnavailableError =>
      'Video-Decoder nicht verfügbar — Hardware-Codec-Konflikt';

  @override
  String get mediaStreamInitFailedError =>
      'Initialisierung des Medienstreams fehlgeschlagen';

  @override
  String get invalidAvifImage => 'Ungültiges AVIF-Bild';

  @override
  String get verbImport => 'Importieren';

  @override
  String get verbImported => 'Importiert';

  @override
  String get verbExported => 'Exportiert';

  @override
  String get verbMoved => 'Verschoben';

  @override
  String get verbCopied => 'Kopiert';

  @override
  String get verbDeleted => 'Gelöscht';

  @override
  String get verbImporting => 'Wird importiert';

  @override
  String get verbExporting => 'Wird exportiert';

  @override
  String get verbMoving => 'Wird verschoben';

  @override
  String get verbCopying => 'Wird kopiert';

  @override
  String get verbDeleting => 'Wird gelöscht';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente $verb',
      one: '1 Element $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count übersprungen';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count fehlgeschlagen';
  }

  @override
  String get statusCancelled => 'Abgebrochen';

  @override
  String get statusFailed => 'Fehlgeschlagen';

  @override
  String get statusCompleted => 'Abgeschlossen';

  @override
  String get fileOpCheckingSpace => 'Verfügbarer Speicherplatz wird geprüft…';

  @override
  String get fileOpResolvingConflicts => 'Konflikte werden gelöst…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'Nicht genug Speicherplatz — benötigt $required, nur $free frei';
  }

  @override
  String get fileOpMoveFailed => 'Verschieben fehlgeschlagen';

  @override
  String get fileOpCopyFailed => 'Kopieren fehlgeschlagen';

  @override
  String get fileOpDeleteFailed => 'Löschen fehlgeschlagen';

  @override
  String get fileOpDiskFull => 'Speicher voll';

  @override
  String get fileOpImporting => 'Wird importiert…';

  @override
  String get fileOpExporting => 'Wird exportiert…';

  @override
  String fileOpImportingName(String name) {
    return '$name wird importiert…';
  }

  @override
  String fileOpExportingName(String name) {
    return '$name wird exportiert…';
  }

  @override
  String fileOpMovingName(String name) {
    return '$name wird verschoben…';
  }

  @override
  String fileOpCopyingName(String name) {
    return '$name wird kopiert…';
  }

  @override
  String get fileOpDeleting => 'Wird gelöscht…';

  @override
  String fileOpDeletingName(String name) {
    return '$name wird gelöscht…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente entfernt',
      one: '1 Element entfernt',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'Alle Unterordner durchsuchen…';

  @override
  String get deepSearchEnabledTooltip =>
      'Unterordner werden durchsucht — tippen für nur aktuellen Ordner';

  @override
  String get deepSearchDisabledTooltip =>
      'Aktueller Ordner wird durchsucht — tippen, um Unterordner zu durchsuchen';

  @override
  String get filterAction => 'Filtern';

  @override
  String get bookmarkAction => 'Lesezeichen hinzufügen';

  @override
  String get unbookmarkAction => 'Lesezeichen entfernen';

  @override
  String get bookmarkSelectedAction => 'Lesezeichen für Ausgewählte hinzufügen';

  @override
  String get unbookmarkSelectedAction =>
      'Lesezeichen bei Ausgewählten entfernen';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente als Lesezeichen gespeichert',
      one: '1 Element als Lesezeichen gespeichert',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente aus Lesezeichen entfernt',
      one: '1 Element aus Lesezeichen entfernt',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Lesezeichenleiste anzeigen';

  @override
  String get showBookmarkBarDesc =>
      'Als Lesezeichen gespeicherte Elemente in einer Lesezeichenleiste oder Seitenleiste anzeigen';

  @override
  String get bookmarkBarSectionHeader => 'Lesezeichenleiste';

  @override
  String get noBookmarksYet => 'Noch keine Lesezeichen gespeichert';

  @override
  String get reorderBookmarksTitle => 'Lesezeichen neu anordnen';

  @override
  String get drawerBookmarksSectionTitle => 'Lesezeichen';

  @override
  String get openAction => 'Öffnen';

  @override
  String get bookmarkTargetMissing =>
      'Das Element dieses Lesezeichens existiert nicht mehr';

  @override
  String get navBarVaultsLabel => 'Tresore';

  @override
  String get navBarToolsLabel => 'Werkzeuge';

  @override
  String get toolsSearchHint => 'Werkzeuge durchsuchen…';

  @override
  String get toolsSectionContainerUtilities => 'Container-Dienstprogramme';

  @override
  String get toolsSectionFileCryptography => 'Dateiverschlüsselung';

  @override
  String get toolsSectionStorageDiagnostics => 'Speicher & Diagnose';

  @override
  String get toolContainerSplitterTitle => 'Teilen & Zusammenführen';

  @override
  String get toolContainerSplitterSubtitle =>
      'Einen Container in Teile aufteilen oder wieder zusammenführen';

  @override
  String get toolContainerRepairTitle => 'Prüfen & Reparieren';

  @override
  String get toolContainerRepairSubtitle =>
      'Header- oder Dateisystemprobleme diagnostizieren';

  @override
  String get toolSingleFileCryptoTitle => 'Dateien ver-/entschlüsseln';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Eine oder mehrere Dateien ohne vollständigen Container schützen';

  @override
  String get toolStorageAnalyzerTitle => 'Speicheranalyse';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'Sieh nach, was im lokalen Speicher oder in einem eingebundenen Tresor Platz belegt.';

  @override
  String get toolDuplicateFinderTitle => 'Duplikat-Dateisuche';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Byte-identische Duplikate finden und entfernen, um Speicherplatz freizugeben';

  @override
  String get toolHashVerifierTitle => 'Datei-Prüfsumme & Hash-Verifizierung';

  @override
  String get toolHashVerifierSubtitle =>
      'Überprüfen Sie mit MD5/SHA-Prüfsummen, dass große Dateien nicht beschädigt wurden';

  @override
  String get hashVerifierModeCompute => 'Berechnen';

  @override
  String get hashVerifierModeVerify => 'Überprüfen';

  @override
  String get hashVerifierSelectSourceTitle => 'Dateiquelle auswählen';

  @override
  String get hashVerifierAlgorithmsLabel => 'Algorithmen';

  @override
  String get hashVerifierNoAlgorithmSelected =>
      'Wählen Sie mindestens einen Algorithmus aus';

  @override
  String get hashVerifierFilesLabel => 'Zu hashende Dateien';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hashes berechnen',
      one: 'Hash berechnen',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'Datei $current von $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Abgebrochen.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien konnten nicht gehasht werden',
      one: '1 Datei konnte nicht gehasht werden',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'In die Zwischenablage kopiert';

  @override
  String get hashVerifierExportManifestButton => 'Als Manifest exportieren';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Manifest-Algorithmus';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Gespeichert unter $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Manifest laden';

  @override
  String get hashVerifierChangeManifestButton => 'Ändern';

  @override
  String get hashVerifierManifestLabel => 'Manifest-Datei';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
      zero: 'Keine Einträge',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'Alle Dateien aus diesem Ordner hinzufügen';

  @override
  String get hashVerifierAddFilesToVerifyButton =>
      'Dateien zur Überprüfung hinzufügen';

  @override
  String get hashVerifierVerifyAllButton => 'Alle überprüfen';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Datei $current von $total wird überprüft';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok übereinstimmend, $mismatch nicht übereinstimmend, $missing fehlend';
  }

  @override
  String get hashVerifierStatusMatch => 'Übereinstimmung';

  @override
  String get hashVerifierStatusMismatch => 'Abweichung';

  @override
  String get hashVerifierStatusMissing => 'Datei nicht hinzugefügt';

  @override
  String get hashVerifierStatusPending => 'Noch nicht überprüft';

  @override
  String get hashVerifierExpectedLabel => 'Erwartet';

  @override
  String get hashVerifierActualLabel => 'Tatsächlich';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zusätzliche Dateien nicht im Manifest aufgeführt',
      one: '1 zusätzliche Datei nicht im Manifest aufgeführt',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Laden Sie eine Manifest-Datei, um zu beginnen';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'Keine Prüfsummeneinträge in dieser Datei gefunden';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'Manifest konnte nicht gelesen werden: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien aus dem Tresorordner hinzugefügt',
      one: '1 Datei aus dem Tresorordner hinzugefügt',
      zero: 'Keine neuen Dateien gefunden',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Tresor';

  @override
  String get hashVerifierVaultPickerLabel => 'Tresor';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'Derzeit sind keine Tresore eingebunden';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Gesamten Tresor prüfen';

  @override
  String get hashVerifierVaultScanningLabel => 'Tresor wird durchsucht…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien gefunden',
      one: '1 Datei gefunden',
      zero: 'Noch keine Dateien gefunden',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'Gesamten Tresor prüfen?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Prüfung starten';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Prüfe $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => 'Tresorprüfung abgeschlossen';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien geprüft',
      one: '1 Datei geprüft',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$size verarbeitet';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erfolgreich',
      one: '1 erfolgreich',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fehlgeschlagen',
      one: '1 fehlgeschlagen',
      zero: '0 fehlgeschlagen',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Verstrichen: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage => 'Tresorprüfung abgebrochen.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Tresorprüfung fehlgeschlagen: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'Neue Prüfung';

  @override
  String get hashVerifierVaultActionComputeTitle => 'Gesamten Tresor berechnen';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Gesamten Tresor überprüfen';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Zum Prüfen eines ganzen Tresors wird ein Manifest aus einem Tresor benötigt.';

  @override
  String get duplicateFinderTargetLabel => 'Ziel-Tresor';

  @override
  String get duplicateFinderTargetAllVaults => 'Alle geöffneten Tresore';

  @override
  String get duplicateFinderStartScan => 'Scan starten';

  @override
  String get duplicateFinderCancelScan => 'Scan abbrechen';

  @override
  String get duplicateFinderRescan => 'Erneut scannen';

  @override
  String get duplicateFinderScanningStage1 =>
      'Stufe 1: Indizierung & Größengruppierung...';

  @override
  String get duplicateFinderScanningStage2 =>
      'Stufe 2: Teilweise Datei-Header werden geprüft...';

  @override
  String get duplicateFinderScanningStage3 =>
      'Stufe 3: Vollständige Byte-Hashes werden überprüft...';

  @override
  String get duplicateFinderNoDuplicatesTitle => 'Keine Duplikate gefunden';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'Keine Duplikate — alle geprüften Dateien sind einzigartig.';

  @override
  String get duplicateFinderSelectRedundant => 'Überflüssige auswählen';

  @override
  String get duplicateFinderSelectAll => 'Alle auswählen';

  @override
  String get duplicateFinderOriginalLabel => 'Original';

  @override
  String get duplicateFinderDuplicateLabel => 'Duplikat';

  @override
  String get duplicateFinderConfirmDeleteTitle => 'Duplikat-Dateien löschen?';

  @override
  String get duplicateFinderSearchHint =>
      'Duplikate nach Dateiname oder Pfad suchen...';

  @override
  String get toolNotImplementedYetMessage =>
      'Noch nicht verfügbar — kommt in einem künftigen Update.';

  @override
  String get splitJoinModeSplit => 'Teilen';

  @override
  String get splitJoinModeJoin => 'Zusammenführen';

  @override
  String get splitSourceFileLabel => 'Quelldatei';

  @override
  String get splitChunkSizeLabel => 'Teilgröße';

  @override
  String get splitChunkSizeCustomLabel => 'Benutzerdefinierte Größe (MB)';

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
  String get splitChunkSizeCustom => 'Benutzerdefiniert';

  @override
  String get splitContainerButton => 'Container teilen';

  @override
  String get joinFirstPartLabel => 'Erster Teil';

  @override
  String get joinOutputFileNameLabel => 'Ausgabe-Dateiname';

  @override
  String get joinContainerButton => 'Dateien zusammenführen';

  @override
  String get chooseFileButton => 'Datei auswählen';

  @override
  String get chooseFolderButton => 'Ordner auswählen';

  @override
  String get noFileSelectedLabel => 'Keine Datei ausgewählt';

  @override
  String get noFolderSelectedLabel => 'Kein Ordner ausgewählt';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'Container erfolgreich geteilt';

  @override
  String get joinContainerSuccessMessage =>
      'Dateien erfolgreich zusammengeführt';

  @override
  String get cryptoDirectionEncrypt => 'Verschlüsseln';

  @override
  String get cryptoDirectionDecrypt => 'Entschlüsseln';

  @override
  String get singleFileCryptoInputFileLabel => 'Eingabedateien';

  @override
  String get singleFileCryptoCipherLabel => 'Verschlüsselung';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Originaldateien nach der Verschlüsselung löschen';

  @override
  String get agePassphraseOnly =>
      'age-Dateien werden nur durch eine Passphrase geschützt. Schlüsseldateien können nicht verwendet werden.';

  @override
  String get ageNotPassphraseError =>
      'Diese age-Datei ist für einen öffentlichen Schlüssel statt mit einer Passphrase verschlüsselt und kann hier nicht geöffnet werden.';

  @override
  String get ageWorkFactorError =>
      'Der Arbeitsfaktor des Passworts dieser age-Datei ist höher, als diese App unterstützt.';

  @override
  String get qrBackupButton => 'Papier-Backup (QR / PDF)';

  @override
  String get qrBackupTitle => 'Papier-Backup';

  @override
  String get qrBackupHint =>
      'Dieser Code enthält die verschlüsselte Datei, nicht die Passphrase. Speichern oder drucken Sie ihn und bewahren Sie die Passphrase woanders auf.';

  @override
  String get qrBackupFailedError =>
      'QR-Code konnte nicht erstellt werden. Ein Code fasst höchstens etwa 1,9 KiB, die Datei ist möglicherweise zu groß.';

  @override
  String get qrNotAgeError => 'Dieser QR-Code enthält keine age-Datei.';

  @override
  String get cryptoAddTextButton => 'Text hinzufügen';

  @override
  String get cryptoPasteTextButton => 'Text einfügen';

  @override
  String get cryptoTextFieldLabel => 'Zu verschlüsselnder Text';

  @override
  String get cryptoPasteFieldLabel => 'Verschlüsselter Text';

  @override
  String get cryptoTextNameLabel => 'Name';

  @override
  String get cryptoRemoveTextTooltip => 'Text entfernen';

  @override
  String get cryptoTextMemoryNote =>
      'Bleibt im Arbeitsspeicher. Gespeichert wird nur das verschlüsselte Ergebnis.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente ausgewählt',
      one: '1 Element ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Text verschlüsseln';

  @override
  String get cryptoDecryptTextButton => 'Text entschlüsseln';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente verschlüsseln',
      one: '1 Element verschlüsseln',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente entschlüsseln',
      one: '1 Element entschlüsseln',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Nur anzeigen, nicht speichern';

  @override
  String get cryptoDecryptAndShowButton => 'Entschlüsseln und anzeigen';

  @override
  String get cryptoEmptyTextError =>
      'Geben Sie zuerst Text ein oder fügen Sie ihn ein.';

  @override
  String get cryptoNotArmoredError =>
      'Das ist kein vollständiger age-Textblock. Die BEGIN- und die END-Zeile müssen dabei sein.';

  @override
  String get cryptoViewTooLargeError =>
      'Zu groß für die Anzeige. Schalten Sie „Nur anzeigen“ aus, um eine Datei zu speichern.';

  @override
  String get cryptoCopiedMessage => 'Kopiert';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size von $max Bytes: passt in ein Papier-Backup';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size von $max Bytes: zu lang für ein Papier-Backup';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'Nur in VaultExplorer zu öffnen. Schlüsseldateien sind möglich.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'AES-Crypt-Format (.aes). Ohne Schlüsseldateien auch mit anderen AES-Crypt-Apps zu öffnen.';

  @override
  String get cryptoCipherNoteAge =>
      'Standardformat age: auch mit age, rage und anderen age-Werkzeugen zu öffnen. Als Papier-Backup druckbar.';

  @override
  String get paperBackupTitleLabel => 'Titel';

  @override
  String get paperBackupNotesLabel => 'Notizen';

  @override
  String get paperBackupClearTextWarning =>
      'Titel und Notizen werden unverschlüsselt gedruckt. Schreiben Sie dort weder das Geheimnis noch die Passphrase hinein.';

  @override
  String get paperBackupDefaultTitle => 'Verschlüsselte Textsicherung';

  @override
  String get paperBackupCopyText => 'Text kopieren';

  @override
  String get paperBackupSaveImage => 'PNG speichern';

  @override
  String get paperBackupSavePdf => 'PDF speichern';

  @override
  String get paperBackupPdfSaved => 'PDF gespeichert';

  @override
  String get paperBackupInstructions =>
      'Wiederherstellen: Scannen Sie den Code mit VaultExplorer (Entschlüsseln, dann QR-Code scannen) oder tippen Sie den Block unten exakt wie gedruckt in eine Textdatei ab. Öffnen Sie diese mit Ihrer Passphrase in VaultExplorer oder mit dem Werkzeug age: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien verschlüsseln',
      one: 'Datei verschlüsseln',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien entschlüsseln',
      one: 'Datei entschlüsseln',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fertig — $count Dateien verarbeitet',
      one: 'Fertig',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$succeeded von $total Dateien verarbeitet — $failed fehlgeschlagen';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Dateien hinzufügen';

  @override
  String get singleFileCryptoClearFilesButton => 'Löschen';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien ausgewählt',
      one: '1 Datei ausgewählt',
      zero: 'Keine Dateien ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'Datei $current von $total';
  }

  @override
  String get repairTargetStepTitle => 'Ziel auswählen';

  @override
  String get repairTargetUnmountedFileOption => 'Nicht eingebundene Datei';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Einen Backup-Header auf einem noch nicht geöffneten Container wiederherstellen';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Eine Dateisystemprüfung auf einem bereits geöffneten Tresor ausführen';

  @override
  String get repairNoMountedVolumes => 'Derzeit sind keine Tresore eingebunden';

  @override
  String get repairScanButton => 'Diagnosescan ausführen';

  @override
  String get repairDiagnosisHealthy => 'Keine Probleme gefunden';

  @override
  String get repairDiagnosisHeaderCorrupted => 'Header beschädigt';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'Dateisystem unsauber / unsauber ausgehängt';

  @override
  String get repairRestoreBackupHeaderButton =>
      'Backup-Header wiederherstellen';

  @override
  String get repairRunFilesystemCheckButton =>
      'Dateisystemprüfung & Reparatur ausführen';

  @override
  String get repairActionSucceededMessage =>
      'Reparatur erfolgreich abgeschlossen';

  @override
  String get repairActionFailedMessage =>
      'Reparaturaktion war nicht erfolgreich';

  @override
  String get storageAnalyzerTargetLabel => 'Volume';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Nichts zu analysieren';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Zuerst Lokalen Speicher öffnen oder einen Tresor einbinden.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$used von $total verwendet';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'Nach Dateityp';

  @override
  String get storageAnalyzerScanningMessage => 'Volume wird durchsucht…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'Suche nach $count Dateien gestoppt — die Ergebnisse sind möglicherweise unvollständig.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'Keine Dateien gefunden';

  @override
  String get storageCategoryImages => 'Bilder';

  @override
  String get storageCategoryVideos => 'Videos';

  @override
  String get storageCategoryAudio => 'Audio';

  @override
  String get storageCategoryArchives => 'Archive';

  @override
  String get storageAnalyzerTabMap => 'Karte';

  @override
  String get storageAnalyzerTabFolders => 'Ordner';

  @override
  String get storageAnalyzerTabTypes => 'Typen';

  @override
  String get storageAnalyzerTabCleanup => 'Bereinigen';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free frei';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Tresorinhalt: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files Dateien · bisher $size';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Einige Ordner konnten nicht vollständig gelesen werden, daher sind die Summen möglicherweise zu niedrig.';

  @override
  String get storageAnalyzerStaleNotice =>
      'Dieses Volume wurde nach dem Scannen geändert.';

  @override
  String get storageAnalyzerUpOneLevel => 'Eine Ebene nach oben';

  @override
  String get storageAnalyzerEmptyFolder => 'Dieser Ordner ist leer.';

  @override
  String get storageAnalyzerMapHint =>
      'Tippen Sie auf einen Ordner, um ihn zu öffnen. Zum Auswählen gedrückt halten.';

  @override
  String get storageAnalyzerSortFiles => 'Dateianzahl';

  @override
  String get storageAnalyzerAllTypes => 'Alle Typen';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'Größte Dateien · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Vorschläge';

  @override
  String get storageAnalyzerCleanupLarge => 'Große Dateien';

  @override
  String get storageAnalyzerCleanupStale =>
      'Seit über einem Jahr nicht geändert';

  @override
  String get storageAnalyzerCleanupTemp => 'Temporäre und überflüssige Dateien';

  @override
  String get storageAnalyzerCleanupEmpty => 'Leere Ordner';

  @override
  String get storageAnalyzerCleanupReview => 'Prüfen';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Nichts Offensichtliches zu bereinigen. Dieses Volume sieht aufgeräumt aus.';

  @override
  String get storageAnalyzerBiggestFiles => 'Größte Dateien';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Die größten Dateien auf diesem Volume durchsuchen';

  @override
  String get storageAnalyzerAllSuggestions => 'Alle Vorschläge';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count ausgewählt · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Löscht die ausgewählten Elemente endgültig und gibt $size frei. Nicht rückgängig zu machen.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Löscht die ausgewählten Elemente ($files Dateien, einschließlich Ordnerinhalt) endgültig und gibt $size frei. Nicht rückgängig zu machen.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return '$size freigegeben';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return '$deleted gelöscht, aber $failed konnten nicht gelöscht werden. $size freigegeben.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'Es wurde nichts gelöscht.';

  @override
  String get storageAnalyzerDeleteError =>
      'Die ausgewählten Elemente konnten nicht gelöscht werden.';

  @override
  String get storageAnalyzerRescanFolder => 'Diesen Ordner erneut scannen';

  @override
  String get storageAnalyzerSelectAction => 'Auswählen';

  @override
  String get storageAnalyzerSelectAllHere => 'Alle in diesem Ordner auswählen';

  @override
  String get storageAnalyzerOpenFolder => 'Ordner öffnen';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Schlüsseldatei- & Passphrasen-Generator';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Diceware-Passphrasen, benutzerdefinierte Passwörter und Schlüsseldateien mit hoher Entropie erzeugen';

  @override
  String get tabPassphrase => 'Passphrase';

  @override
  String get tabKeyfile => 'Schlüsseldatei';

  @override
  String get modeDiceware => 'Diceware-Passphrase';

  @override
  String get modeCustomPassword => 'Benutzerdefiniertes Passwort';

  @override
  String get keyfileTypeBinary => 'Binäre Schlüsseldatei (.key)';

  @override
  String get keyfileTypeImage => 'Rauschbild-Schlüsseldatei (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Passphrase in die sichere Zwischenablage kopiert';

  @override
  String get copyFingerprintSuccess =>
      'SHA-256-Fingerabdruck in die Zwischenablage kopiert';

  @override
  String get saveKeyfileToVault => 'In eingebundenem Tresor speichern';

  @override
  String get exportKeyfileToStorage => 'Auf Gerätespeicher exportieren';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'Keine geöffneten Tresore verfügbar. Bitte binden Sie zuerst einen Tresor ein.';

  @override
  String get keyfileSelectDestinationVaultTitle => 'Zieltresor auswählen';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'Volume-ID: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'Schlüsseldatei nach $path exportiert';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'Schlüsseldatei in $vaultName gespeichert: $path';
  }

  @override
  String get keyfileWriteFailedMessage =>
      'Schlüsseldatei konnte nicht in den Tresor geschrieben werden';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Fehler beim Speichern im Tresor: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Generiertes Geheimnis';

  @override
  String get copyToClipboardTooltip => 'In die Zwischenablage kopieren';

  @override
  String get generateNewTooltip => 'Neu generieren';

  @override
  String get passphraseStrengthWeak => 'Schwach';

  @override
  String get passphraseStrengthGood => 'Gut';

  @override
  String get passphraseStrengthStrong => 'Stark';

  @override
  String get passphraseStrengthUnbreakable => 'Unknackbar';

  @override
  String get passphraseCrackTimeInstant => '< 1 Sekunde';

  @override
  String get passphraseCrackTimeShort => 'Einige Tage / Monate';

  @override
  String get passphraseCrackTimeCenturies => 'Mehrere Jahrhunderte';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Millionen Jahre';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Stärke: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '$bits Bit Entropie';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Geschätzte Knackzeit: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'EFF-Diceware-Optionen';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Wortanzahl: $count Wörter';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits Bit';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count Wörter';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Worttrennzeichen';

  @override
  String get dicewareSeparatorHyphen => 'Bindestrich ( - )';

  @override
  String get dicewareSeparatorSpace => 'Leerzeichen (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Unterstrich ( _ )';

  @override
  String get dicewareSeparatorDot => 'Punkt ( . )';

  @override
  String get dicewareSeparatorSlash => 'Schrägstrich ( / )';

  @override
  String get dicewareWordCasingLabel => 'Wort-Groß-/Kleinschreibung';

  @override
  String get dicewareCasingLowercase => 'kleinbuchstaben';

  @override
  String get dicewareCasingTitleCase => 'Titelform';

  @override
  String get dicewareCasingUppercase => 'GROSSBUCHSTABEN';

  @override
  String get dicewareAppendDigitLabel => 'Zufällige Ziffer anhängen (0-9)';

  @override
  String get dicewareAppendSymbolLabel => 'Zufälliges Symbol anhängen (!@#\$%)';

  @override
  String get customPasswordOptionsTitle =>
      'Optionen für benutzerdefiniertes Passwort';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Länge: $length Zeichen';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length Zeichen';
  }

  @override
  String get customPasswordUppercaseLabel => 'Großbuchstaben (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Kleinbuchstaben (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Zahlen (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Symbole (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Mehrdeutige ausschließen (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Binäre Schlüsseldateigröße';

  @override
  String get keyfileImageResolutionTitle => 'Rauschbild-Auflösung';

  @override
  String get keyfilePresetBytes64 => '64 Byte (VeraCrypt-Standard)';

  @override
  String get keyfilePresetBytes256 => '256 Byte';

  @override
  String get keyfilePresetBytes2048 => '2 KB';

  @override
  String get keyfilePresetBytes64kb => '64 KB';

  @override
  String get keyfilePresetBytes1mb => '1 MB (Maximale Grenze)';

  @override
  String get keyfilePresetRes64 => '64 x 64 Pixel (~16 KB)';

  @override
  String get keyfilePresetRes256 => '256 x 256 Pixel (~256 KB)';

  @override
  String get keyfilePresetRes512 => '512 x 512 Pixel (~1 MB)';

  @override
  String get keyfileGenerateNewTooltip => 'Neue Schlüsseldatei generieren';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Größe: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'SHA-256-Fingerabdruck';

  @override
  String get keyfileCopyFingerprintTooltip => 'Fingerabdruck kopieren';

  @override
  String get duplicateFinderNoVaultsTitle => 'Keine eingebundenen Tresore';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Mindestens einen Tresor einbinden, um nach Duplikaten zu suchen.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return '$count doppelte Datei(en) ($size) endgültig aus den Tresoren löschen? Nicht rückgängig zu machen.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => 'Dauerhaft löschen';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return '$count Duplikat-Datei(en) erfolgreich gelöscht.';
  }

  @override
  String get duplicateFinderIntroTitle => '3-Stufen-Byte-Gleichheitssuche';

  @override
  String get duplicateFinderStagesDescription =>
      '• Stufe 1: Größengruppierung (sofortiger Metadaten-Durchlauf)\n• Stufe 2: Teilweise Header-Prüfung (16-KB-SHA-256-Header)\n• Stufe 3: Vollständige Hash-Verifizierung (exakte SHA-256-Byte-Übereinstimmung)';

  @override
  String get duplicateFinderScanningVaultFallback =>
      'Tresor wird durchsucht...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Verarbeitung: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'Durchsuchte Dateien: $scanned | Duplikate gefunden: $groups Gruppen ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '$count Duplikatgruppen gefunden';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies Kopien gefunden • $saved Speicherplatz sparen';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '$count Tresore ausgewählt';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Gruppe $groupIndex: $size ($count Kopien gefunden)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Wiederherstellbarer Speicherplatz: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'Datei-Vorschau';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'Dateivorschau für $fileName konnte nicht geöffnet werden';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Fehler bei der Dateivorschau: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '$count Dateien ausgewählt';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$size werden freigegeben';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Ausgewählte löschen ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Stammordner';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Dateien auswählen ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'Ordner ist leer';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return '$count Datei(en) auswählen';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Ordner auswählen ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'Keine Unterordner vorhanden';

  @override
  String get vaultFolderPickerConfirmRootButton => 'Stammordner auswählen';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return '\"$folderName\" auswählen';
  }

  @override
  String get singleFileCryptoSelectInputTitle => 'Eingabedateien auswählen';

  @override
  String get singleFileCryptoFromDeviceTitle => 'Vom Gerätespeicher';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Dateien über die Systemdateiauswahl vom Gerät auswählen';

  @override
  String get singleFileCryptoFromVaultTitle => 'Aus eingebundenem Tresor';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Dateien aus einem geöffneten verschlüsselten Container auswählen';

  @override
  String get singleFileCryptoSelectDestinationTitle => 'Zielordner auswählen';

  @override
  String get singleFileCryptoDeviceFolderTitle => 'Ordner im Gerätespeicher';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Ausgabe in einem Ordner auf dem Gerätespeicher speichern';

  @override
  String get singleFileCryptoVaultFolderTitle =>
      'Ordner im eingebundenen Tresor';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Ausgabe innerhalb eines geöffneten verschlüsselten Containers speichern';

  @override
  String get toolsSectionBackupSync => 'Sicherung & Synchronisierung';

  @override
  String get toolVaultSyncTitle => 'Tresor-Synchronisierung';

  @override
  String get toolVaultSyncSubtitle =>
      'Zwei Tresore vergleichen und fehlende oder neuere Dateien übertragen';

  @override
  String get vaultSyncTapToSelect => 'Tippen, um Tresor & Ordner auszuwählen';

  @override
  String get vaultSyncSwapTooltip => 'Die beiden Speicher vertauschen';

  @override
  String get vaultSyncIntroTitle => 'Zwei Tresore vergleichen';

  @override
  String get vaultSyncCompareButton => 'Vergleichen';

  @override
  String get vaultSyncComparingLabel => 'Tresore werden verglichen…';

  @override
  String get vaultSyncScanFailedTitle => 'Ordner nicht lesbar';

  @override
  String get vaultSyncScanFailedMessage =>
      'Ein Ordner im Tresor konnte nicht gelesen werden, daher wurde der Vergleich gestoppt. Es wurde nichts geändert. Tresor sperren und entsperren, dann erneut vergleichen.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Durchsuchte Ordner: $dirs | Unterschiede gefunden: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Bereits synchron';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'Alle $count übereinstimmenden Dateien sind auf beiden Seiten identisch.';
  }

  @override
  String get vaultSyncRecompareButton => 'Erneut vergleichen';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '$count Unterschiede gefunden';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count Dateien stimmen bereits auf beiden Seiten überein';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count müssen überprüft werden';
  }

  @override
  String get vaultSyncDirectionLabel => 'Synchronisierungsrichtung';

  @override
  String get vaultSyncDirectionTwoWay => 'Beidseitig';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Kopiert fehlende Dateien und neuere Versionen auf die andere Seite.';

  @override
  String get vaultSyncStatusConflict => 'Überprüfung nötig';

  @override
  String get vaultSyncStatusTypeMismatch => 'Typ-Konflikt';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'Auf einer Seite eine Datei, auf der anderen ein Ordner — im Dateibrowser klären';

  @override
  String get vaultSyncChangeActionTooltip => 'Synchronisierungsaktion ändern';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count Änderungen in Warteschlange';
  }

  @override
  String get vaultSyncSyncNowButton => 'Jetzt synchronisieren';

  @override
  String get vaultSyncConfirmTitle => 'Synchronisierung starten?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Kopiert $count Elemente ($bytes) zwischen beiden Seiten. Dateien mit demselben Namen werden überschrieben.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return '$side-Tresor & Ordner auswählen';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'Die Ordner dürfen nicht identisch oder ineinander verschachtelt sein.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'Aus einem Tresor nach $targets kopierte Dateien werden unverschlüsselt gespeichert.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Verschlüsselter Tresor';

  @override
  String get vaultSyncTargetKindDevice =>
      'Gerätespeicher · nicht verschlüsselt';

  @override
  String get vaultSyncTargetKindProvider =>
      'Dokumentenanbieter · nicht verschlüsselt';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Zugriff auf lokalen Speicher aktivieren';

  @override
  String get vaultSyncNoStoragesTitle =>
      'Noch kein Speicher zum Synchronisieren';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Mit + einen Ordner oder Anbieter hinzufügen oder einen Tresor einbinden.';

  @override
  String get vaultSyncReadOnlyBadge => 'Schreibgeschützt';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Schreibgeschützter Tresor — Dateien können nicht hineinkopiert werden';

  @override
  String get vaultSyncSyncingButton => 'Wird synchronisiert…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Nicht genug Speicherplatz';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'Nicht genug Platz auf $side: benötigt $required, frei $free.';
  }

  @override
  String get removeMasterPasswordTitle => 'Master-Passwort entfernen';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Geben Sie Ihr aktuelles Master-Passwort ein, um das Entfernen zu bestätigen:';

  @override
  String get incorrectPassword => 'Falsches Passwort';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Layout und Sortierung pro Ordner merken';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Layout (Liste, Raster, Masonry) und Sortierung pro Ordner speichern';

  @override
  String get defaultFolderLayoutLabel => 'Standard-Ordnerlayout';

  @override
  String get fileInfoAction => 'Info';

  @override
  String get goToLocationAction => 'Zum Speicherort gehen';

  @override
  String get copyPathAction => 'Pfad kopieren';

  @override
  String get automationTileTitle => 'Automatisierung';

  @override
  String get automationTileSubtitle =>
      'Automatisierung darf diesen Tresor entsperren, sperren, Dateien importieren oder exportieren';

  @override
  String get automationScreenTitle => 'Automatisierung (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'Automatisierung ist für USB-angeschlossene Tresore noch nicht verfügbar.';

  @override
  String get automationThisVaultSectionHeader => 'Dieser Tresor';

  @override
  String get automationAccessLabel => 'Automatisierungszugriff';

  @override
  String get automationPasswordSectionHeader => 'Automatisierungspasswort';

  @override
  String get automationPasswordStoredHint =>
      'Für unbeaufsichtigtes UNLOCK_VAULT ist ein Passwort gespeichert. Ein neues speichern, um es zu ersetzen, oder leer speichern, um es zu löschen. Die Automatisierung kann das Passwort auch im Broadcast mitsenden.';

  @override
  String get automationPasswordNotStoredHint =>
      'Optional. Ohne Passwort muss die Automatisierung bei jedem UNLOCK_VAULT-Broadcast eines mitsenden.';

  @override
  String get automationNewPasswordFieldLabel => 'Neues Passwort';

  @override
  String get automationPasswordFieldLabel => 'Passwort';

  @override
  String get automationClearPasswordButton => 'Gespeichertes Passwort löschen';

  @override
  String get automationSavePasswordButton => 'Passwort speichern';

  @override
  String get automationTokenSectionHeader => 'API-Token';

  @override
  String get automationTokenDescription =>
      'Gilt für alle Tresore mit Automatisierungszugriff. Wird bei jedem Broadcast mitgesendet; ein falscher oder fehlender Token wird stillschweigend ignoriert.';

  @override
  String get automationRegenerateTokenButton => 'Token neu generieren';

  @override
  String get automationRegenerateTokenDialogTitle => 'Token neu generieren?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'Tasker-Profile und MacroDroid-Makros mit dem aktuellen Token funktionieren stillschweigend nicht mehr, bis sie aktualisiert werden.';

  @override
  String get automationRegenerateConfirmLabel => 'Neu generieren';

  @override
  String get automationTokenRegeneratedMessage => 'Token neu generiert.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'Das Token konnte nicht neu generiert werden.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'Automatisierungseinstellungen konnten nicht aktualisiert werden.';

  @override
  String get automationSavePasswordFailedMessage =>
      'Das Automatisierungspasswort konnte nicht gespeichert werden.';

  @override
  String get automationPasswordClearedMessage =>
      'Automatisierungspasswort gelöscht.';

  @override
  String get automationPasswordSavedMessage =>
      'Automatisierungspasswort gespeichert.';

  @override
  String get automationConfigSectionHeader => 'Konfigurationszeichenfolgen';

  @override
  String get automationConfigIntro =>
      'Auf einen Wert tippen, um ihn zu kopieren. In Tasker „Send Intent“ verwenden; in MacroDroid „Intent“ mit Intent Type „Broadcast“. Activity oder Service schlagen mit „unable to find explicit activity class“ fehl.';

  @override
  String get automationConfigPackageLabel => 'Paketname';

  @override
  String get automationConfigClassLabel => 'Receiver-Klasse';

  @override
  String get automationConfigVaultUriLabel => 'URI dieses Tresors';

  @override
  String get automationConfigActionsSectionHeader => 'Broadcast-Aktionen';

  @override
  String get automationActionUnlockLabel => 'Tresor entsperren';

  @override
  String get automationActionLockLabel => 'Tresor sperren';

  @override
  String get automationActionImportLabel => 'Datei importieren';

  @override
  String get automationActionExportLabel => 'Datei exportieren';

  @override
  String get automationActionWipeLabel => 'Datei löschen (Wipe)';

  @override
  String get automationActionEmergencyLockLabel => 'Notfall-Sperre (Stufe 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Notfall-Bereinigung';

  @override
  String get automationTierOffLabel => 'Aus';

  @override
  String get automationTierOffSubtitle =>
      'Automatisierung kann diesen Tresor nicht berühren';

  @override
  String get automationTierLifecycleLabel => 'Nur entsperren/sperren';

  @override
  String get automationTierLifecycleSubtitle =>
      'Automatisierung darf diesen Tresor nur entsperren und sperren, sonst nichts';

  @override
  String get automationTierFullLabel =>
      'Entsperren/Sperren + Datei-Import/-Export + Synchronisierung';

  @override
  String get automationTierFullSubtitle =>
      'Die Automatisierung kann bei entsperrtem Tresor auch Ordner synchronisieren sowie Dateien importieren und exportieren';

  @override
  String get automationTutorialLinkLabel =>
      'Vollständiges Schritt-für-Schritt-Tutorial lesen';

  @override
  String get showHiddenFilesLabel => 'Versteckte Dateien anzeigen';

  @override
  String get showHiddenFilesDesc =>
      'Versteckte Dateien und Systemordner anzeigen';

  @override
  String get dontAskAgain => 'Nicht erneut fragen';

  @override
  String get deleteAfterImportLabel => 'Dateien nach dem Import löschen';

  @override
  String get deleteAfterImportModeAsk => 'Jedes Mal fragen';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Nach dem Import fragen, ob die Originaldateien gelöscht werden sollen';

  @override
  String get deleteAfterImportModeKeep => 'Originale behalten (nicht löschen)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Originaldateien nie löschen und nicht nachfragen';

  @override
  String get deleteAfterImportModeDelete => 'Originale automatisch löschen';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Originaldateien nach dem Import automatisch vom Gerät löschen';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Dateien nach dem Import für diesen Tresor';

  @override
  String get deleteAfterImportInheritGlobal => 'Globale Vorgabe übernehmen';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Verwendet die globale Vorgabe: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Jedes Mal fragen';

  @override
  String get deleteAfterImportVaultKeep => 'Quelldateien immer behalten';

  @override
  String get deleteAfterImportVaultDelete => 'Quelldateien immer löschen';

  @override
  String get wizardBackButton => 'Zurück';

  @override
  String get wizardNextButton => 'Weiter';

  @override
  String get wizardStepBasicInfoTitle => 'Grundlagen';

  @override
  String get wizardStepReviewTitle => 'Überprüfung';

  @override
  String get wizardCreateTypePrompt => 'Was möchten Sie erstellen?';

  @override
  String get wizardChooseFormatPrompt => 'Container-Format wählen';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Verschlüsselungsdetails';

  @override
  String get wizardSummaryTitle => 'Zusammenfassung';

  @override
  String get wizardSummaryPasswordLabel => 'Passwort';

  @override
  String get wizardPasswordSetValue => 'Festgelegt';

  @override
  String get wizardPasswordNotSetValue =>
      'Nicht festgelegt (Schlüsseldateien werden verwendet)';

  @override
  String get wizardSummaryKeyfilesLabel => 'Schlüsseldateien';

  @override
  String get wizardSummaryPimDefaultValue => 'Standard';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'USB-Laufwerk';

  @override
  String get sectionKeyStorageIntegration =>
      'Schlüsselspeicher & Systemzugriff';

  @override
  String get advancedOptionsTitle => 'Erweiterte Optionen';

  @override
  String get audioTrackTitle => 'Audiospur';

  @override
  String get noAudioTracksAvailable => 'Keine Audiospuren verfügbar';

  @override
  String trackNumberLabel(int number) {
    return 'Spur $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Untertitel $number';
  }

  @override
  String get offLabel => 'Aus';

  @override
  String get externalSubtitlesLabel => 'Externe Untertitel (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'S';

  @override
  String get subtitleSizeMedium => 'M';

  @override
  String get subtitleSizeLarge => 'L';

  @override
  String get subtitleSizeExtraLarge => 'XL';

  @override
  String get subtitlePositionLabel => 'Position';

  @override
  String get subtitlePositionBottom => 'Unten';

  @override
  String get subtitlePositionLower => 'Unteres Drittel';

  @override
  String get subtitlePositionCenter => 'Mitte';

  @override
  String get subtitlePositionTop => 'Oben';

  @override
  String get editImageAction => 'Bild bearbeiten';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'Dieses Bildformat wird für die Bearbeitung nicht unterstützt.';

  @override
  String get cropToolLabel => 'Zuschneiden';

  @override
  String get drawToolLabel => 'Zeichnen';

  @override
  String get textToolLabel => 'Text';

  @override
  String get redactToolLabel => 'Schwärzen';

  @override
  String get rotateRightTooltip => 'Nach rechts drehen';

  @override
  String get cropAspectFreeLabel => 'Frei';

  @override
  String get cropAspectSquareLabel => 'Quadratisch';

  @override
  String get cropAspectOriginalLabel => 'Original';

  @override
  String get resetImageTooltip => 'Auf Original zurücksetzen';

  @override
  String get resetImageConfirmTitle => 'Bild zurücksetzen?';

  @override
  String get resetImageConfirmMessage =>
      'Verwirft alle Zuschnitt- und Zeichenänderungen dieser Sitzung.';

  @override
  String get addTextAnnotationTitle => 'Text hinzufügen';

  @override
  String get addTextAnnotationHint => 'Etwas eingeben…';

  @override
  String get saveImageSheetTitle => 'Änderungen speichern';

  @override
  String get saveAsNewFileOption => 'Als neue Datei speichern';

  @override
  String get overwriteOriginalOption => 'Original überschreiben';

  @override
  String get newFileNameLabel => 'Dateiname';

  @override
  String get imageEditorPngNoteMessage =>
      'Bearbeitete Bilder werden als PNG gespeichert.';

  @override
  String get imageSavedMessage => 'Bild gespeichert';

  @override
  String imageSaveFailedMessage(String error) {
    return 'Bild konnte nicht gespeichert werden: $error';
  }

  @override
  String get advancedRenameButton => 'Erweitert';

  @override
  String get advancedRenameBatchTitle => 'Stapel-Umbenennung';

  @override
  String get advancedRenameRulesTab => 'Regeln';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Vorschau ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Suchen & Ersetzen';

  @override
  String get advancedRenameFindTextLabel => 'Text suchen';

  @override
  String get advancedRenameFindTextHint =>
      'Text oder Muster zum Abgleichen eingeben...';

  @override
  String get advancedRenameReplaceWithLabel => 'Ersetzen durch';

  @override
  String get advancedRenameReplaceWithHint => 'Neuer Text oder Variablen...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Dynamisches Variablen-Token einfügen';

  @override
  String get advancedRenameDateTimeTokens => 'DATUMS- & ZEITTOKEN';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Standarddatum ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Jahr 4-stellig ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Monat ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'Tag des Monats ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Zeit ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'DYNAMISCHE KENNUNGEN';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'Eindeutige UUID v4 ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Zufällig alphanumerisch (8 Zeichen)';

  @override
  String get advancedRenameRandomDigits => 'Zufällige Ziffern (6 Ziffern)';

  @override
  String get advancedRenameEmbeddedCounter => 'EINGEBETTETER ZÄHLER';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Aufgefüllter Zähler ($token)';
  }

  @override
  String get advancedRenameRegex => 'Regex';

  @override
  String get advancedRenameMatchCase => 'Groß-/Kleinschreibung beachten';

  @override
  String get advancedRenameAllOccurrences => 'Alle Vorkommen';

  @override
  String get advancedRenameScopeFormatting => 'Bereich & Formatierung';

  @override
  String get advancedRenameApplyChangesTo => 'Änderungen anwenden auf';

  @override
  String get advancedRenameFilename => 'Dateiname';

  @override
  String get advancedRenameExtension => 'Erweiterung';

  @override
  String get advancedRenameBoth => 'Beides';

  @override
  String get advancedRenameCaseTransformation => 'Groß-/Kleinschreibung';

  @override
  String get advancedRenameNoChange => 'Keine Änderung';

  @override
  String get advancedRenameTitleCase => 'Wortbeginn Groß';

  @override
  String get advancedRenameCapitalize => 'Großschreiben';

  @override
  String get advancedRenameSequentialCounter => 'Fortlaufender Zähler';

  @override
  String get advancedRenameCounterDescription =>
      'Fortlaufende Nummern anhängen oder voranstellen';

  @override
  String get advancedRenameSuffix => 'Suffix (Ende)';

  @override
  String get advancedRenamePrefix => 'Präfix (Anfang)';

  @override
  String get advancedRenameStartAt => 'Beginnen bei';

  @override
  String get advancedRenameDigits => 'Ziffern';

  @override
  String get advancedRenameDigitsHint => 'z. B. 2 (01)';

  @override
  String get advancedRenameSeparator => 'Trennzeichen';

  @override
  String get advancedRenameSeparatorHint => '_ oder -';

  @override
  String get advancedRenameLivePreview => 'Live-Vorschau';

  @override
  String get advancedRenameDeselect => 'Auswahl aufheben';

  @override
  String get advancedRenameSelectAll => 'Alle auswählen';

  @override
  String get advancedRenameNoFilesSelected => 'Keine Dateien ausgewählt';

  @override
  String get advancedRenameNameConflictDetected => 'Namenskonflikt erkannt';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'Prüfen Sie den Vorschau-Tab zur Behebung';

  @override
  String get advancedRenameReadyToRename => 'Bereit zum Umbenennen';

  @override
  String get advancedRenameErrorsDetected => 'Fehler erkannt';

  @override
  String advancedRenameApply(int count) {
    return 'Anwenden ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Namenskonflikt innerhalb des Stapels.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'Kollidiert mit einer nicht ausgewählten Datei.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid bereit zum Umbenennen (von $total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid von $total bereit';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return '$succeeded Elemente umbenannt ($failed fehlgeschlagen).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return '$count Elemente erfolgreich umbenannt.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'Januar|Februar|März|April|Mai|Juni|Juli|August|September|Oktober|November|Dezember';

  @override
  String get advancedRenameMonthsAbbr =>
      'Jan|Feb|Mär|Apr|Mai|Jun|Jul|Aug|Sep|Okt|Nov|Dez';

  @override
  String get advancedRenameDaysFull =>
      'Montag|Dienstag|Mittwoch|Donnerstag|Freitag|Samstag|Sonntag';

  @override
  String get advancedRenameDaysAbbr => 'Mo|Di|Mi|Do|Fr|Sa|So';

  @override
  String get advancedRenameResolveConflicts =>
      'Namenskonflikte vor dem Anwenden lösen';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed von $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'Schlüsseldateien & PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Wird mit dem Automatisierungspasswort gespeichert und bei UNLOCK_VAULT genauso verwendet, für VeraCrypt/LUKS-Tresore mit Schlüsseldatei oder nicht standardmäßigem PIM.';

  @override
  String get automationSavePimButton => 'PIM speichern';

  @override
  String get automationCameraDescription =>
      'Erlaubt der Automatisierung, TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING für diesen Tresor auszulösen. Standardmäßig aus, auch bei Vollzugriff: Ein Foto braucht keine Anzeige auf dem Bildschirm, daher ist dies eine eigene Freigabe.';

  @override
  String get automationOverlayPermissionTitle => 'Über anderen Apps anzeigen';

  @override
  String get automationPimSavedMessage => 'PIM gespeichert';

  @override
  String get automationActionImportFolderLabel => 'Ordner importieren';

  @override
  String get automationActionExportFolderLabel => 'Ordner exportieren';

  @override
  String get automationActionTakePhotoLabel => 'Foto aufnehmen';

  @override
  String get automationActionStartAudioRecordingLabel =>
      'Audioaufnahme starten';

  @override
  String get automationActionStopAudioRecordingLabel => 'Audioaufnahme stoppen';

  @override
  String get filePropertiesSectionHeader => 'DATEIEIGENSCHAFTEN';

  @override
  String get fullPathLabel => 'Vollständiger Pfad';

  @override
  String get modifiedLabel => 'Geändert';

  @override
  String get vaultLabel => 'Tresor';

  @override
  String get mediaDimensionsSectionHeader => 'MEDIEN & ABMESSUNGEN';

  @override
  String get resolutionLabel => 'Auflösung';

  @override
  String get aspectRatioLabel => 'Seitenverhältnis';

  @override
  String get formatLabel => 'Format';

  @override
  String get exifCameraDataSectionHeader => 'EXIF- & KAMERADATEN';

  @override
  String get cameraLabel => 'Kamera';

  @override
  String get lensLabel => 'Objektiv';

  @override
  String get dateTakenLabel => 'Aufnahmedatum';

  @override
  String get shutterSpeedLabel => 'Verschlusszeit';

  @override
  String get apertureLabel => 'Blende';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Brennweite';

  @override
  String get flashLabel => 'Blitz';

  @override
  String get softwareLabel => 'Software';

  @override
  String get gpsLocationLabel => 'GPS-Standort';

  @override
  String get integrityChecksumSectionHeader => 'INTEGRITÄT & PRÜFSUMME';

  @override
  String get computingHashMessage => 'Hash wird berechnet…';

  @override
  String get copyDiagnosticsButton => 'Diagnose kopieren';

  @override
  String get hwAcceleratedBadge => 'HW-BESCHLEUNIGT';

  @override
  String get swDecoderBadge => 'SW-DECODER';

  @override
  String get videoDecoderHardwareSection => 'VIDEODECODER & HARDWARE';

  @override
  String get decoderNameLabel => 'Decoder-Name';

  @override
  String get accelerationLabel => 'Beschleunigung';

  @override
  String get hardwareGpuDirect => 'Hardware (GPU Direct)';

  @override
  String get softwareCpuFallback => 'Software (CPU-Fallback)';

  @override
  String get unknownValue => 'Unbekannt';

  @override
  String get framerateLabel => 'Bildrate';

  @override
  String get variableOrUnknown => 'Variabel / Unbekannt';

  @override
  String get videoCodecLabel => 'Videocodec';

  @override
  String get autoDetected => 'Automatisch erkannt';

  @override
  String get colorFormatLabel => 'Farbformat';

  @override
  String get initLatencyLabel => 'Initialisierungslatenz';

  @override
  String get audioEngineSection => 'AUDIO-ENGINE';

  @override
  String get audioDecoderLabel => 'Audiodecoder';

  @override
  String get audioCodecLabel => 'Audiocodec';

  @override
  String get pipelineHealthSection => 'PIPELINE & STATUS';

  @override
  String get playbackStateLabel => 'Wiedergabestatus';

  @override
  String get decryptedBufferLabel => 'Entschlüsselter Puffer';

  @override
  String secondsCached(String seconds) {
    return '$seconds s zwischengespeichert';
  }

  @override
  String get droppedFramesLabel => 'Verworfene Bilder';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder',
      one: '1 Bild',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Quellspeicher';

  @override
  String directJniStreamSource(int volId) {
    return 'Direkter C++-JNI-Stream (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'Dateien';

  @override
  String get filesPermissionMessage =>
      'Zugriff erlauben, um Dateien auf Ihrem Gerät zu durchsuchen.';

  @override
  String get filesEmptyMessage => 'Dieser Ordner ist leer.';

  @override
  String get filesDeleteFailed => 'Konnte nicht gelöscht werden';

  @override
  String get toolHeaderBackupTitle => 'Header-Backup';

  @override
  String get toolHeaderBackupSubtitle =>
      'Container-Header & Tresorkonfigurationen sichern oder wiederherstellen';

  @override
  String get headerBackupModeExport => 'Backup speichern';

  @override
  String get headerBackupModeRestore => 'Backup wiederherstellen';

  @override
  String get headerBackupPickExportTarget =>
      'Wählen Sie aus, was Sie sichern möchten.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Wählen Sie aus, worauf das Backup wiederhergestellt werden soll.';

  @override
  String get headerBackupTargetContainerSubtitle =>
      'VeraCrypt, LUKS1 oder LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS oder Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'Der Header eines Containers enthält sein Schlüsselmaterial. Geht er verloren (defekte Sektoren, fehlgeschlagener Schreibvorgang), sind die Daten selbst bei intaktem Datenbereich nicht wiederherstellbar. Ordner-Tresore speichern dies in einer kleinen Konfigurationsdatei im Stammverzeichnis. Die Sicherung getrennt vom Container aufbewahren.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'Beim Wiederherstellen wird der Header (bzw. die Konfigurationsdatei) des Ziels mit der Sicherung überschrieben. Die Sicherung wird zuvor für dieses Format geprüft, aber das richtige Ziel muss selbst kontrolliert werden.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'Dieser Container ist nicht intakt ($diagnosis); die Sicherung enthält dasselbe Problem. Zuerst „Prüfen & Reparieren“ ausführen, oder trotzdem sichern, wenn dies die einzige Gelegenheit ist.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Trotzdem sichern';

  @override
  String get headerBackupExportHeader => 'Header exportieren';

  @override
  String get headerBackupSavedBanner =>
      'Sicherung gespeichert. Getrennt vom Container aufbewahren.';

  @override
  String get headerBackupSaveBackupFile => 'Backup-Datei speichern';

  @override
  String get headerBackupPickBackupFile => 'Backup-Datei auswählen';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'Diese Sicherung gehört zu einem Ordner-Tresor, das Ziel ist aber eine Container-Datei.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'Diese Sicherung gehört zu einer Container-Datei, das Ziel ist aber ein Ordner-Tresor.';

  @override
  String get headerBackupRestoredSuccess => 'Header wiederhergestellt.';

  @override
  String get headerBackupRestore => 'Wiederherstellen';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'gesichert am $date';
  }

  @override
  String get headerBackupLogIdle =>
      'Konsolenprotokollausgabe bleibt inaktiv...';

  @override
  String get compositeCreateScreenTitle =>
      'Zusammengesetzten Container erstellen';

  @override
  String get compositeProcessingStatus => 'Wird verarbeitet…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'Trägerdateien ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Trägerdateien hinzufügen';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Bilder, Videos, Audios oder Dokumente auswählen';

  @override
  String get compositeBrowseButtonLabel => 'Durchsuchen';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • Zuweisbar: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Wird analysiert…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Nutzbare Gesamtkapazität';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Verteilt auf $count Dateien (ausgerichtet an 512-Byte-Sektoren)';
  }

  @override
  String get compositePimFieldLabel => 'PIM (Personal Iteration Multiplier)';

  @override
  String get compositeRememberContainerTitle => 'Diesen Container merken';

  @override
  String get compositeRememberContainerSubtitle =>
      'Auf dem Dashboard anheften, um die Dateien nicht erneut auswählen zu müssen. Welche Dateien verknüpft sind, wird verschlüsselt auf diesem Gerät gespeichert.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Verschlüsselung & Dateisystem';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Verschlüsselungsalgorithmus';

  @override
  String get compositeHashAlgorithmLabel => 'Hash-Algorithmus (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Dateisystemtyp';

  @override
  String get compositeQuickFormatTitle => 'Schnellformatierung';

  @override
  String get compositeQuickFormatSubtitle =>
      'Überspringt das Überschreiben des zugewiesenen Trägerbereichs mit Nullen';

  @override
  String get compositeCreateContainerButton => 'Container erstellen';

  @override
  String get compositeCreateSuccessMessage =>
      'Zusammengesetzter Container erfolgreich erstellt!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Zusammengesetzter Container ($count Dateien)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'Bereits einen zusammengesetzten Container vorhanden? Entsperren & Einbinden';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Zusammengesetzt ($count Träger)';
  }

  @override
  String get compositeBadgeSingleCarrier =>
      'Zusammengesetzter Träger (1 ausgewählt)';

  @override
  String get compositeBadgeDefault => 'Zusammengesetzter Container';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Composite-Träger erkannt. Zum Entsperren werden alle Trägerdateien benötigt.';

  @override
  String get compositeCarriersMissingTitle => 'Zusammengesetzte Träger fehlen';

  @override
  String get compositeCarriersMissingExplanation =>
      'Mindestens eine Trägerdatei wurde verschoben oder ist nicht erreichbar.';

  @override
  String get compositeRelocateCarriersButton => 'Trägerdateien neu zuweisen';

  @override
  String get generateStrongPasswordTooltip => 'Starkes Passwort generieren';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB (Standard)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'Die Parameter des versteckten Volumes werden im nächsten Schritt festgelegt.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'Ein verstecktes Volume liegt im freien Platz des äußeren Volumes. Passwort und Schlüsseldateien MÜSSEN sich von denen des äußeren Volumes unterscheiden.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Anmeldedaten für verstecktes Volume';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Größe & Format des versteckten Volumes';

  @override
  String get shareSheetIntegrationTitle => 'Integration in das Teilen-Menü';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Anderen Apps erlauben, Dateien über das Android-Teilen-Menü in einen Tresor zu senden.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'Integration in das Teilen-Menü konnte nicht aktualisiert werden.';

  @override
  String get autoLockOnShareImportTitle =>
      'Automatisches Sperren nach Teilen-Import';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Tresor wieder sperren, der nur zum Import einer geteilten Datei entsperrt wurde';

  @override
  String get shareImportExpiredMessage =>
      'Nichts zu importieren – die Freigabeanfrage ist abgelaufen.';

  @override
  String get sharedFileDefaultDisplayName => 'Geteilte Datei';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden nach $destination importiert',
      one: '1 Datei wird nach $destination importiert',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien in $destination gespeichert',
      one: '1 Datei in $destination gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage =>
      'Die geteilte Datei konnte nicht gespeichert werden.';

  @override
  String get saveToVaultTitle => 'In Tresor speichern';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'Noch keine Tresore vorhanden. Fügen Sie zuerst einen im Dashboard hinzu.';

  @override
  String get vaultStatusUnlocked => 'Entsperrt';

  @override
  String get vaultStatusLocked => 'Gesperrt';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Tarnung & Kapazität';

  @override
  String get compositeCarrierGrowthSliderTitle => 'Trägerdatei-Vergrößerung';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent % pro Datei';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ultra-Tarnung (~5 %): Dateien vergrößern sich kaum. Völlig ununterscheidbar von natürlichen Schwankungen des Kamerasensors.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Empfohlen (~10 %): Ausgewogenes Verhältnis zwischen Tarnung und nutzbarer Tresorkapazität.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'Hohe Kapazität (~20 %+): Maximiert den Tresorspeicher, aber die Trägerdateien vergrößern sich spürbar.';

  @override
  String get emergencyPanicTitle => 'Notfall-Panik & Nötigung';

  @override
  String get emergencyPanicSubtitle =>
      'Panik-Auslöser, Schnelleinstellungs-Kachel, PanicKit und Nötigungs-Entsperrung';

  @override
  String get sectionPanicTiers => 'Panik-Bereinigungsstufe';

  @override
  String get panicTierSessionLabel => 'Stufe 1: Sitzungsbereinigung';

  @override
  String get panicTierSessionSubtitle =>
      'Tresore aushängen, Speicher nullen, gemerkte Passwörter löschen';

  @override
  String get panicTierCredentialLabel => 'Stufe 2: Anmeldedaten-Bereinigung';

  @override
  String get panicTierCredentialSubtitle =>
      'Tresorliste löschen, Hauptsperre und Einstellungen zurücksetzen, Keystore leeren';

  @override
  String get panicTierNuclearLabel => 'Stufe 3: Vollständige Löschung';

  @override
  String get panicTierNuclearSubtitle =>
      'Gesamten App-Speicher mit Nullen überschreiben und schreddern, dann Deinstallation anfordern';

  @override
  String get panicQuickTileTitle => 'Schnelleinstellungs-Kachel';

  @override
  String get panicQuickTileSubtitle =>
      'Schnelleinstellungskachel aktivieren, um sofort die konfigurierte Panikstufe auszulösen';

  @override
  String get triggerPanicNowTitle => 'Panik jetzt auslösen';

  @override
  String get triggerPanicNowSubtitle =>
      'Konfigurierte Panik-Bereinigungsstufe sofort ausführen';

  @override
  String get triggerPanicConfirmTitle => 'Notfall-Panik auslösen?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Führt $tier sofort aus. Geöffnete Container und Zugangsdaten werden gemäß dieser Stufe gelöscht.';
  }

  @override
  String get triggerPanicButton => 'Panik auslösen';

  @override
  String get sectionPanicBootTrigger => 'Beim Neustart löschen';

  @override
  String get panicBootTriggerLevelLabel =>
      'Stufe, die beim Neustart ausgeführt wird';

  @override
  String get panicBootTriggerArmTitle => 'Für nächsten Neustart scharfschalten';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Scharf — $tier läuft beim nächsten Start und wird dann entschärft';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Aus — Das Gerät verhält sich beim Neustart normal';

  @override
  String get panicBootTriggerConfirmTitle =>
      'Löschung beim Neustart scharfschalten?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'Beim nächsten Start — auch bei einem normalen Neustart oder automatischen Update — wird $tier automatisch ausgeführt, bevor die App geöffnet wird. Es wird einmal ausgelöst und dann entschärft.';
  }

  @override
  String get panicBootTriggerArmButton => 'Scharfschalten';

  @override
  String get panicBootTriggerArmedSuccessMessage =>
      'Boot-Trigger scharfgeschaltet';

  @override
  String get panicBootTriggerDisarmedSuccessMessage =>
      'Boot-Trigger deaktiviert';

  @override
  String get sectionPanicKit => 'PanicKit-Responder';

  @override
  String get panicKitEnableSubtitle =>
      'Gekoppelten Panik-Apps (z. B. Ripple, Wasted) erlauben, Panik auszulösen';

  @override
  String get panicKitEnforcePairingTitle => 'App-Kopplung erzwingen';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Paketidentität und SHA-256-Zertifikat-Digest bei jedem Auslöser prüfen';

  @override
  String get panicKitPairedAppLabel => 'Gekoppelte Auslöser-App';

  @override
  String get panicKitNoAppPaired => 'Keine Auslöser-App gekoppelt';

  @override
  String get panicKitUnpairButton => 'Entkoppeln';

  @override
  String get panicKitUnpairSuccess => 'PanicKit-Auslöser entkoppelt';

  @override
  String get sectionDuressUnlock => 'Hauptsperren-Nötigung';

  @override
  String get duressPasswordTitle => 'Nötigungs-Passwort';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Aktiv — Eingabe dieses Passworts auf dem Sperrbildschirm löst Nötigungsaktion aus';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Geben Sie ein separates Passwort auf dem Sperrbildschirm ein, um Notfallaktionen auszulösen';

  @override
  String get removeDuressPasswordButton => 'Nötigungs-Passwort entfernen';

  @override
  String get duressPasswordSetSuccess => 'Nötigungs-Passwort konfiguriert';

  @override
  String get duressPasswordRemovedSuccess => 'Nötigungs-Passwort entfernt';

  @override
  String get duressPinConfiguredTitle => 'Nötigungs-PIN';

  @override
  String get duressPinConfiguredSubtitle =>
      'Aktiv — Eingabe dieser PIN auf dem Tastenfeld löst Nötigungsaktion aus';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Geben Sie eine separate PIN auf dem Tastenfeld ein, um Notfallaktionen auszulösen';

  @override
  String get removeDuressPinButton => 'Nötigungs-PIN entfernen';

  @override
  String get duressPinSetSuccess => 'Nötigungs-PIN konfiguriert';

  @override
  String get duressPinRemovedSuccess => 'Nötigungs-PIN entfernt';

  @override
  String get duressPatternTitle => 'Nötigungs-Muster';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Aktiv — Zeichnen dieses Musters löst Nötigungsaktion aus';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Zeichnen Sie ein separates Muster auf dem Sperrbildschirm, um Notfallaktionen auszulösen';

  @override
  String get removeDuressPatternButton => 'Nötigungs-Muster entfernen';

  @override
  String get duressPatternSetSuccess => 'Nötigungs-Muster konfiguriert';

  @override
  String get duressPatternRemovedSuccess => 'Nötigungs-Muster entfernt';

  @override
  String get duressMatchesMasterPasswordError =>
      'Das Duress-Passwort darf nicht mit dem Master-Passwort übereinstimmen';

  @override
  String get duressMatchesMasterPinError =>
      'Darf nicht mit der Master-PIN übereinstimmen';

  @override
  String get duressMatchesMasterPatternError =>
      'Darf nicht mit dem Master-Muster übereinstimmen';

  @override
  String get masterMatchesDuressPasswordError =>
      'Das Master-Passwort darf nicht mit dem Duress-Passwort übereinstimmen';

  @override
  String get masterMatchesDuressPinError =>
      'Darf nicht mit der Duress-PIN übereinstimmen';

  @override
  String get masterMatchesDuressPatternError =>
      'Darf nicht mit dem Duress-Muster übereinstimmen';

  @override
  String get toolCompositeContainerTitle => 'Zusammengesetzter Container';

  @override
  String get toolCompositeContainerSubtitle =>
      'Einen verschlüsselten Tresor über mehrere Mediendateien einbetten und einbinden';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'Passwortänderung wird für zusammengesetzte Container nicht unterstützt';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'Keine Trägerdateien für den zusammengesetzten Container gefunden';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Falsche Anmeldedaten oder nicht übereinstimmende Trägerdateien';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Falsche Anmeldedaten oder ungültiger Container';

  @override
  String get repairTargetFolderVaultOption => 'Ordner-Tresor';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS oder Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'Keine Probleme gefunden – Inhalte aller Dateien verifiziert.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'Keine Strukturprobleme. Eine gründliche Prüfung mit Passwort ausführen, um auch den Dateiinhalt zu verifizieren.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Probleme gefunden',
      one: '1 Problem gefunden',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (nur Struktur – Tiefenscan für vollständige Inhaltsprüfung ausführen)';

  @override
  String get repairDeepScanWithPasswordButton => 'Tiefenscan mit Passwort';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Reparaturübersicht: $fixed behoben, $recovered nach /LOST+FOUND wiederhergestellt, $removed bereinigt.';
  }

  @override
  String get repairAndRecoverVaultButton =>
      'Tresor reparieren & wiederherstellen';

  @override
  String get repairScanAgainButton => 'Erneut scannen';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Panikbereinigung abgeschlossen ($count gesperrt).';
  }

  @override
  String get usbPermissionRequiredError => 'USB-Berechtigung erforderlich';

  @override
  String get logcatScrollToBottomTooltip => 'Nach unten scrollen';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen',
      one: '1 Zeile',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'Zuweisbarer Speicherplatz ist zu klein (mindestens 300 KB erforderlich)';

  @override
  String get compositeInitializingStatusMessage =>
      'Zusammengesetztes VeraCrypt-Volume wird initialisiert…';

  @override
  String get compositeCreationFailedError =>
      'Erstellen des zusammengesetzten Containers fehlgeschlagen';

  @override
  String get compositeSelectCarriersFirstError =>
      'Bitte wählen Sie zuerst Trägerdateien aus';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Passwort oder Schlüsseldatei ist erforderlich';

  @override
  String get compositeMountingStatusMessage =>
      'Zusammengesetztes Volume wird eingebunden…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Authentifizierung fehlgeschlagen oder Trägerdateien stimmen nicht überein';

  @override
  String get layoutModeColumnedList => 'Spaltenliste';

  @override
  String get longFileNameDisplayLabel => 'Lange Dateinamen';

  @override
  String get longFileNameEllipsizeStartLabel => 'Am Anfang kürzen';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Kürzt den Anfang langer Namen; Ende und Erweiterung bleiben sichtbar.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'In der Mitte kürzen';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Kürzt die Mitte langer Namen; Anfang und Erweiterung bleiben sichtbar.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Am Ende kürzen';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Kürzt das Ende langer Namen; der Anfang bleibt sichtbar.';

  @override
  String get longFileNameMarqueeLabel => 'Lauftext (Marquee)';

  @override
  String get longFileNameMarqueeDesc =>
      'Scrollt den vollständigen Namen hin und her.';

  @override
  String get showItemActionsMenuLabel => '3-Punkte-Menüs anzeigen';

  @override
  String get showItemActionsMenuDesc =>
      'Drei-Punkte-Menü bei Dateien und Ordnern in Listen-, Raster- und Masonry-Ansicht anzeigen';

  @override
  String get gridAspectRatioLabel => 'Raster-Seitenverhältnis';

  @override
  String get gridAspectSquareLabel => '1:1 (Quadrat)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (Querformat)';

  @override
  String get gridAspectPortraitLabel => '9:16 (Hochformat)';

  @override
  String get autoHideAppBarLabel => 'App-Leiste beim Scrollen ausblenden';

  @override
  String get autoHideAppBarDesc =>
      'Obere Leiste beim Abwärtsscrollen ausblenden';

  @override
  String get autoHideToolbarLabel =>
      'Symbolleiste beim Scrollen automatisch ausblenden';

  @override
  String get autoHideToolbarDesc =>
      'Untere Werkzeugleiste beim Abwärtsscrollen ausblenden';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'Breadcrumb-Leiste beim Scrollen automatisch ausblenden';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Pfadleiste beim Abwärtsscrollen ausblenden';

  @override
  String get useFabForToolbarLabel =>
      'Schwebende Schaltfläche für Symbolleiste';

  @override
  String get useFabForToolbarDesc =>
      'Untere Leiste durch eine schwebende Schaltfläche ersetzen';

  @override
  String get bottomSelectionBarLabel => 'Auswahlleiste unten anzeigen';

  @override
  String get bottomSelectionBarDesc =>
      'Die Auswahlsymbolleiste unten statt oben anzeigen';

  @override
  String get clipboardFabTapToPaste =>
      'Tippen zum Einfügen, gedrückt halten für Details';

  @override
  String get storageLocationsTitle => 'Speicherorte';

  @override
  String get addStorageLocationTitle => 'Speicherort hinzufügen';

  @override
  String get renameStorageLocationTitle => 'Speicherort umbenennen';

  @override
  String get removeStorageLocationTitle => 'Speicherort entfernen';

  @override
  String removeStorageLocationConfirm(String name) {
    return '„$name“ aus den Speicherorten entfernen? Die Dateien werden nicht gelöscht.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'Dies ist der eigene Tresorspeicher der App und kann nicht als externer Speicherort hinzugefügt werden. Über die Tresorliste öffnen.';

  @override
  String get internalStorageSubtitle => 'Interner Speicher';

  @override
  String get mediaViewerActionPlayPause => 'Wiedergabe / Pause';

  @override
  String get mediaViewerActionPlaybackMode => 'Wiedergabemodus';

  @override
  String get mediaViewerActionBookmark => 'Lesezeichen';

  @override
  String get mediaViewerActionDiagnostics => 'Diagnose';

  @override
  String get mediaViewerCustomizeControls => 'Steuerung anpassen...';

  @override
  String get mediaPlayerControlsTitle => 'Mediaplayer-Steuerung';

  @override
  String get resumePlaybackTitle => 'Wiedergabe fortsetzen';

  @override
  String get resumePlaybackAskEveryTime => 'Jedes Mal nachfragen';

  @override
  String get resumePlaybackNever => 'Nie';

  @override
  String get resumePlaybackAlways => 'Immer';

  @override
  String get resumePlaybackPromptTitle => 'Wiedergabe fortsetzen?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'Bei $position fortsetzen?';
  }

  @override
  String get resumePlaybackStartOver => 'Von vorne beginnen';

  @override
  String get resumePlaybackResume => 'Fortsetzen';

  @override
  String get pictureInPictureTitle => 'Automatisches Bild-in-Bild';

  @override
  String get pictureInPictureAction => 'Bild-in-Bild';

  @override
  String get mediaViewerActionLockControls => 'Steuerung sperren';

  @override
  String get mediaViewerHoldToUnlock => 'Zum Entsperren gedrückt halten';

  @override
  String get keepAudioPlayingTitle => 'Audio nach dem Schließen weiterspielen';

  @override
  String get mediaControlsResetSuccess =>
      'Mediensteuerung auf Standardwerte zurückgesetzt';

  @override
  String get playbackAndDisplayHeader => 'Wiedergabe & Anzeige';

  @override
  String get showProgressBarTitle => 'Fortschrittsbalken anzeigen (Scrubber)';

  @override
  String get scrubPreviewStyleTitle => 'Stil der Scrub-Vorschau';

  @override
  String get scrubPreviewMiniBoxLabel => 'Mini-Vorschau';

  @override
  String get scrubPreviewMiniBoxDesc =>
      'Kleine Miniatur über dem Fortschrittsbalken';

  @override
  String get scrubPreviewFullscreenLabel => 'Vollbild';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Großes Bild füllt beim Ziehen des Fortschrittsbalkens den Bildschirm';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Wiedergabesteuerung bei Fotos anzeigen';

  @override
  String get statusBadgeTitle => 'Status-Badge';

  @override
  String get statusBadgeSubtitle =>
      'Zeigt den Diashow-Countdown, solange eine Diashow läuft';

  @override
  String get topBarActionsHeader => 'Aktionen der oberen Leiste';

  @override
  String get topBarActionsEmptyHint =>
      'Aktionen hierher ziehen, um sie an der oberen Leiste anzupinnen';

  @override
  String get bottomDockActionsHeader => 'Aktionen des unteren Docks';

  @override
  String get bottomDockActionsEmptyHint =>
      'Aktionen hierher ziehen, um sie am unteren Dock anzupinnen';

  @override
  String get moreMenuActionsHeader => 'Aktionen im Mehr-Menü (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'Aktionen hierher ziehen für das Dropdown-Menü der oberen Leiste';

  @override
  String get advancedSettingsActionsHeader =>
      'Erweiterte Einstellungen (Überlauf)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Aktionen hierher ziehen für das Fenster der erweiterten Einstellungen';

  @override
  String get moveToAdvancedSettingsTooltip =>
      'Zu erweiterten Einstellungen verschieben';

  @override
  String get vaultsSectionTitle => 'Tresore';

  @override
  String get lockVaultTooltip => 'Tresor sperren';

  @override
  String get lockAllVaultsTitle => 'Alle sperren';

  @override
  String get contentsLabel => 'Inhalt';

  @override
  String get totalSizeLabel => 'Gesamtgröße';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
      zero: 'Leer',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Wird berechnet…';

  @override
  String get videoGesturesHeader => 'Videogesten & Zoom';

  @override
  String get swipeToSeekTitle => 'Wischen zum Spulen';

  @override
  String get swipeToDismissTitle => 'Zum Schließen wischen';

  @override
  String get edgeSwipeBrightnessTitle => 'Helligkeits-Wischgeste';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Am linken Rand wischen, um die Bildschirmhelligkeit anzupassen';

  @override
  String get edgeSwipeVolumeTitle => 'Lautstärke-Wischgeste';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Am rechten Rand wischen, um die Lautstärke anzupassen';

  @override
  String get edgeSwipeHudTitle => 'Gestenanzeige einblenden';

  @override
  String get edgeSwipeWidthTitle => 'Randzonenbreite';

  @override
  String get pinchZoomOutTitle => 'Verkleinern zulassen';

  @override
  String get minZoomTitle => 'Minimale Zoomstufe';

  @override
  String get holdSpeedMultiplierTitle => 'Geschwindigkeit beim Gedrückthalten';

  @override
  String get defaultAspectRatioTitle => 'Standard-Seitenverhältnis';

  @override
  String get aspectRatioModeLabel => 'Seitenverhältnis';

  @override
  String get aspectRatioBestFit => 'Beste Passform';

  @override
  String get aspectRatioFill => 'Ausfüllen';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'Zentriert';

  @override
  String get autoSyncMenuAction => 'Automatische Synchronisierung…';

  @override
  String get autoSyncSheetTitle => 'Automatische Synchronisierung';

  @override
  String get autoSyncSheetIntro =>
      'Hält diesen und einen anderen Ordner synchron. Wurde eine Datei auf beiden Seiten geändert, bleiben beide Versionen erhalten, sofern nichts anderes gewählt wird.';

  @override
  String get autoSyncTargetSection => 'Synchronisieren mit';

  @override
  String get autoSyncChooseFolder => 'Ordner auswählen';

  @override
  String get autoSyncTargetNotSetHere =>
      'Diese Regel wurde auf einem anderen Gerät eingerichtet. Hier den zu verwendenden Ordner wählen.';

  @override
  String get autoSyncPickerSideLabel => 'Synchronisierungsziel';

  @override
  String get autoSyncDirectionSection => 'Richtung';

  @override
  String get autoSyncDirectionTwoWay => 'In beide Richtungen';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'Änderungen auf einer Seite werden auf die andere übertragen.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Tresor zu Ordner';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Sicherung: Der Ordner folgt dem Tresor. Änderungen im Ordner werden nicht zurückkopiert.';

  @override
  String get autoSyncDirectionTargetToVault => 'Ordner zu Tresor';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Import: Der Tresor folgt dem Ordner. Änderungen im Tresor werden nicht zurückkopiert.';

  @override
  String get autoSyncConflictSection =>
      'Wenn beide Seiten eine Datei geändert haben';

  @override
  String get autoSyncConflictKeepBoth => 'Beide Versionen behalten';

  @override
  String get autoSyncConflictKeepBothHint =>
      'Die andere Version bleibt als umbenannte Kopie auf beiden Seiten erhalten.';

  @override
  String get autoSyncConflictKeepNewer => 'Die neuere behalten';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Behält beide, wenn nicht erkennbar ist, welche neuer ist.';

  @override
  String get autoSyncConflictVaultWins => 'Version im Tresor gewinnt';

  @override
  String get autoSyncConflictVaultWinsHint =>
      'Die Version im Ordner wird ersetzt.';

  @override
  String get autoSyncConflictTargetWins => 'Version im Ordner gewinnt';

  @override
  String get autoSyncConflictTargetWinsHint =>
      'Die Version im Tresor wird ersetzt.';

  @override
  String get autoSyncOptionsSection => 'Optionen';

  @override
  String get autoSyncOnUnlockTitle =>
      'Beim Entsperren des Tresors synchronisieren';

  @override
  String get autoSyncLiveTitle => 'Im entsperrten Zustand synchron halten';

  @override
  String get autoSyncLiveSubtitle =>
      'Prüft bei geöffnetem Tresor regelmäßig auf Änderungen. Nicht jede Änderung wird sofort bemerkt.';

  @override
  String get autoSyncDeleteTitle => 'Löschungen ebenfalls übernehmen';

  @override
  String get autoSyncDeleteSubtitle =>
      'Wird eine Datei auf einer Seite gelöscht, wird sie auch auf der anderen gelöscht. Löschungen pausieren, wenn ein Ordner unerwartet leer wirkt.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Quelldateien nach dem Import löschen';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Nur Ordner → Tresor. Eine Quelldatei wird gelöscht, sobald die Kopie im Tresor festgeschrieben ist und ihr SHA-256 übereinstimmt.';

  @override
  String get autoSyncIgnoreLabel =>
      'Dateien und Ordner überspringen, die passen zu';

  @override
  String get autoSyncIgnoreHelper =>
      'Ein Muster pro Zeile: *.tmp trifft Namen überall; node_modules überspringt diesen Ordner überall; Projects/old überspringt diesen Pfad ab dem Sync-Stamm.';

  @override
  String get autoSyncNeverSynced => 'Noch nicht synchronisiert';

  @override
  String autoSyncLastSynced(String time) {
    return 'Zuletzt synchronisiert: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied kopiert · $deleted gelöscht · $kept Konflikte beibehalten';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'Nicht synchronisierbare Dateien: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Löschungen pausiert: Ein Ordner wirkte unerwartet leer oder es wären zu viele Dateien gelöscht worden.';

  @override
  String get autoSyncReportIncomplete =>
      'Ein Teil eines Ordners konnte nicht gelesen werden, daher wurden diese Dateien unverändert gelassen.';

  @override
  String get autoSyncSyncNow => 'Jetzt synchronisieren';

  @override
  String get autoSyncRemove => 'Automatische Synchronisierung entfernen';

  @override
  String get autoSyncRemoveTitle => 'Automatische Synchronisierung entfernen?';

  @override
  String get autoSyncRemoveMessage =>
      'Die Synchronisierung dieses Ordners wird beendet. Die Dateien in beiden Ordnern bleiben unverändert.';

  @override
  String get autoSyncSaved => 'Automatische Synchronisierung gespeichert';

  @override
  String get autoSyncStarted => 'Synchronisierung gestartet';

  @override
  String get autoSyncRemoved => 'Automatische Synchronisierung entfernt';

  @override
  String get autoSyncSaveFailed =>
      'Die Einstellungen für die automatische Synchronisierung konnten nicht gespeichert werden';

  @override
  String get autoSyncUnavailable =>
      'Die Synchronisierung ist für diesen Tresor derzeit nicht verfügbar.';

  @override
  String get autoSyncProblemNoTarget =>
      'Wählen Sie einen Ordner zum Synchronisieren.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'Der Sync-Ordner darf weder in diesem Ordner liegen noch ihn enthalten.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'Für diesen Ordner oder einen darüber oder darin liegenden Ordner ist die automatische Synchronisierung bereits eingerichtet.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'Dieser Ordner enthält die verschlüsselten Daten eines Tresors. Den Tresor entsperren und aus der Tresorliste auswählen.';

  @override
  String get autoSyncReadOnlyNotice =>
      'Dieser Tresor ist schreibgeschützt, daher kann die automatische Synchronisierung nicht gespeichert werden.';

  @override
  String get autoSyncConfigUnreadable =>
      'Die Einstellungen für die automatische Synchronisierung dieses Tresors konnten nicht gelesen werden.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Synchronisierung mit $target · $done von $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Einige Ordner wurden nicht vollständig synchronisiert. Details stehen in den Einstellungen für die automatische Synchronisierung des Ordners.';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder wurde nicht vollständig synchronisiert';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Nicht vollständig synchronisierte Ordner: $count';
  }

  @override
  String get autoSyncReviewAction => 'Prüfen';

  @override
  String get autoSyncNotificationTitle => 'Ordner werden synchronisiert';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done von $total Dateien';
  }

  @override
  String get quickCaptureSettingsTitle => 'Schnellaufnahme';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Schnelleinstellungs-Kachel und Startbildschirm-Verknüpfung zum direkten Aufnehmen in einen Tresor';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Öffnet die Kamera direkt aus den Schnelleinstellungen, ohne PIN- oder Musterabfrage. Zum Speichern müssen weiterhin ein Tresor gewählt und entsperrt werden.';

  @override
  String get quickCaptureAddShortcutTitle => 'Zum Startbildschirm hinzufügen';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Pinnt ein Schnellaufnahme-Symbol an deinen Startbildschirm, sofern dein Launcher dies unterstützt';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Angefragt – schau auf deinem Startbildschirm nach';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Dein Launcher unterstützt das Anheften von Verknüpfungen nicht';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name in $destination gespeichert';
  }

  @override
  String get appLockBehaviorTitle => 'App-Sperrverhalten';

  @override
  String get lockAppOnScreenOffTitle =>
      'App bei ausgeschaltetem Bildschirm sperren';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Sperrbildschirm anzeigen, sobald der Bildschirm ausgeschaltet wird';

  @override
  String get settingsHubStorageSubtitle =>
      'Speicherzugriff, Hintergrunddienst & Teilen-Menü';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Auto-Öffnen, Thumbnails & Dateiverknüpfungen';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Einstellungen-Backup, Debug-Logs & Logcat';

  @override
  String get toolPasswordInterchangeTitle =>
      'Passwörter importieren / exportieren';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Anmeldedaten, Karten und Notizen von oder zu KeePass, Bitwarden und anderen Passwort-Managern übertragen';

  @override
  String get toolsSectionPasswordManager => 'Passwort-Manager';

  @override
  String get passwordInterchangeExportTab => 'Exportieren';

  @override
  String get passwordInterchangeImportTab => 'Importieren';

  @override
  String get passwordInterchangeSourceHeader => 'Von';

  @override
  String get passwordInterchangeChooseFolder => 'Tresorordner auswählen';

  @override
  String get passwordInterchangeIncludeSubfolders => 'Unterordner einschließen';

  @override
  String get passwordInterchangeFormatLabel => 'Dateiformat';

  @override
  String get passwordInterchangeConfirmPassword => 'Passwort bestätigen';

  @override
  String get passwordInterchangePasswordsDontMatch =>
      'Passwörter stimmen nicht überein';

  @override
  String get passwordInterchangeRunExport => 'Exportieren';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente bereit zum Exportieren',
      one: '1 Element bereit zum Exportieren',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Auf Gerät speichern…';

  @override
  String get passwordInterchangeSaved => 'Gespeichert.';

  @override
  String get passwordInterchangeFileHeader => 'Datei';

  @override
  String get passwordInterchangeChooseFile => 'Datei auswählen…';

  @override
  String get passwordInterchangeReadFile => 'Datei einlesen';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente gefunden',
      one: '1 Element gefunden',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Alle auswählen';

  @override
  String get passwordInterchangeSelectNone => 'Keine auswählen';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen konnten nicht gelesen werden',
      one: '1 Zeile konnte nicht gelesen werden',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Speichern in';

  @override
  String get passwordInterchangeMirrorFolders => 'Ordner nachbilden';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente importieren',
      one: '1 Element importieren',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente importiert',
      one: '1 Element importiert',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente wurden übersprungen',
      one: '1 Element wurde übersprungen',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Inaktivitäts-Sperre: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Sperrt nach $duration Inaktivität (wird bei App-Nutzung zurückgesetzt)';
  }

  @override
  String get badgeExperimental => 'Experimentell';

  @override
  String get createCompositeHintPrompt =>
      'Einen Tresor verstecken, indem Teile an gewöhnliche Dateien angehängt werden?';

  @override
  String get createCompositeHintAction => 'Composite-Assistenten öffnen';

  @override
  String get plainDiskImageNotice =>
      'Unverschlüsseltes Datenträgerabbild — zum Einbinden ist kein Passwort nötig.';

  @override
  String storageLocationUnavailable(String name) {
    return 'Speicherort „$name“ ist nicht verfügbar oder getrennt.';
  }

  @override
  String get fieldIssuer => 'Aussteller';

  @override
  String get fieldAuthenticatorAccount => 'Konto';

  @override
  String get fieldSecretKey => 'Geheimschlüssel';

  @override
  String get fieldTotpAlgorithm => 'Algorithmus (Standard: SHA1)';

  @override
  String get fieldTotpDigits => 'Ziffern (Standard: 6)';

  @override
  String get fieldTotpPeriod =>
      'Aktualisierungsintervall, Sekunden (Standard: 30)';

  @override
  String get authenticatorScreenTitle => 'Authenticator';

  @override
  String get authenticatorEmptyStateTitle => 'Noch keine Authenticator-Codes';

  @override
  String get authenticatorEmptyStateMessage =>
      'In einem beliebigen entsperrten Tresor ein TOTP-Geheimnis zu einem Passwort-Eintrag hinzufügen oder einen Authenticator-Eintrag erstellen, um hier Live-Codes zu sehen.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Öffne einen Tresor, um hier seine Einträge und Codes zu sehen.';

  @override
  String get authenticatorCodeLabel => 'Code';

  @override
  String get authenticatorInvalidSecretError => 'Ungültiges Geheimnis';

  @override
  String get authenticatorAddButtonTooltip => 'Authenticator hinzufügen';

  @override
  String get authenticatorChooseVaultTitle => 'Tresor auswählen';

  @override
  String get authenticatorOpenItemTooltip => 'Eintrag öffnen';

  @override
  String get authenticatorNextCodeLabel => 'Nächster Code';

  @override
  String get authenticatorNextCodePrefix => 'Nächster';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Nächsten Code kopieren';

  @override
  String get authenticatorSettingsTitle => 'Einstellungen für sichere Einträge';

  @override
  String get authenticatorEnableTitle => 'Sichere Einträge aktivieren';

  @override
  String get authenticatorEnableSubtitle =>
      'Geöffnete Tresore nach sicheren Einträgen und 2FA-Codes durchsuchen';

  @override
  String get authenticatorShowCodesTitle => 'Bestätigungscodes anzeigen';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Ziffern offen anzeigen, anstatt sie zum Schutz der Privatsphäre zu maskieren';

  @override
  String get authenticatorSearchPlacementLabel => 'Position der Suchleiste';

  @override
  String get authenticatorPlacementBottom => 'Unten';

  @override
  String get authenticatorPlacementTop => 'Oben';

  @override
  String get authenticatorInterchangeSection => 'Importieren & Exportieren';

  @override
  String get scanQrCodeTooltip => 'QR-Code scannen';

  @override
  String get qrScannerTitle => 'QR-Code scannen';

  @override
  String get qrScannerHint => 'QR-Code im Rahmen ausrichten';

  @override
  String get qrCodeScannedSuccess => 'QR-Code erfolgreich gescannt';

  @override
  String get invalidQrCodeError => 'Ungültiger 2FA-QR-Code';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Sperrt sofort beim Ausschalten des Bildschirms oder Wechsel der App in den Hintergrund';

  @override
  String get autoLockIndicatorLocksImmediately => 'Sofortige Sperre';

  @override
  String get quickActionLockModeLeaveAsFoundLabel =>
      'Ursprünglichen Zustand beibehalten';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Nur sperren, wenn der Tresor vor dem Speichern gesperrt war';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Immer sperren';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Tresor sofort nach dem Speichern sperren';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Entsperrt lassen';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Tresor geöffnet lassen und automatische Sperr-Timer anwenden';

  @override
  String get textEditorThemeMenuItem => 'Editor-Erscheinungsbild…';

  @override
  String get textEditorThemeSheetTitle => 'Editor-Erscheinungsbild';

  @override
  String get textEditorBackgroundSectionTitle => 'Hintergrund';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Syntax-Design';

  @override
  String get textEditorBackgroundMatchTheme => 'Design übernehmen';

  @override
  String get textEditorBackgroundAmoledBlack => 'AMOLED-Schwarz';

  @override
  String get textEditorBackgroundDarkSlate => 'Dunkles Schiefergrau';

  @override
  String get textEditorBackgroundClassicLight => 'Klassisch Hell';

  @override
  String get textEditorBackgroundSepia => 'Sepia';

  @override
  String get textEditorSyntaxThemeAuto => 'Automatisch';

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
  String get textEditorRelativeLineNumbersLabel => 'Relative Zeilennummern';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Abstand jeder Zeile zum Cursor anstelle der absoluten Zeilennummer anzeigen';

  @override
  String get textEditorAutoSaveLabel => 'Automatisches Speichern';

  @override
  String get textEditorShowLineNumbersLabel => 'Zeilennummern anzeigen';

  @override
  String get textEditorShowAccessoryBarLabel =>
      'Tastatur-Symbolleiste anzeigen';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Schriftgröße: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => 'Kurzbefehl-Symbole anpassen';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Symbole in der Leiste bearbeiten und anordnen';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Symbole anpassen';

  @override
  String get textEditorCustomizeKeyBarHint =>
      'Durch Leerzeichen getrennte Symbole';

  @override
  String get textEditorSaveAsMenuItem => 'Speichern unter…';

  @override
  String get textEditorSaveAsDialogTitle => 'Speichern unter';

  @override
  String get textEditorSaveAsButton => 'Speichern unter';

  @override
  String get textEditorFileAlreadyExistsError =>
      'Eine Datei mit diesem Namen existiert hier bereits';

  @override
  String get textEditorProjectFilesTitle => 'Projektdateien';

  @override
  String get textEditorResetToDefault => 'Auf Standard zurücksetzen';

  @override
  String get textEditorLivePreviewTitle => 'Live-Vorschau';

  @override
  String get textEditorReadOnly => 'Schreibgeschützt';

  @override
  String get selectImageTitle => 'Bild auswählen';

  @override
  String get noImagesFoundMessage =>
      'In diesem Ordner wurden keine Bilder gefunden.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Symbolleiste anzeigen';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Schnellzugriff auf Sonderzeichen anzeigen';

  @override
  String get textEditorShowActionsBarLabel => 'Aktionsleiste anzeigen';

  @override
  String get textEditorCustomizeActionsLabel => 'Aktionen anpassen';

  @override
  String get textEditorCustomizeActionsTitle => 'Aktionen anpassen';

  @override
  String get actionRedo => 'Wiederholen';

  @override
  String get actionCursorLeft => 'Cursor nach links';

  @override
  String get actionCursorRight => 'Cursor nach rechts';

  @override
  String get actionSelectWord => 'Wort auswählen';

  @override
  String get actionCut => 'Ausschneiden';

  @override
  String get actionFind => 'Suchen & Ersetzen';

  @override
  String get actionWordWrap => 'Zeilenumbruch';

  @override
  String get actionGoToLine => 'Gehe zu Zeile';

  @override
  String get actionGoToStart => 'Gehe zum Anfang';

  @override
  String get actionGoToEnd => 'Gehe zum Ende';

  @override
  String get actionIndent => 'Einzug vergrößern';

  @override
  String get actionOutdent => 'Einzug verkleinern';

  @override
  String get actionFormat => 'Code formatieren';

  @override
  String get actionReadOnly => 'Schreibgeschützt';

  @override
  String get screenLockOnlyAutoLockOption => 'Nur Bildschirmsperre';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Sperrt nur beim Ausschalten des Bildschirms — nicht beim Wechsel der App in den Hintergrund';

  @override
  String get authenticatorScanQrSubtitle =>
      'Einen einzelnen Code oder einen Google Authenticator-Übertragungs-QR-Code scannen';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Aus Aegis-, 2FAS-, Bitwarden-, Ente-, Proton- oder andOTP-Backups importieren';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return '$count Konto/Konten aus Google Authenticator importiert';
  }

  @override
  String get authenticatorMultiQrTitle => 'Weitere QR-Codes erkannt';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator hat diesen Export auf mehrere QR-Codes verteilt. Den nächsten scannen?';

  @override
  String get authenticatorScanNextQr => 'Nächsten scannen';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Fehler beim Importieren des Google Authenticator-QR-Codes: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Nur erforderlich, wenn dieses Backup passwortgeschützt ist';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Mit dem ersten Konto ($title) befüllt. Zum Importieren aller Konten unter „Sichere Einträge“ scannen.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Schreibgeschützter Tresor — der HOTP-Zähler kann nicht erhöht werden.';

  @override
  String get authenticatorHotpSaveError =>
      'Der neue HOTP-Zähler konnte nicht gespeichert werden.';

  @override
  String get authenticatorGenerateNextCode => 'Nächsten Code generieren';

  @override
  String get actionSelectAll => 'Alles auswählen';

  @override
  String get textEditorSelectAllMenuItem => 'Alles auswählen';

  @override
  String get textEditorShowCaretScrubberLabel =>
      'Cursor-Schiebeleiste anzeigen';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Schiebeleiste zur präzisen Cursorbewegung';

  @override
  String get textEditorShowStatusBarLabel => 'Statusleiste anzeigen';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'Zl $line, Sp $column';
  }

  @override
  String get textEditorNewFileTooltip => 'Neue Datei';

  @override
  String get textEditorCloseOtherTabs => 'Andere schließen';

  @override
  String get textEditorCloseAllTabs => 'Alle schließen';

  @override
  String get textEditorRevertToSaved => 'Auf gespeicherte Version zurücksetzen';

  @override
  String get textEditorRevertDialogTitle => 'Änderungen verwerfen?';

  @override
  String get textEditorRevertDialogMessage =>
      'Nicht gespeicherte Änderungen verwerfen und die Datei neu aus dem Tresor laden?';

  @override
  String get revertButton => 'Zurücksetzen';

  @override
  String get textEditorNewFolderTooltip => 'Neuer Ordner';

  @override
  String get textEditorNewFolderFieldLabel => 'Ordnername';

  @override
  String get textEditorRenameMenuItem => 'Umbenennen';

  @override
  String get textEditorRenameDialogTitle => 'Umbenennen';

  @override
  String get textEditorMoveToMenuItem => 'Verschieben nach...';

  @override
  String get textEditorMoveToDialogTitle => 'In Ordner verschieben';

  @override
  String get textEditorMoveHereButton => 'Hierher verschieben';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return '$name löschen?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return '„$name“ löschen? Nicht rückgängig zu machen.';
  }

  @override
  String get videoEditorEditAction => 'Video bearbeiten';

  @override
  String get videoEditorExportAction => 'Exportieren';

  @override
  String get videoEditorTimelineLabel => 'Video-Zeitleiste';

  @override
  String get videoEditorSetStart => 'Start festlegen';

  @override
  String get videoEditorSetEnd => 'Ende festlegen';

  @override
  String get videoEditorAddSegment => 'Hinzufügen';

  @override
  String get videoEditorSplit => 'Teilen';

  @override
  String get videoEditorModeKeep => 'Behalten';

  @override
  String get videoEditorModeCutOut => 'Ausschneiden';

  @override
  String get videoEditorNoSegments =>
      'Noch keine Segmente. Bewegen Sie den Abspielkopf und tippen Sie auf Hinzufügen.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ausgabe: $count Clips · $duration',
      one: 'Ausgabe: 1 Clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid => 'Dadurch würde das Segment zu kurz.';

  @override
  String get videoEditorNoRoom => 'Hier ist kein Platz für ein Segment.';

  @override
  String get videoEditorNothingToExport => 'Nichts zu exportieren.';

  @override
  String get videoEditorReadOnly =>
      'Dieser Tresor ist schreibgeschützt, daher kann das bearbeitete Video nicht gespeichert werden.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'Dieses Video konnte nicht geöffnet werden: $message';
  }

  @override
  String get videoEditorZoomIn => 'Vergrößern';

  @override
  String get videoEditorZoomOut => 'Verkleinern';

  @override
  String get videoEditorZoomFit => 'An Bildschirm anpassen';

  @override
  String get videoEditorPrevFrame => 'Vorheriges Bild';

  @override
  String get videoEditorNextFrame => 'Nächstes Bild';

  @override
  String get videoEditorPrevKeyframe => 'Vorheriger Keyframe';

  @override
  String get videoEditorNextKeyframe => 'Nächster Keyframe';

  @override
  String get videoEditorExporting => 'Video wird exportiert';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Clip $current von $total wird geschnitten';
  }

  @override
  String get videoEditorCuttingOne => 'Wird geschnitten…';

  @override
  String get videoEditorSaving => 'Wird gespeichert…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Videos gespeichert',
      one: '1 Video gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'Einige Audiospuren konnten nicht kopiert werden.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Export fehlgeschlagen: $message';
  }

  @override
  String get videoEditorExportCancelled => 'Export abgebrochen';

  @override
  String get videoEditorExportTitle => 'Exportieren';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Clips · $duration',
      one: '1 Clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => 'Zu einem Video zusammenführen';

  @override
  String get videoEditorExportSeparate => 'Als separate Videos speichern';

  @override
  String get videoEditorLosslessNote =>
      'Schnitte sind verlustfrei: Es wird nichts neu kodiert. Clips beginnen am Keyframe vor dem Startpunkt und enden am Keyframe nach dem Endpunkt. Die Balken unter der Zeitleiste zeigen, was gespeichert wird.';

  @override
  String get videoEditorAnalyzing => 'Video wird analysiert…';

  @override
  String get videoEditorDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get videoEditorDiscardMessage =>
      'Nicht gespeicherte Änderungen. Verwerfen?';

  @override
  String get videoEditorDiscardAction => 'Verwerfen';

  @override
  String get videoEditorPreviewCut => 'Schnittvorschau';

  @override
  String get videoEditorSegments => 'Segmente';

  @override
  String get videoEditorReplaceOriginal => 'Originalvideo ersetzen';

  @override
  String get videoEditorCustomFileName => 'Ausgabedateiname';

  @override
  String get videoEditorSubtitlesWarning =>
      'Eingebettete Untertitelspuren können im verlustfreien Export nicht beibehalten werden.';

  @override
  String get videoEditorRemoveSection => 'Abschnitt entfernen';

  @override
  String get fileSkinScreenTitle => 'Dateimanager-Skin';

  @override
  String get fileSkinSectionHeader => 'Darstellung';

  @override
  String get fileSkinEntryTitle => 'Skin';

  @override
  String get fileSkinPreviewHeader => 'Vorschau';

  @override
  String get fileSkinPresetsHeader => 'Skins';

  @override
  String get fileSkinFoldersHeader => 'Ordner';

  @override
  String get fileSkinTextHeader => 'Text';

  @override
  String get fileSkinIconStyleLabel => 'Symbolstil';

  @override
  String get fileSkinContainerLabel => 'Symbolhintergrund';

  @override
  String get fileSkinIconColorLabel => 'Symbolfarbe';

  @override
  String get fileSkinCustomIconColorLabel => 'Eigene Symbolfarbe';

  @override
  String get fileSkinNameColorLabel => 'Namensfarbe';

  @override
  String get fileSkinDetailsColorLabel => 'Detailfarbe';

  @override
  String get fileSkinMonospaceLabel => 'Nichtproportionale Namen';

  @override
  String get fileSkinMonospaceDesc =>
      'Feste Zeichenbreite für Datei- und Ordnernamen verwenden';

  @override
  String get fileSkinIconFamilyDefault => 'Standard';

  @override
  String get fileSkinIconFamilyRounded => 'Abgerundet';

  @override
  String get fileSkinIconFamilySharp => 'Eckig';

  @override
  String get fileSkinContainerFilled => 'Gefüllt';

  @override
  String get fileSkinContainerOutlined => 'Umrandet';

  @override
  String get fileSkinContainerNone => 'Keiner';

  @override
  String get fileSkinColorAuto => 'Automatisch';

  @override
  String get fileSkinColorAccent => 'Designakzent';

  @override
  String get fileSkinColorNeutral => 'Neutral';

  @override
  String get fileSkinColorCustom => 'Benutzerdefiniert';

  @override
  String get fileSkinColorDefault => 'Standard';

  @override
  String get fileSkinPresetClassic => 'Klassisch';

  @override
  String get fileSkinPresetMinimalOutline => 'Minimalistisch';

  @override
  String get fileSkinPresetFrames => 'Rahmen';

  @override
  String get fileSkinPresetVivid => 'Lebhaft';

  @override
  String get fileSkinPresetTerminal => 'Terminal';

  @override
  String get fileSkinPresetCustom => 'Benutzerdefiniert';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Das Archiv entfernen, um fortzufahren. Archive können keine Composite-Träger sein, da das Hinzufügen eines Tresors sie beschädigen kann.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Nicht unterstütztes Archiv – entferne es aus der Auswahl.';

  @override
  String get videoEditorKeepModeDescription =>
      'Exportiere die ausgewählten Segmente und verwerfe den Rest.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Entferne die ausgewählten Segmente und exportiere das übrige Video.';

  @override
  String get tapEdgesToNavigateTitle => 'Zum Navigieren auf die Ränder tippen';

  @override
  String get doubleTapPlayPauseTitle => 'Doppeltippen für Wiedergabe/Pause';

  @override
  String get doubleTapSkipTitle => 'Doppeltippen zum Überspringen';

  @override
  String get doubleTapSkipDurationTitle => 'Sprungdauer';

  @override
  String get loopPlaylistTitle => 'Wiedergabeliste wiederholen';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Dateinamen in Medienbenachrichtigungen anzeigen';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Zeigt entschlüsselte Dateinamen in der Benachrichtigung, auf dem Sperrbildschirm und auf verbundenen Geräten.';

  @override
  String get textEditorEncodingTooltip => 'Textkodierung';

  @override
  String get textEditorEncodingEncodeError =>
      'Einige Zeichen können mit dieser Kodierung nicht gespeichert werden.';

  @override
  String get textEditorShowTabBarLabel => 'Editor-Tabs anzeigen';

  @override
  String get textEditorAutoHideTabBarLabel => 'Tabs beim Scrollen ausblenden';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Die Tab-Leiste beim Scrollen nach unten ausblenden und beim Scrollen nach oben wieder einblenden.';

  @override
  String get lockWaitingForOperationsMessage =>
      'Warte, bis die laufenden Vorgänge abgeschlossen sind, bevor der Container gesperrt wird …';

  @override
  String get mirrorSyncActivityLabel =>
      'Tresoränderungen werden im Speicher gesichert';

  @override
  String get seekGestureSensitivityTitle => 'Empfindlichkeit der Suchgeste';

  @override
  String get volumeGestureSensitivityTitle =>
      'Empfindlichkeit der Lautstärkegeste';

  @override
  String get brightnessGestureSensitivityTitle =>
      'Empfindlichkeit der Helligkeitsgeste';

  @override
  String get thumbnailSettingsHeader => 'Vorschaubilderstellung';

  @override
  String get thumbnailGenerationStrategyTitle => 'Strategie für Vorschaubilder';

  @override
  String get thumbnailFirstFrameOption => 'Erstes Bild';

  @override
  String get thumbnailPercentageFrameOption => 'Bild an Position';

  @override
  String get thumbnailHybridOption => 'Hybrid (leeren Anfang überspringen)';

  @override
  String get thumbnailFramePositionTitle => 'Bevorzugte Bildposition';

  @override
  String get volumeBoostHeader => 'Lautstärkeverstärkung';

  @override
  String get volumeBoostTitle => 'Lautstärkeverstärkung aktivieren';

  @override
  String get volumeBoostGainTitle => 'Verstärkung';

  @override
  String get decoderSelectionHeader => 'Decoder-Auswahl';

  @override
  String get videoDecoderTitle => 'Videodecoder';

  @override
  String get audioDecoderTitle => 'Audioddecoder';

  @override
  String get decoderAutoOption => 'Automatisch';

  @override
  String get decoderHardwareOption => 'Hardware';

  @override
  String get decoderSoftwareOption => 'Software';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'Dateien im Stammordner des lokalen Speichers löschen?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'Diese einseitige Synchronisierung durchsucht das gesamte Stammverzeichnis des lokalen Speichers. Bei aktiviertem „Quelldateien nach dem Import löschen“ werden in den Tresor kopierte und per SHA-256 geprüfte Dateien vom Gerät entfernt. Nur fortfahren, wenn diese Originale gelöscht werden sollen.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'Ich verstehe';

  @override
  String get autoSyncScheduledTitle =>
      'Täglich bei gesperrtem Tresor ausführen';

  @override
  String get autoSyncScheduledSubtitle =>
      'Läuft im Hintergrund, auch wenn die App geschlossen ist. Android kann ihn verzögern oder einen langen Lauf abbrechen. Der Tresor wird danach wieder gesperrt.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Erfordert den vollen Automatisierungszugriff und ein gespeichertes Tresorpasswort.';

  @override
  String get autoSyncScheduledConfigure => 'Hintergrundzugriff einrichten';

  @override
  String get autoSyncScheduleWarningTitle =>
      'Geplante Synchronisierung aktivieren?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'Die App entsperrt diesen Tresor einmal täglich im Hintergrund und sperrt ihn nach der Synchronisierung. Android kann Läufe verzögern. Bei aktiviertem Löschen nach dem Import wird eine Quelldatei erst entfernt, wenn die Kopie im Tresor festgeschrieben ist und Größe sowie SHA-256 übereinstimmen.';

  @override
  String get autoSyncScheduleEnable => 'Zeitplan aktivieren';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Benachrichtigungen erlauben, damit Android während der Hintergrundsynchronisierung „Syncing vault...“ anzeigen kann.';

  @override
  String get autoSyncScheduleFailed =>
      'Regel gespeichert, aber die geplante Synchronisierung konnte nicht aktiviert werden.';

  @override
  String get autoSyncSavedScheduled =>
      'Regel und täglicher Zeitplan gespeichert.';

  @override
  String get autoSyncScheduledTimeTitle => 'Tägliche Ausführungszeit';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Ortszeit des Geräts. Zum Testen eine Zeit ein bis zwei Minuten in der Zukunft wählen; Android führt es eventuell später aus.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'Exakte Alarme für die tägliche Synchronisierung erlauben?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android verlangt den Zugriff auf „Wecker & Erinnerungen“, um eine tägliche Synchronisierung bei geschlossener App zu starten. Auf dem nächsten Bildschirm erlauben, hierher zurückkehren und die geplante Synchronisierung erneut aktivieren.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Einstellungen öffnen';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Die Android-Alarmeinstellungen konnten nicht geöffnet werden. „Wecker & Erinnerungen“ für Vault Explorer manuell aktivieren und erneut versuchen.';

  @override
  String get localStoragePermissionTitle =>
      'Zugriff auf den lokalen Speicher erlauben';

  @override
  String get localStorageGrantAccess => 'Zugriff erlauben';

  @override
  String get hideStorageLocationsTitle => 'Speicherorte ausblenden?';

  @override
  String get hideStorageLocationsPrompt =>
      'Zugriff auf alle Dateien wurde nicht gewährt. Lokalen Speicher und hinzugefügte Orte in der Seitenleiste ausblenden? In den Einstellungen lassen sie sich wieder einblenden.';

  @override
  String get hide => 'Ausblenden';

  @override
  String get adjustmentsSheetTitle => 'Anpassungen';

  @override
  String get adjustmentBrightness => 'Helligkeit';

  @override
  String get adjustmentContrast => 'Kontrast';

  @override
  String get adjustmentSaturation => 'Sättigung';

  @override
  String get adjustmentHue => 'Farbton';

  @override
  String get adjustmentGamma => 'Gamma';

  @override
  String get adjustmentsApplyToAll => 'Auf alle Dateien anwenden';

  @override
  String get adjustmentsCompareHold => 'Zum Vergleichen gedrückt halten';

  @override
  String get adjustmentPresetVivid => 'Lebendig';

  @override
  String get adjustmentPresetBlackAndWhite => 'S/W';

  @override
  String get adjustmentPresetWarm => 'Warm';

  @override
  String get adjustmentPresetCool => 'Kühl';

  @override
  String get videoFilePropertiesSectionHeader => 'VIDEO & AUDIO';

  @override
  String get durationLabel => 'Dauer';

  @override
  String get rotationLabel => 'Drehung';

  @override
  String get videoBitrateLabel => 'Video-Bitrate';

  @override
  String get audioBitrateLabel => 'Audio-Bitrate';

  @override
  String get sampleRateLabel => 'Abtastrate';

  @override
  String get audioChannelsLabel => 'Audiokanäle';

  @override
  String get subtitleTracksLabel => 'Untertitelspuren';

  @override
  String get skinActionAccent => 'Aktions-Akzent';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Hervorhebung für Aktionssymbole, aktive Steuerelemente, Fortschritt und Links.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Text und Symbole auf Akzent-Schaltflächen';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Vordergrund für Schaltflächen mit der Aktions-Akzentfarbe.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'Hintergrund für Auswahl und Symbolkacheln';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'Ausgewählte Dateien und Tresorformat-Symbolkacheln nutzen diese Farbe. Die Füllung der schwebenden Schaltfläche hat eine eigene Einstellung.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Text und Symbole auf Auswahlfarben';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Vordergrund für Symbolkacheln und andere primäre Container-Oberflächen.';

  @override
  String get skinSteadyMainAccent => 'Konstanter Hauptakzent';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'Ein primärer Akzent, der auf hellen und dunklen Oberflächen gleich bleibt.';

  @override
  String get skinMutedSteadyMainAccent => 'Gedämpfter konstanter Hauptakzent';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'Eine sanftere Version des konstanten primären Akzents.';

  @override
  String get skinTextOnSteadyMainAccent => 'Text auf konstantem Hauptakzent';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Vordergrund für primäre feste Farben.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Gedämpfter Text auf konstantem Hauptakzent';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Sekundärer Vordergrund für primäre feste Farben.';

  @override
  String get skinSecondaryAccent => 'Sekundärer Akzent';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Unterstützende Aktionen und weniger markante Hervorhebungen.';

  @override
  String get skinTextOnSecondaryAccent => 'Text auf sekundärem Akzent';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Beschriftungen und Symbole auf sekundärfarbigen Bereichen.';

  @override
  String get skinSecondaryBackground => 'Sekundärer Hintergrund';

  @override
  String get skinSoftFillForSupportingContent =>
      'Sanfte Füllung für unterstützende Inhalte.';

  @override
  String get skinTextOnSecondaryBackgrounds =>
      'Text auf sekundären Hintergründen';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Vordergrund für sekundäre Container.';

  @override
  String get skinSteadySecondaryAccent => 'Konstanter sekundärer Akzent';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'Ein sekundärer Akzent, der über alle Oberflächen hinweg gleich bleibt.';

  @override
  String get skinMutedSteadySecondaryAccent =>
      'Gedämpfter konstanter Sekundärakzent';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'Eine sanftere Version des konstanten sekundären Akzents.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Text auf konstantem Sekundärakzent';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Vordergrund für sekundäre feste Farben.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Gedämpfter Text auf konstantem Sekundärakzent';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Sekundärer Vordergrund für sekundäre feste Farben.';

  @override
  String get skinExtraAccentColor => 'Zusätzliche Akzentfarbe';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Dekorative Hervorhebungen und kontrastierende Akzente.';

  @override
  String get skinTextOnExtraAccent => 'Text auf zusätzlichem Akzent';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Beschriftungen und Symbole auf tertiärfarbigen Bereichen.';

  @override
  String get skinExtraAccentBackground => 'Zusätzlicher Akzenthintergrund';

  @override
  String get skinSoftFillForTertiaryContent =>
      'Sanfte Füllung für tertiäre Inhalte.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Text auf zusätzlichen Akzenthintergründen';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Vordergrund für tertiäre Container.';

  @override
  String get skinSteadyExtraAccent => 'Konstanter zusätzlicher Akzent';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'Ein tertiärer Akzent, der über alle Oberflächen hinweg gleich bleibt.';

  @override
  String get skinMutedSteadyExtraAccent => 'Gedämpfter konstanter Zusatzakzent';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'Eine sanftere Version des konstanten tertiären Akzents.';

  @override
  String get skinTextOnSteadyExtraAccent => 'Text auf konstantem Zusatzakzent';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Vordergrund für tertiäre feste Farben.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Gedämpfter Text auf konstantem Zusatzakzent';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Sekundärer Vordergrund für tertiäre feste Farben.';

  @override
  String get skinErrorColor => 'Fehlerfarbe';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Fehler, destruktive Aktionen und ungültige Eingaben.';

  @override
  String get skinTextOnErrorColor => 'Text auf Fehlerfarbe';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Beschriftungen und Symbole auf fehlerfarbigen Bereichen.';

  @override
  String get skinErrorBackground => 'Fehlerhintergrund';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'Sanfte Füllung hinter Fehlermeldungen.';

  @override
  String get skinTextOnErrorBackgrounds => 'Text auf Fehlerhintergründen';

  @override
  String get skinForegroundForErrorContainers =>
      'Vordergrund für Fehler-Container.';

  @override
  String get skinPageBackground => 'Seitenhintergrund';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'Der Haupthintergrund hinter App-Inhalten.';

  @override
  String get skinMainTextAndIcons => 'Haupttext und Symbole';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Primärer Inhalt auf Seiten- und Kartenhintergründen.';

  @override
  String get skinDimmedBackground => 'Abgedunkelter Hintergrund';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'Die dunkelste neutrale Oberflächenschicht.';

  @override
  String get skinBrightBackground => 'Heller Hintergrund';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'Die hellste neutrale Oberflächenschicht.';

  @override
  String get skinDeepestCardLayer => 'Tiefste Kartenebene';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'Der niedrigste und dezenteste Oberflächen-Container.';

  @override
  String get skinLowCardLayer => 'Niedrige Kartenebene';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Dezente Karten und vertiefte Bereiche.';

  @override
  String get skinStandardCardLayer => 'Standard-Kartenebene';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Gängige Karten und gruppierte Inhalte.';

  @override
  String get skinRaisedCardLayer => 'Erhöhte Kartenebene';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Erhöhte Karten, Menüs und App-Leisten.';

  @override
  String get skinTopCardLayer => 'Oberste Kartenebene';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Hervorgehobene Bereiche und ausgewählte Oberflächen.';

  @override
  String get skinSecondaryTextAndIcons => 'Sekundärer Text und Symbole';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Details, Hinweise und unterstützende Beschriftungen.';

  @override
  String get skinStrongBorder => 'Starker Rand';

  @override
  String get skinVisibleBordersAndSeparators =>
      'Sichtbare Ränder und Trennlinien.';

  @override
  String get skinSubtleBorder => 'Dezenter Rand';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Dezente Umrisse und schwach betonte Trennlinien.';

  @override
  String get skinShadowTint => 'Schattentönung';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Farbton für erhöhte Oberflächen.';

  @override
  String get skinModalBackdrop => 'Modaler Hintergrund';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Abdunklung hinter Dialogen und modalen Fenstern.';

  @override
  String get skinInvertedSurface => 'Invertierte Oberfläche';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'Eine kontrastierende Oberfläche für inverse Elemente.';

  @override
  String get skinTextOnInvertedSurfaces => 'Text auf invertierten Oberflächen';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Vordergrund auf inversen Oberflächen.';

  @override
  String get skinInvertedMainAccent => 'Invertierter Hauptakzent';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Primärer Akzent auf inversen Oberflächen.';

  @override
  String get skinElevationTint => 'Erhebungstönung';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Farbton für erhöhte Oberflächen.';

  @override
  String get skinSuccessColor => 'Erfolgsfarbe';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Abgeschlossene Aktionen und positiver Status.';

  @override
  String get skinTextOnSuccessColor => 'Text auf Erfolgsfarbe';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Vordergrund für erfolgsfarbene Inhalte.';

  @override
  String get skinSuccessBackground => 'Erfolgshintergrund';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'Sanfte Füllung hinter positiven Statusmeldungen.';

  @override
  String get skinTextOnSuccessBackgrounds => 'Text auf Erfolgshintergründen';

  @override
  String get skinForegroundForSuccessContainers =>
      'Vordergrund für Erfolgs-Container.';

  @override
  String get skinWarningColor => 'Warnfarbe';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Vorsicht, Aufmerksamkeit und ausstehender Status.';

  @override
  String get skinTextOnWarningColor => 'Text auf Warnfarbe';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Vordergrund für warnfarbene Inhalte.';

  @override
  String get skinWarningBackground => 'Warnhintergrund';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'Sanfte Füllung hinter Warnmeldungen.';

  @override
  String get skinTextOnWarningBackgrounds => 'Text auf Warnhintergründen';

  @override
  String get skinForegroundForWarningContainers =>
      'Vordergrund für Warn-Container.';

  @override
  String get skinBookmarkColor => 'Lesezeichenfarbe';

  @override
  String get skinSavedAndBookmarkedItems =>
      'Gespeicherte und mit Lesezeichen versehene Elemente.';

  @override
  String get skinMainActions => 'Hauptaktionen';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Primäre Schaltflächen, Auswahlen und feste primäre Akzente.';

  @override
  String get skinSupportingAccents => 'Unterstützende Akzente';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Sekundäre und tertiäre Hervorhebungen und deren Textfarben.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Fehlermeldungen und destruktive oder ungültige Zustände.';

  @override
  String get skinPagesCardsAndText => 'Seiten, Karten und Text';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'App-Hintergründe, Karten, Menüs und Vordergrundtext.';

  @override
  String get skinBordersAndOverlays => 'Ränder und Overlays';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Umrisse, Schatten und modale Hintergründe.';

  @override
  String get skinCustomizeSkin => 'Skin anpassen';

  @override
  String get skinLight => 'Hell';

  @override
  String get skinDark => 'Dunkel';

  @override
  String get skinEditor => 'Editor';

  @override
  String get skinSkinDetails => 'Skin-Details';

  @override
  String get skinSkinName => 'Skin-Name';

  @override
  String get skinMyCustomSkin => 'Mein benutzerdefinierter Skin';

  @override
  String get skinLightColors => 'Helle Farben';

  @override
  String get skinDarkColors => 'Dunkle Farben';

  @override
  String get skinPageAndActions => 'Seite und Aktionen';

  @override
  String get skinAppBar => 'App-Leiste';

  @override
  String get skinTitleAndIcons => 'Titel und Symbole';

  @override
  String get skinFloatingActionButton => 'Schwebende Aktionsschaltfläche';

  @override
  String get skinButtonFill => 'Schaltflächenfüllung';

  @override
  String get skinButtonIcon => 'Schaltflächensymbol';

  @override
  String get skinFineTuneAppColors => 'App-Farben feinabstimmen';

  @override
  String get skinStatusAndBookmarkColors => 'Status- und Lesezeichenfarben';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'Der benutzerdefinierte Skin ist sofort aktiv, während Dateimanager und Editor so eingestellt sind, dass sie dem App-Skin folgen.';

  @override
  String get skinEditorBackground => 'Editor-Hintergrund';

  @override
  String get skinEditorLineNumbers => 'Editor-Zeilennummern';

  @override
  String get skinEditorTextColor => 'Code-Textfarbe';

  @override
  String get skinEditorCursor => 'Editor-Cursor';

  @override
  String get skinEditorSelectionHighlight => 'Editor-Auswahlhervorhebung';

  @override
  String get skinEditorKeywords => 'Schlüsselwörter';

  @override
  String get skinEditorTypes => 'Typen & Klassen';

  @override
  String get skinEditorStrings => 'Zeichenfolgen';

  @override
  String get skinEditorNumbers => 'Zahlen & Werte';

  @override
  String get skinEditorFunctions => 'Funktionen & Methoden';

  @override
  String get skinEditorComments => 'Kommentare';

  @override
  String get textEditorColorsSectionTitle => 'Editor-Farben & Schriftart';

  @override
  String get textEditorSyntaxColorsSectionTitle => 'Farben für Syntaxelemente';

  @override
  String get textEditorColorsCustomized => 'Benutzerdefinierte Farben aktiv';

  @override
  String get textEditorFollowAppSkinNotice =>
      'Editor-Farben folgen dem aktiven App-Design.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Farben unabhängig anpassen';

  @override
  String get textEditorDefaultFromTheme => 'Standard (aus Design)';

  @override
  String get skinFileManager => 'Dateimanager';

  @override
  String get skinDetailsTextColor => 'Detailtext-Farbe';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Unterstützende Textfarbe der App verwenden';

  @override
  String get skinCustomColor => 'Benutzerdefinierte Farbe';

  @override
  String get skinMonospaceFileNames => 'Dateinamen mit fester Zeichenbreite';

  @override
  String get skinBackgroundBehindTheIcon => 'Hintergrund hinter dem Symbol';

  @override
  String get skinIconColorSource => 'Symbolfarbquelle';

  @override
  String get skinUseTheAppSMainTextColor => 'Haupttextfarbe der App verwenden';

  @override
  String get skinTextEditor => 'Texteditor';

  @override
  String get skinEditorBackgroundTemplate => 'Editor-Hintergrundvorlage';

  @override
  String get skinSyntaxTemplate => 'Syntax-Vorlage';

  @override
  String get skinDefaultVaultExplorerIcons =>
      'Standardmäßige Vault Explorer-Symbole';

  @override
  String get skinSolidIcons => 'Ausgefüllte Symbole';

  @override
  String get skinRoundedIcons => 'Abgerundete Symbole';

  @override
  String get skinOutlineIcons => 'Umriss-Symbole';

  @override
  String get skinSquareCornerIcons => 'Eckige Symbole';

  @override
  String get skinTintedTileBehindTheIcon => 'Getönte Kachel hinter dem Symbol';

  @override
  String get skinOutlinedTileBehindTheIcon =>
      'Umrandete Kachel hinter dem Symbol';

  @override
  String get skinNoTile => 'Keine Kachel';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Automatisch (Dateityp- oder Ordnerfarbe)';

  @override
  String get skinUseTheMainAppAccent => 'Hauptakzent der App verwenden';

  @override
  String get skinUseAMutedNeutralColor => 'Gedämpfte neutrale Farbe verwenden';

  @override
  String get skinChooseAColorBelow => 'Wähle unten eine Farbe';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Hintergrund des Syntax-Designs verwenden';

  @override
  String get skinPureBlack => 'Reines Schwarz';

  @override
  String get skinDarkSlate => 'Dunkelschiefer';

  @override
  String get skinCleanWhite => 'Reines Weiß';

  @override
  String get skinWarmSepia => 'Warmes Sepia';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Automatisch (an hellen oder dunklen Modus anpassen)';

  @override
  String get skinRemoveSkin => 'Skin entfernen?';

  @override
  String get skinAppSkin => 'App-Skin';

  @override
  String get skinImportSkins => 'Skins importieren';

  @override
  String get skinExportSkins => 'Skins exportieren';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Wähle ein einheitliches Erscheinungsbild für App, Dateimanager und Editor. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'Helle und dunkle Systemdesigns nutzen passende Palettenvarianten.';

  @override
  String get skinEditCurrentSkin => 'Aktuellen Skin bearbeiten';

  @override
  String get skinCreateASkinFromThisLook => 'Skin aus diesem Look erstellen';

  @override
  String get skinYourSkins => 'Deine Skins';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Eigene Farben für App, Dateimanager und Editor';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Material-Farben mit hellen und dunklen Varianten';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'Tiefschwarzer Editor und dunkle App-Oberflächen mit OLED-Akzentpalette';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'Deine bearbeitbaren Farben für App, Dateimanager und Editor';

  @override
  String get skinSkinActions => 'Skin-Aktionen';

  @override
  String get skinEditSkin => 'Skin bearbeiten';

  @override
  String get skinExportSkin => 'Skin exportieren';

  @override
  String get skinRemoveSkinf09101 => 'Skin entfernen';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Ziehe am Ring entlang, um den Farbton zu wählen, und passe innen die Schattierung an.';

  @override
  String get skinQuickColors => 'Schnellfarben';

  @override
  String get skinEnterAnExactColor => 'Genaue Farbe eingeben';

  @override
  String get skinOptionalRGBOrARGBValue => 'Optionaler RGB- oder ARGB-Wert';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'Diesen Wert verwenden';

  @override
  String get skinDefaultLightDark => 'Standard Hell / Dunkel';

  @override
  String get skinOLEDPureBlack => 'OLED Reines Schwarz';

  @override
  String get skinCustomSkin => 'Benutzerdefinierter Skin';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Skins importiert.',
      one: 'Ein Skin importiert.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'Skin konnte nicht importiert werden: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'Skin konnte nicht exportiert werden: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '„$skin“ wird aus deinen gespeicherten Skins entfernt.';
  }

  @override
  String skinIconColorForItem(String item) {
    return '$item-Symbolfarbe';
  }

  @override
  String skinNameColorForItem(String item) {
    return '$item-Name-Farbe';
  }

  @override
  String get skinExportedSingle => 'Skin exportiert.';

  @override
  String get skinExportedMultiple => 'Skins exportiert.';

  @override
  String get skinExportSkinsOnly => 'Nur Skins';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Farben und Symbolstile. Zum Teilen geeignet.';

  @override
  String get skinExportSkinsAndInterface => 'Skins und Oberfläche';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'Speichert zusätzlich Designmodus, Symbolleisten- und Rasterlayout, Editor-Darstellung und Layout des Medienbetrachters. Für deine eigenen Backups.';

  @override
  String get skinAppearanceExported => 'Skins und Oberfläche exportiert.';

  @override
  String get skinImportInterfaceTitle => 'Oberflächeneinstellungen anwenden?';

  @override
  String get skinImportInterfaceMessage =>
      'Diese Datei enthält auch Oberflächeneinstellungen. Beim Anwenden werden dein aktueller Designmodus, das Symbolleisten- und Rasterlayout, die Editor-Darstellung und das Layout des Medienbetrachters ersetzt.';

  @override
  String get skinImportInterfaceApply => 'Anwenden';

  @override
  String get skinInterfaceApplied => 'Oberflächeneinstellungen angewendet.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'App-Einstellungen konnten nicht geöffnet werden. Öffnen Sie Einstellungen > Apps > VaultExplorer > Akku und wählen Sie „Uneingeschränkt“.';

  @override
  String get apkOpenPackageInstaller => 'Paketinstaller';

  @override
  String get apkOpenAsZip => 'Als ZIP öffnen';

  @override
  String get audioEditorEditAction => 'Audio bearbeiten';

  @override
  String get audioEditorTimelineLabel => 'Audio-Zeitleiste';

  @override
  String get audioEditorAnalyzing => 'Audio wird gelesen…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'Diese Audiodatei konnte nicht geöffnet werden: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'Dieser Tresor ist schreibgeschützt, daher kann das bearbeitete Audio nicht gespeichert werden.';

  @override
  String get audioEditorExporting => 'Audio wird exportiert';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Audiodateien gespeichert',
      one: '1 Audiodatei gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'In einer Datei zusammenführen';

  @override
  String get audioEditorExportSeparate => 'Als einzelne Dateien speichern';

  @override
  String get audioEditorReplaceOriginal => 'Original-Audio ersetzen';

  @override
  String get audioEditorLosslessNote =>
      'Schnitte sind verlustfrei: Audio wird kopiert, nicht neu kodiert. Schnitte landen am nächsten Audio-Frame, wenige Millisekunden daneben. Tags und Cover werden nicht übernommen.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Entferne die ausgewählten Segmente und exportiere den Rest.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return '$format-Dateien können auf diesem Gerät nicht bearbeitet werden. Die Datei lässt sich abspielen, aber nicht exportieren.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Vorheriger Schnittpunkt';

  @override
  String get audioEditorNextCutPoint => 'Nächster Schnittpunkt';

  @override
  String get audioEditorStepBack => 'Schritt zurück';

  @override
  String get audioEditorStepForward => 'Schritt vor';

  @override
  String audioEditorReencodeBanner(String format) {
    return '$format-Audio lässt sich nicht unverändert kopieren, daher wird es beim Export zu AAC (.m4a) neu kodiert.';
  }

  @override
  String get audioEditorReencodeNote =>
      'Dieses Format lässt sich nicht kopieren, daher wird das exportierte Audio zu AAC neu kodiert. Die Qualität bleibt hoch, ist aber nicht bitgenau identisch. Schnitte landen exakt an den gesetzten Stellen. Tags und Cover werden nicht übernommen.';

  @override
  String get mediaViewerActionAbLoop => 'A-B-Wiederholung';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A bei $time gesetzt. Erneut tippen, um B zu setzen.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Wiederhole $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'A-B-Wiederholung aus';

  @override
  String get skinEditorPanelBackground => 'Hintergrund der Editorbereiche';

  @override
  String get skinFollowAppSkin => 'App-Design übernehmen';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'Der Dateimanager folgt dem App-Design';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Wenn du unten eine Vorgabe oder einen Stil änderst, wird ein unabhängiges Dateimanager-Design gespeichert und „App-Design übernehmen“ deaktiviert.';

  @override
  String get skinFileManagerIndependentTitle =>
      'Der Dateimanager verwendet ein eigenes Design';

  @override
  String get skinFileManagerIndependentDescription =>
      'Aktiviere „App-Design übernehmen“, um dieses App-Design dort anzuwenden.';

  @override
  String get skinChooseOrCreateSkin => 'Design auswählen oder erstellen';

  @override
  String get skinSkinShortcutCustomDescription =>
      'App-weite Farben und gemeinsame Tokens bearbeiten. Komponentenüberschreibungen bleiben auf dieser Seite.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Integrierte Designs ansehen oder ein eigenes Design aus diesem Look erstellen.';

  @override
  String get fileSkinComponentStyling => 'Komponentenstil';

  @override
  String get textEditorStyling => 'Editorstil';

  @override
  String get audioFilePropertiesSectionHeader => 'AUDIO';

  @override
  String get audioTagsSectionHeader => 'TITELINFOS';

  @override
  String get artistLabel => 'Interpret';

  @override
  String get albumLabel => 'Album';

  @override
  String get yearLabel => 'Jahr';

  @override
  String get genreLabel => 'Genre';

  @override
  String get audioTrackLabel => 'Titelnummer';

  @override
  String get bitDepthLabel => 'Bittiefe';

  @override
  String get colorModeLabel => 'Farbmodus';

  @override
  String get transparencyLabel => 'Transparenz';

  @override
  String get animationLabel => 'Animation';

  @override
  String get orientationLabel => 'Ausrichtung';

  @override
  String get densityLabel => 'Pixeldichte';

  @override
  String get encodingLabel => 'Kodierung';

  @override
  String get skinEditorInterfaceText => 'Text der Editoroberfläche';

  @override
  String get equalizerTitle => 'Equalizer';

  @override
  String get equalizerPresetCustom => 'Benutzerdefiniert';

  @override
  String get equalizerPreampLabel => 'Vorverstärkung';

  @override
  String get equalizerPreventClippingTitle => 'Übersteuerung vermeiden';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Senkt die Gesamtlautstärke gerade so weit, dass angehobene Bänder nicht verzerren';

  @override
  String get equalizerPresetFlat => 'Neutral';

  @override
  String get equalizerPresetBassBoost => 'Bassverstärkung';

  @override
  String get equalizerPresetTrebleBoost => 'Höhenverstärkung';

  @override
  String get equalizerPresetVoice => 'Sprache';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetJazz => 'Jazz';

  @override
  String get equalizerPresetClassical => 'Klassik';

  @override
  String get equalizerPresetElectronic => 'Elektronik';

  @override
  String get equalizerPresetLoudness => 'Loudness';

  @override
  String get audioRecorder => 'Audiorecorder';

  @override
  String get audioCapturedEncrypted => 'Audio gespeichert';

  @override
  String get audioMicPermissionRequiredMessage =>
      'Die Mikrofonberechtigung ist erforderlich, um Audio aufzunehmen.';

  @override
  String get audioRecordingAllowMicrophone => 'Mikrofon erlauben';

  @override
  String get audioRecordingStartTooltip => 'Aufnahme starten';

  @override
  String get audioRecordingStopTooltip => 'Aufnahme stoppen';

  @override
  String get audioRecordingPauseTooltip => 'Pause';

  @override
  String get audioRecordingResumeTooltip => 'Fortsetzen';

  @override
  String get audioRecordingDiscardTitle => 'Aufnahme verwerfen?';

  @override
  String get audioRecordingDiscardMessage =>
      'Diese nicht gespeicherte Aufnahme wird endgültig gelöscht.';

  @override
  String get skinAreaDashboard => 'Dashboard';

  @override
  String get skinAreaDrawer => 'Seitenmenü';

  @override
  String get skinSharedPaletteTitle => 'Gemeinsame Palette';

  @override
  String get skinPagesTitle => 'Seitenfarben';

  @override
  String get skinResetPageColors => 'Seitenfarben zurücksetzen';

  @override
  String get inPlaceEditDone => 'Fertig';

  @override
  String get inPlaceEditTitle => 'Steuerung anordnen';

  @override
  String get inPlaceEditHint =>
      'Aktionen zwischen Leisten ziehen oder zum Anordnen tippen';

  @override
  String get inPlaceEditTopDock => 'Obere Leiste';

  @override
  String get inPlaceEditBottomDock => 'Untere Leiste';

  @override
  String get inPlaceEditDragToRemove => 'Hierher ziehen zum Entfernen';

  @override
  String get inPlaceEditAddToTop => 'Zur oberen Leiste hinzufügen';

  @override
  String get inPlaceEditAddToBottom => 'Zur unteren Leiste hinzufügen';

  @override
  String get inPlaceEditEmptyDock => 'Aktionen hier ablegen';

  @override
  String get inPlaceEditPlayerSettings => 'Player-Einstellungen';

  @override
  String get inPlaceEditMoveToMore => 'Ins Mehr-Menü verschieben';

  @override
  String get inPlaceEditMoveToAdvanced =>
      'Zu erweiterten Einstellungen verschieben';

  @override
  String get inPlaceEditHideAction => 'Aktion ausblenden';

  @override
  String get inPlaceEditHidden => 'Ausgeblendet';

  @override
  String get textEditorAutoHideAppBarLabel =>
      'App-Leiste automatisch ausblenden';

  @override
  String get textEditorCopyToMenuItem => 'Kopieren nach...';

  @override
  String get textEditorCopyToDialogTitle => 'In Ordner kopieren';

  @override
  String get textEditorCopyHereButton => 'Hierher kopieren';

  @override
  String get textEditorDuplicateMenuItem => 'Kopie erstellen';

  @override
  String get textEditorCopiedSuccessfully => 'Erfolgreich kopiert';

  @override
  String get textEditorSearchFilesHint => 'Dateien filtern…';

  @override
  String get audioRecordingQualityLabel => 'Audioaufnahme-Qualität';

  @override
  String get audioRecordingQualityVoice => 'Sprache';

  @override
  String get audioRecordingQualityStandard => 'Standard';

  @override
  String get audioRecordingQualityHigh => 'Hoch';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · Mono';
  }

  @override
  String get audioEditorCompressTitle => 'Dateigröße';

  @override
  String get audioEditorCompressOriginal => 'Original';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Geschätzte Größe: etwa $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Kodiert mit niedrigerer Bitrate zu AAC neu: kleinere Datei, geringere Qualität. Schnitte landen exakt an den gesetzten Stellen. Tags und Cover werden nicht übernommen.';

  @override
  String get entropyStepTitle => 'Zufall hinzufügen';

  @override
  String get entropyIntro =>
      'Mit dem Finger in unterschiedlichen, unvorhersehbaren Strichen über das Feld fahren. Die Bewegungen fließen zusätzlich zum sicheren Zufallsgenerator des Geräts in Schlüssel und Salts ein, ersetzen diesen aber nie.';

  @override
  String get entropyPadHint => 'Hier mit dem Finger zeichnen';

  @override
  String get entropyPadSemantics =>
      'Zufallsfeld. Ziehe den Finger darüber, um zufällige Bewegungen zu sammeln.';

  @override
  String entropyProgress(int percent) {
    return 'Zufall wird gesammelt … $percent %';
  }

  @override
  String get entropyComplete =>
      'Genug Zufall gesammelt. Bewege den Finger weiter, um mehr hinzuzufügen, oder fahre fort.';

  @override
  String get entropySkippedStatus =>
      'Übersprungen. Es wird nur der sichere Zufallsgenerator des Geräts verwendet. Auf dem Feld zeichnen, um wieder Zufall hinzuzufügen.';

  @override
  String get entropyPoolLabel => 'Zufallspool';

  @override
  String get entropySkip =>
      'Überspringen und nur den Geräte-Generator verwenden';

  @override
  String get entropyReviewLabel => 'Zufall';

  @override
  String get entropyReviewUserAdded => 'Fingerbewegung + Geräte-Generator';

  @override
  String get entropyReviewDeviceOnly => 'Nur Geräte-Generator';

  @override
  String get automationCaptureSectionHeader => 'Kamera und Mikrofon';

  @override
  String get automationAllowCaptureTitle =>
      'Kamera- und Mikrofonaufnahme erlauben';

  @override
  String get automationPermissionsSectionHeader => 'Berechtigungen';

  @override
  String get automationPermissionsIntro =>
      'Dies sind Android-Berechtigungen und gelten daher für die ganze App, nicht nur für diesen Tresor. Aufgeführt sind nur die, die die Einrichtung dieses Tresors nutzen kann, mit ihrem Status.';

  @override
  String get automationPermSetupNeededTitle => 'Einrichtung erforderlich';

  @override
  String get automationPermAlmostReadyTitle => 'Fast fertig';

  @override
  String get automationPermReadyTitle => 'Bereit';

  @override
  String get automationPermReadyMessage =>
      'Alles, was die Automatisierung für diesen Tresor benötigt, ist eingerichtet.';

  @override
  String get automationPermGrantButton => 'Gewähren';

  @override
  String get automationPermGranted => 'Gewährt';

  @override
  String get automationPermTagRequired => 'Erforderlich';

  @override
  String get automationPermTagRecommended => 'Empfohlen';

  @override
  String get automationPermTagOptional => 'Optional';

  @override
  String get automationPermDeniedMessage =>
      'Berechtigung nicht erteilt. Fragt Android nicht erneut, in den App-Einstellungen aktivieren.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'App-Einstellungen konnten nicht geöffnet werden. Öffne Einstellungen > Apps > VaultExplorer > Berechtigungen.';

  @override
  String get automationPermBatteryTitle => 'Uneingeschränkte Akkunutzung';

  @override
  String get automationPermBatteryDescription =>
      'Ermöglicht der Automatisierung, diesen Tresor zu entsperren, während VaultExplorer vollständig geschlossen ist. Ohne diese Berechtigung kann Android die Aktion blockieren.';

  @override
  String get automationPermNotificationsTitle => 'Benachrichtigungen';

  @override
  String get automationPermNotificationsDescription =>
      'Zeigt den Fortschritt für Importe, Exporte und Synchronisierung sowie die Statusanzeige während einer laufenden Aufnahme an.';

  @override
  String get automationPermAllFilesTitle => 'Zugriff auf alle Dateien';

  @override
  String get automationPermAllFilesDescription =>
      'Ermöglicht Import- und Exportaktionen die Verwendung einfacher Dateipfade wie /storage/emulated/0/…. Nicht erforderlich für content://-Links.';

  @override
  String get automationPermCameraTitle => 'Kamera';

  @override
  String get automationPermCameraDescription =>
      'Fotos und Videos, die durch die Automatisierung aufgenommen werden.';

  @override
  String get automationPermMicrophoneTitle => 'Mikrofon';

  @override
  String get automationPermMicrophoneDescription =>
      'Audioaufnahmen und Videoton. Wird auch bei der Foto- und Videoaufnahme überprüft.';

  @override
  String get automationPermOverlayDescription =>
      'Nur erforderlich, wenn deine Automatisierungs-App Foto- oder Videoaufnahmen unter Android 14+ per Broadcast startet. Nicht erforderlich, wenn sie direkt auf die Aufnahme-Aktivität zugreift.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count erforderliche Berechtigungen fehlen. Einige Automatisierungsaktionen schlagen fehl, bis sie erteilt werden.',
      one:
          '1 erforderliche Berechtigung fehlt. Einige Automatisierungsaktionen schlagen fehl, bis sie erteilt wird.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count empfohlene Einstellungen sind aus. Die Automatisierung funktioniert, ist aber eventuell weniger zuverlässig.',
      one:
          '1 empfohlene Einstellung ist aus. Die Automatisierung funktioniert, ist aber eventuell weniger zuverlässig.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'Größe beim Layoutwechsel zurücksetzen';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Listenzoom und Raster-/Masonry-Spalten beim Layoutwechsel auf Standard zurücksetzen';

  @override
  String get resetVaultThumbnailsTitle =>
      'Alle Tresore auf den Standard zurücksetzen';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Lässt jeden Tresor den obigen Miniaturansicht-Standards folgen, auch Tresore mit eigenen Einstellungen.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Tresore haben eigene Miniaturansichts-Einstellungen. Dem Standard folgen lassen?',
      one:
          '1 Tresor hat eigene Miniaturansichts-Einstellungen. Dem Standard folgen lassen?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tresore folgen jetzt dem Standard',
      one: '1 Tresor folgt jetzt dem Standard',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Ecken anpassen';

  @override
  String get scanResultTitle => 'Gescannte Seite';

  @override
  String get scanAutoDetectButton => 'Automatisch erkennen';

  @override
  String get scanFullImageButton => 'Ganzes Bild';

  @override
  String get scanFilterColor => 'Farbe';

  @override
  String get scanFilterGrayscale => 'Graustufen';

  @override
  String get scanHintSearching => 'Richten Sie die Kamera auf ein Dokument';

  @override
  String get scanHintFound => 'Dokument erkannt';

  @override
  String get scanNoDocumentFound =>
      'Kein Dokument erkannt. Ziehen Sie die Ecken passend zur Seite.';

  @override
  String get scanProcessingFailed =>
      'Diese Seite konnte nicht verarbeitet werden';

  @override
  String get scanDetectingEdges => 'Kanten werden erkannt…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Bilder';

  @override
  String get scanPdfFailed => 'Die PDF-Datei konnte nicht erstellt werden';

  @override
  String get settingsSearchHint => 'Einstellungen durchsuchen';

  @override
  String get settingsSearchClear => 'Suche löschen';

  @override
  String get settingsSearchNoResults => 'Keine passenden Einstellungen';

  @override
  String get settingsSearchNoResultsHint =>
      'Versuche es mit einem anderen Begriff oder prüfe die Schreibweise.';

  @override
  String get settingsSearchUnavailable =>
      'Diese Option erscheint nur, wenn eine zugehörige Einstellung aktiviert ist.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Komprimiere $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'Nicht genügend freier Speicherplatz — $required benötigt, nur $available frei.';
  }

  @override
  String get createArchiveNameLabel => 'Archivname';

  @override
  String get createArchiveNameHint => 'archiv';

  @override
  String get createArchiveSelectFormatTooltip => 'Format auswählen';

  @override
  String get createArchivePasswordLabel => 'Passwort (optional)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get passphraseStrengthFair => 'Mäßig';

  @override
  String get createArchiveCompressionLevel => 'Komprimierungsstufe';

  @override
  String get createArchiveSplitVolumes => 'In Teilarchive aufteilen';

  @override
  String get createArchiveSplitVolumeNone => 'Keine';

  @override
  String get createArchiveCustomVolumeSizeLabel =>
      'Benutzerdefinierte Teilegröße (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'z. B. 50';

  @override
  String get archiveCompressionStoreTitle =>
      'Speichern (0) — Keine Komprimierung';

  @override
  String get archiveCompressionFastTitle => 'Schnell (1–3) — Rasch';

  @override
  String get archiveCompressionNormalTitle => 'Normal (5) — Ausgewogen';

  @override
  String get archiveCompressionUltraTitle => 'Ultra (9) — Kleinste Größe';

  @override
  String get fileAssocDocumentViewer => 'Interner Dokumentbetrachter';

  @override
  String get archiveCompressionMethodLabel => 'Komprimierungsmethode';

  @override
  String get browserTabsEnabledTitle => 'Dateimanager-Tabs verwenden';

  @override
  String get browserTabsEnabledSubtitle =>
      'Mehrere Speicherorte geöffnet lassen und zwischen ihnen wechseln.';

  @override
  String get browserTabNew => 'Neuer Tab';

  @override
  String get browserTabClose => 'Tab schließen';

  @override
  String get browserTabCloseOthers => 'Andere Tabs schließen';

  @override
  String get browserTabDuplicate => 'Tab duplizieren';

  @override
  String get browserTabMoveToOtherPane => 'In den anderen Bereich verschieben';

  @override
  String get browserTabOpenInNewTab => 'In neuem Tab öffnen';

  @override
  String browserTabLimitReached(int max) {
    return 'Tab-Limit erreicht ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Tabs links schließen';

  @override
  String get browserTabCloseToRight => 'Tabs rechts schließen';

  @override
  String get dualPaneEnabledTitle => 'Zwei Bereiche verwenden';

  @override
  String get dualPaneEnabledSubtitle =>
      'Zwei geöffnete Tabs nebeneinander anzeigen, wenn der Bildschirm breit genug ist. Erfordert Dateimanager-Tabs.';

  @override
  String get pressBackAgainToExit => 'Zum Beenden erneut zurück drücken';

  @override
  String get tabEdgeSwipeLabel => 'Wischgeste zwischen Tabs';

  @override
  String get tabSwipeBetweenTabsTitle => 'Zwischen Tabs wischen';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Auf einem Ordner seitlich wischen, um zum nächsten oder vorherigen Tab zu wechseln.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'Tabs wechseln nur über die Tab-Leiste. Die beiden Gesten unten funktionieren dann überall auf dem Bildschirm.';

  @override
  String get tabSwipeRightOnFirstTab =>
      'Nach rechts wischen auf dem ersten Tab';

  @override
  String get tabSwipeRightAnywhere => 'Überall nach rechts wischen';

  @override
  String get tabSwipeLeftOnLastTab => 'Nach links wischen auf dem letzten Tab';

  @override
  String get tabSwipeLeftAnywhere => 'Überall nach links wischen';

  @override
  String get tabSwipeActionNewTab => 'Neuen Tab öffnen';

  @override
  String get tabSwipeActionOpenDrawer => 'Seitenmenü öffnen';

  @override
  String get hideSidebarTooltip => 'Seitenmenü ausblenden';

  @override
  String get showSidebarTooltip => 'Seitenmenü einblenden';

  @override
  String get tabSwipeActionLoopFirst => 'Im Kreis zum ersten Tab';

  @override
  String get tabSwipeActionLoopLast => 'Im Kreis zum letzten Tab';

  @override
  String get tabSwipeActionNothing => 'Nichts tun';

  @override
  String get tabSwipeRightNothingDesc =>
      'Das Seitenmenü öffnest du weiterhin am linken Bildschirmrand oder mit der Menü-Schaltfläche.';

  @override
  String get tabSwipeRightLoopDesc =>
      'Das Seitenmenü öffnest du am linken Bildschirmrand oder mit der Menü-Schaltfläche. Mit nur einem Tab öffnet diese Wischgeste es stattdessen.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'Neue Tabs öffnest du weiterhin über die Tab-Leiste.';

  @override
  String get tabSwipePreviewFirstTab => 'Erster Tab';

  @override
  String get tabSwipePreviewLastTab => 'Letzter Tab';

  @override
  String get appBarAtBottomLabel => 'App-Leiste unten anzeigen';

  @override
  String get appBarAtBottomDesc =>
      'Verschiebt die App-Leiste vom oberen an den unteren Bildschirmrand, wo sie mit dem Daumen leichter erreichbar ist.';

  @override
  String get sectionNavigation => 'Navigation';

  @override
  String get predictiveBackAnimationsLabel => 'Zurück-Vorschauanimationen';

  @override
  String get predictiveBackAnimationsDesc =>
      'Zeigt interaktive Vorschauen und Animationen beim Zurücknavigieren.';

  @override
  String get selectByIconLabel => 'Per Tippen auf das Symbol auswählen';

  @override
  String get selectByIconDesc =>
      'In der Listenansicht wählt ein Tippen auf das Symbol einer Datei oder eines Ordners das Element aus. Ist die Option aus, passiert beim Tippen auf das Symbol nichts.';

  @override
  String get doubleClickToOpenLabel => 'Doppelklick zum Öffnen';

  @override
  String get doubleClickToOpenDesc =>
      'Ein Klick wählt ein Element aus, ein Doppelklick öffnet es – wie in einem Desktop-Dateimanager. Ist die Option aus, öffnet ein einzelnes Tippen oder Klicken das Element.';

  @override
  String get showFileExtensionsLabel => 'Dateiendungen anzeigen';

  @override
  String get showFileExtensionsDesc =>
      'Zeigt die Endung am Ende von Dateinamen an. Bei der Suche werden Endungen immer angezeigt.';

  @override
  String get itemActionsMenuTitle => 'Elementaktionen';

  @override
  String get itemActionsQuickRowHeader => 'Schnellaktionen-Leiste';

  @override
  String get itemActionsMenuListHeader => 'Menüliste';

  @override
  String get itemActionsMoveToQuickRow =>
      'In die Schnellaktionen-Leiste verschieben';

  @override
  String get itemActionsMoveToMenuList => 'In die Menüliste verschieben';

  @override
  String get skinEditStarted =>
      'Skin-Editor ist aktiv. Nutze die schwebenden Schaltflächen auf jedem Bildschirm, um eine Farbe auszuwählen und zu ändern.';

  @override
  String get skinEditSaved => 'Skin gespeichert';

  @override
  String get skinEditPickTooltip => 'Element zum Umfärben auswählen';

  @override
  String get skinEditPickStopTooltip =>
      'Auswahl beenden und App normal bedienen';

  @override
  String get skinEditDoneTooltip => 'Speichern und Skin-Editor schließen';

  @override
  String get skinEditHint =>
      'Tippe auf ein Element, um seine Farbe zu ändern. Tippe erneut auf die Pipette, um die App normal zu bedienen.';

  @override
  String get skinEditLayersTitle => 'Farben an dieser Stelle';

  @override
  String get skinEditAlsoUsedBy => 'Dieselbe Farbe wird auch verwendet von';

  @override
  String get skinEditClosest =>
      'Keine exakte Übereinstimmung für diese Farbe – das ist die ähnlichste Skin-Farbe.';

  @override
  String get skinEditNoMatch =>
      'Diese Stelle verwendet keine Skin-Farbe direkt. Wähle eine Farbe aus der Liste.';

  @override
  String get skinEditAllColors => 'Alle Farben';

  @override
  String get skinEditBackToEditor => 'Zurück zum Farbeditor';

  @override
  String get skinEditStatusInherited => 'Geerbt';

  @override
  String get skinEditReset => 'Zurücksetzen';

  @override
  String get skinEditMoreOptions => 'Alle Farben und Optionen';

  @override
  String get skinEditCollapse => 'Bereich einklappen';

  @override
  String get skinEditExpand => 'Bereich ausklappen';

  @override
  String skinEditPageColors(String page) {
    return 'Farben auf $page';
  }

  @override
  String get skinEditDockTop => 'Bereich nach oben verschieben';

  @override
  String get skinEditDockBottom => 'Bereich nach unten verschieben';

  @override
  String get skinEditEditorIndependent =>
      'Der Texteditor verwendet eigene Farben, daher erscheinen Änderungen hier erst, wenn er dem App-Skin folgt.';

  @override
  String get cameraKeepShootingTooltip =>
      'Nach jeder Aufnahme weiter aufnehmen';

  @override
  String get cameraSegmentLengthOff => 'Aus';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Aufnahme in Abschnitte aufteilen, die fortlaufend gespeichert werden';

  @override
  String get cameraFrameRateAuto => 'Auto';

  @override
  String get cameraSegmentSpaceMessage =>
      'Nicht genug Platz im Tresor. Die Aufnahme wurde gestoppt; der nicht speicherbare Teil bleibt zur Prüfung erhalten.';

  @override
  String get audioSegmentedStopTitle => 'Aufnahme beenden?';

  @override
  String get audioSegmentedStopMessage =>
      'Bisher aufgenommene Teile sind bereits im Tresor gespeichert. Jetzt beenden und den Rest speichern?';

  @override
  String get audioSegmentedStopAction => 'Beenden und speichern';

  @override
  String get audioUnsavedPartsTitle => 'Einige Teile wurden nicht gespeichert';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aufgenommene Teile konnten nicht gespeichert werden.',
      one: '1 aufgenommener Teil konnte nicht gespeichert werden.',
    );
    return '$_temp0 Speicher freigeben und erneut versuchen oder verwerfen.';
  }

  @override
  String get segmentRetrySave => 'Erneut versuchen';

  @override
  String get imageEditorActionAuto => 'Auto';

  @override
  String get imageEditorActionFlip => 'Spiegeln';

  @override
  String get imageEditorActionRotate => 'Drehen';

  @override
  String get imageEditorActionColor => 'Farbe';

  @override
  String get imageEditorActionOpacity => 'Deckkraft';

  @override
  String get imageEditorActionStyle => 'Stil';

  @override
  String get imageEditorExportSave => 'Exportieren / Speichern';

  @override
  String get imageEditorRevertOriginal => 'Auf Original zurücksetzen';

  @override
  String get imageEditorTuneImageToolLabel => 'Feinabstimmung';

  @override
  String get imageEditorLooksToolLabel => 'Looks';

  @override
  String get imageEditorLookCurrent => 'Aktuell';

  @override
  String get imageEditorLookPortrait => 'Porträt';

  @override
  String get imageEditorLookDramatic => 'Dramatisch';

  @override
  String get imageEditorLookVintage => 'Vintage';

  @override
  String get imageEditorTuneAmbiance => 'Ambiente';

  @override
  String get imageEditorTuneWarmth => 'Wärme';

  @override
  String get imageEditorTuneShadows => 'Schatten';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'Winkel';

  @override
  String get imageEditorTextPlaceholder => 'DOPPELTIPPEN, UM TEXT ZU ÄNDERN';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Foto $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Aufnahme pausieren';

  @override
  String get cameraResumeRecordingTooltip => 'Aufnahme fortsetzen';

  @override
  String get cameraSnapshotTooltip => 'Foto während der Aufnahme aufnehmen';

  @override
  String get cameraPauseFailedMessage =>
      'Aufnahme konnte nicht pausiert oder fortgesetzt werden';

  @override
  String get floatingPlayerTitle => 'Schwebender Video-Player';

  @override
  String get floatingPlayerSubtitle =>
      'Beim Schließen des Players läuft das Video in einem kleinen, verschiebbaren Fenster weiter.';

  @override
  String get keepScreenOnPlaybackTitle =>
      'Bildschirm beim Abspielen eingeschaltet lassen';

  @override
  String get keepScreenOnImagesTitle =>
      'Bildschirm bei Bildern eingeschaltet lassen';

  @override
  String get keepScreenOnImagesIdleTitle =>
      'Stoppen nach so langer Zeit ohne Berührung';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'Der Bildschirm bleibt an, solange ein Bild geöffnet ist. Eine Sperre, die auf das Ausschalten des Bildschirms wartet, greift dann nicht';

  @override
  String get floatingPlayerExpandTooltip => 'Vergrößern';

  @override
  String get floatingPlayerAudioOnly => 'Nur Audio';

  @override
  String get masterLockTitle => 'Hauptsperre';

  @override
  String get masterLockInactiveSubtitle =>
      'Ein Passwort, eine PIN oder ein Muster zum Öffnen der App verlangen';

  @override
  String get masterLockChooseTitle => 'Wähle, wie die App gesperrt wird';

  @override
  String get masterLockBackupTitle => 'Ersatz-Entsperrung hinzufügen';

  @override
  String get masterLockBackupMessage =>
      'Die biometrische Entsperrung braucht ein Passwort, eine PIN oder ein Muster als Rückfall. Auch eines davon einrichten.';

  @override
  String get masterCredentialPassword => 'Passwort';

  @override
  String get masterCredentialPattern => 'Muster';

  @override
  String get masterCredentialSet => 'Festgelegt';

  @override
  String get masterCredentialNotSet => 'Nicht festgelegt';

  @override
  String get duressMasterLockRequired =>
      'In den App-Sicherheitseinstellungen muss eine Hauptsperre aktiviert sein, um die Nötigungs-Entsperrung zu konfigurieren.';

  @override
  String get skinTokenGroupSurface => 'Oberflächen';

  @override
  String get skinTokenGroupContent => 'Text und Symbole';

  @override
  String get skinTokenGroupBorder => 'Rahmen';

  @override
  String get skinTokenGroupChrome => 'Obere Leiste';

  @override
  String get skinTokenGroupAction => 'Schaltflächen';

  @override
  String get skinTokenGroupControl => 'Schalter und Schieberegler';

  @override
  String get skinTokenGroupChoice => 'Chips und Segmente';

  @override
  String get skinTokenGroupSelection => 'Ausgewählte Elemente';

  @override
  String get skinTokenGroupOverlay => 'Menüs, Dialoge und Sheets';

  @override
  String get skinTokenGroupFloating => 'Schwebende Elemente';

  @override
  String get skinTokenSurfacePage => 'Seitenhintergrund';

  @override
  String get skinTokenSurfaceCard => 'Karten und Zeilen';

  @override
  String get skinTokenSurfaceCardActive => 'Aktive Karte';

  @override
  String get skinTokenSurfaceTile => 'Kacheln und Vorschaubilder';

  @override
  String get skinTokenSurfaceField => 'Eingabefelder';

  @override
  String get skinTokenContentPrimary => 'Haupttext';

  @override
  String get skinTokenContentSecondary => 'Sekundärtext';

  @override
  String get skinTokenContentIcon => 'Symbole';

  @override
  String get skinTokenBorderDivider => 'Trennlinien';

  @override
  String get skinTokenBorderOutline => 'Umrandungen';

  @override
  String get skinTokenBorderFocus => 'Fokusring';

  @override
  String get skinTokenChromeOnTopBar => 'Text und Symbole der oberen Leiste';

  @override
  String get skinTokenActionPrimary => 'Gefüllte Schaltflächen';

  @override
  String get skinTokenActionOnPrimary => 'Beschriftung gefüllter Schaltflächen';

  @override
  String get skinTokenActionTonal => 'Erhobene Schaltflächen';

  @override
  String get skinTokenActionOnTonal => 'Beschriftung erhobener Schaltflächen';

  @override
  String get skinTokenActionText => 'Text- und Umrandungsschaltflächen';

  @override
  String get skinTokenControlActive => 'Bedienelement aktiv';

  @override
  String get skinTokenControlOnActive => 'Schalter-Daumen und Häkchen';

  @override
  String get skinTokenControlTrack => 'Bedienelement-Spur';

  @override
  String get skinTokenControlInactive => 'Bedienelement inaktiv';

  @override
  String get skinTokenChoiceBackground => 'Chip';

  @override
  String get skinTokenChoiceSelected => 'Ausgewählter Chip';

  @override
  String get skinTokenChoiceOnSelected => 'Beschriftung ausgewählter Chip';

  @override
  String get skinTokenChoiceBorder => 'Chip-Rahmen';

  @override
  String get skinTokenSelectionFill => 'Ausgewählte Zeile';

  @override
  String get skinTokenSelectionOn => 'Text und Symbole der ausgewählten Zeile';

  @override
  String get skinTokenOverlayMenu => 'Menüs';

  @override
  String get skinTokenOverlayOnMenu => 'Menütext';

  @override
  String get skinTokenOverlayDialog => 'Dialoge';

  @override
  String get skinTokenOverlayOnDialog => 'Dialogtitel';

  @override
  String get skinTokenOverlaySheet => 'Bottom-Sheets';

  @override
  String get skinTokenOverlayOnSheet => 'Bottom-Sheet-Text';

  @override
  String get skinTokenOverlayScrim => 'Abdunklung hinter Dialogen';

  @override
  String get skinTokenFloatingFab => 'Runder Hinzufügen-Button';

  @override
  String get skinTokenFloatingOnFab => 'Symbol des runden Hinzufügen-Buttons';

  @override
  String get skinTokenFloatingToast => 'Benachrichtigungs-Pille';

  @override
  String get skinTokenFloatingOnToast => 'Text der Benachrichtigungs-Pille';

  @override
  String get skinTokenFloatingTooltip => 'Tooltips';

  @override
  String get skinTokenFloatingOnTooltip => 'Tooltip-Text';

  @override
  String get skinTokenGroupAccent => 'Akzentfarben';

  @override
  String get skinTokenGroupStatus => 'Status und Fehler';

  @override
  String get skinTokenSurfacePanel => 'Bedienfelder';

  @override
  String get skinTokenChromeBar => 'Leisten und Tab-Leisten';

  @override
  String get skinTokenAccentPrimary => 'Akzent';

  @override
  String get skinTokenAccentSecondary => 'Sekundärer Akzent';

  @override
  String get skinTokenAccentTertiary => 'Tertiärer Akzent';

  @override
  String get skinTokenAccentTertiaryContainer => 'Tertiäre Akzentfüllung';

  @override
  String get skinTokenAccentOnTertiaryContainer =>
      'Text auf tertiärer Akzentfüllung';

  @override
  String get skinTokenStatusDanger => 'Fehler und Löschen';

  @override
  String get skinTokenStatusOnDanger => 'Text auf Fehlerfarbe';

  @override
  String get skinTokenStatusDangerContainer => 'Füllung von Fehlermeldungen';

  @override
  String get skinTokenStatusOnDangerContainer => 'Text von Fehlermeldungen';

  @override
  String get skinTokenStatusInfo => 'Füllung von Infomeldungen';

  @override
  String get skinTokenStatusOnInfo => 'Text von Infomeldungen';

  @override
  String get bookReaderOpenFailed => 'Dieses Buch konnte nicht geöffnet werden';

  @override
  String get comicNoPages => 'Keine Bilder in diesem Comic gefunden';

  @override
  String get comicPageLoadFailed => 'Diese Seite konnte nicht geladen werden';

  @override
  String get comicReadingDirectionRtl => 'Leserichtung: von rechts nach links';

  @override
  String get comicReadingDirectionLtr => 'Leserichtung: von links nach rechts';

  @override
  String get epubTextSize => 'Textgröße';

  @override
  String get epubThemeOriginal => 'Original';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Kapitel $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Lesereinstellungen';

  @override
  String get bookReaderTextSection => 'Text';

  @override
  String get bookReaderReadingModeTitle => 'Lesemodus';

  @override
  String get bookReaderPageFlippingLabel => 'Seitenwechsel';

  @override
  String get bookReaderColorModeLabel => 'Farbmodus';

  @override
  String get bookReaderTextDirectionLabel => 'Textrichtung';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'Zwei Seiten im Querformat';

  @override
  String get bookReaderPageMarginsLabel => 'Seitenränder';

  @override
  String get bookReaderFontFaceLabel => 'Schriftart';

  @override
  String get bookReaderFontPublisherDefault => 'Verlagsstandard';

  @override
  String get bookReaderFontSerif => 'Serifenschrift';

  @override
  String get bookReaderFontSansSerif => 'Serifenlose Schrift';

  @override
  String get bookReaderFontMonospace => 'Monospace';

  @override
  String get bookReaderFontWeightLabel => 'Schriftstärke';

  @override
  String get bookReaderLineSpacingLabel => 'Zeilenabstand';

  @override
  String get bookReaderTextAlignmentLabel => 'Textausrichtung';

  @override
  String get bookReaderTextAlignLeft => 'Links';

  @override
  String get bookReaderTextAlignJustified => 'Blocksatz';

  @override
  String get bookReaderTextAlignCenter => 'Zentriert';

  @override
  String get bookReaderTextAlignRight => 'Rechts';

  @override
  String get comicReaderModeSinglePage => 'Einzelseite';

  @override
  String get comicReaderModeTwoPageSpread => 'Doppelseite';

  @override
  String get vaultSyncBrowseAllButton => 'Alle Elemente durchsuchen';

  @override
  String get vaultSyncExplorerTitle => 'Beide Speicher durchsuchen';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Nichts anzuzeigen';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'In diesem Ordner passt kein Element zu diesem Filter.';

  @override
  String get vaultSyncExplorerLoadFailedTitle =>
      'Dieser Ordner konnte nicht gelesen werden';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'Einer der beiden Speicher konnte nicht aufgelistet werden. Sicherstellen, dass beide entsperrt und verbunden sind, dann erneut versuchen.';

  @override
  String get vaultSyncFilterAll => 'Alle';

  @override
  String get vaultSyncFilterDifferences => 'Unterschiede';

  @override
  String get vaultSyncFilterNewer => 'Neuere Kopie';

  @override
  String get vaultSyncFilterConflicts => 'Überprüfung nötig';

  @override
  String get vaultSyncFilterDeletions => 'Löschungen';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'Kein Element passt zu diesem Filter.';

  @override
  String get vaultSyncSortTooltip => 'Sortieren';

  @override
  String get vaultSyncSortPath => 'Pfad';

  @override
  String get vaultSyncSortSize => 'Größte zuerst';

  @override
  String get vaultSyncSortModified => 'Neueste zuerst';

  @override
  String get vaultSyncSortStatus => 'Status';

  @override
  String get vaultSyncStatusInSync => 'Synchron';

  @override
  String get vaultSyncStatusFolder => 'Ordner';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Löschungen',
      one: '1 Löschung',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente endgültig löschen? Nicht rückgängig zu machen.',
      one: '1 Element endgültig löschen? Nicht rückgängig zu machen.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'Nach dem Löschen sind die Ergebnisse möglicherweise veraltet. Zum Aktualisieren erneut vergleichen.';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count ausgewählt';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Kopie in $side öffnen';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Ordner öffnen';

  @override
  String get vaultSyncShowInFolderAction => 'Im Ordner anzeigen';

  @override
  String get vaultSyncDeleteFromBothAction => 'Aus beiden Speichern löschen';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left und $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Löscht diese Elemente endgültig aus $where, einschließlich Ordnerinhalt. Nicht rückgängig zu machen.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente gelöscht',
      one: '1 Element gelöscht',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return '$deleted gelöscht, aber $failed konnten nicht gelöscht werden';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Kopiert';

  @override
  String get vaultSyncCopyFailedMessage =>
      'Einige Elemente konnten nicht kopiert werden. Details finden Sie in der Übertragungsliste.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return '$name konnte nicht geöffnet werden';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'Nicht in diesem Speicher';

  @override
  String get vaultSyncDetailsFolder => 'Ordner';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Neuer in $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count nur in $storage';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count neuer in $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Ordner — nur in $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'Einwegkopie';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Kopiert neue und aktualisierte Dateien in die angezeigte Richtung; die Quelle bleibt unverändert.';

  @override
  String get vaultSyncDirectionMirror => 'Spiegelsynchronisierung';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Ersetzt das Ziel durch eine exakte Kopie; zusätzliche Elemente im Ziel werden gelöscht.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Kopieren → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Jetzt nach $storage kopieren';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Aus $storage löschen';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Beim Synchronisieren aus $storage löschen';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Nur in $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Ersten Speicher wählen';

  @override
  String get vaultSyncChooseSecondStorage => 'Zweiten Speicher wählen';

  @override
  String get vaultSyncChangeButton => 'Ändern';

  @override
  String get vaultSyncChooseButton => 'Wählen';

  @override
  String get vaultSyncChooseStorageTitle => 'Speicher wählen';

  @override
  String get vaultSyncChooseStorageHint =>
      'Wählen Sie zuerst einen Speicher und dann den Ordner darin, der verglichen werden soll.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Aktuell';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Ordner in $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Richtung';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Löscht Dateien';

  @override
  String get vaultSyncDirectionSourceLabel => 'Quelle';

  @override
  String get vaultSyncDirectionTargetLabel => 'Ziel';

  @override
  String get vaultSyncDirectionSwapButton => 'Tauschen';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'Empfohlen';

  @override
  String get categoriesSectionTitle => 'Kategorien';

  @override
  String get categoryShortcutsTitle => 'Kategorie-Verknüpfungen';

  @override
  String get categoryShortcutsEnable => 'Kategorie-Verknüpfungen anzeigen';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Bilder, Videos, Audio und Dokumente aus all Ihren Speichern in der Seitenleiste';

  @override
  String get categoryShortcutsRestore =>
      'Standard-Verknüpfungen wiederherstellen';

  @override
  String get categorySourceAll => 'Alle Speicher';

  @override
  String get categorySourceTooltip => 'Quelle auswählen';

  @override
  String get categoryFolderStructure => 'Ursprüngliche Ordnerstruktur anzeigen';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wird gescannt… $count Ordner überprüft',
      one: 'Wird gescannt… 1 Ordner überprüft',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'Nichts in dieser Kategorie gefunden';

  @override
  String get categoryNoVaultsUnlocked => 'Kein Tresor ist entsperrt';

  @override
  String get categoryScanLimitReached =>
      'Ergebnisse sind möglicherweise unvollständig – der Suchlauf hat das Limit erreicht.';

  @override
  String get categoryShareOneSource =>
      'Wählen Sie Dateien aus jeweils nur einem Speicher aus, um sie zu teilen.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien bereit zum Einfügen',
      one: '1 Datei bereit zum Einfügen',
    );
    return '$_temp0 – Ordner zum Einfügen öffnen';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'Kategorie-Index in Tresoren speichern';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Wird beim Öffnen einer Kategorie verschlüsselt im Konfigurationsordner jedes Tresors gespeichert, damit Dateien beim nächsten Mal sofort erscheinen. Auf dem Telefon wird nichts gespeichert.';

  @override
  String get categoryIndexClear => 'Kategorie-Indizes löschen';

  @override
  String get categoryIndexClearSubtitle =>
      'Entfernt den Index aus allen entsperrten Tresoren';

  @override
  String get categoryIndexCleared => 'Kategorie-Indizes gelöscht';

  @override
  String get lockFlushRefusedTitle => 'Schreiben auf das Gerät nicht möglich';

  @override
  String lockFlushRefusedMessage(String name) {
    return '$name wurde nicht gesperrt, weil das Gerät die letzten Änderungen nicht angenommen hat. Sie warten noch in der App. Prüfen Sie die Verbindung und versuchen Sie es erneut, oder sperren Sie trotzdem und verwerfen Sie die Änderungen.';
  }

  @override
  String get lockAnywayButton => 'Trotzdem sperren';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge werden nicht angezeigt',
      one: '1 Eintrag wird nicht angezeigt',
      zero: '0 Einträge werden nicht angezeigt',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Details';

  @override
  String get vaultListingSymbolicLinksTitle => 'Verknüpfungen';

  @override
  String get vaultListingSymbolicLinksNote =>
      'Verknüpfungen öffnen beim Antippen ihr Ziel. Relative Ziele bleiben im Tresor; absolute oder defekte lassen sich nicht öffnen.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Nicht angezeigte Einträge';

  @override
  String get vaultListingHiddenEntriesBody =>
      'Diese Einträge sind im Tresor vorhanden, konnten aber nicht aufgelistet werden. Häufig erstellt eine Synchronisierungs-App Konfliktkopien (zum Beispiel „name (1)“) oder ein Upload ist noch nicht abgeschlossen. Konfliktkopien lassen sich mit Cryptomator auf einem Computer beheben. Hier wurde nichts geändert oder gelöscht.';

  @override
  String get vaultListingTargetUnreadable => '(Ziel nicht lesbar)';

  @override
  String get vaultListingLinkTargetCopied => 'Linkziel kopiert';

  @override
  String get galleryFilterTooltip => 'Filter';

  @override
  String get galleryFilterMenuOpen => 'Filtern…';

  @override
  String get galleryFilterClearAll => 'Filter zurücksetzen';

  @override
  String get galleryFilterClear => 'Zurücksetzen';

  @override
  String get galleryFilterMatchAny => 'Beliebige';

  @override
  String get galleryFilterMatchAll => 'Alle';

  @override
  String get galleryFoldersMenu => 'Galerie-Ordner';

  @override
  String get galleryFoldersHint =>
      'Festlegen, welche Ordner die Galerie durchsucht (inklusive Unterordner). Ohne Auswahl wird der gesamte Speicher durchsucht.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$shown von $total angezeigt';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Gesamt: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Fotodetails werden gelesen: $done von $total. Tags, Orte und Kameras erscheinen nach und nach.';
  }

  @override
  String get galleryFilterSearchHint => 'Tags, Orte, Kameras, Ordner suchen…';

  @override
  String get galleryFilterTapHint =>
      'Tippen: nur diese anzeigen. Lange drücken: ausblenden.';

  @override
  String get galleryFilterGroupBy => 'Gruppieren nach';

  @override
  String galleryFilterShowAll(int count) {
    return 'Alle $count';
  }

  @override
  String get galleryFilterShowFewer => 'Weniger';

  @override
  String get galleryGroupNone => 'Keine';

  @override
  String get galleryGroupDay => 'Tag';

  @override
  String get galleryGroupMonth => 'Monat';

  @override
  String get galleryGroupYear => 'Jahr';

  @override
  String get galleryGroupFolder => 'Ordner';

  @override
  String get galleryGroupType => 'Typ';

  @override
  String get galleryGroupPlace => 'Ort';

  @override
  String get galleryGroupCamera => 'Kamera';

  @override
  String get galleryFilterSectionType => 'Typ';

  @override
  String get galleryFilterSectionTags => 'Tags';

  @override
  String get galleryFilterSectionPlaces => 'Orte';

  @override
  String get galleryFilterSectionCameras => 'Kameras';

  @override
  String get galleryFilterSectionRating => 'Bewertung';

  @override
  String get galleryFilterSectionSize => 'Dateigröße';

  @override
  String get galleryFilterSectionFolders => 'Ordner';

  @override
  String get galleryFilterSectionMissing => 'Fehlend';

  @override
  String get galleryTypePhotos => 'Fotos';

  @override
  String get galleryTypeVideos => 'Videos';

  @override
  String get galleryTypeAnimated => 'Animiert';

  @override
  String get galleryOrientationLandscape => 'Querformat';

  @override
  String get galleryOrientationPortrait => 'Hochformat';

  @override
  String get galleryOrientationSquare => 'Quadratisch';

  @override
  String get gallerySizeSmall => 'Unter 1 MB';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => 'Über 10 MB';

  @override
  String get galleryMissingLocation => 'Kein Ort';

  @override
  String get galleryMissingTags => 'Keine Tags';

  @override
  String get galleryMissingCamera => 'Keine Kamerainfo';

  @override
  String get galleryMissingDateTaken => 'Kein Aufnahmedatum';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Nächste Stadt im Umkreis von $km km';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'Keine Stadt im Umkreis von $km km: nach Koordinaten gruppiert';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Schlüsseldateien beim Entsperren sichern';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Legt neben den Originalen eine Kopie von masterkey.cryptomator und vault.cryptomator ab, wie Cryptomator am Computer. Gilt ab dem nächsten Entsperren. Schreibgeschützte Sitzungen schreiben nie.';

  @override
  String get cryptomatorUpgradeTitle => 'Tresorformat aktualisieren';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'Dieser Tresor verwendet das ältere Format 7.';

  @override
  String get cryptomatorUpgradeLockFirst => 'Tresor zum Aktualisieren sperren';

  @override
  String get cryptomatorUpgradeWarning =>
      'Beim Aktualisieren wird dieser Tresor auf Format 8 umgestellt. Das lässt sich nicht rückgängig machen, und Cryptomator-Versionen vor 1.6 können den Tresor danach nicht mehr öffnen.\n\nEine Kopie der aktuellen Schlüsseldatei bleibt als masterkey.cryptomator.<id>.bkup erhalten. Wenn eine andere App diesen Tresor synchronisiert, lassen Sie die Synchronisierung zuerst abschließen.';

  @override
  String get cryptomatorUpgradeConfirm =>
      'Mir ist klar, dass sich das nicht rückgängig machen lässt';

  @override
  String get cryptomatorUpgradeAction => 'Aktualisieren';

  @override
  String get cryptomatorUpgradedMessage => 'Tresor auf Format 8 aktualisiert';

  @override
  String get cryptomatorUpgradeUnlockedError => 'Sperren Sie zuerst den Tresor';

  @override
  String get cryptomatorConfigMissingWarning =>
      'vault.cryptomator fehlt. Synchronisiert eine andere App diesen Tresor, warten, bis sie fertig ist, und erneut versuchen. Nicht aktualisieren.';

  @override
  String get cryptomatorUpgradeFailedMessage =>
      'Tresor konnte nicht aktualisiert werden';

  @override
  String get newSymbolicLinkTitle => 'Neuer symbolischer Link';

  @override
  String get symbolicLinkNameHint => 'Name des Links';

  @override
  String get symbolicLinkTargetHint => 'Verweist auf';

  @override
  String get symbolicLinkTargetHelper =>
      'Wird unverändert gespeichert. Relative Ziele werden beim Öffnen im Tresor aufgelöst; absoluten Zielen wird nicht gefolgt.';

  @override
  String get symbolicLinkTargetTooLong =>
      'Ziel ist zu lang (maximal 32.767 Byte)';

  @override
  String get symbolicLinkTargetInvalid =>
      'Das Ziel darf kein Nullzeichen enthalten';

  @override
  String get symbolicLinkNameTaken =>
      'Eine Datei, ein Ordner oder ein Link mit diesem Namen existiert bereits';

  @override
  String get deleteSymbolicLinkTitle => 'Symbolischen Link löschen?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'Den Link „$name“ löschen? Nur der Link wird entfernt, nicht sein Ziel.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Symbolischen Link umbenennen';

  @override
  String get symbolicLinkBrowseTarget => 'Tresor durchsuchen';

  @override
  String get symbolicLinkSelectTargetTitle => 'Ziel für Verknüpfung auswählen';

  @override
  String get symbolicLinkSelectThisFolder => 'Diesen Ordner auswählen';

  @override
  String get symbolicLinkPickerLoadError =>
      'Dieser Ordner konnte nicht geladen werden';

  @override
  String get shortcutBadge => 'Verknüpfung';

  @override
  String get emptyFolder => 'Dieser Ordner ist leer';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Einen relativen Pfad innerhalb dieses Containers verwenden. Das Ziel darf fehlen; Umbenennen oder Löschen des Links ändert es nicht.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'Das Ziel muss ein relativer Pfad innerhalb dieses Containers sein.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'Von hier lässt sich kein relatives Ziel bilden. Geben Sie das Ziel stattdessen ein.';

  @override
  String get editMetadataAction => 'Metadaten bearbeiten';

  @override
  String get editTagsAction => 'Tags bearbeiten';

  @override
  String get editDateTimeAction => 'Datum und Uhrzeit bearbeiten';

  @override
  String get removeMetadataAction => 'Metadaten entfernen';

  @override
  String get metadataFormatsNote =>
      'Tags, Datumsangaben und Entfernen werden in JPEG-, PNG- und WebP-Bilder geschrieben, Datumsangaben in HEIC. Andere Dateien erhalten nur ein neues Änderungsdatum.';

  @override
  String get metadataReadOnlyMessage => 'Dieser Tresor ist schreibgeschützt';

  @override
  String get tagsAddHint => 'Tags hinzufügen, durch Kommas getrennt';

  @override
  String get tagsNoneYet => 'Noch keine Tags';

  @override
  String get dateModeSet => 'Festlegen';

  @override
  String get dateModeShift => 'Verschieben';

  @override
  String get dateModeFromModified => 'Aus Änderungsdatum';

  @override
  String get dateModeFromName => 'Aus Dateiname';

  @override
  String get dateShiftLater => 'Später';

  @override
  String get dateShiftEarlier => 'Früher';

  @override
  String get dateDaysLabel => 'Tage';

  @override
  String get dateHoursLabel => 'Stunden';

  @override
  String get dateMinutesLabel => 'Minuten';

  @override
  String get dateAlsoSetModified => 'Auch das Änderungsdatum der Datei setzen';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched von $total Dateinamen enthalten ein Datum';
  }

  @override
  String get stripExifLabel => 'Exif (Kamera, Datum, Ort)';

  @override
  String get stripXmpLabel => 'XMP (Tags, Bewertung, Bearbeitungsdaten)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (Bildunterschriften, Credits)';

  @override
  String get stripCommentsLabel => 'Kommentare';

  @override
  String get stripIccLabel => 'Farbprofil (kann Farben verändern)';

  @override
  String get stripKeepOrientationLabel => 'Ausrichtung beibehalten';

  @override
  String get stripKeepOrientationDesc =>
      'Ohne sie können quer aufgenommene Fotos gedreht erscheinen';

  @override
  String get stripWarning =>
      'Dies schreibt die Dateien neu und kann nicht rückgängig gemacht werden.';

  @override
  String metadataProgress(int done, int total) {
    return '$done von $total wird aktualisiert';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien aktualisiert',
      one: '1 Datei aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Nichts zu ändern';

  @override
  String metadataResultSkipped(int count) {
    return '$count übersprungen (nicht unterstützt)';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count fehlgeschlagen';
  }

  @override
  String get showNoMediaFoldersLabel => '.nomedia-Ordner anzeigen';

  @override
  String get showNoMediaFoldersDesc =>
      'Mit .nomedia markierte Ordner einbeziehen, die Galerie-Apps normalerweise überspringen';

  @override
  String get motionPhotoCopyNote =>
      'Die bearbeitete Kopie ist ein Standbild. Originaldatei, EXIF-Metadaten und eingebettetes Video bleiben unverändert.';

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
      'Löscht gespeicherte Fotodetails. Der Index wird beim Durchsuchen neu aufgebaut.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Löscht gespeicherte Titeldetails. Der Musikmodus baut den Index beim nächsten Öffnen neu auf.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'Kopie im App-Speicher gelöscht. Den Tresor mit Schreibzugriff öffnen, um auch die Index-Kopie im Tresor zu löschen.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Löscht die zwischengespeicherten Miniaturansichten des Lokalen Speichers. Sie werden beim Durchsuchen der Medien neu erstellt.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Erkannt: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Sieht unverschlüsselt aus; dieses Tool benötigt einen verschlüsselten Container';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'Automatisch nicht erkannt; VeraCrypt wird angenommen';

  @override
  String get vcToolsManualFormat => 'Manuell festlegen';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'Nicht genügend freier Speicherplatz auf dem Gerät für diese Größe.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'Neue Größe: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'Neue Größe: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'Dateigröße';

  @override
  String get vcToolsCurrentSize => 'Aktuelle Größe';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Auf dem Gerät verfügbar: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead =>
      'Stattdessen exakte Gesamtgröße festlegen';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'Geben Sie bei einem Datenträgerabbild (VHD/VHDX) die neue virtuelle Gesamtdatenträgergröße ein, nicht die Dateigröße.';

  @override
  String get vcToolsNewTotalSize => 'Neue Gesamtgröße';

  @override
  String get vcToolsAddSize => 'Hinzufügen';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Verdoppeln';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'Die neue Größe muss größer als die aktuelle Größe sein.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'Nicht genügend freier Speicherplatz auf dem Gerät.';

  @override
  String get vcToolsContainerSectionHeader => 'Container';

  @override
  String get vcToolsCredentialsSectionHeader => 'Anmeldedaten';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Volume-Optionen';

  @override
  String get vcToolsDetectingFormat => 'Wird erkannt…';

  @override
  String get indexesAndThumbnailsTitle => 'Indizes & Miniaturansichten';

  @override
  String get resetFileManagerSettingsTitle =>
      'Dateimanager-Einstellungen zurücksetzen?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Setzt jede Option auf diesem Bildschirm auf den Standard zurück, einschließlich Tabs, Layout, Werkzeugleiste, Raster, Miniaturansichten, Viewer und Skin. Dateien, Lesezeichen und ordnerspezifische Einstellungen bleiben unverändert.';

  @override
  String get dropImportOverlayLabel =>
      'Zum Importieren in diesen Ordner ablegen';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abgelegte Elemente können nicht importiert werden',
      one: '1 abgelegtes Element kann nicht importiert werden',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Container oder Tresorordner ablegen, um ihn hinzuzufügen';

  @override
  String get dropVaultUnsupported =>
      'Container-Dateien oder nur einen einzelnen Tresorordner ablegen.';

  @override
  String get pathFieldHint => 'Pfad eingeben';

  @override
  String get editPathTooltip => 'Pfad bearbeiten';

  @override
  String get goToPathTooltip => 'Los';

  @override
  String get pathOutsideStorage =>
      'Dieser Pfad liegt außerhalb dieses Speichers';

  @override
  String pathNotFound(String path) {
    return 'Pfad nicht gefunden: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'In neuem Fenster öffnen';

  @override
  String get storageLocationLabel => 'Speicherort';

  @override
  String get storageLocationPicked => 'Ort auswählen';

  @override
  String get storageLocationAppStorage => 'App-Speicher';

  @override
  String get appStorageCreateNote =>
      'Wird im privaten App-Speicher abgelegt, auf den nur diese App zugreifen kann. Beim Deinstallieren der App oder Löschen ihrer Daten geht er verloren; Wichtiges daher sichern.';

  @override
  String get vaultNameLabel => 'Name des Tresors';

  @override
  String get vaultNameRequired => 'Der Name des Tresors ist erforderlich';

  @override
  String get moveToAppStorageTile => 'In den App-Speicher verschieben';

  @override
  String get moveToAppStorageSubtitle =>
      'Diesen Tresor im privaten Speicher der App aufbewahren';

  @override
  String get moveOutOfAppStorageTile =>
      'Aus dem App-Speicher herausverschieben';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Diesen Tresor an einem Ort Ihrer Wahl speichern';

  @override
  String get relocateSaveChangesFirst =>
      'Speichern oder verwerfen Sie Ihre Änderungen, bevor Sie den Tresor verschieben.';

  @override
  String get relocateToAppStorageTitle => 'In den App-Speicher verschieben?';

  @override
  String get relocateToAppStorageBody =>
      'Der Tresor wird in den privaten App-Speicher kopiert und zuerst Byte für Byte geprüft. Gespeichertes Passwort und Einstellungen ziehen mit um.';

  @override
  String get relocateFromAppStorageTitle =>
      'Aus dem App-Speicher herausverschieben?';

  @override
  String get relocateFromAppStorageBody =>
      'Der Speicherort für den Tresor wird gewählt. Er wird dorthin kopiert und zuerst Byte für Byte geprüft. Gespeichertes Passwort und Einstellungen ziehen mit um.';

  @override
  String get appStorageRiskNote =>
      'Tresore im App-Speicher werden beim Deinstallieren der App, Löschen ihrer Daten oder Ausführen der Notfall-Löschung entfernt. Wichtiges sichern.';

  @override
  String get relocateDeleteOriginal =>
      'Original löschen, sobald die Kopie geprüft ist';

  @override
  String get relocatePhaseCopying => 'Tresor wird kopiert und geprüft…';

  @override
  String get relocatePhaseSwitching => 'Wechsel zum neuen Speicherort…';

  @override
  String get relocatePhaseFinishing => 'Wird abgeschlossen…';

  @override
  String get relocatedToAppStorage => 'Tresor in den App-Speicher verschoben.';

  @override
  String get relocatedFromAppStorage =>
      'Tresor aus dem App-Speicher herausverschoben.';

  @override
  String get relocateNoteBiometricsDropped =>
      'Die biometrische Entsperrung konnte nicht übernommen werden. Mit dem Passwort entsperren und Biometrie neu einrichten.';

  @override
  String get relocateNoteAutomationReset =>
      'Der Automatisierungszugriff für diesen Tresor wurde zurückgesetzt. In dessen Automatisierungseinstellungen erneut aktivieren.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'Das Original konnte nicht gelöscht werden und liegt weiterhin am alten Speicherort. Sie können es selbst löschen.';

  @override
  String get relocateErrorUnlocked =>
      'Sperren Sie den Tresor, bevor Sie ihn verschieben.';

  @override
  String get relocateErrorUnsupported =>
      'Diese Art von Tresor kann nicht verschoben werden.';

  @override
  String get relocateErrorSplit =>
      'Geteilte Container können nicht verschoben werden. Fügen Sie zuerst die Teile zusammen.';

  @override
  String get relocateErrorNotVaultFolder =>
      'Dieser Ordner enthält keine Konfigurationsdatei eines Tresors.';

  @override
  String get relocateErrorVerifyFailed =>
      'Die Kopie stimmte nicht mit dem Original überein und wurde verworfen. Es wurde nichts geändert.';

  @override
  String get relocateErrorSwitchFailed =>
      'Die Kopie wurde erstellt, aber die App konnte nicht darauf umschalten und hat sie entfernt. Es wurde nichts geändert.';

  @override
  String relocateErrorGeneric(String details) {
    return 'Der Tresor konnte nicht verschoben werden. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'Diesen Tresor löschen?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '„$name“ liegt in der App, daher wird er beim Entfernen endgültig gelöscht. Es gibt keine weitere Kopie, außer einer eigenen Sicherung.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Stattdessen herausverschieben';

  @override
  String get deleteAppStorageVaultFailed =>
      'Der Tresor konnte nicht gelöscht werden.';

  @override
  String get dateModeToModified => 'Änderungsdatum aus Aufnahmedatum';

  @override
  String get dateToModifiedNote =>
      'Setzt das Änderungsdatum jeder Datei auf ihr Aufnahmedatum. Dateien ohne Aufnahmedatum werden übersprungen. Die Dateien selbst bleiben unverändert.';

  @override
  String get dashboardColumnFree => 'Freier Speicher';

  @override
  String get dashboardColumnUsage => 'Belegt';

  @override
  String get newTabBehaviorLabel => 'Beim Öffnen eines neuen Tabs';

  @override
  String get newTabBehaviorDuplicate => 'Aktuellen Tab duplizieren';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Öffnet eine Kopie des vorderen Tabs am selben Ort.';

  @override
  String get newTabBehaviorPrompt => 'Nachfragen, wo geöffnet wird';

  @override
  String get newTabBehaviorPromptDesc =>
      'Zeigt eine Liste der verfügbaren Orte zur Auswahl.';

  @override
  String get newTabBehaviorSpecificStorage => 'Bestimmten Ort öffnen';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Öffnet immer den unten gewählten Ort. Lässt er sich nicht öffnen, wird stattdessen nachgefragt.';

  @override
  String get newTabStorageLabel => 'Ort für neue Tabs';

  @override
  String get newTabStorageUnavailable => 'Ort nicht verfügbar';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Schreibgeschützt geöffnet, da Android für diese Datei nur Lesezugriff gewährt hat.';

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
      'Einige Laufwerke werden angezeigt, lassen sich aber nicht öffnen. Direktes Lesen eines Datenträgers erfordert unter Linux Root oder die Gruppe „disk“, unter Windows Administratorrechte.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent % abgeschlossen';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb $items von $source nach $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb $items von $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb $items nach $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Geschwindigkeit: $speed/s';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Verbleibende Zeit: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Verbleibende Elemente: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Verbleibende Elemente: $count';
  }

  @override
  String get drawerArrangeTitle => 'Seitenmenü anordnen';

  @override
  String get drawerArrangeRestore => 'Standardreihenfolge wiederherstellen';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Reihenfolge von Tresoren, Lesezeichen, Speicher und Kategorien festlegen';

  @override
  String get backgroundRecordingVideoLabel => 'Videoaufnahme läuft';

  @override
  String get backgroundRecordingAudioLabel => 'Audioaufnahme läuft';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Im Hintergrund weiter aufnehmen';

  @override
  String get backgroundRecordingReturnLabel => 'Zurück zum Recorder';

  @override
  String get backgroundRecordingBusyMessage =>
      'Es läuft bereits eine Aufnahme. Sie muss beendet werden, bevor eine neue gestartet werden kann.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'Startseite anpassen';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Bereiche der Startseite ein-, ausblenden und neu anordnen';

  @override
  String get homeArrangeRestore => 'Standard wiederherstellen';

  @override
  String get homeAllSectionsHiddenTitle =>
      'Auf der Startseite wird nichts angezeigt';

  @override
  String get homeAllSectionsHiddenMessage =>
      'Alle Bereiche sind ausgeblendet. Startseite hier anpassen oder im Seitenmenü lange auf „Startseite“ drücken.';

  @override
  String get homeBookmarksEmptyMessage => 'Noch keine Lesezeichen';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'Das PDF konnte in der sicheren Sandbox nicht geladen werden. Das Dokument kann nicht angezeigt werden.';

  @override
  String get pdfViewerRendererCrashed =>
      'Der PDF-Renderer wurde beim Verarbeiten dieses Dokuments unerwartet beendet. Das Dokument wurde geschlossen, um Ihren Tresor zu schützen.';

  @override
  String get quickCaptureSaveTargetTitle => 'Wo soll das gespeichert werden?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Tresor';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Einen Tresor entsperren und darin speichern.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'App-Speicher';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'Kein Entsperren nötig. Bleibt in der App verschlüsselt, bis Sie es in einen Tresor verschieben.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Gerätenordner';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Wird als normale, unverschlüsselte Datei in $folder gespeichert. Andere Apps und jeder, der das Telefon in der Hand hat, können sie sehen.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'Der gewählte Ordner kann nicht mehr verwendet werden. Wählen Sie ihn in den Einstellungen für Schnellaufnahme erneut aus.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Im App-Speicher gespeichert. Verschieben Sie es in einen Tresor, wenn Sie Zeit haben.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Gespeichert in $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection =>
      'Speichern ohne Entsperren';

  @override
  String get quickCaptureInboxToggleTitle => 'App-Speicher anbieten';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Aufnahmen in der App verschlüsselt aufbewahren, bis Sie Zeit haben, sie in einen Tresor zu verschieben.';

  @override
  String get quickCaptureDeviceToggleTitle => 'Gerätenordner anbieten';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Speichert unverschlüsselte Dateien, die andere Apps sehen können. Nur für Aufnahmen, die Sie ungeschützt lassen können.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'Kein Ordner gewählt';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'Nicht verfügbar. Wählen Sie den Ordner erneut aus.';

  @override
  String get quickCaptureInboxEntryTitle => 'Wartende Aufnahmen';

  @override
  String get quickCaptureInboxEntryEmpty => 'Nichts wartet';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'Warten auf Verschieben in einen Tresor: $count';
  }

  @override
  String get captureInboxIntro =>
      'Diese wurden gespeichert, ohne einen Tresor zu entsperren. Sie bleiben in der App verschlüsselt, bis Sie sie in einen Tresor verschieben.';

  @override
  String get captureInboxEmpty => 'Es warten keine Aufnahmen.';

  @override
  String get captureInboxMoveAll => 'Alle in einen Tresor verschieben';

  @override
  String get captureInboxMoveOne => 'In einen Tresor verschieben';

  @override
  String get captureInboxPhoto => 'Foto';

  @override
  String get captureInboxUnreadableTitle => 'Kann nicht geöffnet werden';

  @override
  String get captureInboxUnreadableHint =>
      'Der Schlüssel ist nicht mehr vorhanden, daher kann sie nur gelöscht werden.';

  @override
  String get captureInboxDeleteTitle => 'Diese Aufnahme löschen?';

  @override
  String get captureInboxDeleteBody =>
      'Sie wird endgültig gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Verschoben nach $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'Nicht alle Aufnahmen konnten verschoben werden. Die übrigen sind noch hier.';

  @override
  String get animatedThumbnailsLabel => 'Animierte Miniaturansichten';

  @override
  String get animatedThumbnailsOffOption => 'Aus';

  @override
  String get animatedThumbnailsGifsOption => 'GIFs';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIFs und Videos';

  @override
  String get quickCaptureDefaultTargetTitle => 'Beim Speichern';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Jedes Mal fragen';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Wie beim letzten Mal';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Halten Sie die ✓-Taste gedrückt, um nur für eine Aufnahme einen anderen Ort zu wählen.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Nach jeder Aufnahme sofort im App-Speicher sichern';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'Ohne Vorschau und ohne Rückfragen: Jedes Foto und jedes fertige Video wird sofort verschlüsselt im App-Speicher abgelegt, sodass Sie weiter aufnehmen können. Erfordert den App-Speicher.';

  @override
  String get quickCaptureStashSavedToast => 'Im App-Speicher gespeichert';

  @override
  String get actionVerifyHash => 'Hash überprüfen';

  @override
  String get actionAnalyzeDirectory => 'Ordner analysieren';

  @override
  String get fileOpDiskFullKept =>
      'Datenträger voll — die bereits kopierten Dateien wurden behalten. Geben Sie Speicherplatz frei und setzen Sie die Übertragung dann fort.';

  @override
  String get fileOpDestinationFailing =>
      'Das Ziel lehnt Schreibvorgänge wiederholt ab, daher wurde die Übertragung gestoppt. Bereits kopierte Dateien wurden behalten.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — nicht abgeschlossen';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '$done von $total Dateien fertig';
  }

  @override
  String get transferStopLock => 'Pausiert, als der Tresor gesperrt wurde';

  @override
  String get transferStopProcessEnded =>
      'Unterbrochen, als die App geschlossen wurde';

  @override
  String get transferResumeButton => 'Fortsetzen';

  @override
  String get transferRetryFailedButton => 'Fehlgeschlagene Dateien wiederholen';

  @override
  String transferUnlockToResume(String name) {
    return '$name zum Fortsetzen entsperren';
  }

  @override
  String transferNamesHidden(String name) {
    return 'Dateinamen sind ausgeblendet, bis $name entsperrt ist';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done fertig · $failed fehlgeschlagen · $pending ausstehend';
  }

  @override
  String get transferFileDone => 'Fertig';

  @override
  String get transferFileFailed => 'Fehlgeschlagen';

  @override
  String get transferFilePending => 'Ausstehend';

  @override
  String get transferFileRunning => 'Wird kopiert';

  @override
  String get transferReasonSourceMissing => 'Original nicht gefunden';

  @override
  String get transferReasonUnreadableSource =>
      'Original konnte nicht gelesen werden';

  @override
  String get transferReasonCopyFailed => 'Konnte nicht kopiert werden';

  @override
  String get transferReasonDestinationWrite =>
      'Schreiben am Zielort fehlgeschlagen';

  @override
  String get transferReasonDiskFull => 'Nicht genügend Speicherplatz';

  @override
  String get transferReasonParentFolder =>
      'Der zugehörige Ordner konnte nicht erstellt werden';

  @override
  String get transferReasonUnexpected => 'Unerwarteter Fehler';

  @override
  String get transferReasonMoveFailed => 'Konnte nicht verschoben werden';

  @override
  String get transferOriginalNotRemoved =>
      'Kopiert, aber das Original konnte nicht entfernt werden';

  @override
  String get transferOriginalsKept =>
      'Originale werden behalten, bis jede Datei kopiert wurde';

  @override
  String get transferFileIncomplete =>
      'Unvollständige Datei am Zielort, wird beim Fortsetzen ersetzt';

  @override
  String get transferDiscardTitle => 'Diese Übertragung verwerfen?';

  @override
  String get transferDiscardBody =>
      'Bereits kopierte Dateien bleiben dort, wo sie sind. Es wird nichts weiter kopiert oder entfernt.';

  @override
  String get transferDiscardIncompleteBody =>
      'Bereits kopierte Dateien bleiben dort, wo sie sind. Einige Dateien am Zielort sind unvollständig und werden nicht bereinigt, sobald Sie diese Übertragung verwerfen. Es wird nichts weiter kopiert oder entfernt.';

  @override
  String get transferDiscardConfirm => 'Verwerfen';

  @override
  String get transferReasonSourceChanged => 'Original geändert';

  @override
  String get transferReasonAccessDenied => 'Speicherzugriff erforderlich';

  @override
  String transferStorageUnavailable(String name) {
    return '$name ist nicht verfügbar';
  }

  @override
  String get localTransferRecordsTitle =>
      'Lokale Kopien nach Neustart fortsetzen';

  @override
  String get localTransferRecordsSubtitle =>
      'Unfertige Kopien zwischen Gerätordnern verschlüsselt merken';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'Stufe 2 schreddert auch Tresore im App-Speicher';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Aus: Die Tresordateien bleiben auf dem Gerät, die App vergisst sie nur. An: Sie werden ebenfalls mit Nullen überschrieben und gelöscht. Stufe 3 schreddert sie immer.';

  @override
  String get mountAppStorageVaultTitle =>
      'Tresor aus dem App-Speicher hinzufügen';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Einen Tresor im App-Speicher über sein Passwort finden';

  @override
  String get appStorageRecoverTitle => 'Tresor im App-Speicher';

  @override
  String get appStorageRecoverBody =>
      'Passwort eingeben. Jeder Tresor im App-Speicher, den es öffnet, wird wieder zur Liste hinzugefügt. Öffnet sich keiner, passiert nichts und es wird nichts angezeigt.';

  @override
  String get appStorageRecoverAction => 'Tresor suchen und hinzufügen';

  @override
  String get appStorageRecoverSearching => 'App-Speicher wird durchsucht …';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'Dieses Löschen verwerfen?';

  @override
  String get transferDiscardDeleteBody =>
      'Bereits gelöschte Elemente bleiben gelöscht. Es wird nichts weiter gelöscht.';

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
  String get transferPickFolderAgain => 'Ordner erneut wählen';

  @override
  String transferFolderAccessLost(String name) {
    return 'Der Zugriff auf $name ging verloren. Wähle den Ordner erneut, um fortzufahren.';
  }

  @override
  String get transferFolderNotSame =>
      'Das ist nicht der Ordner, in den die Dateien kopiert wurden.';

  @override
  String get autoSyncIncludeLabel => 'Nur passende Elemente synchronisieren';

  @override
  String get autoSyncIncludeHelper =>
      'Leer lassen, um alles zu synchronisieren. Ein Muster pro Zeile: *.pdf wählt solche Dateien überall aus; Photos wählt alles in Ordnern mit diesem Namen; Projects/2024 wählt diesen Pfad ab dem Synchronisierungsstamm. Die Überspringen-Liste unten hat weiterhin Vorrang.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Tresordateien nach dem Export löschen';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Nur Tresor → Ordner. Eine Tresordatei wird gelöscht, sobald die Kopie im Ordner festgeschrieben ist und ihr SHA-256 übereinstimmt. Die Kopie im Ordner ist nicht verschlüsselt.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'Dateien aus dem Tresor entfernen?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'Bei aktivierter Option wird jede Datei, die diese Regel aus dem Tresor kopiert, aus dem Tresor gelöscht, sobald die Kopie im Ordner per SHA-256 geprüft wurde. Die Kopie im Ordner ist dann die einzige verbliebene, und VaultExplorer verschlüsselt sie nicht. Nur fortfahren, wenn die Tresorkopien entfernt werden sollen.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'Wird nicht verwendet, solange Quelldateien nach dem Kopieren gelöscht werden.';

  @override
  String get transferImportPickAgain =>
      'Wähle die Dateien erneut, um den Rest zu importieren.';

  @override
  String get transferReasonInvalidName => 'Name hier nicht erlaubt';

  @override
  String get transferArchiveRestart =>
      'Beginnt von vorn. Ein unvollständiges Archiv kann zurückbleiben.';

  @override
  String get transferExtractRestart =>
      'Beginnt von vorn. Einige Dateien sind möglicherweise schon entpackt.';

  @override
  String get transferArchiveRemovePartial => 'Unvollständiges Archiv entfernen';

  @override
  String get transferArchiveRemoveConfirm =>
      'Dieses Archiv löschen? Es wurde beim Stoppen der App geschrieben und ist möglicherweise unvollständig.';

  @override
  String get dropImportCannotDropHere =>
      'Dateien können hier nicht abgelegt werden.';

  @override
  String get sectionMessages => 'Meldungen';

  @override
  String get toastModeLabel => 'Pop-up-Meldungen';

  @override
  String get toastModeAll => 'Alle';

  @override
  String get toastModeAllDesc => 'Bestätigungen, Warnungen und Fehler';

  @override
  String get toastModeProblems => 'Nur Probleme';

  @override
  String get toastModeProblemsDesc => 'Warnungen und Fehler';

  @override
  String get toastModeOffDesc => 'Nichts, auch keine Fehler';

  @override
  String get mountLocationTitle => 'Einhängepunkt';

  @override
  String get mountLocationAutomatic => 'Automatisch';

  @override
  String get mountLocationAutomaticWindows =>
      'Ein freier Laufwerksbuchstabe, von Z: abwärts';

  @override
  String get mountLocationAutomaticLinux =>
      'Ein Ordner im Datenverzeichnis der App';

  @override
  String get mountLocationDriveLetter => 'Laufwerksbuchstabe';

  @override
  String get mountLocationDriveLetterHint =>
      'Der erste Tresor erhält diesen Buchstaben, die weiteren die freien Buchstaben danach';

  @override
  String get mountLocationFolder => 'Ordner';

  @override
  String get mountLocationFolderHint =>
      'Jeder Tresor wird als eigener Unterordner des gewählten Ordners eingehängt';

  @override
  String get mountFolderTitle => 'Einhängeordner';

  @override
  String get desktopExposeVaultWindowsTitle =>
      'Als Laufwerk oder Ordner bereitstellen';

  @override
  String get desktopExposeVaultLinuxTitle => 'Als Ordner bereitstellen';

  @override
  String get desktopExposeVaultSubtitle =>
      'Entschlüsselte Dateien im Dateimanager des Systems verfügbar machen, solange entsperrt';

  @override
  String get desktopDefaultExposeTitle =>
      'Tresore beim Entsperren bereitstellen';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Tresore automatisch als Laufwerk oder Ordner einhängen, sofern nicht pro Tresor überschrieben';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Tresore automatisch als Ordner einhängen, sofern nicht pro Tresor überschrieben';

  @override
  String get mountLocationUseGlobalDefault => 'Globalen Standard verwenden';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'Folgt den Einstellungen ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => 'Automatisch (ab Z: abwärts)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Standard-App-Ordner';

  @override
  String get mountLocationChooseFolder => 'Ordner wählen…';

  @override
  String get desktopMountActiveAtLabel => 'Eingehängt unter';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'System-Einhängung nicht verfügbar: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'Im Dateimanager bereitstellen';

  @override
  String get desktopExposedFolderSettingsMenu => 'Einhänge-Einstellungen';

  @override
  String get mirrorCacheSettingsTitle => 'Speicher-Cache';

  @override
  String get mirrorCacheSettingsSubtitle => 'Temporäre Kopien externer Dateien';

  @override
  String get mirrorCacheExplain =>
      'Dateien aus Cloud- und anderen externen Ordnern werden während der Nutzung hier kopiert. SD-Karten und USB-Laufwerke werden direkt gelesen.';

  @override
  String get mirrorCacheInUseTitle => 'In Verwendung';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used von $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Cache leeren';

  @override
  String get mirrorCacheClearSubtitle =>
      'Dateien werden bei Bedarf neu geladen';

  @override
  String mirrorCacheClearedMessage(String size) {
    return '$size freigegeben';
  }

  @override
  String get mirrorCacheClearFailedMessage =>
      'Cache konnte nicht geleert werden';

  @override
  String get mirrorCacheLimitSection => 'Größenlimit';

  @override
  String get mirrorCacheLimitAuto => 'Automatisch';

  @override
  String get mirrorCacheLimitAutoSubtitle =>
      'Passt sich dem freien Speicher an';

  @override
  String get mirrorCacheLoadFailed => 'Cache-Info nicht verfügbar';

  @override
  String get trayMenuNewWindow => 'Neues Fenster';

  @override
  String get sectionMusicPlayer => 'Musikplayer';

  @override
  String get useWaveformTimelineTitle => 'Wellenform-Zeitleiste';

  @override
  String get useAmbientBackgroundTitle => 'Ambient-Hintergrund';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Färbt den Hintergrund der Musikplayer mit Farben aus dem Cover.';

  @override
  String get exposureLockConflictTitle =>
      'Sperrt, bevor andere Apps zugreifen können';

  @override
  String get exposureLockConflictMessage =>
      'Ein Tresor mit „Sofort“ wird gesperrt, sobald du diese App verlässt, und andere Apps erreichen einen freigegebenen Tresor nur, solange diese App im Hintergrund läuft. „Nur Bildschirmsperre“ hält ihn verfügbar, bis sich der Bildschirm ausschaltet.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      '„Nur Bildschirmsperre“ verwenden';

  @override
  String get exposureLockConflictKeepImmediately => '„Sofort“ beibehalten';

  @override
  String get exposureLockConflictHint =>
      'Mit „Sofort“ wird dieser Tresor gesperrt, sobald du die App verlässt – andere Apps können ihn dann nicht nutzen. „Nur Bildschirmsperre“ hält ihn verfügbar, bis sich der Bildschirm ausschaltet.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Sperrt, wenn du den Computer sperrst oder er in den Ruhezustand geht, und wenn du nach dem Verlassen zur App zurückkehrst';

  @override
  String get exposureLockConflictHintInherited =>
      'Dieser Tresor folgt der app-weiten Einstellung „Sofort“ und wird daher gesperrt, sobald du die App verlässt – andere Apps können ihn dann nicht nutzen. „Nur Bildschirmsperre“ hält ihn verfügbar, bis sich der Bildschirm ausschaltet.';

  @override
  String get sectionReset => 'Zurücksetzen';

  @override
  String get eraseAppDataTitle => 'Alle App-Daten löschen';

  @override
  String get eraseAppDataSubtitle =>
      'Einstellungen, gespeicherte Passwörter und die Tresorliste von diesem Computer löschen. Tresordateien bleiben erhalten.';

  @override
  String get eraseAppDataConfirmBody =>
      'Einstellungen, App-Sperre, gespeicherte Passwörter und die Tresorliste dieses Benutzerkontos werden gelöscht. Tresordateien werden nicht gelöscht. Schließe zuerst jede andere laufende Kopie von VaultExplorer. Danach wird die App geschlossen. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get eraseAppDataConfirmAction => 'Löschen und schließen';

  @override
  String get eraseAppDataLockFirst =>
      'Sperre alle Tresore, bevor du die App-Daten löschst.';

  @override
  String eraseAppDataFailed(String items) {
    return 'Einige Daten konnten nicht gelöscht werden. Schließe VaultExplorer und entferne sie von Hand:\n$items';
  }

  @override
  String get defaultFolderSetTitle => 'Als Standard-Zielordner festlegen';

  @override
  String get defaultFolderSetSubtitle =>
      'Dieser Ordner wird beim nächsten Mal automatisch ausgewählt. Für einen einzelnen Vorgang kannst du trotzdem einen anderen wählen.';

  @override
  String get defaultFolderBadge => 'Standard';

  @override
  String get chooseDifferentFolderButton => 'Anderen Ordner auswählen';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Standardordner verwenden: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Standard entfernen';

  @override
  String get defaultFolderUnavailableMessage =>
      'Der Standardordner ist nicht mehr verfügbar. Wähle erneut einen Ordner aus.';

  @override
  String get defaultFolderSheetTitle => 'Zielordner';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Speichern in $folder';
  }

  @override
  String get qrImportDialogTitle => 'QR-Code importieren';

  @override
  String get qrImportDialogHint =>
      'Wähle ein Bild des QR-Codes oder füge einen Screenshot mit Strg+V ein.';

  @override
  String get qrImportChoosePicture => 'Bild auswählen …';

  @override
  String get qrImportPasteFromClipboard => 'Aus der Zwischenablage einfügen';

  @override
  String get qrImportReading => 'Bild wird gelesen …';

  @override
  String get qrImportNoCodeFound =>
      'In diesem Bild wurde kein QR-Code gefunden. Versuche ein schärferes oder größeres Bild.';

  @override
  String get qrImportUnsupportedPicture =>
      'Dieser Bildtyp kann nicht gelesen werden. Verwende PNG, JPEG oder WebP.';

  @override
  String get qrImportClipboardEmpty => 'Die Zwischenablage enthält kein Bild.';

  @override
  String get qrImportFailed => 'Dieses Bild konnte nicht gelesen werden.';

  @override
  String get qrImportPictureTypes => 'Bilder';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'Aus einem Bild oder der Zwischenablage: ein einzelner Code oder ein Google-Authenticator-Übertragungs-QR-Code';

  @override
  String get maskHideAfterTitle => 'Tresor nach Verlassen ausblenden';

  @override
  String get maskHideAfterConfirmTitle =>
      'Tresor nach Verlassen geöffnet lassen?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Jeder, der dein entsperrtes Telefon benutzt, kann den Tresor in dieser Zeit öffnen. Das Ausschalten des Bildschirms oder langes Drücken auf den Titel blendet ihn aus.';

  @override
  String get maskHideAfterConfirmButton => 'Offen lassen';

  @override
  String get maskHideAfterLockConflictTitle => 'Tresore sperren beim Verlassen';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'Ihre Tabs werden geschlossen, sobald du die App verlässt, sodass nur der lokale Speicher sichtbar bleibt. Tresore stattdessen nach $time sperren?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Nach $time sperren';
  }

  @override
  String get credentialsSectionHeader => 'Autofill & Passkeys';

  @override
  String get credentialsAutofillTitle => 'Autofill';

  @override
  String get credentialsPasskeysTitle => 'Passkeys';

  @override
  String get credentialsPasskeysSubtitle =>
      'In Android-Einstellungen festlegen';

  @override
  String get credentialsKeyboardTitle => 'Private Tastatur';

  @override
  String get credentialsStatusOn => 'An';

  @override
  String get credentialsStatusOff => 'Aus';

  @override
  String get credentialsVerifyTitle => 'Vor dem Ausfüllen prüfen';

  @override
  String get credentialsKeyboardLettersTitle =>
      'Buchstaben auf der privaten Tastatur';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Fügt eine ABC-Taste zum Selbsttippen hinzu';

  @override
  String get credentialsOpenFailed => 'Einstellungen nicht erreichbar';

  @override
  String get fieldPasskey => 'Passkey';

  @override
  String get credentialsAutoLockHint =>
      'Auto-Sperre „Sofort“ schließt Tresore, bevor sie ausfüllen können.';

  @override
  String get authenticatorTabCodes => 'Codes';

  @override
  String get authenticatorTabItems => 'Alle Einträge';

  @override
  String get itemsFilterAll => 'Alle';

  @override
  String get itemsAllVaults => 'Alle Tresore';

  @override
  String get itemsSortRecentlyModified => 'Zuletzt geändert';

  @override
  String get itemsEmptyStateTitle => 'Noch keine Einträge';

  @override
  String get itemsEmptyStateMessage =>
      'Anmeldedaten, Notizen, Karten und andere sichere Einträge aus geöffneten Tresoren erscheinen hier.';

  @override
  String get secureItemsTitle => 'Sichere Einträge';

  @override
  String get customFieldsSectionLabel => 'Eigene Felder';

  @override
  String get addCustomField => 'Eigenes Feld hinzufügen';

  @override
  String get customFieldNameLabel => 'Feldname';

  @override
  String get customFieldValueLabel => 'Wert';

  @override
  String get customFieldHideValue => 'Wert verbergen';

  @override
  String get customFieldNameRequired => 'Gib jedem eigenen Feld einen Namen.';

  @override
  String customFieldNameInUse(String name) {
    return 'Es gibt bereits ein Feld namens „$name“.';
  }

  @override
  String get qrResultAuthenticatorCode => 'Authenticator-Code';

  @override
  String get qrResultAuthenticatorExport => 'Authenticator-Export';

  @override
  String get qrResultAgeFile => 'Age-Datei';

  @override
  String get qrResultLink => 'Link';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'WLAN';

  @override
  String get qrResultContact => 'Kontaktkarte';

  @override
  String get qrResultText => 'Text';

  @override
  String get qrActionCopyPassword => 'Passwort kopieren';

  @override
  String get qrActionSaveFile => 'Als Datei speichern';

  @override
  String get qrNeedsVault => 'Zuerst einen Tresor entsperren';

  @override
  String get qrOpenFailed => 'Keine App kann das öffnen';

  @override
  String get qrSaveFailed => 'Speichern fehlgeschlagen';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Gefundene Konten: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'In „$vault“ importieren?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name gespeichert';
  }

  @override
  String get decryptPromptTitle => 'Verschlüsselte Datei';

  @override
  String get decryptPromptViewOnly => 'Nur ansehen';

  @override
  String get decryptPromptViewOnlyHint =>
      'Wird im Arbeitsspeicher entschlüsselt. Es wird keine Datei erstellt.';

  @override
  String get decryptPromptDecryptHere => 'Hier entschlüsseln';

  @override
  String get decryptPromptDeleteEncrypted =>
      'Verschlüsselte Datei danach löschen';

  @override
  String get decryptPromptTooLarge =>
      'Zu groß zum Ansehen ohne Speichern. „Hier entschlüsseln“ verwenden.';

  @override
  String get decryptPromptFailed => 'Datei konnte nicht entschlüsselt werden';

  @override
  String get decryptPromptDone => 'Datei entschlüsselt';

  @override
  String get otpQrWarning => 'Wer ihn scannt, kann deine Codes erzeugen.';

  @override
  String get otpQrShow => 'Anzeigen';

  @override
  String get otpQrFailed => 'QR-Code konnte nicht erstellt werden';

  @override
  String get additionalWebsiteLabel => 'Weitere Website';

  @override
  String get addWebsiteButton => 'Website hinzufügen';

  @override
  String get passkeysSectionLabel => 'Passkeys';

  @override
  String get passkeyRemovalHint =>
      'Entfernte Passkeys werden beim Speichern gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get attachmentsSectionLabel => 'Anhänge';

  @override
  String get attachFileButton => 'Datei anhängen';

  @override
  String attachmentsTooLarge(int limit) {
    return 'Ein Eintrag kann bis zu $limit MB an Dateien enthalten.';
  }

  @override
  String attachmentReadFailed(String name) {
    return '$name konnte nicht gelesen werden.';
  }

  @override
  String get attachmentSaveCopy => 'Kopie speichern';

  @override
  String attachmentSaved(String name) {
    return '$name gespeichert';
  }

  @override
  String get attachmentSaveFailed =>
      'Die Datei konnte nicht gespeichert werden.';

  @override
  String get attachmentCopyTitle => 'Unverschlüsselte Kopie speichern?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name wird außerhalb des Tresors gespeichert und ist dort nicht verschlüsselt. Eine gleichnamige Datei in diesem Ordner wird ersetzt.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count angehängte Dateien sind nicht enthalten: Nur KeePass-Exporte (.kdbx) können Dateien aufnehmen.',
      one:
          '1 angehängte Datei ist nicht enthalten: Nur KeePass-Exporte (.kdbx) können Dateien aufnehmen.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Passkeys, mit denen sich die Ziel-App nicht anmelden kann (nicht unterstützter Schlüsseltyp): $count. Behalte sie auch in deinem Tresor.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Optional. Leer lassen, um unverschlüsselt zu exportieren.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Ausgelassene Codes, die diese App nicht übernehmen kann: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'QR-Codes anzeigen';

  @override
  String get passwordInterchangeQrInstructions =>
      'Wähle in Google Authenticator „Konten übertragen“ und dann „Konten importieren“ und scanne jeden Code.';

  @override
  String get passwordInterchangeQrFailed =>
      'Dieser QR-Code konnte nicht erzeugt werden.';

  @override
  String get textEditorEditSource => 'Quelltext bearbeiten';

  @override
  String get keyboardShortcutsTitle => 'Tastenkombinationen';

  @override
  String get keyboardShortcutsSubtitle =>
      'Tastenkombinationen anzeigen und neu belegen';

  @override
  String get keyboardShortcutsSearchHint => 'Kürzel oder Tasten suchen';

  @override
  String get keyboardShortcutsFilterAll => 'Alle';

  @override
  String get keyboardShortcutsResetAll => 'Alle zurücksetzen';

  @override
  String get keyboardShortcutsResetAllTitle =>
      'Alle Tastenkombinationen zurücksetzen?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'Dadurch werden alle Tastenkombinationen auf ihre Standardbelegung zurückgesetzt.';

  @override
  String get keyboardShortcutsResetOneTooltip => 'Auf Standard zurücksetzen';

  @override
  String get keyboardShortcutsModifiedLabel => 'Geändert';

  @override
  String get keyboardShortcutsUnboundLabel => 'Nicht belegt';

  @override
  String get keyboardShortcutsFixedLabel => 'Fest';

  @override
  String get keyboardShortcutsNoResults =>
      'Keine passenden Tastenkombinationen';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Tastaturkonflikte erkannt. Belegen Sie die hervorgehobenen Tasten neu oder löschen Sie sie.',
      one:
          '1 Tastaturkonflikt erkannt. Belegen Sie die hervorgehobene Taste neu oder löschen Sie sie.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'Konflikt mit $other';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'Tastenkombination drücken';

  @override
  String get keyboardShortcutsRebindHint =>
      'Esc zum Abbrechen drücken oder eine Schaltfläche unten zum Löschen oder Zurücksetzen verwenden.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Aktuell: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'Standard: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Löschen';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Esc verwenden';

  @override
  String get keyboardShortcutsReplaceButton => 'Ersetzen';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys wird bereits von „$action“ ($group) verwendet. Durch Ersetzen wird die Belegung dort entfernt.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys wird bereits von $others verwendet. Durch Ersetzen wird die Belegung dort entfernt.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'App & Tabs';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'Dateimanager';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Medienviewer';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Texteditor';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'PDF-Viewer';

  @override
  String get keyboardShortcutsGroupComicReader => 'Comic- & Buchleser';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Bildeditor';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Authenticator';

  @override
  String get shortcutAppOpenSettings => 'Einstellungen öffnen';

  @override
  String get shortcutAppShowShortcuts => 'Tastenkombinationen anzeigen';

  @override
  String get shortcutAppNewWindow => 'Neues Fenster';

  @override
  String get shortcutTabNew => 'Neuer Tab';

  @override
  String get shortcutTabClose => 'Tab schließen';

  @override
  String get shortcutTabNext => 'Nächster Tab';

  @override
  String get shortcutTabPrevious => 'Vorheriger Tab';

  @override
  String get shortcutTabJump => 'Zu Tab 1–8 / letztem Tab springen';

  @override
  String get shortcutBrowserBack => 'Zurück';

  @override
  String get shortcutBrowserForward => 'Vorwärts';

  @override
  String get shortcutBrowserUp => 'Einen Ordner nach oben';

  @override
  String get shortcutBrowserEditPath => 'Pfad bearbeiten';

  @override
  String get shortcutBrowserSearch => 'Im Ordner suchen';

  @override
  String get shortcutBrowserRefresh => 'Aktualisieren';

  @override
  String get shortcutBrowserNewFolder => 'Neuer Ordner';

  @override
  String get shortcutBrowserSelectAll => 'Alles auswählen';

  @override
  String get shortcutBrowserCopy => 'Kopieren';

  @override
  String get shortcutBrowserCut => 'Ausschneiden';

  @override
  String get shortcutBrowserPaste => 'Einfügen';

  @override
  String get shortcutBrowserRename => 'Umbenennen';

  @override
  String get shortcutBrowserDelete => 'Löschen';

  @override
  String get shortcutBrowserOpen => 'Ausgewähltes Element öffnen';

  @override
  String get shortcutBrowserClearSelection => 'Auswahl aufheben';

  @override
  String get shortcutBrowserJumpFirst => 'Zum ersten Element springen';

  @override
  String get shortcutBrowserJumpLast => 'Zum letzten Element springen';

  @override
  String get shortcutBrowserArrows =>
      'Auswahl verschieben (Umschalt halten zum Erweitern)';

  @override
  String get shortcutBrowserTypeAhead => 'Per Name zum Element springen';

  @override
  String get shortcutBrowserTypeAheadKey => 'Buchstaben tippen';

  @override
  String get shortcutMediaPlayPause => 'Wiedergabe / Pause';

  @override
  String get shortcutMediaSeekBack => '5 s zurück / vorheriges Bild';

  @override
  String get shortcutMediaSeekForward => '5 s vor / nächstes Bild';

  @override
  String get shortcutMediaSeekHint =>
      'Umschalt halten für 30-s-Sprünge in Videos';

  @override
  String get shortcutMediaSeekBack10 => '10 s zurück';

  @override
  String get shortcutMediaSeekForward10 => '10 s vor';

  @override
  String get shortcutMediaVolumeUp => 'Lauter';

  @override
  String get shortcutMediaVolumeDown => 'Leiser';

  @override
  String get shortcutMediaMute => 'Stumm / Ton an';

  @override
  String get shortcutMediaSpeedDown => 'Langsamere Wiedergabe';

  @override
  String get shortcutMediaSpeedUp => 'Schnellere Wiedergabe';

  @override
  String get shortcutMediaJumpStart => 'Zum Anfang springen';

  @override
  String get shortcutMediaJumpEnd => 'Zum Ende springen';

  @override
  String get shortcutMediaSubtitles => 'Untertitel umschalten';

  @override
  String get shortcutMediaAbLoop => 'A-B-Wiederholung';

  @override
  String get shortcutMediaNext => 'Nächste Datei';

  @override
  String get shortcutMediaPrevious => 'Vorherige Datei';

  @override
  String get shortcutMediaCopyImage => 'Bild in Zwischenablage kopieren';

  @override
  String get shortcutMediaRotate => 'Um 90° drehen';

  @override
  String get shortcutMediaFileInfo => 'Dateiinfo';

  @override
  String get shortcutMediaBookmark => 'Lesezeichen';

  @override
  String get shortcutMediaThumbnails => 'Vorschaubild-Karussell';

  @override
  String get shortcutMediaOpenWith => 'Mit App öffnen';

  @override
  String get shortcutMediaRename => 'Umbenennen';

  @override
  String get shortcutMediaDelete => 'Löschen';

  @override
  String get shortcutMediaToggleUi => 'Steuerelemente ein-/ausblenden';

  @override
  String get shortcutMediaFullscreen => 'Vollbild umschalten';

  @override
  String get shortcutMediaClose => 'Karussell / Viewer schließen';

  @override
  String get shortcutMediaJumpPercent => 'Zu 0%–90% des Videos springen';

  @override
  String get shortcutEditorSave => 'Speichern';

  @override
  String get shortcutEditorFind => 'Suchen';

  @override
  String get shortcutEditorFindNext => 'Weitersuchen (Rich Text)';

  @override
  String get shortcutEditorFindPrevious => 'Rückwärts suchen (Rich Text)';

  @override
  String get shortcutEditorGoToLine => 'Zu Zeile gehen';

  @override
  String get shortcutEditorUndo => 'Rückgängig';

  @override
  String get shortcutEditorRedo => 'Wiederholen';

  @override
  String get shortcutEditorSelectAll => 'Alles auswählen';

  @override
  String get shortcutEditorToggleComment => 'Kommentar umschalten';

  @override
  String get shortcutEditorWordWrap => 'Zeilenumbruch umschalten';

  @override
  String get shortcutEditorMoveLineUp => 'Zeile nach oben verschieben';

  @override
  String get shortcutEditorMoveLineDown => 'Zeile nach unten verschieben';

  @override
  String get shortcutEditorIndent => 'Einrücken';

  @override
  String get shortcutEditorOutdent => 'Ausrücken';

  @override
  String get shortcutEditorCloseTab => 'Tab schließen';

  @override
  String get shortcutEditorNextTab => 'Nächster Tab';

  @override
  String get shortcutEditorPreviousTab => 'Vorheriger Tab';

  @override
  String get shortcutPdfFind => 'Suchen';

  @override
  String get shortcutPdfFindNext => 'Weitersuchen';

  @override
  String get shortcutPdfFindPrevious => 'Rückwärts suchen';

  @override
  String get shortcutPdfPrint => 'Drucken';

  @override
  String get shortcutPdfZoomIn => 'Vergrößern';

  @override
  String get shortcutPdfZoomOut => 'Verkleinern';

  @override
  String get shortcutPdfFitZoom => 'An Fenster anpassen';

  @override
  String get shortcutPdfCopy => 'Auswahl kopieren';

  @override
  String get shortcutPdfSelectAll => 'Alles auswählen';

  @override
  String get shortcutPdfPageNext => 'Nächster Abschnitt';

  @override
  String get shortcutPdfPagePrevious => 'Vorheriger Abschnitt';

  @override
  String get shortcutPdfFirstPage => 'Erste Seite';

  @override
  String get shortcutPdfLastPage => 'Letzte Seite';

  @override
  String get shortcutPdfScroll => 'Vertikal scrollen';

  @override
  String get shortcutPdfPanOrTurn => 'Schwenken oder umblättern';

  @override
  String get shortcutPdfClose => 'Suche oder Viewer schließen';

  @override
  String get shortcutComicNextPage => 'Nächste Seite';

  @override
  String get shortcutComicPreviousPage => 'Vorherige Seite';

  @override
  String get shortcutComicScrollDown => 'Nach unten scrollen';

  @override
  String get shortcutComicScrollUp => 'Nach oben scrollen';

  @override
  String get shortcutComicFirstPage => 'Erste Seite';

  @override
  String get shortcutComicLastPage => 'Letzte Seite';

  @override
  String get shortcutComicTurnDirection => 'Umblättern (folgt Leserichtung)';

  @override
  String get shortcutComicClose => 'Leser schließen';

  @override
  String get shortcutImageEditorUndo => 'Rückgängig';

  @override
  String get shortcutImageEditorSave => 'Speichern';

  @override
  String get shortcutImageEditorClose => 'Werkzeug abbrechen oder schließen';

  @override
  String get shortcutAuthSearch => 'Suche fokussieren';

  @override
  String get shortcutAuthRefresh => 'Aktualisieren';

  @override
  String get rootFolderFull =>
      'Der oberste Ordner ist voll, obwohl noch Speicherplatz frei ist. Löschen Sie dort Dateien oder verschieben Sie sie in einen Unterordner und versuchen Sie es erneut.';

  @override
  String get externalReadCompatTitle => 'Kompatibilitätsmodus für externe Apps';

  @override
  String get externalReadCompatSubtitle =>
      'Behebt schwarze Bildschirme oder Wiedergabefehler in externen Apps auf Geräten, bei denen das Streaming fehlschlägt. Langsamer beim Öffnen: Entschlüsselt zuerst die gesamte Datei, benötigt freien Speicherplatz in Höhe der Dateigröße + 256 MB und schreibt eine entkoppelte temporäre Kopie in den privaten App-Speicher (wird beim Sperren des Tresors gelöscht).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'Kompatibilitätsmodus für externe Apps konnte nicht aktualisiert werden';

  @override
  String get externalReadPrepareTitle => 'Datei wird vorbereitet…';

  @override
  String get externalReadPrepareStarting => 'Wird vorbereitet…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done von $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Wird abgebrochen…';

  @override
  String get externalReadCacheTitle => 'Temporäre Kopien';

  @override
  String get externalReadCacheSubtitle =>
      'Löscht zwischengespeicherte Kopien, auch während Tresore entsperrt bleiben. Externe Apps, die gerade eine Kopie lesen, stoppen und müssen sie erneut öffnen.';

  @override
  String get externalReadCacheClearButton => 'Leeren';

  @override
  String get externalReadCacheLoadFailed => 'Belegung nicht verfügbar';

  @override
  String get textEditorDefaultEncodingLabel => 'Standardkodierung';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Wird für Dateien ohne BOM verwendet, die kein gültiges UTF-8 sind';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '$encoding wird auf dieser Plattform nicht unterstützt; UTF-8 wird verwendet';
  }

  @override
  String get textEditorEncodingSearchHint => 'Kodierungen suchen…';
}
