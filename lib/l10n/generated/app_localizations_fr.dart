// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'Afficher l’invite de connexion USB';

  @override
  String get usbAttachPromptSubtitle =>
      'Afficher l\'invite d\'Android au branchement d\'une clé USB. « Monter une clé USB » reste disponible si désactivé.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'Impossible de modifier le réglage de connexion USB.';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get search => 'Rechercher';

  @override
  String get goBack => 'Retour';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Aller à la page';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Numéro de page (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Page';

  @override
  String get pdfViewerGoButton => 'Aller';

  @override
  String get pdfViewerPrintTooltip => 'Imprimer le document';

  @override
  String get pdfViewerPrintFailed => 'Échec de l’impression';

  @override
  String get pdfViewerLoadingDocument => 'Chargement du document…';

  @override
  String get pdfViewerCannotOpenTitle => 'Impossible d\'ouvrir le PDF';

  @override
  String get pdfViewerEditUnavailable =>
      'La modification n\'est pas disponible pour ce document';

  @override
  String get paste => 'Coller';

  @override
  String get clear => 'Effacer';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — Appuyez pour les détails, appui long pour coller';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — Détails du presse-papiers';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Source : $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Coffre';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count éléments supplémentaires',
      one: '+1 élément supplémentaire',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Paramètres avancés';

  @override
  String get encryptionAlgorithmLabel => 'Algorithme de chiffrement';

  @override
  String get hashAlgorithmLabel => 'Algorithme de hachage';

  @override
  String get clipboardVerbCopying => 'Copie';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' depuis \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste => 'Ouvrez un conteneur pour coller';

  @override
  String get keyfilesOptionalLabel => 'Fichiers-clés (facultatif)';

  @override
  String get addFile => 'Ajouter un fichier';

  @override
  String get noKeyfilesAttached => 'Aucun fichier-clé joint';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transferts',
      one: '1 transfert',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel =>
      'Taille des miniatures (résolution)';

  @override
  String get jpegCompressionQualityLabel => 'Qualité de compression JPEG';

  @override
  String get done => 'Terminé';

  @override
  String get confirm => 'Confirmer';

  @override
  String get couldNotPickKeyfiles =>
      'Impossible de sélectionner les fichiers-clés';

  @override
  String get filesystemLabelEncryptedVault => 'ce coffre chiffré';

  @override
  String get filesystemLabelThisContainer => 'ce conteneur';

  @override
  String get nounFile => 'fichier';

  @override
  String get nounFolder => 'dossier';

  @override
  String get nounFileCapitalized => 'Fichier';

  @override
  String get nounFolderCapitalized => 'Dossier';

  @override
  String get unitBytes => 'octets';

  @override
  String get unitCharacters => 'caractères';

  @override
  String get validationEmptyName => 'Le nom ne peut pas être vide.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '« $name » est réservé et ne peut pas servir de nom de $noun.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '« $char » à la position $position n\'est pas autorisé sur $fsLabel.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'Position $position : le caractère de contrôle (code $code) n\'est pas autorisé sur $fsLabel.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '« $name » est un nom de périphérique réservé sur $fsLabel (CON, PRN, AUX, NUL, COM0–9, LPT0–9), avec ou sans extension.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return 'Les noms de $noun ne peuvent pas se terminer par une espace sur $fsLabel';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return 'Les noms de $noun ne peuvent pas se terminer par un \".\" sur $fsLabel';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'Ce nom fait $length $unit ; $fsLabel autorise au maximum $maxLength $unit par nom de $noun.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'Le chemin complet fait $length caractères ; $fsLabel autorise au maximum $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'Un $noun nommé \"$name\" existe déjà ici.';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'Un $existingNoun nommé \"$name\" existe déjà ici — il ne peut pas partager son nom avec un $candidateNoun.';
  }

  @override
  String get readOnlyContainerWarning =>
      'Ce conteneur est monté en lecture seule.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Protéger le volume caché';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Empêcher les dommages causés par l\'écriture sur le volume externe';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count éléments ?',
      one: 'Supprimer 1 élément ?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'Ces éléments et tout le contenu des dossiers seront supprimés définitivement.';

  @override
  String get deleteFilesWarning =>
      'Ces éléments seront supprimés définitivement du volume.';

  @override
  String get delete => 'Supprimer';

  @override
  String get remove => 'Retirer';

  @override
  String get create => 'Créer';

  @override
  String get rename => 'Renommer';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Renommer $count éléments',
      one: 'Renommer 1 élément',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'Nouveau dossier';

  @override
  String get newTextFileTitle => 'Nouveau fichier texte';

  @override
  String get folderNameHint => 'Nom du dossier';

  @override
  String get filenameHint => 'nomdefichier.txt';

  @override
  String get newNameHint => 'Nouveau nom';

  @override
  String get baseNameHint => 'Nom de base';

  @override
  String couldntCreateItem(String name) {
    return 'Impossible de créer \"$name\" — vérifiez que le conteneur est toujours monté';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'Impossible de renommer \"$name\" — un élément portant ce nom existe peut-être déjà';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossible de renommer $count éléments : $reason',
      one: 'Impossible de renommer 1 élément : $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossible de renommer $count éléments',
      one: 'Impossible de renommer 1 élément',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Saisissez une taille cachée valide supérieure à 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'La taille du volume caché doit être inférieure à celle du volume externe';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'La taille du volume caché est trop grande pour la taille de ce conteneur';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'Un volume caché nécessite son propre mot de passe ou fichier-clé.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'Les identifiants du volume caché (mot de passe, PIM, fichiers-clés) ne peuvent pas être identiques à ceux du volume externe.';

  @override
  String get vaultItemTypePassword => 'Mot de passe';

  @override
  String get vaultItemTypePaymentCard => 'Carte de paiement';

  @override
  String get vaultItemTypeIdentity => 'Identité';

  @override
  String get vaultItemTypeSecureNote => 'Note sécurisée';

  @override
  String get vaultItemTypeBankAccount => 'Compte bancaire';

  @override
  String get vaultItemTypeSoftwareLicense => 'Licence logicielle';

  @override
  String get fieldUsernameEmail => 'Nom d\'utilisateur / E-mail';

  @override
  String get fieldPassword => 'Mot de passe';

  @override
  String get fieldWebsiteUrl => 'URL du site web';

  @override
  String get fieldTotpSecret => 'Secret TOTP (2FA)';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldCardholderName => 'Nom du titulaire';

  @override
  String get fieldCardNumber => 'Numéro de carte';

  @override
  String get fieldExpiryMMYY => 'Expiration (MM/AA)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'Banque émettrice';

  @override
  String get fieldFullName => 'Nom complet';

  @override
  String get fieldDateOfBirth => 'Date de naissance';

  @override
  String get fieldNationality => 'Nationalité';

  @override
  String get fieldPassportNumber => 'Numéro de passeport';

  @override
  String get fieldPassportExpiry => 'Expiration du passeport';

  @override
  String get fieldNationalIdSsn => 'Carte d\'identité / N° sécurité sociale';

  @override
  String get fieldDriversLicense => 'Permis de conduire';

  @override
  String get fieldAddress => 'Adresse';

  @override
  String get fieldPhone => 'Téléphone';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldNote => 'Note';

  @override
  String get fieldBankName => 'Nom de la banque';

  @override
  String get fieldAccountHolder => 'Titulaire du compte';

  @override
  String get fieldAccountNumber => 'Numéro de compte';

  @override
  String get fieldRoutingSortCode => 'Code d\'acheminement / Code guichet';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Type de compte';

  @override
  String get fieldProductName => 'Nom du produit';

  @override
  String get fieldLicenseKey => 'Clé de licence';

  @override
  String get fieldRegisteredTo => 'Enregistré à';

  @override
  String get fieldPurchaseDate => 'Date d\'achat';

  @override
  String get fieldExpiryRenewalDate => 'Date d\'expiration / de renouvellement';

  @override
  String get fieldDownloadUrl => 'URL de téléchargement';

  @override
  String get fieldRegistrationEmail => 'E-mail d\'enregistrement';

  @override
  String get titleRequired => 'Le titre est requis';

  @override
  String newTypeTitle(String typeLabel) {
    return 'Nouveau $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return 'Modifier $title';
  }

  @override
  String get save => 'Enregistrer';

  @override
  String typeNameHint(String typeLabel) {
    return 'Nom de $typeLabel';
  }

  @override
  String get titleSectionLabel => 'Titre';

  @override
  String get fieldsSectionLabel => 'Champs';

  @override
  String get encryptedStorageHint =>
      'Tous les champs sont stockés chiffrés dans le conteneur.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel copié';
  }

  @override
  String get copy => 'Copier';

  @override
  String get failedToSaveCheckMounted =>
      'Échec de l\'enregistrement — vérifiez que le conteneur est toujours monté';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get discardChangesMessage =>
      'Vos modifications non enregistrées seront perdues.';

  @override
  String get discard => 'Abandonner';

  @override
  String get keepEditing => 'Continuer la modification';

  @override
  String get deleteItemTitle => 'Supprimer l\'élément ?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\" sera définitivement supprimé du coffre.';
  }

  @override
  String get removeFromBookmarks => 'Retirer des favoris';

  @override
  String get edit => 'Modifier';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label copié dans le presse-papiers';
  }

  @override
  String get noFieldsFilledIn =>
      'Aucun champ rempli.\nAppuyez sur Modifier pour ajouter des détails.';

  @override
  String get sectionLabelDetails => 'Détails';

  @override
  String get sectionLabelInfo => 'Infos';

  @override
  String get metaLabelType => 'Type';

  @override
  String get metaLabelCreated => 'Créé';

  @override
  String get metaLabelModified => 'Modifié';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'Copier $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip =>
      'Lecture seule — impossible d\'ajouter des éléments';

  @override
  String get extractArchive => 'Extraire l\'archive';

  @override
  String get verbArchive => 'Archiver';

  @override
  String get verbArchived => 'Archivé';

  @override
  String get verbExtracted => 'Extrait';

  @override
  String get verbArchiving => 'Archivage';

  @override
  String get verbExtracting => 'Extraction';

  @override
  String get fileOpExtractingArchive => 'Extraction de l\'archive…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'Extraction de $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Archivage… ($bytes)';
  }

  @override
  String get newItemTooltip => 'Nouvel élément';

  @override
  String get camera => 'Appareil photo';

  @override
  String get importFiles => 'Importer des fichiers';

  @override
  String get importFolder => 'Importer un dossier';

  @override
  String get secureItem => 'Élément sécurisé';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => 'Accès au stockage requis';

  @override
  String get archiveExplorerGrantAccess => 'Autoriser l\'accès';

  @override
  String get fileAssocInAppTextEditor => 'Éditeur de texte intégré';

  @override
  String get fileAssocInAppMediaViewer => 'Lecteur multimédia intégré';

  @override
  String fileAssocAppPrefix(String name) {
    return 'Application : $name';
  }

  @override
  String get fileAssocExternalApp => 'Application externe';

  @override
  String get appSettingsTitle => 'Paramètres de l\'application';

  @override
  String get sectionSecurityPrivacy => 'Sécurité et confidentialité';

  @override
  String get sectionAppearanceInterface => 'Apparence et interface';

  @override
  String get sectionVaultFileHandling => 'Coffre et gestion des fichiers';

  @override
  String get masterPasswordTitle => 'Mot de passe principal';

  @override
  String get masterPasswordActiveSubtitle =>
      'Actif — appuyez sur l\'interrupteur pour le retirer';

  @override
  String get newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get masterPasswordFieldLabel => 'Mot de passe principal';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get setPassword => 'Définir le mot de passe';

  @override
  String get biometricUnlockTitle => 'Déverrouillage biométrique';

  @override
  String get autoLockContainersTitle =>
      'Verrouillage automatique des conteneurs';

  @override
  String get autoLockContainersSubtitle =>
      'Verrouiller automatiquement les coffres ouverts après une période d\'inactivité';

  @override
  String get autoLockTimeoutLabel => 'Délai de verrouillage automatique';

  @override
  String get immediately => 'Immédiatement';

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
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'Personnalisé…';

  @override
  String get customDurationDialogTitle => 'Durée personnalisée';

  @override
  String get sessionOnlyVaultsTitle =>
      'Ne pas enregistrer la liste des coffres';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Conserve les coffres ajoutés ou ouverts uniquement jusqu\'à la fermeture de l\'application ; rien qui permette de les identifier n\'est écrit sur le disque';

  @override
  String get closeToTrayTitle => 'Fermer vers la zone de notification';

  @override
  String get closeToTraySubtitle =>
      'Fermer la fenêtre masque l\'app dans la zone de notification au lieu de quitter. Utilisez le menu de l\'icône pour quitter.';

  @override
  String get trayMenuShow => 'Afficher VaultExplorer';

  @override
  String get trayMenuQuit => 'Quitter';

  @override
  String get blockScreenshotsTitle => 'Bloquer les captures d\'écran';

  @override
  String get blockScreenshotsSubtitle =>
      'Empêcher les captures d\'écran et masquer l\'aperçu dans les applications récentes';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Empêcher les captures et enregistrements d\'écran';

  @override
  String get scramblePinPadTitle => 'Mélanger le pavé du code PIN';

  @override
  String get scramblePinPadSubtitle =>
      'Affiche les chiffres dans le désordre lors de la saisie du code PIN';

  @override
  String get hidePatternTraceTitle => 'Masquer le tracé du schéma';

  @override
  String get hidePatternTraceSubtitle =>
      'N\'affiche ni lignes ni points pendant le dessin du schéma';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Garder les coffres actifs en arrière-plan';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'Les clés restent en mémoire jusqu\'au verrouillage.';

  @override
  String get lightModeTitle =>
      'Mode léger (libérer la mémoire en arrière-plan)';

  @override
  String get lightModeSubtitle =>
      'Libère de la mémoire en fermant l\'interface de l\'application une fois qu\'elle est restée en arrière-plan pendant la durée choisie. La réouverture prend un instant et les modifications non enregistrées sont perdues.';

  @override
  String get lightModeDelayLabel => 'Fermer l\'interface après';

  @override
  String get lightModeStatusReady =>
      'Prêt : l\'interface se fermera après la durée choisie en arrière-plan.';

  @override
  String get lightModeStatusScreenLock =>
      'Inactif : un coffre déverrouillé se verrouille après une période d\'inactivité, ce qui nécessite l\'interface. Réglez sa fermeture automatique sur « Jamais » ou « Verrouillage de l\'écran uniquement », ou le verrouillage automatique global sur « Verrouillage de l\'écran uniquement » ou « Immédiatement ».';

  @override
  String get lightModeStatusKeepRunning =>
      'Inactif : activez « Garder les coffres actifs en arrière-plan » (ou partagez un coffre avec d\'autres applications) pour que les coffres déverrouillés restent disponibles.';

  @override
  String get lightModeStatusUsb => 'Inactif : un coffre USB est déverrouillé.';

  @override
  String get lightModeStatusBusy =>
      'Inactif pour le moment : une opération sur des fichiers, une lecture multimédia ou un enregistrement est en cours.';

  @override
  String get memoryProfileTitle => 'Utilisation de la mémoire';

  @override
  String get memoryProfileSubtitle =>
      'Les niveaux plus bas libèrent de la mémoire mais rechargent les images plus souvent. Auto choisit un niveau selon votre appareil.';

  @override
  String get memoryProfileAuto => 'Auto';

  @override
  String get memoryProfileLow => 'Faible';

  @override
  String get memoryProfileBalanced => 'Équilibré';

  @override
  String get memoryProfileHigh => 'Élevé';

  @override
  String get notificationPermissionDeniedMessage =>
      'Autorisation de notification refusée. Les coffres restent ouverts, mais sans notification.';

  @override
  String get discreteModeTitle => 'Mode Masque';

  @override
  String get discreteModeActiveSubtitle =>
      'Actif — l\'application apparaît actuellement sous le nom \"Archive Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'Déguiser cette application en explorateur d\'archives zip sur l\'écran d\'accueil';

  @override
  String get enableDiscreteModeTitle => 'Activer le Mode Masque ?';

  @override
  String get disableDiscreteModeTitle => 'Désactiver le Mode Masque ?';

  @override
  String get enableDiscreteModeMessage =>
      'L\'icône et le nom de l\'app deviendront « Archive Explorer », un explorateur et extracteur de zip.\n\nPour ouvrir votre coffre, maintenez le titre appuyé 2 secondes.';

  @override
  String get disableDiscreteModeMessage =>
      'L\'icône et le nom redeviendront « Vault Explorer ».';

  @override
  String get enable => 'Activer';

  @override
  String get disable => 'Désactiver';

  @override
  String get discreteModeEnabledSnack =>
      'Mode Masque activé. L\'app va se fermer — rouvrez-la depuis la nouvelle icône.';

  @override
  String get discreteModeDisabledSnack =>
      'Mode Masque désactivé. L\'app va se fermer — rouvrez-la depuis la nouvelle icône.';

  @override
  String get failedToChangeDiscreteMode => 'Échec du changement de Mode Masque';

  @override
  String get cacheDerivedKeysTitle =>
      'Mettre en cache les clés dérivées par défaut';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Stocker les clés dérivées dans le Keystore pour des déverrouillages plus rapides';

  @override
  String get appThemeLabel => 'Thème de l\'application';

  @override
  String get systemDefault => 'Par défaut du système';

  @override
  String get lightTheme => 'Thème clair';

  @override
  String get darkTheme => 'Thème sombre';

  @override
  String get useMaterialYouTitle => 'Utiliser Material You';

  @override
  String get useMaterialYouSubtitle =>
      'Adapter les couleurs de l\'application à votre fond d\'écran (Android 12+)';

  @override
  String get sortContainersByLabel => 'Trier les conteneurs par';

  @override
  String get autoOpenOnUnlockTitle => 'Ouverture automatique au déverrouillage';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Ouvrir automatiquement après le déverrouillage d\'un coffre';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Déverrouiller le coffre uniquement et rester sur le tableau de bord';

  @override
  String get enableJsHtmlTitle => 'Activer JavaScript dans la visionneuse HTML';

  @override
  String get jsEnabledSubtitle =>
      'JavaScript activé pour les fichiers HTML locaux';

  @override
  String get jsDisabledSubtitle =>
      'JavaScript désactivé pour les fichiers HTML locaux';

  @override
  String get fastStorageAccessTitle => 'Accès rapide au stockage';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'Accès à tous les fichiers accordé (vitesse maximale)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Accordez l\'accès à tous les fichiers dans les paramètres système pour une vitesse optimale';

  @override
  String get showStorageLocationsTitle =>
      'Afficher les emplacements de stockage dans la barre latérale';

  @override
  String get showStorageLocationsSubtitle =>
      'Affiche Stockage local et les emplacements ajoutés. Stockage local nécessite l\'accès à tous les fichiers.';

  @override
  String get localStorageCardTitle => 'Stockage local';

  @override
  String get enableFastStorageAccessTitle =>
      'Activer l\'accès rapide au stockage';

  @override
  String get enableFastStorageAccessMessage =>
      '« Accès à tous les fichiers » active les opérations directes sur les fichiers et accélère les coffres dossier.';

  @override
  String get disableStorageAccessTitle => 'Désactiver l\'accès au stockage';

  @override
  String get disableStorageAccessMessage =>
      'Android exige de désactiver « Accès à tous les fichiers » dans les paramètres système. Ouvrir les paramètres ?';

  @override
  String get enableStoragePermissionLegacyTitle =>
      'Autoriser l\'accès au stockage';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'L\'autorisation de stockage active les opérations directes sur les fichiers et accélère les coffres dossier. Android demandera confirmation.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android exige de désactiver l\'autorisation de stockage dans les paramètres système. Ouvrir les paramètres ?';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get useThisPasswordButton => 'Utiliser ce mot de passe';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Générateur de mot de passe';

  @override
  String get androidFileProviderTitle => 'Fournisseur de fichiers Android';

  @override
  String get androidFileProviderSubtitle =>
      'Exposer les nouveaux conteneurs au sélecteur de fichiers Android par défaut';

  @override
  String get thumbnailCachingDefaultLabel =>
      'Mise en cache des miniatures (par défaut)';

  @override
  String get thumbnailQualityDefaultLabel =>
      'Qualité des miniatures (par défaut)';

  @override
  String get fileAssociationsHeader => 'Associations de fichiers';

  @override
  String get noFileAssociationsYet =>
      'Aucune association de fichier enregistrée.';

  @override
  String get defaultActionsHeader =>
      'Actions par défaut à l\'ouverture de fichiers non standard :';

  @override
  String get removeAssociationTooltip => 'Supprimer l\'association';

  @override
  String get sectionBackupRestore => 'Sauvegarde';

  @override
  String get exportSettingsTitle => 'Exporter les paramètres';

  @override
  String get exportSettingsSubtitle =>
      'Enregistre dans un fichier les paramètres de l\'app, du gestionnaire de fichiers, du lecteur multimédia et de l\'éditeur de texte. Thèmes facultatifs.';

  @override
  String get importSettingsTitle => 'Importer les paramètres';

  @override
  String get importSettingsSubtitle =>
      'Restaurer les paramètres de l\'application, du gestionnaire de fichiers, du lecteur multimédia et de l\'éditeur de texte à partir d\'un fichier';

  @override
  String get importSettingsConfirmTitle => 'Importer les paramètres ?';

  @override
  String get importSettingsConfirmMessage =>
      'Remplace les paramètres de l\'app. Les thèmes et la disposition sont conservés. Irréversible.';

  @override
  String get exportSettingsOnlyTitle => 'Paramètres uniquement';

  @override
  String get exportSettingsOnlySubtitle =>
      'Paramètres de l\'application, du gestionnaire de fichiers, du lecteur multimédia et de l\'éditeur de texte';

  @override
  String get exportSettingsWithSkinsTitle => 'Paramètres et thèmes';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'Enregistre aussi vos thèmes personnalisés de l\'application';

  @override
  String get importSettingsConfirmFullMessage =>
      'Remplace les paramètres de l\'app, du gestionnaire de fichiers, du lecteur multimédia et de l\'éditeur de texte, y compris la disposition. Les thèmes sont conservés. Irréversible.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Remplace les paramètres de l\'app, du gestionnaire de fichiers, du lecteur multimédia et de l\'éditeur de texte, y compris la disposition, et ajoute les thèmes de ce fichier. Les thèmes existants sont remplacés. Irréversible.';

  @override
  String get exportSettingsSuccessMessage => 'Paramètres exportés';

  @override
  String get importSettingsSuccessMessage => 'Paramètres importés';

  @override
  String get exportSettingsErrorMessage =>
      'Impossible d\'exporter les paramètres';

  @override
  String get importSettingsInvalidFileMessage =>
      'Ce fichier n\'est pas une exportation de paramètres valide';

  @override
  String get sectionDebug => 'Débogage';

  @override
  String get debugLoggingTitle => 'Journalisation de débogage';

  @override
  String get debugLoggingSubtitle =>
      'Enregistrer des journaux de diagnostic détaillés pour les opérations sur les conteneurs';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle =>
      'Voir et enregistrer les journaux de l\'appareil';

  @override
  String logcatSavedMessage(String path) {
    return 'Journal enregistré dans $path';
  }

  @override
  String get logcatSaveErrorMessage => 'Échec de l\'enregistrement du journal';

  @override
  String get logcatCopiedMessage => 'Journal copié dans le presse-papiers';

  @override
  String get logcatUnavailableMessage =>
      'Logcat n\'est pas disponible sur cet appareil';

  @override
  String get logcatEmptyMessage => 'En attente de lignes de journal…';

  @override
  String get logcatClearTooltip => 'Effacer le journal';

  @override
  String get logcatSaveTooltip => 'Enregistrer le journal';

  @override
  String get logcatFilterAppOnly => 'Application uniquement';

  @override
  String get logcatFilterAll => 'Tous les journaux';

  @override
  String get logcatSearchHint => 'Rechercher dans les journaux…';

  @override
  String get logcatClearedMessage => 'Journaux effacés';

  @override
  String get logcatCopyTooltip => 'Copier le journal';

  @override
  String get retryButton => 'Réessayer';

  @override
  String get aboutAppTitle => 'À propos de VaultExplorer';

  @override
  String get failedToSaveSettings =>
      'Échec de l\'enregistrement des paramètres';

  @override
  String get masterPasswordSetSnack => 'Mot de passe principal défini';

  @override
  String get passwordCannotBeEmpty => 'Le mot de passe ne peut pas être vide';

  @override
  String get atLeast4CharsRequired => 'Au moins 4 caractères requis';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get failedToHashPassword =>
      'Échec du hachage du mot de passe — veuillez réessayer';

  @override
  String get languageLabel => 'Langue';

  @override
  String get biometricNotAvailable =>
      'Biométrie non disponible sur cet appareil';

  @override
  String get biometricsChangedFallbackMessage =>
      'La biométrie de l\'appareil a changé : le déverrouillage biométrique est désactivé. Utilisez votre mot de passe.';

  @override
  String get unlockVaultExplorerReason => 'Déverrouiller VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'Erreur biométrique : $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '1 seconde',
    );
    return 'Trop de tentatives échouées. Réessayez dans $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt =>
      'Saisissez votre mot de passe principal';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts tentatives échouées',
      one: '1 tentative échouée',
    );
    return 'Mot de passe incorrect. Verrouillé pendant ${seconds}s après $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts tentatives échouées',
      one: '1 tentative échouée',
    );
    return 'Mot de passe incorrect ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle =>
      'Saisissez votre mot de passe principal pour continuer';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Mot de passe principal';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get connectAtLeast4Dots => 'Reliez au moins 4 points';

  @override
  String get patternsDontMatch =>
      'Les schémas ne correspondent pas — réessayez';

  @override
  String get drawUnlockPatternTitle => 'Dessiner le schéma de déverrouillage';

  @override
  String get confirmPatternTitle => 'Confirmez votre schéma';

  @override
  String get drawSamePatternAgain => 'Dessinez à nouveau le même schéma';

  @override
  String get enterAtLeast4Digits => 'Saisissez au moins 4 chiffres';

  @override
  String get pinsDontMatch => 'Les codes PIN ne correspondent pas — réessayez';

  @override
  String get createUnlockPinTitle => 'Créez votre code PIN de déverrouillage';

  @override
  String get confirmPinTitle => 'Confirmez votre code PIN';

  @override
  String get enterSamePinAgain => 'Saisissez à nouveau le même code PIN';

  @override
  String get enterUnlockPinTitle => 'Saisir le code PIN de déverrouillage';

  @override
  String get noPinConfiguredMessage =>
      'Aucun code PIN configuré. Veuillez saisir le mot de passe manuellement.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Trop de tentatives échouées. Verrouillé pendant ${seconds}s.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Configuration des identifiants sécurisés. Déverrouillez manuellement une fois pour autoriser l\'accès par PIN.';

  @override
  String get setPinButton => 'Définir un code PIN';

  @override
  String get changePinButton => 'Changer le code PIN';

  @override
  String get pinSetupRequiredBeforeSaving =>
      'Configurez un code PIN avant d\'enregistrer.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'Configurez un code PIN ci-dessus avant d\'enregistrer.';

  @override
  String get verifyPinTitle => 'Vérifier le code PIN';

  @override
  String get incorrectPinError => 'Code PIN incorrect';

  @override
  String get moreOptionsTooltip => 'Plus d\'options';

  @override
  String get containerAlreadyMounted => 'Ce conteneur est déjà monté.';

  @override
  String get noVaultFolderFormatDetected =>
      'Aucun masterkey.cryptomator, gocryptfs.conf ou cryfs.config dans ce dossier.';

  @override
  String get savedContainerSettingsNotFound =>
      'Les paramètres enregistrés pour ce conteneur sont introuvables.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'Impossible de mettre à jour l\'emplacement du conteneur : $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'Échec du sélecteur de fichiers : $error';
  }

  @override
  String get passwordOrKeyfilesRequired =>
      'Mot de passe ou fichiers-clés requis';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Mot de passe incorrect ou coffre invalide';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Mot de passe incorrect ou conteneur invalide';

  @override
  String get decryptingLabel => 'Déchiffrement…';

  @override
  String get loadingContainerFromStorage =>
      'Chargement du conteneur… Les conteneurs volumineux ou cloud peuvent être longs.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Essai de l\'emplacement de clé $attempted sur $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Essai d\'un emplacement de clé…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Vérification de l\'identifiant $attempted sur $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown =>
      'Vérification de l\'identifiant…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'Essai de $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Monter un conteneur';

  @override
  String formatContainerLabel(String format) {
    return 'Conteneur $format';
  }

  @override
  String formatVaultLabel(String format) {
    return 'Coffre $format';
  }

  @override
  String get encryptedContainerLabel => 'Conteneur chiffré';

  @override
  String get tapToSelectVaultFolder =>
      'Appuyez pour sélectionner le dossier du coffre…';

  @override
  String get tapToSelectContainerFile =>
      'Appuyez pour sélectionner le fichier conteneur…';

  @override
  String get containerMissingTitle => 'Conteneur manquant';

  @override
  String get containerMissingExplanation =>
      'Le conteneur a été déplacé ou supprimé, ou son stockage est déconnecté.';

  @override
  String get retryButtonLabel => 'Réessayer';

  @override
  String get locateFileButtonLabel => 'Localiser le fichier';

  @override
  String get usePasswordButtonLabel => 'Utiliser le mot de passe';

  @override
  String get authenticateButtonLabel => 'S\'authentifier';

  @override
  String get usePasswordInsteadButtonLabel =>
      'Utiliser le mot de passe à la place';

  @override
  String get usingSavedPasswordTooltip =>
      'Utilisation du mot de passe enregistré';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'Pour les conteneurs LUKS, le fichier-clé remplace le mot de passe.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Monter sans autoriser de modifications sur ce conteneur';

  @override
  String get rememberContainerLabel => 'Mémoriser le conteneur';

  @override
  String get rememberContainerSubtitle =>
      'Épingler le conteneur sur le tableau de bord pour un accès rapide';

  @override
  String get cancelUnlockButtonLabel => 'Annuler le déverrouillage';

  @override
  String get biometricSubjectContainer => 'conteneur';

  @override
  String get biometricSubjectUsbDrive => 'clé USB';

  @override
  String get usbNoSavedCredentialsMessage =>
      'Aucun mot de passe enregistré trouvé. Veuillez le saisir manuellement.';

  @override
  String get decryptingDriveLabel => 'Déchiffrement du lecteur…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'Reconnecter \"$label\"';
  }

  @override
  String get unlockUsbDriveTitle => 'Déverrouiller la clé USB';

  @override
  String get noUsbStorageDetectedTitle => 'Aucun stockage USB détecté';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Authentifiez-vous pour déverrouiller $subject';
  }

  @override
  String get noPatternConfiguredMessage =>
      'Aucun schéma configuré. Veuillez saisir le mot de passe manuellement.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Trop de tentatives échouées. Verrouillé pendant ${seconds}s.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Configuration des identifiants sécurisés. Déverrouillez manuellement une fois pour autoriser l\'accès biométrique.';

  @override
  String get initSecureCredsPatternMessage =>
      'Configuration des identifiants sécurisés. Déverrouillez manuellement une fois pour autoriser l\'accès par schéma.';

  @override
  String get mountExistingContainerTitle => 'Monter un conteneur existant';

  @override
  String get mountUsbDriveTitle => 'Monter une clé USB';

  @override
  String get mountUsbDriveSubtitle =>
      'Déverrouiller un conteneur sur une clé USB OTG';

  @override
  String get formatUsbDriveTitle => 'Formater une clé USB';

  @override
  String get formatUsbDriveSubtitle =>
      'Effacer un lecteur et y créer un nouveau conteneur chiffré';

  @override
  String get createNewContainerTitle => 'Créer un nouveau conteneur';

  @override
  String get lockBeforeRemovingWarning =>
      'Verrouillez le conteneur avant de le retirer.';

  @override
  String get settingsTooltip => 'Paramètres';

  @override
  String get addVaultFabLabel => 'Ajouter un coffre';

  @override
  String removedLabelUndo(String label) {
    return '\"$label\" retiré';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get pdfViewerNoSourceProvided => 'Aucune source PDF fournie.';

  @override
  String get pdfViewerFileEmpty => 'Le fichier PDF est vide ou illisible.';

  @override
  String get pdfViewerNoDocumentLoaded => 'Aucun document PDF chargé.';

  @override
  String get add => 'Ajouter';

  @override
  String get reset => 'Réinitialiser';

  @override
  String couldNotExpose(String name) {
    return 'Impossible d\'exposer \"$name\".';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\" est maintenant disponible pour les autres applications.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'Impossible de démonter \"$name\".';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments épinglés',
      one: '1 élément épinglé',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments désépinglés',
      one: '1 élément désépinglé',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Montage en lecture seule — les miniatures s\'affichent mais ne sont pas enregistrées dans le conteneur pour cette session.';

  @override
  String failedLoadingFolder(String type) {
    return 'Échec du chargement du dossier : $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Échec de la lecture de l\'archive : $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Protégé par mot de passe';

  @override
  String get archivePasswordPromptMessage =>
      'Archive protégée par mot de passe. Saisissez le mot de passe pour l\'afficher.';

  @override
  String get failedToReadFileFromArchive =>
      'Échec de la lecture du fichier depuis l\'archive';

  @override
  String failedToExtractFile(String type) {
    return 'Échec de l\'extraction du fichier : $type';
  }

  @override
  String get failedToReadSecureItem =>
      'Échec de la lecture de l\'élément sécurisé';

  @override
  String get openFileDialogTitle => 'Ouvrir le fichier';

  @override
  String chooseHowToOpen(String name) {
    return 'Choisissez comment ouvrir \"$name\" :';
  }

  @override
  String get openAsEllipsis => 'Ouvrir en tant que…';

  @override
  String get chooseFileTypeToOpenAs =>
      'Choisir le type de fichier à utiliser pour l\'ouverture';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Toujours mémoriser ce choix pour les fichiers .$ext';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Toujours mémoriser ce choix pour les fichiers sans extension';

  @override
  String get openAsDialogTitle => 'Ouvrir en tant que';

  @override
  String get mimeTypeText => 'Texte';

  @override
  String get mimeTypeImage => 'Image';

  @override
  String get mimeTypeVideo => 'Vidéo';

  @override
  String get mimeTypeAudio => 'Audio';

  @override
  String get mimeTypeArchive => 'Archive';

  @override
  String get mimeTypeOther => 'Autre';

  @override
  String get scanningSubfoldersForMedia =>
      'Analyse des sous-dossiers à la recherche de médias…';

  @override
  String get noMediaFilesFoundRecursive =>
      'Aucun fichier média trouvé dans ce dossier ou ses sous-dossiers';

  @override
  String failedToScanSubfolders(String error) {
    return 'Échec de l\'analyse des sous-dossiers : $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Recherche de médias dans les sous-dossiers… $count vérifiés';
  }

  @override
  String get mediaScanCancelled => 'Recherche de médias annulée';

  @override
  String get mediaScanLimitReached =>
      'Analyse arrêtée après de nombreux dossiers. Aucun média trouvé.';

  @override
  String get noAppFoundForFileType =>
      'Aucune application trouvée pour ce type de fichier';

  @override
  String couldNotOpenFile(String name) {
    return 'Impossible d\'ouvrir \"$name\"';
  }

  @override
  String get couldNotShareFiles =>
      'Impossible de partager les fichiers sélectionnés';

  @override
  String get readOnlyCantMove =>
      'Conteneur en lecture seule — impossible de déplacer des éléments.';

  @override
  String get readOnlyCantPaste =>
      'Conteneur en lecture seule — impossible de coller des éléments.';

  @override
  String get clipboardSourceInvalid =>
      'La source du presse-papiers n\'est pas valide';

  @override
  String get crossContainerPasteNotConfigured =>
      'Le collage entre conteneurs n\'est pas configuré.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Les deux conteneurs doivent rester montés pour coller de l\'un à l\'autre.';

  @override
  String get readOnlyCantDelete =>
      'Conteneur en lecture seule — impossible de supprimer des éléments.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers exportés',
      one: '1 fichier exporté',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'Exportation annulée ou échouée';

  @override
  String get deleteOriginalTitle => 'Supprimer l\'original ?';

  @override
  String get deleteOriginalFolderMessage =>
      'Importé. Supprimer le dossier d\'origine de l\'appareil ?';

  @override
  String get deleteOriginalFilesMessage =>
      'Importés. Supprimer les fichiers d\'origine de l\'appareil ?';

  @override
  String get keepOriginal => 'Conserver l\'original';

  @override
  String get deleteOriginalButton => 'Supprimer l\'original';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments d\'origine supprimés',
      one: '1 élément d\'origine supprimé',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals =>
      'Impossible de supprimer le(s) original/originaux de manière sécurisée';

  @override
  String get videoCapturedEncrypted => 'Vidéo enregistrée';

  @override
  String get photoCapturedEncrypted => 'Photo enregistrée';

  @override
  String cameraCaptureFailed(String type) {
    return 'Échec de la capture par l\'appareil photo : $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'Extraire tous les fichiers vers le dossier \"$folder\" ?';
  }

  @override
  String get extract => 'Extraire';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers extraits',
      one: '1 fichier extrait',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Échec de l\'extraction : $type';
  }

  @override
  String get archiveSelectionAction => 'Archiver';

  @override
  String get createArchiveTitle => 'Créer une archive';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Échec de l\'archivage : $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Chiffrer les noms de fichiers';

  @override
  String get closeSearchTooltip => 'Fermer la recherche';

  @override
  String get searchInThisFolderTooltip => 'Rechercher dans ce dossier';

  @override
  String get playMediaHereTooltip => 'Lire les médias ici';

  @override
  String get rootFolderLabel => 'Racine';

  @override
  String folderPickerFailed(String error) {
    return 'Échec du sélecteur de dossier : $error';
  }

  @override
  String get addAVaultTitle => 'Ajouter un coffre';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Sélectionnez d\'abord un dossier de destination vide';

  @override
  String get passwordRequired => 'Un mot de passe est requis';

  @override
  String get vaultCreatedSuccessfully => 'Coffre créé avec succès.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Échec de la création du coffre — le dossier doit être vide.';

  @override
  String get unknownErrorOccurred => 'Une erreur inconnue s\'est produite';

  @override
  String get containerNameRequired => 'Le nom du conteneur est requis';

  @override
  String get enterValidSizeGreaterThanZero =>
      'Saisissez une taille valide supérieure à 0';

  @override
  String get passwordOrKeyfileRequired =>
      'Un mot de passe ou au moins un fichier-clé est requis';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'Les mots de passe du volume standard ne correspondent pas';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'Les mots de passe du volume caché ne correspondent pas';

  @override
  String get containerFileCreatedSuccessfully =>
      'Fichier conteneur créé avec succès.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Création du conteneur annulée ou échouée.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'Espace libre insuffisant. Il faut $needed, $available disponibles.';
  }

  @override
  String get vaultKindContainerFile => 'Fichier conteneur';

  @override
  String get vaultKindFolderVault => 'Coffre dossier';

  @override
  String get formatFileSystemLabel => 'Formater le système de fichiers';

  @override
  String get containerFormatLabel => 'Format du conteneur';

  @override
  String get fileNameLabel => 'Nom du fichier';

  @override
  String get containerSizeLabel => 'Taille du conteneur';

  @override
  String get unitLabel => 'Unité';

  @override
  String get passwordFieldLabel => 'Mot de passe';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Confirmer le mot de passe';

  @override
  String get hiddenVolumeHeader => 'Volume caché';

  @override
  String get createHiddenVolumeToggleTitle => 'Créer un volume caché';

  @override
  String get createInvisibleSecondaryVolume =>
      'Créer un volume secondaire invisible';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Définissez d\'abord le mot de passe ou les fichiers-clés externes pour activer';

  @override
  String get hiddenPasswordLabel => 'Mot de passe caché';

  @override
  String get confirmHiddenPasswordLabel => 'Confirmer le mot de passe caché';

  @override
  String get hiddenSizeLabel => 'Taille cachée';

  @override
  String get unitMbMegabytes => 'Mo (Mégaoctets)';

  @override
  String get unitGbGigabytes => 'Go (Gigaoctets)';

  @override
  String get hiddenFileSystemLabel => 'Système de fichiers caché';

  @override
  String get vaultFormatLabel => 'Format du coffre';

  @override
  String get gocryptfsCipherLabel => 'Chiffrement du contenu';

  @override
  String get gocryptfsNamesRandomIvOption =>
      'Aléatoire par dossier (par défaut)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Déterministe (pour les dossiers synchronisés)';

  @override
  String get cryfsCipherLabel => 'Chiffrement du contenu';

  @override
  String get cryfsBlockSizeLabel => 'Taille des blocs';

  @override
  String get destinationFolderLabel => 'Dossier de destination';

  @override
  String get selectEmptyFolderLabel => 'Sélectionnez un dossier vide';

  @override
  String get tapToChooseVaultLocation =>
      'Appuyez pour choisir où le coffre sera créé…';

  @override
  String get folderVaultLimitationsNote =>
      'Les coffres dossier ne prennent pas en charge les fichiers-clés, le PIM, les volumes cachés ni les chiffrements VeraCrypt/LUKS.';

  @override
  String get createVaultButton => 'Créer le coffre';

  @override
  String get createContainerButton => 'Créer le conteneur';

  @override
  String get vaultCreationInProgressWait =>
      'Création du coffre en cours. Veuillez patienter.';

  @override
  String get containerCreationInProgressWait =>
      'Création du conteneur en cours. Veuillez patienter.';

  @override
  String get createEncryptedVaultTitle => 'Créer un coffre chiffré';

  @override
  String get createEncryptedContainerTitle => 'Créer un conteneur chiffré';

  @override
  String get unitMbShort => 'Mo';

  @override
  String get unitGbShort => 'Go';

  @override
  String get couldNotReadDriveCapacity =>
      'Impossible de lire la capacité du lecteur — saisissez la taille manuellement.';

  @override
  String get selectUsbDriveFirst => 'Sélectionnez d\'abord une clé USB';

  @override
  String eraseDeviceTitle(String name) {
    return 'Effacer \"$name\" ?';
  }

  @override
  String get eraseDeviceMessage =>
      'Cela efface définitivement tout le contenu de cette clé USB et le remplace par un nouveau conteneur chiffré. Irréversible.';

  @override
  String get eraseAndCreateButton => 'Effacer et créer';

  @override
  String get usbPermissionRequiredToContinue =>
      'L\'autorisation USB est requise pour continuer';

  @override
  String get usbContainerCreatedSnack =>
      'Conteneur USB créé. Utilisez \"Monter une clé USB\" pour le déverrouiller.';

  @override
  String get usbContainerCreationFailed =>
      'Échec de la création du conteneur USB.';

  @override
  String get formattingErasesEverythingWarning =>
      'Le formatage efface tout le contenu du lecteur.';

  @override
  String get selectUsbDriveLabel => 'Sélectionner une clé USB';

  @override
  String get noUsbStorageDetected => 'Aucun stockage USB détecté';

  @override
  String get connectOtgDriveToFormat =>
      'Connectez une clé OTG pour la formater';

  @override
  String get refreshListButton => 'Actualiser la liste';

  @override
  String get readyToFormat => 'Prêt à formater';

  @override
  String get permissionRequired => 'Autorisation requise';

  @override
  String get readingDriveCapacity => 'Lecture de la capacité du lecteur…';

  @override
  String get mustNotExceedDriveCapacity =>
      'Ne doit pas dépasser la capacité réelle du lecteur.';

  @override
  String get quickFormatTitle => 'Formatage rapide';

  @override
  String get quickFormatDescription =>
      'Ignore le remplissage par des zéros. Plus rapide, mais les anciennes données ne sont pas effacées de façon sécurisée.';

  @override
  String get eraseAndCreateContainerButton => 'Effacer et créer le conteneur';

  @override
  String get usbContainerCreationInProgressWait =>
      'Création du conteneur en cours. Veuillez patienter.';

  @override
  String get formatUsbDriveScreenTitle => 'Formater la clé USB';

  @override
  String get playlistTransitionAnimationLabel =>
      'Animation de transition de la playlist';

  @override
  String get playlistTransitionSlideLabel => 'Glissement (par défaut)';

  @override
  String get playlistTransitionFadeLabel => 'Fondu';

  @override
  String get playlistTransitionZoomLabel => 'Zoom et mise à l\'échelle';

  @override
  String get playlistTransitionDepthLabel => 'Empilement en profondeur';

  @override
  String get playlistTransitionCubeLabel => 'Cube 3D';

  @override
  String get playlistTransitionFlipLabel => 'Retournement 3D';

  @override
  String get useBackupHeaderToggleTitle => 'Utiliser l\'en-tête de sauvegarde';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Utiliser l\'en-tête de sauvegarde à la fin du volume si l\'en-tête principal est endommagé.';

  @override
  String get keepCurrentOption => 'Conserver l\'actuel';

  @override
  String get toolExpandVolumeSubtitle =>
      'Agrandir un volume standard, comme le Volume Expander de bureau';

  @override
  String get luksToolsExpandNote =>
      'Sauvegardez d\'abord le conteneur. Compatible LUKS1 et LUKS2. NTFS et ext2/3/4 peuvent être agrandis sur place ; FAT et exFAT non. L\'espace ajouté peut être rempli de zéros chiffrés. Un fichier-clé remplace le mot de passe.';

  @override
  String get bitlockerToolsExpandNote =>
      'Sauvegardez d\'abord le conteneur. Cette opération réécrit les métadonnées BitLocker pour couvrir l\'espace ajouté ; testez d\'abord sur une copie. Compatible avec les volumes BitLocker entièrement chiffrés (Windows 7 ou ultérieur), en fichier brut ou dans un VHD/VHDX fixe ou dynamique. Pour une image disque, saisissez la nouvelle taille totale ; le disque virtuel et sa dernière partition (MBR ou GPT) sont agrandis aussi, la partition BitLocker doit donc être la dernière. BitLocker To Go et le chiffrement de l\'espace utilisé uniquement ne sont pas pris en charge. NTFS peut être agrandi sur place ; FAT et exFAT non. L\'espace ajouté peut être rempli de zéros chiffrés. Déverrouillez avec le mot de passe ou la clé de récupération à 48 chiffres.';

  @override
  String get bitlockerToolsPasswordLabel =>
      'Mot de passe ou clé de récupération';

  @override
  String get toolHiddenInExistingTitle => 'Ajouter un volume caché';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Créer un volume caché dans un volume standard existant';

  @override
  String get vcToolsNoContainer => 'Aucun conteneur sélectionné';

  @override
  String get vcToolsPasswordLabel => 'Mot de passe du volume';

  @override
  String get vcToolsPimLabel => 'PIM (facultatif)';

  @override
  String get vcToolsInitFreeSpace => 'Initialiser le nouvel espace';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Remplit l\'espace ajouté de données chiffrées pour qu\'il soit indiscernable du reste. Désactivez pour un agrandissement rapide.';

  @override
  String get vcToolsExpandAction => 'Agrandir le volume';

  @override
  String get vcToolsExpandNote =>
      'Le conteneur est d\'abord agrandi, puis le système de fichiers occupe le nouvel espace si possible (NTFS, ext2/3/4). FAT et exFAT ne peuvent pas être agrandis sur place ; leur nouvel espace reste non alloué. Sauvegardez d\'abord.';

  @override
  String get vcToolsExpandDone => 'Volume agrandi';

  @override
  String get vcToolsGrowFsToggle => 'Étendre aussi le système de fichiers';

  @override
  String get vcToolsGrowFsToggleHint =>
      'Permet aux volumes NTFS et ext2/3/4 d\'utiliser tout de suite le nouvel espace, sans reformater.';

  @override
  String get vcToolsGrowFsOnlyAction =>
      'Étendre seulement le système de fichiers';

  @override
  String get vcToolsFsGrown =>
      'Système de fichiers étendu : l’espace ajouté est utilisable.';

  @override
  String get vcToolsFsAlreadyFills =>
      'Le système de fichiers occupe déjà tout le volume.';

  @override
  String get vcToolsFsUnsupported =>
      'Ce système de fichiers ne peut pas être agrandi sur place (FAT, exFAT). Le nouvel espace reste non alloué jusqu\'au reformatage ; sauvegardez d\'abord vos fichiers.';

  @override
  String get vcToolsFsBusy =>
      'Des fichiers sont encore ouverts. Fermez-les, verrouillez le volume, puis réessayez « Étendre seulement le système de fichiers ».';

  @override
  String get vcToolsFsNeedsCheck =>
      'Le système de fichiers doit être vérifié. Lancez « Vérifier et réparer », puis utilisez « Étendre seulement le système de fichiers ».';

  @override
  String get vcToolsFsFailed =>
      'Le système de fichiers n\'a pas pu être agrandi. Le volume lui-même est agrandi ; lancez « Vérifier et réparer » avant de l\'utiliser.';

  @override
  String get vcToolsAnalyzeAction => 'Vérifier l’espace libre';

  @override
  String get vcToolsMaxHidden => 'Plus grand volume caché possible';

  @override
  String get vcToolsNoRoom =>
      'Pas de place pour un volume caché : la fin du volume externe est utilisée.';

  @override
  String get vcToolsHiddenSizeLabel => 'Taille du volume caché (Mio)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Mot de passe du volume caché';

  @override
  String get vcToolsHiddenConfirmLabel =>
      'Confirmer le mot de passe du volume caché';

  @override
  String get vcToolsHiddenFsLabel => 'Système de fichiers du volume caché';

  @override
  String get vcToolsQuickFormat => 'Formatage rapide';

  @override
  String get vcToolsCreateHiddenAction => 'Créer le volume caché';

  @override
  String get vcToolsHiddenDone => 'Volume caché créé';

  @override
  String get vcToolsHiddenNote =>
      'Le volume caché utilise l\'espace libre à la fin du volume externe. Montez toujours le volume externe avec la protection du volume caché pour y écrire, sinon le volume caché peut être écrasé.';

  @override
  String get vcToolsPasswordsDiffer =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get vcToolsInvalidSize => 'Entrez une taille valide.';

  @override
  String get vcToolsCredentialsRequired =>
      'Entrez le mot de passe du volume ou ajoutez un fichier clé.';

  @override
  String get readOnlyModeLabel => 'Mode lecture seule';

  @override
  String get alwaysOpenReadOnlyLabel => 'Toujours en lecture seule';

  @override
  String get changePasswordTitle => 'Changer le mot de passe';

  @override
  String get confirmNewPasswordLabel => 'Confirmer le nouveau mot de passe';

  @override
  String get mediaDiagnosticsTitle => 'Diagnostics multimédias';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'Lecture seule';

  @override
  String get textEditorCaretScrubberLabel =>
      'Glissez vers la gauche ou la droite pour déplacer le curseur';

  @override
  String get textEditorFindTooltip => 'Rechercher dans le fichier';

  @override
  String get textEditorFindHint => 'Rechercher';

  @override
  String get textEditorReplaceHint => 'Remplacer';

  @override
  String get textEditorToggleReplaceTooltip => 'Basculer le remplacement';

  @override
  String get textEditorPreviousMatchTooltip => 'Occurrence précédente';

  @override
  String get textEditorNextMatchTooltip => 'Occurrence suivante';

  @override
  String get textEditorCaseSensitiveTooltip => 'Respecter la casse';

  @override
  String get textEditorRegexTooltip => 'Utiliser une expression régulière';

  @override
  String get textEditorCloseFindTooltip => 'Fermer la recherche';

  @override
  String get textEditorNoMatches => 'Aucun résultat';

  @override
  String get textEditorReplaceAllButton => 'Tout remplacer';

  @override
  String get textEditorMoreActionsTooltip => 'Plus d\'actions';

  @override
  String get textEditorGoToLineMenuItem => 'Aller à la ligne…';

  @override
  String get textEditorGoToStartMenuItem => 'Aller au début';

  @override
  String get textEditorGoToEndMenuItem => 'Aller à la fin';

  @override
  String get textEditorFormatDocumentMenuItem => 'Mettre en forme le document';

  @override
  String get textEditorMinifyJsonMenuItem => 'Minifier le JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'Impossible de formater ce fichier — vérifiez d\'abord qu\'il est valide';

  @override
  String get textEditorGoToLineDialogTitle => 'Aller à la ligne';

  @override
  String get textEditorGoToLineFieldLabel => 'Numéro de ligne';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Saisissez un numéro de ligne entre 1 et $maxLine';
  }

  @override
  String get goToLineButton => 'Aller';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments sélectionnés',
      one: '1 élément sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get layoutModeMasonry => 'Mosaïque';

  @override
  String get conflictResolutionTitle => 'Conflit de fichier';

  @override
  String get replaceExistingFile => 'Remplacer le fichier existant';

  @override
  String get sortContainersModeManual => 'Manuel (glisser pour réorganiser)';

  @override
  String get sortContainersModeUnlockStatus =>
      'État de déverrouillage (déverrouillés en premier)';

  @override
  String get sortContainersModeNameAZ => 'Nom (A–Z)';

  @override
  String get sortContainersModeNameZA => 'Nom (Z–A)';

  @override
  String get sortContainersModeNewest => 'Plus récents en premier';

  @override
  String get sortContainersModeOldest => 'Plus anciens en premier';

  @override
  String get thumbnailCacheAppCacheLabel => 'Cache de l\'application';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Chiffrées dans le cache de l\'app. Rapide ; vidé automatiquement quand l\'espace manque.';

  @override
  String get thumbnailCacheInContainerLabel => 'Dans le conteneur';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Stockées dans le conteneur chiffré. Protégé, mais les écritures sont plus lentes.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Dossier caché';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'Stockées dans un dossier caché .thumbcache à la racine. Non vidé automatiquement.';

  @override
  String get thumbnailCacheDisabledLabel => 'Désactivé';

  @override
  String get thumbnailCacheDisabledDesc =>
      'Aucun cache disque. Les miniatures sont régénérées à chaque chargement.';

  @override
  String get unlockContainerTitle => 'Déverrouiller le conteneur';

  @override
  String get standardVolumeSlotName => 'Volume standard';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get unlockVaultButtonLabel => 'Déverrouiller le coffre';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS utilise des milliers de petits fichiers de blocs. Sans accès direct au stockage, il est bien plus lent.';

  @override
  String get folderVaultStorageAccessWarning =>
      'L\'accès direct au stockage est désactivé. Les coffres dossier peuvent être plus lents.';

  @override
  String get unlockDriveButton => 'Déverrouiller le lecteur';

  @override
  String get selectAllAction => 'Tout sélectionner';

  @override
  String get clearSelectionAction => 'Effacer la sélection';

  @override
  String get clearSelectionTooltip => 'Effacer la sélection';

  @override
  String get selectionOptionsTooltip => 'Options de sélection';

  @override
  String get readOnlyContainerTooltip => 'Conteneur en lecture seule';

  @override
  String get moveAction => 'Déplacer';

  @override
  String get renameAction => 'Renommer';

  @override
  String get exportToDeviceAction => 'Exporter vers l\'appareil';

  @override
  String get openWithAppAction => 'Ouvrir avec une application';

  @override
  String get shareAction => 'Partager';

  @override
  String get pinAction => 'Épingler';

  @override
  String get pinSelectedAction => 'Épingler la sélection';

  @override
  String get unpinAction => 'Désépingler';

  @override
  String get unpinSelectedAction => 'Désépingler la sélection';

  @override
  String get documentProviderSettingsMenu =>
      'Paramètres du fournisseur de documents';

  @override
  String get exposeAsDocumentProviderMenu =>
      'Exposer en tant que fournisseur de documents';

  @override
  String get searchInThisFolderHint => 'Rechercher dans ce dossier…';

  @override
  String get clearTooltip => 'Effacer';

  @override
  String get backToDashboardTooltip => 'Retour au tableau de bord';

  @override
  String get cancelPasteButton => 'Annuler le collage';

  @override
  String get cancelImportButton => 'Annuler l\'importation';

  @override
  String get continueButton => 'Continuer';

  @override
  String get skipButton => 'Ignorer';

  @override
  String get keepBothButton => 'Conserver les deux';

  @override
  String get clearAllButton => 'Tout effacer';

  @override
  String get autoMountWhenUnlocksTitle =>
      'Monter automatiquement au déverrouillage du conteneur';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Exposer à nouveau ce dossier automatiquement la prochaine fois';

  @override
  String get unmountButton => 'Démonter';

  @override
  String get filtersMenuItem => 'Filtres';

  @override
  String get sortOptionsTooltip => 'Options de tri';

  @override
  String get layoutOptionsTooltip => 'Options de mise en page';

  @override
  String get lockContainerTooltip => 'Verrouiller le conteneur';

  @override
  String get renameTooltip => 'Renommer';

  @override
  String get cancelUpdatingPasswordTooltip =>
      'Annuler la mise à jour du mot de passe';

  @override
  String get unlockSettingsButton => 'Paramètres de déverrouillage';

  @override
  String get updateSavedCredentialsButton =>
      'Mettre à jour les identifiants enregistrés';

  @override
  String get verifyCredentialsTitle => 'Vérifier les identifiants';

  @override
  String get verifyButton => 'Vérifier';

  @override
  String get displayNameTitle => 'Nom d\'affichage';

  @override
  String get containerNameHint => 'Nom du conteneur';

  @override
  String get deleteFileDialogTitle => 'Supprimer le fichier ?';

  @override
  String get deleteFilePermanentWarning =>
      'Cette action est définitive et irréversible.';

  @override
  String get unsavedChangesTitle => 'Modifications non enregistrées';

  @override
  String get unsavedChangesMessage =>
      'Modifications non enregistrées. Enregistrer avant de fermer ?';

  @override
  String get discardButton => 'Abandonner';

  @override
  String get decryptingFileContent => 'Déchiffrement du contenu du fichier...';

  @override
  String get cannotOpenFile => 'Impossible d\'ouvrir le fichier';

  @override
  String get changesSavedSuccessfully =>
      'Modifications enregistrées avec succès';

  @override
  String saveFailedWithError(String error) {
    return 'Échec de l\'enregistrement : $error';
  }

  @override
  String linesCount(int count) {
    return 'Lignes : $count';
  }

  @override
  String charsCount(int count) {
    return 'Caractères : $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Échec du déchiffrement du fichier depuis le coffre.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'Ce fichier ne semble pas être un fichier texte valide.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Échec de la réécriture du fichier dans le coffre.';

  @override
  String get markdownViewerPreviewTooltip => 'Aperçu';

  @override
  String get markdownEmptyPreviewMessage =>
      'Rien à prévisualiser pour le moment.';

  @override
  String get backTooltip => 'Retour';

  @override
  String get forwardTooltip => 'Suivant';

  @override
  String get reloadTooltip => 'Recharger';

  @override
  String get optionsTooltip => 'Options';

  @override
  String get htmlViewerErrorTitle => 'Impossible d\'afficher cette page';

  @override
  String get htmlViewerLoadFailedMessage => 'Échec du chargement du fichier';

  @override
  String get enableJavaScriptDialogTitle => 'Activer JavaScript ?';

  @override
  String get enableJavaScriptDialogMessage =>
      'La page pourra exécuter ses propres scripts locaux. Elle n\'a toujours aucun accès réseau.';

  @override
  String get disableJavaScriptMenu => 'Désactiver JavaScript';

  @override
  String get enableJavaScriptMenu => 'Activer JavaScript';

  @override
  String get enterFullscreenMenu => 'Passer en plein écran';

  @override
  String get thisFolderMenu => 'Ce dossier';

  @override
  String get allInclSubfoldersMenu => 'Tout (sous-dossiers inclus)';

  @override
  String get disableShuffleMenu => 'Désactiver la lecture aléatoire';

  @override
  String get shufflePlaylistMenu => 'Lecture aléatoire de la playlist';

  @override
  String get playlistOptionsTooltip => 'Options de la playlist';

  @override
  String get screenOrientationMenu => 'Orientation de l\'écran';

  @override
  String get playlistTransitionMenu => 'Transition de la playlist';

  @override
  String get renameFileMenu => 'Renommer le fichier';

  @override
  String get deleteFileMenu => 'Supprimer le fichier';

  @override
  String get thumbnailCarouselTooltip => 'Carrousel de miniatures';

  @override
  String get advancedSettingsTooltip => 'Paramètres avancés';

  @override
  String get previousTooltip => 'Précédent';

  @override
  String get nextTooltip => 'Suivant';

  @override
  String get diagnosticsCopiedToClipboard =>
      'Diagnostics copiés dans le presse-papiers';

  @override
  String get diagnosticsErrorLabel => 'Erreur';

  @override
  String get diagnosticsStateBuffering => 'Mise en mémoire tampon';

  @override
  String get diagnosticsStatePlaying => 'Lecture en cours';

  @override
  String get diagnosticsStatePaused => 'En pause';

  @override
  String get rotate90Label => 'Pivoter de 90°';

  @override
  String get imageFitModeLabel => 'Mode d\'ajustement de l\'image';

  @override
  String get slideshowDelayLabel => 'Délai du diaporama';

  @override
  String get playbackSpeedLabel => 'Vitesse de lecture';

  @override
  String get subtitlesLabel => 'Sous-titres';

  @override
  String get playbackSettingsTitle => 'Paramètres de lecture';

  @override
  String get imageFitContain => 'Contenir';

  @override
  String get imageFitWidth => 'Ajuster à la largeur';

  @override
  String get imageFitHeight => 'Ajuster à la hauteur';

  @override
  String nSecondsDelay(int n) {
    return '$n secondes';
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
  String get sourceCodeTooltip => 'Code source';

  @override
  String get donateTooltip => 'Faire un don';

  @override
  String get shareAppTooltip => 'Partager l\'application';

  @override
  String get resetToDefaultsTooltip => 'Réinitialiser par défaut';

  @override
  String get staticLabel => 'Statique';

  @override
  String get unmuteTooltip => 'Rétablir le son';

  @override
  String get muteTooltip => 'Couper le son';

  @override
  String get clearThumbnailCacheDialogTitle =>
      'Vider le cache des miniatures ?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Supprime les miniatures en cache de ce coffre. Elles sont recréées lorsque vous parcourez les médias.';

  @override
  String get clearCacheButton => 'Vider le cache';

  @override
  String get appCacheClearedUnlockMessage =>
      'Cache de l\'application vidé. Déverrouillez le conteneur pour vider le cache interne.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'Tous les caches de miniatures ont été vidés avec succès.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'Cache de l\'application vidé, mais échec du vidage à l\'intérieur du conteneur.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Échec du vidage des caches de miniatures.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Authentifiez-vous pour modifier les paramètres';

  @override
  String get usbVaultSettingsTitle => 'Paramètres du coffre USB';

  @override
  String get vaultSettingsTitle => 'Paramètres du coffre';

  @override
  String get generalSectionHeader => 'Général';

  @override
  String get securityCredentialsSectionHeader => 'Sécurité et identifiants';

  @override
  String get securityOptionsLockedTitle => 'Options de sécurité verrouillées';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Authentifiez-vous avec les identifiants d\'origine pour modifier les paramètres de sécurité.';

  @override
  String get unlockCredentialsLabel => 'Identifiants de déverrouillage';

  @override
  String get unavailableSuffixLabel => '(Indisponible)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Configurez un schéma avant d\'enregistrer.';

  @override
  String get changePatternButton => 'Changer le schéma';

  @override
  String get setPatternButton => 'Définir un schéma';

  @override
  String get cacheDerivedKeyLabel => 'Mettre en cache la clé dérivée';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'Ignorer le KDF scrypt de CryFS la prochaine fois (clé conservée dans l\'Android Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Réutiliser la clé stockée dans l\'Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => 'Durée de vie de la clé en cache';

  @override
  String get cacheDerivedKeyLifetimeNever => 'Jusqu\'à ce que je le désactive';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Supprimée automatiquement le $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Épingler l\'algorithme pour ignorer la détection automatique au déverrouillage.';

  @override
  String get changeContainerPasswordTitle =>
      'Changer le mot de passe du conteneur';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'Les identifiants BitLocker ne peuvent pas être modifiés ici. Utilisez « Gérer BitLocker » sous Windows.';

  @override
  String get systemIntegrationSectionHeader => 'Système et intégration';

  @override
  String get autoLockDurationLabel => 'Durée avant verrouillage automatique';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Reste ouvert même lorsque l\'application se verrouille ou que l\'écran s\'éteint';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Suit les paramètres de verrouillage automatique et de verrouillage de l\'écran de l\'application';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Exposer le contenu au sélecteur de fichiers système une fois déverrouillé';

  @override
  String get thumbnailStorageSectionHeader => 'Stockage des miniatures';

  @override
  String get cacheModeLabel => 'Mode de cache';

  @override
  String get useGlobalDefaultSubtitle =>
      'Utiliser la valeur par défaut globale';

  @override
  String get thumbnailQualityLabel => 'Qualité des miniatures';

  @override
  String get clearThumbnailCacheTitle => 'Vider le cache des miniatures';

  @override
  String get vaultInformationSectionHeader => 'Informations sur le coffre';

  @override
  String get vaultInformationTileTitle => 'Voir les détails du coffre';

  @override
  String get vaultInfoLocationLabel => 'Emplacement';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Déverrouillage requis';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Déverrouillez ce coffre pour voir ses détails techniques.';

  @override
  String get vaultInfoLoadFailedTitle =>
      'Impossible de charger les informations du coffre';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Un problème est survenu lors de la lecture des détails de ce coffre.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Taille du volume';

  @override
  String get vaultInfoFileSystemLabel => 'Système de fichiers';

  @override
  String get vaultInfoReadOnlyLabel => 'Lecture seule';

  @override
  String get vaultInfoLuksVersionLabel => 'Version LUKS';

  @override
  String get vaultInfoSectorSizeLabel => 'Taille de secteur';

  @override
  String get vaultInfoVaultFormatLabel => 'Format du coffre';

  @override
  String get vaultInfoCipherComboLabel => 'Combinaison de chiffrement';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Seuil de raccourcissement des noms de fichiers';

  @override
  String get vaultInfoFormatVersionLabel => 'Version du format';

  @override
  String get vaultInfoContentCipherLabel => 'Chiffrement du contenu';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Noms de fichiers';

  @override
  String get vaultInfoPlaintextNamesValue => 'Non chiffrés';

  @override
  String get vaultInfoEncryptedNamesValue => 'Chiffrés';

  @override
  String get vaultInfoBlockCipherLabel => 'Chiffrement par bloc';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Créé avec';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => 'Dernière ouverture avec';

  @override
  String get vaultInfoYesValue => 'Oui';

  @override
  String get vaultInfoNoValue => 'Non';

  @override
  String get vaultInfoBitlockerNote =>
      'Les métadonnées d\'en-tête BitLocker ne sont pas analysées ; le chiffrement et la version ne sont donc pas disponibles.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Configurez un schéma ci-dessus avant d\'enregistrer.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'Cette méthode de déverrouillage nécessite un mot de passe, ou « Mettre en cache la clé dérivée » avec des fichiers-clés.';

  @override
  String get saveConfigurationButton => 'Enregistrer la configuration';

  @override
  String get incorrectPatternError => 'Schéma incorrect';

  @override
  String get verifyPatternTitle => 'Vérifier le schéma';

  @override
  String get verificationFailedError => 'Échec de la vérification';

  @override
  String get incorrectCredentialsError => 'Identifiants incorrects';

  @override
  String get containerPasswordOptionalLabel =>
      'Mot de passe du conteneur (facultatif si fichiers-clés uniquement)';

  @override
  String get pimOptionalLabel => 'PIM (facultatif)';

  @override
  String get usbDriveLockedLabel => 'Clé USB · Verrouillée';

  @override
  String get lockedContainerLabel => 'Conteneur verrouillé';

  @override
  String get operationInProgressWaitMessage =>
      'Une opération est en cours. Veuillez patienter avant de verrouiller.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Échec du verrouillage : $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'Un nouveau mot de passe ou des fichiers-clés sont requis.';

  @override
  String get newPasswordsDoNotMatch =>
      'Les nouveaux mots de passe ne correspondent pas.';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'Mot de passe changé avec succès.';

  @override
  String get failedToChangePasswordMessage =>
      'Échec du changement de mot de passe. Vérifiez les anciens identifiants.';

  @override
  String get currentCredentialsSectionHeader => 'Identifiants actuels';

  @override
  String get oldPasswordLabel => 'Ancien mot de passe';

  @override
  String get oldPimOptionalLabel => 'Ancien PIM (facultatif)';

  @override
  String get newCredentialsSectionHeader => 'Nouveaux identifiants';

  @override
  String get newPimOptionalLabel => 'Nouveau PIM (facultatif)';

  @override
  String get noContainersYetTitle => 'Aucun conteneur pour le moment';

  @override
  String get dashboardEmptyStateMessage =>
      'Montez un conteneur VeraCrypt, branchez une clé USB ou créez un nouveau coffre.';

  @override
  String get sortFieldName => 'Nom';

  @override
  String get sortFieldSize => 'Taille';

  @override
  String get sortFieldType => 'Type';

  @override
  String get sortFieldDate => 'Date';

  @override
  String get layoutModeDetailedList => 'Liste détaillée';

  @override
  String get layoutModeCompactList => 'Liste compacte';

  @override
  String get layoutModeGalleryGrid => 'Grille galerie';

  @override
  String get galleryModeAction => 'Galerie';

  @override
  String get galleryModeTooltip => 'Mode galerie';

  @override
  String get optionsAction => 'Options';

  @override
  String get optionsActionTooltip => 'Options';

  @override
  String get dateToday => 'Aujourd\'hui';

  @override
  String get dateYesterday => 'Hier';

  @override
  String get dateEarlier => 'Plus tôt';

  @override
  String get readOnlyCantDeleteTooltip =>
      'Lecture seule — impossible de supprimer';

  @override
  String get readOnlyCantMoveTooltip =>
      'Lecture seule — impossible de déplacer';

  @override
  String get readOnlyCantRenameTooltip =>
      'Lecture seule — impossible de renommer';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (calcul en cours…)';
  }

  @override
  String get sizeCalculatingLabel => 'calcul en cours…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Modifiez les éléments sécurisés pour les renommer';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Les éléments du coffre ne peuvent pas être ouverts dans des applications externes';

  @override
  String get itemsCannotBeSharedMessage =>
      'Ces éléments ne peuvent pas être partagés avec d\'autres applications';

  @override
  String get mountedReadOnlyTooltip => 'Monté en lecture seule';

  @override
  String get readOnlyBadgeAbbreviation => 'LS';

  @override
  String freeSpaceLabel(String bytes) {
    return '$bytes libres';
  }

  @override
  String get filteredLabel => 'filtré';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dossiers',
      one: '1 dossier',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'Tous les fichiers';

  @override
  String get filterImagesOption => 'Images';

  @override
  String get filterVideosOption => 'Vidéos';

  @override
  String get filterAudioOption => 'Audio';

  @override
  String get filterDocumentsOption => 'Documents';

  @override
  String get folderExposedAsStorageExplanation =>
      'Ce dossier est exposé comme emplacement de stockage ; d\'autres apps peuvent donc parcourir ses fichiers.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments existent déjà',
      one: '1 élément existe déjà',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Choisissez une action pour chaque élément, ou appliquez-en une à tous.';

  @override
  String get skipAllChipLabel => 'Tout ignorer';

  @override
  String get overwriteAllChipLabel => 'Tout remplacer';

  @override
  String get overwriteItemDropdownLabel => 'Remplacer';

  @override
  String get overwriteFolderDropdownLabel => 'Remplacer le dossier';

  @override
  String get fileOpsTransfersInProgressTitle => 'Transferts en cours';

  @override
  String get fileOpsRecentTransfersTitle => 'Transferts récents';

  @override
  String get fileOpsNoRecentTransfersMessage => 'Aucun transfert récent';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Les copies, déplacements et suppressions apparaîtront ici pendant leur exécution.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String get fileOpsDismissTooltip => 'Ignorer';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments ont échoué :',
      one: '1 élément a échoué :',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ $count de plus';
  }

  @override
  String get transferActivityTooltip => 'Transferts';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/s';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '~$time restant';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'Erreur de lecture du fichier : $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Aperçu non disponible pour ce type de fichier.';

  @override
  String get avifFailedToRenderMessage => 'Échec de l\'affichage de l\'AVIF';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Échec du chargement de l\'image chiffrée';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Échec du chargement de l\'image chiffrée : $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'Cette image est trop grande pour être prévisualisée';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'Mémoire insuffisante pour prévisualiser cette image. Fermez d\'autres apps et réessayez.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Format d\'image invalide ou corrompu.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current sur $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current sur $total  ·  analyse en cours…';
  }

  @override
  String get mediaViewerScanningLabel => 'Analyse en cours…';

  @override
  String get mediaFileDeletedMessage => 'Fichier supprimé avec succès';

  @override
  String get mediaFileDeleteFailedMessage =>
      'Échec de la suppression du fichier';

  @override
  String get mediaFileRenamedMessage => 'Fichier renommé avec succès';

  @override
  String get aboutScreenTitle => 'À propos';

  @override
  String get couldNotOpenLinkMessage => 'Impossible d\'ouvrir le lien';

  @override
  String get fileManagerSettingsTitle =>
      'Paramètres du gestionnaire de fichiers';

  @override
  String get showMediaThumbnailsLabel => 'Afficher les miniatures des médias';

  @override
  String get showMediaThumbnailsDesc =>
      'Afficher les miniatures des images et vidéos dans la vue liste';

  @override
  String get showFileNamesLabel => 'Afficher les noms de fichiers';

  @override
  String get showFileNamesDesc =>
      'Afficher les libellés textuels sous les éléments en vue grille';

  @override
  String get showBreadcrumbBarLabel => 'Afficher le fil d\'Ariane';

  @override
  String get showBreadcrumbBarDesc =>
      'Barre de navigation du chemin en haut du navigateur';

  @override
  String get showStatsBarLabel => 'Afficher la barre de statistiques';

  @override
  String get showStatsBarDesc =>
      'Bandeau d\'informations sur le nombre de fichiers et l\'espace libre';

  @override
  String get autoStartPlaylistModeLabel =>
      'Démarrage automatique du mode playlist';

  @override
  String get autoStartPlaylistModeDesc =>
      'Démarrer en mode liste de lecture à l\'ouverture d\'un média';

  @override
  String get showPlaylistCarouselLabel =>
      'Afficher le carrousel de la playlist';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get playLabel => 'Lecture';

  @override
  String get emptyFolderTitle => 'Dossier vide';

  @override
  String get emptyFolderMessage =>
      'Utilisez l\'action Ajouter pour créer des fichiers ou en importer depuis l\'appareil.';

  @override
  String get noResultsTitle => 'Aucun résultat';

  @override
  String noResultsForQueryMessage(String query) {
    return 'Rien dans ce dossier ne correspond à \"$query\".';
  }

  @override
  String get playlistScrollModeMenu => 'Mode de défilement de la playlist';

  @override
  String get playlistScrollHorizontalLabel => 'Horizontal';

  @override
  String get playlistScrollVerticalPageLabel => 'Vertical par page';

  @override
  String get playlistScrollVerticalContinuousLabel => 'Vertical continu';

  @override
  String get redoTooltip => 'Rétablir';

  @override
  String get autosavingLabel => 'Enregistrement automatique…';

  @override
  String get savingLabel => 'Enregistrement…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Appareil photo déconnecté : $message';
  }

  @override
  String get unknownErrorFallback => 'erreur inconnue';

  @override
  String get panoramaModeWide => 'Large';

  @override
  String get panoramaStitching => 'Assemblage en cours…';

  @override
  String panoramaShotCount(int count) {
    return 'Photos : $count';
  }

  @override
  String get panoramaWaitingForMotionSensor =>
      'En attente du capteur de mouvement…';

  @override
  String get panoramaStartSphereHint =>
      'Appuyez sur le déclencheur, puis visez chaque point';

  @override
  String get panoramaStartWideHint =>
      'Appuyez sur le déclencheur, puis balayez régulièrement';

  @override
  String get panoramaHoldStillHint => 'Ne bougez pas…';

  @override
  String get panoramaKeepVerticallyAlignedHint =>
      'Gardez l’alignement vertical';

  @override
  String get panoramaKeepLevelHint => 'Gardez le téléphone à niveau';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Visez un point (ou ne bougez pas pour déclencher)';

  @override
  String get panoramaSlowDownHint => 'Ralentissez';

  @override
  String get panoramaAimAtDotHint => 'Visez un point';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Suivez la ligne — appuyez sur $done pour terminer';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'Cet appareil ne possède pas de capteur de mouvement pour les panoramas';

  @override
  String get panoramaRearCameraRequiredError =>
      'Les panoramas nécessitent l’appareil photo arrière';

  @override
  String get panoramaNotEnoughPhotosError =>
      'Pas assez de photos. Continuez à balayer un peu plus longtemps.';

  @override
  String get panoramaStitchFailedError => 'Impossible d’assembler le panorama';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Autorisations caméra et microphone requises.';

  @override
  String cameraErrorMessage(String error) {
    return 'Erreur de l\'appareil photo : $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage =>
      'Échec de la capture de la photo';

  @override
  String get cameraRecordingFailedMessage => 'Échec de l\'enregistrement';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Échec de l\'enregistrement : $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'L\'enregistrement était trop court pour être sauvegardé';

  @override
  String get cameraCouldNotSaveRecordingMessage =>
      'Impossible d\'enregistrer la vidéo';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'Impossible d\'enregistrer la capture. Elle reste disponible pour réessayer.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'Espace insuffisant dans le coffre. Libérez-en et réessayez.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'Impossible d\'enregistrer la vidéo : $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Application';

  @override
  String get aboutTagline =>
      'Gratuit · Open source · Coffre chiffré hors ligne';

  @override
  String get aboutVersionTitle => 'Version';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => 'Nouveautés';

  @override
  String get aboutWhatsNewSubtitle =>
      'Voir les changements récents et les notes de version';

  @override
  String get aboutPrivacySecurityTitle => 'Confidentialité et sécurité';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'Aucune télémétrie, le déchiffrement se fait en mémoire';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'Aucune télémétrie, déchiffrement en mémoire et ce que le système peut encore conserver';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'Aucun accès réseau, le déchiffrement se fait en mémoire';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Formats pris en charge';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt et LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Volumes standards et cachés, PIM personnalisé, fichiers-clés, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker et BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'Prise en charge des phrases de passe utilisateur et de la clé de récupération numérique à 48 chiffres';

  @override
  String get aboutDirectoryVaultsTitle => 'Coffres dossier';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM et SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 et AES-SIV), CryFS (v0.10+, 21 chiffrements)';

  @override
  String get aboutVhdTitle => 'Disques durs virtuels (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'Traduction BAT pour les images disque fixes et dynamiques extensibles';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Moteur natif principal';

  @override
  String get aboutCompiledLibrariesTitle => 'Bibliothèques C++ compilées';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (cryptographie matérielle ARMv8 et SHA-2)\n• libavif et libgav1 (décodeur d\'image AVIF natif)\n• libarchive v3.8.9 (moteur d\'archives ZIP, 7-Zip, RAR et TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 et exFAT)\n• Tuxera NTFS-3G et mkntfs embarqué\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (lecture de codes QR)\n• cJSON v1.7.18 (métadonnées LUKS2 et Cryptomator)';

  @override
  String get aboutCommunitySectionHeader => 'Communauté et open source';

  @override
  String get aboutReportIssueTitle => 'Signaler un problème';

  @override
  String get aboutReportIssueSubtitle =>
      'Vous avez trouvé un bug ? Soumettez un signalement sur GitHub';

  @override
  String get reportIssueSheetTitle => 'Signaler un problème';

  @override
  String get reportIssueSheetSubtitle =>
      'Choisissez l\'option la plus proche — ouvre un formulaire GitHub prérempli';

  @override
  String get reportIssueBugTitle => 'Rapport de bug';

  @override
  String get reportIssueContainerTitle => 'Problème de conteneur / coffre';

  @override
  String get reportIssueContainerSubtitle =>
      'Problème de déverrouillage, de montage ou spécifique au format';

  @override
  String get reportIssueFeatureTitle => 'Demande de fonctionnalité';

  @override
  String get reportIssueOtherTitle => 'Autre chose';

  @override
  String get reportIssueOtherSubtitle =>
      'Parcourir tous les modèles sur GitHub';

  @override
  String get aboutContributorsTitle => 'Contributeurs';

  @override
  String get aboutContributorsSubtitle =>
      'Les personnes qui ont aidé à créer VaultExplorer';

  @override
  String get aboutLicensesTitle => 'Licences open source';

  @override
  String get aboutLicensesSubtitle =>
      'Bibliothèques tierces utilisées dans cette application';

  @override
  String get aboutFooterMadeWithLove => 'Fait avec ❤ pour la confidentialité.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — un coffre gratuit, open source et hors ligne pour Android et ordinateur.\n\nStockez mots de passe, notes et fichiers dans un conteneur chiffré (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Lien partageable copié dans le presse-papiers';

  @override
  String get aboutPrivacySheetTitle =>
      'Confidentialité et sécurité des données';

  @override
  String get aboutPrivacySheetSubtitle =>
      'Conception 100% hors ligne, sécurité de la mémoire locale';

  @override
  String get privacyPointNoNetworkTitle => 'Aucun accès réseau requis';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer ne demande pas l\'autorisation android.permission.INTERNET et ne peut donc utiliser aucun réseau.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer ne contient ni analyse ni télémétrie. La lecture multimédia parvient au lecteur intégré via une connexion strictement locale sur cet ordinateur, protégée par un jeton aléatoire.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'Le déchiffrement et le rechiffrement s\'effectuent en mémoire. Quelques actions placent des données lisibles sur cet ordinateur : l\'exportation, l\'ouverture d\'un fichier dans une autre application et l\'aperçu d\'un fichier contenu dans une archive. Les aperçus d\'archive utilisent un dossier privé que seul votre compte peut ouvrir ; il est vidé lorsque vous verrouillez le coffre ou fermez l\'application. Les modifications volumineuses des coffres CryFS sont conservées en mémoire ou dans un fichier temporaire chiffré.';

  @override
  String get privacyPointSavedVaultsTitleDesktop =>
      'Liste des coffres enregistrés';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'Les noms, chemins et méthodes de déverrouillage des coffres que vous choisissez de mémoriser sont conservés dans un fichier chiffré situé dans le dossier local des données d\'application de votre compte, et non dans Documents ni dans un dossier synchronisé. Activez « Ne pas enregistrer la liste des coffres » dans les réglages pour les conserver uniquement en mémoire. D\'anciennes versions enregistraient cette liste sans chiffrement dans Documents ; si ce dossier est synchronisé dans le cloud, supprimez-y l\'ancien fichier containers_v2.json.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'Ce que le système peut encore conserver';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Tout ce que vous exportez, ouvrez dans une autre application, montez ou copiez à l\'extérieur quitte la protection de VaultExplorer : l\'application destinataire peut en garder une copie, et votre système d\'exploitation peut conserver des listes de fichiers récents, des vidages mémoire ou de plantage ainsi que des traces d\'installation. N\'utilisez ces actions que pour ce dont vous avez besoin.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Déchiffré en mémoire';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'Le déchiffrement et le rechiffrement se font en mémoire. Les rares opérations qui nécessitent un fichier temporaire, comme l\'enregistrement vidéo ou l\'exportation, le gardent dans le stockage privé de l\'app et l\'écrasent par des zéros ensuite.';

  @override
  String get privacyPointNoAnalyticsTitle =>
      'Aucun outil d\'analyse ni de télémétrie';

  @override
  String get privacyPointNoAnalyticsBody =>
      'Aucun rapport de plantage, suivi d\'utilisation ou SDK tiers ne collecte de données sur vous ou votre appareil.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'Les secrets restent dans le gestionnaire d\'identifiants du système';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Les mots de passe et clés mémorisés sont enregistrés avec la protection des identifiants de votre système d\'exploitation (Windows DPAPI ou le trousseau Linux), et non dans les fichiers propres de VaultExplorer.';

  @override
  String get privacyPointKeystoreTitle =>
      'Les secrets restent dans l\'Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Les mots de passe, schémas et clés dérivées mis en cache mémorisés sont chiffrés en AES-GCM avec une clé du Keystore Android (matérielle lorsque c\'est pris en charge).';

  @override
  String get privacyPointPosixTitle =>
      'Accélération POSIX et accès au stockage';

  @override
  String get privacyPointPosixBody =>
      'Les fichiers des coffres dossier sont lus et écrits directement lorsque c\'est possible, sans passer par la couche SAF d\'Android, plus lente.';

  @override
  String get privacyPointScreenClipboardTitle =>
      'Protection de l\'écran et du presse-papiers';

  @override
  String get privacyPointScreenClipboardBody =>
      'Blocage de l\'aperçu dans le sélecteur de tâches, blocage facultatif des captures d\'écran (FLAG_SECURE), plus une désinfection automatique du presse-papiers corrompu lors de la mise au point de la fenêtre. Les mots de passe copiés depuis la Item Vault sont marqués comme sensibles sur Android 13+ et effacés automatiquement 30 secondes plus tard s\'ils ne sont pas utilisés.';

  @override
  String get privacyPointMaskModeTitle => 'Mode Masque';

  @override
  String get privacyPointMaskModeBody =>
      'Déguise éventuellement l\'app en gestionnaire de fichiers local fonctionnel, avec une autre icône et un autre nom. Maintenez le titre appuyé 2 secondes pour accéder à votre coffre.';

  @override
  String get privacyPointExternalLinksTitle =>
      'Les liens externes s\'ouvrent dans le navigateur';

  @override
  String get privacyPointExternalLinksBody =>
      'Les liens s\'ouvrent dans votre navigateur par défaut.';

  @override
  String get truncatedListingWarning =>
      'Affichage des 50 000 premiers éléments — ce dossier en contient davantage.';

  @override
  String get masonryStyleLabel => 'Disposition de la mosaïque';

  @override
  String get masonryStyleRows => 'Lignes justifiées';

  @override
  String get masonryStyleColumns => 'Colonnes';

  @override
  String get gridCornerStyleLabel => 'Coins des miniatures';

  @override
  String get gridCornerRoundedLabel => 'Arrondis';

  @override
  String get gridCornerSquareLabel => 'Carrés';

  @override
  String get gridSpacingLabel => 'Espacement des miniatures';

  @override
  String get gridSpacingNone => 'Aucun';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'Adapter à la taille des cellules';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Taille auto · qualité $quality %';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size px · qualité $quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Disposition de la barre d\'outils';

  @override
  String get listViewOptionsSectionHeader => 'Options de la vue en liste';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Colonnes de la liste détaillée';

  @override
  String get galleryGridViewSectionHeader => 'Vue en grille galerie';

  @override
  String get browserLayoutSectionHeader => 'Disposition du navigateur';

  @override
  String get mediaViewerSectionHeader => 'Visionneuse multimédia';

  @override
  String get viewModeAction => 'Mode d\'affichage';

  @override
  String get sortAction => 'Trier';

  @override
  String get playMediaAction => 'Lire les médias';

  @override
  String get libraryTabAlbums => 'Albums';

  @override
  String get libraryTabArtists => 'Artistes';

  @override
  String get libraryTabGenres => 'Genres';

  @override
  String get libraryTabTracks => 'Pistes';

  @override
  String get libraryTabFolders => 'Dossiers';

  @override
  String get nowPlayingQueue => 'File d\'attente';

  @override
  String get nowPlayingShuffle => 'Aléatoire';

  @override
  String get nowPlayingRepeatOff => 'Répétition désactivée';

  @override
  String get nowPlayingRepeatAll => 'Tout répéter';

  @override
  String get nowPlayingRepeatOne => 'Répéter cette piste';

  @override
  String get nowPlayingOpenViewer => 'Ouvrir dans le lecteur multimédia';

  @override
  String get nowPlayingCollapse => 'Réduire le lecteur';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dossiers',
      one: '1 dossier',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Rechercher de la musique';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers audio jusqu\'à présent',
      one: '1 fichier audio jusqu\'à présent',
    );
    return 'Parcours des dossiers... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Lecture des balises... $read sur $total';
  }

  @override
  String get libraryScanStop => 'Arrêter';

  @override
  String get libraryEmptyTitle => 'Aucune musique trouvée';

  @override
  String get libraryEmptyMessage =>
      'Aucun fichier audio dans ce coffre, ou ses dossiers n\'ont pas pu être lus.';

  @override
  String get libraryNoResults => 'Aucun résultat pour votre recherche';

  @override
  String get libraryUnknownArtist => 'Artiste inconnu';

  @override
  String get libraryUnknownAlbum => 'Album inconnu';

  @override
  String get libraryUnknownGenre => 'Genre inconnu';

  @override
  String get libraryVariousArtists => 'Artistes divers';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistes',
      one: '1 piste',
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
  String get libraryPlayAll => 'Lire';

  @override
  String get libraryShuffleAll => 'Aléatoire';

  @override
  String get libraryMenuRescan => 'Rechercher les modifications';

  @override
  String get libraryMenuRebuild => 'Relire toutes les balises';

  @override
  String get libraryMenuDeleteSaved => 'Supprimer l\'index enregistré';

  @override
  String get libraryMenuDeleteSavedDone => 'Index enregistré supprimé';

  @override
  String get libraryIncompleteNote =>
      'Certains dossiers n\'ont pas pu être lus ; des fichiers supprimés peuvent donc encore apparaître.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers n\'ont pas pu être lus',
      one: '1 fichier n\'a pas pu être lu',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'Trier';

  @override
  String get librarySortTitle => 'Titre';

  @override
  String get librarySortArtist => 'Artiste';

  @override
  String get librarySortYear => 'Année';

  @override
  String get librarySortRecentlyAdded => 'Ajoutés récemment';

  @override
  String get librarySortName => 'Nom';

  @override
  String get librarySortTrackCount => 'Nombre de pistes';

  @override
  String get librarySortLength => 'Durée';

  @override
  String get librarySortReverse => 'Ordre inverse';

  @override
  String get musicModeAction => 'Mode musique';

  @override
  String get musicModeMenuFolders => 'Dossiers de musique';

  @override
  String get musicModeMenuTurnOff => 'Désactiver le mode musique';

  @override
  String get libraryStorageInVault => 'Index enregistré dans ce coffre';

  @override
  String get libraryStorageThisDevice =>
      'Index enregistré et chiffré sur cet appareil';

  @override
  String get musicScopeMessage =>
      'Choisissez ce que le mode musique doit inclure.';

  @override
  String get musicScopeAll => 'Tout dans cet emplacement';

  @override
  String get musicScopeAllHint =>
      'Parcourt tous les dossiers. Plus lent sur les emplacements volumineux.';

  @override
  String get musicScopeChoose => 'Certains dossiers uniquement';

  @override
  String get musicScopeAddFolder => 'Ajouter un dossier';

  @override
  String get musicScopeNoFolders => 'Aucun dossier sélectionné pour l\'instant';

  @override
  String get musicScopeStart => 'Démarrer';

  @override
  String get musicScopePickerAdd => 'Ajouter ce dossier';

  @override
  String get musicScopePickerEmpty => 'Aucun sous-dossier ici';

  @override
  String get musicScopePickerRoot => 'Niveau supérieur';

  @override
  String get musicScopeRemoveFolder => 'Supprimer le dossier';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artistes',
      one: '1 artiste',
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
      other: '$count pistes',
      one: '1 piste',
    );
    return 'Lecture de $_temp0 de $source. Les autres sont dans d\'autres emplacements.';
  }

  @override
  String get musicCoverChoose => 'Choisir une image de couverture';

  @override
  String get musicCoverRemove => 'Supprimer la couverture personnalisée';

  @override
  String get musicCoverFailed =>
      'Impossible d\'utiliser cette image comme couverture';

  @override
  String get musicMiniPrevious => 'Précédent';

  @override
  String get musicMiniNext => 'Suivant';

  @override
  String get musicMiniPlay => 'Lire';

  @override
  String get musicMiniPause => 'Pause';

  @override
  String get musicMiniStop => 'Arrêter la lecture';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free libres / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Vol $volId · Monté';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Capacité utilisable du lecteur : $mb Mo. Ne doit pas être dépassée.';
  }

  @override
  String get unlockMethodManualPassword => 'Mot de passe manuel';

  @override
  String get unlockMethodRememberPassword => 'Mémoriser le mot de passe';

  @override
  String get unlockMethodBiometrics => 'Déverrouillage biométrique';

  @override
  String get unlockMethodPattern => 'Déverrouillage par schéma';

  @override
  String get unlockMethodPin => 'Déverrouillage par PIN';

  @override
  String get unlockMethodSubtitlePassword =>
      'Saisir le mot de passe à chaque fois';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Stocké en toute sécurité dans l\'Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Utiliser l\'empreinte digitale ou le visage pour déverrouiller';

  @override
  String get unlockMethodSubtitlePattern =>
      'Dessiner un schéma pour déverrouiller';

  @override
  String get unlockMethodSubtitlePin => 'Saisir un code PIN pour déverrouiller';

  @override
  String get videoDecoderUnavailableError =>
      'Décodeur vidéo indisponible — conflit d\'accès au codec matériel';

  @override
  String get mediaStreamInitFailedError =>
      'Échec de l\'initialisation du flux multimédia';

  @override
  String get invalidAvifImage => 'Image AVIF invalide';

  @override
  String get verbImport => 'Importer';

  @override
  String get verbImported => 'Importé';

  @override
  String get verbExported => 'Exporté';

  @override
  String get verbMoved => 'Déplacé';

  @override
  String get verbCopied => 'Copié';

  @override
  String get verbDeleted => 'Supprimé';

  @override
  String get verbImporting => 'Importation';

  @override
  String get verbExporting => 'Exportation';

  @override
  String get verbMoving => 'Déplacement';

  @override
  String get verbCopying => 'Copie';

  @override
  String get verbDeleting => 'Suppression';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments $verb',
      one: '1 élément $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count ignorés';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count échoués';
  }

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get statusFailed => 'Échoué';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get fileOpCheckingSpace => 'Vérification de l\'espace disponible…';

  @override
  String get fileOpResolvingConflicts => 'Résolution des conflits…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'Espace insuffisant — $required nécessaires, seulement $free libres';
  }

  @override
  String get fileOpMoveFailed => 'Échec du déplacement';

  @override
  String get fileOpCopyFailed => 'Échec de la copie';

  @override
  String get fileOpDeleteFailed => 'Échec de la suppression';

  @override
  String get fileOpDiskFull => 'Disque plein';

  @override
  String get fileOpImporting => 'Importation…';

  @override
  String get fileOpExporting => 'Exportation…';

  @override
  String fileOpImportingName(String name) {
    return 'Importation de $name…';
  }

  @override
  String fileOpExportingName(String name) {
    return 'Exportation de $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return 'Déplacement de $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'Copie de $name…';
  }

  @override
  String get fileOpDeleting => 'Suppression…';

  @override
  String fileOpDeletingName(String name) {
    return 'Suppression de $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments supprimés',
      one: '1 élément supprimé',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint =>
      'Rechercher dans tous les sous-dossiers…';

  @override
  String get deepSearchEnabledTooltip =>
      'Recherche dans les sous-dossiers — appuyez pour ce dossier uniquement';

  @override
  String get deepSearchDisabledTooltip =>
      'Recherche dans le dossier actuel — appuyez pour inclure les sous-dossiers';

  @override
  String get filterAction => 'Filtrer';

  @override
  String get bookmarkAction => 'Ajouter aux favoris';

  @override
  String get unbookmarkAction => 'Retirer des favoris';

  @override
  String get bookmarkSelectedAction => 'Ajouter la sélection aux favoris';

  @override
  String get unbookmarkSelectedAction => 'Retirer la sélection des favoris';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments ajoutés aux favoris',
      one: '1 élément ajouté aux favoris',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments retirés des favoris',
      one: '1 élément retiré des favoris',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Afficher la barre des favoris';

  @override
  String get showBookmarkBarDesc =>
      'Afficher les éléments favoris dans une barre ou un panneau latéral';

  @override
  String get bookmarkBarSectionHeader => 'Barre des favoris';

  @override
  String get noBookmarksYet => 'Aucun élément mis en favori pour le moment';

  @override
  String get reorderBookmarksTitle => 'Réorganiser les favoris';

  @override
  String get drawerBookmarksSectionTitle => 'Favoris';

  @override
  String get openAction => 'Ouvrir';

  @override
  String get bookmarkTargetMissing => 'L’élément en favori n’existe plus';

  @override
  String get navBarVaultsLabel => 'Coffres';

  @override
  String get navBarToolsLabel => 'Outils';

  @override
  String get toolsSearchHint => 'Rechercher des outils…';

  @override
  String get toolsSectionContainerUtilities => 'Utilitaires de conteneur';

  @override
  String get toolsSectionFileCryptography => 'Cryptographie de fichiers';

  @override
  String get toolsSectionStorageDiagnostics => 'Stockage et diagnostics';

  @override
  String get toolContainerSplitterTitle => 'Fractionner et joindre';

  @override
  String get toolContainerSplitterSubtitle =>
      'Fractionner un conteneur en morceaux, ou les réunir';

  @override
  String get toolContainerRepairTitle => 'Vérifier et réparer';

  @override
  String get toolContainerRepairSubtitle =>
      'Diagnostiquer les problèmes d\'en-tête ou de système de fichiers';

  @override
  String get toolSingleFileCryptoTitle => 'Chiffrer / déchiffrer des fichiers';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Protéger un ou plusieurs fichiers sans conteneur complet';

  @override
  String get toolStorageAnalyzerTitle => 'Analyseur de stockage';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'Voir ce qui occupe de l’espace dans le stockage local ou un coffre monté.';

  @override
  String get toolDuplicateFinderTitle => 'Détecteur de fichiers en double';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Trouver et supprimer les fichiers en double identiques octet par octet pour libérer de l\'espace';

  @override
  String get toolHashVerifierTitle =>
      'Vérificateur de somme de contrôle et de hachage';

  @override
  String get toolHashVerifierSubtitle =>
      'Vérifier que les gros fichiers ne sont pas corrompus avec des sommes de contrôle MD5/SHA';

  @override
  String get hashVerifierModeCompute => 'Calculer';

  @override
  String get hashVerifierModeVerify => 'Vérifier';

  @override
  String get hashVerifierSelectSourceTitle =>
      'Sélectionner la source du fichier';

  @override
  String get hashVerifierAlgorithmsLabel => 'Algorithmes';

  @override
  String get hashVerifierNoAlgorithmSelected =>
      'Sélectionnez au moins un algorithme';

  @override
  String get hashVerifierFilesLabel => 'Fichiers à hacher';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Calculer $count hachages',
      one: 'Calculer le hachage',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'Fichier $current sur $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Annulé.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers n\'ont pas pu être hachés',
      one: '1 fichier n\'a pas pu être haché',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'Copié dans le presse-papiers';

  @override
  String get hashVerifierExportManifestButton =>
      'Exporter en tant que manifeste';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Algorithme du manifeste';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Enregistré dans $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Échec de l\'exportation : $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Charger un manifeste';

  @override
  String get hashVerifierChangeManifestButton => 'Changer';

  @override
  String get hashVerifierManifestLabel => 'Fichier manifeste';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '1 entrée',
      zero: 'Aucune entrée',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'Ajouter tous les fichiers de ce dossier';

  @override
  String get hashVerifierAddFilesToVerifyButton =>
      'Ajouter des fichiers à vérifier';

  @override
  String get hashVerifierVerifyAllButton => 'Tout vérifier';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Vérification du fichier $current sur $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok correspondent, $mismatch ne correspondent pas, $missing manquants';
  }

  @override
  String get hashVerifierStatusMatch => 'Correspond';

  @override
  String get hashVerifierStatusMismatch => 'Ne correspond pas';

  @override
  String get hashVerifierStatusMissing => 'Fichier non ajouté';

  @override
  String get hashVerifierStatusPending => 'Pas encore vérifié';

  @override
  String get hashVerifierExpectedLabel => 'Attendu';

  @override
  String get hashVerifierActualLabel => 'Réel';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fichiers supplémentaires non répertoriés dans le manifeste',
      one: '1 fichier supplémentaire non répertorié dans le manifeste',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Chargez un fichier manifeste pour commencer';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'Aucune entrée de somme de contrôle trouvée dans ce fichier';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'Impossible de lire le manifeste : $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers ajoutés depuis le dossier du coffre',
      one: '1 fichier ajouté depuis le dossier du coffre',
      zero: 'Aucun nouveau fichier trouvé',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Coffre';

  @override
  String get hashVerifierVaultPickerLabel => 'Coffre';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'Aucun coffre n\'est actuellement monté';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Vérifier tout le coffre';

  @override
  String get hashVerifierVaultScanningLabel => 'Analyse du coffre…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers découverts',
      one: '1 fichier découvert',
      zero: 'Aucun fichier découvert pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'Vérifier tout le coffre ?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Démarrer la vérification';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Vérification $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle =>
      'Vérification du coffre terminée';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers vérifiés',
      one: '1 fichier vérifié',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$size traités';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réussis',
      one: '1 réussi',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échoués',
      one: '1 échoué',
      zero: '0 échoué',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Temps écoulé : $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage =>
      'Vérification du coffre annulée.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Échec de la vérification du coffre : $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'Nouvelle vérification';

  @override
  String get hashVerifierVaultActionComputeTitle => 'Calculer tout le coffre';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Vérifier tout le coffre';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Vérifier un coffre entier nécessite un manifeste provenant d\'un coffre.';

  @override
  String get duplicateFinderTargetLabel => 'Coffre cible';

  @override
  String get duplicateFinderTargetAllVaults => 'Tous les coffres ouverts';

  @override
  String get duplicateFinderStartScan => 'Démarrer l\'analyse';

  @override
  String get duplicateFinderCancelScan => 'Annuler l\'analyse';

  @override
  String get duplicateFinderRescan => 'Réanalyser';

  @override
  String get duplicateFinderScanningStage1 =>
      'Étape 1 : indexation et regroupement par taille...';

  @override
  String get duplicateFinderScanningStage2 =>
      'Étape 2 : vérification des en-têtes partiels des fichiers...';

  @override
  String get duplicateFinderScanningStage3 =>
      'Étape 3 : vérification complète des hachages d\'octets...';

  @override
  String get duplicateFinderNoDuplicatesTitle =>
      'Aucun fichier en double trouvé';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'Aucun doublon — tous les fichiers analysés sont uniques.';

  @override
  String get duplicateFinderSelectRedundant =>
      'Sélectionner les copies redondantes';

  @override
  String get duplicateFinderSelectAll => 'Tout sélectionner';

  @override
  String get duplicateFinderOriginalLabel => 'Original';

  @override
  String get duplicateFinderDuplicateLabel => 'Doublon';

  @override
  String get duplicateFinderConfirmDeleteTitle =>
      'Supprimer les fichiers en double ?';

  @override
  String get duplicateFinderSearchHint =>
      'Rechercher des doublons par nom ou chemin...';

  @override
  String get toolNotImplementedYetMessage =>
      'Pas encore disponible — prévu dans une prochaine mise à jour.';

  @override
  String get splitJoinModeSplit => 'Fractionner';

  @override
  String get splitJoinModeJoin => 'Joindre';

  @override
  String get splitSourceFileLabel => 'Fichier source';

  @override
  String get splitChunkSizeLabel => 'Taille des morceaux';

  @override
  String get splitChunkSizeCustomLabel => 'Taille personnalisée (Mo)';

  @override
  String get splitChunkSizeFourMb => '4 Mo';

  @override
  String get splitChunkSizeCloud8mb => '8 Mo';

  @override
  String get splitChunkSizeCloud32mb => '32 Mo';

  @override
  String get splitChunkSizeCloud => '100 Mo';

  @override
  String get splitChunkSizeFat32 => '2 Go';

  @override
  String get splitChunkSizeFourGb => '4 Go';

  @override
  String get splitChunkSizeCustom => 'Personnalisé';

  @override
  String get splitContainerButton => 'Fractionner le conteneur';

  @override
  String get joinFirstPartLabel => 'Première partie';

  @override
  String get joinOutputFileNameLabel => 'Nom du fichier de sortie';

  @override
  String get joinContainerButton => 'Joindre les fichiers';

  @override
  String get chooseFileButton => 'Choisir un fichier';

  @override
  String get chooseFolderButton => 'Choisir un dossier';

  @override
  String get noFileSelectedLabel => 'Aucun fichier sélectionné';

  @override
  String get noFolderSelectedLabel => 'Aucun dossier sélectionné';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'Conteneur fractionné avec succès';

  @override
  String get joinContainerSuccessMessage => 'Fichiers joints avec succès';

  @override
  String get cryptoDirectionEncrypt => 'Chiffrer';

  @override
  String get cryptoDirectionDecrypt => 'Déchiffrer';

  @override
  String get singleFileCryptoInputFileLabel => 'Fichiers d\'entrée';

  @override
  String get singleFileCryptoCipherLabel => 'Chiffrement';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Supprimer les fichiers originaux après le chiffrement';

  @override
  String get agePassphraseOnly =>
      'Les fichiers age sont protégés uniquement par une phrase secrète. Les fichiers-clés ne sont pas utilisables.';

  @override
  String get ageNotPassphraseError =>
      'Ce fichier age est chiffré pour une clé publique et non avec une phrase secrète : il ne peut pas être ouvert ici.';

  @override
  String get ageWorkFactorError =>
      'Le facteur de travail du mot de passe de ce fichier age dépasse ce que cette application prend en charge.';

  @override
  String get qrBackupButton => 'Sauvegarde papier (QR / PDF)';

  @override
  String get qrBackupTitle => 'Sauvegarde papier';

  @override
  String get qrBackupHint =>
      'Ce code contient le fichier chiffré, pas la phrase secrète. Enregistrez-le ou imprimez-le, et conservez la phrase secrète ailleurs.';

  @override
  String get qrBackupFailedError =>
      'Impossible de créer le code QR. Un code contient au plus environ 1,9 Kio : le fichier est peut-être trop volumineux.';

  @override
  String get qrNotAgeError => 'Ce code QR ne contient pas de fichier age.';

  @override
  String get cryptoAddTextButton => 'Ajouter du texte';

  @override
  String get cryptoPasteTextButton => 'Coller du texte';

  @override
  String get cryptoTextFieldLabel => 'Texte à chiffrer';

  @override
  String get cryptoPasteFieldLabel => 'Texte chiffré';

  @override
  String get cryptoTextNameLabel => 'Nom';

  @override
  String get cryptoRemoveTextTooltip => 'Retirer le texte';

  @override
  String get cryptoTextMemoryNote =>
      'Conservé en mémoire. Seul le résultat chiffré est enregistré.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments sélectionnés',
      one: '1 élément sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Chiffrer le texte';

  @override
  String get cryptoDecryptTextButton => 'Déchiffrer le texte';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chiffrer $count éléments',
      one: 'Chiffrer 1 élément',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Déchiffrer $count éléments',
      one: 'Déchiffrer 1 élément',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Afficher à l’écran sans enregistrer';

  @override
  String get cryptoDecryptAndShowButton => 'Déchiffrer et afficher';

  @override
  String get cryptoEmptyTextError => 'Saisissez ou collez d’abord du texte.';

  @override
  String get cryptoNotArmoredError =>
      'Ce n’est pas un bloc de texte age complet. Incluez les lignes BEGIN et END.';

  @override
  String get cryptoViewTooLargeError =>
      'Trop volumineux pour être affiché. Désactivez « Afficher à l’écran » pour l’enregistrer en fichier.';

  @override
  String get cryptoCopiedMessage => 'Copié';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size octets sur $max : tient sur une sauvegarde papier';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size octets sur $max : trop long pour une sauvegarde papier';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'S’ouvre uniquement dans VaultExplorer. Les fichiers clés sont possibles.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'Format AES Crypt (.aes). D’autres applications AES Crypt peuvent l’ouvrir si vous n’utilisez pas de fichiers clés.';

  @override
  String get cryptoCipherNoteAge =>
      'Format standard age : s’ouvre aussi avec age, rage et d’autres outils age. Imprimable en sauvegarde papier.';

  @override
  String get paperBackupTitleLabel => 'Titre';

  @override
  String get paperBackupNotesLabel => 'Notes';

  @override
  String get paperBackupClearTextWarning =>
      'Le titre et les notes sont imprimés en clair. N’y écrivez ni le secret ni la phrase secrète.';

  @override
  String get paperBackupDefaultTitle => 'Sauvegarde de texte chiffré';

  @override
  String get paperBackupCopyText => 'Copier le texte';

  @override
  String get paperBackupSaveImage => 'Enregistrer en PNG';

  @override
  String get paperBackupSavePdf => 'Enregistrer en PDF';

  @override
  String get paperBackupPdfSaved => 'PDF enregistré';

  @override
  String get paperBackupInstructions =>
      'Pour récupérer : scannez le code avec VaultExplorer (Déchiffrer, puis Scanner le code QR), ou recopiez le bloc ci-dessous dans un fichier texte exactement tel qu’imprimé. Ouvrez-le avec votre phrase secrète dans VaultExplorer, ou avec l’outil age : age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chiffrer $count fichiers',
      one: 'Chiffrer le fichier',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Déchiffrer $count fichiers',
      one: 'Déchiffrer le fichier',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terminé — $count fichiers traités',
      one: 'Terminé',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$succeeded fichiers traités sur $total — $failed échoués';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Ajouter des fichiers';

  @override
  String get singleFileCryptoClearFilesButton => 'Effacer';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers sélectionnés',
      one: '1 fichier sélectionné',
      zero: 'Aucun fichier sélectionné',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'Fichier $current sur $total';
  }

  @override
  String get repairTargetStepTitle => 'Choisir une cible';

  @override
  String get repairTargetUnmountedFileOption => 'Fichier non monté';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Restaurer un en-tête de sauvegarde sur un conteneur que vous n\'avez pas ouvert';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Exécuter une vérification du système de fichiers sur un coffre déjà ouvert';

  @override
  String get repairNoMountedVolumes => 'Aucun coffre n\'est actuellement monté';

  @override
  String get repairScanButton => 'Lancer l\'analyse de diagnostic';

  @override
  String get repairDiagnosisHealthy => 'Aucun problème détecté';

  @override
  String get repairDiagnosisHeaderCorrupted => 'En-tête corrompu';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'Système de fichiers instable / démontage incorrect';

  @override
  String get repairRestoreBackupHeaderButton =>
      'Restaurer l\'en-tête de sauvegarde';

  @override
  String get repairRunFilesystemCheckButton =>
      'Exécuter la vérification et la réparation du système de fichiers';

  @override
  String get repairActionSucceededMessage => 'Réparation terminée avec succès';

  @override
  String get repairActionFailedMessage => 'L\'action de réparation a échoué';

  @override
  String get storageAnalyzerTargetLabel => 'Volume';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Rien à analyser';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Ouvrez d\'abord Stockage local ou montez un coffre.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$used sur $total utilisés';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'Par type de fichier';

  @override
  String get storageAnalyzerScanningMessage => 'Analyse du volume…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'Analyse arrêtée après $count fichiers — les résultats peuvent être incomplets.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'Aucun fichier trouvé';

  @override
  String get storageCategoryImages => 'Images';

  @override
  String get storageCategoryVideos => 'Vidéos';

  @override
  String get storageCategoryAudio => 'Audio';

  @override
  String get storageCategoryArchives => 'Archives';

  @override
  String get storageAnalyzerTabMap => 'Carte';

  @override
  String get storageAnalyzerTabFolders => 'Dossiers';

  @override
  String get storageAnalyzerTabTypes => 'Types';

  @override
  String get storageAnalyzerTabCleanup => 'Nettoyage';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free libre';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Contenu du coffre-fort : $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files fichiers · $size jusqu\'à présent';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Certains dossiers n\'ont pas pu être lus entièrement ; les totaux peuvent donc être trop bas.';

  @override
  String get storageAnalyzerStaleNotice =>
      'Ce volume a été modifié depuis sa dernière analyse.';

  @override
  String get storageAnalyzerUpOneLevel => 'Dossier parent';

  @override
  String get storageAnalyzerEmptyFolder => 'Ce dossier est vide.';

  @override
  String get storageAnalyzerMapHint =>
      'Appuyez sur un dossier pour l\'ouvrir. Maintenez enfoncé pour sélectionner.';

  @override
  String get storageAnalyzerSortFiles => 'Nombre de fichiers';

  @override
  String get storageAnalyzerAllTypes => 'Tous les types';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'Fichiers les plus volumineux · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Suggestions';

  @override
  String get storageAnalyzerCleanupLarge => 'Fichiers volumineux';

  @override
  String get storageAnalyzerCleanupStale => 'Non modifié depuis plus d\'un an';

  @override
  String get storageAnalyzerCleanupTemp => 'Fichiers temporaires et superflus';

  @override
  String get storageAnalyzerCleanupEmpty => 'Dossiers vides';

  @override
  String get storageAnalyzerCleanupReview => 'Examiner';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Rien d\'évident à nettoyer. Ce volume semble bien ordonné.';

  @override
  String get storageAnalyzerBiggestFiles => 'Fichiers les plus volumineux';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Parcourir les fichiers les plus volumineux de ce volume';

  @override
  String get storageAnalyzerAllSuggestions => 'Toutes les suggestions';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count sélectionné(s) · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Supprime définitivement les éléments sélectionnés et libère $size. Irréversible.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Supprime définitivement les éléments sélectionnés ($files fichiers, contenu des dossiers inclus) et libère $size. Irréversible.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return '$size libérés';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return '$deleted supprimés, mais $failed n\'ont pas pu être supprimés. $size libérés.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'Rien n\'a été supprimé.';

  @override
  String get storageAnalyzerDeleteError =>
      'Impossible de supprimer les éléments sélectionnés.';

  @override
  String get storageAnalyzerRescanFolder => 'Réanalyser ce dossier';

  @override
  String get storageAnalyzerSelectAction => 'Sélectionner';

  @override
  String get storageAnalyzerSelectAllHere =>
      'Tout sélectionner dans ce dossier';

  @override
  String get storageAnalyzerOpenFolder => 'Ouvrir le dossier';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Générateur de fichiers-clés et de phrases de passe';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Générer des phrases de passe Diceware, des mots de passe personnalisés et des fichiers-clés à haute entropie';

  @override
  String get tabPassphrase => 'Phrase de passe';

  @override
  String get tabKeyfile => 'Fichier-clé';

  @override
  String get modeDiceware => 'Phrase de passe Diceware';

  @override
  String get modeCustomPassword => 'Mot de passe personnalisé';

  @override
  String get keyfileTypeBinary => 'Fichier-clé binaire (.key)';

  @override
  String get keyfileTypeImage => 'Fichier-clé image de bruit (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Phrase de passe copiée dans le presse-papiers sensible';

  @override
  String get copyFingerprintSuccess =>
      'Empreinte SHA-256 copiée dans le presse-papiers';

  @override
  String get saveKeyfileToVault => 'Enregistrer dans un coffre monté';

  @override
  String get exportKeyfileToStorage =>
      'Exporter vers le stockage de l\'appareil';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'Aucun coffre ouvert disponible. Veuillez d\'abord monter un coffre.';

  @override
  String get keyfileSelectDestinationVaultTitle =>
      'Sélectionner le coffre de destination';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'ID du volume : $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'Fichier-clé exporté vers $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'Fichier-clé enregistré dans $vaultName : $path';
  }

  @override
  String get keyfileWriteFailedMessage =>
      'Échec de l\'écriture du fichier-clé dans le coffre';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Erreur lors de l\'enregistrement dans le coffre : $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Secret généré';

  @override
  String get copyToClipboardTooltip => 'Copier dans le presse-papiers';

  @override
  String get generateNewTooltip => 'Générer un nouveau';

  @override
  String get passphraseStrengthWeak => 'Faible';

  @override
  String get passphraseStrengthGood => 'Bon';

  @override
  String get passphraseStrengthStrong => 'Fort';

  @override
  String get passphraseStrengthUnbreakable => 'Incassable';

  @override
  String get passphraseCrackTimeInstant => '< 1 seconde';

  @override
  String get passphraseCrackTimeShort => 'Quelques jours / mois';

  @override
  String get passphraseCrackTimeCenturies => 'Plusieurs siècles';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Des millions d\'années';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Robustesse : $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '$bits bits d\'entropie';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Temps de cassage estimé : $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'Options Diceware EFF';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Nombre de mots : $count mots';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits bits';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count mots';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Séparateur de mots';

  @override
  String get dicewareSeparatorHyphen => 'Trait d\'union ( - )';

  @override
  String get dicewareSeparatorSpace => 'Espace (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Tiret bas ( _ )';

  @override
  String get dicewareSeparatorDot => 'Point ( . )';

  @override
  String get dicewareSeparatorSlash => 'Barre oblique ( / )';

  @override
  String get dicewareWordCasingLabel => 'Casse des mots';

  @override
  String get dicewareCasingLowercase => 'minuscules';

  @override
  String get dicewareCasingTitleCase => 'Casse de titre';

  @override
  String get dicewareCasingUppercase => 'MAJUSCULES';

  @override
  String get dicewareAppendDigitLabel => 'Ajouter un chiffre aléatoire (0-9)';

  @override
  String get dicewareAppendSymbolLabel =>
      'Ajouter un symbole aléatoire (!@#\$%)';

  @override
  String get customPasswordOptionsTitle =>
      'Options du mot de passe personnalisé';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Longueur : $length caractères';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length caractères';
  }

  @override
  String get customPasswordUppercaseLabel => 'Lettres majuscules (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Lettres minuscules (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Chiffres (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Symboles (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Exclure les caractères ambigus (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Taille du fichier-clé binaire';

  @override
  String get keyfileImageResolutionTitle => 'Résolution de l\'image de bruit';

  @override
  String get keyfilePresetBytes64 => '64 octets (standard VeraCrypt)';

  @override
  String get keyfilePresetBytes256 => '256 octets';

  @override
  String get keyfilePresetBytes2048 => '2 Ko';

  @override
  String get keyfilePresetBytes64kb => '64 Ko';

  @override
  String get keyfilePresetBytes1mb => '1 Mo (limite maximale)';

  @override
  String get keyfilePresetRes64 => '64 x 64 pixels (~16 Ko)';

  @override
  String get keyfilePresetRes256 => '256 x 256 pixels (~256 Ko)';

  @override
  String get keyfilePresetRes512 => '512 x 512 pixels (~1 Mo)';

  @override
  String get keyfileGenerateNewTooltip => 'Générer un nouveau fichier-clé';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Taille : $size';
  }

  @override
  String get keyfileFingerprintLabel => 'Empreinte SHA-256';

  @override
  String get keyfileCopyFingerprintTooltip => 'Copier l\'empreinte';

  @override
  String get duplicateFinderNoVaultsTitle => 'Aucun coffre monté';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Montez au moins un coffre pour rechercher les doublons.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return 'Supprimer définitivement $count fichier(s) en double ($size) de vos coffres ? Irréversible.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton =>
      'Supprimer définitivement';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return '$count fichier(s) en double supprimé(s) avec succès.';
  }

  @override
  String get duplicateFinderIntroTitle =>
      'Détecteur en 3 étapes par correspondance d\'octets';

  @override
  String get duplicateFinderStagesDescription =>
      '• Étape 1 : regroupement par taille (parcours instantané des métadonnées)\n• Étape 2 : vérification partielle de l\'en-tête (en-tête SHA-256 de 16 Ko)\n• Étape 3 : vérification complète du hachage (correspondance exacte des octets SHA-256)';

  @override
  String get duplicateFinderScanningVaultFallback => 'Analyse du coffre...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Traitement : $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'Fichiers analysés : $scanned | Doublons trouvés : $groups groupes ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '$count groupes de doublons trouvés';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies copies trouvées • Économisez $saved d\'espace de stockage';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '$count coffres sélectionnés';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Groupe $groupIndex : $size ($count copies trouvées)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Espace récupérable : $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'Aperçu du fichier';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'Impossible d\'ouvrir l\'aperçu du fichier pour $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Erreur d\'aperçu du fichier : $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '$count fichiers sélectionnés';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$size à libérer';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Supprimer la sélection ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Dossier racine';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Sélectionner des fichiers ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'Le dossier est vide';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'Sélectionner $count fichier(s)';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Sélectionner un dossier ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'Aucun sous-dossier ici';

  @override
  String get vaultFolderPickerConfirmRootButton =>
      'Sélectionner le dossier racine';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'Sélectionner \"$folderName\"';
  }

  @override
  String get singleFileCryptoSelectInputTitle =>
      'Sélectionner les fichiers d\'entrée';

  @override
  String get singleFileCryptoFromDeviceTitle =>
      'Depuis le stockage de l\'appareil';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Choisir des fichiers sur l\'appareil via le sélecteur système';

  @override
  String get singleFileCryptoFromVaultTitle => 'Depuis un coffre monté';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Choisir des fichiers dans un conteneur chiffré ouvert';

  @override
  String get singleFileCryptoSelectDestinationTitle =>
      'Sélectionner le dossier de destination';

  @override
  String get singleFileCryptoDeviceFolderTitle =>
      'Dossier de stockage de l\'appareil';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Enregistrer la sortie dans un dossier du stockage de l\'appareil';

  @override
  String get singleFileCryptoVaultFolderTitle => 'Dossier de coffre monté';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Enregistrer la sortie dans un conteneur chiffré ouvert';

  @override
  String get toolsSectionBackupSync => 'Sauvegarde et synchronisation';

  @override
  String get toolVaultSyncTitle => 'Synchronisation de coffres';

  @override
  String get toolVaultSyncSubtitle =>
      'Comparer deux coffres et copier ce qui manque ou est plus récent';

  @override
  String get vaultSyncTapToSelect =>
      'Appuyez pour sélectionner un coffre et un dossier';

  @override
  String get vaultSyncSwapTooltip => 'Intervertir les deux stockages';

  @override
  String get vaultSyncIntroTitle => 'Comparer deux coffres';

  @override
  String get vaultSyncCompareButton => 'Comparer';

  @override
  String get vaultSyncComparingLabel => 'Comparaison des coffres…';

  @override
  String get vaultSyncScanFailedTitle => 'Impossible de lire un dossier';

  @override
  String get vaultSyncScanFailedMessage =>
      'Un dossier du coffre n\'a pas pu être lu, la comparaison s\'est donc arrêtée. Rien n\'a été modifié. Verrouillez puis déverrouillez le coffre, puis comparez à nouveau.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Dossiers analysés : $dirs | Différences trouvées : $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Déjà synchronisé';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'Les $count fichiers correspondants sont identiques des deux côtés.';
  }

  @override
  String get vaultSyncRecompareButton => 'Comparer à nouveau';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '$count différences trouvées';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count fichiers déjà identiques des deux côtés';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count nécessitent une vérification';
  }

  @override
  String get vaultSyncDirectionLabel => 'Sens de synchronisation';

  @override
  String get vaultSyncDirectionTwoWay => 'Bidirectionnel';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Copie les fichiers manquants et les versions les plus récentes de l\'autre côté.';

  @override
  String get vaultSyncStatusConflict => 'Vérification nécessaire';

  @override
  String get vaultSyncStatusTypeMismatch => 'Type incompatible';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'Un fichier d\'un côté, un dossier de l\'autre — à résoudre dans l\'explorateur de fichiers';

  @override
  String get vaultSyncChangeActionTooltip =>
      'Changer l\'action de synchronisation';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count modifications en file d\'attente';
  }

  @override
  String get vaultSyncSyncNowButton => 'Synchroniser maintenant';

  @override
  String get vaultSyncConfirmTitle => 'Démarrer la synchronisation ?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Copie $count éléments ($bytes) entre les deux côtés. Les fichiers du même nom sont écrasés.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'Sélectionner le coffre et le dossier ($side)';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'Les dossiers ne peuvent pas être identiques ni imbriqués.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'Les fichiers copiés d\'un coffre vers $targets sont stockés sans chiffrement.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Coffre chiffré';

  @override
  String get vaultSyncTargetKindDevice =>
      'Stockage de l\'appareil · non chiffré';

  @override
  String get vaultSyncTargetKindProvider =>
      'Fournisseur de documents · non chiffré';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Activer l\'accès au stockage local';

  @override
  String get vaultSyncNoStoragesTitle =>
      'Aucun stockage à synchroniser pour l\'instant';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Ajoutez un dossier ou un fournisseur avec +, ou montez un coffre.';

  @override
  String get vaultSyncReadOnlyBadge => 'Lecture seule';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Coffre en lecture seule — impossible d\'y copier des fichiers';

  @override
  String get vaultSyncSyncingButton => 'Synchronisation…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Espace insuffisant';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'Espace insuffisant sur $side : il faut $required, $free disponibles.';
  }

  @override
  String get removeMasterPasswordTitle => 'Retirer le mot de passe principal';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Saisissez votre mot de passe principal actuel pour confirmer le retrait :';

  @override
  String get incorrectPassword => 'Mot de passe incorrect';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Mémoriser la disposition et le tri par dossier';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Mémoriser la disposition (liste, grille, mosaïque) et le tri pour chaque dossier';

  @override
  String get defaultFolderLayoutLabel => 'Disposition par défaut des dossiers';

  @override
  String get fileInfoAction => 'Infos';

  @override
  String get goToLocationAction => 'Aller à l\'emplacement';

  @override
  String get copyPathAction => 'Copier le chemin';

  @override
  String get automationTileTitle => 'Automatisation';

  @override
  String get automationTileSubtitle =>
      'Autoriser l\'automatisation à déverrouiller, verrouiller, importer ou exporter ce coffre';

  @override
  String get automationScreenTitle => 'Automatisation (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'L\'automatisation n\'est pas encore disponible pour les coffres connectés en USB.';

  @override
  String get automationThisVaultSectionHeader => 'Ce coffre';

  @override
  String get automationAccessLabel => 'Accès à l\'automatisation';

  @override
  String get automationPasswordSectionHeader =>
      'Mot de passe d\'automatisation';

  @override
  String get automationPasswordStoredHint =>
      'Un mot de passe est enregistré pour UNLOCK_VAULT sans surveillance. Enregistrez-en un nouveau pour le remplacer, ou laissez vide pour l\'effacer. L\'automatisation peut aussi envoyer un mot de passe dans le broadcast.';

  @override
  String get automationPasswordNotStoredHint =>
      'Facultatif. Sans mot de passe, l\'automatisation doit en envoyer un avec chaque broadcast UNLOCK_VAULT.';

  @override
  String get automationNewPasswordFieldLabel => 'Nouveau mot de passe';

  @override
  String get automationPasswordFieldLabel => 'Mot de passe';

  @override
  String get automationClearPasswordButton =>
      'Effacer le mot de passe enregistré';

  @override
  String get automationSavePasswordButton => 'Enregistrer le mot de passe';

  @override
  String get automationTokenSectionHeader => 'Jeton API';

  @override
  String get automationTokenDescription =>
      'Partagé par tous les coffres avec accès à l\'automatisation. Renvoyé à chaque broadcast ; un jeton incorrect ou manquant est ignoré silencieusement.';

  @override
  String get automationRegenerateTokenButton => 'Régénérer le jeton';

  @override
  String get automationRegenerateTokenDialogTitle => 'Régénérer le jeton ?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'Les profils Tasker et macros MacroDroid utilisant le jeton actuel cesseront de fonctionner silencieusement tant que vous ne les aurez pas mis à jour.';

  @override
  String get automationRegenerateConfirmLabel => 'Régénérer';

  @override
  String get automationTokenRegeneratedMessage => 'Jeton régénéré.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'Impossible de régénérer le jeton.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'Impossible de mettre à jour les paramètres d\'automatisation.';

  @override
  String get automationSavePasswordFailedMessage =>
      'Impossible d\'enregistrer le mot de passe d\'automatisation.';

  @override
  String get automationPasswordClearedMessage =>
      'Mot de passe d\'automatisation effacé.';

  @override
  String get automationPasswordSavedMessage =>
      'Mot de passe d\'automatisation enregistré.';

  @override
  String get automationConfigSectionHeader => 'Chaînes de configuration';

  @override
  String get automationConfigIntro =>
      'Touchez une valeur pour la copier. Dans Tasker, utilisez « Send Intent » ; dans MacroDroid, « Intent » avec Intent Type sur Broadcast. Activity ou Service échouent avec « unable to find explicit activity class ».';

  @override
  String get automationConfigPackageLabel => 'Nom du package';

  @override
  String get automationConfigClassLabel => 'Classe du récepteur';

  @override
  String get automationConfigVaultUriLabel => 'URI de ce coffre';

  @override
  String get automationConfigActionsSectionHeader => 'Actions de diffusion';

  @override
  String get automationActionUnlockLabel => 'Déverrouiller le coffre';

  @override
  String get automationActionLockLabel => 'Verrouiller le coffre';

  @override
  String get automationActionImportLabel => 'Importer un fichier';

  @override
  String get automationActionExportLabel => 'Exporter un fichier';

  @override
  String get automationActionWipeLabel => 'Effacer un fichier';

  @override
  String get automationActionEmergencyLockLabel =>
      'Verrouillage d\'urgence (Niveau 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Purge d\'urgence';

  @override
  String get automationTierOffLabel => 'Désactivée';

  @override
  String get automationTierOffSubtitle =>
      'L\'automatisation ne peut pas accéder à ce coffre';

  @override
  String get automationTierLifecycleLabel =>
      'Déverrouillage / verrouillage uniquement';

  @override
  String get automationTierLifecycleSubtitle =>
      'L\'automatisation peut déverrouiller et verrouiller ce coffre, rien d\'autre';

  @override
  String get automationTierFullLabel =>
      'Déverrouillage / verrouillage + import-export de fichiers + synchronisation';

  @override
  String get automationTierFullSubtitle =>
      'L\'automatisation peut aussi synchroniser des dossiers et importer ou exporter des fichiers pendant que ce coffre est déverrouillé';

  @override
  String get automationTutorialLinkLabel =>
      'Lire le tutoriel complet étape par étape';

  @override
  String get showHiddenFilesLabel => 'Afficher les fichiers cachés';

  @override
  String get showHiddenFilesDesc =>
      'Afficher les fichiers en point et les dossiers système';

  @override
  String get dontAskAgain => 'Ne plus demander';

  @override
  String get deleteAfterImportLabel =>
      'Supprimer les fichiers après importation';

  @override
  String get deleteAfterImportModeAsk => 'Demander à chaque fois';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Demander s\'il faut supprimer les fichiers originaux après l\'importation';

  @override
  String get deleteAfterImportModeKeep =>
      'Conserver les originaux (ne pas supprimer)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Ne jamais supprimer les fichiers originaux et ne pas demander';

  @override
  String get deleteAfterImportModeDelete =>
      'Supprimer les originaux automatiquement';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Supprimer automatiquement les fichiers originaux de l\'appareil après l\'importation';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Supprimer les fichiers après importation pour ce coffre';

  @override
  String get deleteAfterImportInheritGlobal => 'Utiliser le réglage global';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Réglage global utilisé : $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Demander à chaque fois';

  @override
  String get deleteAfterImportVaultKeep =>
      'Toujours conserver les fichiers source';

  @override
  String get deleteAfterImportVaultDelete =>
      'Toujours supprimer les fichiers source';

  @override
  String get wizardBackButton => 'Retour';

  @override
  String get wizardNextButton => 'Suivant';

  @override
  String get wizardStepBasicInfoTitle => 'Infos de base';

  @override
  String get wizardStepReviewTitle => 'Vérification';

  @override
  String get wizardCreateTypePrompt => 'Que souhaitez-vous créer ?';

  @override
  String get wizardChooseFormatPrompt => 'Choisissez un format de conteneur';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Détails du chiffrement';

  @override
  String get wizardSummaryTitle => 'Résumé';

  @override
  String get wizardSummaryPasswordLabel => 'Mot de passe';

  @override
  String get wizardPasswordSetValue => 'Défini';

  @override
  String get wizardPasswordNotSetValue =>
      'Non défini (utilisation de fichiers-clés)';

  @override
  String get wizardSummaryKeyfilesLabel => 'Fichiers-clés';

  @override
  String get wizardSummaryPimDefaultValue => 'Par défaut';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'Clé USB';

  @override
  String get sectionKeyStorageIntegration =>
      'Stockage des clés et accès système';

  @override
  String get advancedOptionsTitle => 'Options avancées';

  @override
  String get audioTrackTitle => 'Piste audio';

  @override
  String get noAudioTracksAvailable => 'Aucune piste audio disponible';

  @override
  String trackNumberLabel(int number) {
    return 'Piste $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Sous-titre $number';
  }

  @override
  String get offLabel => 'Désactivé';

  @override
  String get externalSubtitlesLabel => 'Sous-titres externes (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'P';

  @override
  String get subtitleSizeMedium => 'M';

  @override
  String get subtitleSizeLarge => 'G';

  @override
  String get subtitleSizeExtraLarge => 'TG';

  @override
  String get subtitlePositionLabel => 'Position';

  @override
  String get subtitlePositionBottom => 'Bas';

  @override
  String get subtitlePositionLower => 'Tiers inférieur';

  @override
  String get subtitlePositionCenter => 'Centre';

  @override
  String get subtitlePositionTop => 'Haut';

  @override
  String get editImageAction => 'Modifier l\'image';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'Ce format d\'image n\'est pas pris en charge pour la modification.';

  @override
  String get cropToolLabel => 'Recadrer';

  @override
  String get drawToolLabel => 'Dessiner';

  @override
  String get textToolLabel => 'Texte';

  @override
  String get redactToolLabel => 'Caviarder';

  @override
  String get rotateRightTooltip => 'Pivoter à droite';

  @override
  String get cropAspectFreeLabel => 'Libre';

  @override
  String get cropAspectSquareLabel => 'Carré';

  @override
  String get cropAspectOriginalLabel => 'Original';

  @override
  String get resetImageTooltip => 'Réinitialiser à l\'original';

  @override
  String get resetImageConfirmTitle => 'Réinitialiser l\'image ?';

  @override
  String get resetImageConfirmMessage =>
      'Annule tous les changements de recadrage et de dessin de cette session.';

  @override
  String get addTextAnnotationTitle => 'Ajouter du texte';

  @override
  String get addTextAnnotationHint => 'Tapez quelque chose…';

  @override
  String get saveImageSheetTitle => 'Enregistrer les modifications';

  @override
  String get saveAsNewFileOption => 'Enregistrer sous un nouveau fichier';

  @override
  String get overwriteOriginalOption => 'Écraser l\'original';

  @override
  String get newFileNameLabel => 'Nom du fichier';

  @override
  String get imageEditorPngNoteMessage =>
      'Les images modifiées sont enregistrées au format PNG.';

  @override
  String get imageSavedMessage => 'Image enregistrée';

  @override
  String imageSaveFailedMessage(String error) {
    return 'Impossible d\'enregistrer l\'image : $error';
  }

  @override
  String get advancedRenameButton => 'Avancé';

  @override
  String get advancedRenameBatchTitle => 'Renommage par lot';

  @override
  String get advancedRenameRulesTab => 'Règles';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Aperçu ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Rechercher et remplacer';

  @override
  String get advancedRenameFindTextLabel => 'Rechercher du texte';

  @override
  String get advancedRenameFindTextHint =>
      'Saisissez un texte ou un motif à faire correspondre...';

  @override
  String get advancedRenameReplaceWithLabel => 'Remplacer par';

  @override
  String get advancedRenameReplaceWithHint => 'Nouveau texte ou variables...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Insérer un jeton de variable dynamique';

  @override
  String get advancedRenameDateTimeTokens => 'JETONS DE DATE ET HEURE';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Date standard ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Année sur 4 chiffres ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Mois ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'Jour du mois ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Heure ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'IDENTIFIANTS DYNAMIQUES';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'UUID v4 unique ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Alphanumérique aléatoire (8 caractères)';

  @override
  String get advancedRenameRandomDigits => 'Chiffres aléatoires (6 chiffres)';

  @override
  String get advancedRenameEmbeddedCounter => 'COMPTEUR INTÉGRÉ';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Compteur avec zéros ($token)';
  }

  @override
  String get advancedRenameRegex => 'Regex';

  @override
  String get advancedRenameMatchCase => 'Respecter la casse';

  @override
  String get advancedRenameAllOccurrences => 'Toutes les occurrences';

  @override
  String get advancedRenameScopeFormatting => 'Portée et mise en forme';

  @override
  String get advancedRenameApplyChangesTo => 'Appliquer les modifications à';

  @override
  String get advancedRenameFilename => 'Nom du fichier';

  @override
  String get advancedRenameExtension => 'Extension';

  @override
  String get advancedRenameBoth => 'Les deux';

  @override
  String get advancedRenameCaseTransformation => 'Transformation de la casse';

  @override
  String get advancedRenameNoChange => 'Aucun changement';

  @override
  String get advancedRenameTitleCase => 'Casse de titre';

  @override
  String get advancedRenameCapitalize => 'Mettre en majuscule';

  @override
  String get advancedRenameSequentialCounter => 'Compteur séquentiel';

  @override
  String get advancedRenameCounterDescription =>
      'Ajouter des numéros ordonnés en préfixe ou suffixe';

  @override
  String get advancedRenameSuffix => 'Suffixe (fin)';

  @override
  String get advancedRenamePrefix => 'Préfixe (début)';

  @override
  String get advancedRenameStartAt => 'Commencer à';

  @override
  String get advancedRenameDigits => 'Chiffres';

  @override
  String get advancedRenameDigitsHint => 'ex. 2 (01)';

  @override
  String get advancedRenameSeparator => 'Séparateur';

  @override
  String get advancedRenameSeparatorHint => '_ ou -';

  @override
  String get advancedRenameLivePreview => 'Aperçu en direct';

  @override
  String get advancedRenameDeselect => 'Désélectionner';

  @override
  String get advancedRenameSelectAll => 'Tout sélectionner';

  @override
  String get advancedRenameNoFilesSelected => 'Aucun fichier sélectionné';

  @override
  String get advancedRenameNameConflictDetected => 'Conflit de nom détecté';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'Vérifiez l\'onglet Aperçu pour corriger';

  @override
  String get advancedRenameReadyToRename => 'Prêt à renommer';

  @override
  String get advancedRenameErrorsDetected => 'Erreurs détectées';

  @override
  String advancedRenameApply(int count) {
    return 'Appliquer ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Conflit de nom au sein du lot.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'Entre en conflit avec un fichier non sélectionné.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid prêts à renommer (sur $total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid sur $total prêts';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return '$succeeded éléments renommés ($failed échoués).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return '$count éléments renommés avec succès.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'janvier|février|mars|avril|mai|juin|juillet|août|septembre|octobre|novembre|décembre';

  @override
  String get advancedRenameMonthsAbbr =>
      'janv|févr|mars|avr|mai|juin|juil|août|sept|oct|nov|déc';

  @override
  String get advancedRenameDaysFull =>
      'lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche';

  @override
  String get advancedRenameDaysAbbr => 'lun|mar|mer|jeu|ven|sam|dim';

  @override
  String get advancedRenameResolveConflicts =>
      'Résolvez les conflits de nom avant d\'appliquer';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed sur $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'Fichiers-clés et PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Enregistré avec le mot de passe d\'automatisation et utilisé de la même façon pour UNLOCK_VAULT, pour les coffres VeraCrypt/LUKS nécessitant un fichier-clé ou un PIM non standard.';

  @override
  String get automationSavePimButton => 'Enregistrer le PIM';

  @override
  String get automationCameraDescription =>
      'Permet à l\'automatisation de déclencher TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING pour ce coffre. Désactivé par défaut, même en accès complet : une photo n\'exige aucun indicateur à l\'écran, c\'est donc une autorisation distincte.';

  @override
  String get automationOverlayPermissionTitle =>
      'Afficher sur d\'autres applications';

  @override
  String get automationPimSavedMessage => 'PIM enregistré';

  @override
  String get automationActionImportFolderLabel => 'Importer un dossier';

  @override
  String get automationActionExportFolderLabel => 'Exporter un dossier';

  @override
  String get automationActionTakePhotoLabel => 'Prendre une photo';

  @override
  String get automationActionStartAudioRecordingLabel =>
      'Démarrer l\'enregistrement audio';

  @override
  String get automationActionStopAudioRecordingLabel =>
      'Arrêter l\'enregistrement audio';

  @override
  String get filePropertiesSectionHeader => 'PROPRIÉTÉS DU FICHIER';

  @override
  String get fullPathLabel => 'Chemin complet';

  @override
  String get modifiedLabel => 'Modifié';

  @override
  String get vaultLabel => 'Coffre';

  @override
  String get mediaDimensionsSectionHeader => 'MÉDIA ET DIMENSIONS';

  @override
  String get resolutionLabel => 'Résolution';

  @override
  String get aspectRatioLabel => 'Format d\'image';

  @override
  String get formatLabel => 'Format';

  @override
  String get exifCameraDataSectionHeader => 'DONNÉES EXIF ET APPAREIL PHOTO';

  @override
  String get cameraLabel => 'Appareil photo';

  @override
  String get lensLabel => 'Objectif';

  @override
  String get dateTakenLabel => 'Date de prise de vue';

  @override
  String get shutterSpeedLabel => 'Vitesse d\'obturation';

  @override
  String get apertureLabel => 'Ouverture';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Distance focale';

  @override
  String get flashLabel => 'Flash';

  @override
  String get softwareLabel => 'Logiciel';

  @override
  String get gpsLocationLabel => 'Position GPS';

  @override
  String get integrityChecksumSectionHeader => 'INTÉGRITÉ ET SOMME DE CONTRÔLE';

  @override
  String get computingHashMessage => 'Calcul du hachage…';

  @override
  String get copyDiagnosticsButton => 'Copier les diagnostics';

  @override
  String get hwAcceleratedBadge => 'ACCÉLÉRATION MATÉRIELLE';

  @override
  String get swDecoderBadge => 'DÉCODEUR LOGICIEL';

  @override
  String get videoDecoderHardwareSection => 'DÉCODEUR VIDÉO ET MATÉRIEL';

  @override
  String get decoderNameLabel => 'Nom du décodeur';

  @override
  String get accelerationLabel => 'Accélération';

  @override
  String get hardwareGpuDirect => 'Matériel (GPU direct)';

  @override
  String get softwareCpuFallback => 'Logiciel (repli CPU)';

  @override
  String get unknownValue => 'Inconnu';

  @override
  String get framerateLabel => 'Fréquence d\'images';

  @override
  String get variableOrUnknown => 'Variable / Inconnu';

  @override
  String get videoCodecLabel => 'Codec vidéo';

  @override
  String get autoDetected => 'Détecté automatiquement';

  @override
  String get colorFormatLabel => 'Format de couleur';

  @override
  String get initLatencyLabel => 'Latence d\'initialisation';

  @override
  String get audioEngineSection => 'MOTEUR AUDIO';

  @override
  String get audioDecoderLabel => 'Décodeur audio';

  @override
  String get audioCodecLabel => 'Codec audio';

  @override
  String get pipelineHealthSection => 'PIPELINE ET ÉTAT';

  @override
  String get playbackStateLabel => 'État de lecture';

  @override
  String get decryptedBufferLabel => 'Tampon déchiffré';

  @override
  String secondsCached(String seconds) {
    return '$seconds s mises en cache';
  }

  @override
  String get droppedFramesLabel => 'Images abandonnées';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Stockage source';

  @override
  String directJniStreamSource(int volId) {
    return 'Flux JNI C++ direct (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'Fichiers';

  @override
  String get filesPermissionMessage =>
      'Autorisez l\'accès pour parcourir les fichiers sur votre appareil.';

  @override
  String get filesEmptyMessage => 'Ce dossier est vide.';

  @override
  String get filesDeleteFailed => 'Impossible de supprimer';

  @override
  String get toolHeaderBackupTitle => 'Sauvegarde d\'en-tête';

  @override
  String get toolHeaderBackupSubtitle =>
      'Sauvegarder ou restaurer les en-têtes de conteneur et configurations de coffre';

  @override
  String get headerBackupModeExport => 'Enregistrer une sauvegarde';

  @override
  String get headerBackupModeRestore => 'Restaurer une sauvegarde';

  @override
  String get headerBackupPickExportTarget =>
      'Choisissez ce que vous souhaitez sauvegarder.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Choisissez la cible sur laquelle restaurer une sauvegarde.';

  @override
  String get headerBackupTargetContainerSubtitle => 'VeraCrypt, LUKS1 ou LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS ou Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'L\'en-tête d\'un conteneur contient ses clés. S\'il est perdu (secteurs défectueux, écriture échouée), les données sont irrécupérables même si elles sont intactes. Les coffres dossier le conservent dans un petit fichier de configuration à la racine. Conservez la sauvegarde séparément du conteneur.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'La restauration écrase l\'en-tête (ou le fichier de configuration) de la cible avec la sauvegarde. La sauvegarde est d\'abord vérifiée pour ce format, mais assurez-vous d\'avoir choisi la bonne cible.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'Ce conteneur n\'est pas sain ($diagnosis) ; la sauvegarde aura le même problème. Lancez d\'abord « Vérifier et réparer », ou sauvegardez quand même si c\'est votre seule chance.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Sauvegarder quand même';

  @override
  String get headerBackupExportHeader => 'Exporter l\'en-tête';

  @override
  String get headerBackupSavedBanner =>
      'Sauvegarde enregistrée. Conservez-la séparément du conteneur.';

  @override
  String get headerBackupSaveBackupFile =>
      'Enregistrer le fichier de sauvegarde';

  @override
  String get headerBackupPickBackupFile => 'Choisir le fichier de sauvegarde';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'Cette sauvegarde concerne un coffre dossier, mais la cible est un fichier conteneur.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'Cette sauvegarde concerne un fichier conteneur, mais la cible est un coffre dossier.';

  @override
  String get headerBackupRestoredSuccess => 'En-tête restauré.';

  @override
  String get headerBackupRestore => 'Restaurer';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'sauvegardé le $date';
  }

  @override
  String get headerBackupLogIdle =>
      'La sortie du journal de la console reste inactive...';

  @override
  String get compositeCreateScreenTitle => 'Créer un conteneur composite';

  @override
  String get compositeProcessingStatus => 'Traitement en cours…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'Fichiers porteurs ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Ajouter des fichiers porteurs';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Sélectionner des images, vidéos, fichiers audio ou documents';

  @override
  String get compositeBrowseButtonLabel => 'Parcourir';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • Allouable : $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Analyse en cours…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Capacité utile totale';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Répartie sur $count fichiers (alignée sur des secteurs de 512 o)';
  }

  @override
  String get compositePimFieldLabel =>
      'PIM (Multiplicateur personnel d\'itérations)';

  @override
  String get compositeRememberContainerTitle => 'Mémoriser ce conteneur';

  @override
  String get compositeRememberContainerSubtitle =>
      'Épinglez-le au tableau de bord pour ne pas avoir à resélectionner ces fichiers. Les fichiers liés sont enregistrés chiffrés sur cet appareil.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Chiffrement et système de fichiers';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Algorithme de chiffrement';

  @override
  String get compositeHashAlgorithmLabel => 'Algorithme de hachage (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Type de système de fichiers';

  @override
  String get compositeQuickFormatTitle => 'Formatage rapide';

  @override
  String get compositeQuickFormatSubtitle =>
      'Ignore l\'écrasement par des zéros de l\'espace porteur alloué';

  @override
  String get compositeCreateContainerButton => 'Créer le conteneur';

  @override
  String get compositeCreateSuccessMessage =>
      'Conteneur composite créé avec succès !';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Conteneur composite ($count fichiers)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'Vous avez déjà un conteneur composite ? Déverrouiller et monter';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Composite ($count porteurs)';
  }

  @override
  String get compositeBadgeSingleCarrier => 'Porteur composite (1 sélectionné)';

  @override
  String get compositeBadgeDefault => 'Conteneur composite';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Porteur composite détecté. Tous les fichiers porteurs sont nécessaires pour déverrouiller.';

  @override
  String get compositeCarriersMissingTitle => 'Porteurs composites manquants';

  @override
  String get compositeCarriersMissingExplanation =>
      'Un ou plusieurs fichiers porteurs ont été déplacés ou sont inaccessibles.';

  @override
  String get compositeRelocateCarriersButton =>
      'Relocaliser les fichiers porteurs';

  @override
  String get generateStrongPasswordTooltip => 'Générer un mot de passe fort';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 Kio (par défaut)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'Les paramètres du volume caché se définissent à l\'étape suivante.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'Un volume caché se trouve dans l\'espace libre du volume externe. Son mot de passe et ses fichiers-clés DOIVENT différer de ceux du volume externe.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Identifiants du volume caché';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Taille et format du volume caché';

  @override
  String get shareSheetIntegrationTitle => 'Intégration au menu Partager';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Permettre à d\'autres apps de partager des fichiers vers un coffre via le menu Partager d\'Android.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'Impossible de mettre à jour l\'intégration au menu Partager.';

  @override
  String get autoLockOnShareImportTitle =>
      'Verrouillage auto après import partagé';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Reverrouiller un coffre déverrouillé uniquement pour importer un fichier partagé';

  @override
  String get shareImportExpiredMessage =>
      'Rien à importer — la demande de partage a expiré.';

  @override
  String get sharedFileDefaultDisplayName => 'Fichier partagé';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importation de $count fichiers dans $destination',
      one: 'Importation de 1 fichier dans $destination',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers enregistrés dans $destination',
      one: '1 fichier enregistré dans $destination',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage =>
      'Impossible d\'enregistrer le fichier partagé.';

  @override
  String get saveToVaultTitle => 'Enregistrer dans le coffre';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'Aucun coffre pour le moment. Ajoutez-en d\'abord un depuis le tableau de bord.';

  @override
  String get vaultStatusUnlocked => 'Déverrouillé';

  @override
  String get vaultStatusLocked => 'Verrouillé';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Furtivité et capacité';

  @override
  String get compositeCarrierGrowthSliderTitle =>
      'Croissance des fichiers porteurs';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent % par fichier';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ultra-furtif (~5 %) : Les fichiers augmentent à peine. Totalement indiscernable des variations naturelles du capteur.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Recommandé (~10 %) : Équilibre entre furtivité et bonne capacité de coffre utilisable.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'Haute capacité (~20 %+) : Maximise l\'espace du coffre, mais les fichiers porteurs augmentent sensiblement.';

  @override
  String get emergencyPanicTitle => 'Panique d\'urgence & contrainte';

  @override
  String get emergencyPanicSubtitle =>
      'Déclencheurs de panique, tuile Réglages rapides, PanicKit et déverrouillage sous contrainte';

  @override
  String get sectionPanicTiers => 'Niveau de purge de panique';

  @override
  String get panicTierSessionLabel => 'Niveau 1 : Purge de session';

  @override
  String get panicTierSessionSubtitle =>
      'Démonter les coffres, effacer la mémoire, purger les mots de passe mémorisés';

  @override
  String get panicTierCredentialLabel => 'Niveau 2 : Purge des identifiants';

  @override
  String get panicTierCredentialSubtitle =>
      'Effacer la liste des coffres, réinitialiser le verrouillage principal et les paramètres, purger le Keystore';

  @override
  String get panicTierNuclearLabel => 'Niveau 3 : Nettoyage total (nucléaire)';

  @override
  String get panicTierNuclearSubtitle =>
      'Écraser par des zéros et détruire tout le stockage de l\'app, puis demander la désinstallation';

  @override
  String get panicQuickTileTitle => 'Tuile Réglages rapides';

  @override
  String get panicQuickTileSubtitle =>
      'Active la tuile des Réglages rapides pour déclencher immédiatement le niveau configuré';

  @override
  String get triggerPanicNowTitle => 'Déclencher la panique maintenant';

  @override
  String get triggerPanicNowSubtitle =>
      'Exécute immédiatement le niveau de purge configuré';

  @override
  String get triggerPanicConfirmTitle => 'Déclencher la panique d\'urgence ?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Exécute $tier immédiatement. Les conteneurs ouverts et les identifiants sont purgés selon ce niveau.';
  }

  @override
  String get triggerPanicButton => 'Déclencher la panique';

  @override
  String get sectionPanicBootTrigger => 'Effacer au redémarrage';

  @override
  String get panicBootTriggerLevelLabel => 'Niveau à exécuter au redémarrage';

  @override
  String get panicBootTriggerArmTitle => 'Armer pour le prochain démarrage';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Armé — $tier s\'exécute au prochain démarrage, puis se désarme';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Désactivé — le redémarrage de l\'appareil sera normal';

  @override
  String get panicBootTriggerConfirmTitle =>
      'Armer l\'effacement au redémarrage ?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'Au prochain démarrage — y compris un redémarrage normal ou une mise à jour automatique — $tier s\'exécute automatiquement avant que vous n\'ouvriez l\'app. Il se déclenche une fois, puis se désarme.';
  }

  @override
  String get panicBootTriggerArmButton => 'Armer';

  @override
  String get panicBootTriggerArmedSuccessMessage =>
      'Déclencheur de démarrage armé';

  @override
  String get panicBootTriggerDisarmedSuccessMessage =>
      'Déclencheur de démarrage désarmé';

  @override
  String get sectionPanicKit => 'Répondeur PanicKit';

  @override
  String get panicKitEnableSubtitle =>
      'Autoriser les apps de panique associées (p. ex. Ripple, Wasted) à déclencher la panique';

  @override
  String get panicKitEnforcePairingTitle => 'Imposer l\'association d\'app';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Vérifier l\'identité du paquet et l\'empreinte SHA-256 du certificat à chaque déclenchement';

  @override
  String get panicKitPairedAppLabel => 'Application déclencheuse associée';

  @override
  String get panicKitNoAppPaired => 'Aucune application associée';

  @override
  String get panicKitUnpairButton => 'Dissocier';

  @override
  String get panicKitUnpairSuccess => 'Déclencheur PanicKit dissocié';

  @override
  String get sectionDuressUnlock => 'Contrainte de verrouillage principal';

  @override
  String get duressPasswordTitle => 'Mot de passe de contrainte';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Actif — saisir ce mot de passe sur l\'écran de verrouillage déclenche l\'action de contrainte';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Définissez un mot de passe distinct pour déclencher les actions d\'urgence';

  @override
  String get removeDuressPasswordButton =>
      'Supprimer le mot de passe de contrainte';

  @override
  String get duressPasswordSetSuccess => 'Mot de passe de contrainte configuré';

  @override
  String get duressPasswordRemovedSuccess =>
      'Mot de passe de contrainte supprimé';

  @override
  String get duressPinConfiguredTitle => 'Code PIN de contrainte';

  @override
  String get duressPinConfiguredSubtitle =>
      'Actif — saisir ce code PIN sur le pavé numérique déclenche l\'action de contrainte';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Définissez un code PIN distinct sur le pavé pour déclencher les actions d\'urgence';

  @override
  String get removeDuressPinButton => 'Supprimer le code PIN de contrainte';

  @override
  String get duressPinSetSuccess => 'Code PIN de contrainte configuré';

  @override
  String get duressPinRemovedSuccess => 'Code PIN de contrainte supprimé';

  @override
  String get duressPatternTitle => 'Schéma de contrainte';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Actif — dessiner ce schéma déclenche l\'action de contrainte';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Dessinez un schéma distinct sur l\'écran de verrouillage pour déclencher les actions d\'urgence';

  @override
  String get removeDuressPatternButton => 'Supprimer le schéma de contrainte';

  @override
  String get duressPatternSetSuccess => 'Schéma de contrainte configuré';

  @override
  String get duressPatternRemovedSuccess => 'Schéma de contrainte supprimé';

  @override
  String get duressMatchesMasterPasswordError =>
      'Le mot de passe de contrainte ne peut pas correspondre au mot de passe maître';

  @override
  String get duressMatchesMasterPinError =>
      'Ne peut pas correspondre au code PIN maître';

  @override
  String get duressMatchesMasterPatternError =>
      'Ne peut pas correspondre au schéma maître';

  @override
  String get masterMatchesDuressPasswordError =>
      'Le mot de passe maître ne peut pas correspondre au mot de passe de contrainte';

  @override
  String get masterMatchesDuressPinError =>
      'Ne peut pas correspondre au code PIN de contrainte';

  @override
  String get masterMatchesDuressPatternError =>
      'Ne peut pas correspondre au schéma de contrainte';

  @override
  String get toolCompositeContainerTitle => 'Conteneur composite';

  @override
  String get toolCompositeContainerSubtitle =>
      'Intégrer et monter un coffre chiffré réparti sur plusieurs fichiers multimédias';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'La modification du mot de passe n\'est pas prise en charge pour les conteneurs composites';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'Aucun fichier porteur trouvé pour le conteneur composite';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Identifiants incorrects ou discordance dans l\'ensemble des fichiers porteurs';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Identifiants incorrects ou conteneur non valide';

  @override
  String get repairTargetFolderVaultOption => 'Coffre de dossiers';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS ou Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'Aucun problème détecté -- contenu de tous les fichiers vérifié.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'Aucun problème de structure. Lancez une analyse approfondie avec le mot de passe pour vérifier aussi le contenu des fichiers.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problèmes trouvés',
      one: '1 problème trouvé',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (structure uniquement -- lancez une analyse approfondie pour vérifier le contenu)';

  @override
  String get repairDeepScanWithPasswordButton =>
      'Analyse approfondie avec mot de passe';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Résumé de réparation : $fixed réparés, $recovered récupérés dans /LOST+FOUND, $removed nettoyés.';
  }

  @override
  String get repairAndRecoverVaultButton => 'Réparer et récupérer le coffre';

  @override
  String get repairScanAgainButton => 'Analyser à nouveau';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Purge d\'urgence terminée ($count verrouillés).';
  }

  @override
  String get usbPermissionRequiredError => 'Autorisation USB requise';

  @override
  String get logcatScrollToBottomTooltip => 'Faire défiler vers le bas';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'L\'espace allouable est trop petit (minimum 300 Ko requis)';

  @override
  String get compositeInitializingStatusMessage =>
      'Initialisation du volume composite VeraCrypt…';

  @override
  String get compositeCreationFailedError =>
      'Échec de la création du conteneur composite';

  @override
  String get compositeSelectCarriersFirstError =>
      'Veuillez d\'abord sélectionner des fichiers porteurs';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Mot de passe ou fichier clé requis';

  @override
  String get compositeMountingStatusMessage => 'Montage du volume composite…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Échec de l\'authentification ou discordance des fichiers porteurs';

  @override
  String get layoutModeColumnedList => 'Liste en colonnes';

  @override
  String get longFileNameDisplayLabel => 'Noms de fichiers longs';

  @override
  String get longFileNameEllipsizeStartLabel => 'Tronquer au début';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Tronque le début des noms longs ; la fin et l\'extension restent visibles.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'Tronquer au milieu';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Tronque le milieu des noms longs ; le début et l\'extension restent visibles.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Tronquer à la fin';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Tronque la fin des noms longs ; le début reste visible.';

  @override
  String get longFileNameMarqueeLabel => 'Défilement (Bannière)';

  @override
  String get longFileNameMarqueeDesc =>
      'Fait défiler le nom complet d\'avant en arrière.';

  @override
  String get showItemActionsMenuLabel =>
      'Afficher le menu à 3 points sur les éléments';

  @override
  String get showItemActionsMenuDesc =>
      'Afficher un menu à 3 points sur les fichiers et dossiers dans les vues liste, grille et mosaïque';

  @override
  String get gridAspectRatioLabel => 'Format d\'affichage de la grille';

  @override
  String get gridAspectSquareLabel => '1:1 (Carré)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (Paysage)';

  @override
  String get gridAspectPortraitLabel => '9:16 (Portrait)';

  @override
  String get autoHideAppBarLabel => 'Masquer la barre supérieure au défilement';

  @override
  String get autoHideAppBarDesc =>
      'Masquer la barre supérieure lors du défilement vers le bas';

  @override
  String get autoHideToolbarLabel =>
      'Masquer automatiquement la barre d\'outils au défilement';

  @override
  String get autoHideToolbarDesc =>
      'Masquer la barre d\'outils inférieure lors du défilement vers le bas';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'Masquer automatiquement le fil d\'Ariane au défilement';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Masquer la barre de chemin lors du défilement vers le bas';

  @override
  String get useFabForToolbarLabel => 'Bouton flottant pour la barre d’outils';

  @override
  String get useFabForToolbarDesc =>
      'Remplacer la barre inférieure par un bouton flottant';

  @override
  String get bottomSelectionBarLabel => 'Barre de sélection en bas';

  @override
  String get bottomSelectionBarDesc =>
      'Afficher la barre d’outils de sélection en bas plutôt qu’en haut';

  @override
  String get clipboardFabTapToPaste =>
      'Appuyer pour coller, maintenir pour les détails';

  @override
  String get storageLocationsTitle => 'Emplacements de stockage';

  @override
  String get addStorageLocationTitle => 'Ajouter un emplacement de stockage';

  @override
  String get renameStorageLocationTitle => 'Renommer l\'emplacement';

  @override
  String get removeStorageLocationTitle => 'Supprimer l\'emplacement';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'Retirer « $name » des emplacements de stockage ? Ses fichiers ne sont pas supprimés.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'Il s\'agit du stockage de coffres propre à l\'app ; il ne peut pas être ajouté comme emplacement externe. Ouvrez-le depuis votre liste de coffres.';

  @override
  String get internalStorageSubtitle => 'Stockage interne';

  @override
  String get mediaViewerActionPlayPause => 'Lecture / Pause';

  @override
  String get mediaViewerActionPlaybackMode => 'Mode de lecture';

  @override
  String get mediaViewerActionBookmark => 'Signet';

  @override
  String get mediaViewerActionDiagnostics => 'Diagnostics';

  @override
  String get mediaViewerCustomizeControls => 'Personnaliser les contrôles...';

  @override
  String get mediaPlayerControlsTitle => 'Commandes du lecteur multimédia';

  @override
  String get resumePlaybackTitle => 'Reprendre la lecture';

  @override
  String get resumePlaybackAskEveryTime => 'Toujours demander';

  @override
  String get resumePlaybackNever => 'Jamais';

  @override
  String get resumePlaybackAlways => 'Toujours';

  @override
  String get resumePlaybackPromptTitle => 'Reprendre la lecture ?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'Reprendre à $position ?';
  }

  @override
  String get resumePlaybackStartOver => 'Recommencer';

  @override
  String get resumePlaybackResume => 'Reprendre';

  @override
  String get pictureInPictureTitle => 'Image dans l’image automatique';

  @override
  String get pictureInPictureAction => 'Image dans l’image';

  @override
  String get mediaViewerActionLockControls => 'Verrouiller les commandes';

  @override
  String get mediaViewerHoldToUnlock => 'Maintenir pour déverrouiller';

  @override
  String get keepAudioPlayingTitle =>
      'Continuer la lecture audio après la fermeture';

  @override
  String get mediaControlsResetSuccess =>
      'Commandes multimédias réinitialisées par défaut';

  @override
  String get playbackAndDisplayHeader => 'Lecture et affichage';

  @override
  String get showProgressBarTitle =>
      'Afficher la barre de progression (scrubber)';

  @override
  String get scrubPreviewStyleTitle => 'Style d’aperçu pendant le glissement';

  @override
  String get scrubPreviewMiniBoxLabel => 'Mini-fenêtre';

  @override
  String get scrubPreviewMiniBoxDesc =>
      'Petite vignette au-dessus de la barre de progression';

  @override
  String get scrubPreviewFullscreenLabel => 'Plein écran';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Une grande image remplit l’écran pendant que vous faites glisser la barre de progression';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Afficher les commandes de lecture sur les photos';

  @override
  String get statusBadgeTitle => 'Badge d’état';

  @override
  String get statusBadgeSubtitle =>
      'Affiche le compte à rebours du diaporama pendant sa lecture';

  @override
  String get topBarActionsHeader => 'Actions de la barre supérieure';

  @override
  String get topBarActionsEmptyHint =>
      'Glissez des actions ici pour les épingler à la barre supérieure';

  @override
  String get bottomDockActionsHeader => 'Actions du dock inférieur';

  @override
  String get bottomDockActionsEmptyHint =>
      'Glissez des actions ici pour les épingler au dock inférieur';

  @override
  String get moreMenuActionsHeader => 'Actions du menu Plus (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'Glissez des actions ici pour le menu déroulant de la barre supérieure';

  @override
  String get advancedSettingsActionsHeader =>
      'Paramètres avancés (débordement)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Glissez des actions ici pour la feuille des paramètres avancés';

  @override
  String get moveToAdvancedSettingsTooltip =>
      'Déplacer vers les paramètres avancés';

  @override
  String get vaultsSectionTitle => 'Coffres';

  @override
  String get lockVaultTooltip => 'Verrouiller le coffre';

  @override
  String get lockAllVaultsTitle => 'Tout verrouiller';

  @override
  String get contentsLabel => 'Contenu';

  @override
  String get totalSizeLabel => 'Taille totale';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
      zero: 'Vide',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Calcul en cours…';

  @override
  String get videoGesturesHeader => 'Gestes vidéo et zoom';

  @override
  String get swipeToSeekTitle => 'Balayer pour naviguer';

  @override
  String get swipeToDismissTitle => 'Balayer pour fermer';

  @override
  String get edgeSwipeBrightnessTitle =>
      'Geste de glissement pour la luminosité';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Glissez près du bord gauche pour régler la luminosité de l\'écran';

  @override
  String get edgeSwipeVolumeTitle => 'Geste de glissement pour le volume';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Glissez près du bord droit pour régler le volume';

  @override
  String get edgeSwipeHudTitle => 'Afficher l\'indicateur de geste';

  @override
  String get edgeSwipeWidthTitle => 'Largeur de la zone de bord';

  @override
  String get pinchZoomOutTitle => 'Autoriser le zoom arrière';

  @override
  String get minZoomTitle => 'Niveau de zoom minimum';

  @override
  String get holdSpeedMultiplierTitle => 'Vitesse d\'avance rapide au maintien';

  @override
  String get defaultAspectRatioTitle => 'Format d\'image par défaut';

  @override
  String get aspectRatioModeLabel => 'Format d\'image';

  @override
  String get aspectRatioBestFit => 'Ajustement optimal';

  @override
  String get aspectRatioFill => 'Remplir';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'Centré';

  @override
  String get autoSyncMenuAction => 'Synchronisation automatique…';

  @override
  String get autoSyncSheetTitle => 'Synchronisation automatique';

  @override
  String get autoSyncSheetIntro =>
      'Garde ce dossier et un autre synchronisés. Si un fichier a changé des deux côtés, les deux versions sont conservées, sauf choix contraire.';

  @override
  String get autoSyncTargetSection => 'Synchroniser avec';

  @override
  String get autoSyncChooseFolder => 'Choisir un dossier';

  @override
  String get autoSyncTargetNotSetHere =>
      'Cette règle a été créée sur un autre appareil. Choisissez le dossier à utiliser ici.';

  @override
  String get autoSyncPickerSideLabel => 'Cible de synchronisation';

  @override
  String get autoSyncDirectionSection => 'Sens';

  @override
  String get autoSyncDirectionTwoWay => 'Dans les deux sens';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'Les modifications de chaque côté sont copiées de l\'autre côté.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Coffre vers dossier';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Sauvegarde : le dossier suit le coffre. Les modifications du dossier ne sont pas recopiées.';

  @override
  String get autoSyncDirectionTargetToVault => 'Dossier vers coffre';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Importation : le coffre suit le dossier. Les modifications du coffre ne sont pas recopiées.';

  @override
  String get autoSyncConflictSection =>
      'Si les deux côtés ont modifié un fichier';

  @override
  String get autoSyncConflictKeepBoth => 'Garder les deux versions';

  @override
  String get autoSyncConflictKeepBothHint =>
      'L\'autre version est conservée sous forme de copie renommée des deux côtés.';

  @override
  String get autoSyncConflictKeepNewer => 'Garder la plus récente';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Garde les deux si elle ne peut pas déterminer laquelle est la plus récente.';

  @override
  String get autoSyncConflictVaultWins => 'La version du coffre l\'emporte';

  @override
  String get autoSyncConflictVaultWinsHint =>
      'La version du dossier est remplacée.';

  @override
  String get autoSyncConflictTargetWins => 'La version du dossier l\'emporte';

  @override
  String get autoSyncConflictTargetWinsHint =>
      'La version du coffre est remplacée.';

  @override
  String get autoSyncOptionsSection => 'Options';

  @override
  String get autoSyncOnUnlockTitle =>
      'Synchroniser au déverrouillage du coffre';

  @override
  String get autoSyncLiveTitle =>
      'Garder synchronisé pendant le déverrouillage';

  @override
  String get autoSyncLiveSubtitle =>
      'Recherche les changements à intervalles réguliers tant que le coffre est ouvert. Tous les changements ne sont pas détectés immédiatement.';

  @override
  String get autoSyncDeleteTitle => 'Copier aussi les suppressions';

  @override
  String get autoSyncDeleteSubtitle =>
      'Supprimer un fichier d\'un côté le supprime de l\'autre. Les suppressions sont suspendues si un dossier semble anormalement vide.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Supprimer les fichiers source après l’importation';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Dossier vers coffre uniquement. Un fichier source est supprimé une fois la copie validée dans le coffre et son SHA-256 identique.';

  @override
  String get autoSyncIgnoreLabel =>
      'Ignorer les fichiers et dossiers correspondant à';

  @override
  String get autoSyncIgnoreHelper =>
      'Un motif par ligne : *.tmp correspond aux noms partout ; node_modules ignore ce dossier partout ; Projects/old ignore ce chemin depuis la racine de synchronisation.';

  @override
  String get autoSyncNeverSynced => 'Pas encore synchronisé';

  @override
  String autoSyncLastSynced(String time) {
    return 'Dernière synchronisation : $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied copiés · $deleted supprimés · $kept conflits conservés';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'Fichiers qui n\'ont pas pu être synchronisés : $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Suppressions suspendues : un dossier semblait anormalement vide ou trop de fichiers auraient été supprimés.';

  @override
  String get autoSyncReportIncomplete =>
      'Une partie d\'un dossier n\'a pas pu être lue ; ces fichiers ont donc été laissés tels quels.';

  @override
  String get autoSyncSyncNow => 'Synchroniser maintenant';

  @override
  String get autoSyncRemove => 'Retirer la synchronisation automatique';

  @override
  String get autoSyncRemoveTitle => 'Retirer la synchronisation automatique ?';

  @override
  String get autoSyncRemoveMessage =>
      'La synchronisation de ce dossier s\'arrête. Les fichiers des deux dossiers restent tels quels.';

  @override
  String get autoSyncSaved => 'Synchronisation automatique enregistrée';

  @override
  String get autoSyncStarted => 'Synchronisation lancée';

  @override
  String get autoSyncRemoved => 'Synchronisation automatique retirée';

  @override
  String get autoSyncSaveFailed =>
      'Impossible d\'enregistrer les paramètres de synchronisation automatique';

  @override
  String get autoSyncUnavailable =>
      'La synchronisation n\'est pas disponible pour ce coffre pour le moment.';

  @override
  String get autoSyncProblemNoTarget =>
      'Choisissez un dossier avec lequel synchroniser.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'Le dossier de synchronisation ne peut pas être dans ce dossier ni le contenir.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'Ce dossier, ou un dossier qui le contient ou qui s\'y trouve, a déjà une synchronisation automatique.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'Ce dossier contient les données chiffrées d\'un coffre. Déverrouillez ce coffre et choisissez-le dans la liste des coffres.';

  @override
  String get autoSyncReadOnlyNotice =>
      'Ce coffre est en lecture seule ; la synchronisation automatique ne peut donc pas être enregistrée.';

  @override
  String get autoSyncConfigUnreadable =>
      'Les paramètres de synchronisation automatique de ce coffre n\'ont pas pu être lus.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Synchronisation avec $target · $done sur $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Certains dossiers ne se sont pas entièrement synchronisés. Voir les paramètres de synchronisation automatique du dossier pour les détails.';

  @override
  String autoSyncAttentionOne(String folder) {
    return 'Synchronisation incomplète : $folder';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Dossiers pas entièrement synchronisés : $count';
  }

  @override
  String get autoSyncReviewAction => 'Examiner';

  @override
  String get autoSyncNotificationTitle => 'Synchronisation des dossiers';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done sur $total fichiers';
  }

  @override
  String get quickCaptureSettingsTitle => 'Capture rapide';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Tuile Réglages rapides et raccourci sur l\'écran d\'accueil pour capturer directement dans un coffre';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Ouvre l\'appareil photo directement depuis les Réglages rapides, sans demander de PIN ni de schéma. Vous devez toujours choisir et déverrouiller un coffre avant d\'enregistrer.';

  @override
  String get quickCaptureAddShortcutTitle => 'Ajouter à l\'écran d\'accueil';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Épingle une icône Capture rapide sur votre écran d\'accueil, si votre launcher le permet';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Demandé : vérifiez votre écran d\'accueil';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Votre launcher ne prend pas en charge l\'épinglage de raccourcis';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name enregistré dans $destination';
  }

  @override
  String get appLockBehaviorTitle =>
      'Comportement du verrouillage de l\'application';

  @override
  String get lockAppOnScreenOffTitle =>
      'Verrouiller l\'application à l\'extinction de l\'écran';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Affiche l\'écran de verrouillage dès que l\'écran s\'éteint';

  @override
  String get settingsHubStorageSubtitle =>
      'Accès au stockage, service en arrière-plan et partage';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Ouverture auto, miniatures et associations de fichiers';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Sauvegarde des paramètres, journaux de débogage et logcat';

  @override
  String get toolPasswordInterchangeTitle =>
      'Importer / exporter des mots de passe';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Transférez vos identifiants, cartes et notes vers ou depuis KeePass, Bitwarden et d\'autres gestionnaires de mots de passe';

  @override
  String get toolsSectionPasswordManager => 'Gestionnaire de mots de passe';

  @override
  String get passwordInterchangeExportTab => 'Exporter';

  @override
  String get passwordInterchangeImportTab => 'Importer';

  @override
  String get passwordInterchangeSourceHeader => 'De';

  @override
  String get passwordInterchangeChooseFolder =>
      'Choisir un dossier du coffre-fort';

  @override
  String get passwordInterchangeIncludeSubfolders =>
      'Inclure les sous-dossiers';

  @override
  String get passwordInterchangeFormatLabel => 'Format de fichier';

  @override
  String get passwordInterchangeConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get passwordInterchangePasswordsDontMatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get passwordInterchangeRunExport => 'Exporter';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments prêts à être exportés',
      one: '1 élément prêt à être exporté',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Enregistrer sur l\'appareil…';

  @override
  String get passwordInterchangeSaved => 'Enregistré.';

  @override
  String get passwordInterchangeFileHeader => 'Fichier';

  @override
  String get passwordInterchangeChooseFile => 'Choisir un fichier…';

  @override
  String get passwordInterchangeReadFile => 'Lire le fichier';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments trouvés',
      one: '1 élément trouvé',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Tout sélectionner';

  @override
  String get passwordInterchangeSelectNone => 'Ne rien sélectionner';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossible de lire $count lignes',
      one: 'Impossible de lire 1 ligne',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Enregistrer dans';

  @override
  String get passwordInterchangeMirrorFolders => 'Recréer les dossiers';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count éléments',
      one: 'Importer 1 élément',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments importés',
      one: '1 élément importé',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments ont été ignorés',
      one: '1 élément a été ignoré',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Verrouillage d\'inactivité : $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Se verrouille après $duration d\'inactivité (réinitialisé lors de l\'utilisation)';
  }

  @override
  String get badgeExperimental => 'Expérimental';

  @override
  String get createCompositeHintPrompt =>
      'Masquer un coffre en associant ses fragments à d\'autres fichiers ?';

  @override
  String get createCompositeHintAction =>
      'Ouvrir l\'assistant de volume composite';

  @override
  String get plainDiskImageNotice =>
      'Image disque non chiffrée — aucun mot de passe n\'est nécessaire pour la monter.';

  @override
  String storageLocationUnavailable(String name) {
    return 'L\'emplacement de stockage « $name » est indisponible ou déconnecté.';
  }

  @override
  String get fieldIssuer => 'Émetteur';

  @override
  String get fieldAuthenticatorAccount => 'Compte';

  @override
  String get fieldSecretKey => 'Clé secrète';

  @override
  String get fieldTotpAlgorithm => 'Algorithme (par défaut : SHA1)';

  @override
  String get fieldTotpDigits => 'Chiffres (par défaut : 6)';

  @override
  String get fieldTotpPeriod =>
      'Intervalle d\'actualisation en secondes (par défaut : 30)';

  @override
  String get authenticatorScreenTitle => 'Authentificateur';

  @override
  String get authenticatorEmptyStateTitle =>
      'Aucun code d\'authentification pour l\'instant';

  @override
  String get authenticatorEmptyStateMessage =>
      'Ajoutez un secret TOTP à un élément de mot de passe, ou créez un élément Authentificateur, dans n\'importe quel coffre déverrouillé pour voir ici les codes en direct.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Déverrouillez un coffre pour voir ici ses éléments et ses codes.';

  @override
  String get authenticatorCodeLabel => 'Code';

  @override
  String get authenticatorInvalidSecretError => 'Secret non valide';

  @override
  String get authenticatorAddButtonTooltip => 'Ajouter un authentificateur';

  @override
  String get authenticatorChooseVaultTitle => 'Choisir un coffre';

  @override
  String get authenticatorOpenItemTooltip => 'Ouvrir l\'élément';

  @override
  String get authenticatorNextCodeLabel => 'Code suivant';

  @override
  String get authenticatorNextCodePrefix => 'Suivant';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Copier le code suivant';

  @override
  String get authenticatorSettingsTitle => 'Paramètres des éléments sécurisés';

  @override
  String get authenticatorEnableTitle => 'Activer les éléments sécurisés';

  @override
  String get authenticatorEnableSubtitle =>
      'Rechercher les éléments sécurisés et les codes 2FA dans les coffres ouverts';

  @override
  String get authenticatorShowCodesTitle =>
      'Afficher les codes de vérification';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Afficher les chiffres au lieu de les masquer par confidentialité';

  @override
  String get authenticatorSearchPlacementLabel =>
      'Emplacement de la barre de recherche';

  @override
  String get authenticatorPlacementBottom => 'En bas';

  @override
  String get authenticatorPlacementTop => 'En haut';

  @override
  String get authenticatorInterchangeSection => 'Importer et exporter';

  @override
  String get scanQrCodeTooltip => 'Scanner le code QR';

  @override
  String get qrScannerTitle => 'Scanner le code QR';

  @override
  String get qrScannerHint => 'Alignez le code QR dans le cadre';

  @override
  String get qrCodeScannedSuccess => 'Code QR scanné avec succès';

  @override
  String get invalidQrCodeError => 'Code QR 2FA non valide';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Se verrouille dès que l\'écran s\'éteint ou que l\'application passe en arrière-plan';

  @override
  String get autoLockIndicatorLocksImmediately => 'Verrouillage immédiat';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => 'Laisser tel quel';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Verrouiller uniquement si le coffre était verrouillé avant l\'enregistrement';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Toujours verrouiller';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Verrouiller le coffre immédiatement après l\'enregistrement';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Garder déverrouillé';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Laisser le coffre ouvert et suivre les minuteries de verrouillage automatique';

  @override
  String get textEditorThemeMenuItem => 'Apparence de l\'éditeur…';

  @override
  String get textEditorThemeSheetTitle => 'Apparence de l\'éditeur';

  @override
  String get textEditorBackgroundSectionTitle => 'Arrière-plan';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Thème de syntaxe';

  @override
  String get textEditorBackgroundMatchTheme => 'Selon le thème';

  @override
  String get textEditorBackgroundAmoledBlack => 'Noir AMOLED';

  @override
  String get textEditorBackgroundDarkSlate => 'Ardoise sombre';

  @override
  String get textEditorBackgroundClassicLight => 'Clair classique';

  @override
  String get textEditorBackgroundSepia => 'Sépia';

  @override
  String get textEditorSyntaxThemeAuto => 'Automatique';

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
  String get textEditorRelativeLineNumbersLabel => 'Numéros de ligne relatifs';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Afficher la distance de chaque ligne par rapport au curseur au lieu de son numéro absolu';

  @override
  String get textEditorAutoSaveLabel => 'Enregistrement automatique';

  @override
  String get textEditorShowLineNumbersLabel => 'Afficher les numéros de ligne';

  @override
  String get textEditorShowAccessoryBarLabel =>
      'Afficher la barre de raccourcis';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Taille de police : $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => 'Personnaliser les symboles';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Modifier et réorganiser les symboles affichés';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Personnaliser les symboles';

  @override
  String get textEditorCustomizeKeyBarHint =>
      'Symboles séparés par des espaces';

  @override
  String get textEditorSaveAsMenuItem => 'Enregistrer sous…';

  @override
  String get textEditorSaveAsDialogTitle => 'Enregistrer sous';

  @override
  String get textEditorSaveAsButton => 'Enregistrer sous';

  @override
  String get textEditorFileAlreadyExistsError =>
      'Un fichier portant ce nom existe déjà ici';

  @override
  String get textEditorProjectFilesTitle => 'Fichiers du projet';

  @override
  String get textEditorResetToDefault => 'Rétablir les valeurs par défaut';

  @override
  String get textEditorLivePreviewTitle => 'Aperçu en direct';

  @override
  String get textEditorReadOnly => 'Lecture seule';

  @override
  String get selectImageTitle => 'Sélectionner une image';

  @override
  String get noImagesFoundMessage => 'Aucune image trouvée dans ce dossier.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Afficher la barre des symboles';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Afficher les raccourcis de symboles et ponctuation';

  @override
  String get textEditorShowActionsBarLabel => 'Afficher la barre d\'actions';

  @override
  String get textEditorCustomizeActionsLabel =>
      'Personnaliser les boutons d\'action';

  @override
  String get textEditorCustomizeActionsTitle => 'Personnaliser les actions';

  @override
  String get actionRedo => 'Rétablir';

  @override
  String get actionCursorLeft => 'Curseur à gauche';

  @override
  String get actionCursorRight => 'Curseur à droite';

  @override
  String get actionSelectWord => 'Sélectionner le mot';

  @override
  String get actionCut => 'Couper';

  @override
  String get actionFind => 'Rechercher et remplacer';

  @override
  String get actionWordWrap => 'Retour à la ligne';

  @override
  String get actionGoToLine => 'Aller à la ligne';

  @override
  String get actionGoToStart => 'Aller au début';

  @override
  String get actionGoToEnd => 'Aller à la fin';

  @override
  String get actionIndent => 'Indenter';

  @override
  String get actionOutdent => 'Désindenter';

  @override
  String get actionFormat => 'Formater le code';

  @override
  String get actionReadOnly => 'Lecture seule';

  @override
  String get screenLockOnlyAutoLockOption =>
      'Verrouillage de l\'écran uniquement';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Se verrouille uniquement lorsque l\'écran s\'éteint — pas lorsque l\'application passe en arrière-plan';

  @override
  String get authenticatorScanQrSubtitle =>
      'Scanner un code unique ou un code QR de transfert Google Authenticator';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Importer depuis des sauvegardes Aegis, 2FAS, Bitwarden, Ente, Proton ou andOTP';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return '$count compte(s) importé(s) depuis Google Authenticator';
  }

  @override
  String get authenticatorMultiQrTitle => 'Codes QR supplémentaires détectés';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator a réparti cet export sur plusieurs QR codes. Scanner le suivant ?';

  @override
  String get authenticatorScanNextQr => 'Scanner le suivant';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Échec de l\'importation du QR Google Authenticator : $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Nécessaire uniquement si cette sauvegarde est protégée par mot de passe';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Rempli avec le premier compte ($title). Pour tout importer, scannez depuis l\'écran Éléments sécurisés.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Coffre en lecture seule — le compteur HOTP ne peut pas avancer.';

  @override
  String get authenticatorHotpSaveError =>
      'Impossible d\'enregistrer le nouveau compteur HOTP.';

  @override
  String get authenticatorGenerateNextCode => 'Générer le code suivant';

  @override
  String get actionSelectAll => 'Tout sélectionner';

  @override
  String get textEditorSelectAllMenuItem => 'Tout sélectionner';

  @override
  String get textEditorShowCaretScrubberLabel =>
      'Afficher le curseur de défilement';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Bande tactile pour déplacer précisément le curseur';

  @override
  String get textEditorShowStatusBarLabel => 'Afficher la barre d\'état';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'L $line, Col $column';
  }

  @override
  String get textEditorNewFileTooltip => 'Nouveau fichier';

  @override
  String get textEditorCloseOtherTabs => 'Fermer les autres';

  @override
  String get textEditorCloseAllTabs => 'Fermer tout';

  @override
  String get textEditorRevertToSaved => 'Rétablir la version enregistrée';

  @override
  String get textEditorRevertDialogTitle => 'Abandonner les modifications ?';

  @override
  String get textEditorRevertDialogMessage =>
      'Abandonner les modifications non enregistrées et recharger le fichier depuis le coffre ?';

  @override
  String get revertButton => 'Rétablir';

  @override
  String get textEditorNewFolderTooltip => 'Nouveau dossier';

  @override
  String get textEditorNewFolderFieldLabel => 'Nom du dossier';

  @override
  String get textEditorRenameMenuItem => 'Renommer';

  @override
  String get textEditorRenameDialogTitle => 'Renommer';

  @override
  String get textEditorMoveToMenuItem => 'Déplacer vers...';

  @override
  String get textEditorMoveToDialogTitle => 'Déplacer vers le dossier';

  @override
  String get textEditorMoveHereButton => 'Déplacer ici';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return 'Supprimer « $name » ? Irréversible.';
  }

  @override
  String get videoEditorEditAction => 'Modifier la vidéo';

  @override
  String get videoEditorExportAction => 'Exporter';

  @override
  String get videoEditorTimelineLabel => 'Chronologie vidéo';

  @override
  String get videoEditorSetStart => 'Définir le début';

  @override
  String get videoEditorSetEnd => 'Définir la fin';

  @override
  String get videoEditorAddSegment => 'Ajouter';

  @override
  String get videoEditorSplit => 'Diviser';

  @override
  String get videoEditorModeKeep => 'Garder';

  @override
  String get videoEditorModeCutOut => 'Couper';

  @override
  String get videoEditorNoSegments =>
      'Aucun segment pour l\'instant. Déplacez la tête de lecture et appuyez sur Ajouter.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sortie : $count clips · $duration',
      one: 'Sortie : 1 clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid =>
      'Cela rendrait le segment trop court.';

  @override
  String get videoEditorNoRoom => 'Il n\'y a pas de place pour un segment ici.';

  @override
  String get videoEditorNothingToExport => 'Rien à exporter.';

  @override
  String get videoEditorReadOnly =>
      'Ce coffre est en lecture seule, la vidéo modifiée ne peut donc pas être enregistrée.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'Impossible d\'ouvrir cette vidéo : $message';
  }

  @override
  String get videoEditorZoomIn => 'Zoom avant';

  @override
  String get videoEditorZoomOut => 'Zoom arrière';

  @override
  String get videoEditorZoomFit => 'Ajuster à l\'écran';

  @override
  String get videoEditorPrevFrame => 'Image précédente';

  @override
  String get videoEditorNextFrame => 'Image suivante';

  @override
  String get videoEditorPrevKeyframe => 'Image clé précédente';

  @override
  String get videoEditorNextKeyframe => 'Image clé suivante';

  @override
  String get videoEditorExporting => 'Exportation de la vidéo';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Découpage du clip $current sur $total';
  }

  @override
  String get videoEditorCuttingOne => 'Découpage en cours…';

  @override
  String get videoEditorSaving => 'Enregistrement en cours…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidéos enregistrées',
      one: '1 vidéo enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'Certaines pistes audio n\'ont pas pu être copiées.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Échec de l\'exportation : $message';
  }

  @override
  String get videoEditorExportCancelled => 'Exportation annulée';

  @override
  String get videoEditorExportTitle => 'Exporter';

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
  String get videoEditorExportMerge => 'Fusionner en une seule vidéo';

  @override
  String get videoEditorExportSeparate =>
      'Enregistrer en tant que vidéos distinctes';

  @override
  String get videoEditorLosslessNote =>
      'Les coupes sont sans perte : rien n\'est réencodé. Chaque clip commence à l\'image clé précédant votre point de début et se termine à l\'image clé suivant votre point de fin. Les barres sous la timeline indiquent ce qui sera enregistré.';

  @override
  String get videoEditorAnalyzing => 'Analyse de la vidéo…';

  @override
  String get videoEditorDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get videoEditorDiscardMessage =>
      'Modifications non enregistrées. Les abandonner ?';

  @override
  String get videoEditorDiscardAction => 'Abandonner';

  @override
  String get videoEditorPreviewCut => 'Aperçu du découpage';

  @override
  String get videoEditorSegments => 'Segments';

  @override
  String get videoEditorReplaceOriginal => 'Remplacer la vidéo d\'origine';

  @override
  String get videoEditorCustomFileName => 'Nom du fichier de sortie';

  @override
  String get videoEditorSubtitlesWarning =>
      'Les pistes de sous-titres intégrées ne peuvent pas être conservées dans un export sans perte.';

  @override
  String get videoEditorRemoveSection => 'Supprimer la section';

  @override
  String get fileSkinScreenTitle => 'Thème du gestionnaire de fichiers';

  @override
  String get fileSkinSectionHeader => 'Apparence';

  @override
  String get fileSkinEntryTitle => 'Thème';

  @override
  String get fileSkinPreviewHeader => 'Aperçu';

  @override
  String get fileSkinPresetsHeader => 'Thèmes';

  @override
  String get fileSkinFoldersHeader => 'Dossiers';

  @override
  String get fileSkinTextHeader => 'Texte';

  @override
  String get fileSkinIconStyleLabel => 'Style des icônes';

  @override
  String get fileSkinContainerLabel => 'Arrière-plan des icônes';

  @override
  String get fileSkinIconColorLabel => 'Couleur des icônes';

  @override
  String get fileSkinCustomIconColorLabel => 'Couleur d\'icône personnalisée';

  @override
  String get fileSkinNameColorLabel => 'Couleur des noms';

  @override
  String get fileSkinDetailsColorLabel => 'Couleur des détails';

  @override
  String get fileSkinMonospaceLabel => 'Noms en police à chasse fixe';

  @override
  String get fileSkinMonospaceDesc =>
      'Utiliser une police à chasse fixe pour les noms de fichiers et de dossiers';

  @override
  String get fileSkinIconFamilyDefault => 'Par défaut';

  @override
  String get fileSkinIconFamilyRounded => 'Arrondi';

  @override
  String get fileSkinIconFamilySharp => 'Anguleux';

  @override
  String get fileSkinContainerFilled => 'Plein';

  @override
  String get fileSkinContainerOutlined => 'Contour';

  @override
  String get fileSkinContainerNone => 'Aucun';

  @override
  String get fileSkinColorAuto => 'Automatique';

  @override
  String get fileSkinColorAccent => 'Accent du thème';

  @override
  String get fileSkinColorNeutral => 'Neutre';

  @override
  String get fileSkinColorCustom => 'Personnalisé';

  @override
  String get fileSkinColorDefault => 'Par défaut';

  @override
  String get fileSkinPresetClassic => 'Classique';

  @override
  String get fileSkinPresetMinimalOutline => 'Contour minimal';

  @override
  String get fileSkinPresetFrames => 'Cadres';

  @override
  String get fileSkinPresetVivid => 'Éclatant';

  @override
  String get fileSkinPresetTerminal => 'Terminal';

  @override
  String get fileSkinPresetCustom => 'Personnalisé';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Retirez l\'archive pour continuer. Les archives ne peuvent pas servir de porteurs composites, car l\'ajout d\'un coffre peut les corrompre.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Archive non prise en charge : retirez-la de la sélection.';

  @override
  String get videoEditorKeepModeDescription =>
      'Exportez les segments sélectionnés et ignorez tout le reste.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Supprimez les segments sélectionnés et exportez le reste de la vidéo.';

  @override
  String get tapEdgesToNavigateTitle => 'Toucher les bords pour naviguer';

  @override
  String get doubleTapPlayPauseTitle => 'Double appui pour lecture/pause';

  @override
  String get doubleTapSkipTitle => 'Double appui pour sauter';

  @override
  String get doubleTapSkipDurationTitle => 'Durée du saut';

  @override
  String get loopPlaylistTitle => 'Répéter la liste de lecture';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Afficher les noms de fichiers dans les notifications multimédias';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Affiche les noms de fichiers déchiffrés dans la notification, sur l’écran de verrouillage et les appareils connectés.';

  @override
  String get textEditorEncodingTooltip => 'Encodage du texte';

  @override
  String get textEditorEncodingEncodeError =>
      'Certains caractères ne peuvent pas être enregistrés avec cet encodage.';

  @override
  String get textEditorShowTabBarLabel => 'Afficher les onglets de l’éditeur';

  @override
  String get textEditorAutoHideTabBarLabel =>
      'Masquer les onglets au défilement';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Masquer la barre des onglets en faisant défiler vers le bas et la réafficher en faisant défiler vers le haut.';

  @override
  String get lockWaitingForOperationsMessage =>
      'En attente de la fin des opérations en cours avant de verrouiller…';

  @override
  String get mirrorSyncActivityLabel =>
      'Enregistrement des modifications du coffre dans le stockage';

  @override
  String get seekGestureSensitivityTitle => 'Sensibilité du geste de recherche';

  @override
  String get volumeGestureSensitivityTitle => 'Sensibilité du geste de volume';

  @override
  String get brightnessGestureSensitivityTitle =>
      'Sensibilité du geste de luminosité';

  @override
  String get thumbnailSettingsHeader => 'Génération des miniatures';

  @override
  String get thumbnailGenerationStrategyTitle => 'Stratégie de miniature';

  @override
  String get thumbnailFirstFrameOption => 'Première image';

  @override
  String get thumbnailPercentageFrameOption => 'Image à une position donnée';

  @override
  String get thumbnailHybridOption => 'Hybride (ignorer le début vide)';

  @override
  String get thumbnailFramePositionTitle => 'Position d’image préférée';

  @override
  String get volumeBoostHeader => 'Amplification du volume';

  @override
  String get volumeBoostTitle => 'Activer l’amplification du volume';

  @override
  String get volumeBoostGainTitle => 'Niveau d’amplification';

  @override
  String get decoderSelectionHeader => 'Sélection du décodeur';

  @override
  String get videoDecoderTitle => 'Décodeur vidéo';

  @override
  String get audioDecoderTitle => 'Décodeur audio';

  @override
  String get decoderAutoOption => 'Automatique';

  @override
  String get decoderHardwareOption => 'Matériel';

  @override
  String get decoderSoftwareOption => 'Logiciel';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'Supprimer les fichiers à la racine du stockage local ?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'Cette synchronisation à sens unique analyse toute la racine du stockage local. Avec « Supprimer les fichiers source après l\'importation » activé, les fichiers copiés dans le coffre et vérifiés par SHA-256 sont supprimés de l\'appareil. Continuez uniquement si vous voulez supprimer ces originaux.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'J’ai compris';

  @override
  String get autoSyncScheduledTitle =>
      'Exécuter chaque jour lorsque le coffre est verrouillé';

  @override
  String get autoSyncScheduledSubtitle =>
      'S\'exécute en arrière-plan quand l\'app est fermée. Android peut le retarder ou interrompre une longue exécution. Le coffre est reverrouillé à la fin.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Nécessite l’accès d’automatisation complète et un mot de passe de coffre enregistré.';

  @override
  String get autoSyncScheduledConfigure => 'Configurer l’accès en arrière-plan';

  @override
  String get autoSyncScheduleWarningTitle =>
      'Activer la synchronisation planifiée ?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'L\'app déverrouille ce coffre en arrière-plan une fois par jour et le reverrouille après la synchronisation. Android peut retarder les exécutions. Avec la suppression après importation activée, un fichier source n\'est supprimé qu\'une fois la copie validée dans le coffre et sa taille et son SHA-256 identiques.';

  @override
  String get autoSyncScheduleEnable => 'Activer la planification';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Autorisez les notifications pour qu\'Android affiche « Syncing vault... » pendant la synchronisation en arrière-plan.';

  @override
  String get autoSyncScheduleFailed =>
      'Règle enregistrée, mais la synchronisation planifiée n’a pas pu être activée.';

  @override
  String get autoSyncSavedScheduled =>
      'Règle et planification quotidienne enregistrées.';

  @override
  String get autoSyncScheduledTimeTitle => 'Heure d\'exécution quotidienne';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Heure locale de l\'appareil. Pour tester, choisissez une heure dans une ou deux minutes ; Android peut l\'exécuter plus tard.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'Autoriser les alarmes exactes pour la synchronisation quotidienne ?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android exige l\'accès « Alarmes et rappels » pour lancer une synchronisation quotidienne app fermée. Autorisez-le sur l\'écran suivant, revenez ici, puis réactivez la synchronisation planifiée.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Ouvrir les paramètres';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Impossible d\'ouvrir les paramètres d\'alarme d\'Android. Activez manuellement « Alarmes et rappels » pour Vault Explorer, puis réessayez.';

  @override
  String get localStoragePermissionTitle =>
      'Autoriser l’accès au stockage local';

  @override
  String get localStorageGrantAccess => 'Autoriser l’accès';

  @override
  String get hideStorageLocationsTitle =>
      'Masquer les emplacements de stockage ?';

  @override
  String get hideStorageLocationsPrompt =>
      'L\'accès à tous les fichiers n\'a pas été accordé. Masquer Stockage local et les emplacements ajoutés de la barre latérale ? Vous pourrez les réafficher dans les Paramètres.';

  @override
  String get hide => 'Masquer';

  @override
  String get adjustmentsSheetTitle => 'Ajustements';

  @override
  String get adjustmentBrightness => 'Luminosité';

  @override
  String get adjustmentContrast => 'Contraste';

  @override
  String get adjustmentSaturation => 'Saturation';

  @override
  String get adjustmentHue => 'Teinte';

  @override
  String get adjustmentGamma => 'Gamma';

  @override
  String get adjustmentsApplyToAll => 'Appliquer à tous les fichiers';

  @override
  String get adjustmentsCompareHold => 'Maintenir pour comparer';

  @override
  String get adjustmentPresetVivid => 'Éclatant';

  @override
  String get adjustmentPresetBlackAndWhite => 'N&B';

  @override
  String get adjustmentPresetWarm => 'Chaud';

  @override
  String get adjustmentPresetCool => 'Froid';

  @override
  String get videoFilePropertiesSectionHeader => 'VIDÉO ET AUDIO';

  @override
  String get durationLabel => 'Durée';

  @override
  String get rotationLabel => 'Rotation';

  @override
  String get videoBitrateLabel => 'Débit vidéo';

  @override
  String get audioBitrateLabel => 'Débit audio';

  @override
  String get sampleRateLabel => 'Fréquence d’échantillonnage';

  @override
  String get audioChannelsLabel => 'Canaux audio';

  @override
  String get subtitleTracksLabel => 'Pistes de sous-titres';

  @override
  String get skinActionAccent => 'Accent d\'action';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Accentuation pour les icônes d\'action, commandes actives, progression et liens.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Texte et icônes sur les boutons d\'accent';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Premier plan pour les boutons remplis avec la couleur d\'accent d\'action.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'Arrière-plan de sélection et tuiles d\'icônes';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'Les fichiers sélectionnés et les tuiles de format de coffre utilisent cette couleur. Le bouton flottant a son propre paramètre.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Texte et icônes sur les couleurs de sélection';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Premier plan pour les tuiles d\'icônes et autres surfaces de conteneur principal.';

  @override
  String get skinSteadyMainAccent => 'Accent principal fixe';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'Un accent principal qui reste identique sur les surfaces claires et sombres.';

  @override
  String get skinMutedSteadyMainAccent => 'Accent principal fixe atténué';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'Une version plus douce de l\'accent principal fixe.';

  @override
  String get skinTextOnSteadyMainAccent => 'Texte sur accent principal fixe';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Premier plan pour les couleurs principales fixes.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Texte atténué sur accent principal fixe';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Premier plan secondaire pour les couleurs principales fixes.';

  @override
  String get skinSecondaryAccent => 'Accent secondaire';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Actions secondaires et mises en évidence moins proéminentes.';

  @override
  String get skinTextOnSecondaryAccent => 'Texte sur accent secondaire';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Étiquettes et icônes sur les zones de couleur secondaire.';

  @override
  String get skinSecondaryBackground => 'Arrière-plan secondaire';

  @override
  String get skinSoftFillForSupportingContent =>
      'Remplissage doux pour le contenu secondaire.';

  @override
  String get skinTextOnSecondaryBackgrounds =>
      'Texte sur arrière-plans secondaires';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Premier plan pour les conteneurs secondaires.';

  @override
  String get skinSteadySecondaryAccent => 'Accent secondaire fixe';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'Un accent secondaire qui reste identique sur toutes les surfaces.';

  @override
  String get skinMutedSteadySecondaryAccent => 'Accent secondaire fixe atténué';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'Une version plus douce de l\'accent secondaire fixe.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Texte sur accent secondaire fixe';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Premier plan pour les couleurs secondaires fixes.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Texte atténué sur accent secondaire fixe';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Premier plan secondaire pour les couleurs secondaires fixes.';

  @override
  String get skinExtraAccentColor => 'Couleur d\'accent supplémentaire';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Mises en valeur décoratives et accents contrastés.';

  @override
  String get skinTextOnExtraAccent => 'Texte sur accent supplémentaire';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Étiquettes et icônes sur les zones de couleur tertiaire.';

  @override
  String get skinExtraAccentBackground =>
      'Arrière-plan d\'accent supplémentaire';

  @override
  String get skinSoftFillForTertiaryContent =>
      'Remplissage doux pour le contenu tertiaire.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Texte sur arrière-plans d\'accent supplémentaire';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Premier plan pour les conteneurs tertiaires.';

  @override
  String get skinSteadyExtraAccent => 'Accent supplémentaire fixe';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'Un accent tertiaire qui reste identique sur toutes les surfaces.';

  @override
  String get skinMutedSteadyExtraAccent => 'Accent supplémentaire fixe atténué';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'Une version plus douce de l\'accent tertiaire fixe.';

  @override
  String get skinTextOnSteadyExtraAccent =>
      'Texte sur accent supplémentaire fixe';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Premier plan pour les couleurs tertiaires fixes.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Texte atténué sur accent supplémentaire fixe';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Premier plan secondaire pour les couleurs tertiaires fixes.';

  @override
  String get skinErrorColor => 'Couleur d\'erreur';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Erreurs, actions destructives et entrées non valides.';

  @override
  String get skinTextOnErrorColor => 'Texte sur couleur d\'erreur';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Étiquettes et icônes sur les zones de couleur d\'erreur.';

  @override
  String get skinErrorBackground => 'Arrière-plan d\'erreur';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'Remplissage doux derrière les messages d\'erreur.';

  @override
  String get skinTextOnErrorBackgrounds => 'Texte sur arrière-plans d\'erreur';

  @override
  String get skinForegroundForErrorContainers =>
      'Premier plan pour les conteneurs d\'erreur.';

  @override
  String get skinPageBackground => 'Arrière-plan de page';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'L\'arrière-plan principal derrière le contenu de l\'application.';

  @override
  String get skinMainTextAndIcons => 'Texte et icônes principaux';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Contenu principal affiché sur les arrière-plans de page et de carte.';

  @override
  String get skinDimmedBackground => 'Arrière-plan assombri';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'La couche de surface neutre la plus sombre.';

  @override
  String get skinBrightBackground => 'Arrière-plan clair';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'La couche de surface neutre la plus claire.';

  @override
  String get skinDeepestCardLayer => 'Couche de carte la plus basse';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'Le conteneur de surface le plus bas et le plus discret.';

  @override
  String get skinLowCardLayer => 'Couche de carte basse';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Cartes subtiles et zones en retrait.';

  @override
  String get skinStandardCardLayer => 'Couche de carte standard';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Cartes courantes et contenu groupé.';

  @override
  String get skinRaisedCardLayer => 'Couche de carte surélevée';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Cartes surélevées, menus et barres d\'application.';

  @override
  String get skinTopCardLayer => 'Couche de carte supérieure';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Panneaux proéminents et surfaces sélectionnées.';

  @override
  String get skinSecondaryTextAndIcons => 'Texte et icônes secondaires';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Détails, indices et étiquettes secondaires.';

  @override
  String get skinStrongBorder => 'Bordure prononcée';

  @override
  String get skinVisibleBordersAndSeparators =>
      'Bordures et séparateurs visibles.';

  @override
  String get skinSubtleBorder => 'Bordure subtile';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Contours discrets et séparateurs peu accentués.';

  @override
  String get skinShadowTint => 'Teinte d\'ombre';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Teinte utilisée par les surfaces surélevées.';

  @override
  String get skinModalBackdrop => 'Arrière-plan modal';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Teinte derrière les boîtes de dialogue et feuilles modales.';

  @override
  String get skinInvertedSurface => 'Surface inversée';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'Une surface contrastée pour les éléments inversés.';

  @override
  String get skinTextOnInvertedSurfaces => 'Texte sur surfaces inversées';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Premier plan utilisé sur les surfaces inversées.';

  @override
  String get skinInvertedMainAccent => 'Accent principal inversé';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Accent principal utilisé sur les surfaces inversées.';

  @override
  String get skinElevationTint => 'Teinte d\'élévation';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Teinte appliquée aux surfaces surélevées.';

  @override
  String get skinSuccessColor => 'Couleur de succès';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Actions terminées et état positif.';

  @override
  String get skinTextOnSuccessColor => 'Texte sur couleur de succès';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Premier plan pour le contenu de couleur succès.';

  @override
  String get skinSuccessBackground => 'Arrière-plan de succès';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'Remplissage doux derrière les messages d\'état positif.';

  @override
  String get skinTextOnSuccessBackgrounds =>
      'Texte sur arrière-plans de succès';

  @override
  String get skinForegroundForSuccessContainers =>
      'Premier plan pour les conteneurs de succès.';

  @override
  String get skinWarningColor => 'Couleur d\'avertissement';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Prudence, attention et état en attente.';

  @override
  String get skinTextOnWarningColor => 'Texte sur couleur d\'avertissement';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Premier plan pour le contenu de couleur avertissement.';

  @override
  String get skinWarningBackground => 'Arrière-plan d\'avertissement';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'Remplissage doux derrière les messages d\'avertissement.';

  @override
  String get skinTextOnWarningBackgrounds =>
      'Texte sur arrière-plans d\'avertissement';

  @override
  String get skinForegroundForWarningContainers =>
      'Premier plan pour les conteneurs d\'avertissement.';

  @override
  String get skinBookmarkColor => 'Couleur de signet';

  @override
  String get skinSavedAndBookmarkedItems => 'Éléments enregistrés et marqués.';

  @override
  String get skinMainActions => 'Actions principales';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Boutons principaux, sélections et accents primaires fixes.';

  @override
  String get skinSupportingAccents => 'Accents secondaires';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Mises en évidence secondaires et tertiaires et leurs couleurs de texte.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Messages d\'erreur et états destructeurs ou non valides.';

  @override
  String get skinPagesCardsAndText => 'Pages, cartes et texte';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'Arrière-plans d\'application, cartes, menus et texte de premier plan.';

  @override
  String get skinBordersAndOverlays => 'Bordures et superpositions';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Contours, ombres et arrière-plans modaux.';

  @override
  String get skinCustomizeSkin => 'Personnaliser le thème';

  @override
  String get skinLight => 'Clair';

  @override
  String get skinDark => 'Sombre';

  @override
  String get skinEditor => 'Éditeur';

  @override
  String get skinSkinDetails => 'Détails du thème';

  @override
  String get skinSkinName => 'Nom du thème';

  @override
  String get skinMyCustomSkin => 'Mon thème personnalisé';

  @override
  String get skinLightColors => 'Couleurs claires';

  @override
  String get skinDarkColors => 'Couleurs sombres';

  @override
  String get skinPageAndActions => 'Page et actions';

  @override
  String get skinAppBar => 'Barre d\'application';

  @override
  String get skinTitleAndIcons => 'Titre et icônes';

  @override
  String get skinFloatingActionButton => 'Bouton d\'action flottant';

  @override
  String get skinButtonFill => 'Remplissage du bouton';

  @override
  String get skinButtonIcon => 'Icône du bouton';

  @override
  String get skinFineTuneAppColors => 'Ajuster les couleurs de l\'application';

  @override
  String get skinStatusAndBookmarkColors => 'Couleurs de statut et de signet';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'Le thème personnalisé est actif immédiatement tandis que le Gestionnaire de fichiers et l\'Éditeur sont configurés pour suivre le thème de l\'application.';

  @override
  String get skinEditorBackground => 'Arrière-plan de l\'éditeur';

  @override
  String get skinEditorLineNumbers => 'Numéros de ligne de l\'éditeur';

  @override
  String get skinEditorTextColor => 'Couleur du texte du code';

  @override
  String get skinEditorCursor => 'Curseur de l\'éditeur';

  @override
  String get skinEditorSelectionHighlight =>
      'Surlignage de sélection de l\'éditeur';

  @override
  String get skinEditorKeywords => 'Mots-clés';

  @override
  String get skinEditorTypes => 'Types et classes';

  @override
  String get skinEditorStrings => 'Chaînes de caractères';

  @override
  String get skinEditorNumbers => 'Nombres et valeurs';

  @override
  String get skinEditorFunctions => 'Fonctions et méthodes';

  @override
  String get skinEditorComments => 'Commentaires';

  @override
  String get textEditorColorsSectionTitle => 'Couleurs et police de l\'éditeur';

  @override
  String get textEditorSyntaxColorsSectionTitle =>
      'Couleurs des éléments de syntaxe';

  @override
  String get textEditorColorsCustomized => 'Couleurs personnalisées actives';

  @override
  String get textEditorFollowAppSkinNotice =>
      'Les couleurs de l\'éditeur suivent le thème actif de l\'application.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Personnaliser les couleurs indépendamment';

  @override
  String get textEditorDefaultFromTheme => 'Par défaut (du thème)';

  @override
  String get skinFileManager => 'Gestionnaire de fichiers';

  @override
  String get skinDetailsTextColor => 'Couleur du texte des détails';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Utiliser la couleur de texte secondaire de l\'application';

  @override
  String get skinCustomColor => 'Couleur personnalisée';

  @override
  String get skinMonospaceFileNames => 'Noms de fichiers à espacement fixe';

  @override
  String get skinBackgroundBehindTheIcon => 'Arrière-plan derrière l\'icône';

  @override
  String get skinIconColorSource => 'Source de couleur de l\'icône';

  @override
  String get skinUseTheAppSMainTextColor =>
      'Utiliser la couleur de texte principale de l\'application';

  @override
  String get skinTextEditor => 'Éditeur de texte';

  @override
  String get skinEditorBackgroundTemplate =>
      'Modèle d\'arrière-plan de l\'éditeur';

  @override
  String get skinSyntaxTemplate => 'Modèle de syntaxe';

  @override
  String get skinDefaultVaultExplorerIcons =>
      'Icônes Vault Explorer par défaut';

  @override
  String get skinSolidIcons => 'Icônes pleines';

  @override
  String get skinRoundedIcons => 'Icônes arrondies';

  @override
  String get skinOutlineIcons => 'Icônes de contour';

  @override
  String get skinSquareCornerIcons => 'Icônes à angles droits';

  @override
  String get skinTintedTileBehindTheIcon => 'Tuile teintée derrière l\'icône';

  @override
  String get skinOutlinedTileBehindTheIcon =>
      'Tuile avec contour derrière l\'icône';

  @override
  String get skinNoTile => 'Pas de tuile';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Automatique (type de fichier ou couleur de dossier)';

  @override
  String get skinUseTheMainAppAccent =>
      'Utiliser l\'accent principal de l\'application';

  @override
  String get skinUseAMutedNeutralColor =>
      'Utiliser une couleur neutre discrète';

  @override
  String get skinChooseAColorBelow => 'Choisissez une couleur ci-dessous';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Utiliser l\'arrière-plan du thème de syntaxe';

  @override
  String get skinPureBlack => 'Noir pur';

  @override
  String get skinDarkSlate => 'Ardoise sombre';

  @override
  String get skinCleanWhite => 'Blanc pur';

  @override
  String get skinWarmSepia => 'Sépia chaud';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Automatique (s\'adapte au mode clair ou sombre)';

  @override
  String get skinRemoveSkin => 'Supprimer le thème ?';

  @override
  String get skinAppSkin => 'Thème de l\'application';

  @override
  String get skinImportSkins => 'Importer des thèmes';

  @override
  String get skinExportSkins => 'Exporter des thèmes';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Choisissez une apparence coordonnée pour l\'application, le gestionnaire de fichiers et l\'éditeur. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'Les thèmes système clair et sombre utilisent des variantes de palette assorties.';

  @override
  String get skinEditCurrentSkin => 'Modifier le thème actuel';

  @override
  String get skinCreateASkinFromThisLook =>
      'Créer un thème à partir de cette apparence';

  @override
  String get skinYourSkins => 'Vos thèmes';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Couleurs personnalisées de l\'application, du gestionnaire de fichiers et de l\'éditeur';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Couleurs Material avec variantes claire et sombre';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'Éditeur noir pur et surfaces d\'application sombres avec la palette d\'accents OLED';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'Vos couleurs modifiables de l\'application, du gestionnaire de fichiers et de l\'éditeur';

  @override
  String get skinSkinActions => 'Actions du thème';

  @override
  String get skinEditSkin => 'Modifier le thème';

  @override
  String get skinExportSkin => 'Exporter le thème';

  @override
  String get skinRemoveSkinf09101 => 'Supprimer le thème';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Faites glisser autour de l\'anneau pour choisir une teinte, puis déplacez-vous à l\'intérieur pour ajuster la nuance.';

  @override
  String get skinQuickColors => 'Couleurs rapides';

  @override
  String get skinEnterAnExactColor => 'Saisir une couleur exacte';

  @override
  String get skinOptionalRGBOrARGBValue => 'Valeur RVB ou ARVB facultative';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'Utiliser cette valeur';

  @override
  String get skinDefaultLightDark => 'Par défaut Clair / Sombre';

  @override
  String get skinOLEDPureBlack => 'OLED Noir pur';

  @override
  String get skinCustomSkin => 'Thème personnalisé';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# thèmes importés.',
      one: '1 thème importé.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'Impossible d\'importer le thème : $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'Impossible d\'exporter le thème : $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '« $skin » sera supprimé de vos thèmes enregistrés.';
  }

  @override
  String skinIconColorForItem(String item) {
    return 'Couleur de l\'icône de $item';
  }

  @override
  String skinNameColorForItem(String item) {
    return 'Couleur du nom de $item';
  }

  @override
  String get skinExportedSingle => 'Thème exporté.';

  @override
  String get skinExportedMultiple => 'Thèmes exportés.';

  @override
  String get skinExportSkinsOnly => 'Thèmes uniquement';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Couleurs et styles d\'icônes. Sans risque à partager.';

  @override
  String get skinExportSkinsAndInterface => 'Thèmes et interface';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'Enregistre aussi le mode de thème, la disposition de la barre d\'outils et de la grille, l\'apparence de l\'éditeur et la disposition du lecteur multimédia. Pour vos propres sauvegardes.';

  @override
  String get skinAppearanceExported => 'Thèmes et interface exportés.';

  @override
  String get skinImportInterfaceTitle =>
      'Appliquer les paramètres d\'interface ?';

  @override
  String get skinImportInterfaceMessage =>
      'Ce fichier contient aussi des paramètres d\'interface. Les appliquer remplace votre mode de thème, la disposition de la barre d\'outils et de la grille, l\'apparence de l\'éditeur et la disposition du lecteur multimédia actuels.';

  @override
  String get skinImportInterfaceApply => 'Appliquer';

  @override
  String get skinInterfaceApplied => 'Paramètres d\'interface appliqués.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'Impossible d\'ouvrir les paramètres de l\'application. Allez dans Paramètres > Applications > VaultExplorer > Batterie et choisissez « Non restreinte ».';

  @override
  String get apkOpenPackageInstaller => 'Installateur de paquets';

  @override
  String get apkOpenAsZip => 'Ouvrir comme ZIP';

  @override
  String get audioEditorEditAction => 'Modifier l\'audio';

  @override
  String get audioEditorTimelineLabel => 'Chronologie audio';

  @override
  String get audioEditorAnalyzing => 'Lecture de l\'audio…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'Impossible d\'ouvrir ce fichier audio : $message';
  }

  @override
  String get audioEditorReadOnly =>
      'Ce coffre est en lecture seule : l\'audio modifié ne peut pas être enregistré.';

  @override
  String get audioEditorExporting => 'Exportation de l\'audio';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers audio enregistrés',
      one: '1 fichier audio enregistré',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'Fusionner en un seul fichier';

  @override
  String get audioEditorExportSeparate => 'Enregistrer en fichiers séparés';

  @override
  String get audioEditorReplaceOriginal => 'Remplacer l\'audio d\'origine';

  @override
  String get audioEditorLosslessNote =>
      'Les coupes sont sans perte : l\'audio est copié, pas réencodé. Les coupes tombent sur la trame audio la plus proche, à quelques millisecondes près. Les étiquettes et la pochette ne sont pas conservées.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Supprimez les segments sélectionnés et exportez le reste.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return 'Les fichiers $format ne peuvent pas être modifiés sur cet appareil. Vous pouvez lire ce fichier, mais pas l\'exporter.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Point de coupe précédent';

  @override
  String get audioEditorNextCutPoint => 'Point de coupe suivant';

  @override
  String get audioEditorStepBack => 'Pas en arrière';

  @override
  String get audioEditorStepForward => 'Pas en avant';

  @override
  String audioEditorReencodeBanner(String format) {
    return 'L\'audio $format ne peut pas être copié tel quel ; l\'export le réencode donc en AAC (.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'Ce format ne peut pas être copié ; l\'audio exporté est donc réencodé en AAC. La qualité reste élevée mais n\'est pas identique bit à bit. Les coupes tombent exactement où vous les placez. Les étiquettes et la pochette ne sont pas conservées.';

  @override
  String get mediaViewerActionAbLoop => 'Répétition A-B';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'Point A défini à $time. Appuyez à nouveau pour définir B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Répétition $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'Répétition A-B désactivée';

  @override
  String get skinEditorPanelBackground =>
      'Arrière-plan des panneaux de l’éditeur';

  @override
  String get skinFollowAppSkin => 'Suivre le thème de l’application';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'Le gestionnaire de fichiers suit le thème de l’application';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Toute modification d’un préréglage ou d’un style ci-dessous enregistre un thème indépendant pour le gestionnaire de fichiers et désactive « Suivre le thème de l’application ».';

  @override
  String get skinFileManagerIndependentTitle =>
      'Le gestionnaire de fichiers utilise un thème indépendant';

  @override
  String get skinFileManagerIndependentDescription =>
      'Activez « Suivre le thème de l’application » pour appliquer ce thème au gestionnaire.';

  @override
  String get skinChooseOrCreateSkin => 'Choisir ou créer un thème';

  @override
  String get skinSkinShortcutCustomDescription =>
      'Modifiez les couleurs et tokens partagés de l’application. Les réglages du composant restent sur cette page.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Parcourez les thèmes intégrés ou créez un thème personnalisé à partir de cette apparence.';

  @override
  String get fileSkinComponentStyling => 'Style des composants';

  @override
  String get textEditorStyling => 'Style de l’éditeur';

  @override
  String get audioFilePropertiesSectionHeader => 'AUDIO';

  @override
  String get audioTagsSectionHeader => 'INFOS DU TITRE';

  @override
  String get artistLabel => 'Artiste';

  @override
  String get albumLabel => 'Album';

  @override
  String get yearLabel => 'Année';

  @override
  String get genreLabel => 'Genre';

  @override
  String get audioTrackLabel => 'Piste';

  @override
  String get bitDepthLabel => 'Profondeur de bits';

  @override
  String get colorModeLabel => 'Mode colorimétrique';

  @override
  String get transparencyLabel => 'Transparence';

  @override
  String get animationLabel => 'Animation';

  @override
  String get orientationLabel => 'Orientation';

  @override
  String get densityLabel => 'Densité de pixels';

  @override
  String get encodingLabel => 'Encodage';

  @override
  String get skinEditorInterfaceText => 'Texte de l’interface de l’éditeur';

  @override
  String get equalizerTitle => 'Égaliseur';

  @override
  String get equalizerPresetCustom => 'Personnalisé';

  @override
  String get equalizerPreampLabel => 'Préamplification';

  @override
  String get equalizerPreventClippingTitle => 'Éviter la saturation';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Réduit le volume global juste assez pour que les bandes accentuées ne distordent pas';

  @override
  String get equalizerPresetFlat => 'Plat';

  @override
  String get equalizerPresetBassBoost => 'Renfort des basses';

  @override
  String get equalizerPresetTrebleBoost => 'Renfort des aigus';

  @override
  String get equalizerPresetVoice => 'Voix';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetJazz => 'Jazz';

  @override
  String get equalizerPresetClassical => 'Classique';

  @override
  String get equalizerPresetElectronic => 'Électronique';

  @override
  String get equalizerPresetLoudness => 'Loudness';

  @override
  String get audioRecorder => 'Enregistreur audio';

  @override
  String get audioCapturedEncrypted => 'Audio enregistré';

  @override
  String get audioMicPermissionRequiredMessage =>
      'L\'autorisation du microphone est requise pour enregistrer de l\'audio.';

  @override
  String get audioRecordingAllowMicrophone => 'Autoriser le microphone';

  @override
  String get audioRecordingStartTooltip => 'Démarrer l\'enregistrement';

  @override
  String get audioRecordingStopTooltip => 'Arrêter l\'enregistrement';

  @override
  String get audioRecordingPauseTooltip => 'Pause';

  @override
  String get audioRecordingResumeTooltip => 'Reprendre';

  @override
  String get audioRecordingDiscardTitle => 'Abandonner l\'enregistrement ?';

  @override
  String get audioRecordingDiscardMessage =>
      'Cet enregistrement non sauvegardé sera définitivement supprimé.';

  @override
  String get skinAreaDashboard => 'Tableau de bord';

  @override
  String get skinAreaDrawer => 'Menu latéral';

  @override
  String get skinSharedPaletteTitle => 'Palette partagée';

  @override
  String get skinPagesTitle => 'Couleurs des pages';

  @override
  String get skinResetPageColors => 'Réinitialiser les couleurs de la page';

  @override
  String get inPlaceEditDone => 'Terminé';

  @override
  String get inPlaceEditTitle => 'Organiser les commandes';

  @override
  String get inPlaceEditHint =>
      'Faites glisser les actions entre les barres ou appuyez pour organiser';

  @override
  String get inPlaceEditTopDock => 'Barre supérieure';

  @override
  String get inPlaceEditBottomDock => 'Barre inférieure';

  @override
  String get inPlaceEditDragToRemove => 'Glisser ici pour retirer';

  @override
  String get inPlaceEditAddToTop => 'Ajouter à la barre supérieure';

  @override
  String get inPlaceEditAddToBottom => 'Ajouter à la barre inférieure';

  @override
  String get inPlaceEditEmptyDock => 'Déposez les actions ici';

  @override
  String get inPlaceEditPlayerSettings => 'Paramètres du lecteur';

  @override
  String get inPlaceEditMoveToMore => 'Déplacer vers le menu Plus';

  @override
  String get inPlaceEditMoveToAdvanced => 'Déplacer vers Paramètres avancés';

  @override
  String get inPlaceEditHideAction => 'Masquer l\'action';

  @override
  String get inPlaceEditHidden => 'Masqué';

  @override
  String get textEditorAutoHideAppBarLabel =>
      'Masquer automatiquement la barre d\'application';

  @override
  String get textEditorCopyToMenuItem => 'Copier vers...';

  @override
  String get textEditorCopyToDialogTitle => 'Copier dans le dossier';

  @override
  String get textEditorCopyHereButton => 'Copier ici';

  @override
  String get textEditorDuplicateMenuItem => 'Créer une copie';

  @override
  String get textEditorCopiedSuccessfully => 'Copié avec succès';

  @override
  String get textEditorSearchFilesHint => 'Filtrer les fichiers…';

  @override
  String get audioRecordingQualityLabel => 'Qualité d\'enregistrement audio';

  @override
  String get audioRecordingQualityVoice => 'Voix';

  @override
  String get audioRecordingQualityStandard => 'Standard';

  @override
  String get audioRecordingQualityHigh => 'Élevée';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · mono';
  }

  @override
  String get audioEditorCompressTitle => 'Taille du fichier';

  @override
  String get audioEditorCompressOriginal => 'Original';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Taille estimée : environ $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Réencode en AAC à un débit plus faible : fichier plus petit, qualité moindre. Les coupes tombent exactement où vous les placez. Les étiquettes et la pochette ne sont pas conservées.';

  @override
  String get entropyStepTitle => 'Ajouter de l’aléatoire';

  @override
  String get entropyIntro =>
      'Faites glisser votre doigt sur le pad avec des tracés variés et imprévisibles. Vos mouvements sont mêlés aux clés de chiffrement et aux sels en plus du générateur aléatoire sécurisé de l\'appareil, sans jamais le remplacer.';

  @override
  String get entropyPadHint => 'Dessinez ici avec le doigt';

  @override
  String get entropyPadSemantics =>
      'Zone d’aléatoire. Faites glisser le doigt dessus pour collecter des mouvements aléatoires.';

  @override
  String entropyProgress(int percent) {
    return 'Collecte de l’aléatoire… $percent %';
  }

  @override
  String get entropyComplete =>
      'Assez d’aléatoire collecté. Continuez à bouger pour en ajouter, ou poursuivez.';

  @override
  String get entropySkippedStatus =>
      'Ignoré. Seul le générateur aléatoire sécurisé de l\'appareil est utilisé. Dessinez sur le pad pour ajouter à nouveau de l\'aléa.';

  @override
  String get entropyPoolLabel => 'Réserve d’aléatoire';

  @override
  String get entropySkip =>
      'Ignorer et utiliser uniquement le générateur de l’appareil';

  @override
  String get entropyReviewLabel => 'Aléatoire';

  @override
  String get entropyReviewUserAdded =>
      'Mouvement tactile + générateur de l’appareil';

  @override
  String get entropyReviewDeviceOnly => 'Générateur de l’appareil uniquement';

  @override
  String get automationCaptureSectionHeader => 'Appareil photo et microphone';

  @override
  String get automationAllowCaptureTitle =>
      'Autoriser la capture photo et micro';

  @override
  String get automationPermissionsSectionHeader => 'Autorisations';

  @override
  String get automationPermissionsIntro =>
      'Ce sont des autorisations Android : elles s\'appliquent donc à toute l\'app, pas seulement à ce coffre. Seules celles que la configuration de ce coffre peut utiliser sont listées, avec leur état.';

  @override
  String get automationPermSetupNeededTitle => 'Configuration requise';

  @override
  String get automationPermAlmostReadyTitle => 'Presque prêt';

  @override
  String get automationPermReadyTitle => 'Prêt';

  @override
  String get automationPermReadyMessage =>
      'Tout ce dont l\'automatisation de ce coffre-fort a besoin est configuré.';

  @override
  String get automationPermGrantButton => 'Accorder';

  @override
  String get automationPermGranted => 'Accordée';

  @override
  String get automationPermTagRequired => 'Requis';

  @override
  String get automationPermTagRecommended => 'Recommandé';

  @override
  String get automationPermTagOptional => 'Facultatif';

  @override
  String get automationPermDeniedMessage =>
      'Autorisation non accordée. Si Android ne redemande pas, activez-la dans les paramètres de l\'app.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'Impossible d\'ouvrir les paramètres de l\'application. Allez dans Paramètres > Applications > VaultExplorer > Autorisations.';

  @override
  String get automationPermBatteryTitle => 'Batterie sans restriction';

  @override
  String get automationPermBatteryDescription =>
      'Permet à l\'automatisation de déverrouiller ce coffre-fort lorsque VaultExplorer est complètement fermé. Sans cela, Android risque de bloquer l\'action.';

  @override
  String get automationPermNotificationsTitle => 'Notifications';

  @override
  String get automationPermNotificationsDescription =>
      'Affiche la progression des importations, exportations et synchronisations, ainsi que l\'indicateur lorsqu\'un enregistrement est en cours.';

  @override
  String get automationPermAllFilesTitle => 'Accès à tous les fichiers';

  @override
  String get automationPermAllFilesDescription =>
      'Permet aux actions d\'importation et d\'exportation d\'utiliser des chemins de fichiers standards comme /storage/emulated/0/…. Inutile pour les liens content://.';

  @override
  String get automationPermCameraTitle => 'Appareil photo';

  @override
  String get automationPermCameraDescription =>
      'Photos et vidéos prises par l\'automatisation.';

  @override
  String get automationPermMicrophoneTitle => 'Microphone';

  @override
  String get automationPermMicrophoneDescription =>
      'Enregistrements audio et son des vidéos. Les captures photo et vidéo le vérifient également.';

  @override
  String get automationPermOverlayDescription =>
      'Nécessaire uniquement si votre application d\'automatisation lance une capture photo ou vidéo par Broadcast sur Android 14+. Inutile si elle cible directement l\'activité de capture.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count autorisations requises manquantes. Certaines actions d\'automatisation échouent tant qu\'elles ne sont pas accordées.',
      one:
          '1 autorisation requise manquante. Certaines actions d\'automatisation échouent tant qu\'elle n\'est pas accordée.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count réglages recommandés sont désactivés. L\'automatisation fonctionne, mais peut être moins fiable.',
      one:
          '1 réglage recommandé est désactivé. L\'automatisation fonctionne, mais peut être moins fiable.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'Réinitialiser la taille au changement de disposition';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Rétablir par défaut le zoom de la liste et les colonnes grille/mosaïque lors d\'un changement de disposition';

  @override
  String get resetVaultThumbnailsTitle =>
      'Réinitialiser tous les coffres sur la valeur par défaut';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Fait suivre à chaque coffre les valeurs par défaut des miniatures ci-dessus, y compris les coffres avec leurs propres paramètres.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count coffres ont leurs propres réglages de miniatures. Leur faire suivre les réglages par défaut ?',
      one:
          '1 coffre a ses propres réglages de miniatures. Lui faire suivre les réglages par défaut ?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coffres suivent maintenant la valeur par défaut',
      one: '1 coffre suit maintenant la valeur par défaut',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Ajuster les coins';

  @override
  String get scanResultTitle => 'Page numérisée';

  @override
  String get scanAutoDetectButton => 'Détection auto';

  @override
  String get scanFullImageButton => 'Image entière';

  @override
  String get scanFilterColor => 'Couleur';

  @override
  String get scanFilterGrayscale => 'Niveaux de gris';

  @override
  String get scanHintSearching => 'Dirigez la caméra vers un document';

  @override
  String get scanHintFound => 'Document détecté';

  @override
  String get scanNoDocumentFound =>
      'Aucun document détecté. Faites glisser les coins pour les ajuster à la page.';

  @override
  String get scanProcessingFailed => 'Impossible de traiter cette page';

  @override
  String get scanDetectingEdges => 'Détection des bords…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Images';

  @override
  String get scanPdfFailed => 'Impossible de créer le PDF';

  @override
  String get settingsSearchHint => 'Rechercher dans les paramètres';

  @override
  String get settingsSearchClear => 'Effacer la recherche';

  @override
  String get settingsSearchNoResults => 'Aucun paramètre correspondant';

  @override
  String get settingsSearchNoResultsHint =>
      'Essayez un autre mot ou vérifiez l\'orthographe.';

  @override
  String get settingsSearchUnavailable =>
      'Cette option n\'apparaît que lorsqu\'un paramètre associé est activé.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Compression de $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'Espace libre insuffisant — $required requis, seulement $available disponible.';
  }

  @override
  String get createArchiveNameLabel => 'Nom de l\'archive';

  @override
  String get createArchiveNameHint => 'archive';

  @override
  String get createArchiveSelectFormatTooltip => 'Sélectionner le format';

  @override
  String get createArchivePasswordLabel => 'Mot de passe (facultatif)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get passphraseStrengthFair => 'Passable';

  @override
  String get createArchiveCompressionLevel => 'Niveau de compression';

  @override
  String get createArchiveSplitVolumes => 'Diviser en volumes';

  @override
  String get createArchiveSplitVolumeNone => 'Aucun';

  @override
  String get createArchiveCustomVolumeSizeLabel =>
      'Taille de volume personnalisée (Mo)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'ex. 50';

  @override
  String get archiveCompressionStoreTitle => 'Stocker (0) — Aucune compression';

  @override
  String get archiveCompressionFastTitle => 'Rapide (1–3) — Rapide';

  @override
  String get archiveCompressionNormalTitle => 'Normal (5) — Équilibré';

  @override
  String get archiveCompressionUltraTitle => 'Ultra (9) — Taille minimale';

  @override
  String get fileAssocDocumentViewer => 'Visionneuse de documents intégrée';

  @override
  String get archiveCompressionMethodLabel => 'Méthode de compression';

  @override
  String get browserTabsEnabledTitle =>
      'Utiliser les onglets du gestionnaire de fichiers';

  @override
  String get browserTabsEnabledSubtitle =>
      'Gardez plusieurs emplacements ouverts et passez de l’un à l’autre.';

  @override
  String get browserTabNew => 'Nouvel onglet';

  @override
  String get browserTabClose => 'Fermer l\'onglet';

  @override
  String get browserTabCloseOthers => 'Fermer les autres onglets';

  @override
  String get browserTabDuplicate => 'Dupliquer l\'onglet';

  @override
  String get browserTabMoveToOtherPane => 'Déplacer vers l\'autre volet';

  @override
  String get browserTabOpenInNewTab => 'Ouvrir dans un nouvel onglet';

  @override
  String browserTabLimitReached(int max) {
    return 'Limite d\'onglets atteinte ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Fermer les onglets à gauche';

  @override
  String get browserTabCloseToRight => 'Fermer les onglets à droite';

  @override
  String get dualPaneEnabledTitle => 'Utiliser le double volet';

  @override
  String get dualPaneEnabledSubtitle =>
      'Affiche deux onglets ouverts côte à côte lorsque l’écran est assez large. Nécessite les onglets du gestionnaire de fichiers.';

  @override
  String get pressBackAgainToExit =>
      'Appuyez à nouveau sur retour pour quitter';

  @override
  String get tabEdgeSwipeLabel => 'Geste de balayage entre onglets';

  @override
  String get tabSwipeBetweenTabsTitle => 'Balayer entre les onglets';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Balayez sur un dossier vers le côté pour passer à l’onglet suivant ou précédent.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'Les onglets ne changent que depuis la barre d’onglets. Les deux gestes ci-dessous fonctionnent alors partout sur l’écran.';

  @override
  String get tabSwipeRightOnFirstTab =>
      'Balayer vers la droite sur le premier onglet';

  @override
  String get tabSwipeRightAnywhere => 'Balayer vers la droite n’importe où';

  @override
  String get tabSwipeLeftOnLastTab =>
      'Balayer vers la gauche sur le dernier onglet';

  @override
  String get tabSwipeLeftAnywhere => 'Balayer vers la gauche n’importe où';

  @override
  String get tabSwipeActionNewTab => 'Ouvrir un nouvel onglet';

  @override
  String get tabSwipeActionOpenDrawer => 'Ouvrir le menu latéral';

  @override
  String get hideSidebarTooltip => 'Masquer le menu latéral';

  @override
  String get showSidebarTooltip => 'Afficher le menu latéral';

  @override
  String get tabSwipeActionLoopFirst => 'Boucler vers le premier onglet';

  @override
  String get tabSwipeActionLoopLast => 'Boucler vers le dernier onglet';

  @override
  String get tabSwipeActionNothing => 'Ne rien faire';

  @override
  String get tabSwipeRightNothingDesc =>
      'Le menu latéral s’ouvre toujours depuis le bord gauche de l’écran et avec le bouton de menu.';

  @override
  String get tabSwipeRightLoopDesc =>
      'Le menu latéral s’ouvre depuis le bord gauche de l’écran ou avec le bouton de menu. Avec un seul onglet, ce balayage l’ouvre à la place.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'Les nouveaux onglets s’ouvrent toujours depuis la barre d’onglets.';

  @override
  String get tabSwipePreviewFirstTab => 'Premier onglet';

  @override
  String get tabSwipePreviewLastTab => 'Dernier onglet';

  @override
  String get appBarAtBottomLabel => 'Afficher la barre supérieure en bas';

  @override
  String get appBarAtBottomDesc =>
      'Déplace la barre supérieure du haut vers le bas de l’écran, où le pouce l’atteint plus facilement.';

  @override
  String get sectionNavigation => 'Navigation';

  @override
  String get predictiveBackAnimationsLabel => 'Animations de retour prédictif';

  @override
  String get predictiveBackAnimationsDesc =>
      'Affiche des aperçus interactifs et des animations lors du retour en arrière.';

  @override
  String get selectByIconLabel => 'Sélectionner en touchant l’icône';

  @override
  String get selectByIconDesc =>
      'Dans la vue en liste, toucher l’icône d’un fichier ou d’un dossier le sélectionne. Désactivé, toucher l’icône ne fait rien.';

  @override
  String get doubleClickToOpenLabel => 'Double-clic pour ouvrir';

  @override
  String get doubleClickToOpenDesc =>
      'Un clic sélectionne un élément et un double-clic l’ouvre, comme dans un gestionnaire de fichiers de bureau. Désactivé, un simple appui ou clic l’ouvre.';

  @override
  String get showFileExtensionsLabel => 'Afficher les extensions de fichier';

  @override
  String get showFileExtensionsDesc =>
      'Affiche l’extension à la fin des noms de fichiers. Les extensions sont toujours affichées pendant une recherche.';

  @override
  String get itemActionsMenuTitle => 'Actions de l’élément';

  @override
  String get itemActionsQuickRowHeader => 'Rangée d’actions rapides';

  @override
  String get itemActionsMenuListHeader => 'Liste du menu';

  @override
  String get itemActionsMoveToQuickRow =>
      'Déplacer vers la rangée d’actions rapides';

  @override
  String get itemActionsMoveToMenuList => 'Déplacer vers la liste du menu';

  @override
  String get skinEditStarted =>
      'L\'éditeur de thème est activé. Utilisez les boutons flottants sur n\'importe quel écran pour choisir une couleur et la modifier.';

  @override
  String get skinEditSaved => 'Thème enregistré';

  @override
  String get skinEditPickTooltip => 'Choisir un élément à recolorer';

  @override
  String get skinEditPickStopTooltip =>
      'Arrêter la sélection et utiliser l\'app normalement';

  @override
  String get skinEditDoneTooltip => 'Enregistrer et fermer l\'éditeur de thème';

  @override
  String get skinEditHint =>
      'Touchez un élément pour changer sa couleur. Touchez à nouveau la pipette pour utiliser l\'app normalement.';

  @override
  String get skinEditLayersTitle => 'Couleurs à cet endroit';

  @override
  String get skinEditAlsoUsedBy => 'La même couleur est aussi utilisée par';

  @override
  String get skinEditClosest =>
      'Aucune correspondance exacte pour cette couleur ; voici la couleur du thème la plus proche.';

  @override
  String get skinEditNoMatch =>
      'Cet endroit n\'utilise pas directement une couleur du thème. Choisissez une couleur dans la liste.';

  @override
  String get skinEditAllColors => 'Toutes les couleurs';

  @override
  String get skinEditBackToEditor => 'Retour à l\'éditeur de couleur';

  @override
  String get skinEditStatusInherited => 'Héritée';

  @override
  String get skinEditReset => 'Réinitialiser';

  @override
  String get skinEditMoreOptions => 'Toutes les couleurs et options';

  @override
  String get skinEditCollapse => 'Réduire le panneau';

  @override
  String get skinEditExpand => 'Développer le panneau';

  @override
  String skinEditPageColors(String page) {
    return 'Couleurs de $page';
  }

  @override
  String get skinEditDockTop => 'Placer le panneau en haut';

  @override
  String get skinEditDockBottom => 'Placer le panneau en bas';

  @override
  String get skinEditEditorIndependent =>
      'L\'éditeur de texte utilise ses propres couleurs ; les changements n\'y apparaîtront qu\'une fois qu\'il suit le thème de l\'app.';

  @override
  String get cameraKeepShootingTooltip =>
      'Continuer à capturer après chaque prise';

  @override
  String get cameraSegmentLengthOff => 'Désactivé';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Diviser l\'enregistrement en parties sauvegardées au fur et à mesure';

  @override
  String get cameraFrameRateAuto => 'Auto';

  @override
  String get cameraSegmentSpaceMessage =>
      'Espace insuffisant dans le coffre. L\'enregistrement s\'est arrêté ; la partie qui n\'a pas pu être enregistrée est conservée pour vérification.';

  @override
  String get audioSegmentedStopTitle => 'Arrêter l\'enregistrement ?';

  @override
  String get audioSegmentedStopMessage =>
      'Les parties enregistrées jusqu\'ici sont déjà dans le coffre. Arrêter maintenant et enregistrer le reste ?';

  @override
  String get audioSegmentedStopAction => 'Arrêter et sauvegarder';

  @override
  String get audioUnsavedPartsTitle =>
      'Certaines parties n\'ont pas été sauvegardées';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties enregistrées n\'ont pas pu être sauvegardées.',
      one: '1 partie enregistrée n\'a pas pu être sauvegardée.',
    );
    return '$_temp0 Libérez de l\'espace et réessayez, ou abandonnez-les.';
  }

  @override
  String get segmentRetrySave => 'Réessayer';

  @override
  String get imageEditorActionAuto => 'Auto';

  @override
  String get imageEditorActionFlip => 'Retourner';

  @override
  String get imageEditorActionRotate => 'Pivoter';

  @override
  String get imageEditorActionColor => 'Couleur';

  @override
  String get imageEditorActionOpacity => 'Opacité';

  @override
  String get imageEditorActionStyle => 'Style';

  @override
  String get imageEditorExportSave => 'Exporter / Enregistrer';

  @override
  String get imageEditorRevertOriginal => 'Rétablir l\'original';

  @override
  String get imageEditorTuneImageToolLabel => 'Retouche d\'image';

  @override
  String get imageEditorLooksToolLabel => 'Styles';

  @override
  String get imageEditorLookCurrent => 'Actuel';

  @override
  String get imageEditorLookPortrait => 'Portrait';

  @override
  String get imageEditorLookDramatic => 'Dramatique';

  @override
  String get imageEditorLookVintage => 'Vintage';

  @override
  String get imageEditorTuneAmbiance => 'Ambiance';

  @override
  String get imageEditorTuneWarmth => 'Chaleur';

  @override
  String get imageEditorTuneShadows => 'Ombres';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'Angle';

  @override
  String get imageEditorTextPlaceholder =>
      'APPUYEZ DEUX FOIS POUR MODIFIER LE TEXTE';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Photo $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Mettre l\'enregistrement en pause';

  @override
  String get cameraResumeRecordingTooltip => 'Reprendre l\'enregistrement';

  @override
  String get cameraSnapshotTooltip =>
      'Prendre une photo pendant l\'enregistrement';

  @override
  String get cameraPauseFailedMessage =>
      'Impossible de mettre en pause ou de reprendre l\'enregistrement';

  @override
  String get floatingPlayerTitle => 'Lecteur vidéo flottant';

  @override
  String get floatingPlayerSubtitle =>
      'En fermant le lecteur, la vidéo continue dans une petite fenêtre déplaçable.';

  @override
  String get keepScreenOnPlaybackTitle =>
      'Garder l’écran allumé pendant la lecture';

  @override
  String get keepScreenOnImagesTitle => 'Garder l’écran allumé pour les images';

  @override
  String get keepScreenOnImagesIdleTitle =>
      'Arrêter après ce temps sans toucher l’écran';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'L’écran reste allumé tant qu’une image est ouverte : un verrouillage qui attend l’extinction de l’écran ne se déclenchera pas';

  @override
  String get floatingPlayerExpandTooltip => 'Agrandir';

  @override
  String get floatingPlayerAudioOnly => 'Audio uniquement';

  @override
  String get masterLockTitle => 'Verrouillage principal';

  @override
  String get masterLockInactiveSubtitle =>
      'Exiger un mot de passe, un code PIN ou un schéma pour ouvrir l\'application';

  @override
  String get masterLockChooseTitle =>
      'Choisissez comment verrouiller l\'application';

  @override
  String get masterLockBackupTitle => 'Ajouter un déverrouillage de secours';

  @override
  String get masterLockBackupMessage =>
      'Le déverrouillage biométrique nécessite un mot de passe, un PIN ou un schéma en secours. Configurez-en un aussi.';

  @override
  String get masterCredentialPassword => 'Mot de passe';

  @override
  String get masterCredentialPattern => 'Schéma';

  @override
  String get masterCredentialSet => 'Défini';

  @override
  String get masterCredentialNotSet => 'Non défini';

  @override
  String get duressMasterLockRequired =>
      'Un verrouillage principal doit être activé dans Sécurité avant de pouvoir configurer la contrainte.';

  @override
  String get skinTokenGroupSurface => 'Surfaces';

  @override
  String get skinTokenGroupContent => 'Texte et icônes';

  @override
  String get skinTokenGroupBorder => 'Bordures';

  @override
  String get skinTokenGroupChrome => 'Barre supérieure';

  @override
  String get skinTokenGroupAction => 'Boutons';

  @override
  String get skinTokenGroupControl => 'Interrupteurs et curseurs';

  @override
  String get skinTokenGroupChoice => 'Puces et segments';

  @override
  String get skinTokenGroupSelection => 'Éléments sélectionnés';

  @override
  String get skinTokenGroupOverlay => 'Menus, dialogues et volets';

  @override
  String get skinTokenGroupFloating => 'Éléments flottants';

  @override
  String get skinTokenSurfacePage => 'Arrière-plan de la page';

  @override
  String get skinTokenSurfaceCard => 'Cartes et lignes';

  @override
  String get skinTokenSurfaceCardActive => 'Carte active';

  @override
  String get skinTokenSurfaceTile => 'Tuiles et vignettes';

  @override
  String get skinTokenSurfaceField => 'Champs de saisie';

  @override
  String get skinTokenContentPrimary => 'Texte principal';

  @override
  String get skinTokenContentSecondary => 'Texte secondaire';

  @override
  String get skinTokenContentIcon => 'Icônes';

  @override
  String get skinTokenBorderDivider => 'Séparateurs';

  @override
  String get skinTokenBorderOutline => 'Contours';

  @override
  String get skinTokenBorderFocus => 'Anneau de focus';

  @override
  String get skinTokenChromeOnTopBar =>
      'Texte et icônes de la barre supérieure';

  @override
  String get skinTokenActionPrimary => 'Boutons pleins';

  @override
  String get skinTokenActionOnPrimary => 'Libellé de bouton plein';

  @override
  String get skinTokenActionTonal => 'Boutons surélevés';

  @override
  String get skinTokenActionOnTonal => 'Libellé de bouton surélevé';

  @override
  String get skinTokenActionText => 'Boutons texte et avec contour';

  @override
  String get skinTokenControlActive => 'Contrôle à l\'état activé';

  @override
  String get skinTokenControlOnActive => 'Curseur d\'interrupteur et coche';

  @override
  String get skinTokenControlTrack => 'Piste de contrôle';

  @override
  String get skinTokenControlInactive => 'Contrôle à l\'état désactivé';

  @override
  String get skinTokenChoiceBackground => 'Puce';

  @override
  String get skinTokenChoiceSelected => 'Puce sélectionnée';

  @override
  String get skinTokenChoiceOnSelected => 'Libellé de puce sélectionnée';

  @override
  String get skinTokenChoiceBorder => 'Bordure de puce';

  @override
  String get skinTokenSelectionFill => 'Ligne sélectionnée';

  @override
  String get skinTokenSelectionOn => 'Texte et icônes de la ligne sélectionnée';

  @override
  String get skinTokenOverlayMenu => 'Menus';

  @override
  String get skinTokenOverlayOnMenu => 'Texte du menu';

  @override
  String get skinTokenOverlayDialog => 'Boîtes de dialogue';

  @override
  String get skinTokenOverlayOnDialog => 'Titre du dialogue';

  @override
  String get skinTokenOverlaySheet => 'Volets inférieurs';

  @override
  String get skinTokenOverlayOnSheet => 'Texte du volet inférieur';

  @override
  String get skinTokenOverlayScrim => 'Assombrissement d\'arrière-plan';

  @override
  String get skinTokenFloatingFab => 'Bouton rond d\'ajout';

  @override
  String get skinTokenFloatingOnFab => 'Icône du bouton rond d\'ajout';

  @override
  String get skinTokenFloatingToast => 'Bulle de notification';

  @override
  String get skinTokenFloatingOnToast => 'Texte de la bulle de notification';

  @override
  String get skinTokenFloatingTooltip => 'Infobulles';

  @override
  String get skinTokenFloatingOnTooltip => 'Texte d\'infobulle';

  @override
  String get skinTokenGroupAccent => 'Couleurs d\'accentuation';

  @override
  String get skinTokenGroupStatus => 'État et erreurs';

  @override
  String get skinTokenSurfacePanel => 'Panneaux';

  @override
  String get skinTokenChromeBar => 'Barres et onglets';

  @override
  String get skinTokenAccentPrimary => 'Accentuation';

  @override
  String get skinTokenAccentSecondary => 'Accentuation secondaire';

  @override
  String get skinTokenAccentTertiary => 'Accentuation tertiaire';

  @override
  String get skinTokenAccentTertiaryContainer =>
      'Remplissage d\'accentuation tertiaire';

  @override
  String get skinTokenAccentOnTertiaryContainer =>
      'Texte sur remplissage d\'accentuation tertiaire';

  @override
  String get skinTokenStatusDanger => 'Erreurs et suppression';

  @override
  String get skinTokenStatusOnDanger => 'Texte sur couleur d\'erreur';

  @override
  String get skinTokenStatusDangerContainer =>
      'Remplissage de message d\'erreur';

  @override
  String get skinTokenStatusOnDangerContainer => 'Texte de message d\'erreur';

  @override
  String get skinTokenStatusInfo => 'Remplissage de message d\'information';

  @override
  String get skinTokenStatusOnInfo => 'Texte de message d\'information';

  @override
  String get bookReaderOpenFailed => 'Impossible d\'ouvrir ce livre';

  @override
  String get comicNoPages => 'Aucune image trouvée dans cette bande dessinée';

  @override
  String get comicPageLoadFailed => 'Impossible de charger cette page';

  @override
  String get comicReadingDirectionRtl => 'Lecture de droite à gauche';

  @override
  String get comicReadingDirectionLtr => 'Lecture de gauche à droite';

  @override
  String get epubTextSize => 'Taille du texte';

  @override
  String get epubThemeOriginal => 'Original';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Chapitre $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Paramètres du lecteur';

  @override
  String get bookReaderTextSection => 'Texte';

  @override
  String get bookReaderReadingModeTitle => 'Mode de lecture';

  @override
  String get bookReaderPageFlippingLabel => 'Changement de page';

  @override
  String get bookReaderColorModeLabel => 'Mode de couleur';

  @override
  String get bookReaderTextDirectionLabel => 'Sens du texte';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'Deux pages en paysage';

  @override
  String get bookReaderPageMarginsLabel => 'Marges de page';

  @override
  String get bookReaderFontFaceLabel => 'Police';

  @override
  String get bookReaderFontPublisherDefault => 'Par défaut de l’éditeur';

  @override
  String get bookReaderFontSerif => 'Avec empattement';

  @override
  String get bookReaderFontSansSerif => 'Sans empattement';

  @override
  String get bookReaderFontMonospace => 'À chasse fixe';

  @override
  String get bookReaderFontWeightLabel => 'Épaisseur de police';

  @override
  String get bookReaderLineSpacingLabel => 'Interligne';

  @override
  String get bookReaderTextAlignmentLabel => 'Alignement du texte';

  @override
  String get bookReaderTextAlignLeft => 'À gauche';

  @override
  String get bookReaderTextAlignJustified => 'Justifié';

  @override
  String get bookReaderTextAlignCenter => 'Centré';

  @override
  String get bookReaderTextAlignRight => 'À droite';

  @override
  String get comicReaderModeSinglePage => 'Page simple';

  @override
  String get comicReaderModeTwoPageSpread => 'Double page';

  @override
  String get vaultSyncBrowseAllButton => 'Parcourir tous les éléments';

  @override
  String get vaultSyncExplorerTitle => 'Parcourir les deux stockages';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Rien à afficher';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'Aucun élément de ce dossier ne correspond à ce filtre.';

  @override
  String get vaultSyncExplorerLoadFailedTitle =>
      'Impossible de lire ce dossier';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'L\'un des deux stockages n\'a pas pu être listé. Vérifiez que les deux sont déverrouillés et connectés, puis réessayez.';

  @override
  String get vaultSyncFilterAll => 'Tous';

  @override
  String get vaultSyncFilterDifferences => 'Différences';

  @override
  String get vaultSyncFilterNewer => 'Copie plus récente';

  @override
  String get vaultSyncFilterConflicts => 'Vérification nécessaire';

  @override
  String get vaultSyncFilterDeletions => 'Suppressions';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'Aucun élément ne correspond à ce filtre.';

  @override
  String get vaultSyncSortTooltip => 'Trier';

  @override
  String get vaultSyncSortPath => 'Chemin';

  @override
  String get vaultSyncSortSize => 'Plus volumineux d\'abord';

  @override
  String get vaultSyncSortModified => 'Plus récents d\'abord';

  @override
  String get vaultSyncSortStatus => 'Statut';

  @override
  String get vaultSyncStatusInSync => 'Synchronisé';

  @override
  String get vaultSyncStatusFolder => 'Dossier';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suppressions',
      one: '1 suppression',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer définitivement $count éléments ? Irréversible.',
      one: 'Supprimer définitivement 1 élément ? Irréversible.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'Les résultats peuvent être périmés après une suppression. Comparez à nouveau pour actualiser.';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count sélectionné(s)';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Ouvrir la copie dans $side';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Ouvrir le dossier';

  @override
  String get vaultSyncShowInFolderAction => 'Afficher dans le dossier';

  @override
  String get vaultSyncDeleteFromBothAction => 'Supprimer des deux stockages';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left et $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Supprime définitivement ces éléments de $where, contenu des dossiers inclus. Irréversible.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments supprimés',
      one: '1 élément supprimé',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return '$deleted supprimé(s), mais $failed n\'ont pas pu être supprimés';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Copié';

  @override
  String get vaultSyncCopyFailedMessage =>
      'Certains éléments n\'ont pas pu être copiés. Consultez la liste des transferts pour les détails.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'Impossible d\'ouvrir $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'Absent de ce stockage';

  @override
  String get vaultSyncDetailsFolder => 'Dossier';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Plus récent dans $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count uniquement dans $storage';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count plus récents dans $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Dossier — uniquement dans $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'Copie à sens unique';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Copie les fichiers nouveaux et modifiés dans le sens indiqué ; la source reste inchangée.';

  @override
  String get vaultSyncDirectionMirror => 'Synchronisation miroir';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Remplace la destination par une copie exacte ; les éléments présents uniquement dans la destination sont supprimés.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Copier → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Copier vers $storage maintenant';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Supprimer de $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Supprimer de $storage lors de la synchronisation';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Uniquement dans $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Choisir le premier stockage';

  @override
  String get vaultSyncChooseSecondStorage => 'Choisir le second stockage';

  @override
  String get vaultSyncChangeButton => 'Modifier';

  @override
  String get vaultSyncChooseButton => 'Choisir';

  @override
  String get vaultSyncChooseStorageTitle => 'Choisir un stockage';

  @override
  String get vaultSyncChooseStorageHint =>
      'Choisissez d\'abord un stockage, puis le dossier à comparer à l\'intérieur.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Actuel';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Dossier dans $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Direction';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Supprime des fichiers';

  @override
  String get vaultSyncDirectionSourceLabel => 'Source';

  @override
  String get vaultSyncDirectionTargetLabel => 'Destination';

  @override
  String get vaultSyncDirectionSwapButton => 'Inverser';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'Recommandé';

  @override
  String get categoriesSectionTitle => 'Catégories';

  @override
  String get categoryShortcutsTitle => 'Raccourcis de catégories';

  @override
  String get categoryShortcutsEnable => 'Afficher les raccourcis de catégories';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Images, vidéos, fichiers audio et documents de tous vos stockages, dans le volet latéral';

  @override
  String get categoryShortcutsRestore => 'Restaurer les raccourcis par défaut';

  @override
  String get categorySourceAll => 'Tous les stockages';

  @override
  String get categorySourceTooltip => 'Choisir la source';

  @override
  String get categoryFolderStructure =>
      'Afficher la structure de dossiers originale';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Analyse en cours… $count dossiers vérifiés',
      one: 'Analyse en cours… 1 dossier vérifié',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'Rien n\'a été trouvé dans cette catégorie';

  @override
  String get categoryNoVaultsUnlocked =>
      'Aucun coffre-fort n\'est déverrouillé';

  @override
  String get categoryScanLimitReached =>
      'Les résultats peuvent être incomplets — l\'analyse a atteint sa limite.';

  @override
  String get categoryShareOneSource =>
      'Choisissez des fichiers d\'un seul stockage à la fois pour les partager.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers prêts à coller',
      one: '1 fichier prêt à coller',
    );
    return '$_temp0 — ouvrez un dossier pour coller';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'Conserver l\'index des catégories dans les coffres-forts';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Enregistré chiffré dans le dossier de configuration de chaque coffre à l\'ouverture d\'une catégorie, pour que les fichiers apparaissent instantanément la fois suivante. Rien n\'est enregistré sur votre téléphone.';

  @override
  String get categoryIndexClear => 'Effacer les index de catégories';

  @override
  String get categoryIndexClearSubtitle =>
      'Supprime l’index de chaque coffre-fort déverrouillé';

  @override
  String get categoryIndexCleared => 'Index de catégories effacés';

  @override
  String get lockFlushRefusedTitle => 'Impossible d\'écrire sur l\'appareil';

  @override
  String lockFlushRefusedMessage(String name) {
    return '$name n\'a pas été verrouillé car l\'appareil n\'a pas accepté les dernières modifications. Elles attendent toujours dans l\'application. Vérifiez la connexion et réessayez, ou verrouillez quand même et abandonnez-les.';
  }

  @override
  String get lockAnywayButton => 'Verrouiller quand même';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées ne sont pas affichées',
      one: '1 entrée n’est pas affichée',
      zero: 'Aucune entrée n’est affichée',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Détails';

  @override
  String get vaultListingSymbolicLinksTitle => 'Raccourcis';

  @override
  String get vaultListingSymbolicLinksNote =>
      'Les raccourcis ouvrent leur cible au toucher. Les cibles relatives restent dans ce coffre ; les cibles absolues ou rompues ne peuvent pas être ouvertes.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Entrées non affichées';

  @override
  String get vaultListingHiddenEntriesBody =>
      'Ces entrées existent dans le coffre, mais n’ont pas pu être répertoriées. Cela arrive le plus souvent lorsqu’une application de synchronisation crée des copies en conflit (par exemple « name (1) ») ou qu’un envoi n’est pas terminé. Cryptomator sur un ordinateur permet de résoudre les copies en conflit. Rien n’a été modifié ni supprimé ici.';

  @override
  String get vaultListingTargetUnreadable => '(cible illisible)';

  @override
  String get vaultListingLinkTargetCopied => 'Cible du lien copiée';

  @override
  String get galleryFilterTooltip => 'Filtrer';

  @override
  String get galleryFilterMenuOpen => 'Filtrer…';

  @override
  String get galleryFilterClearAll => 'Effacer les filtres';

  @override
  String get galleryFilterClear => 'Effacer';

  @override
  String get galleryFilterMatchAny => 'Au moins un';

  @override
  String get galleryFilterMatchAll => 'Tous';

  @override
  String get galleryFoldersMenu => 'Dossiers de la galerie';

  @override
  String get galleryFoldersHint =>
      'Choisissez les dossiers analysés par la galerie (sous-dossiers inclus). Sans sélection, tout le stockage est analysé.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$shown sur $total affichés';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Total : $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Lecture des détails des photos : $done sur $total. Les étiquettes, lieux et appareils apparaissent au fur et à mesure.';
  }

  @override
  String get galleryFilterSearchHint =>
      'Rechercher des étiquettes, lieux, appareils, dossiers…';

  @override
  String get galleryFilterTapHint =>
      'Appuyez pour n’afficher que cela, appui long pour masquer.';

  @override
  String get galleryFilterGroupBy => 'Regrouper par';

  @override
  String galleryFilterShowAll(int count) {
    return 'Tout ($count)';
  }

  @override
  String get galleryFilterShowFewer => 'Moins';

  @override
  String get galleryGroupNone => 'Aucun';

  @override
  String get galleryGroupDay => 'Jour';

  @override
  String get galleryGroupMonth => 'Mois';

  @override
  String get galleryGroupYear => 'Année';

  @override
  String get galleryGroupFolder => 'Dossier';

  @override
  String get galleryGroupType => 'Type';

  @override
  String get galleryGroupPlace => 'Lieu';

  @override
  String get galleryGroupCamera => 'Appareil';

  @override
  String get galleryFilterSectionType => 'Type';

  @override
  String get galleryFilterSectionTags => 'Étiquettes';

  @override
  String get galleryFilterSectionPlaces => 'Lieux';

  @override
  String get galleryFilterSectionCameras => 'Appareils photo';

  @override
  String get galleryFilterSectionRating => 'Note';

  @override
  String get galleryFilterSectionSize => 'Taille du fichier';

  @override
  String get galleryFilterSectionFolders => 'Dossiers';

  @override
  String get galleryFilterSectionMissing => 'Manquant';

  @override
  String get galleryTypePhotos => 'Photos';

  @override
  String get galleryTypeVideos => 'Vidéos';

  @override
  String get galleryTypeAnimated => 'Animés';

  @override
  String get galleryOrientationLandscape => 'Paysage';

  @override
  String get galleryOrientationPortrait => 'Portrait';

  @override
  String get galleryOrientationSquare => 'Carré';

  @override
  String get gallerySizeSmall => 'Moins de 1 Mo';

  @override
  String get gallerySizeMedium => '1 – 10 Mo';

  @override
  String get gallerySizeLarge => 'Plus de 10 Mo';

  @override
  String get galleryMissingLocation => 'Sans lieu';

  @override
  String get galleryMissingTags => 'Sans étiquettes';

  @override
  String get galleryMissingCamera => 'Sans infos d’appareil';

  @override
  String get galleryMissingDateTaken => 'Sans date de prise de vue';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Ville la plus proche, à moins de $km km';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'Aucune ville à moins de $km km : regroupé par coordonnées';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Sauvegarder les fichiers de clé au déverrouillage';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Conserve une copie de masterkey.cryptomator et de vault.cryptomator à côté des originaux, comme Cryptomator sur ordinateur. S’applique dès le prochain déverrouillage. Les sessions en lecture seule n’écrivent jamais.';

  @override
  String get cryptomatorUpgradeTitle => 'Mettre à niveau le format du coffre';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'Ce coffre utilise l’ancien format 7.';

  @override
  String get cryptomatorUpgradeLockFirst =>
      'Verrouillez le coffre pour le mettre à niveau';

  @override
  String get cryptomatorUpgradeWarning =>
      'La mise à niveau convertit ce coffre au format 8. Elle est irréversible, et les versions de Cryptomator antérieures à la 1.6 ne pourront plus ouvrir le coffre ensuite.\n\nUne copie du fichier de clé actuel est conservée sous le nom masterkey.cryptomator.<id>.bkup. Si une autre application synchronise ce coffre, laissez-la d’abord terminer la synchronisation.';

  @override
  String get cryptomatorUpgradeConfirm => 'Je comprends que c’est irréversible';

  @override
  String get cryptomatorUpgradeAction => 'Mettre à niveau';

  @override
  String get cryptomatorUpgradedMessage => 'Coffre mis à niveau au format 8';

  @override
  String get cryptomatorUpgradeUnlockedError => 'Verrouillez d’abord le coffre';

  @override
  String get cryptomatorConfigMissingWarning =>
      'vault.cryptomator est manquant. Si une autre app synchronise ce coffre, attendez la fin, puis réessayez. Ne mettez pas à niveau.';

  @override
  String get cryptomatorUpgradeFailedMessage =>
      'Impossible de mettre à niveau le coffre';

  @override
  String get newSymbolicLinkTitle => 'Nouveau lien symbolique';

  @override
  String get symbolicLinkNameHint => 'Nom du lien';

  @override
  String get symbolicLinkTargetHint => 'Pointe vers';

  @override
  String get symbolicLinkTargetHelper =>
      'Stocké tel quel. Les cibles relatives sont résolues dans ce coffre à l\'ouverture ; les cibles absolues ne sont pas suivies.';

  @override
  String get symbolicLinkTargetTooLong =>
      'La cible est trop longue (32 767 octets maximum)';

  @override
  String get symbolicLinkTargetInvalid =>
      'La cible ne peut pas contenir de caractère nul';

  @override
  String get symbolicLinkNameTaken =>
      'Un fichier, un dossier ou un lien portant ce nom existe déjà';

  @override
  String get deleteSymbolicLinkTitle => 'Supprimer le lien symbolique ?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'Supprimer le lien « $name » ? Seul le lien est supprimé, pas sa cible.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Renommer le lien symbolique';

  @override
  String get symbolicLinkBrowseTarget => 'Parcourir le coffre';

  @override
  String get symbolicLinkSelectTargetTitle => 'Choisir la cible du raccourci';

  @override
  String get symbolicLinkSelectThisFolder => 'Sélectionner ce dossier';

  @override
  String get symbolicLinkPickerLoadError => 'Impossible de charger ce dossier';

  @override
  String get shortcutBadge => 'Raccourci';

  @override
  String get emptyFolder => 'Ce dossier est vide';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Utilisez un chemin relatif à l\'intérieur de ce conteneur. La cible peut être absente ; renommer ou supprimer le lien ne la modifie pas.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'La cible doit être un chemin relatif qui reste dans ce conteneur.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'Impossible de construire une cible relative à partir d’ici. Saisissez la cible à la place.';

  @override
  String get editMetadataAction => 'Modifier les métadonnées';

  @override
  String get editTagsAction => 'Modifier les tags';

  @override
  String get editDateTimeAction => 'Modifier la date et l’heure';

  @override
  String get removeMetadataAction => 'Supprimer les métadonnées';

  @override
  String get metadataFormatsNote =>
      'Les étiquettes, dates et suppressions sont écrites dans les images JPEG, PNG et WebP, et les dates dans les HEIC. Les autres fichiers reçoivent seulement une nouvelle date de modification.';

  @override
  String get metadataReadOnlyMessage => 'Ce coffre est en lecture seule';

  @override
  String get tagsAddHint => 'Ajouter des tags, séparés par des virgules';

  @override
  String get tagsNoneYet => 'Aucun tag';

  @override
  String get dateModeSet => 'Définir';

  @override
  String get dateModeShift => 'Décaler';

  @override
  String get dateModeFromModified => 'D’après la date de modification';

  @override
  String get dateModeFromName => 'D’après le nom du fichier';

  @override
  String get dateShiftLater => 'Plus tard';

  @override
  String get dateShiftEarlier => 'Plus tôt';

  @override
  String get dateDaysLabel => 'Jours';

  @override
  String get dateHoursLabel => 'Heures';

  @override
  String get dateMinutesLabel => 'Minutes';

  @override
  String get dateAlsoSetModified =>
      'Définir aussi la date de modification du fichier';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched noms de fichier sur $total contiennent une date';
  }

  @override
  String get stripExifLabel => 'Exif (appareil, date, lieu)';

  @override
  String get stripXmpLabel => 'XMP (tags, note, données d’édition)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (légendes, crédits)';

  @override
  String get stripCommentsLabel => 'Commentaires';

  @override
  String get stripIccLabel =>
      'Profil colorimétrique (peut changer les couleurs)';

  @override
  String get stripKeepOrientationLabel => 'Conserver l’orientation';

  @override
  String get stripKeepOrientationDesc =>
      'Sans cela, les photos prises en travers peuvent apparaître pivotées';

  @override
  String get stripWarning =>
      'Cela réécrit les fichiers et ne peut pas être annulé.';

  @override
  String metadataProgress(int done, int total) {
    return 'Mise à jour de $done sur $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers mis à jour',
      one: '1 fichier mis à jour',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Rien à modifier';

  @override
  String metadataResultSkipped(int count) {
    return '$count ignorés (non pris en charge)';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count en échec';
  }

  @override
  String get showNoMediaFoldersLabel => 'Afficher les dossiers .nomedia';

  @override
  String get showNoMediaFoldersDesc =>
      'Inclure les dossiers marqués .nomedia, que les apps de galerie ignorent normalement';

  @override
  String get motionPhotoCopyNote =>
      'La copie modifiée est une image fixe. Le fichier d\'origine, ses métadonnées EXIF et toute vidéo intégrée restent inchangés.';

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
      'Supprime les détails de photos enregistrés. L\'index est reconstruit au fil de la navigation.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Supprime les détails de pistes enregistrés. Le Mode musique reconstruit l\'index à sa prochaine ouverture.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'Copie du stockage de l\'app effacée. Ouvrez le coffre avec accès en écriture pour effacer la copie de l\'index qu\'il contient.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Supprime les miniatures en cache du Stockage local. Elles sont recréées lorsque vous parcourez les médias.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Format détecté : $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Le fichier semble non chiffré ; cet outil nécessite un conteneur chiffré';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'Détection automatique impossible ; VeraCrypt est supposé';

  @override
  String get vcToolsManualFormat => 'Définir manuellement';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'Espace libre insuffisant sur l’appareil pour cette taille.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'Nouvelle taille : $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'Nouvelle taille : $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'Taille du fichier';

  @override
  String get vcToolsCurrentSize => 'Taille actuelle';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Espace libre sur l’appareil : $size';
  }

  @override
  String get vcToolsSetExactTotalInstead =>
      'Définir plutôt la taille totale exacte';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'Pour une image disque (VHD/VHDX), saisissez la nouvelle taille totale du disque virtuel, et non la taille du fichier.';

  @override
  String get vcToolsNewTotalSize => 'Nouvelle taille totale';

  @override
  String get vcToolsAddSize => 'Ajouter';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Doubler';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'La nouvelle taille doit être supérieure à la taille actuelle.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'Espace libre insuffisant sur l’appareil.';

  @override
  String get vcToolsContainerSectionHeader => 'Conteneur';

  @override
  String get vcToolsCredentialsSectionHeader => 'Identifiants';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Options du volume';

  @override
  String get vcToolsDetectingFormat => 'Détection en cours…';

  @override
  String get indexesAndThumbnailsTitle => 'Index et miniatures';

  @override
  String get resetFileManagerSettingsTitle =>
      'Réinitialiser les paramètres du gestionnaire de fichiers ?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Rétablit toutes les options de cet écran par défaut, y compris onglets, disposition, barre d\'outils, grille, miniatures, visionneuse et thème. Les fichiers, favoris et choix par dossier ne changent pas.';

  @override
  String get dropImportOverlayLabel => 'Déposez pour importer dans ce dossier';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments déposés ne peuvent pas être importés',
      one: '1 élément déposé ne peut pas être importé',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Déposez un conteneur ou un dossier de coffre pour l’ajouter';

  @override
  String get dropVaultUnsupported =>
      'Déposez des fichiers de conteneur ou un seul dossier de coffre.';

  @override
  String get pathFieldHint => 'Saisissez un chemin';

  @override
  String get editPathTooltip => 'Modifier le chemin';

  @override
  String get goToPathTooltip => 'Aller';

  @override
  String get pathOutsideStorage => 'Ce chemin est en dehors de ce stockage';

  @override
  String pathNotFound(String path) {
    return 'Chemin introuvable : $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'Ouvrir dans une nouvelle fenêtre';

  @override
  String get storageLocationLabel => 'Emplacement de stockage';

  @override
  String get storageLocationPicked => 'Choisir un emplacement';

  @override
  String get storageLocationAppStorage => 'Stockage de l\'application';

  @override
  String get appStorageCreateNote =>
      'Conservé dans le stockage privé de l\'app, accessible à elle seule. Désinstaller l\'app ou effacer ses données le supprime ; sauvegardez donc tout ce qui est important.';

  @override
  String get vaultNameLabel => 'Nom du coffre';

  @override
  String get vaultNameRequired => 'Le nom du coffre est obligatoire';

  @override
  String get moveToAppStorageTile =>
      'Déplacer vers le stockage de l\'application';

  @override
  String get moveToAppStorageSubtitle =>
      'Conserver ce coffre dans le stockage privé de l\'application';

  @override
  String get moveOutOfAppStorageTile => 'Sortir du stockage de l\'application';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Enregistrer ce coffre à l\'emplacement de votre choix';

  @override
  String get relocateSaveChangesFirst =>
      'Enregistrez ou annulez vos modifications avant de déplacer le coffre.';

  @override
  String get relocateToAppStorageTitle =>
      'Déplacer vers le stockage de l\'application ?';

  @override
  String get relocateToAppStorageBody =>
      'Le coffre est copié dans le stockage privé de l\'app et vérifié octet par octet avant toute autre étape. Votre mot de passe enregistré et vos paramètres le suivent.';

  @override
  String get relocateFromAppStorageTitle =>
      'Sortir du stockage de l\'application ?';

  @override
  String get relocateFromAppStorageBody =>
      'Vous choisissez où enregistrer le coffre. Il y est copié et vérifié octet par octet avant toute autre étape. Votre mot de passe enregistré et vos paramètres le suivent.';

  @override
  String get appStorageRiskNote =>
      'Les coffres du stockage de l\'app sont supprimés si vous désinstallez l\'app, effacez ses données ou lancez l\'effacement d\'urgence. Sauvegardez tout ce qui est important.';

  @override
  String get relocateDeleteOriginal =>
      'Supprimer l\'original une fois la copie vérifiée';

  @override
  String get relocatePhaseCopying => 'Copie et vérification du coffre…';

  @override
  String get relocatePhaseSwitching => 'Passage au nouvel emplacement…';

  @override
  String get relocatePhaseFinishing => 'Finalisation…';

  @override
  String get relocatedToAppStorage =>
      'Coffre déplacé vers le stockage de l\'application.';

  @override
  String get relocatedFromAppStorage =>
      'Coffre sorti du stockage de l\'application.';

  @override
  String get relocateNoteBiometricsDropped =>
      'Le déverrouillage biométrique n\'a pas pu être transféré. Déverrouillez avec le mot de passe et reconfigurez la biométrie.';

  @override
  String get relocateNoteAutomationReset =>
      'L\'accès à l\'automatisation a été réinitialisé pour ce coffre. Réactivez-le dans ses paramètres d\'automatisation.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'L\'original n\'a pas pu être supprimé et reste à son ancien emplacement. Vous pouvez le supprimer vous-même.';

  @override
  String get relocateErrorUnlocked =>
      'Verrouillez le coffre avant de le déplacer.';

  @override
  String get relocateErrorUnsupported =>
      'Ce type de coffre ne peut pas être déplacé.';

  @override
  String get relocateErrorSplit =>
      'Les conteneurs fractionnés ne peuvent pas être déplacés. Réunissez d\'abord les parties.';

  @override
  String get relocateErrorNotVaultFolder =>
      'Ce dossier ne contient pas le fichier de configuration d\'un coffre.';

  @override
  String get relocateErrorVerifyFailed =>
      'La copie ne correspondait pas à l\'original et a été supprimée. Rien n\'a changé.';

  @override
  String get relocateErrorSwitchFailed =>
      'La copie a été créée, mais l\'app n\'a pas pu basculer dessus et l\'a donc supprimée. Rien n\'a changé.';

  @override
  String relocateErrorGeneric(String details) {
    return 'Impossible de déplacer le coffre. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'Supprimer ce coffre ?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '« $name » est stocké dans l\'app ; le retirer le supprime donc définitivement. Il n\'existe aucune autre copie, sauf si vous avez fait une sauvegarde.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Le sortir à la place';

  @override
  String get deleteAppStorageVaultFailed =>
      'Impossible de supprimer le coffre.';

  @override
  String get dateModeToModified =>
      'Modification d’après la date de prise de vue';

  @override
  String get dateToModifiedNote =>
      'Définit la date de modification de chaque fichier sur sa date de prise de vue. Les fichiers sans date de prise de vue sont ignorés. Les fichiers eux-mêmes ne sont pas modifiés.';

  @override
  String get dashboardColumnFree => 'Espace libre';

  @override
  String get dashboardColumnUsage => 'Utilisé';

  @override
  String get newTabBehaviorLabel => 'À l\'ouverture d\'un nouvel onglet';

  @override
  String get newTabBehaviorDuplicate => 'Dupliquer l\'onglet actuel';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Ouvre une copie de l\'onglet au premier plan, au même endroit.';

  @override
  String get newTabBehaviorPrompt => 'Demander où ouvrir';

  @override
  String get newTabBehaviorPromptDesc =>
      'Affiche une liste d\'emplacements disponibles à choisir.';

  @override
  String get newTabBehaviorSpecificStorage => 'Ouvrir un emplacement précis';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Ouvre toujours l\'emplacement choisi ci-dessous. S\'il est impossible à ouvrir, une question vous est posée.';

  @override
  String get newTabStorageLabel => 'Emplacement des nouveaux onglets';

  @override
  String get newTabStorageUnavailable => 'Emplacement indisponible';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Ouvert en lecture seule, car Android a seulement accordé l’accès en lecture à ce fichier.';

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
      'Certains lecteurs sont listés mais ne peuvent pas être ouverts. La lecture directe d\'un disque nécessite root ou le groupe « disk » sous Linux, ou les droits d\'administrateur sous Windows.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent % terminé';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb $items de $source vers $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb $items de $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb $items vers $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Vitesse : $speed/s';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Temps restant : $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Éléments restants : $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Éléments restants : $count';
  }

  @override
  String get drawerArrangeTitle => 'Réorganiser le menu latéral';

  @override
  String get drawerArrangeRestore => 'Rétablir l\'ordre par défaut';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Choisissez l\'ordre des coffres, favoris, stockage et catégories';

  @override
  String get backgroundRecordingVideoLabel => 'Enregistrement vidéo en cours';

  @override
  String get backgroundRecordingAudioLabel => 'Enregistrement audio en cours';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Continuer l\'enregistrement en arrière-plan';

  @override
  String get backgroundRecordingReturnLabel => 'Retour à l\'enregistreur';

  @override
  String get backgroundRecordingBusyMessage =>
      'Un enregistrement est déjà en cours. Arrêtez-le avant d\'en démarrer un autre.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'Personnaliser l’accueil';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Afficher, masquer et réorganiser les sections de la page d’accueil';

  @override
  String get homeArrangeRestore => 'Rétablir les valeurs par défaut';

  @override
  String get homeAllSectionsHiddenTitle => 'Rien n’est affiché sur l’accueil';

  @override
  String get homeAllSectionsHiddenMessage =>
      'Toutes les sections sont masquées. Personnalisez l\'accueil ici ou par un appui long sur Accueil dans le menu latéral.';

  @override
  String get homeBookmarksEmptyMessage => 'Aucun signet pour l’instant';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'Échec du chargement du PDF dans le bac à sable sécurisé. Le document ne peut pas être affiché.';

  @override
  String get pdfViewerRendererCrashed =>
      'Le moteur de rendu PDF s\'est arrêté de façon inattendue pendant le traitement de ce document. Le document a été fermé pour protéger votre coffre.';

  @override
  String get quickCaptureSaveTargetTitle => 'Où enregistrer ceci ?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Coffre';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Déverrouillez un coffre et enregistrez-y.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle =>
      'Stockage de l\'application';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'Aucun déverrouillage requis. Reste chiffré dans l\'application jusqu\'à ce que vous le déplaciez vers un coffre.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Dossier de l\'appareil';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Enregistré comme un fichier normal, non chiffré, dans $folder. Les autres applications et toute personne qui tient le téléphone peuvent le voir.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'Le dossier choisi n\'est plus utilisable. Choisissez-le à nouveau dans les réglages de Capture rapide.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Enregistré dans le stockage de l\'application. Déplacez-le vers un coffre quand vous aurez le temps.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Enregistré dans $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection =>
      'Enregistrer sans déverrouiller';

  @override
  String get quickCaptureInboxToggleTitle =>
      'Proposer le stockage de l\'application';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Garde les captures chiffrées dans l\'application jusqu\'à ce que vous ayez le temps de les déplacer vers un coffre.';

  @override
  String get quickCaptureDeviceToggleTitle =>
      'Proposer un dossier de l\'appareil';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Enregistre des fichiers non chiffrés que d\'autres applications peuvent voir. Uniquement pour des captures que vous pouvez laisser sans protection.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'Aucun dossier choisi';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'Indisponible. Choisissez à nouveau le dossier.';

  @override
  String get quickCaptureInboxEntryTitle => 'Captures en attente';

  @override
  String get quickCaptureInboxEntryEmpty => 'Rien en attente';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'En attente de déplacement vers un coffre : $count';
  }

  @override
  String get captureInboxIntro =>
      'Elles ont été enregistrées sans déverrouiller de coffre. Elles restent chiffrées dans l\'application jusqu\'à ce que vous les déplaciez vers un coffre.';

  @override
  String get captureInboxEmpty => 'Aucune capture en attente.';

  @override
  String get captureInboxMoveAll => 'Tout déplacer vers un coffre';

  @override
  String get captureInboxMoveOne => 'Déplacer vers un coffre';

  @override
  String get captureInboxPhoto => 'Photo';

  @override
  String get captureInboxUnreadableTitle => 'Impossible à ouvrir';

  @override
  String get captureInboxUnreadableHint =>
      'Sa clé a disparu, elle ne peut donc qu\'être supprimée.';

  @override
  String get captureInboxDeleteTitle => 'Supprimer cette capture ?';

  @override
  String get captureInboxDeleteBody =>
      'Elle sera effacée définitivement. Cette action est irréversible.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Déplacé vers $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'Impossible de déplacer toutes les captures. Celles restantes sont toujours ici.';

  @override
  String get animatedThumbnailsLabel => 'Miniatures animées';

  @override
  String get animatedThumbnailsOffOption => 'Désactivé';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF et vidéos';

  @override
  String get quickCaptureDefaultTargetTitle => 'À l\'enregistrement';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Demander à chaque fois';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Comme la dernière fois';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Maintenez le bouton ✓ pour choisir un autre emplacement pour une seule capture.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Enregistrer dans le stockage de l\'application juste après chaque prise';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'Sans aperçu ni question : chaque photo ou vidéo terminée est chiffrée et placée aussitôt dans le stockage de l\'application, ce qui vous permet de continuer à filmer. Nécessite le stockage de l\'application.';

  @override
  String get quickCaptureStashSavedToast =>
      'Enregistré dans le stockage de l\'application';

  @override
  String get actionVerifyHash => 'Vérifier le hachage';

  @override
  String get actionAnalyzeDirectory => 'Analyser le dossier';

  @override
  String get fileOpDiskFullKept =>
      'Disque plein — les fichiers déjà copiés ont été conservés. Libérez de l\'espace, puis reprenez.';

  @override
  String get fileOpDestinationFailing =>
      'La destination continue de refuser les écritures ; le transfert a donc été arrêté. Les fichiers déjà copiés ont été conservés.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — non terminé';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '$done fichiers sur $total terminés';
  }

  @override
  String get transferStopLock => 'Mis en pause lors du verrouillage du coffre';

  @override
  String get transferStopProcessEnded =>
      'Interrompu lors de la fermeture de l\'application';

  @override
  String get transferResumeButton => 'Reprendre';

  @override
  String get transferRetryFailedButton => 'Réessayer les fichiers en échec';

  @override
  String transferUnlockToResume(String name) {
    return 'Déverrouillez $name pour reprendre';
  }

  @override
  String transferNamesHidden(String name) {
    return 'Les noms de fichiers sont masqués jusqu\'au déverrouillage de $name';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done terminés · $failed en échec · $pending en attente';
  }

  @override
  String get transferFileDone => 'Terminé';

  @override
  String get transferFileFailed => 'Échec';

  @override
  String get transferFilePending => 'En attente';

  @override
  String get transferFileRunning => 'Copie en cours';

  @override
  String get transferReasonSourceMissing => 'Original introuvable';

  @override
  String get transferReasonUnreadableSource => 'Impossible de lire l\'original';

  @override
  String get transferReasonCopyFailed => 'Impossible de copier';

  @override
  String get transferReasonDestinationWrite =>
      'Impossible d\'écrire dans la destination';

  @override
  String get transferReasonDiskFull => 'Espace insuffisant';

  @override
  String get transferReasonParentFolder => 'Impossible de créer son dossier';

  @override
  String get transferReasonUnexpected => 'Erreur inattendue';

  @override
  String get transferReasonMoveFailed => 'Impossible de déplacer';

  @override
  String get transferOriginalNotRemoved =>
      'Copié, mais l\'original n\'a pas pu être supprimé';

  @override
  String get transferOriginalsKept =>
      'Les originaux sont conservés jusqu\'à ce que chaque fichier ait été copié';

  @override
  String get transferFileIncomplete =>
      'Fichier incomplet dans la destination, remplacé à la reprise';

  @override
  String get transferDiscardTitle => 'Abandonner ce transfert ?';

  @override
  String get transferDiscardBody =>
      'Les fichiers déjà copiés restent là où ils se trouvent. Rien de plus ne sera copié ni supprimé.';

  @override
  String get transferDiscardIncompleteBody =>
      'Les fichiers déjà copiés restent là où ils se trouvent. Certains fichiers dans la destination sont incomplets et ne seront pas nettoyés une fois le transfert abandonné. Rien de plus ne sera copié ni supprimé.';

  @override
  String get transferDiscardConfirm => 'Abandonner';

  @override
  String get transferReasonSourceChanged => 'Original modifié';

  @override
  String get transferReasonAccessDenied => 'Accès au stockage requis';

  @override
  String transferStorageUnavailable(String name) {
    return '$name est indisponible';
  }

  @override
  String get localTransferRecordsTitle =>
      'Reprendre les copies locales après redémarrage';

  @override
  String get localTransferRecordsSubtitle =>
      'Conserver un enregistrement chiffré des copies inachevées entre dossiers de l’appareil';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'Le niveau 2 détruit aussi les coffres du stockage de l\'application';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Désactivé : les fichiers des coffres restent sur l\'appareil, mais l\'app les oublie. Activé : ils sont aussi remplis de zéros et supprimés. Le niveau 3 les détruit toujours.';

  @override
  String get mountAppStorageVaultTitle =>
      'Ajouter un coffre du stockage de l\'application';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Retrouver un coffre du stockage de l\'application grâce à son mot de passe';

  @override
  String get appStorageRecoverTitle => 'Coffre du stockage de l\'application';

  @override
  String get appStorageRecoverBody =>
      'Saisissez un mot de passe. Chaque coffre du stockage de l\'application qu\'il ouvre est rajouté à votre liste. Si aucun ne s\'ouvre, il ne se passe rien et rien n\'est affiché.';

  @override
  String get appStorageRecoverAction => 'Rechercher et ajouter le coffre';

  @override
  String get appStorageRecoverSearching =>
      'Recherche dans le stockage de l\'application…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'Abandonner cette suppression ?';

  @override
  String get transferDiscardDeleteBody =>
      'Les éléments déjà supprimés restent supprimés. Plus rien ne sera supprimé.';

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
  String get transferPickFolderAgain => 'Choisir à nouveau le dossier';

  @override
  String transferFolderAccessLost(String name) {
    return 'L’accès à $name a été perdu. Choisissez à nouveau le dossier pour continuer.';
  }

  @override
  String get transferFolderNotSame =>
      'Ce n’est pas le dossier dans lequel les fichiers ont été copiés.';

  @override
  String get autoSyncIncludeLabel =>
      'Synchroniser uniquement les éléments correspondants';

  @override
  String get autoSyncIncludeHelper =>
      'Laissez vide pour tout synchroniser. Un motif par ligne : *.pdf sélectionne ces fichiers où qu\'ils soient ; Photos sélectionne tout le contenu des dossiers portant ce nom ; Projects/2024 sélectionne ce chemin depuis la racine de synchronisation. La liste d\'exclusion ci-dessous reste prioritaire.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Supprimer les fichiers du coffre après l’exportation';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Coffre vers dossier uniquement. Un fichier du coffre est supprimé une fois la copie validée dans le dossier et son SHA-256 identique. La copie dans le dossier n’est pas chiffrée.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'Supprimer des fichiers du coffre ?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'Lorsque cette option est activée, chaque fichier que cette règle copie hors du coffre est supprimé du coffre dès que la copie dans le dossier est vérifiée par SHA-256. La copie dans le dossier est alors la seule restante, et VaultExplorer ne la chiffre pas. Continuez uniquement si vous voulez supprimer les copies du coffre.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'Non utilisé tant que les fichiers source sont supprimés après la copie.';

  @override
  String get transferImportPickAgain =>
      'Choisissez à nouveau les fichiers pour importer le reste.';

  @override
  String get transferReasonInvalidName => 'Nom non autorisé ici';

  @override
  String get transferArchiveRestart =>
      'Recommence depuis le début. Une archive partielle peut rester.';

  @override
  String get transferExtractRestart =>
      'Recommence depuis le début. Certains fichiers sont peut-être déjà extraits.';

  @override
  String get transferArchiveRemovePartial => 'Supprimer l’archive partielle';

  @override
  String get transferArchiveRemoveConfirm =>
      'Supprimer cette archive ? Elle était en cours d’écriture à l’arrêt de l’app et peut être incomplète.';

  @override
  String get dropImportCannotDropHere =>
      'Impossible de déposer des fichiers ici.';

  @override
  String get sectionMessages => 'Messages';

  @override
  String get toastModeLabel => 'Messages contextuels';

  @override
  String get toastModeAll => 'Tous';

  @override
  String get toastModeAllDesc => 'Confirmations, avertissements et erreurs';

  @override
  String get toastModeProblems => 'Problèmes uniquement';

  @override
  String get toastModeProblemsDesc => 'Avertissements et erreurs';

  @override
  String get toastModeOffDesc => 'Rien, même pas les erreurs';

  @override
  String get mountLocationTitle => 'Emplacement de montage';

  @override
  String get mountLocationAutomatic => 'Automatique';

  @override
  String get mountLocationAutomaticWindows =>
      'Une lettre de lecteur libre, de Z: vers le bas';

  @override
  String get mountLocationAutomaticLinux =>
      'Un dossier dans le répertoire de données de l\'application';

  @override
  String get mountLocationDriveLetter => 'Lettre de lecteur';

  @override
  String get mountLocationDriveLetterHint =>
      'Le premier coffre reçoit cette lettre ; les suivants prennent les lettres libres qui suivent';

  @override
  String get mountLocationFolder => 'Dossier';

  @override
  String get mountLocationFolderHint =>
      'Chaque coffre est monté dans son propre sous-dossier du dossier choisi';

  @override
  String get mountFolderTitle => 'Dossier de montage';

  @override
  String get desktopExposeVaultWindowsTitle =>
      'Exposer comme lecteur ou dossier';

  @override
  String get desktopExposeVaultLinuxTitle => 'Exposer comme dossier';

  @override
  String get desktopExposeVaultSubtitle =>
      'Rendre les fichiers déchiffrés accessibles dans le gestionnaire de fichiers tant que le coffre est déverrouillé';

  @override
  String get desktopDefaultExposeTitle =>
      'Exposer les coffres au déverrouillage';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Monter automatiquement les coffres comme lecteur ou dossier sauf réglage par coffre';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Monter automatiquement les coffres comme dossiers sauf réglage par coffre';

  @override
  String get mountLocationUseGlobalDefault => 'Utiliser le réglage global';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'Suit les paramètres ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows =>
      'Auto (depuis Z: décroissant)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Dossier par défaut de l’app';

  @override
  String get mountLocationChooseFolder => 'Choisir un dossier…';

  @override
  String get desktopMountActiveAtLabel => 'Monté sur';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'Montage système indisponible : $reason';
  }

  @override
  String get desktopExposeFolderMenu =>
      'Exposer dans le gestionnaire de fichiers';

  @override
  String get desktopExposedFolderSettingsMenu =>
      'Paramètres de montage système';

  @override
  String get mirrorCacheSettingsTitle => 'Cache de stockage';

  @override
  String get mirrorCacheSettingsSubtitle =>
      'Copies temporaires de fichiers externes';

  @override
  String get mirrorCacheExplain =>
      'Les fichiers des dossiers cloud et autres dossiers externes sont copiés ici pendant leur utilisation. Les cartes SD et les clés USB sont lues directement.';

  @override
  String get mirrorCacheInUseTitle => 'Utilisé';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used sur $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Vider le cache';

  @override
  String get mirrorCacheClearSubtitle =>
      'Les fichiers sont récupérés de nouveau si besoin';

  @override
  String mirrorCacheClearedMessage(String size) {
    return '$size libérés';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'Impossible de vider le cache';

  @override
  String get mirrorCacheLimitSection => 'Limite de taille';

  @override
  String get mirrorCacheLimitAuto => 'Automatique';

  @override
  String get mirrorCacheLimitAutoSubtitle => 'S\'adapte à l\'espace libre';

  @override
  String get mirrorCacheLoadFailed => 'Infos du cache indisponibles';

  @override
  String get trayMenuNewWindow => 'Nouvelle fenêtre';

  @override
  String get sectionMusicPlayer => 'Lecteur de musique';

  @override
  String get useWaveformTimelineTitle =>
      'Barre de progression en forme d\'onde';

  @override
  String get useAmbientBackgroundTitle => 'Arrière-plan d\'ambiance';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Teinte l\'arrière-plan des lecteurs de musique avec les couleurs de la pochette.';

  @override
  String get exposureLockConflictTitle =>
      'Se verrouille avant que d\'autres applis puissent l\'utiliser';

  @override
  String get exposureLockConflictMessage =>
      'Un coffre réglé sur « Immédiatement » se verrouille dès que vous quittez cette appli, et les autres applis ne peuvent accéder à un coffre exposé que tant que cette appli est en arrière-plan. « Verrouillage de l\'écran uniquement » le garde disponible jusqu\'à l\'extinction de l\'écran.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      'Utiliser « Verrouillage de l\'écran uniquement »';

  @override
  String get exposureLockConflictKeepImmediately => 'Garder « Immédiatement »';

  @override
  String get exposureLockConflictHint =>
      'Réglé sur « Immédiatement », ce coffre se verrouille dès que vous quittez l\'appli, donc les autres applis ne peuvent pas l\'utiliser. « Verrouillage de l\'écran uniquement » le garde disponible jusqu\'à l\'extinction de l\'écran.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Se verrouille quand vous verrouillez l\'ordinateur ou qu\'il passe en veille, et quand vous revenez dans l\'appli après l\'avoir quittée';

  @override
  String get exposureLockConflictHintInherited =>
      'Ce coffre suit le verrouillage « Immédiatement » de toute l\'appli : il se verrouille dès que vous quittez l\'appli et les autres applis ne peuvent pas l\'utiliser. « Verrouillage de l\'écran uniquement » le garde disponible jusqu\'à l\'extinction de l\'écran.';

  @override
  String get sectionReset => 'Réinitialisation';

  @override
  String get eraseAppDataTitle => 'Effacer toutes les données de l’application';

  @override
  String get eraseAppDataSubtitle =>
      'Supprime de cet ordinateur les réglages, les mots de passe enregistrés et la liste des coffres. Les fichiers des coffres sont conservés.';

  @override
  String get eraseAppDataConfirmBody =>
      'Les réglages, le verrouillage de l’application, les mots de passe enregistrés et la liste des coffres de ce compte utilisateur seront supprimés. Les fichiers des coffres ne sont pas supprimés. Fermez d’abord toute autre copie de VaultExplorer en cours d’exécution. L’application se ferme ensuite. Cette action est irréversible.';

  @override
  String get eraseAppDataConfirmAction => 'Effacer et fermer';

  @override
  String get eraseAppDataLockFirst =>
      'Verrouillez tous les coffres avant d’effacer les données.';

  @override
  String eraseAppDataFailed(String items) {
    return 'Certaines données n’ont pas pu être effacées. Fermez VaultExplorer et supprimez-les à la main :\n$items';
  }

  @override
  String get defaultFolderSetTitle =>
      'Définir comme dossier de destination par défaut';

  @override
  String get defaultFolderSetSubtitle =>
      'Ce dossier sera sélectionné automatiquement la prochaine fois. Vous pouvez toujours en choisir un autre pour une seule opération.';

  @override
  String get defaultFolderBadge => 'Par défaut';

  @override
  String get chooseDifferentFolderButton => 'Choisir un autre dossier';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Utiliser le dossier par défaut : $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Effacer le dossier par défaut';

  @override
  String get defaultFolderUnavailableMessage =>
      'Le dossier par défaut n’est plus disponible. Choisissez à nouveau un dossier.';

  @override
  String get defaultFolderSheetTitle => 'Dossier de destination';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Enregistrer dans $folder';
  }

  @override
  String get qrImportDialogTitle => 'Importer un code QR';

  @override
  String get qrImportDialogHint =>
      'Choisissez une image du code QR, ou collez une capture d’écran avec Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'Choisir une image…';

  @override
  String get qrImportPasteFromClipboard => 'Coller depuis le presse-papiers';

  @override
  String get qrImportReading => 'Lecture de l’image…';

  @override
  String get qrImportNoCodeFound =>
      'Aucun code QR n’a été trouvé dans cette image. Essayez-en une plus nette ou plus grande.';

  @override
  String get qrImportUnsupportedPicture =>
      'Ce type d’image ne peut pas être lu. Utilisez un PNG, JPEG ou WebP.';

  @override
  String get qrImportClipboardEmpty =>
      'Le presse-papiers ne contient pas d’image.';

  @override
  String get qrImportFailed => 'Cette image n’a pas pu être lue.';

  @override
  String get qrImportPictureTypes => 'Images';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'Depuis une image ou le presse-papiers : un code unique ou un code QR de transfert Google Authenticator';

  @override
  String get maskHideAfterTitle => 'Masquer le coffre après avoir quitté';

  @override
  String get maskHideAfterConfirmTitle =>
      'Garder le coffre ouvert après avoir quitté ?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Toute personne utilisant votre téléphone déverrouillé peut ouvrir le coffre pendant ce temps. Éteindre l’écran ou maintenir le titre appuyé le masque.';

  @override
  String get maskHideAfterConfirmButton => 'Garder ouvert';

  @override
  String get maskHideAfterLockConflictTitle =>
      'Les coffres se verrouillent quand vous quittez';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'Leurs onglets se ferment dès que vous quittez l’appli, donc seul le stockage local reste affiché. Verrouiller plutôt les coffres après $time ?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Verrouiller après $time';
  }

  @override
  String get credentialsSectionHeader => 'Saisie auto et clés d’accès';

  @override
  String get credentialsAutofillTitle => 'Saisie automatique';

  @override
  String get credentialsPasskeysTitle => 'Clés d’accès';

  @override
  String get credentialsPasskeysSubtitle => 'À régler dans Android';

  @override
  String get credentialsKeyboardTitle => 'Clavier privé';

  @override
  String get credentialsStatusOn => 'Activé';

  @override
  String get credentialsStatusOff => 'Désactivé';

  @override
  String get credentialsVerifyTitle => 'Vérifier avant la saisie';

  @override
  String get credentialsKeyboardLettersTitle => 'Lettres sur le clavier privé';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Ajoute une touche ABC pour saisir à la main';

  @override
  String get credentialsOpenFailed => 'Impossible d’ouvrir les réglages';

  @override
  String get fieldPasskey => 'Clé d’accès';

  @override
  String get credentialsAutoLockHint =>
      'Le verrouillage « Immédiatement » ferme les coffres avant la saisie.';

  @override
  String get authenticatorTabCodes => 'Codes';

  @override
  String get authenticatorTabItems => 'Tous';

  @override
  String get itemsFilterAll => 'Tous';

  @override
  String get itemsAllVaults => 'Tous les coffres';

  @override
  String get itemsSortRecentlyModified => 'Modifiés récemment';

  @override
  String get itemsEmptyStateTitle => 'Aucun élément';

  @override
  String get itemsEmptyStateMessage =>
      'Les identifiants, notes, cartes et autres éléments sécurisés de vos coffres ouverts s’affichent ici.';

  @override
  String get secureItemsTitle => 'Éléments sécurisés';

  @override
  String get customFieldsSectionLabel => 'Champs personnalisés';

  @override
  String get addCustomField => 'Ajouter un champ personnalisé';

  @override
  String get customFieldNameLabel => 'Nom du champ';

  @override
  String get customFieldValueLabel => 'Valeur';

  @override
  String get customFieldHideValue => 'Masquer la valeur';

  @override
  String get customFieldNameRequired =>
      'Donnez un nom à chaque champ personnalisé.';

  @override
  String customFieldNameInUse(String name) {
    return 'Un champ nommé « $name » existe déjà.';
  }

  @override
  String get qrResultAuthenticatorCode => 'Code d’authentification';

  @override
  String get qrResultAuthenticatorExport => 'Export d’authentificateur';

  @override
  String get qrResultAgeFile => 'Fichier age';

  @override
  String get qrResultLink => 'Lien';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'Réseau Wi-Fi';

  @override
  String get qrResultContact => 'Fiche contact';

  @override
  String get qrResultText => 'Texte';

  @override
  String get qrActionCopyPassword => 'Copier le mot de passe';

  @override
  String get qrActionSaveFile => 'Enregistrer le fichier';

  @override
  String get qrNeedsVault => 'Déverrouillez d’abord un coffre';

  @override
  String get qrOpenFailed => 'Aucune appli ne peut l’ouvrir';

  @override
  String get qrSaveFailed => 'Échec de l’enregistrement';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Comptes trouvés : $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'Importer dans « $vault » ?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name enregistré';
  }

  @override
  String get decryptPromptTitle => 'Fichier chiffré';

  @override
  String get decryptPromptViewOnly => 'Consulter seulement';

  @override
  String get decryptPromptViewOnlyHint =>
      'Déchiffré en mémoire. Aucun fichier n’est créé.';

  @override
  String get decryptPromptDecryptHere => 'Déchiffrer ici';

  @override
  String get decryptPromptDeleteEncrypted =>
      'Supprimer ensuite le fichier chiffré';

  @override
  String get decryptPromptTooLarge =>
      'Trop volumineux pour être consulté sans enregistrement. Utilisez « Déchiffrer ici ».';

  @override
  String get decryptPromptFailed => 'Impossible de déchiffrer le fichier';

  @override
  String get decryptPromptDone => 'Fichier déchiffré';

  @override
  String get otpQrWarning => 'Quiconque le scanne peut générer vos codes.';

  @override
  String get otpQrShow => 'Afficher';

  @override
  String get otpQrFailed => 'Impossible de créer le code QR';

  @override
  String get additionalWebsiteLabel => 'Autre site web';

  @override
  String get addWebsiteButton => 'Ajouter un site web';

  @override
  String get passkeysSectionLabel => 'Clés d’accès';

  @override
  String get passkeyRemovalHint =>
      'Les clés d’accès retirées sont supprimées à l’enregistrement. Cette action est irréversible.';

  @override
  String get attachmentsSectionLabel => 'Pièces jointes';

  @override
  String get attachFileButton => 'Joindre un fichier';

  @override
  String attachmentsTooLarge(int limit) {
    return 'Un élément peut contenir jusqu’à $limit Mo de fichiers.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'Impossible de lire $name.';
  }

  @override
  String get attachmentSaveCopy => 'Enregistrer une copie';

  @override
  String attachmentSaved(String name) {
    return '$name enregistré';
  }

  @override
  String get attachmentSaveFailed => 'Impossible d’enregistrer le fichier.';

  @override
  String get attachmentCopyTitle => 'Enregistrer une copie non chiffrée ?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name sera enregistré hors du coffre, sans chiffrement. Un fichier du même nom dans ce dossier sera remplacé.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pièces jointes ne sont pas incluses : seuls les exports KeePass (.kdbx) peuvent contenir des fichiers.',
      one:
          '1 pièce jointe n’est pas incluse : seuls les exports KeePass (.kdbx) peuvent contenir des fichiers.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Clés d’accès avec lesquelles cette application ne peut pas se connecter (type de clé non pris en charge) : $count. Conservez-les aussi dans votre coffre.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Facultatif. Laissez vide pour exporter sans chiffrement.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Codes non inclus, car cette application ne les accepte pas : $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'Afficher les codes QR';

  @override
  String get passwordInterchangeQrInstructions =>
      'Dans Google Authenticator, choisissez Transférer des comptes, puis Importer des comptes, et scannez chaque code.';

  @override
  String get passwordInterchangeQrFailed => 'Impossible de générer ce code QR.';

  @override
  String get textEditorEditSource => 'Modifier la source';

  @override
  String get keyboardShortcutsTitle => 'Raccourcis clavier';

  @override
  String get keyboardShortcutsSubtitle =>
      'Afficher et réattribuer les raccourcis clavier';

  @override
  String get keyboardShortcutsSearchHint =>
      'Rechercher des raccourcis ou des touches';

  @override
  String get keyboardShortcutsFilterAll => 'Tous';

  @override
  String get keyboardShortcutsResetAll => 'Tout réinitialiser';

  @override
  String get keyboardShortcutsResetAllTitle =>
      'Réinitialiser tous les raccourcis ?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'Cela rétablit chaque raccourci clavier à sa combinaison par défaut.';

  @override
  String get keyboardShortcutsResetOneTooltip => 'Réinitialiser par défaut';

  @override
  String get keyboardShortcutsModifiedLabel => 'Modifié';

  @override
  String get keyboardShortcutsUnboundLabel => 'Non attribué';

  @override
  String get keyboardShortcutsFixedLabel => 'Fixe';

  @override
  String get keyboardShortcutsNoResults => 'Aucun raccourci correspondant';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count conflits de raccourcis détectés. Réattribuez ou effacez les touches surlignées.',
      one:
          '1 conflit de raccourci détecté. Réattribuez ou effacez la touche surlignée.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'En conflit avec $other';
  }

  @override
  String get keyboardShortcutsRebindPrompt =>
      'Appuyez sur une combinaison de touches';

  @override
  String get keyboardShortcutsRebindHint =>
      'Appuyez sur Échap pour annuler, ou utilisez un bouton ci-dessous pour effacer ou réinitialiser.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Actuel : $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'Par défaut : $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Effacer';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Utiliser Échap';

  @override
  String get keyboardShortcutsReplaceButton => 'Remplacer';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys est déjà utilisée par « $action » ($group). Le remplacement la dissociera à cet endroit.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys est déjà utilisée par $others. Le remplacement la dissociera à ces endroits.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'Application et onglets';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'Gestionnaire de fichiers';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Visionneuse multimédia';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Éditeur de texte';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'Visionneuse PDF';

  @override
  String get keyboardShortcutsGroupComicReader => 'Lecteur de BD et livres';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Éditeur d\'images';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Authentificateur';

  @override
  String get shortcutAppOpenSettings => 'Ouvrir les paramètres';

  @override
  String get shortcutAppShowShortcuts => 'Afficher les raccourcis clavier';

  @override
  String get shortcutAppNewWindow => 'Nouvelle fenêtre';

  @override
  String get shortcutTabNew => 'Nouvel onglet';

  @override
  String get shortcutTabClose => 'Fermer l\'onglet';

  @override
  String get shortcutTabNext => 'Onglet suivant';

  @override
  String get shortcutTabPrevious => 'Onglet précédent';

  @override
  String get shortcutTabJump => 'Aller à l\'onglet 1–8 / dernier onglet';

  @override
  String get shortcutBrowserBack => 'Retour';

  @override
  String get shortcutBrowserForward => 'Avancer';

  @override
  String get shortcutBrowserUp => 'Dossier parent';

  @override
  String get shortcutBrowserEditPath => 'Modifier le chemin';

  @override
  String get shortcutBrowserSearch => 'Rechercher dans le dossier';

  @override
  String get shortcutBrowserRefresh => 'Actualiser';

  @override
  String get shortcutBrowserNewFolder => 'Nouveau dossier';

  @override
  String get shortcutBrowserSelectAll => 'Tout sélectionner';

  @override
  String get shortcutBrowserCopy => 'Copier';

  @override
  String get shortcutBrowserCut => 'Couper';

  @override
  String get shortcutBrowserPaste => 'Coller';

  @override
  String get shortcutBrowserRename => 'Renommer';

  @override
  String get shortcutBrowserDelete => 'Supprimer';

  @override
  String get shortcutBrowserOpen => 'Ouvrir l\'élément sélectionné';

  @override
  String get shortcutBrowserClearSelection => 'Effacer la sélection';

  @override
  String get shortcutBrowserJumpFirst => 'Aller au premier élément';

  @override
  String get shortcutBrowserJumpLast => 'Aller au dernier élément';

  @override
  String get shortcutBrowserArrows =>
      'Déplacer la sélection (maintenir Maj pour étendre)';

  @override
  String get shortcutBrowserTypeAhead => 'Atteindre un élément par son nom';

  @override
  String get shortcutBrowserTypeAheadKey => 'Saisir des lettres';

  @override
  String get shortcutMediaPlayPause => 'Lecture / pause';

  @override
  String get shortcutMediaSeekBack => 'Reculer de 5 s / image précédente';

  @override
  String get shortcutMediaSeekForward => 'Avancer de 5 s / image suivante';

  @override
  String get shortcutMediaSeekHint =>
      'Maintenir Maj pour sauter 30 s dans une vidéo';

  @override
  String get shortcutMediaSeekBack10 => 'Reculer de 10 s';

  @override
  String get shortcutMediaSeekForward10 => 'Avancer de 10 s';

  @override
  String get shortcutMediaVolumeUp => 'Augmenter le volume';

  @override
  String get shortcutMediaVolumeDown => 'Baisser le volume';

  @override
  String get shortcutMediaMute => 'Couper / rétablir le son';

  @override
  String get shortcutMediaSpeedDown => 'Ralentir la lecture';

  @override
  String get shortcutMediaSpeedUp => 'Accélérer la lecture';

  @override
  String get shortcutMediaJumpStart => 'Aller au début';

  @override
  String get shortcutMediaJumpEnd => 'Aller à la fin';

  @override
  String get shortcutMediaSubtitles => 'Activer / désactiver les sous-titres';

  @override
  String get shortcutMediaAbLoop => 'Boucle A-B';

  @override
  String get shortcutMediaNext => 'Fichier suivant';

  @override
  String get shortcutMediaPrevious => 'Fichier précédent';

  @override
  String get shortcutMediaCopyImage => 'Copier l\'image dans le presse-papiers';

  @override
  String get shortcutMediaRotate => 'Pivoter de 90°';

  @override
  String get shortcutMediaFileInfo => 'Infos du fichier';

  @override
  String get shortcutMediaBookmark => 'Favori';

  @override
  String get shortcutMediaThumbnails => 'Carrousel de miniatures';

  @override
  String get shortcutMediaOpenWith => 'Ouvrir avec une application';

  @override
  String get shortcutMediaRename => 'Renommer';

  @override
  String get shortcutMediaDelete => 'Supprimer';

  @override
  String get shortcutMediaToggleUi => 'Afficher / masquer les commandes';

  @override
  String get shortcutMediaFullscreen => 'Activer / quitter le plein écran';

  @override
  String get shortcutMediaClose => 'Fermer le carrousel / la visionneuse';

  @override
  String get shortcutMediaJumpPercent => 'Aller à 0 %–90 % de la vidéo';

  @override
  String get shortcutEditorSave => 'Enregistrer';

  @override
  String get shortcutEditorFind => 'Rechercher';

  @override
  String get shortcutEditorFindNext => 'Occurrence suivante (texte enrichi)';

  @override
  String get shortcutEditorFindPrevious =>
      'Occurrence précédente (texte enrichi)';

  @override
  String get shortcutEditorGoToLine => 'Aller à la ligne';

  @override
  String get shortcutEditorUndo => 'Annuler';

  @override
  String get shortcutEditorRedo => 'Rétablir';

  @override
  String get shortcutEditorSelectAll => 'Tout sélectionner';

  @override
  String get shortcutEditorToggleComment => 'Basculer le commentaire';

  @override
  String get shortcutEditorWordWrap => 'Basculer le retour à la ligne';

  @override
  String get shortcutEditorMoveLineUp => 'Déplacer la ligne vers le haut';

  @override
  String get shortcutEditorMoveLineDown => 'Déplacer la ligne vers le bas';

  @override
  String get shortcutEditorIndent => 'Indenter';

  @override
  String get shortcutEditorOutdent => 'Désindenter';

  @override
  String get shortcutEditorCloseTab => 'Fermer l\'onglet';

  @override
  String get shortcutEditorNextTab => 'Onglet suivant';

  @override
  String get shortcutEditorPreviousTab => 'Onglet précédent';

  @override
  String get shortcutPdfFind => 'Rechercher';

  @override
  String get shortcutPdfFindNext => 'Occurrence suivante';

  @override
  String get shortcutPdfFindPrevious => 'Occurrence précédente';

  @override
  String get shortcutPdfPrint => 'Imprimer';

  @override
  String get shortcutPdfZoomIn => 'Zoom avant';

  @override
  String get shortcutPdfZoomOut => 'Zoom arrière';

  @override
  String get shortcutPdfFitZoom => 'Ajuster à la fenêtre';

  @override
  String get shortcutPdfCopy => 'Copier la sélection';

  @override
  String get shortcutPdfSelectAll => 'Tout sélectionner';

  @override
  String get shortcutPdfPageNext => 'Écran suivant';

  @override
  String get shortcutPdfPagePrevious => 'Écran précédent';

  @override
  String get shortcutPdfFirstPage => 'Première page';

  @override
  String get shortcutPdfLastPage => 'Dernière page';

  @override
  String get shortcutPdfScroll => 'Faire défiler verticalement';

  @override
  String get shortcutPdfPanOrTurn => 'Déplacer ou tourner la page';

  @override
  String get shortcutPdfClose => 'Fermer la recherche ou la visionneuse';

  @override
  String get shortcutComicNextPage => 'Page suivante';

  @override
  String get shortcutComicPreviousPage => 'Page précédente';

  @override
  String get shortcutComicScrollDown => 'Faire défiler vers le bas';

  @override
  String get shortcutComicScrollUp => 'Faire défiler vers le haut';

  @override
  String get shortcutComicFirstPage => 'Première page';

  @override
  String get shortcutComicLastPage => 'Dernière page';

  @override
  String get shortcutComicTurnDirection =>
      'Tourner la page (suit le sens de lecture)';

  @override
  String get shortcutComicClose => 'Fermer le lecteur';

  @override
  String get shortcutImageEditorUndo => 'Annuler';

  @override
  String get shortcutImageEditorSave => 'Enregistrer';

  @override
  String get shortcutImageEditorClose => 'Annuler l\'outil ou fermer';

  @override
  String get shortcutAuthSearch => 'Activer la recherche';

  @override
  String get shortcutAuthRefresh => 'Actualiser';

  @override
  String get rootFolderFull =>
      'Le dossier racine est plein, bien qu’il reste de l’espace libre. Supprimez-y des fichiers ou déplacez-les dans un sous-dossier, puis réessayez.';

  @override
  String get externalReadCompatTitle =>
      'Mode de compatibilité avec les apps externes';

  @override
  String get externalReadCompatSubtitle =>
      'Corrige les écrans noirs ou les échecs de lecture dans les apps externes sur les appareils où la diffusion échoue. Ouverture plus lente : déchiffre d’abord tout le fichier, nécessite un espace libre égal à la taille du fichier + 256 Mo et écrit une copie temporaire déliée dans le stockage privé de l’app (effacée au verrouillage du coffre).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'Impossible de mettre à jour le mode de compatibilité avec les apps externes';

  @override
  String get externalReadPrepareTitle => 'Préparation du fichier…';

  @override
  String get externalReadPrepareStarting => 'Préparation…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done sur $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Annulation…';

  @override
  String get externalReadCacheTitle => 'Copies temporaires';

  @override
  String get externalReadCacheSubtitle =>
      'Efface les copies en cache même lorsque les coffres restent déverrouillés. Les apps externes qui en lisent une s’arrêteront et devront la rouvrir.';

  @override
  String get externalReadCacheClearButton => 'Effacer';

  @override
  String get externalReadCacheLoadFailed => 'Utilisation indisponible';

  @override
  String get textEditorDefaultEncodingLabel => 'Encodage par défaut';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Utilisé pour les fichiers sans BOM qui ne sont pas en UTF-8 valide';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '$encoding n\'est pas pris en charge sur cette plateforme ; UTF-8 est utilisé';
  }

  @override
  String get textEditorEncodingSearchHint => 'Rechercher un encodage…';
}
