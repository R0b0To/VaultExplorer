// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'Show USB connection prompt';

  @override
  String get usbAttachPromptSubtitle =>
      'Show Android\'s prompt when a USB drive is connected. Mount USB Drive still works when off.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'Could not update the USB connection setting.';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get search => 'Search';

  @override
  String get goBack => 'Go back';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Go to page';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Page number (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Page';

  @override
  String get pdfViewerGoButton => 'Go';

  @override
  String get pdfViewerPrintTooltip => 'Print document';

  @override
  String get pdfViewerPrintFailed => 'Printing failed';

  @override
  String get pdfViewerLoadingDocument => 'Loading document…';

  @override
  String get pdfViewerCannotOpenTitle => 'Cannot open PDF';

  @override
  String get pdfViewerEditUnavailable =>
      'Editing isn\'t available for this document';

  @override
  String get paste => 'Paste';

  @override
  String get clear => 'Clear';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — Tap details, long press to paste';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — Clipboard details';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Source: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Vault';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more items',
      one: '+1 more item',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Advanced Parameters';

  @override
  String get encryptionAlgorithmLabel => 'Encryption Algorithm';

  @override
  String get hashAlgorithmLabel => 'Hash Algorithm';

  @override
  String get clipboardVerbCopying => 'Copying';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' from \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste => 'Open a container to paste';

  @override
  String get keyfilesOptionalLabel => 'Keyfiles (optional)';

  @override
  String get addFile => 'Add File';

  @override
  String get noKeyfilesAttached => 'No keyfiles attached';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => 'Thumbnail Size (Resolution)';

  @override
  String get jpegCompressionQualityLabel => 'JPEG Compression Quality';

  @override
  String get done => 'Done';

  @override
  String get confirm => 'Confirm';

  @override
  String get couldNotPickKeyfiles => 'Could not pick keyfiles';

  @override
  String get filesystemLabelEncryptedVault => 'this encrypted vault';

  @override
  String get filesystemLabelThisContainer => 'this container';

  @override
  String get nounFile => 'file';

  @override
  String get nounFolder => 'folder';

  @override
  String get nounFileCapitalized => 'File';

  @override
  String get nounFolderCapitalized => 'Folder';

  @override
  String get unitBytes => 'bytes';

  @override
  String get unitCharacters => 'characters';

  @override
  String get validationEmptyName => 'The name cannot be empty.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '\"$name\" is reserved and can\'t be a $noun name.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '\"$char\" at position $position isn\'t allowed on $fsLabel.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'Position $position: control character (code $code) isn\'t allowed on $fsLabel.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '\"$name\" is a reserved device name on $fsLabel (CON, PRN, AUX, NUL, COM0–9, LPT0–9), with or without an extension.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return '$noun names can\'t end with a space on $fsLabel';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return '$noun names can\'t end with a \".\" on $fsLabel';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'This name is $length $unit long; $fsLabel allows at most $maxLength $unit per $noun name.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'The full path is $length characters long; $fsLabel allows at most $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'A $noun named \"$name\" already exists here.';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'A $existingNoun named \"$name\" already exists here — it can\'t share a name with a $candidateNoun.';
  }

  @override
  String get readOnlyContainerWarning => 'This container is mounted read-only.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Protect hidden volume';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Prevent damage caused by writing to the outer volume';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count items?',
      one: 'Delete 1 item?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'These items and all folder contents will be permanently deleted.';

  @override
  String get deleteFilesWarning =>
      'These items will be permanently deleted from the volume.';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get create => 'Create';

  @override
  String get rename => 'Rename';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rename $count items',
      one: 'Rename 1 item',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'New Folder';

  @override
  String get newTextFileTitle => 'New Text File';

  @override
  String get folderNameHint => 'Folder name';

  @override
  String get filenameHint => 'filename.txt';

  @override
  String get newNameHint => 'New name';

  @override
  String get baseNameHint => 'Base name';

  @override
  String couldntCreateItem(String name) {
    return 'Couldn\'t create \"$name\" — check the container is still mounted';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'Couldn\'t rename \"$name\" — an item with that name may already exist';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Couldn\'t rename $count items: $reason',
      one: 'Couldn\'t rename 1 item: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Couldn\'t rename $count items',
      one: 'Couldn\'t rename 1 item',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Enter a valid hidden size greater than 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'Hidden volume size must be less than the outer volume size';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'Hidden volume size is too large for this container size';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'A hidden volume needs its own password or keyfile.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'Hidden volume credentials (password, PIM, keyfiles) can\'t match the outer volume\'s.';

  @override
  String get vaultItemTypePassword => 'Password';

  @override
  String get vaultItemTypePaymentCard => 'Payment Card';

  @override
  String get vaultItemTypeIdentity => 'Identity';

  @override
  String get vaultItemTypeSecureNote => 'Secure Note';

  @override
  String get vaultItemTypeBankAccount => 'Bank Account';

  @override
  String get vaultItemTypeSoftwareLicense => 'Software License';

  @override
  String get fieldUsernameEmail => 'Username / Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldWebsiteUrl => 'Website URL';

  @override
  String get fieldTotpSecret => 'TOTP Secret (2FA)';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldCardholderName => 'Cardholder Name';

  @override
  String get fieldCardNumber => 'Card Number';

  @override
  String get fieldExpiryMMYY => 'Expiry (MM/YY)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'Issuing Bank';

  @override
  String get fieldFullName => 'Full Name';

  @override
  String get fieldDateOfBirth => 'Date of Birth';

  @override
  String get fieldNationality => 'Nationality';

  @override
  String get fieldPassportNumber => 'Passport Number';

  @override
  String get fieldPassportExpiry => 'Passport Expiry';

  @override
  String get fieldNationalIdSsn => 'National ID / SSN';

  @override
  String get fieldDriversLicense => 'Driver\'s License';

  @override
  String get fieldAddress => 'Address';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldNote => 'Note';

  @override
  String get fieldBankName => 'Bank Name';

  @override
  String get fieldAccountHolder => 'Account Holder';

  @override
  String get fieldAccountNumber => 'Account Number';

  @override
  String get fieldRoutingSortCode => 'Routing / Sort Code';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Account Type';

  @override
  String get fieldProductName => 'Product Name';

  @override
  String get fieldLicenseKey => 'License Key';

  @override
  String get fieldRegisteredTo => 'Registered To';

  @override
  String get fieldPurchaseDate => 'Purchase Date';

  @override
  String get fieldExpiryRenewalDate => 'Expiry / Renewal Date';

  @override
  String get fieldDownloadUrl => 'Download URL';

  @override
  String get fieldRegistrationEmail => 'Registration Email';

  @override
  String get titleRequired => 'Title is required';

  @override
  String newTypeTitle(String typeLabel) {
    return 'New $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return 'Edit $title';
  }

  @override
  String get save => 'Save';

  @override
  String typeNameHint(String typeLabel) {
    return '$typeLabel name';
  }

  @override
  String get titleSectionLabel => 'Title';

  @override
  String get fieldsSectionLabel => 'Fields';

  @override
  String get encryptedStorageHint =>
      'All fields are stored encrypted inside the container.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel copied';
  }

  @override
  String get copy => 'Copy';

  @override
  String get failedToSaveCheckMounted =>
      'Failed to save — check container is still mounted';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage => 'Your unsaved changes will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get deleteItemTitle => 'Delete item?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\" will be permanently deleted from the vault.';
  }

  @override
  String get removeFromBookmarks => 'Remove from bookmarks';

  @override
  String get edit => 'Edit';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label copied to clipboard';
  }

  @override
  String get noFieldsFilledIn =>
      'No fields filled in.\nTap Edit to add details.';

  @override
  String get sectionLabelDetails => 'Details';

  @override
  String get sectionLabelInfo => 'Info';

  @override
  String get metaLabelType => 'Type';

  @override
  String get metaLabelCreated => 'Created';

  @override
  String get metaLabelModified => 'Modified';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'Copy $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip => 'Read-only — can\'t add items';

  @override
  String get extractArchive => 'Extract Archive';

  @override
  String get verbArchive => 'Archive';

  @override
  String get verbArchived => 'Archived';

  @override
  String get verbExtracted => 'Extracted';

  @override
  String get verbArchiving => 'Archiving';

  @override
  String get verbExtracting => 'Extracting';

  @override
  String get fileOpExtractingArchive => 'Extracting archive…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'Extracting $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Archiving… ($bytes)';
  }

  @override
  String get newItemTooltip => 'New item';

  @override
  String get camera => 'Camera';

  @override
  String get importFiles => 'Import Files';

  @override
  String get importFolder => 'Import Folder';

  @override
  String get secureItem => 'Secure Item';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => 'Storage access needed';

  @override
  String get archiveExplorerGrantAccess => 'Grant Access';

  @override
  String get fileAssocInAppTextEditor => 'In-app Text Editor';

  @override
  String get fileAssocInAppMediaViewer => 'In-app Media Viewer';

  @override
  String fileAssocAppPrefix(String name) {
    return 'App: $name';
  }

  @override
  String get fileAssocExternalApp => 'External App';

  @override
  String get appSettingsTitle => 'App Settings';

  @override
  String get sectionSecurityPrivacy => 'Security & Privacy';

  @override
  String get sectionAppearanceInterface => 'Appearance & Interface';

  @override
  String get sectionVaultFileHandling => 'Vault & File Handling';

  @override
  String get masterPasswordTitle => 'Master Password';

  @override
  String get masterPasswordActiveSubtitle => 'Active — tap toggle to remove';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get masterPasswordFieldLabel => 'Master password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get setPassword => 'Set Password';

  @override
  String get biometricUnlockTitle => 'Biometric Unlock';

  @override
  String get autoLockContainersTitle => 'Auto-Lock Containers';

  @override
  String get autoLockContainersSubtitle =>
      'Automatically lock open vaults after inactivity';

  @override
  String get autoLockTimeoutLabel => 'Auto-Lock Timeout';

  @override
  String get immediately => 'Immediately';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'Custom…';

  @override
  String get customDurationDialogTitle => 'Custom Duration';

  @override
  String get sessionOnlyVaultsTitle => 'Don\'t save vault list';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Keep vaults you add or open only until you close the app; nothing that identifies them is written to disk';

  @override
  String get closeToTrayTitle => 'Close to tray';

  @override
  String get closeToTraySubtitle =>
      'Closing the window hides the app in the system tray instead of quitting. Use the tray menu to quit.';

  @override
  String get trayMenuShow => 'Show VaultExplorer';

  @override
  String get trayMenuQuit => 'Quit';

  @override
  String get blockScreenshotsTitle => 'Block Screenshots';

  @override
  String get blockScreenshotsSubtitle =>
      'Prevent screenshots and hide recent apps preview';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Prevent screenshots and screen recordings';

  @override
  String get scramblePinPadTitle => 'Scramble PIN Pad';

  @override
  String get scramblePinPadSubtitle =>
      'Shuffle the digits when entering your PIN to unlock';

  @override
  String get hidePatternTraceTitle => 'Hide Pattern Trace';

  @override
  String get hidePatternTraceSubtitle =>
      'Don\'t show lines or dots while drawing your unlock pattern';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Keep Vaults Running in Background';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'Keys stay in memory until locked.';

  @override
  String get lightModeTitle => 'Light Mode (Free Memory in Background)';

  @override
  String get lightModeSubtitle =>
      'Frees memory by closing the app\'s interface once it has been in the background for the chosen time. Reopening takes a moment and unsaved edits are lost.';

  @override
  String get lightModeDelayLabel => 'Close interface after';

  @override
  String get lightModeStatusReady =>
      'Ready: the interface will close after the chosen time in the background.';

  @override
  String get lightModeStatusScreenLock =>
      'Not active: an unlocked vault locks itself after a period of inactivity, which needs the interface. Set its auto-close to “Never” or “Screen Lock Only”, or the app-wide auto-lock to “Screen Lock Only” or “Immediately”.';

  @override
  String get lightModeStatusKeepRunning =>
      'Not active: turn on “Keep Vaults Running in Background” (or share a vault with other apps) so unlocked vaults stay available.';

  @override
  String get lightModeStatusUsb => 'Not active: a USB vault is unlocked.';

  @override
  String get lightModeStatusBusy =>
      'Not active right now: a file operation, media playback or recording is in progress.';

  @override
  String get memoryProfileTitle => 'Memory Usage';

  @override
  String get memoryProfileSubtitle =>
      'Lower settings free memory but reload images more often. Auto picks a level from your device.';

  @override
  String get memoryProfileAuto => 'Auto';

  @override
  String get memoryProfileLow => 'Low';

  @override
  String get memoryProfileBalanced => 'Balanced';

  @override
  String get memoryProfileHigh => 'High';

  @override
  String get notificationPermissionDeniedMessage =>
      'Notification permission denied. Vaults stay open, but no notification is shown.';

  @override
  String get discreteModeTitle => 'Mask Mode';

  @override
  String get discreteModeActiveSubtitle =>
      'Active — the app currently appears as \"Archive Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'Disguise this app as a zip archive browser on the home screen';

  @override
  String get enableDiscreteModeTitle => 'Enable Mask Mode?';

  @override
  String get disableDiscreteModeTitle => 'Disable Mask Mode?';

  @override
  String get enableDiscreteModeMessage =>
      'The app icon and name change to \"Archive Explorer\", a zip browser and extractor.\n\nTo open your vault, hold the title for 2 seconds.';

  @override
  String get disableDiscreteModeMessage =>
      'The icon and name change back to \"Vault Explorer\".';

  @override
  String get enable => 'Enable';

  @override
  String get disable => 'Disable';

  @override
  String get discreteModeEnabledSnack =>
      'Mask Mode enabled. The app will close — reopen it from the new icon.';

  @override
  String get discreteModeDisabledSnack =>
      'Mask Mode disabled. The app will close — reopen it from the new icon.';

  @override
  String get failedToChangeDiscreteMode => 'Failed to change Mask Mode';

  @override
  String get cacheDerivedKeysTitle => 'Cache Derived Keys by Default';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Store derived key material in Keystore for faster unlocks';

  @override
  String get appThemeLabel => 'App Theme';

  @override
  String get systemDefault => 'System Default';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get useMaterialYouTitle => 'Use Material You';

  @override
  String get useMaterialYouSubtitle =>
      'Match app colors to your wallpaper (Android 12+)';

  @override
  String get sortContainersByLabel => 'Sort Containers By';

  @override
  String get autoOpenOnUnlockTitle => 'Auto-Open on Unlock';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Automatically open after unlocking a vault';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Only unlock vault and stay on dashboard';

  @override
  String get enableJsHtmlTitle => 'Enable JavaScript in HTML Viewer';

  @override
  String get jsEnabledSubtitle => 'JavaScript enabled for local HTML files';

  @override
  String get jsDisabledSubtitle => 'JavaScript disabled for local HTML files';

  @override
  String get fastStorageAccessTitle => 'Fast Storage Access';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'All Files Access granted (maximum speed)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Grant All Files Access in System Settings for optimal speed';

  @override
  String get showStorageLocationsTitle => 'Show storage locations in sidebar';

  @override
  String get showStorageLocationsSubtitle =>
      'Show Local Storage and added locations. Local Storage needs All files access.';

  @override
  String get localStorageCardTitle => 'Local Storage';

  @override
  String get enableFastStorageAccessTitle => 'Enable Fast Storage Access';

  @override
  String get enableFastStorageAccessMessage =>
      'All Files Access enables direct file operations and speeds up folder vaults.';

  @override
  String get disableStorageAccessTitle => 'Disable Storage Access';

  @override
  String get disableStorageAccessMessage =>
      'Android requires turning off All Files Access in System Settings. Open Settings?';

  @override
  String get enableStoragePermissionLegacyTitle => 'Allow Storage Access';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'Storage permission enables direct file operations and speeds up folder vaults. Android will ask you to confirm.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android requires turning off storage permission in System Settings. Open Settings?';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get useThisPasswordButton => 'Use This Password';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Password Generator';

  @override
  String get androidFileProviderTitle => 'Android File Provider';

  @override
  String get androidFileProviderSubtitle =>
      'Expose new containers to Android File Picker by default';

  @override
  String get thumbnailCachingDefaultLabel => 'Thumbnail Caching (default)';

  @override
  String get thumbnailQualityDefaultLabel => 'Thumbnail Quality (default)';

  @override
  String get fileAssociationsHeader => 'File Associations';

  @override
  String get noFileAssociationsYet => 'No saved file associations.';

  @override
  String get defaultActionsHeader =>
      'Default actions when opening non-standard files:';

  @override
  String get removeAssociationTooltip => 'Remove association';

  @override
  String get sectionBackupRestore => 'Backup';

  @override
  String get exportSettingsTitle => 'Export settings';

  @override
  String get exportSettingsSubtitle =>
      'Save app, file manager, media player and text editor settings to a file. Skins optional.';

  @override
  String get importSettingsTitle => 'Import settings';

  @override
  String get importSettingsSubtitle =>
      'Restore app, file manager, media player and text editor settings from a file';

  @override
  String get importSettingsConfirmTitle => 'Import settings?';

  @override
  String get importSettingsConfirmMessage =>
      'Replaces your app settings. Skins and layout are kept. Can\'t be undone.';

  @override
  String get exportSettingsOnlyTitle => 'Settings only';

  @override
  String get exportSettingsOnlySubtitle =>
      'App, file manager, media player and text editor settings';

  @override
  String get exportSettingsWithSkinsTitle => 'Settings and skins';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'Also saves your custom app skins';

  @override
  String get importSettingsConfirmFullMessage =>
      'Replaces your app, file manager, media player and text editor settings, including layout. Skins are kept. Can\'t be undone.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Replaces your app, file manager, media player and text editor settings, including layout, and adds this file\'s skins. Skins you already have are replaced. Can\'t be undone.';

  @override
  String get exportSettingsSuccessMessage => 'Settings exported';

  @override
  String get importSettingsSuccessMessage => 'Settings imported';

  @override
  String get exportSettingsErrorMessage => 'Couldn\'t export settings';

  @override
  String get importSettingsInvalidFileMessage =>
      'That file isn\'t a valid settings export';

  @override
  String get sectionDebug => 'Debug';

  @override
  String get debugLoggingTitle => 'Debug logging';

  @override
  String get debugLoggingSubtitle =>
      'Record detailed diagnostic logs for container operations';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => 'View and save device logs';

  @override
  String logcatSavedMessage(String path) {
    return 'Log saved to $path';
  }

  @override
  String get logcatSaveErrorMessage => 'Failed to save log';

  @override
  String get logcatCopiedMessage => 'Log copied to clipboard';

  @override
  String get logcatUnavailableMessage =>
      'Logcat is not available on this device';

  @override
  String get logcatEmptyMessage => 'Waiting for log lines…';

  @override
  String get logcatClearTooltip => 'Clear log';

  @override
  String get logcatSaveTooltip => 'Save log';

  @override
  String get logcatFilterAppOnly => 'App Only';

  @override
  String get logcatFilterAll => 'All Logs';

  @override
  String get logcatSearchHint => 'Search logs…';

  @override
  String get logcatClearedMessage => 'Logs cleared';

  @override
  String get logcatCopyTooltip => 'Copy log';

  @override
  String get retryButton => 'Retry';

  @override
  String get aboutAppTitle => 'About VaultExplorer';

  @override
  String get failedToSaveSettings => 'Failed to save settings';

  @override
  String get masterPasswordSetSnack => 'Master password set';

  @override
  String get passwordCannotBeEmpty => 'Password cannot be empty';

  @override
  String get atLeast4CharsRequired => 'At least 4 characters required';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get failedToHashPassword =>
      'Failed to hash password — please try again';

  @override
  String get languageLabel => 'Language';

  @override
  String get biometricNotAvailable => 'Biometric not available on this device';

  @override
  String get biometricsChangedFallbackMessage =>
      'Device biometrics changed, so biometric unlock was turned off. Use your password.';

  @override
  String get unlockVaultExplorerReason => 'Unlock VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'Biometric error: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'Too many failed attempts. Try again in $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt => 'Enter your master password';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts failed attempts',
      one: '1 failed attempt',
    );
    return 'Incorrect password. Locked for ${seconds}s due to $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts failed attempts',
      one: '1 failed attempt',
    );
    return 'Incorrect password ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle => 'Enter your master password to continue';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Master Password';

  @override
  String get unlock => 'Unlock';

  @override
  String get connectAtLeast4Dots => 'Connect at least 4 dots';

  @override
  String get patternsDontMatch => 'Patterns don\'t match — try again';

  @override
  String get drawUnlockPatternTitle => 'Draw Unlock Pattern';

  @override
  String get confirmPatternTitle => 'Confirm your pattern';

  @override
  String get drawSamePatternAgain => 'Draw the same pattern again';

  @override
  String get enterAtLeast4Digits => 'Enter at least 4 digits';

  @override
  String get pinsDontMatch => 'PINs don\'t match — try again';

  @override
  String get createUnlockPinTitle => 'Create your unlock PIN';

  @override
  String get confirmPinTitle => 'Confirm your PIN';

  @override
  String get enterSamePinAgain => 'Enter the same PIN again';

  @override
  String get enterUnlockPinTitle => 'Enter Unlock PIN';

  @override
  String get noPinConfiguredMessage =>
      'No PIN configured. Please enter password manually.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Too many failed attempts. Locked for ${seconds}s.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Setting up secure credentials. Unlock manually once to allow PIN access.';

  @override
  String get setPinButton => 'Set PIN';

  @override
  String get changePinButton => 'Change PIN';

  @override
  String get pinSetupRequiredBeforeSaving => 'Set up a PIN before saving.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'Set up a PIN above before saving.';

  @override
  String get verifyPinTitle => 'Verify PIN';

  @override
  String get incorrectPinError => 'Incorrect PIN';

  @override
  String get moreOptionsTooltip => 'More options';

  @override
  String get containerAlreadyMounted => 'This container is already mounted.';

  @override
  String get noVaultFolderFormatDetected =>
      'No masterkey.cryptomator, gocryptfs.conf, or cryfs.config in this folder.';

  @override
  String get savedContainerSettingsNotFound =>
      'Saved settings for this container could not be found.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'Could not update the container location: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'File picker failed: $error';
  }

  @override
  String get passwordOrKeyfilesRequired => 'Password or keyfiles required';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Incorrect password or invalid vault';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Incorrect password or invalid container';

  @override
  String get decryptingLabel => 'Decrypting…';

  @override
  String get loadingContainerFromStorage =>
      'Loading container… Large or cloud containers can take a while.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Trying keyslot $attempted of $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Trying keyslot…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Verifying credential $attempted of $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => 'Verifying credential…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'Trying $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Mount Container';

  @override
  String formatContainerLabel(String format) {
    return '$format Container';
  }

  @override
  String formatVaultLabel(String format) {
    return '$format Vault';
  }

  @override
  String get encryptedContainerLabel => 'Encrypted Container';

  @override
  String get tapToSelectVaultFolder => 'Tap to select vault folder…';

  @override
  String get tapToSelectContainerFile => 'Tap to select container file…';

  @override
  String get containerMissingTitle => 'Container Missing';

  @override
  String get containerMissingExplanation =>
      'The container was moved or deleted, or its storage is disconnected.';

  @override
  String get retryButtonLabel => 'Retry';

  @override
  String get locateFileButtonLabel => 'Locate File';

  @override
  String get usePasswordButtonLabel => 'Use Password';

  @override
  String get authenticateButtonLabel => 'Authenticate';

  @override
  String get usePasswordInsteadButtonLabel => 'Use Password instead';

  @override
  String get usingSavedPasswordTooltip => 'Using saved password';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'For LUKS containers the keyfile replaces the password.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Mount without allowing changes to this container';

  @override
  String get rememberContainerLabel => 'Remember container';

  @override
  String get rememberContainerSubtitle =>
      'Pin container on dashboard for quick access';

  @override
  String get cancelUnlockButtonLabel => 'Cancel Unlock';

  @override
  String get biometricSubjectContainer => 'container';

  @override
  String get biometricSubjectUsbDrive => 'USB drive';

  @override
  String get usbNoSavedCredentialsMessage =>
      'No saved password found. Please enter it manually.';

  @override
  String get decryptingDriveLabel => 'Decrypting drive…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'Reconnect \"$label\"';
  }

  @override
  String get unlockUsbDriveTitle => 'Unlock USB Drive';

  @override
  String get noUsbStorageDetectedTitle => 'No USB Storage Detected';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Authenticate to unlock $subject';
  }

  @override
  String get noPatternConfiguredMessage =>
      'No pattern configured. Please enter password manually.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Too many failed attempts. Locked for ${seconds}s.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Setting up secure credentials. Unlock manually once to allow biometric access.';

  @override
  String get initSecureCredsPatternMessage =>
      'Setting up secure credentials. Unlock manually once to allow pattern access.';

  @override
  String get mountExistingContainerTitle => 'Mount existing container';

  @override
  String get mountUsbDriveTitle => 'Mount USB Drive';

  @override
  String get mountUsbDriveSubtitle =>
      'Unlock a container on an OTG flash drive';

  @override
  String get formatUsbDriveTitle => 'Format USB drive';

  @override
  String get formatUsbDriveSubtitle =>
      'Erase a drive and create a new encrypted container on it';

  @override
  String get createNewContainerTitle => 'Create new container';

  @override
  String get lockBeforeRemovingWarning =>
      'Lock the container before removing it.';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get addVaultFabLabel => 'Add vault';

  @override
  String removedLabelUndo(String label) {
    return 'Removed \"$label\"';
  }

  @override
  String get undo => 'Undo';

  @override
  String get pdfViewerNoSourceProvided => 'No PDF source provided.';

  @override
  String get pdfViewerFileEmpty => 'PDF file is empty or unreadable.';

  @override
  String get pdfViewerNoDocumentLoaded => 'No PDF document loaded.';

  @override
  String get add => 'Add';

  @override
  String get reset => 'Reset';

  @override
  String couldNotExpose(String name) {
    return 'Could not expose \"$name\".';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\" is now available to other apps.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'Could not unmount \"$name\".';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pinned $count items',
      one: 'Pinned 1 item',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unpinned $count items',
      one: 'Unpinned 1 item',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Read-only mount — thumbnails show but aren\'t saved in the container this session.';

  @override
  String failedLoadingFolder(String type) {
    return 'Failed loading folder: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Failed to read archive: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Password Protected';

  @override
  String get archivePasswordPromptMessage =>
      'Password-protected archive. Enter the password to view it.';

  @override
  String get failedToReadFileFromArchive => 'Failed to read file from archive';

  @override
  String failedToExtractFile(String type) {
    return 'Failed to extract file: $type';
  }

  @override
  String get failedToReadSecureItem => 'Failed to read secure item';

  @override
  String get openFileDialogTitle => 'Open File';

  @override
  String chooseHowToOpen(String name) {
    return 'Choose how to open \"$name\":';
  }

  @override
  String get openAsEllipsis => 'Open As…';

  @override
  String get chooseFileTypeToOpenAs => 'Choose file type to open as';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Always remember choice for .$ext files';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Always remember choice for files without extension';

  @override
  String get openAsDialogTitle => 'Open As';

  @override
  String get mimeTypeText => 'Text';

  @override
  String get mimeTypeImage => 'Image';

  @override
  String get mimeTypeVideo => 'Video';

  @override
  String get mimeTypeAudio => 'Audio';

  @override
  String get mimeTypeArchive => 'Archive';

  @override
  String get mimeTypeOther => 'Other';

  @override
  String get scanningSubfoldersForMedia => 'Scanning subfolders for media…';

  @override
  String get noMediaFilesFoundRecursive =>
      'No media files found in this folder or its subfolders';

  @override
  String failedToScanSubfolders(String error) {
    return 'Failed to scan subfolders: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Scanning subfolders for media… $count checked';
  }

  @override
  String get mediaScanCancelled => 'Media scan cancelled';

  @override
  String get mediaScanLimitReached =>
      'Scan stopped after many folders. No media found.';

  @override
  String get noAppFoundForFileType => 'No app found for this file type';

  @override
  String couldNotOpenFile(String name) {
    return 'Could not open \"$name\"';
  }

  @override
  String get couldNotShareFiles => 'Could not share the selected files';

  @override
  String get readOnlyCantMove => 'Read-only container — items can\'t be moved.';

  @override
  String get readOnlyCantPaste =>
      'Read-only container — items can\'t be pasted.';

  @override
  String get clipboardSourceInvalid => 'Clipboard source is invalid';

  @override
  String get crossContainerPasteNotConfigured =>
      'Cross-container paste is not configured.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Both containers must stay mounted to paste between them.';

  @override
  String get readOnlyCantDelete =>
      'Read-only container — items can\'t be deleted.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count files',
      one: 'Exported 1 file',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'Export cancelled or failed';

  @override
  String get deleteOriginalTitle => 'Delete original?';

  @override
  String get deleteOriginalFolderMessage =>
      'Imported. Delete the original folder from your device?';

  @override
  String get deleteOriginalFilesMessage =>
      'Imported. Delete the original files from your device?';

  @override
  String get keepOriginal => 'Keep original';

  @override
  String get deleteOriginalButton => 'Delete original';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count original items',
      one: 'Deleted 1 original item',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals => 'Could not securely delete original(s)';

  @override
  String get videoCapturedEncrypted => 'Video saved';

  @override
  String get photoCapturedEncrypted => 'Photo saved';

  @override
  String cameraCaptureFailed(String type) {
    return 'Camera capture failed: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'Extract all files to the folder \"$folder\"?';
  }

  @override
  String get extract => 'Extract';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Extracted $count files',
      one: 'Extracted 1 file',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Failed to extract: $type';
  }

  @override
  String get archiveSelectionAction => 'Archive';

  @override
  String get createArchiveTitle => 'Create Archive';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Failed to create archive: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Encrypt file names';

  @override
  String get closeSearchTooltip => 'Close search';

  @override
  String get searchInThisFolderTooltip => 'Search in this folder';

  @override
  String get playMediaHereTooltip => 'Play media here';

  @override
  String get rootFolderLabel => 'Root';

  @override
  String folderPickerFailed(String error) {
    return 'Folder picker failed: $error';
  }

  @override
  String get addAVaultTitle => 'Add a vault';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Select an empty destination folder first';

  @override
  String get passwordRequired => 'A password is required';

  @override
  String get vaultCreatedSuccessfully => 'Vault created successfully.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Vault creation failed — the folder must be empty.';

  @override
  String get unknownErrorOccurred => 'Unknown error occurred';

  @override
  String get containerNameRequired => 'Container name is required';

  @override
  String get enterValidSizeGreaterThanZero =>
      'Enter a valid size greater than 0';

  @override
  String get passwordOrKeyfileRequired =>
      'A password or at least one keyfile is required';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'Standard volume passwords do not match';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'Hidden volume passwords do not match';

  @override
  String get containerFileCreatedSuccessfully =>
      'Container file created successfully.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Container creation cancelled or failed.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'Not enough free space. Need $needed, have $available.';
  }

  @override
  String get vaultKindContainerFile => 'Container File';

  @override
  String get vaultKindFolderVault => 'Folder Vault';

  @override
  String get formatFileSystemLabel => 'Format File System';

  @override
  String get containerFormatLabel => 'Container Format';

  @override
  String get fileNameLabel => 'File Name';

  @override
  String get containerSizeLabel => 'Container Size';

  @override
  String get unitLabel => 'Unit';

  @override
  String get passwordFieldLabel => 'Password';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Confirm Password';

  @override
  String get hiddenVolumeHeader => 'Hidden Volume';

  @override
  String get createHiddenVolumeToggleTitle => 'Create Hidden Volume';

  @override
  String get createInvisibleSecondaryVolume =>
      'Create an invisible secondary volume';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Set outer password or keyfiles first to enable';

  @override
  String get hiddenPasswordLabel => 'Hidden Password';

  @override
  String get confirmHiddenPasswordLabel => 'Confirm Hidden Password';

  @override
  String get hiddenSizeLabel => 'Hidden Size';

  @override
  String get unitMbMegabytes => 'MB (Megabytes)';

  @override
  String get unitGbGigabytes => 'GB (Gigabytes)';

  @override
  String get hiddenFileSystemLabel => 'Hidden File System';

  @override
  String get vaultFormatLabel => 'Vault Format';

  @override
  String get gocryptfsCipherLabel => 'Content Cipher';

  @override
  String get gocryptfsNamesRandomIvOption => 'Random per folder (default)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Deterministic (for synced folders)';

  @override
  String get cryfsCipherLabel => 'Content Cipher';

  @override
  String get cryfsBlockSizeLabel => 'Block Size';

  @override
  String get destinationFolderLabel => 'Destination Folder';

  @override
  String get selectEmptyFolderLabel => 'Select an empty folder';

  @override
  String get tapToChooseVaultLocation =>
      'Tap to choose where vault will be created…';

  @override
  String get folderVaultLimitationsNote =>
      'Folder vaults don\'t support keyfiles, PIM, hidden volumes or VeraCrypt/LUKS ciphers.';

  @override
  String get createVaultButton => 'Create Vault';

  @override
  String get createContainerButton => 'Create Container';

  @override
  String get vaultCreationInProgressWait =>
      'Vault creation in progress. Please wait.';

  @override
  String get containerCreationInProgressWait =>
      'Container creation in progress. Please wait.';

  @override
  String get createEncryptedVaultTitle => 'Create Encrypted Vault';

  @override
  String get createEncryptedContainerTitle => 'Create Encrypted Container';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      'Could not read drive capacity — enter size manually.';

  @override
  String get selectUsbDriveFirst => 'Select a USB drive first';

  @override
  String eraseDeviceTitle(String name) {
    return 'Erase \"$name\"?';
  }

  @override
  String get eraseDeviceMessage =>
      'This permanently erases everything on this USB drive and replaces it with a new encrypted container. Can\'t be undone.';

  @override
  String get eraseAndCreateButton => 'Erase & Create';

  @override
  String get usbPermissionRequiredToContinue =>
      'USB permission is required to continue';

  @override
  String get usbContainerCreatedSnack =>
      'USB container created. Use \"Mount USB drive\" to unlock it.';

  @override
  String get usbContainerCreationFailed => 'USB container creation failed.';

  @override
  String get formattingErasesEverythingWarning =>
      'Formatting erases everything on the drive.';

  @override
  String get selectUsbDriveLabel => 'Select USB Drive';

  @override
  String get noUsbStorageDetected => 'No USB storage detected';

  @override
  String get connectOtgDriveToFormat => 'Connect an OTG drive to format';

  @override
  String get refreshListButton => 'Refresh list';

  @override
  String get readyToFormat => 'Ready to format';

  @override
  String get permissionRequired => 'Permission required';

  @override
  String get readingDriveCapacity => 'Reading drive capacity…';

  @override
  String get mustNotExceedDriveCapacity =>
      'Must not exceed the drive\'s actual capacity.';

  @override
  String get quickFormatTitle => 'Quick Format';

  @override
  String get quickFormatDescription =>
      'Skips zero-filling. Faster, but old data isn\'t securely erased.';

  @override
  String get eraseAndCreateContainerButton => 'Erase & Create Container';

  @override
  String get usbContainerCreationInProgressWait =>
      'Container creation in progress. Please wait.';

  @override
  String get formatUsbDriveScreenTitle => 'Format USB Drive';

  @override
  String get playlistTransitionAnimationLabel =>
      'Playlist Transition Animation';

  @override
  String get playlistTransitionSlideLabel => 'Slide (Default)';

  @override
  String get playlistTransitionFadeLabel => 'Fade';

  @override
  String get playlistTransitionZoomLabel => 'Zoom & Scale';

  @override
  String get playlistTransitionDepthLabel => 'Depth Stack';

  @override
  String get playlistTransitionCubeLabel => '3D Cube';

  @override
  String get playlistTransitionFlipLabel => '3D Flip';

  @override
  String get useBackupHeaderToggleTitle => 'Use backup header';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Use the backup header at the end of the volume if the main header is damaged.';

  @override
  String get keepCurrentOption => 'Keep current';

  @override
  String get toolExpandVolumeSubtitle =>
      'Enlarge a standard volume, like the desktop Volume Expander';

  @override
  String get luksToolsExpandNote =>
      'Back up the container first. Supports LUKS1 and LUKS2. NTFS and ext2/3/4 can be grown in place; FAT and exFAT can\'t. Added space can be filled with encrypted zeros. A keyfile replaces the password.';

  @override
  String get bitlockerToolsExpandNote =>
      'Back up the container first. This rewrites BitLocker metadata to cover the added space; test on a copy first. Works with fully encrypted BitLocker volumes (Windows 7+), as a raw file or inside a fixed or dynamic VHD/VHDX. For disk images, enter the new total size; the virtual disk and its last partition (MBR or GPT) grow too, so the BitLocker partition must be last. BitLocker To Go and used-space-only encryption aren\'t supported. NTFS grows in place; FAT and exFAT don\'t. Added space can be filled with encrypted zeros. Unlock with the password or 48-digit recovery key.';

  @override
  String get bitlockerToolsPasswordLabel => 'Password or recovery key';

  @override
  String get toolHiddenInExistingTitle => 'Add Hidden Volume';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Create a hidden volume inside an existing standard volume';

  @override
  String get vcToolsNoContainer => 'No container selected';

  @override
  String get vcToolsPasswordLabel => 'Volume password';

  @override
  String get vcToolsPimLabel => 'PIM (optional)';

  @override
  String get vcToolsInitFreeSpace => 'Initialize new space';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Fills the added space with encrypted data so it can\'t be told apart from the rest. Turn off for a quick expand.';

  @override
  String get vcToolsExpandAction => 'Expand Volume';

  @override
  String get vcToolsExpandNote =>
      'The container is enlarged first, then the file system grows into the new space where possible (NTFS, ext2/3/4). FAT and exFAT can\'t grow in place; their new space stays unallocated. Back up first.';

  @override
  String get vcToolsExpandDone => 'Volume expanded';

  @override
  String get vcToolsGrowFsToggle => 'Also grow the file system';

  @override
  String get vcToolsGrowFsToggleHint =>
      'Lets NTFS and ext2/3/4 volumes use the new space right away, without reformatting.';

  @override
  String get vcToolsGrowFsOnlyAction => 'Only grow the file system';

  @override
  String get vcToolsFsGrown =>
      'File system grown: the added space is ready to use.';

  @override
  String get vcToolsFsAlreadyFills =>
      'The file system already fills the volume.';

  @override
  String get vcToolsFsUnsupported =>
      'This file system can\'t grow in place (FAT, exFAT). The new space stays unallocated until you reformat; back up your files first.';

  @override
  String get vcToolsFsBusy =>
      'Files are still open. Close them, lock the volume, then retry “Only grow the file system”.';

  @override
  String get vcToolsFsNeedsCheck =>
      'The file system needs a check. Run Check & Repair, then use “Only grow the file system”.';

  @override
  String get vcToolsFsFailed =>
      'The file system couldn\'t be grown. The volume itself is expanded; run Check & Repair before using it.';

  @override
  String get vcToolsAnalyzeAction => 'Check free space';

  @override
  String get vcToolsMaxHidden => 'Largest possible hidden volume';

  @override
  String get vcToolsNoRoom =>
      'No room for a hidden volume: the end of the outer volume is in use.';

  @override
  String get vcToolsHiddenSizeLabel => 'Hidden volume size (MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Hidden volume password';

  @override
  String get vcToolsHiddenConfirmLabel => 'Confirm hidden volume password';

  @override
  String get vcToolsHiddenFsLabel => 'Hidden volume file system';

  @override
  String get vcToolsQuickFormat => 'Quick format';

  @override
  String get vcToolsCreateHiddenAction => 'Create hidden volume';

  @override
  String get vcToolsHiddenDone => 'Hidden volume created';

  @override
  String get vcToolsHiddenNote =>
      'The hidden volume uses the free space at the end of the outer volume. Always mount the outer volume with hidden volume protection when writing to it, or the hidden volume can be overwritten.';

  @override
  String get vcToolsPasswordsDiffer => 'The passwords do not match.';

  @override
  String get vcToolsInvalidSize => 'Enter a valid size.';

  @override
  String get vcToolsCredentialsRequired =>
      'Enter the volume password or add a keyfile.';

  @override
  String get readOnlyModeLabel => 'Read-only mode';

  @override
  String get alwaysOpenReadOnlyLabel => 'Always read-only';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get confirmNewPasswordLabel => 'Confirm New Password';

  @override
  String get mediaDiagnosticsTitle => 'Media Diagnostics';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'Read-only';

  @override
  String get textEditorCaretScrubberLabel =>
      'Drag left or right to move the cursor';

  @override
  String get textEditorFindTooltip => 'Find in file';

  @override
  String get textEditorFindHint => 'Find';

  @override
  String get textEditorReplaceHint => 'Replace';

  @override
  String get textEditorToggleReplaceTooltip => 'Toggle replace';

  @override
  String get textEditorPreviousMatchTooltip => 'Previous match';

  @override
  String get textEditorNextMatchTooltip => 'Next match';

  @override
  String get textEditorCaseSensitiveTooltip => 'Match case';

  @override
  String get textEditorRegexTooltip => 'Use regular expression';

  @override
  String get textEditorCloseFindTooltip => 'Close find';

  @override
  String get textEditorNoMatches => 'No results';

  @override
  String get textEditorReplaceAllButton => 'Replace all';

  @override
  String get textEditorMoreActionsTooltip => 'More actions';

  @override
  String get textEditorGoToLineMenuItem => 'Go to line…';

  @override
  String get textEditorGoToStartMenuItem => 'Go to start';

  @override
  String get textEditorGoToEndMenuItem => 'Go to end';

  @override
  String get textEditorFormatDocumentMenuItem => 'Format document';

  @override
  String get textEditorMinifyJsonMenuItem => 'Minify JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'Couldn\'t format this file -- check it\'s valid first';

  @override
  String get textEditorGoToLineDialogTitle => 'Go to line';

  @override
  String get textEditorGoToLineFieldLabel => 'Line number';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Enter a line number between 1 and $maxLine';
  }

  @override
  String get goToLineButton => 'Go';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items selected',
      one: '1 item selected',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Select All';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get layoutModeMasonry => 'Masonry View';

  @override
  String get conflictResolutionTitle => 'File Conflict';

  @override
  String get replaceExistingFile => 'Replace existing file';

  @override
  String get sortContainersModeManual => 'Manual (drag to reorder)';

  @override
  String get sortContainersModeUnlockStatus => 'Unlock status (unlocked first)';

  @override
  String get sortContainersModeNameAZ => 'Name (A–Z)';

  @override
  String get sortContainersModeNameZA => 'Name (Z–A)';

  @override
  String get sortContainersModeNewest => 'Newest first';

  @override
  String get sortContainersModeOldest => 'Oldest first';

  @override
  String get thumbnailCacheAppCacheLabel => 'App cache';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Encrypted in the app cache. Fast; cleared automatically when storage is low.';

  @override
  String get thumbnailCacheInContainerLabel => 'Inside container';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Stored inside the encrypted container. Protected, but writes are slower.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Hidden folder';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'Stored in a hidden .thumbcache folder in the root. Not cleared automatically.';

  @override
  String get thumbnailCacheDisabledLabel => 'Disabled';

  @override
  String get thumbnailCacheDisabledDesc =>
      'No disk cache. Thumbnails are re-generated on every load.';

  @override
  String get unlockContainerTitle => 'Unlock Container';

  @override
  String get standardVolumeSlotName => 'Standard Volume';

  @override
  String get passwordLabel => 'Password';

  @override
  String get unlockVaultButtonLabel => 'Unlock Vault';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS uses thousands of small block files. Without Direct Storage Access it\'s much slower.';

  @override
  String get folderVaultStorageAccessWarning =>
      'Direct Storage Access is off. Folder vaults may be slower.';

  @override
  String get unlockDriveButton => 'Unlock Drive';

  @override
  String get selectAllAction => 'Select All';

  @override
  String get clearSelectionAction => 'Clear Selection';

  @override
  String get clearSelectionTooltip => 'Clear selection';

  @override
  String get selectionOptionsTooltip => 'Selection options';

  @override
  String get readOnlyContainerTooltip => 'Read-only container';

  @override
  String get moveAction => 'Move';

  @override
  String get renameAction => 'Rename';

  @override
  String get exportToDeviceAction => 'Export to device';

  @override
  String get openWithAppAction => 'Open with App';

  @override
  String get shareAction => 'Share';

  @override
  String get pinAction => 'Pin';

  @override
  String get pinSelectedAction => 'Pin selected';

  @override
  String get unpinAction => 'Unpin';

  @override
  String get unpinSelectedAction => 'Unpin selected';

  @override
  String get documentProviderSettingsMenu => 'Document Provider Settings';

  @override
  String get exposeAsDocumentProviderMenu => 'Expose as Document Provider';

  @override
  String get searchInThisFolderHint => 'Search in this folder…';

  @override
  String get clearTooltip => 'Clear';

  @override
  String get backToDashboardTooltip => 'Back to dashboard';

  @override
  String get cancelPasteButton => 'Cancel paste';

  @override
  String get cancelImportButton => 'Cancel import';

  @override
  String get continueButton => 'Continue';

  @override
  String get skipButton => 'Skip';

  @override
  String get keepBothButton => 'Keep both';

  @override
  String get clearAllButton => 'Clear all';

  @override
  String get autoMountWhenUnlocksTitle => 'Auto-mount when container unlocks';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Expose this folder again automatically next time';

  @override
  String get unmountButton => 'Unmount';

  @override
  String get filtersMenuItem => 'Filters';

  @override
  String get sortOptionsTooltip => 'Sort options';

  @override
  String get layoutOptionsTooltip => 'Layout options';

  @override
  String get lockContainerTooltip => 'Lock container';

  @override
  String get renameTooltip => 'Rename';

  @override
  String get cancelUpdatingPasswordTooltip => 'Cancel updating password';

  @override
  String get unlockSettingsButton => 'Unlock Settings';

  @override
  String get updateSavedCredentialsButton => 'Update Saved Credentials';

  @override
  String get verifyCredentialsTitle => 'Verify Credentials';

  @override
  String get verifyButton => 'Verify';

  @override
  String get displayNameTitle => 'Display Name';

  @override
  String get containerNameHint => 'Container name';

  @override
  String get deleteFileDialogTitle => 'Delete file?';

  @override
  String get deleteFilePermanentWarning =>
      'This action is permanent and cannot be undone.';

  @override
  String get unsavedChangesTitle => 'Unsaved Changes';

  @override
  String get unsavedChangesMessage => 'Unsaved changes. Save before closing?';

  @override
  String get discardButton => 'Discard';

  @override
  String get decryptingFileContent => 'Decrypting file content...';

  @override
  String get cannotOpenFile => 'Cannot open file';

  @override
  String get changesSavedSuccessfully => 'Changes saved successfully';

  @override
  String saveFailedWithError(String error) {
    return 'Save failed: $error';
  }

  @override
  String linesCount(int count) {
    return 'Lines: $count';
  }

  @override
  String charsCount(int count) {
    return 'Chars: $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Failed to decrypt file from vault.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'The file does not appear to be a valid text file.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Failed to write file back to vault.';

  @override
  String get markdownViewerPreviewTooltip => 'Preview';

  @override
  String get markdownEmptyPreviewMessage => 'Nothing to preview yet.';

  @override
  String get backTooltip => 'Back';

  @override
  String get forwardTooltip => 'Forward';

  @override
  String get reloadTooltip => 'Reload';

  @override
  String get optionsTooltip => 'Options';

  @override
  String get htmlViewerErrorTitle => 'Cannot display this page';

  @override
  String get htmlViewerLoadFailedMessage => 'Failed to load file';

  @override
  String get enableJavaScriptDialogTitle => 'Enable JavaScript?';

  @override
  String get enableJavaScriptDialogMessage =>
      'The page can run its own local scripts. It still has no network access.';

  @override
  String get disableJavaScriptMenu => 'Disable JavaScript';

  @override
  String get enableJavaScriptMenu => 'Enable JavaScript';

  @override
  String get enterFullscreenMenu => 'Enter Fullscreen';

  @override
  String get thisFolderMenu => 'This Folder';

  @override
  String get allInclSubfoldersMenu => 'All (Incl. Subfolders)';

  @override
  String get disableShuffleMenu => 'Disable Shuffle';

  @override
  String get shufflePlaylistMenu => 'Shuffle Playlist';

  @override
  String get playlistOptionsTooltip => 'Playlist Options';

  @override
  String get screenOrientationMenu => 'Screen Orientation';

  @override
  String get playlistTransitionMenu => 'Playlist Transition';

  @override
  String get renameFileMenu => 'Rename File';

  @override
  String get deleteFileMenu => 'Delete File';

  @override
  String get thumbnailCarouselTooltip => 'Thumbnail Carousel';

  @override
  String get advancedSettingsTooltip => 'Advanced Settings';

  @override
  String get previousTooltip => 'Previous';

  @override
  String get nextTooltip => 'Next';

  @override
  String get diagnosticsCopiedToClipboard => 'Diagnostics copied to clipboard';

  @override
  String get diagnosticsErrorLabel => 'Error';

  @override
  String get diagnosticsStateBuffering => 'Buffering';

  @override
  String get diagnosticsStatePlaying => 'Playing';

  @override
  String get diagnosticsStatePaused => 'Paused';

  @override
  String get rotate90Label => 'Rotate 90°';

  @override
  String get imageFitModeLabel => 'Image Fit Mode';

  @override
  String get slideshowDelayLabel => 'Slideshow Delay';

  @override
  String get playbackSpeedLabel => 'Playback Speed';

  @override
  String get subtitlesLabel => 'Subtitles';

  @override
  String get playbackSettingsTitle => 'Playback Settings';

  @override
  String get imageFitContain => 'Contain';

  @override
  String get imageFitWidth => 'Fit Width';

  @override
  String get imageFitHeight => 'Fit Height';

  @override
  String nSecondsDelay(int n) {
    return '$n seconds';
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
  String get sourceCodeTooltip => 'Source Code';

  @override
  String get donateTooltip => 'Donate';

  @override
  String get shareAppTooltip => 'Share App';

  @override
  String get resetToDefaultsTooltip => 'Reset to defaults';

  @override
  String get staticLabel => 'Static';

  @override
  String get unmuteTooltip => 'Unmute';

  @override
  String get muteTooltip => 'Mute';

  @override
  String get clearThumbnailCacheDialogTitle => 'Clear Thumbnail Cache?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Deletes cached thumbnails for this vault. They\'re rebuilt when you browse media.';

  @override
  String get clearCacheButton => 'Clear Cache';

  @override
  String get appCacheClearedUnlockMessage =>
      'App cache cleared. Unlock container to clear inside cache.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'All thumbnail caches cleared successfully.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'App cache cleared, but failed to clear inside container.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Failed to clear thumbnail caches.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Authenticate to modify settings';

  @override
  String get usbVaultSettingsTitle => 'USB Vault Settings';

  @override
  String get vaultSettingsTitle => 'Vault Settings';

  @override
  String get generalSectionHeader => 'General';

  @override
  String get securityCredentialsSectionHeader => 'Security & Credentials';

  @override
  String get securityOptionsLockedTitle => 'Security Options Locked';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Authenticate with the original credentials to change security settings.';

  @override
  String get unlockCredentialsLabel => 'Unlock Credentials';

  @override
  String get unavailableSuffixLabel => '(Unavailable)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Set up a pattern before saving.';

  @override
  String get changePatternButton => 'Change Pattern';

  @override
  String get setPatternButton => 'Set Pattern';

  @override
  String get cacheDerivedKeyLabel => 'Cache Derived Key';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'Skip CryFS\'s scrypt KDF next time (key kept in Android Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Reuse key material in Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => 'Cached key lifetime';

  @override
  String get cacheDerivedKeyLifetimeNever => 'Until I turn it off';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Removed automatically on $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Pin algorithm to skip auto-detection on unlock.';

  @override
  String get changeContainerPasswordTitle => 'Change Container Password';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'BitLocker credentials can\'t be changed here. Use \"Manage BitLocker\" on Windows.';

  @override
  String get systemIntegrationSectionHeader => 'System & Integration';

  @override
  String get autoLockDurationLabel => 'Auto-Lock Duration';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Stays open even when the app locks or the screen turns off';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Follows the app\'s Auto-Lock and screen-lock settings';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Expose content to System File Picker when unlocked';

  @override
  String get thumbnailStorageSectionHeader => 'Thumbnail Storage';

  @override
  String get cacheModeLabel => 'Cache Mode';

  @override
  String get useGlobalDefaultSubtitle => 'Use global default';

  @override
  String get thumbnailQualityLabel => 'Thumbnail Quality';

  @override
  String get clearThumbnailCacheTitle => 'Clear Thumbnail Cache';

  @override
  String get vaultInformationSectionHeader => 'Vault Information';

  @override
  String get vaultInformationTileTitle => 'View Vault Details';

  @override
  String get vaultInfoLocationLabel => 'Location';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Unlock Required';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Unlock this vault to view its technical details.';

  @override
  String get vaultInfoLoadFailedTitle => 'Couldn\'t Load Vault Information';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Something went wrong while reading this vault\'s details.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Volume Size';

  @override
  String get vaultInfoFileSystemLabel => 'File System';

  @override
  String get vaultInfoReadOnlyLabel => 'Read-Only';

  @override
  String get vaultInfoLuksVersionLabel => 'LUKS Version';

  @override
  String get vaultInfoSectorSizeLabel => 'Sector Size';

  @override
  String get vaultInfoVaultFormatLabel => 'Vault Format';

  @override
  String get vaultInfoCipherComboLabel => 'Cipher Combination';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Filename Shortening Threshold';

  @override
  String get vaultInfoFormatVersionLabel => 'Format Version';

  @override
  String get vaultInfoContentCipherLabel => 'Content Cipher';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Filenames';

  @override
  String get vaultInfoPlaintextNamesValue => 'Plaintext';

  @override
  String get vaultInfoEncryptedNamesValue => 'Encrypted';

  @override
  String get vaultInfoBlockCipherLabel => 'Block Cipher';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Created With';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => 'Last Opened With';

  @override
  String get vaultInfoYesValue => 'Yes';

  @override
  String get vaultInfoNoValue => 'No';

  @override
  String get vaultInfoBitlockerNote =>
      'BitLocker header metadata isn\'t parsed, so cipher and version details aren\'t available.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Set up a pattern above before saving.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'This unlock method needs a password, or \"Cache Derived Key\" with keyfiles.';

  @override
  String get saveConfigurationButton => 'Save Configuration';

  @override
  String get incorrectPatternError => 'Incorrect pattern';

  @override
  String get verifyPatternTitle => 'Verify Pattern';

  @override
  String get verificationFailedError => 'Verification failed';

  @override
  String get incorrectCredentialsError => 'Incorrect credentials';

  @override
  String get containerPasswordOptionalLabel =>
      'Container password (optional for keyfile-only)';

  @override
  String get pimOptionalLabel => 'PIM (optional)';

  @override
  String get usbDriveLockedLabel => 'USB Drive · Locked';

  @override
  String get lockedContainerLabel => 'Locked container';

  @override
  String get operationInProgressWaitMessage =>
      'An operation is in progress. Please wait before locking.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Lock failed: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'New password or keyfiles are required.';

  @override
  String get newPasswordsDoNotMatch => 'New passwords do not match.';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'Password changed successfully.';

  @override
  String get failedToChangePasswordMessage =>
      'Failed to change password. Check old credentials.';

  @override
  String get currentCredentialsSectionHeader => 'Current Credentials';

  @override
  String get oldPasswordLabel => 'Old Password';

  @override
  String get oldPimOptionalLabel => 'Old PIM (Optional)';

  @override
  String get newCredentialsSectionHeader => 'New Credentials';

  @override
  String get newPimOptionalLabel => 'New PIM (Optional)';

  @override
  String get noContainersYetTitle => 'No containers yet';

  @override
  String get dashboardEmptyStateMessage =>
      'Mount a VeraCrypt container, connect a USB drive, or create a new vault.';

  @override
  String get sortFieldName => 'Name';

  @override
  String get sortFieldSize => 'Size';

  @override
  String get sortFieldType => 'Type';

  @override
  String get sortFieldDate => 'Date';

  @override
  String get layoutModeDetailedList => 'Detailed List';

  @override
  String get layoutModeCompactList => 'Compact List';

  @override
  String get layoutModeGalleryGrid => 'Gallery Grid';

  @override
  String get galleryModeAction => 'Gallery';

  @override
  String get galleryModeTooltip => 'Gallery mode';

  @override
  String get optionsAction => 'Options';

  @override
  String get optionsActionTooltip => 'Options';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get dateEarlier => 'Earlier';

  @override
  String get readOnlyCantDeleteTooltip => 'Read-only — can\'t delete';

  @override
  String get readOnlyCantMoveTooltip => 'Read-only — can\'t move';

  @override
  String get readOnlyCantRenameTooltip => 'Read-only — can\'t rename';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (calculating…)';
  }

  @override
  String get sizeCalculatingLabel => 'calculating…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Edit secure items to rename them';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Vault items cannot be opened in external apps';

  @override
  String get itemsCannotBeSharedMessage =>
      'These items can\'t be shared with other apps';

  @override
  String get mountedReadOnlyTooltip => 'Mounted read-only';

  @override
  String get readOnlyBadgeAbbreviation => 'RO';

  @override
  String freeSpaceLabel(String bytes) {
    return '$bytes free';
  }

  @override
  String get filteredLabel => 'filtered';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'All Files';

  @override
  String get filterImagesOption => 'Images';

  @override
  String get filterVideosOption => 'Videos';

  @override
  String get filterAudioOption => 'Audio';

  @override
  String get filterDocumentsOption => 'Documents';

  @override
  String get folderExposedAsStorageExplanation =>
      'This folder is exposed as a storage location, so other apps can browse its files.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items already exist',
      one: '1 item already exists',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Choose an action for each item, or apply one to all.';

  @override
  String get skipAllChipLabel => 'Skip all';

  @override
  String get overwriteAllChipLabel => 'Overwrite all';

  @override
  String get overwriteItemDropdownLabel => 'Overwrite';

  @override
  String get overwriteFolderDropdownLabel => 'Overwrite folder';

  @override
  String get fileOpsTransfersInProgressTitle => 'Transfers in progress';

  @override
  String get fileOpsRecentTransfersTitle => 'Recent transfers';

  @override
  String get fileOpsNoRecentTransfersMessage => 'No recent transfers';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Copies, moves, and deletes will show up here while they run.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    return 'Show details';
  }

  @override
  String get fileOpsDismissTooltip => 'Dismiss';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items failed:',
      one: '1 item failed:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ $count more';
  }

  @override
  String get transferActivityTooltip => 'Transfers';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/s';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '~$time remaining';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'Error reading file: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Preview not available for this file type.';

  @override
  String get avifFailedToRenderMessage => 'Failed to render AVIF';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Failed to load encrypted image';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Failed to load encrypted image: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'This image is too large to preview';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'Not enough memory to preview this image. Close other apps and retry.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Invalid or corrupted image format.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current of $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current of $total  ·  scanning…';
  }

  @override
  String get mediaViewerScanningLabel => 'Scanning…';

  @override
  String get mediaFileDeletedMessage => 'File deleted successfully';

  @override
  String get mediaFileDeleteFailedMessage => 'Failed to delete file';

  @override
  String get mediaFileRenamedMessage => 'File renamed successfully';

  @override
  String get aboutScreenTitle => 'About';

  @override
  String get couldNotOpenLinkMessage => 'Could not open link';

  @override
  String get fileManagerSettingsTitle => 'File Manager Settings';

  @override
  String get showMediaThumbnailsLabel => 'Show Media Thumbnails';

  @override
  String get showMediaThumbnailsDesc =>
      'Show image and video thumbnails in list view';

  @override
  String get showFileNamesLabel => 'Show File Names';

  @override
  String get showFileNamesDesc =>
      'Display text labels under items in grid layout';

  @override
  String get showBreadcrumbBarLabel => 'Show Breadcrumb Bar';

  @override
  String get showBreadcrumbBarDesc => 'Path navigation bar at top of browser';

  @override
  String get showStatsBarLabel => 'Show Stats Bar';

  @override
  String get showStatsBarDesc => 'File count and free space info banner';

  @override
  String get autoStartPlaylistModeLabel => 'Auto-start Playlist Mode';

  @override
  String get autoStartPlaylistModeDesc =>
      'Start in playlist mode when opening a media item';

  @override
  String get showPlaylistCarouselLabel => 'Show Playlist Carousel';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get playLabel => 'Play';

  @override
  String get emptyFolderTitle => 'Empty Folder';

  @override
  String get emptyFolderMessage =>
      'Use the Add action to create files or import from device.';

  @override
  String get noResultsTitle => 'No results';

  @override
  String noResultsForQueryMessage(String query) {
    return 'Nothing in this folder matches \"$query\".';
  }

  @override
  String get playlistScrollModeMenu => 'Playlist Scroll Mode';

  @override
  String get playlistScrollHorizontalLabel => 'Horizontal';

  @override
  String get playlistScrollVerticalPageLabel => 'Vertical Paged';

  @override
  String get playlistScrollVerticalContinuousLabel => 'Vertical Continuous';

  @override
  String get redoTooltip => 'Redo';

  @override
  String get autosavingLabel => 'Autosaving…';

  @override
  String get savingLabel => 'Saving…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Camera disconnected: $message';
  }

  @override
  String get unknownErrorFallback => 'unknown error';

  @override
  String get panoramaModeWide => 'Wide';

  @override
  String get panoramaStitching => 'Stitching…';

  @override
  String panoramaShotCount(int count) {
    return 'Shots: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor => 'Waiting for the motion sensor…';

  @override
  String get panoramaStartSphereHint => 'Tap the shutter, then aim at each dot';

  @override
  String get panoramaStartWideHint => 'Tap the shutter, then sweep smoothly';

  @override
  String get panoramaHoldStillHint => 'Hold still…';

  @override
  String get panoramaKeepVerticallyAlignedHint => 'Keep aligned vertically';

  @override
  String get panoramaKeepLevelHint => 'Keep the phone level';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Aim at a dot (or hold still to snap)';

  @override
  String get panoramaSlowDownHint => 'Slow down';

  @override
  String get panoramaAimAtDotHint => 'Aim at a dot';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Follow the line — tap $done when finished';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'This device has no motion sensor for panoramas';

  @override
  String get panoramaRearCameraRequiredError =>
      'Panoramas need the rear camera';

  @override
  String get panoramaNotEnoughPhotosError =>
      'Not enough photos. Keep sweeping a little longer.';

  @override
  String get panoramaStitchFailedError => 'Could not stitch the panorama';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Camera and microphone permissions required.';

  @override
  String cameraErrorMessage(String error) {
    return 'Camera error: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => 'Photo capture failed';

  @override
  String get cameraRecordingFailedMessage => 'Recording failed';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Recording failed: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'Recording was too short to save';

  @override
  String get cameraCouldNotSaveRecordingMessage => 'Could not save recording';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'Could not save capture. It is still available to retry.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'Not enough vault space. Free some up and retry.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'Could not save recording: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Application';

  @override
  String get aboutTagline => 'Free · Open Source · Offline Encrypted Vault';

  @override
  String get aboutVersionTitle => 'Version';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => 'What\'s New';

  @override
  String get aboutWhatsNewSubtitle => 'See recent changes and release notes';

  @override
  String get aboutPrivacySecurityTitle => 'Privacy & Security';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'No telemetry, decryption happens in memory';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'No telemetry, in-memory decryption, and what the system can still keep';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'No network access, decryption happens in memory';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Supported Formats';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt & LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Standard & hidden volumes, custom PIM, keyfiles, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker & BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'User passphrases and 48-digit numerical recovery key support';

  @override
  String get aboutDirectoryVaultsTitle => 'Directory Vaults';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM & SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 ciphers)';

  @override
  String get aboutVhdTitle => 'Virtual Hard Disks (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'BAT translation for fixed and dynamic expandable disk images';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Native Core Engine';

  @override
  String get aboutCompiledLibrariesTitle => 'Compiled C++ Libraries';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (ARMv8/x86 Hardware Crypto & SHA-2)\n• libavif & libgav1 (Native AVIF Image Decoder)\n• libarchive v3.8.9 (ZIP, 7-Zip, RAR & TAR Archive Engine)\n• ChaN FatFs v4.0.4 (FAT12/16/32 & exFAT)\n• Tuxera NTFS-3G & embedded mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR code scanning)\n• cJSON v1.7.18 (LUKS2 & Cryptomator metadata)';

  @override
  String get aboutCommunitySectionHeader => 'Community & Open Source';

  @override
  String get aboutReportIssueTitle => 'Report an Issue';

  @override
  String get aboutReportIssueSubtitle =>
      'Found a bug? Submit an issue on GitHub';

  @override
  String get reportIssueSheetTitle => 'Report an Issue';

  @override
  String get reportIssueSheetSubtitle =>
      'Pick the closest match — opens a pre-filled GitHub form';

  @override
  String get reportIssueBugTitle => 'Bug Report';

  @override
  String get reportIssueContainerTitle => 'Container / Vault Problem';

  @override
  String get reportIssueContainerSubtitle =>
      'Unlock, mount, or format-specific issue';

  @override
  String get reportIssueFeatureTitle => 'Feature Request';

  @override
  String get reportIssueOtherTitle => 'Something Else';

  @override
  String get reportIssueOtherSubtitle => 'Browse all templates on GitHub';

  @override
  String get aboutContributorsTitle => 'Contributors';

  @override
  String get aboutContributorsSubtitle =>
      'People who helped build VaultExplorer';

  @override
  String get aboutLicensesTitle => 'Open Source Licenses';

  @override
  String get aboutLicensesSubtitle => 'Third-party libraries used in this app';

  @override
  String get aboutFooterMadeWithLove => 'Made with ❤ for privacy.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — a free, open-source, offline vault for Android and desktop.\n\nStore passwords, notes, and files inside an encrypted container (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Copied a shareable link to your clipboard';

  @override
  String get aboutPrivacySheetTitle => 'Privacy & Data Security';

  @override
  String get aboutPrivacySheetSubtitle =>
      '100% offline, local memory security design';

  @override
  String get privacyPointNoNetworkTitle => 'No network access required';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer doesn\'t request the android.permission.INTERNET permission, so it can\'t use any network.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer has no analytics or telemetry. Media playback reaches the built-in player over a local-only connection on this computer that is protected by a random token.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'Decryption and re-encryption happen in memory. A few actions put readable data on this computer: exporting, opening a file in another app, and previewing a file from inside an archive. Archive previews use a private folder that only your account can open; it is emptied when you lock the vault or close the app. Large edits to CryFS vaults are held in memory or in an encrypted scratch file.';

  @override
  String get privacyPointSavedVaultsTitleDesktop => 'Saved vault list';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'The names, paths and unlock methods of vaults you choose to remember are kept in an encrypted file in your account\'s local application data folder, not in Documents or any synced folder. Turn on \"Don\'t save vault list\" in Settings to keep them in memory only. Older versions stored this list unencrypted in Documents; if that folder is synced to the cloud, delete the old containers_v2.json file there.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'What the system can still keep';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Anything you export, open in another app, mount or copy out leaves VaultExplorer\'s protection: the receiving app can keep a copy, and your operating system may keep recent-file lists, crash or memory dumps and installation traces. Use those actions only for what you need.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Decrypted in memory';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'Decryption and re-encryption happen in memory. The few operations that need a scratch file, such as recording video or exporting, keep it in private app storage and zero it when done.';

  @override
  String get privacyPointNoAnalyticsTitle => 'No analytics or telemetry';

  @override
  String get privacyPointNoAnalyticsBody =>
      'No crash reporting, usage tracking or third-party SDK collects data about you or your device.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'Secrets stay in the system credential store';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Remembered passwords and keys are stored with your operating system\'s credential protection (Windows DPAPI, or the Linux keyring), not in VaultExplorer\'s own files.';

  @override
  String get privacyPointKeystoreTitle => 'Secrets stay in Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Remembered passwords, patterns and cached derived keys are AES-GCM encrypted with a key in the Android Keystore (hardware-backed where supported).';

  @override
  String get privacyPointPosixTitle => 'POSIX Acceleration & Storage Access';

  @override
  String get privacyPointPosixBody =>
      'Directory vault files are read and written directly when possible, bypassing Android\'s slower SAF layer.';

  @override
  String get privacyPointScreenClipboardTitle =>
      'Screen & Clipboard Protection';

  @override
  String get privacyPointScreenClipboardBody =>
      'Task-switcher preview blocking, optional screenshot blocking (FLAG_SECURE), plus automatic corrupt clipboard sanitization upon window focus. Passwords copied from the Item Vault are marked sensitive on Android 13+ and auto-cleared 30 seconds later if untouched.';

  @override
  String get privacyPointMaskModeTitle => 'Mask Mode';

  @override
  String get privacyPointMaskModeBody =>
      'Optionally disguises the app as a working local file manager with a different icon and name. Hold the title for 2 seconds to reach your vault.';

  @override
  String get privacyPointExternalLinksTitle => 'External links open in browser';

  @override
  String get privacyPointExternalLinksBody =>
      'Links open in your default browser.';

  @override
  String get truncatedListingWarning =>
      'Showing first 50,000 items — this folder has more files.';

  @override
  String get masonryStyleLabel => 'Masonry Layout';

  @override
  String get masonryStyleRows => 'Justified rows';

  @override
  String get masonryStyleColumns => 'Columns';

  @override
  String get gridCornerStyleLabel => 'Thumbnail Corners';

  @override
  String get gridCornerRoundedLabel => 'Rounded';

  @override
  String get gridCornerSquareLabel => 'Square';

  @override
  String get gridSpacingLabel => 'Thumbnail Spacing';

  @override
  String get gridSpacingNone => 'None';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'Match grid cell size';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Auto size · $quality% quality';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size px · $quality% quality';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Toolbar Layout';

  @override
  String get listViewOptionsSectionHeader => 'List View Options';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Detailed List View Columns';

  @override
  String get galleryGridViewSectionHeader => 'Gallery Grid View';

  @override
  String get browserLayoutSectionHeader => 'Browser Layout';

  @override
  String get mediaViewerSectionHeader => 'Media Viewer';

  @override
  String get viewModeAction => 'View mode';

  @override
  String get sortAction => 'Sort';

  @override
  String get playMediaAction => 'Play media';

  @override
  String get libraryTabAlbums => 'Albums';

  @override
  String get libraryTabArtists => 'Artists';

  @override
  String get libraryTabGenres => 'Genres';

  @override
  String get libraryTabTracks => 'Tracks';

  @override
  String get libraryTabFolders => 'Folders';

  @override
  String get nowPlayingQueue => 'Queue';

  @override
  String get nowPlayingShuffle => 'Shuffle';

  @override
  String get nowPlayingRepeatOff => 'Repeat off';

  @override
  String get nowPlayingRepeatAll => 'Repeat all';

  @override
  String get nowPlayingRepeatOne => 'Repeat this track';

  @override
  String get nowPlayingOpenViewer => 'Open in media player';

  @override
  String get nowPlayingCollapse => 'Minimize player';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Search music';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio files so far',
      one: '1 audio file so far',
    );
    return 'Looking through folders... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Reading tags... $read of $total';
  }

  @override
  String get libraryScanStop => 'Stop';

  @override
  String get libraryEmptyTitle => 'No music found';

  @override
  String get libraryEmptyMessage =>
      'No audio files in this vault, or their folders couldn\'t be read.';

  @override
  String get libraryNoResults => 'Nothing matches your search';

  @override
  String get libraryUnknownArtist => 'Unknown artist';

  @override
  String get libraryUnknownAlbum => 'Unknown album';

  @override
  String get libraryUnknownGenre => 'Unknown genre';

  @override
  String get libraryVariousArtists => 'Various artists';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'Play';

  @override
  String get libraryShuffleAll => 'Shuffle';

  @override
  String get libraryMenuRescan => 'Scan for changes';

  @override
  String get libraryMenuRebuild => 'Re-read all tags';

  @override
  String get libraryMenuDeleteSaved => 'Delete saved index';

  @override
  String get libraryMenuDeleteSavedDone => 'Saved index deleted';

  @override
  String get libraryIncompleteNote =>
      'Some folders couldn\'t be read, so removed files may still be listed.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be read',
      one: '1 file could not be read',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'Sort';

  @override
  String get librarySortTitle => 'Title';

  @override
  String get librarySortArtist => 'Artist';

  @override
  String get librarySortYear => 'Year';

  @override
  String get librarySortRecentlyAdded => 'Recently added';

  @override
  String get librarySortName => 'Name';

  @override
  String get librarySortTrackCount => 'Number of tracks';

  @override
  String get librarySortLength => 'Length';

  @override
  String get librarySortReverse => 'Reverse order';

  @override
  String get musicModeAction => 'Music mode';

  @override
  String get musicModeMenuFolders => 'Music folders';

  @override
  String get musicModeMenuTurnOff => 'Turn off music mode';

  @override
  String get libraryStorageInVault => 'Index saved inside this vault';

  @override
  String get libraryStorageThisDevice => 'Index saved encrypted on this device';

  @override
  String get musicScopeMessage => 'Choose what music mode should include.';

  @override
  String get musicScopeAll => 'Everything in this location';

  @override
  String get musicScopeAllHint =>
      'Looks through every folder. Slower on large locations.';

  @override
  String get musicScopeChoose => 'Only some folders';

  @override
  String get musicScopeAddFolder => 'Add a folder';

  @override
  String get musicScopeNoFolders => 'No folders chosen yet';

  @override
  String get musicScopeStart => 'Start';

  @override
  String get musicScopePickerAdd => 'Add this folder';

  @override
  String get musicScopePickerEmpty => 'No subfolders here';

  @override
  String get musicScopePickerRoot => 'Top level';

  @override
  String get musicScopeRemoveFolder => 'Remove folder';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artists',
      one: '1 artist',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genres',
      one: '1 genre',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return 'Playing $_temp0 from $source. The rest are in other locations.';
  }

  @override
  String get musicCoverChoose => 'Choose a cover image';

  @override
  String get musicCoverRemove => 'Remove custom cover';

  @override
  String get musicCoverFailed => 'That image could not be used as a cover';

  @override
  String get musicMiniPrevious => 'Previous';

  @override
  String get musicMiniNext => 'Next';

  @override
  String get musicMiniPlay => 'Play';

  @override
  String get musicMiniPause => 'Pause';

  @override
  String get musicMiniStop => 'Stop playback';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free free / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Vol $volId · Mounted';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Drive usable capacity: $mb MB. Must not exceed this.';
  }

  @override
  String get unlockMethodManualPassword => 'Manual Password';

  @override
  String get unlockMethodRememberPassword => 'Remember Password';

  @override
  String get unlockMethodBiometrics => 'Biometric Unlock';

  @override
  String get unlockMethodPattern => 'Pattern Unlock';

  @override
  String get unlockMethodPin => 'PIN Unlock';

  @override
  String get unlockMethodSubtitlePassword => 'Type the password every time';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Stored securely in Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Use fingerprint or face to unlock';

  @override
  String get unlockMethodSubtitlePattern => 'Draw a pattern to unlock';

  @override
  String get unlockMethodSubtitlePin => 'Enter a PIN to unlock';

  @override
  String get videoDecoderUnavailableError =>
      'Video decoder unavailable — hardware codec contention';

  @override
  String get mediaStreamInitFailedError => 'Media stream initialization failed';

  @override
  String get invalidAvifImage => 'Invalid AVIF image';

  @override
  String get verbImport => 'Import';

  @override
  String get verbImported => 'Imported';

  @override
  String get verbExported => 'Exported';

  @override
  String get verbMoved => 'Moved';

  @override
  String get verbCopied => 'Copied';

  @override
  String get verbDeleted => 'Deleted';

  @override
  String get verbImporting => 'Importing';

  @override
  String get verbExporting => 'Exporting';

  @override
  String get verbMoving => 'Moving';

  @override
  String get verbCopying => 'Copying';

  @override
  String get verbDeleting => 'Deleting';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items $verb',
      one: '1 item $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count skipped';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count failed';
  }

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get fileOpCheckingSpace => 'Checking available space…';

  @override
  String get fileOpResolvingConflicts => 'Resolving conflicts…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'Not enough space — need $required, only $free free';
  }

  @override
  String get fileOpMoveFailed => 'Move failed';

  @override
  String get fileOpCopyFailed => 'Copy failed';

  @override
  String get fileOpDeleteFailed => 'Delete failed';

  @override
  String get fileOpDiskFull => 'Disk full';

  @override
  String get fileOpImporting => 'Importing…';

  @override
  String get fileOpExporting => 'Exporting…';

  @override
  String fileOpImportingName(String name) {
    return 'Importing $name…';
  }

  @override
  String fileOpExportingName(String name) {
    return 'Exporting $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return 'Moving $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'Copying $name…';
  }

  @override
  String get fileOpDeleting => 'Deleting…';

  @override
  String fileOpDeletingName(String name) {
    return 'Deleting $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items removed',
      one: '1 item removed',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'Search all subfolders…';

  @override
  String get deepSearchEnabledTooltip =>
      'Searching subfolders — tap for current folder only';

  @override
  String get deepSearchDisabledTooltip =>
      'Searching current folder — tap to search subfolders';

  @override
  String get filterAction => 'Filter';

  @override
  String get bookmarkAction => 'Bookmark';

  @override
  String get unbookmarkAction => 'Unbookmark';

  @override
  String get bookmarkSelectedAction => 'Bookmark selected';

  @override
  String get unbookmarkSelectedAction => 'Unbookmark selected';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bookmarked $count items',
      one: 'Bookmarked 1 item',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unbookmarked $count items',
      one: 'Unbookmarked 1 item',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Show Bookmark Bar';

  @override
  String get showBookmarkBarDesc =>
      'Display bookmarked items in a bookmark bar or sidebar';

  @override
  String get bookmarkBarSectionHeader => 'Bookmark Bar';

  @override
  String get noBookmarksYet => 'No items bookmarked yet';

  @override
  String get reorderBookmarksTitle => 'Rearrange Bookmarks';

  @override
  String get drawerBookmarksSectionTitle => 'Bookmarks';

  @override
  String get openAction => 'Open';

  @override
  String get bookmarkTargetMissing => 'The bookmarked item no longer exists';

  @override
  String get navBarVaultsLabel => 'Vaults';

  @override
  String get navBarToolsLabel => 'Tools';

  @override
  String get toolsSearchHint => 'Search tools…';

  @override
  String get toolsSectionContainerUtilities => 'Container Utilities';

  @override
  String get toolsSectionFileCryptography => 'File Cryptography';

  @override
  String get toolsSectionStorageDiagnostics => 'Storage & Diagnostics';

  @override
  String get toolContainerSplitterTitle => 'Split & Join';

  @override
  String get toolContainerSplitterSubtitle =>
      'Split a container into chunks, or rejoin them';

  @override
  String get toolContainerRepairTitle => 'Check & Repair';

  @override
  String get toolContainerRepairSubtitle => 'Diagnose vault issues';

  @override
  String get toolSingleFileCryptoTitle => 'Encrypt / Decrypt Files';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Protect one or more files without a full container';

  @override
  String get toolStorageAnalyzerTitle => 'Storage Analyzer';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'See what\'s taking up space in Local Storage or a mounted vault';

  @override
  String get toolDuplicateFinderTitle => 'Duplicate File Finder';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Find & remove byte-identical duplicate files';

  @override
  String get toolHashVerifierTitle => 'File Checksum & Hash Verifier';

  @override
  String get toolHashVerifierSubtitle =>
      'Verify large files weren\'t corrupted using MD5/SHA checksums';

  @override
  String get hashVerifierModeCompute => 'Compute';

  @override
  String get hashVerifierModeVerify => 'Verify';

  @override
  String get hashVerifierSelectSourceTitle => 'Select File Source';

  @override
  String get hashVerifierAlgorithmsLabel => 'Algorithms';

  @override
  String get hashVerifierNoAlgorithmSelected => 'Select at least one algorithm';

  @override
  String get hashVerifierFilesLabel => 'Files to Hash';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compute $count Hashes',
      one: 'Compute Hash',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'File $current of $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Cancelled.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files failed to hash',
      one: '1 file failed to hash',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'Copied to clipboard';

  @override
  String get hashVerifierExportManifestButton => 'Export as Manifest';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Manifest algorithm';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Saved to $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Load Manifest';

  @override
  String get hashVerifierChangeManifestButton => 'Change';

  @override
  String get hashVerifierManifestLabel => 'Manifest File';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'Add All Files From This Folder';

  @override
  String get hashVerifierAddFilesToVerifyButton => 'Add Files to Verify';

  @override
  String get hashVerifierVerifyAllButton => 'Verify All';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Verifying file $current of $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok matched, $mismatch mismatched, $missing missing';
  }

  @override
  String get hashVerifierStatusMatch => 'Match';

  @override
  String get hashVerifierStatusMismatch => 'Mismatch';

  @override
  String get hashVerifierStatusMissing => 'File not added';

  @override
  String get hashVerifierStatusPending => 'Not yet verified';

  @override
  String get hashVerifierExpectedLabel => 'Expected';

  @override
  String get hashVerifierActualLabel => 'Actual';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count extra files not listed in the manifest',
      one: '1 extra file not listed in the manifest',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Load a manifest file to begin';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'No checksum entries found in this file';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'Couldn\'t read manifest: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count files from the vault folder',
      one: 'Added 1 file from the vault folder',
      zero: 'No new files found',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Vault';

  @override
  String get hashVerifierVaultPickerLabel => 'Vault';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'No vaults are currently mounted';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Check Entire Vault';

  @override
  String get hashVerifierVaultScanningLabel => 'Scanning vault…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files discovered',
      one: '1 file discovered',
      zero: 'No files discovered yet',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'Check entire vault?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Start Check';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Checking $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => 'Vault Check Complete';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files checked',
      one: '1 file checked',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$size processed';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count successful',
      one: '1 successful',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
      one: '1 failed',
      zero: '0 failed',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Elapsed: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage => 'Vault check cancelled.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Vault check failed: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'New Check';

  @override
  String get hashVerifierVaultActionComputeTitle => 'Compute Entire Vault';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Verify Entire Vault';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Verifying a whole vault needs a manifest from inside a vault.';

  @override
  String get duplicateFinderTargetLabel => 'Target Vault';

  @override
  String get duplicateFinderTargetAllVaults => 'All Open Vaults';

  @override
  String get duplicateFinderStartScan => 'Start Scan';

  @override
  String get duplicateFinderCancelScan => 'Cancel Scan';

  @override
  String get duplicateFinderRescan => 'Rescan';

  @override
  String get duplicateFinderScanningStage1 =>
      'Stage 1: Indexing & size grouping...';

  @override
  String get duplicateFinderScanningStage2 =>
      'Stage 2: Checking partial file headers...';

  @override
  String get duplicateFinderScanningStage3 =>
      'Stage 3: Verifying full byte hashes...';

  @override
  String get duplicateFinderNoDuplicatesTitle => 'No Duplicate Files Found';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'No duplicates — all scanned files are unique.';

  @override
  String get duplicateFinderSelectRedundant => 'Select Redundant';

  @override
  String get duplicateFinderSelectAll => 'Select All';

  @override
  String get duplicateFinderOriginalLabel => 'Original';

  @override
  String get duplicateFinderDuplicateLabel => 'Duplicate';

  @override
  String get duplicateFinderConfirmDeleteTitle => 'Delete Duplicate Files?';

  @override
  String get duplicateFinderSearchHint =>
      'Search duplicates by filename or path...';

  @override
  String get toolNotImplementedYetMessage =>
      'Not available yet — coming in a future update.';

  @override
  String get splitJoinModeSplit => 'Split';

  @override
  String get splitJoinModeJoin => 'Join';

  @override
  String get splitSourceFileLabel => 'Source File';

  @override
  String get splitChunkSizeLabel => 'Chunk Size';

  @override
  String get splitChunkSizeCustomLabel => 'Custom size (MB)';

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
  String get splitChunkSizeCustom => 'Custom';

  @override
  String get splitContainerButton => 'Split Container';

  @override
  String get joinFirstPartLabel => 'First Part';

  @override
  String get joinOutputFileNameLabel => 'Output File Name';

  @override
  String get joinContainerButton => 'Join Files';

  @override
  String get chooseFileButton => 'Choose File';

  @override
  String get chooseFolderButton => 'Choose Folder';

  @override
  String get noFileSelectedLabel => 'No file selected';

  @override
  String get noFolderSelectedLabel => 'No folder selected';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'Container split successfully';

  @override
  String get joinContainerSuccessMessage => 'Files joined successfully';

  @override
  String get cryptoDirectionEncrypt => 'Encrypt';

  @override
  String get cryptoDirectionDecrypt => 'Decrypt';

  @override
  String get singleFileCryptoInputFileLabel => 'Input Files';

  @override
  String get singleFileCryptoCipherLabel => 'Cipher';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Delete original files after encryption';

  @override
  String get agePassphraseOnly =>
      'age files are protected by a passphrase only. Keyfiles can’t be used.';

  @override
  String get ageNotPassphraseError =>
      'This age file is encrypted to a public key, not a passphrase, so it can’t be opened here.';

  @override
  String get ageWorkFactorError =>
      'This age file’s password work factor is higher than this app supports.';

  @override
  String get qrBackupButton => 'Paper backup (QR / PDF)';

  @override
  String get qrBackupTitle => 'Paper backup';

  @override
  String get qrBackupHint =>
      'This code holds the encrypted file, not the passphrase. Save or print it, and keep the passphrase somewhere else.';

  @override
  String get qrBackupFailedError =>
      'Couldn’t make a QR code. A code holds about 1.9 KiB at most, so the file may be too large.';

  @override
  String get qrNotAgeError => 'That QR code doesn’t hold an age file.';

  @override
  String get cryptoAddTextButton => 'Add Text';

  @override
  String get cryptoPasteTextButton => 'Paste Text';

  @override
  String get cryptoTextFieldLabel => 'Text to encrypt';

  @override
  String get cryptoPasteFieldLabel => 'Encrypted text';

  @override
  String get cryptoTextNameLabel => 'Name';

  @override
  String get cryptoRemoveTextTooltip => 'Remove text';

  @override
  String get cryptoTextMemoryNote =>
      'Kept in memory. Only the encrypted result is saved.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items selected',
      one: '1 item selected',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Encrypt Text';

  @override
  String get cryptoDecryptTextButton => 'Decrypt Text';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encrypt $count Items',
      one: 'Encrypt 1 Item',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Decrypt $count Items',
      one: 'Decrypt 1 Item',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Show on screen, don’t save';

  @override
  String get cryptoDecryptAndShowButton => 'Decrypt and Show';

  @override
  String get cryptoEmptyTextError => 'Type or paste some text first.';

  @override
  String get cryptoNotArmoredError =>
      'That isn’t a whole age text block. Include both the BEGIN and END lines.';

  @override
  String get cryptoViewTooLargeError =>
      'Too large to show on screen. Turn off “Show on screen” to save it as a file.';

  @override
  String get cryptoCopiedMessage => 'Copied';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size of $max bytes: fits a paper backup';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size of $max bytes: too long for a paper backup';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'Opens in VaultExplorer only. Keyfiles can be used.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'AES Crypt format (.aes). Other AES Crypt apps can open it if you use no keyfiles.';

  @override
  String get cryptoCipherNoteAge =>
      'Standard age format: also opens with age, rage and other age tools. Can be printed as a paper backup.';

  @override
  String get paperBackupTitleLabel => 'Title';

  @override
  String get paperBackupNotesLabel => 'Notes';

  @override
  String get paperBackupClearTextWarning =>
      'Title and notes are printed unencrypted. Don’t put the secret or the passphrase there.';

  @override
  String get paperBackupDefaultTitle => 'Encrypted text backup';

  @override
  String get paperBackupCopyText => 'Copy Text';

  @override
  String get paperBackupSaveImage => 'Save PNG';

  @override
  String get paperBackupSavePdf => 'Save PDF';

  @override
  String get paperBackupPdfSaved => 'PDF saved';

  @override
  String get paperBackupInstructions =>
      'To recover: scan the code with VaultExplorer (Decrypt, then Scan QR code), or type the block below into a text file exactly as printed. Open it with your passphrase in VaultExplorer, or with the age tool: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encrypt $count Files',
      one: 'Encrypt File',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Decrypt $count Files',
      one: 'Decrypt File',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done — $count files processed',
      one: 'Done',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$succeeded of $total files processed — $failed failed';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Add Files';

  @override
  String get singleFileCryptoClearFilesButton => 'Clear';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files selected',
      one: '1 file selected',
      zero: 'No files selected',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'File $current of $total';
  }

  @override
  String get repairTargetStepTitle => 'Choose a Target';

  @override
  String get repairTargetUnmountedFileOption => 'Unmounted File';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Restore a backup header on a container you haven\'t opened';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Run a filesystem check on an already-open vault';

  @override
  String get repairNoMountedVolumes => 'No vaults are currently mounted';

  @override
  String get repairScanButton => 'Run Diagnostic Scan';

  @override
  String get repairDiagnosisHealthy => 'No issues found';

  @override
  String get repairDiagnosisHeaderCorrupted => 'Header Corrupted';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'Filesystem Dirty / Unclean Unmount';

  @override
  String get repairRestoreBackupHeaderButton => 'Restore Backup Header';

  @override
  String get repairRunFilesystemCheckButton => 'Run Filesystem Check & Fix';

  @override
  String get repairActionSucceededMessage => 'Repair completed successfully';

  @override
  String get repairActionFailedMessage => 'Repair action did not succeed';

  @override
  String get storageAnalyzerTargetLabel => 'Volume';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Nothing to Analyze';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Open Local Storage or mount a vault first.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$used of $total used';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'By File Type';

  @override
  String get storageAnalyzerScanningMessage => 'Scanning volume…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'Scan stopped after $count files — results may be incomplete.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'No files found';

  @override
  String get storageCategoryImages => 'Images';

  @override
  String get storageCategoryVideos => 'Videos';

  @override
  String get storageCategoryAudio => 'Audio';

  @override
  String get storageCategoryArchives => 'Archives';

  @override
  String get storageAnalyzerTabMap => 'Map';

  @override
  String get storageAnalyzerTabFolders => 'Folders';

  @override
  String get storageAnalyzerTabTypes => 'Types';

  @override
  String get storageAnalyzerTabCleanup => 'Cleanup';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free free';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Vault content: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files files · $size so far';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Some folders couldn\'t be fully read, so totals may be too low.';

  @override
  String get storageAnalyzerStaleNotice =>
      'This volume has changed since it was scanned.';

  @override
  String get storageAnalyzerUpOneLevel => 'Up one level';

  @override
  String get storageAnalyzerEmptyFolder => 'This folder is empty.';

  @override
  String get storageAnalyzerMapHint =>
      'Tap a folder to open it. Press and hold to select.';

  @override
  String get storageAnalyzerSortFiles => 'File count';

  @override
  String get storageAnalyzerAllTypes => 'All types';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'Largest files · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Suggestions';

  @override
  String get storageAnalyzerCleanupLarge => 'Large files';

  @override
  String get storageAnalyzerCleanupStale => 'Not modified in over a year';

  @override
  String get storageAnalyzerCleanupTemp => 'Temporary and junk files';

  @override
  String get storageAnalyzerCleanupEmpty => 'Empty folders';

  @override
  String get storageAnalyzerCleanupReview => 'Review';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Nothing obvious to clean up. This volume looks tidy.';

  @override
  String get storageAnalyzerBiggestFiles => 'Biggest files';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Browse the largest files on this volume';

  @override
  String get storageAnalyzerAllSuggestions => 'All suggestions';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count selected · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Permanently deletes the selected items and frees $size. Can\'t be undone.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Permanently deletes the selected items ($files files, including folder contents) and frees $size. Can\'t be undone.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return 'Freed $size';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return 'Deleted $deleted, but $failed couldn\'t be deleted. Freed $size.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'Nothing was deleted.';

  @override
  String get storageAnalyzerDeleteError =>
      'Couldn\'t delete the selected items.';

  @override
  String get storageAnalyzerRescanFolder => 'Rescan this folder';

  @override
  String get storageAnalyzerSelectAction => 'Select';

  @override
  String get storageAnalyzerSelectAllHere => 'Select all in this folder';

  @override
  String get storageAnalyzerOpenFolder => 'Open folder';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Keyfile & Passphrase Generator';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Generate passwords, and keyfiles';

  @override
  String get tabPassphrase => 'Passphrase';

  @override
  String get tabKeyfile => 'Keyfile';

  @override
  String get modeDiceware => 'Diceware Passphrase';

  @override
  String get modeCustomPassword => 'Custom Password';

  @override
  String get keyfileTypeBinary => 'Binary Keyfile (.key)';

  @override
  String get keyfileTypeImage => 'Noise Image Keyfile (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Passphrase copied to sensitive clipboard';

  @override
  String get copyFingerprintSuccess =>
      'SHA-256 fingerprint copied to clipboard';

  @override
  String get saveKeyfileToVault => 'Save to Mounted Vault';

  @override
  String get exportKeyfileToStorage => 'Export to Device Storage';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'No open vaults available. Please mount a vault first.';

  @override
  String get keyfileSelectDestinationVaultTitle => 'Select Destination Vault';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'Volume ID: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'Keyfile exported to $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'Keyfile saved to $vaultName: $path';
  }

  @override
  String get keyfileWriteFailedMessage => 'Failed to write keyfile to vault';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Error saving to vault: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Generated Secret';

  @override
  String get copyToClipboardTooltip => 'Copy to Clipboard';

  @override
  String get generateNewTooltip => 'Generate New';

  @override
  String get passphraseStrengthWeak => 'Weak';

  @override
  String get passphraseStrengthGood => 'Good';

  @override
  String get passphraseStrengthStrong => 'Strong';

  @override
  String get passphraseStrengthUnbreakable => 'Unbreakable';

  @override
  String get passphraseCrackTimeInstant => '< 1 second';

  @override
  String get passphraseCrackTimeShort => 'A few days / months';

  @override
  String get passphraseCrackTimeCenturies => 'Several centuries';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Millions of years';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Strength: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '$bits bits entropy';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Estimated crack time: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'EFF Diceware Options';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Word Count: $count words';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits bits';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count words';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Word Separator';

  @override
  String get dicewareSeparatorHyphen => 'Hyphen ( - )';

  @override
  String get dicewareSeparatorSpace => 'Space (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Underscore ( _ )';

  @override
  String get dicewareSeparatorDot => 'Dot ( . )';

  @override
  String get dicewareSeparatorSlash => 'Slash ( / )';

  @override
  String get dicewareWordCasingLabel => 'Word Casing';

  @override
  String get dicewareCasingLowercase => 'lowercase';

  @override
  String get dicewareCasingTitleCase => 'Title Case';

  @override
  String get dicewareCasingUppercase => 'UPPERCASE';

  @override
  String get dicewareAppendDigitLabel => 'Append Random Digit (0-9)';

  @override
  String get dicewareAppendSymbolLabel => 'Append Random Symbol (!@#\$%)';

  @override
  String get customPasswordOptionsTitle => 'Custom Password Options';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Length: $length characters';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length chars';
  }

  @override
  String get customPasswordUppercaseLabel => 'Uppercase Letters (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Lowercase Letters (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Numbers (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Symbols (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Exclude Ambiguous (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Binary Keyfile Size';

  @override
  String get keyfileImageResolutionTitle => 'Noise Image Resolution';

  @override
  String get keyfilePresetBytes64 => '64 Bytes (VeraCrypt Standard)';

  @override
  String get keyfilePresetBytes256 => '256 Bytes';

  @override
  String get keyfilePresetBytes2048 => '2 KB';

  @override
  String get keyfilePresetBytes64kb => '64 KB';

  @override
  String get keyfilePresetBytes1mb => '1 MB (Max Boundary)';

  @override
  String get keyfilePresetRes64 => '64 x 64 pixels (~16 KB)';

  @override
  String get keyfilePresetRes256 => '256 x 256 pixels (~256 KB)';

  @override
  String get keyfilePresetRes512 => '512 x 512 pixels (~1 MB)';

  @override
  String get keyfileGenerateNewTooltip => 'Generate New Keyfile';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Size: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'SHA-256 Fingerprint';

  @override
  String get keyfileCopyFingerprintTooltip => 'Copy Fingerprint';

  @override
  String get duplicateFinderNoVaultsTitle => 'No Mounted Vaults';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Mount at least one vault to scan for duplicates.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return 'Permanently delete $count duplicate file(s) ($size) from your vault(s)? Can\'t be undone.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => 'Delete Permanently';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return 'Successfully deleted $count duplicate file(s).';
  }

  @override
  String get duplicateFinderIntroTitle => '3-Stage Byte-Equal Finder';

  @override
  String get duplicateFinderStagesDescription =>
      '• Stage 1: Size Grouping (Instant metadata walk)\n• Stage 2: Partial Header Check (16 KB SHA-256 header)\n• Stage 3: Full Hash Verification (Exact SHA-256 byte match)';

  @override
  String get duplicateFinderScanningVaultFallback => 'Scanning vault...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Processing: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'Files scanned: $scanned | Duplicates found: $groups groups ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '$count Duplicate Groups Found';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies copies found • Save $saved storage space';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '$count vaults selected';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Group $groupIndex: $size ($count copies found)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Recoverable space: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'Preview File';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'Could not open file preview for $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Error previewing file: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '$count files selected';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$size to be freed';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Delete Selected ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Root Folder';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Select Files ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'Folder is empty';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'Select $count File(s)';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Select Folder ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'No subfolders here';

  @override
  String get vaultFolderPickerConfirmRootButton => 'Select Root Folder';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'Select \"$folderName\"';
  }

  @override
  String get singleFileCryptoSelectInputTitle => 'Select Input Files';

  @override
  String get singleFileCryptoFromDeviceTitle => 'From Device Storage';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Pick files from device using system file picker';

  @override
  String get singleFileCryptoFromVaultTitle => 'From Mounted Vault';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Pick files from an open encrypted container';

  @override
  String get singleFileCryptoSelectDestinationTitle =>
      'Select Destination Folder';

  @override
  String get singleFileCryptoDeviceFolderTitle => 'Device Storage Folder';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Save output to a folder on device storage';

  @override
  String get singleFileCryptoVaultFolderTitle => 'Mounted Vault Folder';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Save output inside an open encrypted container';

  @override
  String get toolsSectionBackupSync => 'Backup & Sync';

  @override
  String get toolVaultSyncTitle => 'Vault Sync';

  @override
  String get toolVaultSyncSubtitle =>
      'Compare two folders and copy over what\'s missing or newer';

  @override
  String get vaultSyncTapToSelect => 'Tap to select a storage & folder';

  @override
  String get vaultSyncSwapTooltip => 'Swap the two storages';

  @override
  String get vaultSyncIntroTitle => 'Compare Two Folders';

  @override
  String get vaultSyncCompareButton => 'Compare';

  @override
  String get vaultSyncComparingLabel => 'Comparing folders…';

  @override
  String get vaultSyncScanFailedTitle => 'Couldn\'t Read a Folder';

  @override
  String get vaultSyncScanFailedMessage =>
      'A vault folder couldn\'t be read, so the comparison stopped. Nothing was changed. Lock and unlock the vault, then compare again.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Folders scanned: $dirs | Differences found: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Already in Sync';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'All $count matching files are identical on both sides.';
  }

  @override
  String get vaultSyncRecompareButton => 'Compare Again';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '$count Differences Found';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count files already match on both sides';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count need review';
  }

  @override
  String get vaultSyncDirectionLabel => 'Sync Direction';

  @override
  String get vaultSyncDirectionTwoWay => 'Two-way';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Copies missing files and newer versions to the other side.';

  @override
  String get vaultSyncStatusConflict => 'Needs Review';

  @override
  String get vaultSyncStatusTypeMismatch => 'Type Mismatch';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'File on one side, folder on the other — resolve in the file browser';

  @override
  String get vaultSyncChangeActionTooltip => 'Change sync action';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count changes queued';
  }

  @override
  String get vaultSyncSyncNowButton => 'Sync Now';

  @override
  String get vaultSyncConfirmTitle => 'Start Sync?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Copies $count items ($bytes) between the two sides. Files with the same name are overwritten.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'Select $side Folder';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'The folders can\'t be the same or nested.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'Files copied out of a vault to $targets are stored unencrypted.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Encrypted vault';

  @override
  String get vaultSyncTargetKindDevice => 'Device storage · not encrypted';

  @override
  String get vaultSyncTargetKindProvider => 'Document provider · not encrypted';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Enable Local Storage access';

  @override
  String get vaultSyncNoStoragesTitle => 'No storage to sync yet';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Add a folder or provider with +, or mount a vault.';

  @override
  String get vaultSyncReadOnlyBadge => 'Read-only';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Read-only vault — can\'t copy files into it';

  @override
  String get vaultSyncSyncingButton => 'Syncing…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Not Enough Space';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'Not enough space on $side: need $required, $free free.';
  }

  @override
  String get removeMasterPasswordTitle => 'Remove Master Password';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Enter your current Master Password to confirm removal:';

  @override
  String get incorrectPassword => 'Incorrect password';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Remember Per-Folder Layout & Sort';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Save layout (list, grid, masonry) and sort order per folder';

  @override
  String get defaultFolderLayoutLabel => 'Default Folder Layout';

  @override
  String get fileInfoAction => 'Info';

  @override
  String get goToLocationAction => 'Go to location';

  @override
  String get copyPathAction => 'Copy path';

  @override
  String get automationTileTitle => 'Automation';

  @override
  String get automationTileSubtitle =>
      'Let automation unlock, lock, import, or export this vault';

  @override
  String get automationScreenTitle => 'Automation (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'Automation isn\'t available yet for USB-attached vaults.';

  @override
  String get automationThisVaultSectionHeader => 'This vault';

  @override
  String get automationAccessLabel => 'Automation access';

  @override
  String get automationPasswordSectionHeader => 'Automation password';

  @override
  String get automationPasswordStoredHint =>
      'A password is stored for unattended UNLOCK_VAULT. Save a new one to replace it, or save empty to clear it. Automation can also send a password in the broadcast.';

  @override
  String get automationPasswordNotStoredHint =>
      'Optional. Without one, automation must send a password with every UNLOCK_VAULT broadcast.';

  @override
  String get automationNewPasswordFieldLabel => 'New password';

  @override
  String get automationPasswordFieldLabel => 'Password';

  @override
  String get automationClearPasswordButton => 'Clear stored password';

  @override
  String get automationSavePasswordButton => 'Save password';

  @override
  String get automationTokenSectionHeader => 'API token';

  @override
  String get automationTokenDescription =>
      'Shared by all vaults with automation access. Sent back on every broadcast; a wrong or missing token is silently ignored.';

  @override
  String get automationRegenerateTokenButton => 'Regenerate token';

  @override
  String get automationRegenerateTokenDialogTitle => 'Regenerate token?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'Tasker profiles and MacroDroid macros using the current token silently stop working until you update them.';

  @override
  String get automationRegenerateConfirmLabel => 'Regenerate';

  @override
  String get automationTokenRegeneratedMessage => 'Token regenerated.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'Could not regenerate the token.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'Could not update automation settings.';

  @override
  String get automationSavePasswordFailedMessage =>
      'Could not save the automation password.';

  @override
  String get automationPasswordClearedMessage => 'Automation password cleared.';

  @override
  String get automationPasswordSavedMessage => 'Automation password saved.';

  @override
  String get automationConfigSectionHeader => 'Configuration strings';

  @override
  String get automationConfigIntro =>
      'Tap a value to copy it. In Tasker, use \"Send Intent\"; in MacroDroid, use \"Intent\" with Intent Type set to Broadcast. Activity or Service fail with \"unable to find explicit activity class\".';

  @override
  String get automationConfigPackageLabel => 'Package name';

  @override
  String get automationConfigClassLabel => 'Receiver class';

  @override
  String get automationConfigVaultUriLabel => 'This vault\'s URI';

  @override
  String get automationConfigActionsSectionHeader => 'Broadcast actions';

  @override
  String get automationActionUnlockLabel => 'Unlock vault';

  @override
  String get automationActionLockLabel => 'Lock vault';

  @override
  String get automationActionImportLabel => 'Import file';

  @override
  String get automationActionExportLabel => 'Export file';

  @override
  String get automationActionWipeLabel => 'Wipe file';

  @override
  String get automationActionEmergencyLockLabel => 'Emergency lock (Tier 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Emergency purge';

  @override
  String get automationTierOffLabel => 'Off';

  @override
  String get automationTierOffSubtitle => 'Automation cannot touch this vault';

  @override
  String get automationTierLifecycleLabel => 'Unlock / lock only';

  @override
  String get automationTierLifecycleSubtitle =>
      'Automation may unlock and lock this vault, nothing else';

  @override
  String get automationTierFullLabel =>
      'Unlock / lock + file import-export + sync';

  @override
  String get automationTierFullSubtitle =>
      'Automation can also sync folders and import or export files while this vault is unlocked';

  @override
  String get automationTutorialLinkLabel =>
      'Read the full step-by-step tutorial';

  @override
  String get showHiddenFilesLabel => 'Show Hidden Files';

  @override
  String get showHiddenFilesDesc => 'Display dotfiles and system folders';

  @override
  String get dontAskAgain => 'Don\'t ask again';

  @override
  String get deleteAfterImportLabel => 'Delete files after import';

  @override
  String get deleteAfterImportModeAsk => 'Ask every time';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Prompt whether to delete original files after importing';

  @override
  String get deleteAfterImportModeKeep => 'Keep originals (do not delete)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Never delete original files and do not ask';

  @override
  String get deleteAfterImportModeDelete => 'Delete originals automatically';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Automatically delete original files from device after import';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Delete files after import for this vault';

  @override
  String get deleteAfterImportInheritGlobal => 'Inherit global default';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Using global default: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Ask every time';

  @override
  String get deleteAfterImportVaultKeep => 'Always keep source files';

  @override
  String get deleteAfterImportVaultDelete => 'Always delete source files';

  @override
  String get wizardBackButton => 'Back';

  @override
  String get wizardNextButton => 'Next';

  @override
  String get wizardStepBasicInfoTitle => 'Basic Info';

  @override
  String get wizardStepReviewTitle => 'Review';

  @override
  String get wizardCreateTypePrompt => 'What would you like to create?';

  @override
  String get wizardChooseFormatPrompt => 'Choose a container format';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Encryption Details';

  @override
  String get wizardSummaryTitle => 'Summary';

  @override
  String get wizardSummaryPasswordLabel => 'Password';

  @override
  String get wizardPasswordSetValue => 'Set';

  @override
  String get wizardPasswordNotSetValue => 'Not set (using keyfiles)';

  @override
  String get wizardSummaryKeyfilesLabel => 'Keyfiles';

  @override
  String get wizardSummaryPimDefaultValue => 'Default';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'USB Drive';

  @override
  String get sectionKeyStorageIntegration => 'Key Storage & System Access';

  @override
  String get advancedOptionsTitle => 'Advanced Options';

  @override
  String get audioTrackTitle => 'Audio Track';

  @override
  String get noAudioTracksAvailable => 'No audio tracks available';

  @override
  String trackNumberLabel(int number) {
    return 'Track $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Subtitle $number';
  }

  @override
  String get offLabel => 'Off';

  @override
  String get externalSubtitlesLabel => 'External Subtitles (.srt/.vtt)';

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
  String get subtitlePositionBottom => 'Bottom';

  @override
  String get subtitlePositionLower => 'Lower';

  @override
  String get subtitlePositionCenter => 'Center';

  @override
  String get subtitlePositionTop => 'Top';

  @override
  String get editImageAction => 'Edit Image';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'This image format isn\'t supported for editing.';

  @override
  String get cropToolLabel => 'Crop';

  @override
  String get drawToolLabel => 'Draw';

  @override
  String get textToolLabel => 'Text';

  @override
  String get redactToolLabel => 'Redact';

  @override
  String get rotateRightTooltip => 'Rotate right';

  @override
  String get cropAspectFreeLabel => 'Free';

  @override
  String get cropAspectSquareLabel => 'Square';

  @override
  String get cropAspectOriginalLabel => 'Original';

  @override
  String get resetImageTooltip => 'Reset to original';

  @override
  String get resetImageConfirmTitle => 'Reset image?';

  @override
  String get resetImageConfirmMessage =>
      'Discards all crop and drawing changes from this session.';

  @override
  String get addTextAnnotationTitle => 'Add text';

  @override
  String get addTextAnnotationHint => 'Type something…';

  @override
  String get saveImageSheetTitle => 'Save changes';

  @override
  String get saveAsNewFileOption => 'Save as new file';

  @override
  String get overwriteOriginalOption => 'Overwrite original';

  @override
  String get newFileNameLabel => 'File name';

  @override
  String get imageEditorPngNoteMessage => 'Edited images are saved as PNG.';

  @override
  String get imageSavedMessage => 'Image saved';

  @override
  String imageSaveFailedMessage(String error) {
    return 'Couldn\'t save image: $error';
  }

  @override
  String get advancedRenameButton => 'Advanced';

  @override
  String get advancedRenameBatchTitle => 'Batch Rename';

  @override
  String get advancedRenameRulesTab => 'Rules';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Preview ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Search & Replace';

  @override
  String get advancedRenameFindTextLabel => 'Find text';

  @override
  String get advancedRenameFindTextHint => 'Enter text or pattern to match...';

  @override
  String get advancedRenameReplaceWithLabel => 'Replace with';

  @override
  String get advancedRenameReplaceWithHint => 'New text or variables...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Insert dynamic variable token';

  @override
  String get advancedRenameDateTimeTokens => 'DATE & TIME TOKENS';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Standard Date ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Year 4-digit ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Month ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'Day of month ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Time ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'DYNAMIC IDENTIFIERS';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'Unique UUID v4 ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Random Alphanumeric (8 chars)';

  @override
  String get advancedRenameRandomDigits => 'Random Digits (6 digits)';

  @override
  String get advancedRenameEmbeddedCounter => 'EMBEDDED COUNTER';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Padded Counter ($token)';
  }

  @override
  String get advancedRenameRegex => 'Regex';

  @override
  String get advancedRenameMatchCase => 'Match Case';

  @override
  String get advancedRenameAllOccurrences => 'All Occurrences';

  @override
  String get advancedRenameScopeFormatting => 'Scope & Formatting';

  @override
  String get advancedRenameApplyChangesTo => 'Apply changes to';

  @override
  String get advancedRenameFilename => 'Filename';

  @override
  String get advancedRenameExtension => 'Extension';

  @override
  String get advancedRenameBoth => 'Both';

  @override
  String get advancedRenameCaseTransformation => 'Case transformation';

  @override
  String get advancedRenameNoChange => 'No change';

  @override
  String get advancedRenameTitleCase => 'Title Case';

  @override
  String get advancedRenameCapitalize => 'Capitalize';

  @override
  String get advancedRenameSequentialCounter => 'Sequential Counter';

  @override
  String get advancedRenameCounterDescription =>
      'Append or prepend ordered numbers';

  @override
  String get advancedRenameSuffix => 'Suffix (end)';

  @override
  String get advancedRenamePrefix => 'Prefix (start)';

  @override
  String get advancedRenameStartAt => 'Start at';

  @override
  String get advancedRenameDigits => 'Digits';

  @override
  String get advancedRenameDigitsHint => 'e.g. 2 (01)';

  @override
  String get advancedRenameSeparator => 'Separator';

  @override
  String get advancedRenameSeparatorHint => '_ or -';

  @override
  String get advancedRenameLivePreview => 'Live Preview';

  @override
  String get advancedRenameDeselect => 'Deselect';

  @override
  String get advancedRenameSelectAll => 'Select All';

  @override
  String get advancedRenameNoFilesSelected => 'No files selected';

  @override
  String get advancedRenameNameConflictDetected => 'Name conflict detected';

  @override
  String get advancedRenameCheckPreviewToFix => 'Check the Preview tab to fix';

  @override
  String get advancedRenameReadyToRename => 'Ready to rename';

  @override
  String get advancedRenameErrorsDetected => 'Errors Detected';

  @override
  String advancedRenameApply(int count) {
    return 'Apply ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Name collision within batch.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'Collides with unselected file.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid ready to rename ($total total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid of $total ready';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return 'Renamed $succeeded items ($failed failed).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return 'Successfully renamed $count items.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'January|February|March|April|May|June|July|August|September|October|November|December';

  @override
  String get advancedRenameMonthsAbbr =>
      'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec';

  @override
  String get advancedRenameDaysFull =>
      'Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday';

  @override
  String get advancedRenameDaysAbbr => 'Mon|Tue|Wed|Thu|Fri|Sat|Sun';

  @override
  String get advancedRenameResolveConflicts =>
      'Resolve name conflicts before applying';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed of $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'Keyfiles & PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Stored with the automation password and used the same way for UNLOCK_VAULT, for VeraCrypt/LUKS vaults that need a keyfile or non-default PIM.';

  @override
  String get automationSavePimButton => 'Save PIM';

  @override
  String get automationCameraDescription =>
      'Lets automation trigger TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING for this vault. Off by default, even at Full access: a photo needs no on-screen indicator, so this is a separate opt-in.';

  @override
  String get automationOverlayPermissionTitle => 'Display over other apps';

  @override
  String get automationPimSavedMessage => 'PIM saved';

  @override
  String get automationActionImportFolderLabel => 'Import folder';

  @override
  String get automationActionExportFolderLabel => 'Export folder';

  @override
  String get automationActionTakePhotoLabel => 'Take photo';

  @override
  String get automationActionStartAudioRecordingLabel =>
      'Start audio recording';

  @override
  String get automationActionStopAudioRecordingLabel => 'Stop audio recording';

  @override
  String get filePropertiesSectionHeader => 'FILE PROPERTIES';

  @override
  String get fullPathLabel => 'Full Path';

  @override
  String get modifiedLabel => 'Modified';

  @override
  String get vaultLabel => 'Vault';

  @override
  String get mediaDimensionsSectionHeader => 'MEDIA & DIMENSIONS';

  @override
  String get resolutionLabel => 'Resolution';

  @override
  String get aspectRatioLabel => 'Aspect Ratio';

  @override
  String get formatLabel => 'Format';

  @override
  String get exifCameraDataSectionHeader => 'EXIF & CAMERA DATA';

  @override
  String get cameraLabel => 'Camera';

  @override
  String get lensLabel => 'Lens';

  @override
  String get dateTakenLabel => 'Date Taken';

  @override
  String get shutterSpeedLabel => 'Shutter Speed';

  @override
  String get apertureLabel => 'Aperture';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Focal Length';

  @override
  String get flashLabel => 'Flash';

  @override
  String get softwareLabel => 'Software';

  @override
  String get gpsLocationLabel => 'GPS Location';

  @override
  String get integrityChecksumSectionHeader => 'INTEGRITY & CHECKSUM';

  @override
  String get computingHashMessage => 'Computing hash…';

  @override
  String get copyDiagnosticsButton => 'Copy Diagnostics';

  @override
  String get hwAcceleratedBadge => 'HW ACCELERATED';

  @override
  String get swDecoderBadge => 'SW DECODER';

  @override
  String get videoDecoderHardwareSection => 'VIDEO DECODER & HARDWARE';

  @override
  String get decoderNameLabel => 'Decoder Name';

  @override
  String get accelerationLabel => 'Acceleration';

  @override
  String get hardwareGpuDirect => 'Hardware (GPU Direct)';

  @override
  String get softwareCpuFallback => 'Software (CPU Fallback)';

  @override
  String get unknownValue => 'Unknown';

  @override
  String get framerateLabel => 'Framerate';

  @override
  String get variableOrUnknown => 'Variable / Unknown';

  @override
  String get videoCodecLabel => 'Video Codec';

  @override
  String get autoDetected => 'Auto-detected';

  @override
  String get colorFormatLabel => 'Color Format';

  @override
  String get initLatencyLabel => 'Init Latency';

  @override
  String get audioEngineSection => 'AUDIO ENGINE';

  @override
  String get audioDecoderLabel => 'Audio Decoder';

  @override
  String get audioCodecLabel => 'Audio Codec';

  @override
  String get pipelineHealthSection => 'PIPELINE & HEALTH';

  @override
  String get playbackStateLabel => 'Playback State';

  @override
  String get decryptedBufferLabel => 'Decrypted Buffer';

  @override
  String secondsCached(String seconds) {
    return '$seconds s cached';
  }

  @override
  String get droppedFramesLabel => 'Dropped Frames';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames',
      one: '1 frame',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Source Storage';

  @override
  String directJniStreamSource(int volId) {
    return 'Direct C++ JNI Stream (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'Files';

  @override
  String get filesPermissionMessage =>
      'Allow access to browse files on your device.';

  @override
  String get filesEmptyMessage => 'This folder is empty.';

  @override
  String get filesDeleteFailed => 'Couldn\'t delete';

  @override
  String get toolHeaderBackupTitle => 'Header Backup';

  @override
  String get toolHeaderBackupSubtitle =>
      'Back up or restore container headers & vault configs';

  @override
  String get headerBackupModeExport => 'Save';

  @override
  String get headerBackupModeRestore => 'Restore';

  @override
  String get headerBackupPickExportTarget => 'Pick what you want to back up.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Pick what you want to restore a backup onto.';

  @override
  String get headerBackupTargetContainerSubtitle =>
      'VeraCrypt, LUKS1, or LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS, or Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'A container\'s header holds its key material. If it\'s lost (bad sectors, failed write), the data is unrecoverable even if intact. Folder vaults keep this in one small config file in the root. Store the backup separately from the container.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'Restoring overwrites the target\'s header (or config file) with the backup. The backup is verified for this format first, but check you\'ve picked the right target.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'This container isn\'t healthy ($diagnosis); the backup will carry the same problem. Run Check & Repair first, or back up anyway if this is your only chance.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Back up anyway';

  @override
  String get headerBackupExportHeader => 'Export header';

  @override
  String get headerBackupSavedBanner =>
      'Backup saved. Store it separately from the container.';

  @override
  String get headerBackupSaveBackupFile => 'Save backup file';

  @override
  String get headerBackupPickBackupFile => 'Pick backup file';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'This backup is for a folder vault, but the target is a container file.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'This backup is for a container file, but the target is a folder vault.';

  @override
  String get headerBackupRestoredSuccess => 'Header restored.';

  @override
  String get headerBackupRestore => 'Restore';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'backed up $date';
  }

  @override
  String get headerBackupLogIdle => 'Console log output remains idle...';

  @override
  String get compositeCreateScreenTitle => 'Create Composite Container';

  @override
  String get compositeProcessingStatus => 'Processing…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'Carrier Files ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Add Carrier Files';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Pick images, videos, audio, or documents';

  @override
  String get compositeBrowseButtonLabel => 'Browse';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • Allocatable: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Analyzing…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Total Usable Capacity';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Distributed across $count files (aligned to 512B sectors)';
  }

  @override
  String get compositePimFieldLabel => 'PIM (Personal Iteration Multiplier)';

  @override
  String get compositeRememberContainerTitle => 'Remember this container';

  @override
  String get compositeRememberContainerSubtitle =>
      'Pin it to the dashboard to skip re-picking these files. Which files are linked is stored encrypted on this device.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Encryption & Filesystem';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Encryption Algorithm';

  @override
  String get compositeHashAlgorithmLabel => 'Hash Algorithm (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Filesystem Type';

  @override
  String get compositeQuickFormatTitle => 'Quick Format';

  @override
  String get compositeQuickFormatSubtitle =>
      'Skips zero-filling carrier allocated space';

  @override
  String get compositeCreateContainerButton => 'Create Container';

  @override
  String get compositeCreateSuccessMessage =>
      'Composite Container Created Successfully!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Composite Container ($count files)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'Already have a composite container? Unlock & Mount';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Composite ($count carriers)';
  }

  @override
  String get compositeBadgeSingleCarrier => 'Composite Carrier (1 selected)';

  @override
  String get compositeBadgeDefault => 'Composite Container';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Composite carrier detected. All carrier files are needed to unlock.';

  @override
  String get compositeCarriersMissingTitle => 'Composite Carriers Missing';

  @override
  String get compositeCarriersMissingExplanation =>
      'One or more carrier files were moved or are inaccessible.';

  @override
  String get compositeRelocateCarriersButton => 'Relocate Carrier Files';

  @override
  String get generateStrongPasswordTooltip => 'Generate strong password';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB (default)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'Hidden volume parameters are set in the next step.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'A hidden volume lives in the outer volume\'s free space. Its password and keyfiles MUST differ from the outer volume\'s.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Hidden Volume Credentials';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Hidden Volume Size & Format';

  @override
  String get shareSheetIntegrationTitle => 'Share Sheet Integration';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Let other apps share files into a vault via Android\'s Share menu.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'Couldn\'t update Share Sheet Integration.';

  @override
  String get autoLockOnShareImportTitle => 'Auto-Lock After Share Import';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Re-lock a vault that was unlocked only to import a shared file';

  @override
  String get shareImportExpiredMessage =>
      'Nothing to import -- the share request expired.';

  @override
  String get sharedFileDefaultDisplayName => 'Shared file';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count files into $destination',
      one: 'Importing 1 file into $destination',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count files to $destination',
      one: 'Saved 1 file to $destination',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage => 'Couldn\'t save the shared file.';

  @override
  String get saveToVaultTitle => 'Save to Vault';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'No vaults yet. Add one from the dashboard first.';

  @override
  String get vaultStatusUnlocked => 'Unlocked';

  @override
  String get vaultStatusLocked => 'Locked';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Stealth & Capacity';

  @override
  String get compositeCarrierGrowthSliderTitle => 'Carrier File Growth';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent% per file';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ultra Stealth (~5%): Files barely expand. Completely indistinguishable from natural camera sensor variance.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Recommended (~10%): Balances stealth with good usable vault capacity.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'High Capacity (~20%+): Maximizes vault space, but carrier files expand noticeably.';

  @override
  String get emergencyPanicTitle => 'Emergency Panic & Duress';

  @override
  String get emergencyPanicSubtitle =>
      'Panic triggers, Quick Settings tile, PanicKit, and duress unlock';

  @override
  String get sectionPanicTiers => 'Panic Purge Level';

  @override
  String get panicTierSessionLabel => 'Level 1: Session Purge';

  @override
  String get panicTierSessionSubtitle =>
      'Unmount vaults, zero memory, purge remembered passwords';

  @override
  String get panicTierCredentialLabel => 'Level 2: Credential Purge';

  @override
  String get panicTierCredentialSubtitle =>
      'Wipe vault list, reset master lock and settings, purge Keystore';

  @override
  String get panicTierNuclearLabel => 'Level 3: Nuclear Wipe';

  @override
  String get panicTierNuclearSubtitle =>
      'Zero-fill and shred all app storage, then request uninstall';

  @override
  String get panicQuickTileTitle => 'Quick Settings Tile';

  @override
  String get panicQuickTileSubtitle =>
      'Arm the system Quick Settings tile to immediately trigger the configured panic level';

  @override
  String get triggerPanicNowTitle => 'Trigger Panic Now';

  @override
  String get triggerPanicNowSubtitle =>
      'Immediately execute the configured panic purge level';

  @override
  String get triggerPanicConfirmTitle => 'Trigger Emergency Panic?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Runs $tier immediately. Open containers and credentials are purged per this level.';
  }

  @override
  String get triggerPanicButton => 'Trigger Panic';

  @override
  String get sectionPanicBootTrigger => 'Wipe on Reboot';

  @override
  String get panicBootTriggerLevelLabel => 'Level to Run on Reboot';

  @override
  String get panicBootTriggerArmTitle => 'Arm for Next Boot';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Armed — $tier runs on the next boot, then disarms';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Off — rebooting this device behaves normally';

  @override
  String get panicBootTriggerConfirmTitle => 'Arm Wipe on Reboot?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'On the next boot — including a normal restart or automatic update — $tier runs automatically before you open the app. It fires once, then disarms.';
  }

  @override
  String get panicBootTriggerArmButton => 'Arm';

  @override
  String get panicBootTriggerArmedSuccessMessage => 'Boot trigger armed';

  @override
  String get panicBootTriggerDisarmedSuccessMessage => 'Boot trigger disarmed';

  @override
  String get sectionPanicKit => 'PanicKit Responder';

  @override
  String get panicKitEnableSubtitle =>
      'Let paired panic apps (e.g. Ripple, Wasted) trigger panic';

  @override
  String get panicKitEnforcePairingTitle => 'Enforce App Pairing';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Verify package identity and SHA-256 certificate digest on every trigger';

  @override
  String get panicKitPairedAppLabel => 'Paired Trigger App';

  @override
  String get panicKitNoAppPaired => 'No trigger app paired';

  @override
  String get panicKitUnpairButton => 'Unpair';

  @override
  String get panicKitUnpairSuccess => 'PanicKit trigger unpaired';

  @override
  String get sectionDuressUnlock => 'Master Lock Duress';

  @override
  String get duressPasswordTitle => 'Duress Password';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Active — entering this password on the lock screen triggers duress';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Enter a distinct password on the lock screen to trigger emergency actions';

  @override
  String get removeDuressPasswordButton => 'Remove Duress Password';

  @override
  String get duressPasswordSetSuccess => 'Duress password configured';

  @override
  String get duressPasswordRemovedSuccess => 'Duress password removed';

  @override
  String get duressPinConfiguredTitle => 'Duress PIN';

  @override
  String get duressPinConfiguredSubtitle =>
      'Active — entering this PIN on the keypad triggers duress';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Enter a distinct PIN on the keypad to trigger emergency actions';

  @override
  String get removeDuressPinButton => 'Remove Duress PIN';

  @override
  String get duressPinSetSuccess => 'Duress PIN configured';

  @override
  String get duressPinRemovedSuccess => 'Duress PIN removed';

  @override
  String get duressPatternTitle => 'Duress Pattern';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Active — drawing this pattern triggers duress';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Draw a distinct pattern on the lock screen to trigger emergency actions';

  @override
  String get removeDuressPatternButton => 'Remove Duress Pattern';

  @override
  String get duressPatternSetSuccess => 'Duress pattern configured';

  @override
  String get duressPatternRemovedSuccess => 'Duress pattern removed';

  @override
  String get duressMatchesMasterPasswordError =>
      'Duress password cannot match master password';

  @override
  String get duressMatchesMasterPinError => 'Cannot match master PIN';

  @override
  String get duressMatchesMasterPatternError => 'Cannot match master pattern';

  @override
  String get masterMatchesDuressPasswordError =>
      'Master password cannot match duress password';

  @override
  String get masterMatchesDuressPinError => 'Cannot match duress PIN';

  @override
  String get masterMatchesDuressPatternError => 'Cannot match duress pattern';

  @override
  String get toolCompositeContainerTitle => 'Composite Container';

  @override
  String get toolCompositeContainerSubtitle =>
      'Embed and mount an encrypted vault across multiple media files';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'Password change is not supported for composite containers';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'No carrier files found for composite container';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Incorrect credentials or carrier set mismatch';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Incorrect credentials or invalid container';

  @override
  String get repairTargetFolderVaultOption => 'Folder Vault';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS, or Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'No problems found -- every file\'s contents verified.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'No structural problems. Run a deep scan with the password to verify file contents too.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issues found',
      one: '1 issue found',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (structure only -- run a deep scan for a full content check)';

  @override
  String get repairDeepScanWithPasswordButton => 'Deep scan with password';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Repair summary: $fixed fixed, $recovered recovered to /LOST+FOUND, $removed cleaned up.';
  }

  @override
  String get repairAndRecoverVaultButton => 'Repair & Recover Vault';

  @override
  String get repairScanAgainButton => 'Scan again';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Panic purge completed ($count locked).';
  }

  @override
  String get usbPermissionRequiredError => 'USB permission required';

  @override
  String get logcatScrollToBottomTooltip => 'Scroll to bottom';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'Allocatable space is too small (minimum 300 KB required)';

  @override
  String get compositeInitializingStatusMessage =>
      'Initializing composite VeraCrypt volume…';

  @override
  String get compositeCreationFailedError =>
      'Failed creating composite container';

  @override
  String get compositeSelectCarriersFirstError =>
      'Please select carrier files first';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Password or keyfile is required';

  @override
  String get compositeMountingStatusMessage => 'Mounting composite volume…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Authentication failed or carrier set mismatch';

  @override
  String get layoutModeColumnedList => 'Columned List';

  @override
  String get longFileNameDisplayLabel => 'Long File Names';

  @override
  String get longFileNameEllipsizeStartLabel => 'Ellipsize start';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Trims the start of long names; the end and extension stay visible.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'Ellipsize middle';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Trims the middle of long names; the start and extension stay visible.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Ellipsize end';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Trims the end of long names; the start stays visible.';

  @override
  String get longFileNameMarqueeLabel => 'Scroll (marquee)';

  @override
  String get longFileNameMarqueeDesc => 'Scrolls the full name back and forth.';

  @override
  String get showItemActionsMenuLabel => 'Show 3-Dot Item Menus';

  @override
  String get showItemActionsMenuDesc =>
      'Show a 3-dot menu on files and folders in list, grid and masonry views';

  @override
  String get gridAspectRatioLabel => 'Grid Aspect Ratio';

  @override
  String get gridAspectSquareLabel => '1:1 (Square)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (Landscape)';

  @override
  String get gridAspectPortraitLabel => '9:16 (Portrait)';

  @override
  String get autoHideAppBarLabel => 'Auto-hide app bar on scroll';

  @override
  String get autoHideAppBarDesc => 'Hide the top bar when scrolling down';

  @override
  String get autoHideToolbarLabel => 'Auto-hide toolbar on scroll';

  @override
  String get autoHideToolbarDesc =>
      'Hide the bottom toolbar when scrolling down';

  @override
  String get autoHideBreadcrumbBarLabel => 'Auto-hide breadcrumb bar on scroll';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Hide the path bar when scrolling down';

  @override
  String get useFabForToolbarLabel => 'Use floating button for toolbar';

  @override
  String get useFabForToolbarDesc =>
      'Replace the bottom bar with a floating button';

  @override
  String get bottomSelectionBarLabel => 'Show selection bar at bottom';

  @override
  String get bottomSelectionBarDesc =>
      'Display the selection toolbar at the bottom instead of the top';

  @override
  String get clipboardFabTapToPaste => 'Tap to paste, hold for details';

  @override
  String get storageLocationsTitle => 'Storage Locations';

  @override
  String get addStorageLocationTitle => 'Add Storage Location';

  @override
  String get renameStorageLocationTitle => 'Rename Location';

  @override
  String get removeStorageLocationTitle => 'Remove Location';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'Remove \"$name\" from storage locations? Its files aren\'t deleted.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'This is the app\'s own vault storage and can\'t be added as an external location. Open it from your vault list.';

  @override
  String get internalStorageSubtitle => 'Internal Storage';

  @override
  String get mediaViewerActionPlayPause => 'Play / Pause';

  @override
  String get mediaViewerActionPlaybackMode => 'Playback Mode';

  @override
  String get mediaViewerActionBookmark => 'Bookmark';

  @override
  String get mediaViewerActionDiagnostics => 'Diagnostics';

  @override
  String get mediaViewerCustomizeControls => 'Customize Controls...';

  @override
  String get mediaPlayerControlsTitle => 'Media Player Controls';

  @override
  String get resumePlaybackTitle => 'Resume playback';

  @override
  String get resumePlaybackAskEveryTime => 'Ask every time';

  @override
  String get resumePlaybackNever => 'Never';

  @override
  String get resumePlaybackAlways => 'Always';

  @override
  String get resumePlaybackPromptTitle => 'Resume playback?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'Continue from $position?';
  }

  @override
  String get resumePlaybackStartOver => 'Start over';

  @override
  String get resumePlaybackResume => 'Resume';

  @override
  String get pictureInPictureTitle => 'Automatic picture-in-picture';

  @override
  String get pictureInPictureAction => 'Picture-in-picture';

  @override
  String get mediaViewerActionLockControls => 'Lock controls';

  @override
  String get mediaViewerHoldToUnlock => 'Hold to unlock';

  @override
  String get keepAudioPlayingTitle => 'Keep audio playing after closing';

  @override
  String get mediaControlsResetSuccess => 'Media controls reset to defaults';

  @override
  String get playbackAndDisplayHeader => 'Playback & Display';

  @override
  String get showProgressBarTitle => 'Show Progress Bar (Scrubber)';

  @override
  String get scrubPreviewStyleTitle => 'Scrub Preview Style';

  @override
  String get scrubPreviewMiniBoxLabel => 'Mini box';

  @override
  String get scrubPreviewMiniBoxDesc => 'Small thumbnail above the seekbar';

  @override
  String get scrubPreviewFullscreenLabel => 'Fullscreen';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Large frame fills the screen while you drag the seekbar';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Show Transport Controls on Photos';

  @override
  String get statusBadgeTitle => 'Status Badge';

  @override
  String get statusBadgeSubtitle =>
      'Shows the slideshow countdown while a slideshow is playing';

  @override
  String get topBarActionsHeader => 'Top Bar Actions';

  @override
  String get topBarActionsEmptyHint => 'Drag actions here to pin to Top Bar';

  @override
  String get bottomDockActionsHeader => 'Bottom Dock Actions';

  @override
  String get bottomDockActionsEmptyHint =>
      'Drag actions here to pin to Bottom Dock';

  @override
  String get moreMenuActionsHeader => 'More Menu (•••) Actions';

  @override
  String get moreMenuActionsEmptyHint =>
      'Drag actions here for Top Bar dropdown menu';

  @override
  String get advancedSettingsActionsHeader =>
      'Advanced Settings Actions (Overflow)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Drag actions here for Advanced Settings sheet';

  @override
  String get moveToAdvancedSettingsTooltip => 'Move to Advanced Settings';

  @override
  String get vaultsSectionTitle => 'Vaults';

  @override
  String get lockVaultTooltip => 'Lock vault';

  @override
  String get lockAllVaultsTitle => 'Lock all';

  @override
  String get contentsLabel => 'Contents';

  @override
  String get totalSizeLabel => 'Total Size';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Calculating…';

  @override
  String get videoGesturesHeader => 'Video Gestures & Zoom';

  @override
  String get swipeToSeekTitle => 'Swipe to Seek';

  @override
  String get swipeToDismissTitle => 'Swipe to Dismiss';

  @override
  String get edgeSwipeBrightnessTitle => 'Brightness Swipe Gesture';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Swipe near the left edge to adjust screen brightness';

  @override
  String get edgeSwipeVolumeTitle => 'Volume Swipe Gesture';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Swipe near the right edge to adjust volume';

  @override
  String get edgeSwipeHudTitle => 'Show Gesture Indicator';

  @override
  String get edgeSwipeWidthTitle => 'Edge Zone Width';

  @override
  String get pinchZoomOutTitle => 'Allow Zoom Out';

  @override
  String get minZoomTitle => 'Minimum Zoom Level';

  @override
  String get holdSpeedMultiplierTitle => 'Hold-to-Fast-Forward Speed';

  @override
  String get defaultAspectRatioTitle => 'Default Aspect Ratio';

  @override
  String get aspectRatioModeLabel => 'Aspect Ratio';

  @override
  String get aspectRatioBestFit => 'Best Fit';

  @override
  String get aspectRatioFill => 'Fill';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'Centre';

  @override
  String get autoSyncMenuAction => 'Auto-sync…';

  @override
  String get autoSyncSheetTitle => 'Auto-sync';

  @override
  String get autoSyncSheetIntro =>
      'Keeps this folder and another in sync. If a file changed on both sides, both versions are kept unless you choose otherwise.';

  @override
  String get autoSyncTargetSection => 'Sync with';

  @override
  String get autoSyncChooseFolder => 'Choose a folder';

  @override
  String get autoSyncTargetNotSetHere =>
      'This rule was set up on another device. Choose the folder to use here.';

  @override
  String get autoSyncPickerSideLabel => 'Sync Target';

  @override
  String get autoSyncDirectionSection => 'Direction';

  @override
  String get autoSyncDirectionTwoWay => 'Both ways';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'Changes on either side are copied to the other.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Vault to folder';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Backup: the folder follows the vault. Changes in the folder aren\'t copied back.';

  @override
  String get autoSyncDirectionTargetToVault => 'Folder to vault';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Import: the vault follows the folder. Changes in the vault aren\'t copied back.';

  @override
  String get autoSyncConflictSection => 'If both sides changed a file';

  @override
  String get autoSyncConflictKeepBoth => 'Keep both versions';

  @override
  String get autoSyncConflictKeepBothHint =>
      'The other version is kept as a renamed copy on both sides.';

  @override
  String get autoSyncConflictKeepNewer => 'Keep the newer one';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Keeps both when it can\'t tell which is newer.';

  @override
  String get autoSyncConflictVaultWins => 'Vault version wins';

  @override
  String get autoSyncConflictVaultWinsHint =>
      'The folder\'s version is replaced.';

  @override
  String get autoSyncConflictTargetWins => 'Folder version wins';

  @override
  String get autoSyncConflictTargetWinsHint =>
      'The vault\'s version is replaced.';

  @override
  String get autoSyncOptionsSection => 'Options';

  @override
  String get autoSyncOnUnlockTitle => 'Sync when the vault is unlocked';

  @override
  String get autoSyncLiveTitle => 'Keep in sync while unlocked';

  @override
  String get autoSyncLiveSubtitle =>
      'Checks for changes periodically while the vault is open. Not every change is noticed instantly.';

  @override
  String get autoSyncDeleteTitle => 'Copy deletions too';

  @override
  String get autoSyncDeleteSubtitle =>
      'Deleting a file on one side deletes it on the other. Deletions pause if a folder looks unexpectedly empty.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Delete source files after import';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Folder-to-vault only. A source file is deleted after the vault copy is committed and its SHA-256 matches.';

  @override
  String get autoSyncIgnoreLabel => 'Skip files and folders matching';

  @override
  String get autoSyncIgnoreHelper =>
      'One pattern per line: *.tmp matches names anywhere; node_modules skips that folder anywhere; Projects/old skips that path from the sync root.';

  @override
  String get autoSyncNeverSynced => 'Not synced yet';

  @override
  String autoSyncLastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied copied · $deleted deleted · $kept conflicts kept';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'Files that couldn\'t be synced: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Deletions paused: a folder looked unexpectedly empty or too many files would be deleted.';

  @override
  String get autoSyncReportIncomplete =>
      'Part of a folder couldn\'t be read, so those files were left alone.';

  @override
  String get autoSyncSyncNow => 'Sync now';

  @override
  String get autoSyncRemove => 'Remove auto-sync';

  @override
  String get autoSyncRemoveTitle => 'Remove auto-sync?';

  @override
  String get autoSyncRemoveMessage =>
      'Syncing stops for this folder. The files in both folders stay as they are.';

  @override
  String get autoSyncSaved => 'Auto-sync saved';

  @override
  String get autoSyncStarted => 'Sync started';

  @override
  String get autoSyncRemoved => 'Auto-sync removed';

  @override
  String get autoSyncSaveFailed => 'Couldn\'t save the auto-sync settings';

  @override
  String get autoSyncUnavailable =>
      'Sync isn\'t available for this vault right now.';

  @override
  String get autoSyncProblemNoTarget => 'Choose a folder to sync with.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'The sync folder can\'t be inside this folder or contain it.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'This folder, or one above or inside it, already has auto-sync.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'This folder holds a vault\'s encrypted data. Unlock that vault and pick it from the vault list.';

  @override
  String get autoSyncReadOnlyNotice =>
      'This vault is read-only, so auto-sync can\'t be saved.';

  @override
  String get autoSyncConfigUnreadable =>
      'This vault\'s auto-sync settings couldn\'t be read.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Syncing with $target · $done of $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Some folders didn\'t fully sync. See a folder\'s Auto-sync settings for details.';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder didn\'t fully sync';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Folders not fully synced: $count';
  }

  @override
  String get autoSyncReviewAction => 'Review';

  @override
  String get autoSyncNotificationTitle => 'Syncing folders';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done of $total files';
  }

  @override
  String get quickCaptureSettingsTitle => 'Quick Capture';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Quick Settings tile and home screen shortcut for capturing straight to a vault';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Opens the camera straight from Quick Settings, with no PIN or pattern prompt. You still choose and unlock a vault before saving.';

  @override
  String get quickCaptureAddShortcutTitle => 'Add to Home Screen';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Pin a Quick Capture icon to your home screen, if your launcher supports it';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Requested — check your home screen';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Your launcher doesn\'t support pinning shortcuts';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return 'Saved $name to $destination';
  }

  @override
  String get appLockBehaviorTitle => 'App Lock Behavior';

  @override
  String get lockAppOnScreenOffTitle => 'Lock App on Screen Off';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Show the lock screen as soon as the screen turns off';

  @override
  String get settingsHubStorageSubtitle =>
      'Storage access, background service & share sheet';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Auto-open, thumbnails & file associations';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Settings backup, debug logs & logcat';

  @override
  String get toolPasswordInterchangeTitle => 'Import / Export Passwords';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Move logins and notes to or from KeePass, Bitwarden & more';

  @override
  String get toolsSectionPasswordManager => 'Password Manager';

  @override
  String get passwordInterchangeExportTab => 'Export';

  @override
  String get passwordInterchangeImportTab => 'Import';

  @override
  String get passwordInterchangeSourceHeader => 'From';

  @override
  String get passwordInterchangeChooseFolder => 'Choose a vault folder';

  @override
  String get passwordInterchangeIncludeSubfolders => 'Include subfolders';

  @override
  String get passwordInterchangeFormatLabel => 'File format';

  @override
  String get passwordInterchangeConfirmPassword => 'Confirm password';

  @override
  String get passwordInterchangePasswordsDontMatch => 'Passwords don\'t match';

  @override
  String get passwordInterchangeRunExport => 'Export';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items ready to export',
      one: '1 item ready to export',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Save to device…';

  @override
  String get passwordInterchangeSaved => 'Saved.';

  @override
  String get passwordInterchangeFileHeader => 'File';

  @override
  String get passwordInterchangeChooseFile => 'Choose a file…';

  @override
  String get passwordInterchangeReadFile => 'Read file';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count items',
      one: 'Found 1 item',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Select all';

  @override
  String get passwordInterchangeSelectNone => 'Select none';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows could not be read',
      one: '1 row could not be read',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Save into';

  @override
  String get passwordInterchangeMirrorFolders => 'Recreate folders';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count items',
      one: 'Import 1 item',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count items',
      one: 'Imported 1 item',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items were skipped',
      one: '1 item was skipped',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Inactivity lock: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Locks after $duration of inactivity (resets while using the app)';
  }

  @override
  String get badgeExperimental => 'Experimental';

  @override
  String get createCompositeHintPrompt =>
      'Hide a vault by attaching its chunks to ordinary files?';

  @override
  String get createCompositeHintAction => 'Open Composite Wizard';

  @override
  String get plainDiskImageNotice =>
      'Unencrypted disk image — no password needed to mount it.';

  @override
  String storageLocationUnavailable(String name) {
    return 'Storage location \"$name\" is unavailable or disconnected.';
  }

  @override
  String get fieldIssuer => 'Issuer';

  @override
  String get fieldAuthenticatorAccount => 'Account';

  @override
  String get fieldSecretKey => 'Secret Key';

  @override
  String get fieldTotpAlgorithm => 'Algorithm (default: SHA1)';

  @override
  String get fieldTotpDigits => 'Digits (default: 6)';

  @override
  String get fieldTotpPeriod => 'Refresh Interval, seconds (default: 30)';

  @override
  String get authenticatorScreenTitle => 'Authenticator';

  @override
  String get authenticatorEmptyStateTitle => 'No authenticator codes yet';

  @override
  String get authenticatorEmptyStateMessage =>
      'Add a TOTP secret to a password item, or create an Authenticator item, in any unlocked vault to see live codes here.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Unlock a vault to see its items and codes here.';

  @override
  String get authenticatorCodeLabel => 'Code';

  @override
  String get authenticatorInvalidSecretError => 'Invalid secret';

  @override
  String get authenticatorAddButtonTooltip => 'Add authenticator';

  @override
  String get authenticatorChooseVaultTitle => 'Choose a vault';

  @override
  String get authenticatorOpenItemTooltip => 'Open item';

  @override
  String get authenticatorNextCodeLabel => 'Next code';

  @override
  String get authenticatorNextCodePrefix => 'Next';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Copy next code';

  @override
  String get authenticatorSettingsTitle => 'Secure items settings';

  @override
  String get authenticatorEnableTitle => 'Enable secure items';

  @override
  String get authenticatorEnableSubtitle =>
      'Scan unlocked vaults for secure items and 2FA codes';

  @override
  String get authenticatorShowCodesTitle => 'Show Verification Codes';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Display digits openly instead of masking them for privacy';

  @override
  String get authenticatorSearchPlacementLabel => 'Search Bar Placement';

  @override
  String get authenticatorPlacementBottom => 'Bottom';

  @override
  String get authenticatorPlacementTop => 'Top';

  @override
  String get authenticatorInterchangeSection => 'Import & Export';

  @override
  String get scanQrCodeTooltip => 'Scan QR code';

  @override
  String get qrScannerTitle => 'Scan QR Code';

  @override
  String get qrScannerHint => 'Align QR code within the frame';

  @override
  String get qrCodeScannedSuccess => 'QR code scanned successfully';

  @override
  String get invalidQrCodeError => 'Not a valid 2FA QR code';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Locks as soon as the screen turns off or the app is backgrounded';

  @override
  String get autoLockIndicatorLocksImmediately => 'Immediate lock';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => 'Leave as you found it';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Lock only if the vault was locked before saving';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Always lock';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Lock the vault immediately after saving';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Keep unlocked';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Leave vault unlocked and follow auto-lock timers';

  @override
  String get textEditorThemeMenuItem => 'Editor appearance…';

  @override
  String get textEditorThemeSheetTitle => 'Editor appearance';

  @override
  String get textEditorBackgroundSectionTitle => 'Background';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Syntax theme';

  @override
  String get textEditorBackgroundMatchTheme => 'Match theme';

  @override
  String get textEditorBackgroundAmoledBlack => 'AMOLED Black';

  @override
  String get textEditorBackgroundDarkSlate => 'Dark Slate';

  @override
  String get textEditorBackgroundClassicLight => 'Classic Light';

  @override
  String get textEditorBackgroundSepia => 'Sepia';

  @override
  String get textEditorSyntaxThemeAuto => 'Auto';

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
  String get textEditorRelativeLineNumbersLabel => 'Relative line numbers';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Show each line\'s distance from the cursor instead of its absolute number';

  @override
  String get textEditorAutoSaveLabel => 'Auto-save';

  @override
  String get textEditorShowLineNumbersLabel => 'Show line numbers';

  @override
  String get textEditorShowAccessoryBarLabel => 'Show keyboard shortcut bar';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Font size: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => 'Customize shortcut symbols';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Edit and reorder the symbols shown above keyboard';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Customize Symbols';

  @override
  String get textEditorCustomizeKeyBarHint => 'Space-separated symbols';

  @override
  String get textEditorSaveAsMenuItem => 'Save as…';

  @override
  String get textEditorSaveAsDialogTitle => 'Save As';

  @override
  String get textEditorSaveAsButton => 'Save As';

  @override
  String get textEditorFileAlreadyExistsError =>
      'A file with this name already exists here';

  @override
  String get textEditorProjectFilesTitle => 'Project Files';

  @override
  String get textEditorResetToDefault => 'Reset to defaults';

  @override
  String get textEditorLivePreviewTitle => 'Live preview';

  @override
  String get textEditorReadOnly => 'Read Only';

  @override
  String get selectImageTitle => 'Select Image';

  @override
  String get noImagesFoundMessage => 'No images found in this folder.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Show Symbols Row';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Show quick punctuation and bracket shortcuts';

  @override
  String get textEditorShowActionsBarLabel => 'Show Actions Row';

  @override
  String get textEditorCustomizeActionsLabel => 'Customize Action Buttons';

  @override
  String get textEditorCustomizeActionsTitle => 'Customize Actions';

  @override
  String get actionRedo => 'Redo';

  @override
  String get actionCursorLeft => 'Move Cursor Left';

  @override
  String get actionCursorRight => 'Move Cursor Right';

  @override
  String get actionSelectWord => 'Select Word';

  @override
  String get actionCut => 'Cut';

  @override
  String get actionFind => 'Find & Replace';

  @override
  String get actionWordWrap => 'Word Wrap';

  @override
  String get actionGoToLine => 'Go to Line';

  @override
  String get actionGoToStart => 'Go to Start';

  @override
  String get actionGoToEnd => 'Go to End';

  @override
  String get actionIndent => 'Indent';

  @override
  String get actionOutdent => 'Outdent';

  @override
  String get actionFormat => 'Format Code';

  @override
  String get actionReadOnly => 'Toggle Read-Only';

  @override
  String get screenLockOnlyAutoLockOption => 'Screen Lock Only';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Locks only when the screen turns off — not when the app is backgrounded';

  @override
  String get authenticatorScanQrSubtitle =>
      'Scan a single code or a Google Authenticator transfer QR code';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Import from Aegis, 2FAS, Bitwarden, Ente, Proton, or andOTP backups';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return 'Imported $count account(s) from Google Authenticator';
  }

  @override
  String get authenticatorMultiQrTitle => 'Additional QR Codes Detected';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator split this export across several QR codes. Scan the next one?';

  @override
  String get authenticatorScanNextQr => 'Scan Next';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Failed to import Google Authenticator QR: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Only needed if this backup is password-protected';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Filled with the first account ($title). To import all, scan in the Secure items screen.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Read-only vault — the HOTP counter can\'t advance.';

  @override
  String get authenticatorHotpSaveError =>
      'Could not save the new HOTP counter.';

  @override
  String get authenticatorGenerateNextCode => 'Generate next code';

  @override
  String get actionSelectAll => 'Select all';

  @override
  String get textEditorSelectAllMenuItem => 'Select all';

  @override
  String get textEditorShowCaretScrubberLabel => 'Show caret scrubber';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Drag strip for precise cursor movement';

  @override
  String get textEditorShowStatusBarLabel => 'Show status bar';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'Ln $line, Col $column';
  }

  @override
  String get textEditorNewFileTooltip => 'New file';

  @override
  String get textEditorCloseOtherTabs => 'Close others';

  @override
  String get textEditorCloseAllTabs => 'Close all';

  @override
  String get textEditorRevertToSaved => 'Revert to saved';

  @override
  String get textEditorRevertDialogTitle => 'Discard changes?';

  @override
  String get textEditorRevertDialogMessage =>
      'Discard unsaved edits and reload the file from the vault?';

  @override
  String get revertButton => 'Revert';

  @override
  String get textEditorNewFolderTooltip => 'New folder';

  @override
  String get textEditorNewFolderFieldLabel => 'Folder name';

  @override
  String get textEditorRenameMenuItem => 'Rename';

  @override
  String get textEditorRenameDialogTitle => 'Rename';

  @override
  String get textEditorMoveToMenuItem => 'Move to...';

  @override
  String get textEditorMoveToDialogTitle => 'Move to folder';

  @override
  String get textEditorMoveHereButton => 'Move here';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return 'Delete \"$name\"? Can\'t be undone.';
  }

  @override
  String get videoEditorEditAction => 'Edit video';

  @override
  String get videoEditorExportAction => 'Export';

  @override
  String get videoEditorTimelineLabel => 'Video timeline';

  @override
  String get videoEditorSetStart => 'Set start';

  @override
  String get videoEditorSetEnd => 'Set end';

  @override
  String get videoEditorAddSegment => 'Add';

  @override
  String get videoEditorSplit => 'Split';

  @override
  String get videoEditorModeKeep => 'Keep';

  @override
  String get videoEditorModeCutOut => 'Cut out';

  @override
  String get videoEditorNoSegments =>
      'No segments yet. Move the playhead and tap Add.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Output: $count clips · $duration',
      one: 'Output: 1 clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid =>
      'That would leave the segment too short.';

  @override
  String get videoEditorNoRoom => 'There is no room for a segment here.';

  @override
  String get videoEditorNothingToExport => 'Nothing to export.';

  @override
  String get videoEditorReadOnly =>
      'This vault is read-only, so the edited video can\'t be saved.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'Couldn\'t open this video: $message';
  }

  @override
  String get videoEditorZoomIn => 'Zoom in';

  @override
  String get videoEditorZoomOut => 'Zoom out';

  @override
  String get videoEditorZoomFit => 'Fit to screen';

  @override
  String get videoEditorPrevFrame => 'Previous frame';

  @override
  String get videoEditorNextFrame => 'Next frame';

  @override
  String get videoEditorPrevKeyframe => 'Previous keyframe';

  @override
  String get videoEditorNextKeyframe => 'Next keyframe';

  @override
  String get videoEditorExporting => 'Exporting video';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Cutting clip $current of $total';
  }

  @override
  String get videoEditorCuttingOne => 'Cutting…';

  @override
  String get videoEditorSaving => 'Saving…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count videos',
      one: 'Saved 1 video',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'Some audio tracks couldn\'t be copied.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Export failed: $message';
  }

  @override
  String get videoEditorExportCancelled => 'Export cancelled';

  @override
  String get videoEditorExportTitle => 'Export';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clips · $duration',
      one: '1 clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => 'Merge into one video';

  @override
  String get videoEditorExportSeparate => 'Save as separate videos';

  @override
  String get videoEditorLosslessNote =>
      'Cuts are lossless: nothing is re-encoded. Clips start at the keyframe before your start point and end at the keyframe after your end point. The bars under the timeline show what will be saved.';

  @override
  String get videoEditorAnalyzing => 'Analyzing video…';

  @override
  String get videoEditorDiscardTitle => 'Discard edits?';

  @override
  String get videoEditorDiscardMessage => 'Unsaved changes. Discard them?';

  @override
  String get videoEditorDiscardAction => 'Discard';

  @override
  String get videoEditorPreviewCut => 'Preview cut';

  @override
  String get videoEditorSegments => 'Segments';

  @override
  String get videoEditorReplaceOriginal => 'Replace original video';

  @override
  String get videoEditorCustomFileName => 'Output file name';

  @override
  String get videoEditorSubtitlesWarning =>
      'Embedded subtitle tracks can\'t be kept in a lossless export.';

  @override
  String get videoEditorRemoveSection => 'Remove section';

  @override
  String get fileSkinScreenTitle => 'File Manager Skin';

  @override
  String get fileSkinSectionHeader => 'Appearance';

  @override
  String get fileSkinEntryTitle => 'Skin';

  @override
  String get fileSkinPreviewHeader => 'Preview';

  @override
  String get fileSkinPresetsHeader => 'Skins';

  @override
  String get fileSkinFoldersHeader => 'Folders';

  @override
  String get fileSkinTextHeader => 'Text';

  @override
  String get fileSkinIconStyleLabel => 'Icon style';

  @override
  String get fileSkinContainerLabel => 'Icon background';

  @override
  String get fileSkinIconColorLabel => 'Icon color';

  @override
  String get fileSkinCustomIconColorLabel => 'Custom icon color';

  @override
  String get fileSkinNameColorLabel => 'Name color';

  @override
  String get fileSkinDetailsColorLabel => 'Details color';

  @override
  String get fileSkinMonospaceLabel => 'Monospace names';

  @override
  String get fileSkinMonospaceDesc =>
      'Use a fixed-width font for file and folder names';

  @override
  String get fileSkinIconFamilyDefault => 'Default';

  @override
  String get fileSkinIconFamilyRounded => 'Rounded';

  @override
  String get fileSkinIconFamilySharp => 'Sharp';

  @override
  String get fileSkinContainerFilled => 'Filled';

  @override
  String get fileSkinContainerOutlined => 'Outlined';

  @override
  String get fileSkinContainerNone => 'None';

  @override
  String get fileSkinColorAuto => 'Automatic';

  @override
  String get fileSkinColorAccent => 'Theme accent';

  @override
  String get fileSkinColorNeutral => 'Neutral';

  @override
  String get fileSkinColorCustom => 'Custom';

  @override
  String get fileSkinColorDefault => 'Default';

  @override
  String get fileSkinPresetClassic => 'Classic';

  @override
  String get fileSkinPresetMinimalOutline => 'Minimal outline';

  @override
  String get fileSkinPresetFrames => 'Frames';

  @override
  String get fileSkinPresetVivid => 'Vivid';

  @override
  String get fileSkinPresetTerminal => 'Terminal';

  @override
  String get fileSkinPresetCustom => 'Custom';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Remove the archive to continue. Archives can\'t be composite carriers because adding a vault can corrupt them.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Unsupported archive — remove it from the selection.';

  @override
  String get videoEditorKeepModeDescription =>
      'Export the selected segments and discard everything else.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Remove the selected segments and export the remaining footage.';

  @override
  String get tapEdgesToNavigateTitle => 'Tap edges to navigate';

  @override
  String get doubleTapPlayPauseTitle => 'Double-tap to play/pause';

  @override
  String get doubleTapSkipTitle => 'Double-tap to skip';

  @override
  String get doubleTapSkipDurationTitle => 'Skip time';

  @override
  String get loopPlaylistTitle => 'Loop playlist';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Show file names in media notifications';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Displays decrypted file names in the notification, lock screen, and on connected devices.';

  @override
  String get textEditorEncodingTooltip => 'Text encoding';

  @override
  String get textEditorEncodingEncodeError =>
      'Some characters cannot be saved using this encoding.';

  @override
  String get textEditorShowTabBarLabel => 'Show editor tabs';

  @override
  String get textEditorAutoHideTabBarLabel => 'Hide tabs on scroll';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Hide the tab bar when scrolling down; scroll up to show it again.';

  @override
  String get lockWaitingForOperationsMessage =>
      'Waiting for current operations to finish before locking…';

  @override
  String get mirrorSyncActivityLabel => 'Saving vault changes to storage';

  @override
  String get seekGestureSensitivityTitle => 'Seek gesture sensitivity';

  @override
  String get volumeGestureSensitivityTitle => 'Volume gesture sensitivity';

  @override
  String get brightnessGestureSensitivityTitle =>
      'Brightness gesture sensitivity';

  @override
  String get thumbnailSettingsHeader => 'Thumbnail Generation';

  @override
  String get thumbnailGenerationStrategyTitle => 'Thumbnail frame strategy';

  @override
  String get thumbnailFirstFrameOption => 'First frame';

  @override
  String get thumbnailPercentageFrameOption => 'Frame at position';

  @override
  String get thumbnailHybridOption => 'Hybrid (skip blank opening)';

  @override
  String get thumbnailFramePositionTitle => 'Preferred frame position';

  @override
  String get volumeBoostHeader => 'Volume Boost';

  @override
  String get volumeBoostTitle => 'Enable volume boost';

  @override
  String get volumeBoostGainTitle => 'Boost amount';

  @override
  String get decoderSelectionHeader => 'Decoder Selection';

  @override
  String get videoDecoderTitle => 'Video decoder';

  @override
  String get audioDecoderTitle => 'Audio decoder';

  @override
  String get decoderAutoOption => 'Automatic';

  @override
  String get decoderHardwareOption => 'Hardware';

  @override
  String get decoderSoftwareOption => 'Software';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'Delete files from the Local Storage root?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'This one-way sync scans the entire Local Storage root. With Delete source files after import on, files copied into the vault and verified by SHA-256 are removed from your device. Continue only if you want those originals deleted.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'I understand';

  @override
  String get autoSyncScheduledTitle => 'Run daily while the vault is locked';

  @override
  String get autoSyncScheduledSubtitle =>
      'Runs in the background when the app is closed. Android may delay it or stop a long run. The vault re-locks when done.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Requires Full automation access and a saved vault password.';

  @override
  String get autoSyncScheduledConfigure => 'Set up background access';

  @override
  String get autoSyncScheduleWarningTitle => 'Enable scheduled sync?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'The app unlocks this vault in the background once a day and locks it after syncing. Android may delay runs. With delete-after-import on, a source file is removed only after the vault copy is committed and its size and SHA-256 match.';

  @override
  String get autoSyncScheduleEnable => 'Enable schedule';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Allow notifications so Android can show “Syncing vault...” during background sync.';

  @override
  String get autoSyncScheduleFailed =>
      'Rule saved, but the scheduled sync could not be enabled.';

  @override
  String get autoSyncSavedScheduled => 'Rule and daily schedule saved.';

  @override
  String get autoSyncScheduledTimeTitle => 'Daily run time';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Device local time. To test, pick a time a minute or two ahead; Android may run it later.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'Allow exact alarms for daily sync?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android requires Alarms & reminders access to start a daily sync while the app is closed. Allow it on the next screen, return here, then turn Scheduled sync on again.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Open settings';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Couldn\'t open Android alarm settings. Enable Alarms & reminders for Vault Explorer manually, then retry.';

  @override
  String get localStoragePermissionTitle => 'Allow access to Local Storage';

  @override
  String get localStorageGrantAccess => 'Grant Access';

  @override
  String get hideStorageLocationsTitle => 'Hide storage locations?';

  @override
  String get hideStorageLocationsPrompt =>
      'All files access wasn\'t granted. Hide Local Storage and added locations from the sidebar? You can show them again in Settings.';

  @override
  String get hide => 'Hide';

  @override
  String get adjustmentsSheetTitle => 'Adjustments';

  @override
  String get adjustmentBrightness => 'Brightness';

  @override
  String get adjustmentContrast => 'Contrast';

  @override
  String get adjustmentSaturation => 'Saturation';

  @override
  String get adjustmentHue => 'Hue';

  @override
  String get adjustmentGamma => 'Gamma';

  @override
  String get adjustmentsApplyToAll => 'Apply to all files';

  @override
  String get adjustmentsCompareHold => 'Hold to compare';

  @override
  String get adjustmentPresetVivid => 'Vivid';

  @override
  String get adjustmentPresetBlackAndWhite => 'B&W';

  @override
  String get adjustmentPresetWarm => 'Warm';

  @override
  String get adjustmentPresetCool => 'Cool';

  @override
  String get videoFilePropertiesSectionHeader => 'VIDEO & AUDIO';

  @override
  String get durationLabel => 'Duration';

  @override
  String get rotationLabel => 'Rotation';

  @override
  String get videoBitrateLabel => 'Video Bitrate';

  @override
  String get audioBitrateLabel => 'Audio Bitrate';

  @override
  String get sampleRateLabel => 'Sample Rate';

  @override
  String get audioChannelsLabel => 'Audio Channels';

  @override
  String get subtitleTracksLabel => 'Subtitle Tracks';

  @override
  String get skinActionAccent => 'Action accent';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Emphasis for action icons, active controls, progress, and links.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Text and icons on accent buttons';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Foreground for buttons filled with the Action accent color.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'Selection and icon tile background';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'Selected files and vault format icon tiles use this color. Floating button fill has its own setting.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Text and icons on selection colors';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Foreground for icon tiles and other primary-container surfaces.';

  @override
  String get skinSteadyMainAccent => 'Steady main accent';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'A primary accent that stays the same in light and dark surfaces.';

  @override
  String get skinMutedSteadyMainAccent => 'Muted steady main accent';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'A softer version of the steady primary accent.';

  @override
  String get skinTextOnSteadyMainAccent => 'Text on steady main accent';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Foreground for primary fixed colors.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Muted text on steady main accent';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Secondary foreground for primary fixed colors.';

  @override
  String get skinSecondaryAccent => 'Secondary accent';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Supporting actions and less prominent highlights.';

  @override
  String get skinTextOnSecondaryAccent => 'Text on secondary accent';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Labels and icons on secondary colored areas.';

  @override
  String get skinSecondaryBackground => 'Secondary background';

  @override
  String get skinSoftFillForSupportingContent =>
      'Soft fill for supporting content.';

  @override
  String get skinTextOnSecondaryBackgrounds => 'Text on secondary backgrounds';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Foreground for secondary containers.';

  @override
  String get skinSteadySecondaryAccent => 'Steady secondary accent';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'A secondary accent that stays the same across surfaces.';

  @override
  String get skinMutedSteadySecondaryAccent => 'Muted steady secondary accent';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'A softer version of the steady secondary accent.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Text on steady secondary accent';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Foreground for secondary fixed colors.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Muted text on steady secondary accent';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Secondary foreground for secondary fixed colors.';

  @override
  String get skinExtraAccentColor => 'Extra accent color';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Decorative highlights and contrasting accents.';

  @override
  String get skinTextOnExtraAccent => 'Text on extra accent';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Labels and icons on tertiary colored areas.';

  @override
  String get skinExtraAccentBackground => 'Extra accent background';

  @override
  String get skinSoftFillForTertiaryContent =>
      'Soft fill for tertiary content.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Text on extra accent backgrounds';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Foreground for tertiary containers.';

  @override
  String get skinSteadyExtraAccent => 'Steady extra accent';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'A tertiary accent that stays the same across surfaces.';

  @override
  String get skinMutedSteadyExtraAccent => 'Muted steady extra accent';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'A softer version of the steady tertiary accent.';

  @override
  String get skinTextOnSteadyExtraAccent => 'Text on steady extra accent';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Foreground for tertiary fixed colors.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Muted text on steady extra accent';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Secondary foreground for tertiary fixed colors.';

  @override
  String get skinErrorColor => 'Error color';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Errors, destructive actions, and invalid input.';

  @override
  String get skinTextOnErrorColor => 'Text on error color';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Labels and icons on error-colored areas.';

  @override
  String get skinErrorBackground => 'Error background';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'Soft fill behind error messages.';

  @override
  String get skinTextOnErrorBackgrounds => 'Text on error backgrounds';

  @override
  String get skinForegroundForErrorContainers =>
      'Foreground for error containers.';

  @override
  String get skinPageBackground => 'Page background';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'The main background behind app content.';

  @override
  String get skinMainTextAndIcons => 'Main text and icons';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Primary content drawn on page and card backgrounds.';

  @override
  String get skinDimmedBackground => 'Dimmed background';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'The darkest neutral surface layer.';

  @override
  String get skinBrightBackground => 'Bright background';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'The lightest neutral surface layer.';

  @override
  String get skinDeepestCardLayer => 'Deepest card layer';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'The lowest and quietest surface container.';

  @override
  String get skinLowCardLayer => 'Low card layer';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Subtle cards and recessed areas.';

  @override
  String get skinStandardCardLayer => 'Standard card layer';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Common cards and grouped content.';

  @override
  String get skinRaisedCardLayer => 'Raised card layer';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Raised cards, menus, and app bars.';

  @override
  String get skinTopCardLayer => 'Top card layer';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Prominent panels and selected surfaces.';

  @override
  String get skinSecondaryTextAndIcons => 'Secondary text and icons';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Details, hints, and supporting labels.';

  @override
  String get skinStrongBorder => 'Strong border';

  @override
  String get skinVisibleBordersAndSeparators =>
      'Visible borders and separators.';

  @override
  String get skinSubtleBorder => 'Subtle border';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Quiet outlines and low emphasis separators.';

  @override
  String get skinShadowTint => 'Shadow tint';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Tint used by elevated surfaces.';

  @override
  String get skinModalBackdrop => 'Modal backdrop';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Tint behind dialogs and modal sheets.';

  @override
  String get skinInvertedSurface => 'Inverted surface';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'A contrasting surface for inverse elements.';

  @override
  String get skinTextOnInvertedSurfaces => 'Text on inverted surfaces';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Foreground used over inverse surfaces.';

  @override
  String get skinInvertedMainAccent => 'Inverted main accent';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Primary accent used on inverse surfaces.';

  @override
  String get skinElevationTint => 'Elevation tint';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Tint applied to elevated surfaces.';

  @override
  String get skinSuccessColor => 'Success color';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Completed actions and positive status.';

  @override
  String get skinTextOnSuccessColor => 'Text on success color';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Foreground for success-colored content.';

  @override
  String get skinSuccessBackground => 'Success background';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'Soft fill behind positive status messages.';

  @override
  String get skinTextOnSuccessBackgrounds => 'Text on success backgrounds';

  @override
  String get skinForegroundForSuccessContainers =>
      'Foreground for success containers.';

  @override
  String get skinWarningColor => 'Warning color';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Caution, attention, and pending status.';

  @override
  String get skinTextOnWarningColor => 'Text on warning color';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Foreground for warning-colored content.';

  @override
  String get skinWarningBackground => 'Warning background';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'Soft fill behind warning messages.';

  @override
  String get skinTextOnWarningBackgrounds => 'Text on warning backgrounds';

  @override
  String get skinForegroundForWarningContainers =>
      'Foreground for warning containers.';

  @override
  String get skinBookmarkColor => 'Bookmark color';

  @override
  String get skinSavedAndBookmarkedItems => 'Saved and bookmarked items.';

  @override
  String get skinMainActions => 'Main actions';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Primary buttons, selections, and fixed primary accents.';

  @override
  String get skinSupportingAccents => 'Supporting accents';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Secondary and tertiary highlights and their text colors.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Error messages and destructive or invalid states.';

  @override
  String get skinPagesCardsAndText => 'Pages, cards, and text';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'App backgrounds, cards, menus, and foreground text.';

  @override
  String get skinBordersAndOverlays => 'Borders and overlays';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Outlines, shadows, and modal backdrops.';

  @override
  String get skinCustomizeSkin => 'Customize skin';

  @override
  String get skinLight => 'Light';

  @override
  String get skinDark => 'Dark';

  @override
  String get skinEditor => 'Editor';

  @override
  String get skinSkinDetails => 'Skin details';

  @override
  String get skinSkinName => 'Skin name';

  @override
  String get skinMyCustomSkin => 'My Custom Skin';

  @override
  String get skinLightColors => 'Light colors';

  @override
  String get skinDarkColors => 'Dark colors';

  @override
  String get skinPageAndActions => 'Page and actions';

  @override
  String get skinAppBar => 'App bar';

  @override
  String get skinTitleAndIcons => 'Title and icons';

  @override
  String get skinFloatingActionButton => 'Floating action button';

  @override
  String get skinButtonFill => 'Button fill';

  @override
  String get skinButtonIcon => 'Button icon';

  @override
  String get skinFineTuneAppColors => 'Fine tune app colors';

  @override
  String get skinStatusAndBookmarkColors => 'Status and bookmark colors';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'The custom skin is active immediately while File Manager and Editor are set to follow the app skin.';

  @override
  String get skinEditorBackground => 'Editor background';

  @override
  String get skinEditorLineNumbers => 'Editor line numbers';

  @override
  String get skinEditorTextColor => 'Code text color';

  @override
  String get skinEditorCursor => 'Editor cursor';

  @override
  String get skinEditorSelectionHighlight => 'Editor selection highlight';

  @override
  String get skinEditorKeywords => 'Keywords';

  @override
  String get skinEditorTypes => 'Types & classes';

  @override
  String get skinEditorStrings => 'Strings';

  @override
  String get skinEditorNumbers => 'Numbers & values';

  @override
  String get skinEditorFunctions => 'Functions & methods';

  @override
  String get skinEditorComments => 'Comments';

  @override
  String get textEditorColorsSectionTitle => 'Editor colors & font';

  @override
  String get textEditorSyntaxColorsSectionTitle => 'Syntax element colors';

  @override
  String get textEditorColorsCustomized => 'Custom colors active';

  @override
  String get textEditorFollowAppSkinNotice =>
      'Editor colors follow the active app skin.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Customize colors independently';

  @override
  String get textEditorDefaultFromTheme => 'Default (from theme)';

  @override
  String get skinFileManager => 'File manager';

  @override
  String get skinDetailsTextColor => 'Details text color';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Use the app’s supporting text color';

  @override
  String get skinCustomColor => 'Custom color';

  @override
  String get skinMonospaceFileNames => 'Monospace file names';

  @override
  String get skinBackgroundBehindTheIcon => 'Background behind the icon';

  @override
  String get skinIconColorSource => 'Icon color source';

  @override
  String get skinUseTheAppSMainTextColor => 'Use the app’s main text color';

  @override
  String get skinTextEditor => 'Text editor';

  @override
  String get skinEditorBackgroundTemplate => 'Editor background template';

  @override
  String get skinSyntaxTemplate => 'Syntax template';

  @override
  String get skinDefaultVaultExplorerIcons => 'Default Vault Explorer icons';

  @override
  String get skinSolidIcons => 'Solid icons';

  @override
  String get skinRoundedIcons => 'Rounded icons';

  @override
  String get skinOutlineIcons => 'Outline icons';

  @override
  String get skinSquareCornerIcons => 'Square-corner icons';

  @override
  String get skinTintedTileBehindTheIcon => 'Tinted tile behind the icon';

  @override
  String get skinOutlinedTileBehindTheIcon => 'Outlined tile behind the icon';

  @override
  String get skinNoTile => 'No tile';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Automatic (file type or folder color)';

  @override
  String get skinUseTheMainAppAccent => 'Use the main app accent';

  @override
  String get skinUseAMutedNeutralColor => 'Use a muted neutral color';

  @override
  String get skinChooseAColorBelow => 'Choose a color below';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Use the syntax theme background';

  @override
  String get skinPureBlack => 'Pure black';

  @override
  String get skinDarkSlate => 'Dark slate';

  @override
  String get skinCleanWhite => 'Clean white';

  @override
  String get skinWarmSepia => 'Warm sepia';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Automatic (match light or dark mode)';

  @override
  String get skinRemoveSkin => 'Remove skin?';

  @override
  String get skinAppSkin => 'App skin';

  @override
  String get skinImportSkins => 'Import skins';

  @override
  String get skinExportSkins => 'Export skins';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Choose a coordinated look for the app, file manager, and editor. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'Light and dark system themes use matching palette variants.';

  @override
  String get skinEditCurrentSkin => 'Edit current skin';

  @override
  String get skinCreateASkinFromThisLook => 'Create a skin from this look';

  @override
  String get skinYourSkins => 'Your skins';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Custom app, file manager, and editor colors';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Material colors with light and dark variants';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'True black editor and dark app surfaces with the OLED accent palette';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'Your editable app, file manager, and editor colors';

  @override
  String get skinSkinActions => 'Skin actions';

  @override
  String get skinEditSkin => 'Edit skin';

  @override
  String get skinExportSkin => 'Export skin';

  @override
  String get skinRemoveSkinf09101 => 'Remove skin';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Drag around the ring to choose a hue, then move inside to adjust the shade.';

  @override
  String get skinQuickColors => 'Quick colors';

  @override
  String get skinEnterAnExactColor => 'Enter an exact color';

  @override
  String get skinOptionalRGBOrARGBValue => 'Optional RGB or ARGB value';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'Use this value';

  @override
  String get skinDefaultLightDark => 'Default Light / Dark';

  @override
  String get skinOLEDPureBlack => 'OLED Pure Black';

  @override
  String get skinCustomSkin => 'Custom skin';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported # skins.',
      one: 'Imported one skin.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'Could not import skin: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'Could not export skin: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '“$skin” will be removed from your saved skins.';
  }

  @override
  String skinIconColorForItem(String item) {
    return '$item icon color';
  }

  @override
  String skinNameColorForItem(String item) {
    return '$item name color';
  }

  @override
  String get skinExportedSingle => 'Skin exported.';

  @override
  String get skinExportedMultiple => 'Skins exported.';

  @override
  String get skinExportSkinsOnly => 'Skins only';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Colors and icon styles. Safe to share.';

  @override
  String get skinExportSkinsAndInterface => 'Skins and interface';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'Also saves theme mode, toolbar and grid layout, editor appearance and media viewer layout. For your own backups.';

  @override
  String get skinAppearanceExported => 'Skins and interface exported.';

  @override
  String get skinImportInterfaceTitle => 'Apply interface settings?';

  @override
  String get skinImportInterfaceMessage =>
      'This file also contains interface settings. Applying them replaces your current theme mode, toolbar and grid layout, editor appearance and media viewer layout.';

  @override
  String get skinImportInterfaceApply => 'Apply';

  @override
  String get skinInterfaceApplied => 'Interface settings applied.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'Couldn\'t open the app settings. Open Settings > Apps > VaultExplorer > Battery and choose Unrestricted.';

  @override
  String get apkOpenPackageInstaller => 'Package installer';

  @override
  String get apkOpenAsZip => 'Open as ZIP';

  @override
  String get audioEditorEditAction => 'Edit audio';

  @override
  String get audioEditorTimelineLabel => 'Audio timeline';

  @override
  String get audioEditorAnalyzing => 'Reading audio…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'Couldn\'t open this audio file: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'This vault is read-only, so the edited audio can\'t be saved.';

  @override
  String get audioEditorExporting => 'Exporting audio';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count audio files',
      one: 'Saved 1 audio file',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'Merge into one file';

  @override
  String get audioEditorExportSeparate => 'Save as separate files';

  @override
  String get audioEditorReplaceOriginal => 'Replace original audio';

  @override
  String get audioEditorLosslessNote =>
      'Cuts are lossless: audio is copied, not re-encoded. Cuts land on the nearest audio frame, a few milliseconds off. Tags and cover art aren\'t carried over.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Remove the selected segments and export what\'s left.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return '$format files can\'t be edited on this device. You can play this file but not export it.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Previous cut point';

  @override
  String get audioEditorNextCutPoint => 'Next cut point';

  @override
  String get audioEditorStepBack => 'Step back';

  @override
  String get audioEditorStepForward => 'Step forward';

  @override
  String audioEditorReencodeBanner(String format) {
    return '$format audio can\'t be copied as is, so export re-encodes it to AAC (.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'This format can\'t be copied, so exported audio is re-encoded to AAC. Quality stays high but isn\'t bit-identical. Cuts land exactly where you set them. Tags and cover art aren\'t carried over.';

  @override
  String get mediaViewerActionAbLoop => 'A-B repeat';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A set at $time. Tap again to set B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Repeating $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'A-B repeat off';

  @override
  String get skinEditorPanelBackground => 'Editor panel background';

  @override
  String get skinFollowAppSkin => 'Follow app skin';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'File manager is following the app skin';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Changing a preset or style below saves an independent file manager skin and turns off Follow app skin.';

  @override
  String get skinFileManagerIndependentTitle =>
      'File manager uses an independent skin';

  @override
  String get skinFileManagerIndependentDescription =>
      'Turn on Follow app skin to apply this App Skin there.';

  @override
  String get skinChooseOrCreateSkin => 'Choose or create a skin';

  @override
  String get skinSkinShortcutCustomDescription =>
      'Edit app-wide colors and shared tokens. Component overrides stay on this page.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Browse built-in skins or create a custom skin from this look.';

  @override
  String get fileSkinComponentStyling => 'Component styling';

  @override
  String get textEditorStyling => 'Editor styling';

  @override
  String get audioFilePropertiesSectionHeader => 'AUDIO';

  @override
  String get audioTagsSectionHeader => 'TRACK INFO';

  @override
  String get artistLabel => 'Artist';

  @override
  String get albumLabel => 'Album';

  @override
  String get yearLabel => 'Year';

  @override
  String get genreLabel => 'Genre';

  @override
  String get audioTrackLabel => 'Track';

  @override
  String get bitDepthLabel => 'Bit Depth';

  @override
  String get colorModeLabel => 'Color Mode';

  @override
  String get transparencyLabel => 'Transparency';

  @override
  String get animationLabel => 'Animation';

  @override
  String get orientationLabel => 'Orientation';

  @override
  String get densityLabel => 'Pixel Density';

  @override
  String get encodingLabel => 'Encoding';

  @override
  String get skinEditorInterfaceText => 'Editor interface text';

  @override
  String get equalizerTitle => 'Equalizer';

  @override
  String get equalizerPresetCustom => 'Custom';

  @override
  String get equalizerPreampLabel => 'Preamp';

  @override
  String get equalizerPreventClippingTitle => 'Prevent clipping';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Lowers the overall volume just enough to keep boosted bands from distorting';

  @override
  String get equalizerPresetFlat => 'Flat';

  @override
  String get equalizerPresetBassBoost => 'Bass boost';

  @override
  String get equalizerPresetTrebleBoost => 'Treble boost';

  @override
  String get equalizerPresetVoice => 'Voice';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetJazz => 'Jazz';

  @override
  String get equalizerPresetClassical => 'Classical';

  @override
  String get equalizerPresetElectronic => 'Electronic';

  @override
  String get equalizerPresetLoudness => 'Loudness';

  @override
  String get audioRecorder => 'Audio recorder';

  @override
  String get audioCapturedEncrypted => 'Audio saved';

  @override
  String get audioMicPermissionRequiredMessage =>
      'Microphone permission is required to record audio.';

  @override
  String get audioRecordingAllowMicrophone => 'Allow microphone';

  @override
  String get audioRecordingStartTooltip => 'Start recording';

  @override
  String get audioRecordingStopTooltip => 'Stop recording';

  @override
  String get audioRecordingPauseTooltip => 'Pause';

  @override
  String get audioRecordingResumeTooltip => 'Resume';

  @override
  String get audioRecordingDiscardTitle => 'Discard recording?';

  @override
  String get audioRecordingDiscardMessage =>
      'This unsaved recording will be permanently deleted.';

  @override
  String get skinAreaDashboard => 'Dashboard';

  @override
  String get skinAreaDrawer => 'Side menu';

  @override
  String get skinSharedPaletteTitle => 'Shared palette';

  @override
  String get skinPagesTitle => 'Page colors';

  @override
  String get skinResetPageColors => 'Reset page colors';

  @override
  String get inPlaceEditDone => 'Done';

  @override
  String get inPlaceEditTitle => 'Arrange Controls';

  @override
  String get inPlaceEditHint => 'Drag actions between docks or tap to organize';

  @override
  String get inPlaceEditTopDock => 'Top Bar';

  @override
  String get inPlaceEditBottomDock => 'Bottom Dock';

  @override
  String get inPlaceEditDragToRemove => 'Drag here to remove';

  @override
  String get inPlaceEditAddToTop => 'Add to Top Bar';

  @override
  String get inPlaceEditAddToBottom => 'Add to Bottom Dock';

  @override
  String get inPlaceEditEmptyDock => 'Drop actions here';

  @override
  String get inPlaceEditPlayerSettings => 'Player Settings';

  @override
  String get inPlaceEditMoveToMore => 'Move to More Menu';

  @override
  String get inPlaceEditMoveToAdvanced => 'Move to Advanced Settings';

  @override
  String get inPlaceEditHideAction => 'Hide Action';

  @override
  String get inPlaceEditHidden => 'Hidden';

  @override
  String get textEditorAutoHideAppBarLabel => 'Auto-hide app bar';

  @override
  String get textEditorCopyToMenuItem => 'Copy to...';

  @override
  String get textEditorCopyToDialogTitle => 'Copy to folder';

  @override
  String get textEditorCopyHereButton => 'Copy here';

  @override
  String get textEditorDuplicateMenuItem => 'Make a copy';

  @override
  String get textEditorCopiedSuccessfully => 'Copied successfully';

  @override
  String get textEditorSearchFilesHint => 'Filter files…';

  @override
  String get audioRecordingQualityLabel => 'Audio recording quality';

  @override
  String get audioRecordingQualityVoice => 'Voice';

  @override
  String get audioRecordingQualityStandard => 'Standard';

  @override
  String get audioRecordingQualityHigh => 'High';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · mono';
  }

  @override
  String get audioEditorCompressTitle => 'File size';

  @override
  String get audioEditorCompressOriginal => 'Original';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Estimated size: about $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Re-encodes to AAC at a lower bitrate: smaller file, lower quality. Cuts land exactly where you set them. Tags and cover art aren\'t carried over.';

  @override
  String get entropyStepTitle => 'Add randomness';

  @override
  String get entropyIntro =>
      'Drag your finger around the pad in varied, unpredictable strokes. Your movements are mixed into the encryption keys and salts alongside the device\'s secure random generator, never replacing it.';

  @override
  String get entropyPadHint => 'Draw here with your finger';

  @override
  String get entropyPadSemantics =>
      'Randomness pad. Drag your finger over it to collect random movement.';

  @override
  String entropyProgress(int percent) {
    return 'Collecting randomness… $percent%';
  }

  @override
  String get entropyComplete =>
      'Enough randomness collected. Keep moving to add more, or continue.';

  @override
  String get entropySkippedStatus =>
      'Skipped. Only the device\'s secure random generator is used. Draw on the pad to add randomness again.';

  @override
  String get entropyPoolLabel => 'Random pool';

  @override
  String get entropySkip => 'Skip and use the device generator only';

  @override
  String get entropyReviewLabel => 'Randomness';

  @override
  String get entropyReviewUserAdded => 'Touch movement + device generator';

  @override
  String get entropyReviewDeviceOnly => 'Device generator only';

  @override
  String get automationCaptureSectionHeader => 'Camera and microphone';

  @override
  String get automationAllowCaptureTitle =>
      'Allow camera and microphone capture';

  @override
  String get automationPermissionsSectionHeader => 'Permissions';

  @override
  String get automationPermissionsIntro =>
      'These are Android permissions, so they apply to the whole app, not just this vault. Only those this vault\'s setup can use are listed, with their status.';

  @override
  String get automationPermSetupNeededTitle => 'Setup needed';

  @override
  String get automationPermAlmostReadyTitle => 'Almost ready';

  @override
  String get automationPermReadyTitle => 'Ready';

  @override
  String get automationPermReadyMessage =>
      'Everything this vault\'s automation needs is in place.';

  @override
  String get automationPermGrantButton => 'Grant';

  @override
  String get automationPermGranted => 'Granted';

  @override
  String get automationPermTagRequired => 'Required';

  @override
  String get automationPermTagRecommended => 'Recommended';

  @override
  String get automationPermTagOptional => 'Optional';

  @override
  String get automationPermDeniedMessage =>
      'Permission not granted. If Android doesn\'t ask again, enable it in app settings.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'Couldn\'t open the app settings. Open Settings > Apps > VaultExplorer > Permissions.';

  @override
  String get automationPermBatteryTitle => 'Unrestricted battery usage';

  @override
  String get automationPermBatteryDescription =>
      'Lets automation unlock this vault while VaultExplorer is fully closed. Without it, Android can block the action.';

  @override
  String get automationPermNotificationsTitle => 'Notifications';

  @override
  String get automationPermNotificationsDescription =>
      'Shows progress for imports, exports and sync, and the indicator while a recording is running.';

  @override
  String get automationPermAllFilesTitle => 'All files access';

  @override
  String get automationPermAllFilesDescription =>
      'Lets import and export actions use plain file paths such as /storage/emulated/0/…. Not needed for content:// links.';

  @override
  String get automationPermCameraTitle => 'Camera';

  @override
  String get automationPermCameraDescription =>
      'Photos and video captured by automation.';

  @override
  String get automationPermMicrophoneTitle => 'Microphone';

  @override
  String get automationPermMicrophoneDescription =>
      'Audio recordings and video sound. Photo and video capture check for it too.';

  @override
  String get automationPermOverlayDescription =>
      'Only needed if your automation app starts photo or video capture with a Broadcast on Android 14+. Not needed when it targets the capture activity directly.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count required permissions missing. Some automation actions fail until they\'re granted.',
      one:
          '1 required permission missing. Some automation actions fail until it\'s granted.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count recommended settings are off. Automation works but may be less reliable.',
      one:
          '1 recommended setting is off. Automation works but may be less reliable.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel => 'Reset Size on Layout Change';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Reset list zoom and grid/masonry columns to their defaults when you switch layouts';

  @override
  String get resetVaultThumbnailsTitle => 'Reset all vaults to the default';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Makes every vault follow the thumbnail defaults above, including vaults with their own settings.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vaults have their own thumbnail settings. Make them follow the default?',
      one:
          '1 vault has its own thumbnail settings. Make it follow the default?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vaults now follow the default',
      one: '1 vault now follows the default',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Adjust corners';

  @override
  String get scanResultTitle => 'Scanned page';

  @override
  String get scanAutoDetectButton => 'Auto-detect';

  @override
  String get scanFullImageButton => 'Full image';

  @override
  String get scanFilterColor => 'Color';

  @override
  String get scanFilterGrayscale => 'Grayscale';

  @override
  String get scanHintSearching => 'Point the camera at a document';

  @override
  String get scanHintFound => 'Document detected';

  @override
  String get scanNoDocumentFound =>
      'No document detected. Drag the corners to fit the page.';

  @override
  String get scanProcessingFailed => 'Couldn\'t process this page';

  @override
  String get scanDetectingEdges => 'Detecting edges…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Images';

  @override
  String get scanPdfFailed => 'Couldn\'t create the PDF';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsSearchClear => 'Clear search';

  @override
  String get settingsSearchNoResults => 'No matching settings';

  @override
  String get settingsSearchNoResultsHint =>
      'Try a different word, or check the spelling.';

  @override
  String get settingsSearchUnavailable =>
      'That option only appears when a related setting is turned on.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Compressing $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'Not enough free space — need $required, only $available free.';
  }

  @override
  String get createArchiveNameLabel => 'Archive Name';

  @override
  String get createArchiveNameHint => 'archive';

  @override
  String get createArchiveSelectFormatTooltip => 'Select format';

  @override
  String get createArchivePasswordLabel => 'Password (Optional)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Confirm Password';

  @override
  String get passphraseStrengthFair => 'Fair';

  @override
  String get createArchiveCompressionLevel => 'Compression Level';

  @override
  String get createArchiveSplitVolumes => 'Split into volumes';

  @override
  String get createArchiveSplitVolumeNone => 'None';

  @override
  String get createArchiveCustomVolumeSizeLabel => 'Custom volume size (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'e.g. 50';

  @override
  String get archiveCompressionStoreTitle => 'Store (0) — No compression';

  @override
  String get archiveCompressionFastTitle => 'Fast (1–3) — Quick';

  @override
  String get archiveCompressionNormalTitle => 'Normal (5) — Balanced';

  @override
  String get archiveCompressionUltraTitle => 'Ultra (9) — Smallest size';

  @override
  String get fileAssocDocumentViewer => 'In-app Document Viewer';

  @override
  String get archiveCompressionMethodLabel => 'Compression method';

  @override
  String get browserTabsEnabledTitle => 'Use file manager tabs';

  @override
  String get browserTabsEnabledSubtitle =>
      'Keep multiple locations open and switch between them.';

  @override
  String get browserTabNew => 'New tab';

  @override
  String get browserTabClose => 'Close tab';

  @override
  String get browserTabCloseOthers => 'Close other tabs';

  @override
  String get browserTabDuplicate => 'Duplicate tab';

  @override
  String get browserTabMoveToOtherPane => 'Move to other pane';

  @override
  String get browserTabOpenInNewTab => 'Open in new tab';

  @override
  String browserTabLimitReached(int max) {
    return 'Tab limit reached ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Close tabs to the left';

  @override
  String get browserTabCloseToRight => 'Close tabs to the right';

  @override
  String get dualPaneEnabledTitle => 'Use dual pane';

  @override
  String get dualPaneEnabledSubtitle =>
      'Show two open tabs side by side when the screen is wide enough. Requires file manager tabs.';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get tabEdgeSwipeLabel => 'Tab swipe gesture';

  @override
  String get tabSwipeBetweenTabsTitle => 'Swipe between tabs';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Swipe sideways on a folder to move to the next or previous tab.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'Tabs only change from the tab strip. The two gestures below then work anywhere on the screen.';

  @override
  String get tabSwipeRightOnFirstTab => 'Swipe right on the first tab';

  @override
  String get tabSwipeRightAnywhere => 'Swipe right anywhere';

  @override
  String get tabSwipeLeftOnLastTab => 'Swipe left on the last tab';

  @override
  String get tabSwipeLeftAnywhere => 'Swipe left anywhere';

  @override
  String get tabSwipeActionNewTab => 'Open a new tab';

  @override
  String get tabSwipeActionOpenDrawer => 'Open the side menu';

  @override
  String get hideSidebarTooltip => 'Hide side menu';

  @override
  String get showSidebarTooltip => 'Show side menu';

  @override
  String get tabSwipeActionLoopFirst => 'Loop to the first tab';

  @override
  String get tabSwipeActionLoopLast => 'Loop to the last tab';

  @override
  String get tabSwipeActionNothing => 'Do nothing';

  @override
  String get tabSwipeRightNothingDesc =>
      'The side menu still opens from the left screen edge and the menu button.';

  @override
  String get tabSwipeRightLoopDesc =>
      'The side menu opens from the left screen edge or the menu button. With a single tab, this swipe opens it instead.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'New tabs still open from the tab strip.';

  @override
  String get tabSwipePreviewFirstTab => 'First tab';

  @override
  String get tabSwipePreviewLastTab => 'Last tab';

  @override
  String get appBarAtBottomLabel => 'Show app bar at bottom';

  @override
  String get appBarAtBottomDesc =>
      'Move the app bar from the top of the screen to the bottom, where your thumb can reach it more easily.';

  @override
  String get sectionNavigation => 'Navigation';

  @override
  String get predictiveBackAnimationsLabel => 'Predictive back animations';

  @override
  String get predictiveBackAnimationsDesc =>
      'Show interactive previews and animations when navigating backwards.';

  @override
  String get selectByIconLabel => 'Select by tapping the icon';

  @override
  String get selectByIconDesc =>
      'In list view, tapping the icon of a file or folder selects it. When off, tapping the icon does nothing.';

  @override
  String get doubleClickToOpenLabel => 'Double-click to open';

  @override
  String get doubleClickToOpenDesc =>
      'A click selects an item and a double-click opens it, as in a desktop file manager. When off, a single tap or click opens it.';

  @override
  String get showFileExtensionsLabel => 'Show file extensions';

  @override
  String get showFileExtensionsDesc =>
      'Show the extension at the end of file names. Extensions are always shown while searching.';

  @override
  String get itemActionsMenuTitle => 'Item actions';

  @override
  String get itemActionsQuickRowHeader => 'Quick actions row';

  @override
  String get itemActionsMenuListHeader => 'Menu list';

  @override
  String get itemActionsMoveToQuickRow => 'Move to quick actions row';

  @override
  String get itemActionsMoveToMenuList => 'Move to menu list';

  @override
  String get skinEditStarted =>
      'Skin editor is on. Use the floating buttons on any screen to pick a color and change it.';

  @override
  String get skinEditSaved => 'Skin saved';

  @override
  String get skinEditPickTooltip => 'Pick an element to recolor';

  @override
  String get skinEditPickStopTooltip => 'Stop picking and use the app normally';

  @override
  String get skinEditDoneTooltip => 'Save and close the skin editor';

  @override
  String get skinEditHint =>
      'Tap any element to change its color. Tap the eyedropper again to use the app normally.';

  @override
  String get skinEditLayersTitle => 'Colors at this spot';

  @override
  String get skinEditAlsoUsedBy => 'The same color is also used by';

  @override
  String get skinEditClosest =>
      'No exact match for this paint, so this is the closest skin color.';

  @override
  String get skinEditNoMatch =>
      'This spot doesn\'t use a skin color directly. Choose a color from the list.';

  @override
  String get skinEditAllColors => 'All colors';

  @override
  String get skinEditBackToEditor => 'Back to the color editor';

  @override
  String get skinEditStatusInherited => 'Inherited';

  @override
  String get skinEditReset => 'Reset';

  @override
  String get skinEditMoreOptions => 'All colors and options';

  @override
  String get skinEditCollapse => 'Collapse panel';

  @override
  String get skinEditExpand => 'Expand panel';

  @override
  String skinEditPageColors(String page) {
    return 'Colors on $page';
  }

  @override
  String get skinEditDockTop => 'Move panel to the top';

  @override
  String get skinEditDockBottom => 'Move panel to the bottom';

  @override
  String get skinEditEditorIndependent =>
      'The text editor uses its own colors, so changes here will not show in it until it follows the app skin.';

  @override
  String get cameraKeepShootingTooltip => 'Keep shooting after each capture';

  @override
  String get cameraSegmentLengthOff => 'Off';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Split recording into parts that save as they go';

  @override
  String get cameraFrameRateAuto => 'Auto';

  @override
  String get cameraSegmentSpaceMessage =>
      'Not enough vault space. Recording stopped; the part that couldn\'t be saved is kept for review.';

  @override
  String get audioSegmentedStopTitle => 'Stop recording?';

  @override
  String get audioSegmentedStopMessage =>
      'Parts recorded so far are already saved in the vault. Stop now and save the rest?';

  @override
  String get audioSegmentedStopAction => 'Stop and save';

  @override
  String get audioUnsavedPartsTitle => 'Some parts were not saved';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded parts couldn\'t be saved.',
      one: '1 recorded part couldn\'t be saved.',
    );
    return '$_temp0 Free up space and retry, or discard them.';
  }

  @override
  String get segmentRetrySave => 'Try again';

  @override
  String get imageEditorActionAuto => 'Auto';

  @override
  String get imageEditorActionFlip => 'Flip';

  @override
  String get imageEditorActionRotate => 'Rotate';

  @override
  String get imageEditorActionColor => 'Color';

  @override
  String get imageEditorActionOpacity => 'Opacity';

  @override
  String get imageEditorActionStyle => 'Style';

  @override
  String get imageEditorExportSave => 'Export / Save';

  @override
  String get imageEditorRevertOriginal => 'Revert to Original';

  @override
  String get imageEditorTuneImageToolLabel => 'Tune Image';

  @override
  String get imageEditorLooksToolLabel => 'Looks';

  @override
  String get imageEditorLookCurrent => 'Current';

  @override
  String get imageEditorLookPortrait => 'Portrait';

  @override
  String get imageEditorLookDramatic => 'Dramatic';

  @override
  String get imageEditorLookVintage => 'Vintage';

  @override
  String get imageEditorTuneAmbiance => 'Ambiance';

  @override
  String get imageEditorTuneWarmth => 'Warmth';

  @override
  String get imageEditorTuneShadows => 'Shadows';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'Angle';

  @override
  String get imageEditorTextPlaceholder => 'DOUBLE TAP HERE TO CHANGE TEXT';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Photo $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Pause recording';

  @override
  String get cameraResumeRecordingTooltip => 'Resume recording';

  @override
  String get cameraSnapshotTooltip => 'Take a photo while recording';

  @override
  String get cameraPauseFailedMessage =>
      'Could not pause or resume the recording';

  @override
  String get floatingPlayerTitle => 'Floating video player';

  @override
  String get floatingPlayerSubtitle =>
      'Closing the player while a video plays keeps it in a small window you can move around.';

  @override
  String get keepScreenOnPlaybackTitle => 'Keep screen on while playing';

  @override
  String get keepScreenOnImagesTitle => 'Keep screen on for images';

  @override
  String get keepScreenOnImagesIdleTitle =>
      'Stop after this long without a touch';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'The screen stays on for as long as an image is open, so a lock that waits for the screen to turn off will not trigger';

  @override
  String get floatingPlayerExpandTooltip => 'Expand';

  @override
  String get floatingPlayerAudioOnly => 'Audio only';

  @override
  String get masterLockTitle => 'Master Lock';

  @override
  String get masterLockInactiveSubtitle =>
      'Require a password, PIN, or pattern to open the app';

  @override
  String get masterLockChooseTitle => 'Choose how to lock the app';

  @override
  String get masterLockBackupTitle => 'Add a backup unlock';

  @override
  String get masterLockBackupMessage =>
      'Biometric unlock needs a password, PIN or pattern as a fallback. Set one up too.';

  @override
  String get masterCredentialPassword => 'Password';

  @override
  String get masterCredentialPattern => 'Pattern';

  @override
  String get masterCredentialSet => 'Set';

  @override
  String get masterCredentialNotSet => 'Not set';

  @override
  String get duressMasterLockRequired =>
      'A master lock must be enabled in App Security before configuring duress unlock.';

  @override
  String get skinTokenGroupSurface => 'Surfaces';

  @override
  String get skinTokenGroupContent => 'Text and icons';

  @override
  String get skinTokenGroupBorder => 'Borders';

  @override
  String get skinTokenGroupChrome => 'Top bar';

  @override
  String get skinTokenGroupAction => 'Buttons';

  @override
  String get skinTokenGroupControl => 'Switches and sliders';

  @override
  String get skinTokenGroupChoice => 'Chips and segments';

  @override
  String get skinTokenGroupSelection => 'Selected items';

  @override
  String get skinTokenGroupOverlay => 'Menus, dialogs and sheets';

  @override
  String get skinTokenGroupFloating => 'Floating elements';

  @override
  String get skinTokenSurfacePage => 'Page background';

  @override
  String get skinTokenSurfaceCard => 'Cards and rows';

  @override
  String get skinTokenSurfaceCardActive => 'Active card';

  @override
  String get skinTokenSurfaceTile => 'Tiles and thumbnails';

  @override
  String get skinTokenSurfaceField => 'Input fields';

  @override
  String get skinTokenContentPrimary => 'Main text';

  @override
  String get skinTokenContentSecondary => 'Secondary text';

  @override
  String get skinTokenContentIcon => 'Icons';

  @override
  String get skinTokenBorderDivider => 'Dividers';

  @override
  String get skinTokenBorderOutline => 'Outlines';

  @override
  String get skinTokenBorderFocus => 'Focus ring';

  @override
  String get skinTokenChromeOnTopBar => 'Top bar text and icons';

  @override
  String get skinTokenActionPrimary => 'Filled buttons';

  @override
  String get skinTokenActionOnPrimary => 'Filled button label';

  @override
  String get skinTokenActionTonal => 'Raised buttons';

  @override
  String get skinTokenActionOnTonal => 'Raised button label';

  @override
  String get skinTokenActionText => 'Text and outlined buttons';

  @override
  String get skinTokenControlActive => 'Control on state';

  @override
  String get skinTokenControlOnActive => 'Switch thumb and checkmark';

  @override
  String get skinTokenControlTrack => 'Control track';

  @override
  String get skinTokenControlInactive => 'Control off state';

  @override
  String get skinTokenChoiceBackground => 'Chip';

  @override
  String get skinTokenChoiceSelected => 'Selected chip';

  @override
  String get skinTokenChoiceOnSelected => 'Selected chip label';

  @override
  String get skinTokenChoiceBorder => 'Chip border';

  @override
  String get skinTokenSelectionFill => 'Selected row';

  @override
  String get skinTokenSelectionOn => 'Selected row text and icons';

  @override
  String get skinTokenOverlayMenu => 'Menus';

  @override
  String get skinTokenOverlayOnMenu => 'Menu text';

  @override
  String get skinTokenOverlayDialog => 'Dialogs';

  @override
  String get skinTokenOverlayOnDialog => 'Dialog title';

  @override
  String get skinTokenOverlaySheet => 'Bottom sheets';

  @override
  String get skinTokenOverlayOnSheet => 'Bottom sheet text';

  @override
  String get skinTokenOverlayScrim => 'Dim behind dialogs';

  @override
  String get skinTokenFloatingFab => 'Round add button';

  @override
  String get skinTokenFloatingOnFab => 'Round add button icon';

  @override
  String get skinTokenFloatingToast => 'Message pill';

  @override
  String get skinTokenFloatingOnToast => 'Message pill text';

  @override
  String get skinTokenFloatingTooltip => 'Tooltips';

  @override
  String get skinTokenFloatingOnTooltip => 'Tooltip text';

  @override
  String get skinTokenGroupAccent => 'Accent colors';

  @override
  String get skinTokenGroupStatus => 'Status and errors';

  @override
  String get skinTokenSurfacePanel => 'Panels';

  @override
  String get skinTokenChromeBar => 'Bars and tab strips';

  @override
  String get skinTokenAccentPrimary => 'Accent';

  @override
  String get skinTokenAccentSecondary => 'Secondary accent';

  @override
  String get skinTokenAccentTertiary => 'Tertiary accent';

  @override
  String get skinTokenAccentTertiaryContainer => 'Tertiary accent fill';

  @override
  String get skinTokenAccentOnTertiaryContainer => 'Tertiary accent fill text';

  @override
  String get skinTokenStatusDanger => 'Errors and delete';

  @override
  String get skinTokenStatusOnDanger => 'Text on error color';

  @override
  String get skinTokenStatusDangerContainer => 'Error message fill';

  @override
  String get skinTokenStatusOnDangerContainer => 'Error message text';

  @override
  String get skinTokenStatusInfo => 'Info message fill';

  @override
  String get skinTokenStatusOnInfo => 'Info message text';

  @override
  String get bookReaderOpenFailed => 'Couldn\'t open this book';

  @override
  String get comicNoPages => 'No images found in this comic';

  @override
  String get comicPageLoadFailed => 'Couldn\'t load this page';

  @override
  String get comicReadingDirectionRtl => 'Reading right to left';

  @override
  String get comicReadingDirectionLtr => 'Reading left to right';

  @override
  String get epubTextSize => 'Text size';

  @override
  String get epubThemeOriginal => 'Original';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Chapter $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Reader settings';

  @override
  String get bookReaderTextSection => 'Text';

  @override
  String get bookReaderReadingModeTitle => 'Reading mode';

  @override
  String get bookReaderPageFlippingLabel => 'Page flipping';

  @override
  String get bookReaderColorModeLabel => 'Color mode';

  @override
  String get bookReaderTextDirectionLabel => 'Text direction';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'Two pages in landscape';

  @override
  String get bookReaderPageMarginsLabel => 'Page margins';

  @override
  String get bookReaderFontFaceLabel => 'Font face';

  @override
  String get bookReaderFontPublisherDefault => 'Publisher default';

  @override
  String get bookReaderFontSerif => 'Serif';

  @override
  String get bookReaderFontSansSerif => 'Sans serif';

  @override
  String get bookReaderFontMonospace => 'Monospace';

  @override
  String get bookReaderFontWeightLabel => 'Font thickness';

  @override
  String get bookReaderLineSpacingLabel => 'Line spacing';

  @override
  String get bookReaderTextAlignmentLabel => 'Text alignment';

  @override
  String get bookReaderTextAlignLeft => 'Left';

  @override
  String get bookReaderTextAlignJustified => 'Justified';

  @override
  String get bookReaderTextAlignCenter => 'Center';

  @override
  String get bookReaderTextAlignRight => 'Right';

  @override
  String get comicReaderModeSinglePage => 'Single page';

  @override
  String get comicReaderModeTwoPageSpread => 'Two-page spread';

  @override
  String get vaultSyncBrowseAllButton => 'Browse all items';

  @override
  String get vaultSyncExplorerTitle => 'Browse both storages';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Nothing to show';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'No items match this filter in this folder.';

  @override
  String get vaultSyncExplorerLoadFailedTitle => 'Couldn\'t read this folder';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'One of the two storages couldn\'t be listed. Make sure both are unlocked and connected, then retry.';

  @override
  String get vaultSyncFilterAll => 'All';

  @override
  String get vaultSyncFilterDifferences => 'Differences';

  @override
  String get vaultSyncFilterNewer => 'Newer copy';

  @override
  String get vaultSyncFilterConflicts => 'Needs review';

  @override
  String get vaultSyncFilterDeletions => 'Deletions';

  @override
  String get vaultSyncFilterNoMatchesMessage => 'No items match this filter.';

  @override
  String get vaultSyncSortTooltip => 'Sort';

  @override
  String get vaultSyncSortPath => 'Path';

  @override
  String get vaultSyncSortSize => 'Largest first';

  @override
  String get vaultSyncSortModified => 'Newest first';

  @override
  String get vaultSyncSortStatus => 'Status';

  @override
  String get vaultSyncStatusInSync => 'In sync';

  @override
  String get vaultSyncStatusFolder => 'Folder';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deletions',
      one: '1 deletion',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Permanently delete $count items? Can\'t be undone.',
      one: 'Permanently delete 1 item? Can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'Results may be out of date after deleting. Compare again to refresh.';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count selected';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Open copy in $side';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Open folder';

  @override
  String get vaultSyncShowInFolderAction => 'Show in folder';

  @override
  String get vaultSyncDeleteFromBothAction => 'Delete from both storages';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left and $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Permanently deletes these items from $where, including folder contents. Can\'t be undone.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count items',
      one: 'Deleted 1 item',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return 'Deleted $deleted, but $failed couldn\'t be deleted';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Copied';

  @override
  String get vaultSyncCopyFailedMessage =>
      'Some items couldn\'t be copied. Check the transfer list for details.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'Couldn\'t open $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'Not in this storage';

  @override
  String get vaultSyncDetailsFolder => 'Folder';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Newer in $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count only in $storage';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count newer in $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Folder — only in $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'One-way copy';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Copies new and updated files in the direction shown; the source is unchanged.';

  @override
  String get vaultSyncDirectionMirror => 'Mirror sync';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Replaces the destination with an exact copy; destination-only items are deleted.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Copy → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Copy to $storage now';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Delete from $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Delete from $storage when syncing';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Only in $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Choose the first storage';

  @override
  String get vaultSyncChooseSecondStorage => 'Choose the second storage';

  @override
  String get vaultSyncChangeButton => 'Change';

  @override
  String get vaultSyncChooseButton => 'Choose';

  @override
  String get vaultSyncChooseStorageTitle => 'Choose a storage';

  @override
  String get vaultSyncChooseStorageHint =>
      'Pick a storage first, then the folder inside it to compare.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Current';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Folder in $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Direction';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Deletes files';

  @override
  String get vaultSyncDirectionSourceLabel => 'Source';

  @override
  String get vaultSyncDirectionTargetLabel => 'Target';

  @override
  String get vaultSyncDirectionSwapButton => 'Swap';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'Recommended';

  @override
  String get categoriesSectionTitle => 'Categories';

  @override
  String get categoryShortcutsTitle => 'Category shortcuts';

  @override
  String get categoryShortcutsEnable => 'Show category shortcuts';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Images, videos, audio and documents from all your storage, in the drawer';

  @override
  String get categoryShortcutsRestore => 'Restore default shortcuts';

  @override
  String get categorySourceAll => 'All storage';

  @override
  String get categorySourceTooltip => 'Choose source';

  @override
  String get categoryFolderStructure => 'Display original folder structure';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scanning… $count folders checked',
      one: 'Scanning… 1 folder checked',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'Nothing found in this category';

  @override
  String get categoryNoVaultsUnlocked => 'No vault is unlocked';

  @override
  String get categoryScanLimitReached =>
      'Results may be incomplete — the scan stopped at its limit.';

  @override
  String get categoryShareOneSource =>
      'Choose files from one storage at a time to share them.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files ready to paste',
      one: '1 file ready to paste',
    );
    return '$_temp0 — open a folder to paste';
  }

  @override
  String get categoryIndexInVaultsTitle => 'Keep category index in vaults';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Saved encrypted in each vault\'s configuration folder when you open a category, so files appear instantly next time. Nothing is saved on your phone.';

  @override
  String get categoryIndexClear => 'Clear category indexes';

  @override
  String get categoryIndexClearSubtitle =>
      'Removes the index from every unlocked vault';

  @override
  String get categoryIndexCleared => 'Category indexes cleared';

  @override
  String get lockFlushRefusedTitle => 'Couldn\'t write to the device';

  @override
  String lockFlushRefusedMessage(String name) {
    return '$name wasn\'t locked because the device didn\'t accept the latest changes. They\'re still waiting in the app. Check the connection and retry, or lock anyway and discard them.';
  }

  @override
  String get lockAnywayButton => 'Lock anyway';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries are not shown',
      one: '1 entry is not shown',
      zero: '0 entries are not shown',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Details';

  @override
  String get vaultListingSymbolicLinksTitle => 'Shortcuts';

  @override
  String get vaultListingSymbolicLinksNote =>
      'Shortcuts open their targets when tapped. Relative targets stay inside this vault; absolute or broken ones can\'t be opened.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Entries that are not shown';

  @override
  String get vaultListingHiddenEntriesBody =>
      'These entries exist in the vault but could not be listed. This most often happens when a sync app creates conflict copies (for example, \"name (1)\") or an upload has not finished. Cryptomator on a computer can resolve conflict copies. Nothing here has been changed or deleted.';

  @override
  String get vaultListingTargetUnreadable => '(target unreadable)';

  @override
  String get vaultListingLinkTargetCopied => 'Link target copied';

  @override
  String get galleryFilterTooltip => 'Filter';

  @override
  String get galleryFilterMenuOpen => 'Filter…';

  @override
  String get galleryFilterClearAll => 'Clear filters';

  @override
  String get galleryFilterClear => 'Clear';

  @override
  String get galleryFilterMatchAny => 'Match any';

  @override
  String get galleryFilterMatchAll => 'Match all';

  @override
  String get galleryFoldersMenu => 'Gallery folders';

  @override
  String get galleryFoldersHint =>
      'Choose which folders the gallery scans (subfolders included). With none chosen, the whole storage is scanned.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$shown of $total shown';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Total: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Reading photo details: $done of $total. Tags, places and cameras appear as it goes.';
  }

  @override
  String get galleryFilterSearchHint =>
      'Search tags, places, cameras, folders…';

  @override
  String get galleryFilterTapHint => 'Tap to show only, long-press to hide.';

  @override
  String get galleryFilterGroupBy => 'Group by';

  @override
  String galleryFilterShowAll(int count) {
    return 'All $count';
  }

  @override
  String get galleryFilterShowFewer => 'Fewer';

  @override
  String get galleryGroupNone => 'None';

  @override
  String get galleryGroupDay => 'Day';

  @override
  String get galleryGroupMonth => 'Month';

  @override
  String get galleryGroupYear => 'Year';

  @override
  String get galleryGroupFolder => 'Folder';

  @override
  String get galleryGroupType => 'Type';

  @override
  String get galleryGroupPlace => 'Place';

  @override
  String get galleryGroupCamera => 'Camera';

  @override
  String get galleryFilterSectionType => 'Type';

  @override
  String get galleryFilterSectionTags => 'Tags';

  @override
  String get galleryFilterSectionPlaces => 'Places';

  @override
  String get galleryFilterSectionCameras => 'Cameras';

  @override
  String get galleryFilterSectionRating => 'Rating';

  @override
  String get galleryFilterSectionSize => 'File size';

  @override
  String get galleryFilterSectionFolders => 'Folders';

  @override
  String get galleryFilterSectionMissing => 'Missing';

  @override
  String get galleryTypePhotos => 'Photos';

  @override
  String get galleryTypeVideos => 'Videos';

  @override
  String get galleryTypeAnimated => 'Animated';

  @override
  String get galleryOrientationLandscape => 'Landscape';

  @override
  String get galleryOrientationPortrait => 'Portrait';

  @override
  String get galleryOrientationSquare => 'Square';

  @override
  String get gallerySizeSmall => 'Under 1 MB';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => 'Over 10 MB';

  @override
  String get galleryMissingLocation => 'No location';

  @override
  String get galleryMissingTags => 'No tags';

  @override
  String get galleryMissingCamera => 'No camera info';

  @override
  String get galleryMissingDateTaken => 'No date taken';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Nearest city, within $km km';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'No city within $km km: grouped by coordinates';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Back up key files when unlocking';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Keeps a copy of masterkey.cryptomator and vault.cryptomator next to the originals, like Cryptomator on desktop. Applies from the next unlock. Read-only sessions never write.';

  @override
  String get cryptomatorUpgradeTitle => 'Upgrade vault format';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'This vault uses the older format 7.';

  @override
  String get cryptomatorUpgradeLockFirst => 'Lock the vault to upgrade it';

  @override
  String get cryptomatorUpgradeWarning =>
      'Upgrading changes this vault to format 8. It cannot be undone, and Cryptomator versions older than 1.6 will no longer be able to open the vault afterwards.\n\nA copy of the current key file is kept as masterkey.cryptomator.<id>.bkup. If another app syncs this vault, let it finish syncing first.';

  @override
  String get cryptomatorUpgradeConfirm => 'I understand this can\'t be undone';

  @override
  String get cryptomatorUpgradeAction => 'Upgrade';

  @override
  String get cryptomatorUpgradedMessage => 'Vault upgraded to format 8';

  @override
  String get cryptomatorUpgradeUnlockedError => 'Lock the vault first';

  @override
  String get cryptomatorConfigMissingWarning =>
      'vault.cryptomator is missing. If another app syncs this vault, wait for it to finish, then retry. Don\'t upgrade.';

  @override
  String get cryptomatorUpgradeFailedMessage => 'Could not upgrade the vault';

  @override
  String get newSymbolicLinkTitle => 'New symbolic link';

  @override
  String get symbolicLinkNameHint => 'Link name';

  @override
  String get symbolicLinkTargetHint => 'Points to';

  @override
  String get symbolicLinkTargetHelper =>
      'Stored as written. Relative targets resolve inside this vault when opened; absolute targets aren\'t followed.';

  @override
  String get symbolicLinkTargetTooLong =>
      'Target is too long (maximum 32,767 bytes)';

  @override
  String get symbolicLinkTargetInvalid =>
      'Target can\'t contain a null character';

  @override
  String get symbolicLinkNameTaken =>
      'A file, folder or link with this name already exists';

  @override
  String get deleteSymbolicLinkTitle => 'Delete symbolic link?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'Delete the link \"$name\"? Only the link is removed, not what it points to.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Rename symbolic link';

  @override
  String get symbolicLinkBrowseTarget => 'Browse vault';

  @override
  String get symbolicLinkSelectTargetTitle => 'Choose shortcut target';

  @override
  String get symbolicLinkSelectThisFolder => 'Select this folder';

  @override
  String get symbolicLinkPickerLoadError => 'Couldn\'t load this folder';

  @override
  String get shortcutBadge => 'Shortcut';

  @override
  String get emptyFolder => 'This folder is empty';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Use a relative path inside this container. The target may be missing; renaming or deleting the link doesn\'t change it.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'Target must be a relative path that stays inside this container.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'Can\'t build a relative target from here. Type the target instead.';

  @override
  String get editMetadataAction => 'Edit metadata';

  @override
  String get editTagsAction => 'Edit tags';

  @override
  String get editDateTimeAction => 'Edit date & time';

  @override
  String get removeMetadataAction => 'Remove metadata';

  @override
  String get metadataFormatsNote =>
      'Tags, dates and removal are written into JPEG, PNG and WebP images, and dates into HEIC. Other files only get a new modified date.';

  @override
  String get metadataReadOnlyMessage => 'This vault is read-only';

  @override
  String get tagsAddHint => 'Add tags, separated by commas';

  @override
  String get tagsNoneYet => 'No tags yet';

  @override
  String get dateModeSet => 'Set';

  @override
  String get dateModeShift => 'Shift';

  @override
  String get dateModeFromModified => 'From modified date';

  @override
  String get dateModeFromName => 'From file name';

  @override
  String get dateShiftLater => 'Later';

  @override
  String get dateShiftEarlier => 'Earlier';

  @override
  String get dateDaysLabel => 'Days';

  @override
  String get dateHoursLabel => 'Hours';

  @override
  String get dateMinutesLabel => 'Minutes';

  @override
  String get dateAlsoSetModified => 'Also set the file\'s modified date';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched of $total file names contain a date';
  }

  @override
  String get stripExifLabel => 'Exif (camera, date, location)';

  @override
  String get stripXmpLabel => 'XMP (tags, rating, edit data)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (captions, credits)';

  @override
  String get stripCommentsLabel => 'Comments';

  @override
  String get stripIccLabel => 'Colour profile (may change colours)';

  @override
  String get stripKeepOrientationLabel => 'Keep orientation';

  @override
  String get stripKeepOrientationDesc =>
      'Without it, photos taken sideways may show rotated';

  @override
  String get stripWarning => 'This rewrites the files and cannot be undone.';

  @override
  String metadataProgress(int done, int total) {
    return 'Updating $done of $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files updated',
      one: '1 file updated',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Nothing needed changing';

  @override
  String metadataResultSkipped(int count) {
    return '$count skipped (not supported)';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count failed';
  }

  @override
  String get showNoMediaFoldersLabel => 'Show .nomedia folders';

  @override
  String get showNoMediaFoldersDesc =>
      'Include folders marked with .nomedia, which gallery apps normally skip';

  @override
  String get motionPhotoCopyNote =>
      'The edited copy is a still image. The original file, its EXIF metadata and any embedded video are unchanged.';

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
      'Deletes saved photo details. The index is rebuilt as you browse.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Deletes saved track details. Music Mode rebuilds the index next time it opens.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'App-storage copy cleared. Open the vault with write access to clear its in-vault index copy.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Deletes cached thumbnails for Local Storage. They\'re regenerated as you browse media.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Detected: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Looks unencrypted; this tool needs an encrypted container';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'Not detected automatically; assuming VeraCrypt';

  @override
  String get vcToolsManualFormat => 'Set manually';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'Not enough free space on the device for this size.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'New size: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'New size: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'File size';

  @override
  String get vcToolsCurrentSize => 'Current size';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Free on device: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead => 'Set exact total size instead';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'For a disk image (VHD/VHDX), enter the new total virtual disk size, not the file size.';

  @override
  String get vcToolsNewTotalSize => 'New total size';

  @override
  String get vcToolsAddSize => 'Add';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Double';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'The new size must be larger than the current size.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'Not enough free space on the device.';

  @override
  String get vcToolsContainerSectionHeader => 'Container';

  @override
  String get vcToolsCredentialsSectionHeader => 'Credentials';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Volume options';

  @override
  String get vcToolsDetectingFormat => 'Detecting…';

  @override
  String get indexesAndThumbnailsTitle => 'Indexes & thumbnails';

  @override
  String get resetFileManagerSettingsTitle => 'Reset file manager settings?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Resets every option on this screen to its default, including tabs, layout, toolbar, grid, thumbnail, viewer and skin settings. Files, bookmarks and per-folder choices are unchanged.';

  @override
  String get dropImportOverlayLabel => 'Drop to import into this folder';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dropped items can’t be imported',
      one: '1 dropped item can’t be imported',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Drop a container or vault folder to add it';

  @override
  String get dropVaultUnsupported =>
      'Drop container files, or a single vault folder.';

  @override
  String get pathFieldHint => 'Type a path';

  @override
  String get editPathTooltip => 'Edit path';

  @override
  String get goToPathTooltip => 'Go';

  @override
  String get pathOutsideStorage => 'That path is outside this storage';

  @override
  String pathNotFound(String path) {
    return 'Path not found: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'Open in new window';

  @override
  String get storageLocationLabel => 'Storage location';

  @override
  String get storageLocationPicked => 'Choose location';

  @override
  String get storageLocationAppStorage => 'App storage';

  @override
  String get appStorageCreateNote =>
      'Kept in the app\'s private storage, where only this app can reach it. Uninstalling the app or clearing its data deletes it, so back up anything important.';

  @override
  String get vaultNameLabel => 'Vault name';

  @override
  String get vaultNameRequired => 'Vault name is required';

  @override
  String get moveToAppStorageTile => 'Move to app storage';

  @override
  String get moveToAppStorageSubtitle =>
      'Keep this vault inside the app\'s private storage';

  @override
  String get moveOutOfAppStorageTile => 'Move out of app storage';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Save this vault to a location you choose';

  @override
  String get relocateSaveChangesFirst =>
      'Save or discard your changes before moving the vault.';

  @override
  String get relocateToAppStorageTitle => 'Move to app storage?';

  @override
  String get relocateToAppStorageBody =>
      'The vault is copied into the app\'s private storage and verified byte for byte first. Your saved password and settings move with it.';

  @override
  String get relocateFromAppStorageTitle => 'Move out of app storage?';

  @override
  String get relocateFromAppStorageBody =>
      'You choose where to save the vault. It\'s copied there and verified byte for byte first. Your saved password and settings move with it.';

  @override
  String get appStorageRiskNote =>
      'Vaults in app storage are deleted if you uninstall the app, clear its data or run the emergency wipe. Back up anything important.';

  @override
  String get relocateDeleteOriginal =>
      'Delete the original once the copy is verified';

  @override
  String get relocatePhaseCopying => 'Copying and checking the vault…';

  @override
  String get relocatePhaseSwitching => 'Switching to the new location…';

  @override
  String get relocatePhaseFinishing => 'Finishing up…';

  @override
  String get relocatedToAppStorage => 'Vault moved to app storage.';

  @override
  String get relocatedFromAppStorage => 'Vault moved out of app storage.';

  @override
  String get relocateNoteBiometricsDropped =>
      'Biometric unlock couldn\'t be carried over. Unlock with the password and set up biometrics again.';

  @override
  String get relocateNoteAutomationReset =>
      'Automation access was reset for this vault. Turn it on again in its automation settings.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'The original could not be deleted and is still at its old location. You can delete it yourself.';

  @override
  String get relocateErrorUnlocked => 'Lock the vault before moving it.';

  @override
  String get relocateErrorUnsupported => 'This kind of vault cannot be moved.';

  @override
  String get relocateErrorSplit =>
      'Split containers cannot be moved. Join the parts first.';

  @override
  String get relocateErrorNotVaultFolder =>
      'This folder does not contain a vault\'s configuration file.';

  @override
  String get relocateErrorVerifyFailed =>
      'The copy didn\'t match the original and was discarded. Nothing changed.';

  @override
  String get relocateErrorSwitchFailed =>
      'The copy was made but the app couldn\'t switch to it, so it was removed. Nothing changed.';

  @override
  String relocateErrorGeneric(String details) {
    return 'Could not move the vault. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'Delete this vault?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '\"$name\" is stored inside the app, so removing it deletes it permanently. No other copy exists unless you made a backup.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Move out instead';

  @override
  String get deleteAppStorageVaultFailed => 'The vault could not be deleted.';

  @override
  String get dateModeToModified => 'Modified from date taken';

  @override
  String get dateToModifiedNote =>
      'Sets each file\'s modified date to its date taken. Files without one are skipped. The files themselves aren\'t changed.';

  @override
  String get dashboardColumnFree => 'Free space';

  @override
  String get dashboardColumnUsage => 'Used';

  @override
  String get newTabBehaviorLabel => 'When opening a new tab';

  @override
  String get newTabBehaviorDuplicate => 'Duplicate the current tab';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Opens a copy of the tab in front, in the same place.';

  @override
  String get newTabBehaviorPrompt => 'Ask where to open';

  @override
  String get newTabBehaviorPromptDesc =>
      'Shows a list of available places to choose from.';

  @override
  String get newTabBehaviorSpecificStorage => 'Open a specific location';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Always opens the location chosen below. If it can\'t be opened, you\'re asked instead.';

  @override
  String get newTabStorageLabel => 'Location for new tabs';

  @override
  String get newTabStorageUnavailable => 'Location not available';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Opened read-only because Android only granted read access to this file.';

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
      'Some drives are listed but can\'t be opened. Reading a disk directly needs root or the \"disk\" group on Linux, or administrator rights on Windows.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb $items from $source to $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb $items from $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb $items to $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Speed: $speed/s';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Time remaining: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Items remaining: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Items remaining: $count';
  }

  @override
  String get drawerArrangeTitle => 'Arrange side menu';

  @override
  String get drawerArrangeRestore => 'Restore default order';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Choose the order of vaults, bookmarks, storage and categories';

  @override
  String get backgroundRecordingVideoLabel => 'Recording video';

  @override
  String get backgroundRecordingAudioLabel => 'Recording audio';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Keep recording in the background';

  @override
  String get backgroundRecordingReturnLabel => 'Back to the recorder';

  @override
  String get backgroundRecordingBusyMessage =>
      'A recording is already in progress. Stop it before starting another.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'Customize Home';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Show, hide, and reorder Home page sections';

  @override
  String get homeArrangeRestore => 'Restore defaults';

  @override
  String get homeAllSectionsHiddenTitle => 'Nothing shown on Home';

  @override
  String get homeAllSectionsHiddenMessage =>
      'All sections are hidden. Customize Home here or long-press Home in the side menu.';

  @override
  String get homeBookmarksEmptyMessage => 'No bookmarks yet';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'Failed to load PDF in secure sandbox. Document cannot be displayed.';

  @override
  String get pdfViewerRendererCrashed =>
      'The PDF renderer stopped unexpectedly while processing this document. The document was closed to protect your vault.';

  @override
  String get quickCaptureSaveTargetTitle => 'Where should this be saved?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Vault';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Unlock a vault and save into it.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'App storage';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'No unlock needed. Stays encrypted inside the app until you move it to a vault.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Device folder';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Saved as a normal, unencrypted file in $folder. Other apps and anyone holding the phone can see it.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'The chosen folder can\'t be used any more. Choose it again in Quick Capture settings.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Saved to app storage. Move it to a vault when you have time.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Saved to $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => 'Save without unlocking';

  @override
  String get quickCaptureInboxToggleTitle => 'Offer app storage';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Keep captures encrypted inside the app until you have time to move them to a vault.';

  @override
  String get quickCaptureDeviceToggleTitle => 'Offer a device folder';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Saves unencrypted files that other apps can see. Only for captures you are fine leaving unprotected.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'No folder chosen';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'Unavailable. Choose the folder again.';

  @override
  String get quickCaptureInboxEntryTitle => 'Waiting captures';

  @override
  String get quickCaptureInboxEntryEmpty => 'Nothing is waiting';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'Waiting to move to a vault: $count';
  }

  @override
  String get captureInboxIntro =>
      'These were saved without unlocking a vault. They stay encrypted inside the app until you move them to a vault.';

  @override
  String get captureInboxEmpty => 'No captures are waiting.';

  @override
  String get captureInboxMoveAll => 'Move all to a vault';

  @override
  String get captureInboxMoveOne => 'Move to a vault';

  @override
  String get captureInboxPhoto => 'Photo';

  @override
  String get captureInboxUnreadableTitle => 'Can\'t be opened';

  @override
  String get captureInboxUnreadableHint =>
      'Its key is gone, so it can only be deleted.';

  @override
  String get captureInboxDeleteTitle => 'Delete this capture?';

  @override
  String get captureInboxDeleteBody =>
      'It will be wiped permanently. This can\'t be undone.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Moved to $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'Could not move every capture. The ones left are still here.';

  @override
  String get animatedThumbnailsLabel => 'Animated thumbnails';

  @override
  String get animatedThumbnailsOffOption => 'Off';

  @override
  String get animatedThumbnailsGifsOption => 'GIFs';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIFs and videos';

  @override
  String get quickCaptureDefaultTargetTitle => 'When saving';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Ask each time';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Same as last time';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Press and hold the ✓ button to choose a different place for just one capture.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Save to app storage right after each shot';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'No review and no questions: each photo or finished video is sealed into app storage at once, so you can keep shooting. Needs app storage turned on.';

  @override
  String get quickCaptureStashSavedToast => 'Saved to app storage';

  @override
  String get actionVerifyHash => 'Verify Hash';

  @override
  String get actionAnalyzeDirectory => 'Analyze Directory';

  @override
  String get fileOpDiskFullKept =>
      'Disk full — the files already copied were kept. Free up space, then resume.';

  @override
  String get fileOpDestinationFailing =>
      'The destination keeps rejecting writes, so the transfer was stopped. Files already copied were kept.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — not finished';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '$done of $total files done';
  }

  @override
  String get transferStopLock => 'Paused when the vault was locked';

  @override
  String get transferStopProcessEnded => 'Interrupted when the app was closed';

  @override
  String get transferResumeButton => 'Resume';

  @override
  String get transferRetryFailedButton => 'Retry failed files';

  @override
  String transferUnlockToResume(String name) {
    return 'Unlock $name to resume';
  }

  @override
  String transferNamesHidden(String name) {
    return 'File names are hidden until $name is unlocked';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done done · $failed failed · $pending waiting';
  }

  @override
  String get transferFileDone => 'Done';

  @override
  String get transferFileFailed => 'Failed';

  @override
  String get transferFilePending => 'Waiting';

  @override
  String get transferFileRunning => 'Copying';

  @override
  String get transferReasonSourceMissing => 'Original not found';

  @override
  String get transferReasonUnreadableSource => 'Original could not be read';

  @override
  String get transferReasonCopyFailed => 'Could not copy';

  @override
  String get transferReasonDestinationWrite =>
      'Could not write to the destination';

  @override
  String get transferReasonDiskFull => 'Not enough space';

  @override
  String get transferReasonParentFolder => 'Its folder could not be created';

  @override
  String get transferReasonUnexpected => 'Unexpected error';

  @override
  String get transferReasonMoveFailed => 'Could not move';

  @override
  String get transferOriginalNotRemoved =>
      'Copied, but the original could not be removed';

  @override
  String get transferOriginalsKept =>
      'Originals are kept until every file has been copied';

  @override
  String get transferFileIncomplete =>
      'Incomplete file at the destination, replaced when you resume';

  @override
  String get transferDiscardTitle => 'Discard this transfer?';

  @override
  String get transferDiscardBody =>
      'Files already copied stay where they are. Nothing more will be copied or removed.';

  @override
  String get transferDiscardIncompleteBody =>
      'Files already copied stay where they are. Some files at the destination are incomplete and are not cleaned up once you discard this. Nothing more will be copied or removed.';

  @override
  String get transferDiscardConfirm => 'Discard';

  @override
  String get transferReasonSourceChanged => 'Original changed';

  @override
  String get transferReasonAccessDenied => 'Storage access needed';

  @override
  String transferStorageUnavailable(String name) {
    return '$name is not available';
  }

  @override
  String get localTransferRecordsTitle => 'Resume local copies after restart';

  @override
  String get localTransferRecordsSubtitle =>
      'Keep an encrypted record of unfinished copies between device folders';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'Level 2 also shreds app-storage vaults';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Off: the vault files stay on disk, forgotten by the app. On: they are zero-filled and deleted too. Level 3 always shreds them.';

  @override
  String get mountAppStorageVaultTitle => 'Add vault from app storage';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Find a vault in app storage by its password';

  @override
  String get appStorageRecoverTitle => 'App storage vault';

  @override
  String get appStorageRecoverBody =>
      'Enter a password. Every vault in app storage that it opens is added back to your list. If none opens, nothing happens and nothing is shown.';

  @override
  String get appStorageRecoverAction => 'Find and add vault';

  @override
  String get appStorageRecoverSearching => 'Searching app storage…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'Discard this delete?';

  @override
  String get transferDiscardDeleteBody =>
      'Items already deleted stay deleted. Nothing more will be deleted.';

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
  String get transferPickFolderAgain => 'Pick the folder again';

  @override
  String transferFolderAccessLost(String name) {
    return 'Access to $name was lost. Choose the folder again to continue.';
  }

  @override
  String get transferFolderNotSame =>
      'That is not the folder these files were copied to.';

  @override
  String get autoSyncIncludeLabel => 'Only sync items matching';

  @override
  String get autoSyncIncludeHelper =>
      'Leave empty to sync everything. One pattern per line: *.pdf picks those files anywhere; Photos picks everything inside folders with that name; Projects/2024 picks that path from the sync root. The skip list below still wins.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Delete vault files after export';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Vault-to-folder only. A vault file is deleted after the folder copy is committed and its SHA-256 matches. The folder copy is not encrypted.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'Remove files from the vault?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'With this on, every file this rule copies out of the vault is deleted from the vault once the copy in the folder is verified by SHA-256. The folder copy is then the only one left, and VaultExplorer does not encrypt it. Continue only if you want the vault copies removed.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'Not used while source files are deleted after copying.';

  @override
  String get transferImportPickAgain =>
      'Pick the files again to import the rest.';

  @override
  String get transferReasonInvalidName => 'Name not allowed here';

  @override
  String get transferArchiveRestart =>
      'Starts again from the beginning. A partial archive may be left behind.';

  @override
  String get transferExtractRestart =>
      'Starts again from the beginning. Some files may already be extracted.';

  @override
  String get transferArchiveRemovePartial => 'Remove partial archive';

  @override
  String get transferArchiveRemoveConfirm =>
      'Delete this archive? It was being written when the app stopped and may be incomplete.';

  @override
  String get dropImportCannotDropHere => 'Files can’t be dropped here.';

  @override
  String get sectionMessages => 'Messages';

  @override
  String get toastModeLabel => 'Pop-up messages';

  @override
  String get toastModeAll => 'All';

  @override
  String get toastModeAllDesc => 'Confirmations, warnings and errors';

  @override
  String get toastModeProblems => 'Problems only';

  @override
  String get toastModeProblemsDesc => 'Warnings and errors';

  @override
  String get toastModeOffDesc => 'Nothing, not even errors';

  @override
  String get mountLocationTitle => 'Mount location';

  @override
  String get mountLocationAutomatic => 'Automatic';

  @override
  String get mountLocationAutomaticWindows =>
      'A free drive letter, from Z: downwards';

  @override
  String get mountLocationAutomaticLinux =>
      'A folder in the app\'s data directory';

  @override
  String get mountLocationDriveLetter => 'Drive letter';

  @override
  String get mountLocationDriveLetterHint =>
      'The first vault gets this letter; the next ones take the free letters after it';

  @override
  String get mountLocationFolder => 'Folder';

  @override
  String get mountLocationFolderHint =>
      'Each vault is mounted as its own sub-folder of the folder you choose';

  @override
  String get mountFolderTitle => 'Mount folder';

  @override
  String get desktopExposeVaultWindowsTitle => 'Expose as drive or folder';

  @override
  String get desktopExposeVaultLinuxTitle => 'Expose as folder';

  @override
  String get desktopExposeVaultSubtitle =>
      'Make decrypted files available in the system file manager while unlocked';

  @override
  String get desktopDefaultExposeTitle => 'Expose vaults when unlocked';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Automatically mount vaults as a drive or folder unless customized per vault';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Automatically mount vaults as folders unless customized per vault';

  @override
  String get mountLocationUseGlobalDefault => 'Use global default';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'Follows Settings ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => 'Auto (Z: downwards)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Default app folder';

  @override
  String get mountLocationChooseFolder => 'Choose folder…';

  @override
  String get desktopMountActiveAtLabel => 'Mounted at';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'System mounting unavailable: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'Expose in file manager';

  @override
  String get desktopExposedFolderSettingsMenu => 'OS mount settings';

  @override
  String get mirrorCacheSettingsTitle => 'Storage cache';

  @override
  String get mirrorCacheSettingsSubtitle =>
      'Temporary copies of external files';

  @override
  String get mirrorCacheExplain =>
      'Files from cloud and other external folders are copied here while in use. SD cards and USB drives are read directly.';

  @override
  String get mirrorCacheInUseTitle => 'In use';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used of $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Clear cache';

  @override
  String get mirrorCacheClearSubtitle => 'Files are fetched again when needed';

  @override
  String mirrorCacheClearedMessage(String size) {
    return 'Freed $size';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'Couldn\'t clear the cache';

  @override
  String get mirrorCacheLimitSection => 'Size limit';

  @override
  String get mirrorCacheLimitAuto => 'Automatic';

  @override
  String get mirrorCacheLimitAutoSubtitle => 'Adapts to free space';

  @override
  String get mirrorCacheLoadFailed => 'Cache info unavailable';

  @override
  String get trayMenuNewWindow => 'New window';

  @override
  String get sectionMusicPlayer => 'Music player';

  @override
  String get useWaveformTimelineTitle => 'Waveform timeline';

  @override
  String get useAmbientBackgroundTitle => 'Ambient background';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Tint the music players\' background with colors from the cover art.';

  @override
  String get exposureLockConflictTitle => 'Locks before other apps can use it';

  @override
  String get exposureLockConflictMessage =>
      'A vault set to “Immediately” locks the moment you leave this app, and other apps can only reach an exposed vault while this app is in the background. “Screen Lock Only” keeps it available until the screen turns off.';

  @override
  String get exposureLockConflictUseScreenLockOnly => 'Use Screen Lock Only';

  @override
  String get exposureLockConflictKeepImmediately => 'Keep Immediately';

  @override
  String get exposureLockConflictHint =>
      'Set to “Immediately”, this vault locks as soon as you leave the app, so other apps can’t use it. “Screen Lock Only” keeps it available until the screen turns off.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Locks when you lock your computer or it goes to sleep, and when you return to the app after leaving it';

  @override
  String get exposureLockConflictHintInherited =>
      'This vault follows the app-wide “Immediately” lock, so it locks as soon as you leave the app and other apps can’t use it. “Screen Lock Only” keeps it available until the screen turns off.';

  @override
  String get sectionReset => 'Reset';

  @override
  String get eraseAppDataTitle => 'Erase all app data';

  @override
  String get eraseAppDataSubtitle =>
      'Delete settings, saved passwords and the vault list from this computer. Vault files are kept.';

  @override
  String get eraseAppDataConfirmBody =>
      'This deletes your settings, app lock, saved passwords and vault list for this user account. Vault files are not deleted. Close any other running copy of VaultExplorer first. The app closes when it is done. This cannot be undone.';

  @override
  String get eraseAppDataConfirmAction => 'Erase and close';

  @override
  String get eraseAppDataLockFirst =>
      'Lock all vaults before erasing app data.';

  @override
  String eraseAppDataFailed(String items) {
    return 'Some data could not be erased. Close VaultExplorer and remove it by hand:\n$items';
  }

  @override
  String get defaultFolderSetTitle => 'Set as default destination folder';

  @override
  String get defaultFolderSetSubtitle =>
      'This folder is selected automatically next time. You can still pick a different one for any single run.';

  @override
  String get defaultFolderBadge => 'Default';

  @override
  String get chooseDifferentFolderButton => 'Choose a different folder';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Use default folder: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Clear default';

  @override
  String get defaultFolderUnavailableMessage =>
      'The default folder is no longer available. Choose a folder again.';

  @override
  String get defaultFolderSheetTitle => 'Destination folder';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Save to $folder';
  }

  @override
  String get qrImportDialogTitle => 'Import QR code';

  @override
  String get qrImportDialogHint =>
      'Choose a picture of the QR code, or paste a screenshot with Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'Choose picture…';

  @override
  String get qrImportPasteFromClipboard => 'Paste from clipboard';

  @override
  String get qrImportReading => 'Reading the picture…';

  @override
  String get qrImportNoCodeFound =>
      'No QR code was found in that picture. Try a sharper or larger one.';

  @override
  String get qrImportUnsupportedPicture =>
      'That kind of picture can’t be read. Use a PNG, JPEG or WebP.';

  @override
  String get qrImportClipboardEmpty => 'The clipboard doesn’t hold a picture.';

  @override
  String get qrImportFailed => 'That picture couldn’t be read.';

  @override
  String get qrImportPictureTypes => 'Pictures';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'From a picture or the clipboard: a single code or a Google Authenticator transfer QR code';

  @override
  String get maskHideAfterTitle => 'Hide vault after leaving';

  @override
  String get maskHideAfterConfirmTitle => 'Keep the vault open after leaving?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Anyone using your unlocked phone can open the vault during this time. Turning the screen off, or holding the title, hides it.';

  @override
  String get maskHideAfterConfirmButton => 'Keep open';

  @override
  String get maskHideAfterLockConflictTitle => 'Vaults lock when you leave';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'Their tabs close the moment you leave the app, so only local storage stays in view. Lock vaults after $time instead?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Lock after $time';
  }

  @override
  String get credentialsSectionHeader => 'Autofill & passkeys';

  @override
  String get credentialsAutofillTitle => 'Autofill';

  @override
  String get credentialsPasskeysTitle => 'Passkeys';

  @override
  String get credentialsPasskeysSubtitle => 'Set in Android settings';

  @override
  String get credentialsKeyboardTitle => 'Private keyboard';

  @override
  String get credentialsStatusOn => 'On';

  @override
  String get credentialsStatusOff => 'Off';

  @override
  String get credentialsVerifyTitle => 'Verify before filling';

  @override
  String get credentialsKeyboardLettersTitle => 'Letters on private keyboard';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Adds an ABC key for typing by hand';

  @override
  String get credentialsOpenFailed => 'Couldn’t open settings';

  @override
  String get fieldPasskey => 'Passkey';

  @override
  String get credentialsAutoLockHint =>
      'Auto-lock “Immediately” closes vaults before they can fill.';

  @override
  String get authenticatorTabCodes => 'Codes';

  @override
  String get authenticatorTabItems => 'All items';

  @override
  String get itemsFilterAll => 'All';

  @override
  String get itemsAllVaults => 'All vaults';

  @override
  String get itemsSortRecentlyModified => 'Recently modified';

  @override
  String get itemsEmptyStateTitle => 'No items yet';

  @override
  String get itemsEmptyStateMessage =>
      'Logins, notes, cards and other secure items from your unlocked vaults appear here.';

  @override
  String get secureItemsTitle => 'Secure items';

  @override
  String get customFieldsSectionLabel => 'Custom fields';

  @override
  String get addCustomField => 'Add custom field';

  @override
  String get customFieldNameLabel => 'Field name';

  @override
  String get customFieldValueLabel => 'Value';

  @override
  String get customFieldHideValue => 'Hide value';

  @override
  String get customFieldNameRequired => 'Give every custom field a name.';

  @override
  String customFieldNameInUse(String name) {
    return 'There is already a field called \"$name\".';
  }

  @override
  String get qrResultAuthenticatorCode => 'Authenticator code';

  @override
  String get qrResultAuthenticatorExport => 'Authenticator export';

  @override
  String get qrResultAgeFile => 'Age file';

  @override
  String get qrResultLink => 'Link';

  @override
  String get qrResultSms => 'Text message';

  @override
  String get qrResultWifi => 'Wi-Fi network';

  @override
  String get qrResultContact => 'Contact card';

  @override
  String get qrResultText => 'Text';

  @override
  String get qrActionCopyPassword => 'Copy password';

  @override
  String get qrActionSaveFile => 'Save file';

  @override
  String get qrNeedsVault => 'Unlock a vault first';

  @override
  String get qrOpenFailed => 'Nothing can open this';

  @override
  String get qrSaveFailed => 'Couldn’t save';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Accounts found: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'Import into “$vault”?';
  }

  @override
  String qrFileSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get decryptPromptTitle => 'Encrypted file';

  @override
  String get decryptPromptViewOnly => 'View only';

  @override
  String get decryptPromptViewOnlyHint =>
      'Decrypted in memory. No file is created.';

  @override
  String get decryptPromptDecryptHere => 'Decrypt here';

  @override
  String get decryptPromptDeleteEncrypted =>
      'Delete the encrypted file afterwards';

  @override
  String get decryptPromptTooLarge =>
      'Too large to view without saving. Use “Decrypt here”.';

  @override
  String get decryptPromptFailed => 'Couldn’t decrypt the file';

  @override
  String get decryptPromptDone => 'File decrypted';

  @override
  String get otpQrWarning => 'Anyone who scans it can generate your codes.';

  @override
  String get otpQrShow => 'Show';

  @override
  String get otpQrFailed => 'Couldn’t make a QR code';

  @override
  String get additionalWebsiteLabel => 'Additional website';

  @override
  String get addWebsiteButton => 'Add website';

  @override
  String get passkeysSectionLabel => 'Passkeys';

  @override
  String get passkeyRemovalHint =>
      'Removed passkeys are deleted when you save. This can\'t be undone.';

  @override
  String get attachmentsSectionLabel => 'Attachments';

  @override
  String get attachFileButton => 'Attach file';

  @override
  String attachmentsTooLarge(int limit) {
    return 'An item can hold up to $limit MB of files.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'Couldn\'t read $name.';
  }

  @override
  String get attachmentSaveCopy => 'Save a copy';

  @override
  String attachmentSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get attachmentSaveFailed => 'Couldn\'t save the file.';

  @override
  String get attachmentCopyTitle => 'Save an unencrypted copy?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name will be saved outside the vault, where it isn\'t encrypted. A file with the same name in that folder is replaced.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count attached files aren\'t included: only KeePass (.kdbx) exports can hold files.',
      one:
          '1 attached file isn\'t included: only KeePass (.kdbx) exports can hold files.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Passkeys that app can\'t sign in with (unsupported key type): $count. Keep them in your vault too.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Optional. Leave empty to export without encryption.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Codes this app can\'t take, left out: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'Show QR codes';

  @override
  String get passwordInterchangeQrInstructions =>
      'In Google Authenticator, choose Transfer accounts, then Import accounts, and scan each code.';

  @override
  String get passwordInterchangeQrFailed => 'This QR code couldn\'t be drawn.';

  @override
  String get textEditorEditSource => 'Edit source';

  @override
  String get keyboardShortcutsTitle => 'Keyboard shortcuts';

  @override
  String get keyboardShortcutsSubtitle => 'View and rebind keyboard shortcuts';

  @override
  String get keyboardShortcutsSearchHint => 'Search shortcuts or keys';

  @override
  String get keyboardShortcutsFilterAll => 'All';

  @override
  String get keyboardShortcutsResetAll => 'Reset all';

  @override
  String get keyboardShortcutsResetAllTitle => 'Reset all shortcuts?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'This restores every keyboard shortcut back to its default key binding.';

  @override
  String get keyboardShortcutsResetOneTooltip => 'Reset to default';

  @override
  String get keyboardShortcutsModifiedLabel => 'Modified';

  @override
  String get keyboardShortcutsUnboundLabel => 'Unbound';

  @override
  String get keyboardShortcutsFixedLabel => 'Fixed';

  @override
  String get keyboardShortcutsNoResults => 'No matching shortcuts';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count shortcut conflicts detected. Rebind or clear the highlighted keys.',
      one: '1 shortcut conflict detected. Rebind or clear the highlighted key.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'Conflicts with $other';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'Press a key combination';

  @override
  String get keyboardShortcutsRebindHint =>
      'Press Esc to cancel, or use a button below to clear or reset.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Current: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'Default: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Clear';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Use Esc';

  @override
  String get keyboardShortcutsReplaceButton => 'Replace';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys is already used by \"$action\" ($group). Replacing will unbind it there.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys is already used by $others. Replacing will unbind it there.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'App & Tabs';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'File Manager';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Media Viewer';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Text Editor';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'PDF Viewer';

  @override
  String get keyboardShortcutsGroupComicReader => 'Comic & Book Reader';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Image Editor';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Authenticator';

  @override
  String get shortcutAppOpenSettings => 'Open settings';

  @override
  String get shortcutAppShowShortcuts => 'Show keyboard shortcuts';

  @override
  String get shortcutAppNewWindow => 'New window';

  @override
  String get shortcutTabNew => 'New tab';

  @override
  String get shortcutTabClose => 'Close tab';

  @override
  String get shortcutTabNext => 'Next tab';

  @override
  String get shortcutTabPrevious => 'Previous tab';

  @override
  String get shortcutTabJump => 'Jump to tab 1–8 / last tab';

  @override
  String get shortcutBrowserBack => 'Back';

  @override
  String get shortcutBrowserForward => 'Forward';

  @override
  String get shortcutBrowserUp => 'Up one folder';

  @override
  String get shortcutBrowserEditPath => 'Edit path';

  @override
  String get shortcutBrowserSearch => 'Search in folder';

  @override
  String get shortcutBrowserRefresh => 'Refresh';

  @override
  String get shortcutBrowserNewFolder => 'New folder';

  @override
  String get shortcutBrowserSelectAll => 'Select all';

  @override
  String get shortcutBrowserCopy => 'Copy';

  @override
  String get shortcutBrowserCut => 'Cut';

  @override
  String get shortcutBrowserPaste => 'Paste';

  @override
  String get shortcutBrowserRename => 'Rename';

  @override
  String get shortcutBrowserDelete => 'Delete';

  @override
  String get shortcutBrowserOpen => 'Open selected item';

  @override
  String get shortcutBrowserClearSelection => 'Clear selection';

  @override
  String get shortcutBrowserJumpFirst => 'Jump to first item';

  @override
  String get shortcutBrowserJumpLast => 'Jump to last item';

  @override
  String get shortcutBrowserArrows => 'Move selection (hold Shift to extend)';

  @override
  String get shortcutBrowserTypeAhead => 'Jump to item by name';

  @override
  String get shortcutBrowserTypeAheadKey => 'Type letters';

  @override
  String get shortcutMediaPlayPause => 'Play / pause';

  @override
  String get shortcutMediaSeekBack => 'Seek back 5s / previous image';

  @override
  String get shortcutMediaSeekForward => 'Seek forward 5s / next image';

  @override
  String get shortcutMediaSeekHint => 'Hold Shift to seek 30s in video';

  @override
  String get shortcutMediaSeekBack10 => 'Seek back 10s';

  @override
  String get shortcutMediaSeekForward10 => 'Seek forward 10s';

  @override
  String get shortcutMediaVolumeUp => 'Volume up';

  @override
  String get shortcutMediaVolumeDown => 'Volume down';

  @override
  String get shortcutMediaMute => 'Mute / unmute';

  @override
  String get shortcutMediaSpeedDown => 'Slower playback';

  @override
  String get shortcutMediaSpeedUp => 'Faster playback';

  @override
  String get shortcutMediaJumpStart => 'Jump to start';

  @override
  String get shortcutMediaJumpEnd => 'Jump to end';

  @override
  String get shortcutMediaSubtitles => 'Toggle subtitles';

  @override
  String get shortcutMediaAbLoop => 'A-B loop';

  @override
  String get shortcutMediaNext => 'Next file';

  @override
  String get shortcutMediaPrevious => 'Previous file';

  @override
  String get shortcutMediaCopyImage => 'Copy image to clipboard';

  @override
  String get shortcutMediaRotate => 'Rotate 90°';

  @override
  String get shortcutMediaFileInfo => 'File info';

  @override
  String get shortcutMediaBookmark => 'Bookmark';

  @override
  String get shortcutMediaThumbnails => 'Thumbnail carousel';

  @override
  String get shortcutMediaOpenWith => 'Open with app';

  @override
  String get shortcutMediaRename => 'Rename';

  @override
  String get shortcutMediaDelete => 'Delete';

  @override
  String get shortcutMediaToggleUi => 'Show / hide controls';

  @override
  String get shortcutMediaFullscreen => 'Toggle fullscreen';

  @override
  String get shortcutMediaClose => 'Close carousel / viewer';

  @override
  String get shortcutMediaJumpPercent => 'Jump to 0%–90% of video';

  @override
  String get shortcutEditorSave => 'Save';

  @override
  String get shortcutEditorFind => 'Find';

  @override
  String get shortcutEditorFindNext => 'Find next (rich text)';

  @override
  String get shortcutEditorFindPrevious => 'Find previous (rich text)';

  @override
  String get shortcutEditorGoToLine => 'Go to line';

  @override
  String get shortcutEditorUndo => 'Undo';

  @override
  String get shortcutEditorRedo => 'Redo';

  @override
  String get shortcutEditorSelectAll => 'Select all';

  @override
  String get shortcutEditorToggleComment => 'Toggle comment';

  @override
  String get shortcutEditorWordWrap => 'Toggle word wrap';

  @override
  String get shortcutEditorMoveLineUp => 'Move line up';

  @override
  String get shortcutEditorMoveLineDown => 'Move line down';

  @override
  String get shortcutEditorIndent => 'Indent';

  @override
  String get shortcutEditorOutdent => 'Outdent';

  @override
  String get shortcutEditorCloseTab => 'Close tab';

  @override
  String get shortcutEditorNextTab => 'Next tab';

  @override
  String get shortcutEditorPreviousTab => 'Previous tab';

  @override
  String get shortcutPdfFind => 'Find';

  @override
  String get shortcutPdfFindNext => 'Find next';

  @override
  String get shortcutPdfFindPrevious => 'Find previous';

  @override
  String get shortcutPdfPrint => 'Print';

  @override
  String get shortcutPdfZoomIn => 'Zoom in';

  @override
  String get shortcutPdfZoomOut => 'Zoom out';

  @override
  String get shortcutPdfFitZoom => 'Fit to window';

  @override
  String get shortcutPdfCopy => 'Copy selection';

  @override
  String get shortcutPdfSelectAll => 'Select all';

  @override
  String get shortcutPdfPageNext => 'Next screen';

  @override
  String get shortcutPdfPagePrevious => 'Previous screen';

  @override
  String get shortcutPdfFirstPage => 'First page';

  @override
  String get shortcutPdfLastPage => 'Last page';

  @override
  String get shortcutPdfScroll => 'Scroll vertically';

  @override
  String get shortcutPdfPanOrTurn => 'Pan or turn page';

  @override
  String get shortcutPdfClose => 'Close find or viewer';

  @override
  String get shortcutComicNextPage => 'Next page';

  @override
  String get shortcutComicPreviousPage => 'Previous page';

  @override
  String get shortcutComicScrollDown => 'Scroll down';

  @override
  String get shortcutComicScrollUp => 'Scroll up';

  @override
  String get shortcutComicFirstPage => 'First page';

  @override
  String get shortcutComicLastPage => 'Last page';

  @override
  String get shortcutComicTurnDirection =>
      'Turn page (follows reading direction)';

  @override
  String get shortcutComicClose => 'Close reader';

  @override
  String get shortcutImageEditorUndo => 'Undo';

  @override
  String get shortcutImageEditorSave => 'Save';

  @override
  String get shortcutImageEditorClose => 'Cancel tool or close';

  @override
  String get shortcutAuthSearch => 'Focus search';

  @override
  String get shortcutAuthRefresh => 'Refresh';

  @override
  String get rootFolderFull =>
      'The top folder is full, even though there is free space. Delete some files there or move them into a subfolder, then try again.';

  @override
  String get externalReadCompatTitle => 'External app compatibility mode';

  @override
  String get externalReadCompatSubtitle =>
      'Fixes black screens or playback failures in external apps on devices where streaming fails. Slower to open: decrypts the whole file first, needs free space equal to file size + 256 MB, and writes an unlinked temporary copy to app-private storage (wiped when the vault locks).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'Couldn\'t update external app compatibility mode';

  @override
  String get externalReadPrepareTitle => 'Preparing file…';

  @override
  String get externalReadPrepareStarting => 'Preparing…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done of $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Cancelling…';

  @override
  String get externalReadCacheTitle => 'Temporary copies';

  @override
  String get externalReadCacheSubtitle =>
      'Clears cached copies even while vaults stay unlocked. External apps currently reading one will stop and need to reopen it.';

  @override
  String get externalReadCacheClearButton => 'Clear';

  @override
  String get externalReadCacheLoadFailed => 'Usage unavailable';

  @override
  String get textEditorDefaultEncodingLabel => 'Default encoding';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Used for files without a BOM that are not valid UTF-8';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '$encoding is not supported on this platform; using UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => 'Search encodings…';
}
